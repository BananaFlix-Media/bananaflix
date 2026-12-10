//! Copy-paste setup text for connecting coding agents to BananaFlix's MCP server.
//!
//! Pure string building so the Settings page and the tests share one
//! implementation: the page shows whatever these return, and a bad quote here
//! would hand the user a command that silently fails in their shell.

const std = @import("std");

/// `<exe_dir>/bananaflix-mcp` (`.exe` on Windows). Null when it does not fit.
pub fn mcpBinaryPath(buf: []u8, exe_dir: []const u8, windows: bool) ?[]const u8 {
    const sep: []const u8 = if (windows) "\\" else "/";
    const name: []const u8 = if (windows) "bananaflix-mcp.exe" else "bananaflix-mcp";
    return std.fmt.bufPrint(buf, "{s}{s}{s}", .{ exe_dir, sep, name }) catch null;
}

fn needsShellQuote(path: []const u8) bool {
    for (path) |c| {
        if (!(std.ascii.isAlphanumeric(c) or c == '/' or c == '.' or c == '_' or c == '-' or c == '~' or c == ':' or c == '\\')) return true;
    }
    return false;
}

/// `claude mcp add bananaflix -- <path>`; the path is single-quoted when it holds
/// spaces or shell metacharacters. A single quote in the path cannot be quoted
/// portably, so that returns null rather than a command that runs something else.
pub fn claudeCommand(buf: []u8, mcp_path: []const u8) ?[]const u8 {
    if (std.mem.indexOfScalar(u8, mcp_path, '\'') != null) return null;
    if (needsShellQuote(mcp_path)) {
        return std.fmt.bufPrint(buf, "claude mcp add bananaflix -- '{s}'", .{mcp_path}) catch null;
    }
    return std.fmt.bufPrint(buf, "claude mcp add bananaflix -- {s}", .{mcp_path}) catch null;
}

fn writeEscaped(w: *std.Io.Writer, s: []const u8, quote: u8) std.Io.Writer.Error!void {
    for (s) |c| {
        if (c == '\\' or c == quote) try w.writeByte('\\');
        try w.writeByte(c);
    }
}

/// Codex `~/.codex/config.toml` block (TOML basic string).
pub fn codexToml(buf: []u8, mcp_path: []const u8) ?[]const u8 {
    var w = std.Io.Writer.fixed(buf);
    w.writeAll("[mcp_servers.bananaflix]\ncommand = \"") catch return null;
    writeEscaped(&w, mcp_path, '"') catch return null;
    w.writeAll("\"\n") catch return null;
    return w.buffered();
}

/// Generic `mcpServers` JSON for any other client.
pub fn jsonConfig(buf: []u8, mcp_path: []const u8) ?[]const u8 {
    var w = std.Io.Writer.fixed(buf);
    w.writeAll("{\"mcpServers\":{\"bananaflix\":{\"command\":\"") catch return null;
    writeEscaped(&w, mcp_path, '"') catch return null;
    w.writeAll("\"}}}") catch return null;
    return w.buffered();
}

/// `mcpServers` JSON that starts `bananaflix-mcp` with extra arguments (each a plain
/// token, no quotes or backslashes). Used for unattended runs.
pub fn jsonConfigWithArgs(buf: []u8, mcp_path: []const u8, args: []const []const u8) ?[]const u8 {
    var w = std.Io.Writer.fixed(buf);
    w.writeAll("{\"mcpServers\":{\"bananaflix\":{\"command\":\"") catch return null;
    writeEscaped(&w, mcp_path, '"') catch return null;
    w.writeAll("\",\"args\":[") catch return null;
    for (args, 0..) |arg, i| {
        if (std.mem.indexOfAny(u8, arg, "\"\\\n") != null) return null;
        if (i > 0) w.writeAll(",") catch return null;
        w.print("\"{s}\"", .{arg}) catch return null;
    }
    w.writeAll("]}}}") catch return null;
    return w.buffered();
}

