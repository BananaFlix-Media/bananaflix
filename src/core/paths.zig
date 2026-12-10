const std = @import("std");
const config_path = @import("config_path_pure.zig");

/// XDG-compliant path resolution for BananaFlix (Windows: Known-Folder style —
/// %APPDATA%\bananaflix for config, %LOCALAPPDATA%\bananaflix\cache for cache).
/// Replaces all hardcoded `/home/pal/...` paths with portable alternatives.
/// All windows arms are comptime-gated so POSIX behavior (and the native
/// unit tests) are byte-identical to before.
const is_windows = @import("builtin").os.tag == .windows;

/// zig 0.16 removed getenv; wrap libc getenv returning a static slice.
fn getenv(name: [*:0]const u8) ?[]const u8 {
    const raw = std.c.getenv(name) orelse return null;
    return std.mem.span(raw);
}

/// Get the user's home directory ($HOME; %USERPROFILE% on Windows).
///
/// **Always use this instead of reading `HOME` directly.** Windows does not set
/// `HOME` — it sets `%USERPROFILE%` — so a raw `getenv("HOME")` is null there,
/// and every one of the ~40 call sites that read it did `orelse return` or
/// `orelse "/tmp"`. That is how issue #23 presented: on Windows 11 the
/// dependency and plugin install buttons did nothing at all (deps.zig and
/// plugins.zig bailed before doing any work) and the browser install logged
/// "HOME not set". Nothing failed loudly; the buttons were simply inert.
///
/// Enforced by tests/features/test_windows_portability.py.
pub fn homeDir() []const u8 {
    if (is_windows) return getenv("USERPROFILE") orelse "C:/Temp";
    return getenv("HOME") orelse "/tmp";
}

/// Deprecated internal alias — kept so the rest of this file reads unchanged.
const getHome = homeDir;

/// Windows config base: %APPDATA% (Roaming). Fallback derives from the
/// user profile so a bare env never lands us in a shared temp dir.
fn winConfigBase(buf: []u8) []const u8 {
    if (getenv("APPDATA")) |appdata| return appdata;
    return std.fmt.bufPrint(buf, "{s}/AppData/Roaming", .{getHome()}) catch "C:/Temp";
}

/// Windows cache base: %LOCALAPPDATA%.
fn winCacheBase(buf: []u8) []const u8 {
    if (getenv("LOCALAPPDATA")) |local| return local;
    return std.fmt.bufPrint(buf, "{s}/AppData/Local", .{getHome()}) catch "C:/Temp";
}

/// ~/.config/bananaflix  (or $XDG_CONFIG_HOME/bananaflix; %APPDATA%/bananaflix on Windows)
pub fn configDir(buf: []u8) []const u8 {
    const parts = config_path.resolve(
        is_windows,
        getenv("APPDATA"),
        if (is_windows) getHome() else null,
        getenv("XDG_CONFIG_HOME"),
        if (is_windows) null else getHome(),
    ) orelse return if (is_windows) "C:/Temp/bananaflix" else "/tmp/bananaflix";
    return std.fmt.bufPrint(buf, "{s}/{s}", .{ parts.base, parts.suffix }) catch
        (if (is_windows) "C:/Temp/bananaflix" else "/tmp/bananaflix");
}

/// ~/.config/bananaflix/config.tsv
pub fn configFile(buf: []u8) []const u8 {
    if (is_windows) {
        var base_buf: [512]u8 = undefined;
        return std.fmt.bufPrint(buf, "{s}/bananaflix/config.tsv", .{winConfigBase(&base_buf)}) catch "C:/Temp/bananaflix/config.tsv";
    }
    if (getenv("XDG_CONFIG_HOME")) |xdg| {
        return std.fmt.bufPrint(buf, "{s}/bananaflix/config.tsv", .{xdg}) catch "/tmp/bananaflix/config.tsv";
    }
    const home = getHome();
    return std.fmt.bufPrint(buf, "{s}/.config/bananaflix/config.tsv", .{home}) catch "/tmp/bananaflix/config.tsv";
}

/// ~/.config/bananaflix/watch_history.tsv
pub fn watchHistoryFile(buf: []u8) []const u8 {
    if (is_windows) {
        var base_buf: [512]u8 = undefined;
        return std.fmt.bufPrint(buf, "{s}/bananaflix/watch_history.tsv", .{winConfigBase(&base_buf)}) catch "C:/Temp/bananaflix_watch_history.tsv";
    }
    if (getenv("XDG_CONFIG_HOME")) |xdg| {
        return std.fmt.bufPrint(buf, "{s}/bananaflix/watch_history.tsv", .{xdg}) catch "/tmp/bananaflix_watch_history.tsv";
    }
    const home = getHome();
    return std.fmt.bufPrint(buf, "{s}/.config/bananaflix/watch_history.tsv", .{home}) catch "/tmp/bananaflix_watch_history.tsv";
}

