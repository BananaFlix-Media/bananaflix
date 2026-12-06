//! Home "This week" release calendar — the pure, unit-tested half.
//!
//! Sources (all public APIs; no scraping):
//!   - TVmaze `/schedule?country=XX&date=D` (broadcast) and `/schedule/web?date=D`
//!     (streaming) — every episode airing that day with an absolute
//!     `airstamp`, the show's popularity `weight`, network, IMDb id and poster.
//!   - TMDB `/3/discover/movie` with a release-date window (only with a key).
//!
//! The impure half (release_calendar.zig) fetches, caches and publishes; this
//! file parses, places items on the viewer's LOCAL calendar days, ranks them
//! (the viewer's own shows first, then popularity), collapses several episodes
//! of one show on one day into a single row, and formats labels.

const std = @import("std");

pub const Kind = enum(u8) { episode, movie };

/// Days shown: yesterday, today and the next five days.
pub const DAYS: usize = 7;
/// First day of the window relative to today.
pub const FIRST_OFFSET: i64 = -1;
/// Popularity floor for shows the viewer does not track (TVmaze weight 0-100).
/// The raw schedule lists every regional and filler programme.
pub const MIN_WEIGHT: u8 = 70;
/// Rows kept per day after ranking.
pub const PER_DAY: usize = 40;

pub const Item = struct {
    kind: Kind = .episode,
    title: [96]u8 = @splat(0),
    title_len: usize = 0,
    /// Episode name (episodes) — empty for movies.
    subtitle: [96]u8 = @splat(0),
    subtitle_len: usize = 0,
    season: u16 = 0,
    number: u16 = 0,
    /// Absolute air time (UTC seconds) when `timed`; for date-only items
    /// (movies) the date's UTC midnight and `local_day` is authoritative.
    air_epoch: i64 = 0,
    timed: bool = false,
    /// Local calendar day (days since 1970-01-01 in the viewer's time zone).
    local_day: i64 = 0,
    network: [40]u8 = @splat(0),
    network_len: usize = 0,
    streaming: bool = false,
    weight: u8 = 0,
    image: [200]u8 = @splat(0),
    image_len: usize = 0,
    imdb: [16]u8 = @splat(0),
    imdb_len: usize = 0,
    /// TVmaze show id (episodes) or TMDB movie id (movies).
    source_id: i32 = 0,
    /// The viewer watches this show (in their TV library).
    tracked: bool = false,
    /// Further episodes of the same show collapsed into this row that day.
    extra: u16 = 0,
    /// Daily news / talk / sports programming — a schedule, not a release.
    /// Kept only when the viewer tracks the show.
    filler: bool = false,

    pub fn titleSlice(self: *const Item) []const u8 {
        return self.title[0..self.title_len];
    }
    pub fn subtitleSlice(self: *const Item) []const u8 {
        return self.subtitle[0..self.subtitle_len];
    }
    pub fn networkSlice(self: *const Item) []const u8 {
        return self.network[0..self.network_len];
    }
    pub fn imageSlice(self: *const Item) []const u8 {
        return self.image[0..self.image_len];
    }
    pub fn imdbSlice(self: *const Item) []const u8 {
        return self.imdb[0..self.imdb_len];
    }
};

fn setField(dst: []u8, len: *usize, src: []const u8) void {
    // Never cut a UTF-8 sequence in half: back off to a boundary.
    var n = @min(src.len, dst.len);
    while (n > 0 and n < src.len and (src[n] & 0xC0) == 0x80) n -= 1;
    @memcpy(dst[0..n], src[0..n]);
    len.* = n;
}

// ══════════════════════════════════════════════════════════
// Dates
// ══════════════════════════════════════════════════════════

/// Days since 1970-01-01 for a proleptic Gregorian date (Howard Hinnant).
pub fn daysFromCivil(y_in: i64, m: i64, d: i64) i64 {
    const y = if (m <= 2) y_in - 1 else y_in;
    const era = @divFloor(y, 400);
    const yoe = y - era * 400;
    const mp = if (m > 2) m - 3 else m + 9;
    const doy = @divFloor(153 * mp + 2, 5) + d - 1;
    const doe = yoe * 365 + @divFloor(yoe, 4) - @divFloor(yoe, 100) + doy;
    return era * 146097 + doe - 719468;
}