/// Where `bananaflix-mcp` appends its audit log.
pub fn auditLogPath(buf: []u8, config_dir: []const u8) ?[]const u8 {
    return std.fmt.bufPrint(buf, "{s}/mcp-audit.jsonl", .{config_dir}) catch null;
}

test "binary path joins per platform" {
    var b: [64]u8 = undefined;
    try std.testing.expectEqualStrings("/opt/bananaflix/bananaflix-mcp", mcpBinaryPath(&b, "/opt/bananaflix", false).?);
    try std.testing.expectEqualStrings("C:\\BananaFlix\\bananaflix-mcp.exe", mcpBinaryPath(&b, "C:\\BananaFlix", true).?);
    var tiny: [4]u8 = undefined;
    try std.testing.expect(mcpBinaryPath(&tiny, "/opt/bananaflix", false) == null);
}

test "claude command quotes unsafe paths and refuses embedded quotes" {
    var b: [128]u8 = undefined;
    try std.testing.expectEqualStrings("claude mcp add bananaflix -- /usr/bin/bananaflix-mcp", claudeCommand(&b, "/usr/bin/bananaflix-mcp").?);
    try std.testing.expectEqualStrings("claude mcp add bananaflix -- '/Users/a b/BananaFlix.app/bananaflix-mcp'", claudeCommand(&b, "/Users/a b/BananaFlix.app/bananaflix-mcp").?);
    try std.testing.expect(claudeCommand(&b, "/tmp/it's/bananaflix-mcp") == null);
    try std.testing.expectEqualStrings("claude mcp add bananaflix -- '/tmp/$(rm)/bananaflix-mcp'", claudeCommand(&b, "/tmp/$(rm)/bananaflix-mcp").?);
}

test "codex and json escape backslashes and quotes" {
    var b: [160]u8 = undefined;
    try std.testing.expectEqualStrings("[mcp_servers.bananaflix]\ncommand = \"/usr/bin/bananaflix-mcp\"\n", codexToml(&b, "/usr/bin/bananaflix-mcp").?);
    try std.testing.expectEqualStrings("[mcp_servers.bananaflix]\ncommand = \"C:\\\\BananaFlix\\\\bananaflix-mcp.exe\"\n", codexToml(&b, "C:\\BananaFlix\\bananaflix-mcp.exe").?);
    try std.testing.expectEqualStrings("{\"mcpServers\":{\"bananaflix\":{\"command\":\"C:\\\\BananaFlix\\\\bananaflix-mcp.exe\"}}}", jsonConfig(&b, "C:\\BananaFlix\\bananaflix-mcp.exe").?);
    var parsed = try std.json.parseFromSlice(std.json.Value, std.testing.allocator, jsonConfig(&b, "/a \"b\"/bananaflix-mcp").?, .{});
    defer parsed.deinit();
    try std.testing.expectEqualStrings("/a \"b\"/bananaflix-mcp", parsed.value.object.get("mcpServers").?.object.get("bananaflix").?.object.get("command").?.string);
}

test "audit path" {
    var b: [64]u8 = undefined;
    try std.testing.expectEqualStrings("/home/u/.config/bananaflix/mcp-audit.jsonl", auditLogPath(&b, "/home/u/.config/bananaflix").?);
}

test "json config with args lists them and refuses quotes" {
    var b: [256]u8 = undefined;
    try std.testing.expectEqualStrings(
        "{\"mcpServers\":{\"bananaflix\":{\"command\":\"/x/bananaflix-mcp\",\"args\":[\"--deny-prefix\",\"agent_task\"]}}}",
        jsonConfigWithArgs(&b, "/x/bananaflix-mcp", &.{ "--deny-prefix", "agent_task" }).?,
    );
    try std.testing.expect(jsonConfigWithArgs(&b, "/x", &.{"a\"b"}) == null);
}
