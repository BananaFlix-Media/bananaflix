//! EZTV release calendar + live countdown — a self-contained section another
//! page (the "Watching" page) mounts with two calls:
//!
//!     eztv_calendar.refreshTick();    // every frame; cheap, self-throttling
//!     eztv_calendar.renderSection();  // every frame; draws nothing when inert
//!
//! NEUTRAL BY DEFAULT
//! ------------------
//! Nothing infringing is hardcoded here. Every URL comes from
//! `source_config.get("eztv", ...)`, i.e. from the eztv source plugin the user
//! chose to install. No plugin (or no such field) → this module fetches
//! nothing, draws nothing, and logs nothing. See core/source_config.zig.
//!
//! WHY THE JSON FEED, NOT THE /calendar/ + /countdown/ PAGES
//! --------------------------------------------------------
//! Those two HTML pages sit behind Cloudflare's JS-challenge interstitial — a
//! plain GET (with or without a browser User-Agent) returns 403 "Just a
//! moment...", never the schedule markup. A scraper for them could not be
//! verified against real bytes, so we don't ship one. The keyless get-torrents
//! JSON endpoint IS reachable and carries `date_released_unix` per release,
//! which is all the countdown needs. The `calendar` / `countdown` endpoints are
//! still declared by the plugin and used here for what they can actually do:
//! open the real pages in the user's browser, which can pass the challenge.
//!
//! LIVE, NOT ONCE-PER-SESSION
//! --------------------------
//! refreshTick() re-fetches whenever the data is older than REFRESH_INTERVAL_MS
//! (15 min), on a detached thread. The countdown itself is recomputed from the
//! stored epoch on every frame — the label is never baked at fetch time, or it
//! would freeze at whatever it said when the fetch landed.

const std = @import("std");
const dvui = @import("dvui");
const state = @import("../core/state.zig");
const logs = @import("../core/logs.zig");
const io = @import("../core/io_global.zig");
const db = @import("../core/db.zig");
const text = @import("../core/text.zig");
const theme = @import("../ui/theme.zig");
const source_config = @import("../core/source_config.zig");
const alloc = @import("../core/alloc.zig").allocator;
const pure = @import("eztv_calendar_pure.zig");

/// Re-fetch once the data is older than this. Live, not once-per-session.
pub const REFRESH_INTERVAL_MS: i64 = 15 * 60 * 1000; // 15 minutes

/// Cap on stored releases. Sized to span the whole 3-day calendar window (the
/// day before yesterday → now). It used to be 60, which together with the
/// "store full" stop rule ended the backfill after two pages — a few hours of a
/// busy feed — so the Yesterday column was usually empty. The feed runs at
/// very roughly 150-200 releases a day (estimated from torrent id spacing, not
/// measured over a day); refreshes only fetch what is new and merge
/// the older rows they already hold (pure.mergeOlder), so the store can hold
/// the whole window without re-walking it every 15 minutes.
const MAX_ENTRIES: usize = 640;

/// Rows per request. Deliberately small and NOT equal to MAX_ENTRIES.
///
/// The obvious implementation — one request with `limit=60` — does not work
/// here. The host caps what it will serve, and worse, a large response is
/// exactly what ISP DPI truncates: a limit=200 fetch was measured arriving cut
/// to 30 rows, with no error, so the calendar silently lost its older half. Many
/// small pages survive that, and paging is what lets the backfill keep going
/// until yesterday is actually covered instead of hoping one limit was enough.
const PAGE_LIMIT: usize = 30;

/// Hard bound on one backfill walk. Without it a feed whose rows are all newer
/// than the window (or a host that ignores `page` and keeps returning page 1)
/// would page forever. 16 x 30 = 480 rows reaches back roughly two and a half
/// days on a normal feed; it is only walked in full on a cold start (or after a
/// gap) — a warm refresh stops at the newest row it already holds, usually
/// after one page (pure.walkStopAt).
const MAX_PAGES: u32 = 16;

/// Response bodies run ~16 KB at limit=20; 256 KB is generous headroom. Heap,
/// never the spawned thread's stack (macOS threads get 512 KB).
const BODY_CAP: usize = 256 * 1024;

const ID_BASE: usize = 51_200; // dvui .id_extra namespace for this section