pub const Civil = struct { y: i64, m: u8, d: u8 };

pub fn civilFromDays(z_in: i64) Civil {
    const z = z_in + 719468;
    const era = @divFloor(z, 146097);
    const doe = z - era * 146097;
    const yoe = @divFloor(doe - @divFloor(doe, 1460) + @divFloor(doe, 36524) - @divFloor(doe, 146096), 365);
    const doy = doe - (365 * yoe + @divFloor(yoe, 4) - @divFloor(yoe, 100));
    const mp = @divFloor(5 * doy + 2, 153);
    const d = doy - @divFloor(153 * mp + 2, 5) + 1;
    const m = if (mp < 10) mp + 3 else mp - 9;
    return .{ .y = yoe + era * 400 + @as(i64, if (m <= 2) 1 else 0), .m = @intCast(m), .d = @intCast(d) };
}

fn digits(s: []const u8) ?i64 {
    if (s.len == 0) return null;
    var v: i64 = 0;
    for (s) |c| {
        if (c < '0' or c > '9') return null;
        v = v * 10 + (c - '0');
    }
    return v;
}

/// "YYYY-MM-DD" → days since epoch.
pub fn parseDate(s: []const u8) ?i64 {
    if (s.len < 10 or s[4] != '-' or s[7] != '-') return null;
    const y = digits(s[0..4]) orelse return null;
    const m = digits(s[5..7]) orelse return null;
    const d = digits(s[8..10]) orelse return null;
    if (m < 1 or m > 12 or d < 1 or d > 31) return null;
    return daysFromCivil(y, m, d);
}

/// ISO-8601 "YYYY-MM-DDTHH:MM[:SS][Z|±HH:MM]" → UTC seconds.
pub fn parseIso(s: []const u8) ?i64 {
    const day = parseDate(s) orelse return null;
    if (s.len < 16 or (s[10] != 'T' and s[10] != ' ') or s[13] != ':') return null;
    const hh = digits(s[11..13]) orelse return null;
    const mm = digits(s[14..16]) orelse return null;
    var i: usize = 16;
    var ss: i64 = 0;
    if (i + 3 <= s.len and s[i] == ':') {
        ss = digits(s[i + 1 .. i + 3]) orelse return null;
        i += 3;
    }
    if (hh > 23 or mm > 59 or ss > 60) return null;
    var offset: i64 = 0;
    if (i < s.len and (s[i] == '+' or s[i] == '-')) {
        if (i + 6 > s.len or s[i + 3] != ':') return null;
        const oh = digits(s[i + 1 .. i + 3]) orelse return null;
        const om = digits(s[i + 4 .. i + 6]) orelse return null;
        offset = (oh * 3600 + om * 60) * @as(i64, if (s[i] == '-') -1 else 1);
    }
    return day * 86400 + hh * 3600 + mm * 60 + ss - offset;
}

/// Local calendar day of an instant, given the viewer's UTC offset.
pub fn localDayOf(utc: i64, tz_offset: i64) i64 {
    return @divFloor(utc + tz_offset, 86400);
}

pub fn ymd(day: i64, buf: []u8) []const u8 {
    const c = civilFromDays(day);
    return std.fmt.bufPrint(buf, "{d:0>4}-{d:0>2}-{d:0>2}", .{ @as(u64, @intCast(@max(0, c.y))), c.m, c.d }) catch buf[0..0];
}

const WEEKDAYS = [_][]const u8{ "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun" };
const MONTHS = [_][]const u8{ "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" };

/// Monday = 0. 1970-01-01 was a Thursday.
pub fn weekdayMon0(day: i64) usize {
    return @intCast(@mod(day + 3, 7));
}

/// Short weekday for a day chip ("Thu").
pub fn weekdayLabel(day: i64) []const u8 {
    return WEEKDAYS[weekdayMon0(day)];
}