/// ~/.cache/bananaflix/<name> (or $XDG_CACHE_HOME/bananaflix/<name>;
/// %LOCALAPPDATA%/bananaflix/cache/<name> on Windows)
pub fn cacheFile(buf: []u8, name: []const u8) []const u8 {
    if (is_windows) {
        var base_buf: [512]u8 = undefined;
        return std.fmt.bufPrint(buf, "{s}/bananaflix/cache/{s}", .{ winCacheBase(&base_buf), name }) catch "C:/Temp/bananaflix_cache";
    }
    if (getenv("XDG_CACHE_HOME")) |xdg| {
        return std.fmt.bufPrint(buf, "{s}/bananaflix/{s}", .{ xdg, name }) catch "/tmp/bananaflix_cache";
    }
    const home = getHome();
    return std.fmt.bufPrint(buf, "{s}/.cache/bananaflix/{s}", .{ home, name }) catch "/tmp/bananaflix_cache";
}

/// ~/Music/BananaFlix (music downloads dir)
pub fn musicSavePath(buf: []u8) []const u8 {
    if (getenv("XDG_MUSIC_DIR")) |m| {
        return std.fmt.bufPrint(buf, "{s}/BananaFlix", .{m}) catch "/tmp/bananaflix_music";
    }
    const home = getHome();
    return std.fmt.bufPrint(buf, "{s}/Music/BananaFlix", .{home}) catch "/tmp/bananaflix_music";
}

/// `BANANAFLIX_DOWNLOAD_DIR`, when it names a usable absolute directory. The headless
/// image sets it to its `/media` mount: with HOME=/config the fallback below put
/// downloads (and so /stream and the local library) on the config volume and
/// left `/media` unused. Relative or `..`-bearing values are ignored, so a typo
/// cannot point downloads at the working directory.
pub fn downloadDirOverride(value: ?[]const u8) ?[]const u8 {
    const raw = value orelse return null;
    if (raw.len < 2 or raw[0] != '/') return null;
    var it = std.mem.splitScalar(u8, raw, '/');
    while (it.next()) |part| if (std.mem.eql(u8, part, "..")) return null;
    return std.mem.trimEnd(u8, raw, "/");
}

/// ~/Downloads/BananaFlix (default save path), or `BANANAFLIX_DOWNLOAD_DIR`
/// (`BANANAFLIX_DOWNLOAD_DIR` is accepted as a migration alias).
pub fn defaultSavePath(buf: []u8) []const u8 {
    if (!is_windows) if (downloadDirOverride(getenv("BANANAFLIX_DOWNLOAD_DIR") orelse getenv("BANANAFLIX_DOWNLOAD_DIR"))) |dir| {
        return std.fmt.bufPrint(buf, "{s}", .{dir}) catch "/tmp/bananaflix_downloads";
    };
    const home = getHome();
    // iOS: the container root is read-only; Documents is writable and shown
    // in the Files app (UIFileSharingEnabled).
    if (comptime @import("platform_pure.zig").mobileSaveSubdir(@import("builtin").os.tag, @import("builtin").abi)) |sub| return std.fmt.bufPrint(buf, "{s}/{s}", .{ home, sub }) catch "/tmp/bananaflix_downloads";
    return std.fmt.bufPrint(buf, "{s}/Downloads/BananaFlix", .{home}) catch "/tmp/bananaflix_downloads";
}

/// ~/Videos/BananaFlix (alternative save path)
pub fn videosSavePath(buf: []u8) []const u8 {
    const home = getHome();
    return std.fmt.bufPrint(buf, "{s}/Videos/bananaflix", .{home}) catch "/tmp/bananaflix_videos";
}

// ── Household profiles (services/profiles.zig) ──
// A non-default profile keeps its own bananaflix.db + sync identity under
// <config>/profiles/<id>/. Set ONCE in coreInit before any thread or the DB
// exists, read-only afterwards — no locking needed.
var profile_dir_buf: [512]u8 = undefined;
var profile_dir_len: usize = 0;

pub fn setProfileDataDir(dir: []const u8) void {
    const n = @min(dir.len, profile_dir_buf.len);
    @memcpy(profile_dir_buf[0..n], dir[0..n]);
    profile_dir_len = n;
}