// ── Published state ──
//
// Double-buffered: the worker fills the BACK buffer, writes its count, then
// flips `front` with a release-store. The UI acquire-loads `front` and only
// ever reads the front buffer — which is never written while it is the front.
// (A single shared array would let a refresh scribble over entries the UI is
// mid-way through rendering.) The busy guard means at most one worker, so the
// back buffer is uncontended.

var bufs: [2][MAX_ENTRIES]pure.Release = std.mem.zeroes([2][MAX_ENTRIES]pure.Release);
var counts: [2]usize = .{ 0, 0 };
/// Per buffer: its walk was cut short by a failed page before reaching what it
/// needed, so the next refresh re-walks the window instead of only fetching
/// what is new (pure.walkStopAt). Written by the worker before the publish.
var truncated: [2]bool = .{ false, false };
var front = std.atomic.Value(u8).init(0);

// ── Show cards ──
//
// The rail draws one poster card per SHOW, not one row per torrent. The feed has
// neither artwork nor a TMDB id, so the worker groups releases by show and looks
// each one up. Double-buffered alongside the releases and published by the same
// `front` flip.
var card_bufs: [2][pure.MAX_SHOW_CARDS]pure.ShowCard = std.mem.zeroes([2][pure.MAX_SHOW_CARDS]pure.ShowCard);
var card_hits: [2][pure.MAX_SHOW_CARDS]pure.TvHit = std.mem.zeroes([2][pure.MAX_SHOW_CARDS]pure.TvHit);
var card_counts: [2]usize = .{ 0, 0 };

/// Poster slots, keyed by show NAME (stored in the slot's title and compared
/// with pure.sameShow — never by a hash, so two shows can't share one). Not
/// indexed by card position: the card list is rebuilt every 15 minutes and
/// shows move around, and a detached poster worker holds a pointer into
/// whichever slot it was given — reusing that slot would hand its pixel write
/// to the wrong show.
///
/// Slots ARE recycled once every slot is taken (shows rotate out of the window
/// over days), least-recently-drawn first, but only a slot that (a) was not
/// drawn this frame and (b) has no poster worker in flight. Its texture and
/// pixels are freed through poster.deinitPoster before reuse. One slot per
/// card is enough for every card on screen to keep its own, and a show on
/// several day rails shares one slot.
const POSTER_SLOTS = pure.MAX_SHOW_CARDS;
var poster_items: [POSTER_SLOTS]state.TmdbItem = std.mem.zeroes([POSTER_SLOTS]state.TmdbItem);
/// Frame stamp of each slot's last use (UI thread only).
var poster_used: [POSTER_SLOTS]u64 = std.mem.zeroes([POSTER_SLOTS]u64);
/// Bumped once per renderSection frame.
var poster_frame: u64 = 0;
/// Shared fallback when no slot can be recycled this frame. Drawn with an
/// empty poster URL, so nothing is ever fetched into it.
var no_poster: state.TmdbItem = .{};

fn posterFor(show: []const u8) *state.TmdbItem {
    for (&poster_items, 0..) |*it, i| {
        if (it.id == 0 or !pure.sameShow(it.title[0..@min(it.title_len, it.title.len)], show)) continue;
        poster_used[i] = poster_frame;
        return it;
    }
    var victim: ?usize = null;
    for (&poster_items, 0..) |*it, i| {
        if (it.id == 0) {
            victim = i;
            break;
        }
        if (it.poster_fetching or poster_used[i] == poster_frame) continue;
        if (victim == null or poster_used[i] < poster_used[victim.?]) victim = i;
    }
    const v = victim orelse return &no_poster;
    const it = &poster_items[v];
    @import("../core/poster.zig").deinitPoster(&it.poster_pixels, &it.poster_tex);
    it.* = .{};
    it.id = 1; // in use
    it.title_len = @min(show.len, it.title.len);
    @memcpy(it.title[0..it.title_len], show[0..it.title_len]);
    poster_used[v] = poster_frame;
    return it;
}

/// Show name out of a release title, via the tested SxxEyy filename parser rather
/// than a second hand-rolled one.
fn showNameOf(title: []const u8, buf: []u8) []const u8 {
    const subs = @import("subtitles_pure.zig");
    var qbuf: [256]u8 = undefined;
    const parsed = subs.parse(title, &qbuf, buf);
    if (!parsed.is_tv) return "";
    return parsed.show;
}