/// "Today" / "Tomorrow" / "Yesterday", else "Thu".
pub fn relativeLabel(day: i64, today: i64) []const u8 {
    return switch (day - today) {
        -1 => "Yesterday",
        0 => "Today",
        1 => "Tomorrow",
        else => weekdayLabel(day),
    };
}

/// "Dec 8" for a chip's second line.
pub fn monthDay(day: i64, buf: []u8) []const u8 {
    const c = civilFromDays(day);
    return std.fmt.bufPrint(buf, "{s} {d}", .{ MONTHS[c.m - 1], c.d }) catch buf[0..0];
}

/// Local "21:00" for a timed item.
pub fn clock(utc: i64, tz_offset: i64, buf: []u8) []const u8 {
    const secs: u64 = @intCast(@mod(utc + tz_offset, 86400));
    return std.fmt.bufPrint(buf, "{d:0>2}:{d:0>2}", .{ secs / 3600, (secs % 3600) / 60 }) catch buf[0..0];
}

// ══════════════════════════════════════════════════════════
// Parsing
// ══════════════════════════════════════════════════════════

const Value = std.json.Value;

fn str(obj: std.json.ObjectMap, key: []const u8) ?[]const u8 {
    const v = obj.get(key) orelse return null;
    return if (v == .string) v.string else null;
}

fn int(obj: std.json.ObjectMap, key: []const u8) ?i64 {
    const v = obj.get(key) orelse return null;
    return switch (v) {
        .integer => |i| i,
        .float => |f| if (std.math.isFinite(f)) @intFromFloat(f) else null,
        else => null,
    };
}

fn object(obj: std.json.ObjectMap, key: []const u8) ?std.json.ObjectMap {
    const v = obj.get(key) orelse return null;
    return if (v == .object) v.object else null;
}

fn clampU16(v: ?i64) u16 {
    return @intCast(std.math.clamp(v orelse 0, 0, std.math.maxInt(u16)));
}

/// TVmaze show types that air daily rather than "release" episodes.
pub fn isFillerType(t: []const u8) bool {
    for ([_][]const u8{ "News", "Talk Show", "Sports" }) |f| {
        if (std.ascii.eqlIgnoreCase(t, f)) return true;
    }
    return false;
}

/// Parse a TVmaze schedule array (broadcast `show` or streaming
/// `_embedded.show` shape) into `out`. Returns items written. Entries without
/// an airstamp or show name are skipped. `tz_offset` places each episode on
/// the viewer's local day.
pub fn parseTvmazeSchedule(gpa: std.mem.Allocator, body: []const u8, streaming: bool, tz_offset: i64, out: []Item) usize {
    var parsed = std.json.parseFromSlice(Value, gpa, body, .{}) catch return 0;
    defer parsed.deinit();
    if (parsed.value != .array) return 0;
    var n: usize = 0;
    for (parsed.value.array.items) |ev| {
        if (n >= out.len) break;
        if (ev != .object) continue;
        const ep = ev.object;
        const show = object(ep, "show") orelse blk: {
            const emb = object(ep, "_embedded") orelse break :blk null;
            break :blk object(emb, "show");
        } orelse continue;
        const name = str(show, "name") orelse continue;
        const stamp = parseIso(str(ep, "airstamp") orelse continue) orelse continue;

        var it: Item = .{ .kind = .episode, .streaming = streaming, .timed = true, .air_epoch = stamp };
        it.local_day = localDayOf(stamp, tz_offset);
        setField(&it.title, &it.title_len, name);
        if (str(ep, "name")) |en| setField(&it.subtitle, &it.subtitle_len, en);
        it.season = clampU16(int(ep, "season"));
        it.number = clampU16(int(ep, "number"));
        it.weight = @intCast(std.math.clamp(int(show, "weight") orelse 0, 0, 100));
        it.filler = isFillerType(str(show, "type") orelse "");
        it.source_id = @intCast(std.math.clamp(int(show, "id") orelse 0, 0, std.math.maxInt(i32)));
        const channel = object(show, "network") orelse object(show, "webChannel");
        if (channel) |ch| if (str(ch, "name")) |nm| setField(&it.network, &it.network_len, nm);
        if (object(show, "image")) |img| {
            if (str(img, "medium") orelse str(img, "original")) |u| setField(&it.image, &it.image_len, u);
        }
        if (object(show, "externals")) |ext| if (str(ext, "imdb")) |id| {
            if (id.len <= it.imdb.len) setField(&it.imdb, &it.imdb_len, id);
        };
        out[n] = it;
        n += 1;
    }
    return n;
}