/// True when a non-default profile's data dir is active.
pub fn profileActive() bool {
    return profile_dir_len > 0;
}

/// Where the running profile's per-person data lives (bananaflix.db, sync_device):
/// the config dir itself for the default profile.
pub fn profileDataDir(buf: []u8) []const u8 {
    if (profile_dir_len > 0) {
        if (profile_dir_len > buf.len) return configDir(buf);
        @memcpy(buf[0..profile_dir_len], profile_dir_buf[0..profile_dir_len]);
        return buf[0..profile_dir_len];
    }
    return configDir(buf);
}

/// The running profile's SQLite database.
pub fn zigzagDbFile(buf: []u8) []const u8 {
    if (profile_dir_len > 0) {
        return std.fmt.bufPrint(buf, "{s}/bananaflix.db", .{profile_dir_buf[0..profile_dir_len]}) catch householdDbFile(buf);
    }
    return householdDbFile(buf);
}

/// ~/.config/bananaflix/bananaflix.db — the default profile's database, which also holds
/// household-wide tables (web accounts, paired browsers; core/household_db.zig).
pub fn householdDbFile(buf: []u8) []const u8 {
    if (is_windows) {
        var base_buf: [512]u8 = undefined;
        return std.fmt.bufPrint(buf, "{s}/bananaflix/bananaflix.db", .{winConfigBase(&base_buf)}) catch "C:/Temp/bananaflix.db";
    }
    if (getenv("XDG_CONFIG_HOME")) |xdg| {
        return std.fmt.bufPrint(buf, "{s}/bananaflix/bananaflix.db", .{xdg}) catch "/tmp/bananaflix.db";
    }
    const home = getHome();
    return std.fmt.bufPrint(buf, "{s}/.config/bananaflix/bananaflix.db", .{home}) catch "/tmp/bananaflix.db";
}

/// ~/.config/bananaflix/tmdb.db (SQLite database for TMDB data)
pub fn tmdbDbFile(buf: []u8) []const u8 {
    if (is_windows) {
        var base_buf: [512]u8 = undefined;
        return std.fmt.bufPrint(buf, "{s}/bananaflix/tmdb.db", .{winConfigBase(&base_buf)}) catch "C:/Temp/bananaflix_tmdb.db";
    }
    if (getenv("XDG_CONFIG_HOME")) |xdg| {
        return std.fmt.bufPrint(buf, "{s}/bananaflix/tmdb.db", .{xdg}) catch "/tmp/bananaflix_tmdb.db";
    }
    const home = getHome();
    return std.fmt.bufPrint(buf, "{s}/.config/bananaflix/tmdb.db", .{home}) catch "/tmp/bananaflix_tmdb.db";
}

/// Ensure the cache directory exists.
pub fn ensureCacheDir() void {
    var buf: [512]u8 = undefined;
    if (is_windows) {
        var base_buf: [512]u8 = undefined;
        const dir = std.fmt.bufPrint(&buf, "{s}/bananaflix/cache", .{winCacheBase(&base_buf)}) catch return;
        @import("io_global.zig").cwdMakePath(dir) catch {};
    } else if (getenv("XDG_CACHE_HOME")) |xdg| {
        const dir = std.fmt.bufPrint(&buf, "{s}/bananaflix", .{xdg}) catch return;
        @import("io_global.zig").cwdMakePath(dir) catch {};
    } else {
        const home = getHome();
        const dir = std.fmt.bufPrint(&buf, "{s}/.cache/bananaflix", .{home}) catch return;
        @import("io_global.zig").cwdMakePath(dir) catch {};
    }
}

// ══════════════════════════════════════════════════════════
// Legacy migration: zigzag → bananaflix and BananaFlix → bananaflix
// ══════════════════════════════════════════════════════════

fn legacyDir(buf: []u8, env: [*:0]const u8, sub: []const u8, name: []const u8) []const u8 {
    if (getenv(env)) |xdg| return std.fmt.bufPrint(buf, "{s}/{s}", .{ xdg, name }) catch "";
    const home = getHome();
    return std.fmt.bufPrint(buf, "{s}/{s}/{s}", .{ home, sub, name }) catch "";
}

fn renameDbFiles(dir: []const u8, from: []const u8, to: []const u8) void {
    const io = @import("io_global.zig");
    const sfx = [_][]const u8{ "", "-wal", "-shm", "-journal" };
    for (sfx) |s| {
        var fo: [600]u8 = undefined;
        var fnn: [600]u8 = undefined;
        const a = std.fmt.bufPrint(&fo, "{s}/{s}.db{s}", .{ dir, from, s }) catch continue;
        const b = std.fmt.bufPrint(&fnn, "{s}/{s}.db{s}", .{ dir, to, s }) catch continue;
        std.Io.Dir.renameAbsolute(a, b, io.io()) catch {};
    }
}