var loading = std.atomic.Value(bool).init(false);
/// 0 = never fetched. Set BEFORE the spawn so a failing fetch backs off for a
/// full interval instead of being retried every frame.
/// Earliest wall-clock ms at which another fetch may start. 0 = never fetched.
/// This is a DEADLINE, not "when we last fetched": a failed attempt arms a short
/// one and a successful attempt arms the full cadence, which the old
/// `last_fetch_ms + REFRESH_INTERVAL` formulation could not express.
var next_fetch_ms = std.atomic.Value(i64).init(0);

/// Retry floor after a failed fetch. See `pure.nextDelayMs` for why a failure
/// must not arm the full REFRESH_INTERVAL_MS.
const RETRY_BASE_MS: i64 = 15 * 1000;

/// Consecutive failed fetches; 0 after any success. Written by the worker,
/// read by refreshTick on the render thread → atomic.
var fail_streak = std.atomic.Value(u32).init(0);

/// Record a fetch outcome and arm the next attempt. The worker calls this on
/// EVERY exit path (via `defer`) — an attempt that returned without reporting
/// would leave the deadline at refreshTick's optimistic full-interval stamp,
/// i.e. exactly the 15-minute blackout this is here to prevent.
fn armNext(ok: bool) void {
    const streak = if (ok) 0 else fail_streak.load(.acquire) +| 1;
    fail_streak.store(streak, .release);
    const delay = pure.nextDelayMs(streak, RETRY_BASE_MS, REFRESH_INTERVAL_MS);
    next_fetch_ms.store(io.milliTimestamp() + delay, .release);
}

/// Endpoint `field` from the installed eztv plugin, or null → stay inert.
/// The returned slice points into source_config's static table; copy it before
/// handing it to a thread.
fn endpoint(field: []const u8) ?[]const u8 {
    if (!source_config.has("eztv")) return null;
    return source_config.get("eztv", field);
}

/// Local UTC offset in seconds right now, via SQLite's localtime (Zig's
/// std.time is UTC-only) — epg.localOffsetAt asks per instant and caches per
/// hour, so a DST change or a system timezone change is picked up within the
/// hour. It used to be read once and cached for the life of the process, which
/// left the day columns an hour off after a DST switch until restart. UI thread
/// only (refreshTick / renderSection).
fn localTzOffset() i64 {
    return @import("epg.zig").localOffsetAt(io.timestamp());
}

// ── Fetch ──

/// curl, not std.http: std.http SEGVs on some ISP TLS resets (see
/// tmdb_api.zig:275). Writes into a CALLER-OWNED buffer and returns the byte
/// count — it never allocates, so it cannot hand back a mis-sized heap slice.
fn curlInto(url: []const u8, buf: []u8) usize {
    // reliable-fetch routes through the DPI-bypass proxy when the user has it
    // on, so eztv resets (curl 35) get the same bypass as every other source.
    const body = @import("reliable_fetch.zig").fetch(url, buf, .{ .keep_head_on_overflow = true, .timeout_secs = 12, .impersonate = false }) orelse return 0;
    return body.len;
}