/// Parse TMDB `/discover/movie` results. Movies are date-only: their local
/// day IS the release date.
pub fn parseTmdbMovies(gpa: std.mem.Allocator, body: []const u8, out: []Item) usize {
    var parsed = std.json.parseFromSlice(Value, gpa, body, .{}) catch return 0;
    defer parsed.deinit();
    if (parsed.value != .object) return 0;
    const results = parsed.value.object.get("results") orelse return 0;
    if (results != .array) return 0;
    var n: usize = 0;
    for (results.array.items) |rv| {
        if (n >= out.len) break;
        if (rv != .object) continue;
        const r = rv.object;
        const title = str(r, "title") orelse continue;
        const day = parseDate(str(r, "release_date") orelse continue) orelse continue;
        var it: Item = .{ .kind = .movie, .timed = false, .local_day = day, .air_epoch = day * 86400 };
        setField(&it.title, &it.title_len, title);
        it.source_id = @intCast(std.math.clamp(int(r, "id") orelse 0, 0, std.math.maxInt(i32)));
        // TMDB popularity is unbounded; ~100 is already a widely covered film.
        const pop: f64 = if (r.get("popularity")) |p| switch (p) {
            .float => |f| f,
            .integer => |i| @floatFromInt(i),
            else => 0,
        } else 0;
        it.weight = @intFromFloat(std.math.clamp(pop, 0, 100));
        if (str(r, "poster_path")) |p| {
            var buf: [200]u8 = undefined;
            const url = std.fmt.bufPrint(&buf, "https://image.tmdb.org/t/p/w185{s}", .{p}) catch "";
            setField(&it.image, &it.image_len, url);
        }
        out[n] = it;
        n += 1;
    }
    return n;
}

// ══════════════════════════════════════════════════════════
// Ranking
// ══════════════════════════════════════════════════════════

/// Case- and punctuation-insensitive show key ("Rick.and.Morty" == "rick and morty").
pub fn nameKey(name: []const u8) u64 {
    var h = std.hash.Fnv1a_64.init();
    for (name) |c| {
        if (std.ascii.isAlphanumeric(c) or c >= 0x80) h.update(&.{std.ascii.toLower(c)});
    }
    return h.final();
}

fn trackedHas(tracked: []const u64, key: u64) bool {
    for (tracked) |t| if (t == key) return true;
    return false;
}

fn before(_: void, a: Item, b: Item) bool {
    if (a.local_day != b.local_day) return a.local_day < b.local_day;
    if (a.tracked != b.tracked) return a.tracked;
    if (a.weight != b.weight) return a.weight > b.weight;
    if (a.air_epoch != b.air_epoch) return a.air_epoch < b.air_epoch;
    return std.mem.order(u8, a.titleSlice(), b.titleSlice()) == .lt;
}