/// Move every entry from the legacy `old` dir into `new`, but only when `new`
/// doesn't already have it (a pre-existing BananaFlix dir always wins). When
/// `new` is absent entirely we do a fast atomic whole-dir rename. `db_from` /
/// `db_to` rename the settings database on the way in (e.g. `bananaflix` → `bananaflix`).
fn mergeDir(old: []const u8, new: []const u8, db_from: ?[]const u8, db_to: []const u8) void {
    const io = @import("io_global.zig");
    if (old.len == 0 or new.len == 0) return;
    io.cwdAccess(old, .{}) catch return; // nothing legacy to migrate

    // Fast path: BananaFlix absent → atomic rename, then fix the db name.
    if (io.cwdAccess(new, .{})) |_| {} else |_| {
        if (std.Io.Dir.renameAbsolute(old, new, io.io())) |_| {
            if (db_from) |from| renameDbFiles(new, from, db_to);
            return;
        } else |_| {}
    }

    // Merge path: BananaFlix exists → fill in only what it's missing.
    io.cwdMakePath(new) catch {};
    var dir = io.cwdOpenDir(old, .{ .iterate = true }) catch return;
    defer dir.close(io.io());
    var it = dir.iterate();
    while (it.next(io.io()) catch null) |entry| {
        var dst_name_buf: [128]u8 = undefined;
        var dst_name: []const u8 = entry.name;
        if (db_from) |from| {
            const prefix = std.fmt.bufPrint(&dst_name_buf, "{s}.db", .{from}) catch "";
            if (prefix.len > 0 and std.mem.startsWith(u8, entry.name, prefix)) {
                dst_name = std.fmt.bufPrint(&dst_name_buf, "{s}.db{s}", .{ db_to, entry.name[prefix.len..] }) catch entry.name;
            }
        }

        var np: [700]u8 = undefined;
        const n = std.fmt.bufPrint(&np, "{s}/{s}", .{ new, dst_name }) catch continue;
        if (io.cwdAccess(n, .{})) |_| continue else |_| {} // BananaFlix already has it → keep it

        var op: [700]u8 = undefined;
        const o = std.fmt.bufPrint(&op, "{s}/{s}", .{ old, entry.name }) catch continue;
        std.Io.Dir.renameAbsolute(o, n, io.io()) catch {};
    }
}

/// One-time migration of the legacy ~/.config/zigzag and ~/.config/bananaflix trees
/// into ~/.config/bananaflix (+ cache, + zigzag.db/bananaflix.db → bananaflix.db).
/// Idempotent; robust to a pre-existing BananaFlix dir. MUST run before
/// config/db are opened.
pub fn migrateLegacyDir() void {
    var ob: [512]u8 = undefined;
    var nb: [512]u8 = undefined;
    var ob2: [512]u8 = undefined;
    var nb2: [512]u8 = undefined;
    if (is_windows) {
        var wb: [512]u8 = undefined;
        var wc: [512]u8 = undefined;
        var wnb: [512]u8 = undefined;
        var wnc: [512]u8 = undefined;
        mergeDir(
            std.fmt.bufPrint(&wb, "{s}/bananaflix", .{winConfigBase(&ob)}) catch "",
            std.fmt.bufPrint(&wnb, "{s}/bananaflix", .{winConfigBase(&nb)}) catch "",
            "bananaflix",
            "bananaflix",
        );
        mergeDir(
            std.fmt.bufPrint(&wc, "{s}/bananaflix/cache", .{winCacheBase(&ob2)}) catch "",
            std.fmt.bufPrint(&wnc, "{s}/bananaflix/cache", .{winCacheBase(&nb2)}) catch "",
            null,
            "bananaflix",
        );
        return;
    }
    // BananaFlix users keep their settings, history and profiles.
    mergeDir(
        legacyDir(&ob, "XDG_CONFIG_HOME", ".config", "bananaflix"),
        legacyDir(&nb, "XDG_CONFIG_HOME", ".config", "bananaflix"),
        "bananaflix",
        "bananaflix",
    );
    mergeDir(
        legacyDir(&ob2, "XDG_CACHE_HOME", ".cache", "bananaflix"),
        legacyDir(&nb2, "XDG_CACHE_HOME", ".cache", "bananaflix"),
        null,
        "bananaflix",
    );
    // The legacy `zigzag` app never shipped on Windows.
    var zb: [512]u8 = undefined;
    var znb: [512]u8 = undefined;
    mergeDir(
        legacyDir(&zb, "XDG_CONFIG_HOME", ".config", "zigzag"),
        legacyDir(&znb, "XDG_CONFIG_HOME", ".config", "bananaflix"),
        "zigzag",
        "bananaflix",
    );
    var zc: [512]u8 = undefined;
    var znc: [512]u8 = undefined;
    mergeDir(
        legacyDir(&zc, "XDG_CACHE_HOME", ".cache", "zigzag"),
        legacyDir(&znc, "XDG_CACHE_HOME", ".cache", "bananaflix"),
        null,
        "bananaflix",
    );
}