/// Carrier for the detached worker: the endpoint and the day window are copied
/// in BY VALUE before the spawn, so the thread never reads source_config's table
/// (which reload() can rewrite underneath it) and never touches the DB for the
/// timezone.
const Fetch = struct {
    var api: [640]u8 = std.mem.zeroes([640]u8);
    var api_len: usize = 0;
    /// UTC instant of the local midnight two days ago — the oldest release the
    /// calendar can display, and therefore the furthest the backfill goes.
    var window_start: i64 = 0;

    fn worker() void {
        const S = @This();
        defer loading.store(false, .release);
        // Outcome-reporting must cover every exit path, including the OOM one
        // below — hence a flag flipped on success rather than a call before
        // each `return`.
        var ok = false;
        defer armNext(ok);

        const body = alloc.alloc(u8, BODY_CAP) catch return;
        defer alloc.free(body);

        const prev_f: u8 = front.load(.acquire);
        const back: u8 = 1 - prev_f;
        // The front buffer is read-only while it is the front, so the worker
        // may read it too (the UI only ever reads it).
        const prev = bufs[prev_f][0..counts[prev_f]];
        const prev_newest: i64 = if (prev.len > 0) prev[0].released_epoch else 0;
        const stop_at = pure.walkStopAt(S.window_start, prev.len, prev_newest, truncated[prev_f]);
        const incremental = stop_at > S.window_start;

        // ── Backfill: page backwards until the window (or what we hold) is covered ──
        //
        // Page 1 is the newest. Rows are appended in feed order, so the store
        // stays newest-first and the render's day buckets do not care where a
        // page boundary fell. A page that comes back empty, or whose oldest row
        // reaches `stop_at`, ends the walk — see pure.morePages for the whole
        // stop rule.
        //
        // A mid-walk failure (curl 35 / DPI reset) keeps the pages already in
        // hand rather than discarding the lot: half a calendar beats none, and
        // armNext still schedules the short retry.
        var got: usize = 0;
        var page: u32 = 1;
        var reached = false;
        var failed_page = false;
        while (page <= MAX_PAGES) : (page += 1) {
            var url_buf: [704]u8 = undefined;
            const url = pure.buildPageUrl(S.api[0..S.api_len], PAGE_LIMIT, page, &url_buf) orelse break;

            const n = curlInto(url, body);
            // 0 bytes = the TLS connection died with no HTTP response (curl 35),
            // the common DPI failure. Stop the walk; retry in seconds.
            if (n == 0) {
                failed_page = true;
                break;
            }

            // Parse straight into the tail of the store — no per-page scratch
            // array on a thread stack (Release is large and macOS gives threads
            // 512 KB).
            const rows = pure.parseFeed(body[0..n], bufs[back][got..]);
            if (rows == 0) break;

            // Feed order is newest-first, so the last row parsed is the oldest
            // one this page carried.
            const oldest = bufs[back][got + rows - 1].released_epoch;
            got += rows;
            reached = oldest <= stop_at;

            if (!pure.morePages(rows, oldest, stop_at, got, MAX_ENTRIES, page, MAX_PAGES)) break;
        }

        if (got == 0) return; // keep whatever we already had on screen
        // An incremental refresh that died before reaching the rows already
        // held would publish only its few fresh rows (the older ones can't be
        // merged across the unknown hole) — keep the previous calendar and
        // retry soon instead.
        if (incremental and failed_page and !reached) return;
        ok = true;
        const fresh = got;

        // Keep the older rows we already held that are still in the window
        // (only when this walk bridged to them — see pure.mergeOlder).
        got = pure.mergeOlder(&bufs[back], got, prev, S.window_start);
        // Coverage is short only when a page FAILED before the walk reached its
        // stop point; then the next refresh re-walks the window. (Ending at the
        // page cap is not "short": a re-walk from the top could only get less.)
        truncated[back] = failed_page and !reached;

        // One card per show per day, newest episode each.
        const cards = pure.groupShows(bufs[back][0..got], S.window_start, &card_bufs[back], showNameOf);

        // Resolve artwork. The feed has none, so each show is looked up once. A
        // failed lookup leaves the card with an empty poster frame rather than
        // dropping it — a card with no picture beats no card.
        // With a TMDB key that is TMDB search; without one (or when TMDB finds
        // nothing) it is a Cinemeta search accepting only an exact title match.
        const key = state.app.tmdb.api_key[0..state.app.tmdb.api_key_len];
        const tmdb_api = @import("tmdb_api.zig");
        for (card_bufs[back][0..cards], 0..) |*cd, i| {
            card_hits[back][i] = .{};
            // One lookup per show, not per card and not per refresh: reuse a
            // hit from this show's card on another day, or from the previous
            // publication. Without this every 15-minute refresh re-searched
            // every show in a 3-day window.
            if (reuseHit(cd.nameSlice(), card_bufs[back][0..i], card_hits[back][0..i])) |hit| {
                card_hits[back][i] = hit;
                continue;
            }
            if (reuseHit(cd.nameSlice(), card_bufs[prev_f][0..card_counts[prev_f]], card_hits[prev_f][0..card_counts[prev_f]])) |hit| {
                card_hits[back][i] = hit;
                continue;
            }
            if (key.len > 0) {
                var qbuf: [192]u8 = undefined;
                const q = pure.encodeQuery(cd.nameSlice(), &qbuf);
                var url_buf: [256]u8 = undefined;
                if (std.fmt.bufPrint(&url_buf, "/3/search/tv?query={s}", .{q})) |path| {
                    const rn = tmdb_api.tmdbApiInto(path, key, body);
                    if (rn > 0) {
                        if (pure.firstTvResult(body[0..rn])) |hit| card_hits[back][i] = hit;
                    }
                } else |_| {}
                if (card_hits[back][i].tmdb_id != 0) continue;
            }
            card_hits[back][i] = keylessHit(cd.nameSlice(), body);
        }
        card_counts[back] = cards;

        counts[back] = got;
        front.store(back, .release); // publish LAST

        var lb: [96]u8 = undefined;
        logs.pushLog("info", "eztv", std.fmt.bufPrint(&lb, "Release calendar: {d} entries ({d} new) over {d} page(s)", .{ got, fresh, @min(page, MAX_PAGES) }) catch "Release calendar ready", false);
        state.wakeUi();
    }
};