/// Turn raw parsed items into the published calendar, in place. Keeps days
/// [first_day, first_day + DAYS); marks tracked shows; drops low-popularity
/// untracked episodes; collapses one show's several episodes on a day into
/// its earliest (counting the rest in `extra`); orders each day tracked-first
/// then by popularity; caps each day at PER_DAY. Returns the new count.
pub fn finalize(items: []Item, first_day: i64, tracked: []const u64) usize {
    var n: usize = 0;
    for (items) |it_in| {
        var it = it_in;
        if (it.local_day < first_day or it.local_day >= first_day + @as(i64, DAYS)) continue;
        it.tracked = it.kind == .episode and trackedHas(tracked, nameKey(it.titleSlice()));
        if (!it.tracked and it.kind == .episode and (it.weight < MIN_WEIGHT or it.filler)) continue;
        items[n] = it;
        n += 1;
    }
    var list = items[0..n];

    // Collapse: same kind + show + day → keep the earliest airing.
    std.mem.sort(Item, list, {}, struct {
        fn lt(_: void, a: Item, b: Item) bool {
            if (a.local_day != b.local_day) return a.local_day < b.local_day;
            const ka = nameKey(a.titleSlice());
            const kb = nameKey(b.titleSlice());
            if (ka != kb) return ka < kb;
            return a.air_epoch < b.air_epoch;
        }
    }.lt);
    var w: usize = 0;
    for (list) |it| {
        if (w > 0) {
            const prev = &list[w - 1];
            if (prev.local_day == it.local_day and prev.kind == it.kind and nameKey(prev.titleSlice()) == nameKey(it.titleSlice())) {
                prev.extra +|= 1;
                continue;
            }
        }
        list[w] = it;
        w += 1;
    }
    list = list[0..w];

    std.mem.sort(Item, list, {}, before);

    // Per-day cap.
    var out: usize = 0;
    var day: i64 = std.math.minInt(i64);
    var in_day: usize = 0;
    for (list) |it| {
        if (it.local_day != day) {
            day = it.local_day;
            in_day = 0;
        }
        if (in_day >= PER_DAY) continue;
        in_day += 1;
        list[out] = it;
        out += 1;
    }
    return out;
}

/// Items per window day (index 0 = first_day), for the day chips.
pub fn dayCounts(items: []const Item, first_day: i64) [DAYS]u16 {
    var counts: [DAYS]u16 = @splat(0);
    for (items) |it| {
        const d = it.local_day - first_day;
        if (d >= 0 and d < DAYS) counts[@intCast(d)] +|= 1;
    }
    return counts;
}

/// Tracked items per window day (for the accent dot on a chip).
pub fn trackedCounts(items: []const Item, first_day: i64) [DAYS]u16 {
    var counts: [DAYS]u16 = @splat(0);
    for (items) |it| {
        if (!it.tracked) continue;
        const d = it.local_day - first_day;
        if (d >= 0 and d < DAYS) counts[@intCast(d)] +|= 1;
    }
    return counts;
}

/// "S02E05" (or "S02E05 +2" when episodes were collapsed).
pub fn episodeCode(it: *const Item, buf: []u8) []const u8 {
    if (it.kind != .episode or (it.season == 0 and it.number == 0)) return buf[0..0];
    if (it.extra > 0) return std.fmt.bufPrint(buf, "S{d:0>2}E{d:0>2} +{d}", .{ it.season, it.number, it.extra }) catch buf[0..0];
    return std.fmt.bufPrint(buf, "S{d:0>2}E{d:0>2}", .{ it.season, it.number }) catch buf[0..0];
}

// ══════════════════════════════════════════════════════════
// Tests
// ══════════════════════════════════════════════════════════

const testing = std.testing;

const BROADCAST_FIXTURE =
    \\[{"id":1,"name":"Pilot","season":1,"number":1,"airdate":"2026-12-06","airtime":"21:00",
    \\  "airstamp":"2026-12-07T02:00:00+00:00","runtime":60,
    \\  "show":{"id":10,"name":"Big Drama","weight":98,"network":{"name":"HBO"},
    \\          "externals":{"imdb":"tt1234567"},"image":{"medium":"https://static.tvmaze.com/a.jpg"}}},
    \\ {"id":2,"name":"Second","season":1,"number":2,"airstamp":"2026-12-07T03:00:00+00:00",
    \\  "show":{"id":10,"name":"Big Drama","weight":98,"network":{"name":"HBO"}}},
    \\ {"id":3,"name":"Filler","season":3,"number":4,"airstamp":"2026-12-07T01:00:00+00:00",
    \\  "show":{"id":11,"name":"Local News","weight":12,"network":{"name":"KXYZ"}}},
    \\ {"id":4,"name":"Mine","season":2,"number":5,"airstamp":"2026-12-07T04:00:00+00:00",
    \\  "show":{"id":12,"name":"Rick and Morty","weight":40,"network":null,"webChannel":{"name":"Max"}}},
    \\ {"id":6,"name":"Tonight","season":9,"number":1,"airstamp":"2026-12-07T02:30:00+00:00",
    \\  "show":{"id":14,"name":"Evening Bulletin","type":"News","weight":99,"network":{"name":"NBC"}}},
    \\ {"id":5,"name":"No stamp","show":{"id":13,"name":"Broken"}}]
