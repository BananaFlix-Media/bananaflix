//! Anime airing-schedule service — the "Airing this week" view inside the Anime
//! tab. Fetches AniList's `Page.airingSchedules` for the current 7-day window off
//! the UI thread and publishes it into the shared `state.app.anime.sched[]`
//! fixed buffers under a mutex + atomic loading flag. The render never reads
//! those buffers directly: `snapshot()` copies them under the mutex into a
//! UI-thread-owned copy whenever a new publication lands. Clicking a scheduled
//! show kicks a universal search for its title so the user can find a stream.
//!
//! All parse / window / weekday / clock logic lives in anime_schedule_pure.zig
//! (tested); this file is just the fetch worker + publish + click routing.

const std = @import("std");
const state = @import("../core/state.zig");
const logs = @import("../core/logs.zig");
const io = @import("../core/io_global.zig");
const pure = @import("anime_schedule_pure.zig");
const alloc = @import("../core/alloc.zig").allocator;

const ANILIST_API = "https://graphql.anilist.co";

/// Published slot capacity (the shared state buffer).
const CAP = @typeInfo(@TypeOf(state.app.anime.sched)).array.len;

/// After a failed fetch, wait this long before loadSchedule may spawn again.
/// It used to re-spawn on the very next frame (sched_loaded stays false on
/// failure), i.e. one AniList request per frame for as long as it failed.
const RETRY_AFTER_FAIL_MS: i64 = 60 * 1000;

/// Serializes the publish into state.app.anime.sched[] against the UI thread's
/// snapshot copy (same convention as anime.zig's parse mutex).
var parse_mutex: @import("../core/sync.zig").Mutex = .{};

/// Bumped under parse_mutex on every publish; the UI copies when it changes.
var published_gen: u64 = 0;

/// One worker at a time. Written by the worker on exit, read by the UI thread
/// every frame → atomic (it used to be a plain bool shared across threads).
var busy = std.atomic.Value(bool).init(false);

/// Earliest wall-clock ms at which a fetch may start after a failure.
var retry_after_ms = std.atomic.Value(i64).init(0);

/// Inputs resolved on the UI thread BEFORE the spawn and handed over by value
/// (the busy guard means at most one worker reads them). The worker never
/// touches the DB for the timezone or reads the settings struct.
const Job = struct {
    var window: pure.Window = .{ .start = 0, .end = 0 };
    var tz: i64 = 0;
    var nsfw: bool = false;
};

// ── UI-thread snapshot (only ever touched on the UI thread) ──
var ui_slots: [CAP]pure.Slot = std.mem.zeroes([CAP]pure.Slot);
var ui_count: usize = 0;
var ui_window_start: i64 = 0;
var ui_tz: i64 = 0;
var ui_gen: u64 = 0;
/// Set by the Refresh button; consumed by the next loadSchedule.
var force_refresh = false;

pub const Snapshot = struct {
    slots: []const pure.Slot,
    window_start: i64,
    tz_offset_s: i64,
    loading: bool,
};

/// UI thread: copy the latest publication (if any new one landed) under the
/// mutex, then hand the render a stable view it can walk without the lock.
pub fn snapshot() Snapshot {
    parse_mutex.lock();
    if (published_gen != ui_gen) {
        ui_gen = published_gen;
        ui_count = @min(state.app.anime.sched_count, CAP);
        @memcpy(ui_slots[0..ui_count], state.app.anime.sched[0..ui_count]);
        ui_window_start = state.app.anime.sched_window_start;
        ui_tz = state.app.anime.sched_tz_offset_s;
    }
    parse_mutex.unlock();
    return .{
        .slots = ui_slots[0..ui_count],
        .window_start = ui_window_start,
        .tz_offset_s = ui_tz,
        .loading = state.app.anime.sched_loading.load(.acquire),
    };
}

/// Kick a schedule fetch when needed: never loaded, the Refresh button was
/// pressed, or the local day moved on so the published week is stale. No-op
/// while a fetch is in flight or during the back-off after a failure.
pub fn loadSchedule() void {
    if (busy.load(.acquire)) return;
    const now_ms = io.milliTimestamp();
    if (!force_refresh and now_ms < retry_after_ms.load(.acquire)) return;

    // The local offset is read HERE, on the UI thread (SQLite localtime via
    // epg's hourly cache), and passed to the worker by value.
    const now = io.timestamp();
    const tz = @import("epg.zig").localOffsetAt(now);
    const window = pure.weekWindow(now, tz);
    _ = snapshot();
    // Not busy → no worker is writing, so sched_loaded is settled.
    const stale = ui_gen != 0 and ui_window_start != window.start;
    if (state.app.anime.sched_loaded and !force_refresh and !stale) return;

    force_refresh = false;
    Job.window = window;
    Job.tz = tz;
    Job.nsfw = state.app.nsfw_filter_enabled;
    busy.store(true, .release);
    state.app.anime.sched_loading.store(true, .release);
    if (@import("../core/workers.zig").spawnLegacy(worker, .{})) |t| {
        @import("../core/workers.zig").release(t);
    } else |_| {
        state.app.anime.sched_loading.store(false, .release);
        retry_after_ms.store(now_ms + RETRY_AFTER_FAIL_MS, .release);
        busy.store(false, .release);
    }
}