/// A resolved artwork hit for `name` among `cards`/`hits`, or null.
fn reuseHit(name: []const u8, cards: []const pure.ShowCard, hits: []const pure.TvHit) ?pure.TvHit {
    for (cards, hits) |*c, *h| {
        if (h.tmdb_id != 0 and pure.sameShow(c.nameSlice(), name)) return h.*;
    }
    return null;
}

/// Cinemeta lookup of one show by exact title. The hit's id is the same keyless
/// catalog id the browse pages use (and its IMDb id is remembered), so opening
/// the card lands on the matching show. Empty hit when nothing matches exactly.
fn keylessHit(name: []const u8, body: []u8) pure.TvHit {
    const kl = @import("keyless_tv_pure.zig");
    const hit_alloc = @import("../core/alloc.zig").allocator;
    if (name.len == 0) return .{};
    var enc: [384]u8 = undefined;
    const q = @import("../core/http.zig").urlEncode(name, &enc);
    var path_buf: [448]u8 = undefined;
    const path = std.fmt.bufPrint(&path_buf, "/catalog/series/top/search={s}.json", .{q}) catch return .{};
    @import("../core/rate_limit.zig").acquire("cinemeta", 4.0);
    const rn = @import("tmdb_api.zig").cinemetaApiInto(path, body);
    if (rn == 0) return .{};
    var imdb_buf: [16]u8 = undefined;
    const imdb = kl.pickImdb(hit_alloc, body[0..rn], name, 0, &imdb_buf) catch return .{};
    if (imdb.len == 0) return .{};
    var hit = pure.TvHit{ .tmdb_id = @import("cinemeta_pure.zig").stableId(imdb) };
    var poster_buf: [256]u8 = undefined;
    const poster = kl.catalogPoster(hit_alloc, body[0..rn], imdb, &poster_buf) catch "";
    hit.poster_path_len = @min(poster.len, hit.poster_path.len);
    @memcpy(hit.poster_path[0..hit.poster_path_len], poster[0..hit.poster_path_len]);
    db.tvRememberImdb(hit.tmdb_id, imdb);
    return hit;
}

/// Cheap; call every frame from a render site. Kicks a background refresh when
/// the data is stale. No-op when the eztv source plugin isn't installed.
pub fn refreshTick() void {
    const api = endpoint("api") orelse return; // inert: no plugin, no fetch
    if (loading.load(.acquire)) return;

    const now = io.milliTimestamp();
    if (now < next_fetch_ms.load(.acquire)) return;

    // Copy the endpoint into the carrier BEFORE the spawn, by value: the worker
    // builds one URL per page and must not be reading source_config's table
    // while reload() can rewrite it.
    if (api.len == 0 or api.len > Fetch.api.len) return;
    @memcpy(Fetch.api[0..api.len], api);
    Fetch.api_len = api.len;
    // The day window is resolved here too — localTzOffset() reads the DB, and
    // this runs on the UI thread where that is already the case.
    Fetch.window_start = pure.threeDayWindow(io.timestamp(), localTzOffset()).start;

    loading.store(true, .release);
    // Optimistic full-interval stamp so a wedged fetch can't be re-kicked every
    // frame if `loading` is somehow missed. The worker's armNext() overwrites
    // this with the real deadline as soon as it knows the outcome.
    next_fetch_ms.store(now + REFRESH_INTERVAL_MS, .release);

    @import("../core/workers.zig").release(@import("../core/workers.zig").spawnLegacy(Fetch.worker, .{}) catch {
        loading.store(false, .release);
        return;
    });
}

// ── Render ──