;

const WEB_FIXTURE =
    \\[{"id":9,"name":"Drop","season":1,"number":8,"airstamp":"2026-12-07T08:00:00+00:00",
    \\  "_embedded":{"show":{"id":20,"name":"Stream Hit","weight":90,"webChannel":{"name":"Netflix"}}}}]
;

test "ISO airstamps honour their offset" {
    try testing.expectEqual(@as(i64, 1796608800), parseIso("2026-12-07T02:00:00+00:00").?);
    try testing.expectEqual(parseIso("2026-12-07T02:00:00+00:00").?, parseIso("2026-12-06T21:00-05:00").?);
    try testing.expectEqual(parseIso("2026-12-07T02:00:00Z").?, parseIso("2026-12-07T02:00:00+00:00").?);
    try testing.expect(parseIso("2026-12-07") == null);
    try testing.expect(parseIso("garbage") == null);
}

test "civil date round trip and weekdays" {
    const d = parseDate("2026-12-06").?;
    const c = civilFromDays(d);
    try testing.expectEqual(@as(i64, 2026), c.y);
    try testing.expectEqual(@as(u8, 12), c.m);
    try testing.expectEqual(@as(u8, 6), c.d);
    try testing.expectEqualStrings("Sun", weekdayLabel(d));
    try testing.expectEqualStrings("Thu", weekdayLabel(0)); // 1970-01-01
    var buf: [16]u8 = undefined;
    try testing.expectEqualStrings("2026-12-06", ymd(d, &buf));
    try testing.expectEqualStrings("Dec 6", monthDay(d, &buf));
    try testing.expectEqualStrings("Today", relativeLabel(d, d));
    try testing.expectEqualStrings("Yesterday", relativeLabel(d - 1, d));
    try testing.expectEqualStrings("Tomorrow", relativeLabel(d + 1, d));
    try testing.expectEqualStrings("Tue", relativeLabel(d + 2, d));
}

test "episodes land on the viewer's local day" {
    var out: [8]Item = undefined;
    // New York viewer (UTC-5): 02:00Z on the 7th is 21:00 on the 6th.
    const n = parseTvmazeSchedule(testing.allocator, BROADCAST_FIXTURE, false, -5 * 3600, &out);
    try testing.expectEqual(@as(usize, 5), n); // the stamp-less entry is skipped
    try testing.expect(out[4].filler); // "News" type
    try testing.expectEqual(parseDate("2026-12-06").?, out[0].local_day);
    var buf: [8]u8 = undefined;
    try testing.expectEqualStrings("21:00", clock(out[0].air_epoch, -5 * 3600, &buf));
    try testing.expectEqualStrings("HBO", out[0].networkSlice());
    try testing.expectEqualStrings("tt1234567", out[0].imdbSlice());
    try testing.expectEqualStrings("Max", out[3].networkSlice()); // webChannel fallback
    // Kolkata viewer (UTC+5:30): the same airing is on the 7th.
    const k = parseTvmazeSchedule(testing.allocator, BROADCAST_FIXTURE, false, 19800, &out);
    try testing.expect(k > 0);
    try testing.expectEqual(parseDate("2026-12-07").?, out[0].local_day);
}

test "streaming schedule uses the embedded show" {
    var out: [4]Item = undefined;
    const n = parseTvmazeSchedule(testing.allocator, WEB_FIXTURE, true, 0, &out);
    try testing.expectEqual(@as(usize, 1), n);
    try testing.expectEqualStrings("Stream Hit", out[0].titleSlice());
    try testing.expectEqualStrings("Netflix", out[0].networkSlice());
    try testing.expect(out[0].streaming);
}