// ══════════════════════════════════════════════════════════
// Tests
// ══════════════════════════════════════════════════════════

test "configDir contains bananaflix" {
    var buf: [512]u8 = undefined;
    const dir = configDir(&buf);
    try std.testing.expect(std.mem.endsWith(u8, dir, "/bananaflix"));
    try std.testing.expect(dir.len > 5); // not just "/bananaflix"
}

test "configFile ends with config.tsv" {
    var buf: [512]u8 = undefined;
    const path = configFile(&buf);
    try std.testing.expect(std.mem.endsWith(u8, path, "/bananaflix/config.tsv"));
}

test "watchHistoryFile ends with watch_history.tsv" {
    var buf: [512]u8 = undefined;
    const path = watchHistoryFile(&buf);
    try std.testing.expect(std.mem.endsWith(u8, path, "watch_history.tsv"));
}

test "cacheFile includes name" {
    var buf: [512]u8 = undefined;
    const path = cacheFile(&buf, "asr_output.wav");
    try std.testing.expect(std.mem.endsWith(u8, path, "asr_output.wav"));
    try std.testing.expect(std.mem.indexOf(u8, path, "bananaflix") != null);
}

test "defaultSavePath contains Downloads" {
    var buf: [512]u8 = undefined;
    const path = defaultSavePath(&buf);
    try std.testing.expect(std.mem.indexOf(u8, path, "Downloads") != null or
        std.mem.indexOf(u8, path, "bananaflix") != null);
}

test "BANANAFLIX_DOWNLOAD_DIR: absolute paths win, relative or traversal values are ignored" {
    // Regression: the headless image mounted /media but downloads landed in
    // $HOME/Downloads/bananaflix on the /config volume.
    try std.testing.expectEqualStrings("/media", downloadDirOverride("/media").?);
    try std.testing.expectEqualStrings("/media/library", downloadDirOverride("/media/library/").?);
    try std.testing.expect(downloadDirOverride(null) == null);
    try std.testing.expect(downloadDirOverride("") == null);
    try std.testing.expect(downloadDirOverride("/") == null);
    try std.testing.expect(downloadDirOverride("media") == null);
    try std.testing.expect(downloadDirOverride("/media/../etc") == null);
}

test "videosSavePath contains Videos" {
    var buf: [512]u8 = undefined;
    const path = videosSavePath(&buf);
    try std.testing.expect(std.mem.indexOf(u8, path, "Videos") != null or
        std.mem.indexOf(u8, path, "bananaflix") != null);
}

test "profile data dir overrides the db path only when set" {
    var a: [512]u8 = undefined;
    var b: [512]u8 = undefined;
    try std.testing.expectEqualStrings(householdDbFile(&a), zigzagDbFile(&b));
    setProfileDataDir("/tmp/bananaflix-test/profiles/00000000000000aa");
    defer profile_dir_len = 0;
    try std.testing.expectEqualStrings("/tmp/bananaflix-test/profiles/00000000000000aa/bananaflix.db", zigzagDbFile(&b));
    try std.testing.expectEqualStrings("/tmp/bananaflix-test/profiles/00000000000000aa", profileDataDir(&b));
    try std.testing.expect(std.mem.endsWith(u8, householdDbFile(&a), "/bananaflix.db"));
}

test "small buffer falls back safely" {
    var tiny: [4]u8 = undefined;
    const path = configDir(&tiny);
    // Should return the platform's static fallback (the Windows arm mirrors
    // the POSIX /tmp/bananaflix with C:/Temp/bananaflix).
    const expected = if (@import("builtin").os.tag == .windows) "C:/Temp/bananaflix" else "/tmp/bananaflix";
    try std.testing.expectEqualStrings(expected, path);
}