/// Drop the cache so the next `loadSchedule()` refetches (the Airing view's
/// refresh button, and an NSFW-filter change). Also skips a failure back-off:
/// the user asked.
pub fn refresh() void {
    force_refresh = true;
    retry_after_ms.store(0, .release);
}

fn worker() void {
    var ok = false;
    defer {
        if (!ok) retry_after_ms.store(io.milliTimestamp() + RETRY_AFTER_FAIL_MS, .release);
        state.app.anime.sched_loading.store(false, .release);
        busy.store(false, .release);
    }

    const window = Job.window;
    const tz = Job.tz;

    // Heap fetch buffer — never a >64 KB buffer on the worker stack (CLAUDE.md).
    const buf = alloc.alloc(u8, 512 * 1024) catch return;
    defer alloc.free(buf);
    // Parse into a heap temp (Slot is ~290 B), then publish under the mutex.
    const tmp = alloc.alloc(pure.Slot, CAP) catch return;
    defer alloc.free(tmp);

    // AniList serves at most 50 rows a page; a week is usually more. Page
    // through (sort: TIME keeps the pages in order) until hasNextPage is false,
    // the buffer is full, or the page cap is hit.
    var n: usize = 0;
    var fetched_any = false;
    var page: u32 = 1;
    while (page <= pure.MAX_PAGES and n < tmp.len) : (page += 1) {
        var gql_buf: [640]u8 = undefined;
        const gql = pure.buildQuery(window, page, &gql_buf);
        if (gql.len == 0) break;

        @import("../core/rate_limit.zig").acquire("anilist", 1.5);
        const fetched = @import("reliable_fetch.zig").fetch(ANILIST_API, buf, .{
            .keep_head_on_overflow = true, // pre-seam behaviour: parse the head of an oversized body
            .timeout_secs = 15,
            .impersonate = false,
            .post_body = gql,
            .headers = &.{
                .{ .name = "Content-Type", .value = "application/json" },
                .{ .name = "Accept", .value = "application/json" },
            },
        }) orelse {
            logs.pushLog("error", "anime", "Airing schedule: fetch failed", true);
            break;
        };
        const bytes = fetched.len;
        if (bytes < 16) {
            logs.pushLog("error", "anime", "Airing schedule: empty response", true);
            break;
        }
        fetched_any = true;
        n += pure.parseIntoFiltered(buf[0..bytes], Job.nsfw, tmp[n..]);
        if (!pure.hasNextPage(buf[0..bytes])) break;
    }
    // Nothing came back at all: keep what is on screen and back off.
    if (!fetched_any) return;
    ok = true;

    parse_mutex.lock();
    defer parse_mutex.unlock();
    @memcpy(state.app.anime.sched[0..n], tmp[0..n]);
    state.app.anime.sched_count = n;
    state.app.anime.sched_window_start = window.start;
    state.app.anime.sched_tz_offset_s = tz;
    state.app.anime.sched_loaded = true;
    published_gen +%= 1;
    if (published_gen == 0) published_gen = 1; // 0 means "never published"

    var lb: [80]u8 = undefined;
    logs.pushLog("info", "anime", std.fmt.bufPrint(&lb, "Airing this week: {d} episodes over {d} page(s)", .{ n, @min(page, pure.MAX_PAGES) }) catch "Airing schedule ready", false);
    state.wakeUi();
}

/// Click a scheduled show → universal search for its title so the user can find a
/// stream (same navigate + submitQuery pattern as tmdb.zig's "search all").
/// `idx` indexes the UI snapshot the render just walked (UI thread only).
pub fn clickSlot(idx: usize) void {
    if (idx >= ui_count) return;
    const s = &ui_slots[idx];
    var title_buf: [128]u8 = undefined;
    const title_len = @min(s.title_len, title_buf.len, s.title.len);
    if (title_len == 0) return;
    @memcpy(title_buf[0..title_len], s.title[0..title_len]);
    state.navigateToTab(.Search);
    @import("search.zig").submitQuery(title_buf[0..title_len]);
    state.showToast("Searching all sources…");
}