/// Renders the EZTV release calendar as three local-day rails, newest first —
/// "Today (Saturday)", "Yesterday (Friday)" and the day before by its weekday
/// ("Thursday"). All three are past days: the feed's timestamps are upload
/// times, so a rail for tomorrow could never hold anything.
/// Renders NOTHING when the eztv source plugin isn't installed, or when no
/// releases have landed yet.
pub fn renderSection() void {
    // Inert check is re-run every frame: uninstalling the plugin must hide the
    // section immediately, even though a previous fetch left entries behind.
    if (!source_config.has("eztv")) return;

    const f = front.load(.acquire);
    const cn = card_counts[f];
    if (cn == 0) return; // nothing groupable yet — draw nothing rather than an empty rail
    const cards = card_bufs[f][0..cn];

    const now_s = io.timestamp();
    const tz = localTzOffset();
    const win = pure.threeDayWindow(now_s, tz);

    var sec = dvui.box(@src(), .{ .dir = .vertical }, .{
        .expand = .horizontal,
        .margin = .{ .x = 0, .y = theme.spacing.lg, .w = 0, .h = 0 },
    });
    defer sec.deinit();

    renderHeader();

    const media_card = @import("../ui/media_card.zig");
    poster_frame +%= 1;

    // Newest day first. Index = pure.TODAY / YESTERDAY / DAY_BEFORE.
    const day_order = [_]u8{ pure.TODAY, pure.YESTERDAY, pure.DAY_BEFORE };
    const day_labels = [_][]const u8{ "", "Yesterday", "Today" };

    for (day_order) |day| {
        // Day header: "Today (Saturday)", "Yesterday (Friday)", "Thursday".
        // The weekday is derived from the window's UTC start shifted into the
        // local frame, every frame — so it rolls over at local midnight without
        // a refetch.
        const day_start_local = win.start + @as(i64, @intCast(day)) * pure.SECS_PER_DAY + tz;
        const weekday = pure.weekdayName(pure.weekdayMon0(day_start_local));
        var hbuf: [48]u8 = undefined;
        const header = if (day_labels[day].len == 0)
            weekday
        else
            std.fmt.bufPrint(&hbuf, "{s} ({s})", .{ day_labels[day], weekday }) catch day_labels[day];

        _ = dvui.label(@src(), "{s}", .{header}, .{
            .id_extra = ID_BASE + 60 + day,
            .expand = .horizontal,
            .color_text = .{ .color = theme.colors.accent },
            .background = true,
            .color_fill = .{ .color = theme.colors.bg_app },
            .font = dvui.themeGet().font_body.withSize(theme.font_size.body),
            .margin = .{ .x = theme.spacing.lg, .y = theme.spacing.sm, .w = theme.spacing.lg, .h = 0 },
            .padding = .{ .x = theme.spacing.sm, .y = theme.spacing.xs, .w = theme.spacing.sm, .h = theme.spacing.xs },
        });

        // Horizontal strip of the shows that released THIS day (or a muted
        // "No releases" so the 3-day structure stays visible on a quiet day).
        var strip = dvui.scrollArea(@src(), .{ .horizontal = .auto, .vertical = .none, .horizontal_bar = .hide }, .{
            .id_extra = ID_BASE + 70 + day,
            .expand = .horizontal,
            .background = false,
            // These cards carry an action button and no progress bar; ask the
            // card for its height rather than restating it, so a change to the
            // card's chrome cannot silently start clipping this rail.
            .min_size_content = .{ .w = 10, .h = media_card.cardHeight(false, true) + 12 },
            // Height is a floor, not a ceiling — a hard max here would clip the
            // very row it is sized to show.
            .max_size_content = .{ .w = std.math.floatMax(f32), .h = std.math.floatMax(f32) },
            .padding = .{ .x = theme.spacing.md, .y = 0, .w = theme.spacing.md, .h = 0 },
        });
        defer strip.deinit();

        var row = dvui.box(@src(), .{ .dir = .horizontal }, .{ .id_extra = ID_BASE + 80 + day });
        defer row.deinit();

        var any = false;
        for (cards, 0..) |*cd, i| {
            // Bucket by the CURRENT window every frame (not the card's stored
            // fetch-time day), so the rails roll over at local midnight.
            const di = pure.dayIndexOf(cd.released_epoch, win.start) orelse continue;
            if (di != day) continue;
            any = true;
            renderReleaseCard(cd, &card_hits[f][i], i, now_s);
        }
        if (!any) {
            _ = dvui.label(@src(), "No releases", .{}, .{
                .id_extra = ID_BASE + 90 + day,
                .color_text = .{ .color = theme.colors.text_tertiary },
                .gravity_y = 0.5,
                .padding = .{ .x = theme.spacing.sm, .y = theme.spacing.sm, .w = 0, .h = 0 },
            });
        }
    }
}