test "malformed bodies parse to nothing" {
    var out: [4]Item = undefined;
    try testing.expectEqual(@as(usize, 0), parseTvmazeSchedule(testing.allocator, "not json", false, 0, &out));
    try testing.expectEqual(@as(usize, 0), parseTvmazeSchedule(testing.allocator, "{\"a\":1}", false, 0, &out));
    try testing.expectEqual(@as(usize, 0), parseTmdbMovies(testing.allocator, "[]", &out));
}

test "TMDB movies are placed on their release date" {
    const body =
        \\{"results":[{"id":55,"title":"Space Film","release_date":"2026-12-09","popularity":250.5,"poster_path":"/p.jpg"},
        \\            {"id":56,"title":"Undated"}]}
    ;
    var out: [4]Item = undefined;
    const n = parseTmdbMovies(testing.allocator, body, &out);
    try testing.expectEqual(@as(usize, 1), n);
    try testing.expectEqual(Kind.movie, out[0].kind);
    try testing.expectEqual(parseDate("2026-12-09").?, out[0].local_day);
    try testing.expectEqual(@as(u8, 100), out[0].weight);
    try testing.expectEqualStrings("https://image.tmdb.org/t/p/w185/p.jpg", out[0].imageSlice());
}

test "finalize: tracked first, filler dropped, same-day episodes collapsed" {
    var items: [8]Item = undefined;
    var n = parseTvmazeSchedule(testing.allocator, BROADCAST_FIXTURE, false, 0, &items);
    const first = parseDate("2026-12-06").?;
    const tracked = [_]u64{nameKey("rick.and.morty")};
    n = finalize(items[0..n], first, &tracked);
    // Big Drama (2 eps → 1 row), Rick and Morty (tracked despite weight 40);
    // Local News (weight 12) and Evening Bulletin (News type) are gone.
    try testing.expectEqual(@as(usize, 2), n);
    try testing.expectEqualStrings("Rick and Morty", items[0].titleSlice());
    try testing.expect(items[0].tracked);
    try testing.expectEqualStrings("Big Drama", items[1].titleSlice());
    try testing.expectEqual(@as(u16, 1), items[1].extra);
    try testing.expectEqual(@as(u16, 1), items[1].number); // earliest episode kept
    var buf: [16]u8 = undefined;
    try testing.expectEqualStrings("S01E01 +1", episodeCode(&items[1], &buf));
    const counts = dayCounts(items[0..n], first);
    try testing.expectEqual(@as(u16, 2), counts[1]);
    try testing.expectEqual(@as(u16, 1), trackedCounts(items[0..n], first)[1]);
}

test "finalize drops days outside the window" {
    var items = [_]Item{ .{ .local_day = 100, .weight = 99 }, .{ .local_day = 107, .weight = 99 }, .{ .local_day = 99, .weight = 99 } };
    items[0].title_len = 1;
    items[0].title[0] = 'a';
    items[1].title_len = 1;
    items[1].title[0] = 'b';
    items[2].title_len = 1;
    items[2].title[0] = 'c';
    try testing.expectEqual(@as(usize, 1), finalize(&items, 100, &.{}));
    try testing.expectEqualStrings("a", items[0].titleSlice());
}

test "name keys ignore case and punctuation" {
    try testing.expectEqual(nameKey("Rick and Morty"), nameKey("rick.and.morty"));
    try testing.expectEqual(nameKey("Grey's Anatomy"), nameKey("greys anatomy"));
    try testing.expect(nameKey("Severance") != nameKey("Succession"));
}

test "long UTF-8 titles are cut on a character boundary" {
    var it: Item = .{};
    // 60 × U+00E9 (2 bytes each) = 120 bytes, longer than the 96-byte field.
    var long: [120]u8 = undefined;
    for (0..60) |i| long[i * 2 ..][0..2].* = .{ 0xC3, 0xA9 };
    setField(&it.title, &it.title_len, &long);
    try testing.expect(it.title_len <= it.title.len);
    try testing.expect(std.unicode.utf8ValidateSlice(it.titleSlice()));
}
