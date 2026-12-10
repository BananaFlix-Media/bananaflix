//! Stable, versioned public API facade.
//!
//! BananaFlix keeps the inherited core routes working (`/api/status`,
//! `/api/unified_search`, …) and exposes a documented `/api/v1/*` contract on
//! top of them. The facade deliberately forwards to the existing handlers
//! instead of duplicating behaviour: permissions and validation stay in one
//! place, and the version bump documents a promise rather than a fork.
//!
//! Route mapping is exact for leaf operations and prefix-based for domains
//! that already have sub-routes (`/v1/anime/...` → `/anime/...`).

const std = @import("std");

pub const version = "1";

pub const Mapping = struct { v1: []const u8, core: []const u8 };

/// Leaf operations promoted to the v1 contract.
pub const exact = [_]Mapping{
    .{ .v1 = "/status", .core = "/status" },
    .{ .v1 = "/catalog/search", .core = "/unified_search" },
    .{ .v1 = "/catalog/search/preview", .core = "/unified_search/preview" },
    .{ .v1 = "/catalog/search/cancel", .core = "/unified_search/cancel" },
    .{ .v1 = "/catalog/home", .core = "/home" },
    .{ .v1 = "/catalog/recommendations", .core = "/recommendations" },
    .{ .v1 = "/catalog/calendar", .core = "/calendar" },
    .{ .v1 = "/library", .core = "/library" },
    .{ .v1 = "/library/watched", .core = "/library/watched" },
    .{ .v1 = "/library/sync", .core = "/library/sync" },
    .{ .v1 = "/history", .core = "/history" },
    .{ .v1 = "/queue", .core = "/queue" },
    .{ .v1 = "/search", .core = "/search" },
    .{ .v1 = "/collections", .core = "/collections" },
    .{ .v1 = "/live-tv", .core = "/livetv" },
    .{ .v1 = "/anime", .core = "/anime" },
    .{ .v1 = "/music", .core = "/music" },
    .{ .v1 = "/podcasts", .core = "/podcasts" },
    .{ .v1 = "/sources", .core = "/plugins" },
    .{ .v1 = "/plugins", .core = "/plugins" },
    .{ .v1 = "/profiles", .core = "/profiles" },
    .{ .v1 = "/localization", .core = "/i18n" },
};

/// Domains whose sub-routes are already stable.
pub const prefixes = [_]Mapping{
    .{ .v1 = "/anime/", .core = "/anime/" },
    .{ .v1 = "/music/", .core = "/music/" },
    .{ .v1 = "/podcasts/", .core = "/podcasts/" },
    .{ .v1 = "/live-tv/", .core = "/livetv/" },
    .{ .v1 = "/sources/", .core = "/plugins/" },
    .{ .v1 = "/plugins/", .core = "/plugins/" },
    .{ .v1 = "/profiles/", .core = "/profiles/" },
    .{ .v1 = "/localization/", .core = "/i18n/" },
    .{ .v1 = "/library/", .core = "/library/" },
    .{ .v1 = "/queue/", .core = "/queue/" },

};

pub fn isMeta(path: []const u8) bool {
    return std.mem.eql(u8, path, "/v1/meta") or std.mem.eql(u8, path, "/v1/meta/");
}

/// Returns the core path for a v1 path, or null when the route is unknown.
/// Prefix routes are written into `buf`; exact routes point at static data.
pub fn rewrite(path: []const u8, buf: []u8) ?[]const u8 {
    if (!std.mem.startsWith(u8, path, "/v1/")) return null;
    const rest = path[3..]; // keep the leading slash: "/catalog/search"
    for (exact) |m| if (std.mem.eql(u8, rest, m.v1)) return m.core;
    for (prefixes) |m| if (std.mem.startsWith(u8, rest, m.v1)) {
        const tail = rest[m.v1.len..];
        if (tail.len == 0) return m.core;
        return std.fmt.bufPrint(buf, "{s}{s}", .{ m.core, tail }) catch null;
    };
    return null;
}

/// Stable discovery document. Keep this JSON backward compatible; add fields,
/// never repurpose them. The app version is injected from build metadata.
pub fn metaJson(buf: []u8, app_version: []const u8) ![]const u8 {
    return std.fmt.bufPrint(
        buf,
        \\{{"name":"BananaFlix","apiVersion":"{s}","appVersion":"{s}",
        \\"core":{{"name":"OpalPlayer","baseline":"0.9.10"}},
        \\"auth":{{"scheme":"Bearer","tokenFile":"api.token","loopbackOnlyByDefault":true}},
        \\"domains":["catalog","library","history","queue","search","collections","live-tv","anime","music","podcasts","sources","plugins","profiles","localization"],
        \\"links":{{"openapi":"https://github.com/salemnopturn/bananaflix/blob/main/api/openapi/v1.json","legacy":"/api"}}}}
    , .{ version, app_version });
}

pub const unknown = "{\"error\":\"unknown API v1 route\",\"apiVersion\":\"1\"}";

test "exact routes rewrite to core paths" {
    var buf: [256]u8 = undefined;
    try std.testing.expectEqualStrings("/unified_search", rewrite("/v1/catalog/search", &buf).?);
    var buf2: [256]u8 = undefined;
    try std.testing.expectEqualStrings("/plugins", rewrite("/v1/sources", &buf2).?);
    var buf3: [256]u8 = undefined;
    try std.testing.expectEqualStrings("/status", rewrite("/v1/status", &buf3).?);
}

test "prefix routes preserve the tail" {
    var buf: [256]u8 = undefined;
    try std.testing.expectEqualStrings("/anime/episodes", rewrite("/v1/anime/episodes", &buf).?);
    var buf2: [256]u8 = undefined;
    try std.testing.expectEqualStrings("/plugins/install", rewrite("/v1/plugins/install", &buf2).?);
    var buf3: [256]u8 = undefined;
    try std.testing.expectEqualStrings("/livetv/guide", rewrite("/v1/live-tv/guide", &buf3).?);
}

test "unknown and legacy paths are not silently rewritten" {
    var buf: [256]u8 = undefined;
    try std.testing.expect(rewrite("/v1/nope", &buf) == null);
    try std.testing.expect(rewrite("/api/status", &buf) == null);
    try std.testing.expect(rewrite("/v1", &buf) == null);
}

test "meta advertises its version" {
    var buf: [2048]u8 = undefined;
    const json = try metaJson(&buf, "0.10.0");
    try std.testing.expect(std.mem.indexOf(u8, json, "\"apiVersion\":\"1\"") != null);
    try std.testing.expect(std.mem.indexOf(u8, json, "\"appVersion\":\"0.10.0\"") != null);
    try std.testing.expect(std.mem.indexOf(u8, json, "\"name\":\"BananaFlix\"") != null);
}

test "meta path detection" {
    try std.testing.expect(isMeta("/v1/meta"));
    try std.testing.expect(isMeta("/v1/meta/"));
    try std.testing.expect(!isMeta("/v1/meta/extra"));
}