/// Section title + a link out to the real calendar page (only offered when the
/// plugin declares it — never hardcoded).
fn renderHeader() void {
    var hdr = dvui.box(@src(), .{ .dir = .horizontal }, .{
        .expand = .horizontal,
        .padding = .{ .x = theme.spacing.lg, .y = 0, .w = theme.spacing.lg, .h = theme.spacing.sm },
    });
    defer hdr.deinit();

    _ = dvui.label(@src(), "Release calendar", .{}, .{
        .color_text = .{ .color = theme.colors.text_primary },
        .font = dvui.themeGet().font_body.withSize(theme.font_size.title),
        .gravity_y = 0.5,
    });

    if (endpoint("calendar")) |cal_url| {
        var link_buf: [512]u8 = undefined;
        if (cal_url.len <= link_buf.len) {
            @memcpy(link_buf[0..cal_url.len], cal_url);
            if (dvui.button(@src(), "Full calendar", .{}, .{
                .gravity_x = 1.0,
                .gravity_y = 0.5,
                .color_fill = .{ .color = theme.transparent },
                .color_fill_hover = .{ .color = theme.colors.bg_hover },
                .color_text = .{ .color = theme.colors.accent },
                .border = dvui.Rect.all(0),
                .corners = dvui.CornerRect.all(theme.radius.sm),
                .font = dvui.themeGet().font_body.withSize(theme.font_size.small),
                .padding = .{ .x = theme.spacing.sm, .y = theme.spacing.xs, .w = theme.spacing.sm, .h = theme.spacing.xs },
            })) {
                // Reuse the one process launcher (settings.openExternal) —
                // no second Child.spawn helper in the codebase.
                @import("../ui/settings.zig").openExternal(link_buf[0..cal_url.len]);
            }
        }
    }
}

/// One poster card for a release. The SAME card the Watching library draws
/// (ui/media_card.zig), so the two surfaces can't drift into looking like two
/// different apps. The feed has no artwork, so the worker resolves each show
/// against TMDB; a show it can't resolve still gets a card, with an empty
/// poster frame. "2h ago" is derived HERE, every frame, from the stored epoch —
/// so it ticks on its own without a refetch.
fn renderReleaseCard(cd: *pure.ShowCard, hit: *pure.TvHit, idx: usize, now_s: i64) void {
    const media_card = @import("../ui/media_card.zig");
    const show = cd.nameSlice();

    // TMDB poster path -> absolute URL, so the shared card has one image path
    // for every source.
    var url_buf: [320]u8 = undefined;
    var poster_url: []const u8 = "";
    if (hit.poster_path_len > 0) {
        poster_url = @import("keyless_tv_pure.zig").posterUrl(hit.posterSlice(), "", &url_buf);
    }

    // "S09E08 · 2h ago"
    var tag_buf: [16]u8 = undefined;
    const tag = pure.episodeTag(cd.season, cd.episode, &tag_buf);
    var when_buf: [32]u8 = undefined;
    const when = pure.releaseLabel(now_s, cd.released_epoch, &when_buf);
    var sub_buf: [64]u8 = undefined;
    const subtitle = std.fmt.bufPrint(&sub_buf, "{s} · {s}", .{ tag, when }) catch tag;

    // The feed's titles are not always clean UTF-8, and dvui panics on invalid
    // UTF-8 rather than rendering tofu.
    const safe_name = text.safeUtf8(show);

    const slot = posterFor(show);
    const click = media_card.render(@src(), ID_BASE + idx, slot, .{
        // The shared fallback slot never fetches (it would be every card's).
        .poster_url = if (slot == &no_poster) "" else poster_url,
        .title = safe_name,
        .subtitle = subtitle,
        .subtitle_accent = true,
        .action_label = "Watch",
    });

    if (click != .none) {
        // Resolved to a real show -> open its detail page, where Play/Track
        // already live. Unresolved -> fall back to a search for the episode.
        if (hit.tmdb_id != 0) {
            @import("tmdb.zig").openTvDetailById(hit.tmdb_id, safe_name, hit.posterSlice());
        } else {
            var q_buf: [128]u8 = undefined;
            const q = std.fmt.bufPrint(&q_buf, "{s} {s}", .{ safe_name, tag }) catch safe_name;
            @import("search.zig").setUniversalQuery(q);
            state.navigateToTab(.Search);
        }
    }
}
