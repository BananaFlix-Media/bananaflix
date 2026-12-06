//! Title-bar Now Playing: a live status pill + a hover card with a live preview.
//!
//! Pill (shown whenever a player holds media):
//!   - animated equalizer bars while playing, a pause glyph while paused, a
//!     spinner glyph while loading; the title beside it when there's room.
//!   - left-click opens the player page; right-click toggles pause.
//! Hover card (after a short hover, off the player page):
//!   - the live video frame (or cover art for audio), title, subtitle,
//!     progress / LIVE, transport (-10s, play/pause, +10s), open-player, and a
//!     close button that stops playback.
//! The player grid isn't drawn on other pages, so the card drives frame
//! upload itself through grid.pumpFrame while it is open.

const std = @import("std");
const dvui = @import("dvui");
const icons = @import("icons");
const theme = @import("theme.zig");
const components = @import("components.zig");
const state = @import("../core/state.zig");
const player = @import("../player/player.zig");
const c = @import("../core/c.zig");
const wrap = @import("color_compat.zig").wrap;
const footer_pure = @import("footer_pure.zig");
const text = @import("../core/text.zig");

const OPEN_DELAY_MS: i64 = 280;
const CLOSE_GRACE_MS: i64 = 240;
const CARD_W: f32 = 320;
const MEDIA_H: f32 = 180;
const PILL_TITLE_MAX: f32 = 180;

var hover_since_ms: i64 = 0;
var last_inside_ms: i64 = 0;
var card_open = false;
var pill_rect: dvui.Rect.Physical = .{};
var card_rect: dvui.Rect.Physical = .{};

// Display title, refreshed at most twice a second (it can consult mpv).
var title_buf: [256]u8 = undefined;
var title_len: usize = 0;
var title_at_ms: i64 = 0;
var title_player: usize = std.math.maxInt(usize);

fn hasMedia(p: *const player.MediaPlayer) bool {
    return p.current_url_len > 0 or p.current_torrent_id >= 0 or p.is_loading;
}

/// The player the pill speaks for: the active one if it holds media, else the
/// first that does.
fn target() ?struct { p: *player.MediaPlayer, idx: usize } {
    const items = state.app.players.items;
    if (state.app.active_player_idx < items.len and hasMedia(items[state.app.active_player_idx]))
        return .{ .p = items[state.app.active_player_idx], .idx = state.app.active_player_idx };
    for (items, 0..) |p, i| if (hasMedia(p)) return .{ .p = p, .idx = i };
    return null;
}

fn displayTitle(p: *player.MediaPlayer, idx: usize, now_ms: i64) []const u8 {
    if (idx != title_player or now_ms - title_at_ms > 500 or title_len == 0) {
        var raw: [256]u8 = undefined;
        var t = p.playbackDisplayTitle(&raw);
        if (t.len == 0) t = if (p.np_title_len > 0) p.np_title[0..p.np_title_len] else "Now playing";
        title_len = text.safeUtf8Buf(t, &title_buf).len;
        title_at_ms = now_ms;
        title_player = idx;
    }
    return title_buf[0..title_len];
}

fn mouseIn(r: dvui.Rect.Physical) bool {
    const x = state.app.last_mouse_x;
    const y = state.app.last_mouse_y;
    return r.w > 0 and x >= r.x and x <= r.x + r.w and y >= r.y and y <= r.y + r.h;
}

fn mpvCmd(p: *player.MediaPlayer, cmd: [*:0]const u8) void {
    _ = c.mpv.mpv_command_string(p.mpv_ctx, cmd);
}

/// Title-bar pill. Draw inside the title bar's trailing group.
pub fn render(compact: bool) void {
    const t = target() orelse {
        card_open = false;
        hover_since_ms = 0;
        return;
    };
    const p = t.p;
    const now_ms = @import("../core/io_global.zig").milliTimestamp();
    const snap = p.playbackSnapshot();
    const loading = p.is_loading and p.texture == null;
    const playing = !snap.paused and !loading;
    const on_player = state.app.router.current == .player;

    var hovered = false;
    var pill = dvui.box(@src(), .{ .dir = .horizontal }, .{
        .background = true,
        .corners = dvui.CornerRect.all(theme.radius.pill),
        .padding = .{ .x = 8, .y = 4, .w = if (compact) 8 else 10, .h = 4 },
        .margin = .{ .x = 4, .w = 2 },
        .gravity_y = 0.5,
        .min_size_content = .{ .h = 18 },
    });
    @import("titlebar.zig").markNoDrag(pill.data().borderRectScale().r);
    pill_rect = pill.data().borderRectScale().r;

    // Right-click: pause / resume without leaving the page.
    for (dvui.events()) |*e| {
        if (!dvui.eventMatchSimple(e, pill.data())) continue;
        if (e.evt == .mouse and e.evt.mouse.action == .press and e.evt.mouse.button == .right) {
            e.handle(@src(), pill.data());
            p.togglePause();
        }
    }
    const clicked = dvui.clicked(pill.data(), .{ .hovered = &hovered });
    pill.data().options.color_fill = wrap(if (hovered or card_open) theme.colors.bg_hover else if (playing) theme.colors.accent_dim else theme.colors.bg_elevated);
    pill.drawBackground();

    if (playing) {
        eqBars(now_ms);
        components.animatedRefresh(90_000);
    } else {
        dvui.icon(@src(), "np-state", if (loading) icons.tvg.lucide.@"loader-circle" else icons.tvg.lucide.pause, .{}, .{
            .min_size_content = .{ .w = 14, .h = 14 },
            .max_size_content = .{ .w = 14, .h = 14 },
            .color_text = wrap(theme.colors.text_secondary),
            .gravity_y = 0.5,
        });
    }
    if (!compact) {
        const title = displayTitle(p, t.idx, now_ms);
        const font = dvui.themeGet().font_body.withSize(theme.font_size.small);
        var end: usize = title.len;
        _ = font.textSizeEx(title, .{ .max_width = @max(0, PILL_TITLE_MAX - font.textSizeEx("…", .{}).w), .end_idx = &end });
        var clipped: [256]u8 = undefined;
        _ = dvui.label(@src(), "{s}", .{footer_pure.compactTitle(&clipped, title, end)}, .{
            .font = font,
            .color_text = wrap(if (playing) theme.colors.text_primary else theme.colors.text_secondary),
            .gravity_y = 0.5,
            .margin = .{ .x = 6 },
        });
    }
    pill.deinit();
    if (clicked) {
        card_open = false;
        state.app.router.navigate(.player);
    }
    if (on_player) {
        // The player page already shows everything the card would.
        card_open = false;
        hover_since_ms = 0;
        if (hovered) components.tip(@src(), pill.data().*, "Right-click to pause or resume");
        return;
    }

    // Hover intent: open after a short dwell, stay while over pill or card.
    const in_pill = mouseIn(pill_rect);
    const in_card = card_open and mouseIn(card_rect);
    if (in_pill) {
        if (hover_since_ms == 0) hover_since_ms = now_ms;
        if (now_ms - hover_since_ms >= OPEN_DELAY_MS) card_open = true;
    } else hover_since_ms = 0;
    if (in_pill or in_card) last_inside_ms = now_ms;
    if (card_open and now_ms - last_inside_ms > CLOSE_GRACE_MS) card_open = false;
    if ((in_pill and !card_open) or (card_open and !in_pill and !in_card)) components.pollRefresh(50_000);

    if (card_open) renderCard(p, t.idx, snap, now_ms);
}

/// Three bars bouncing at different rates, bottom-aligned in a 14×14 box.
fn eqBars(now_ms: i64) void {
    var box = dvui.box(@src(), .{ .dir = .horizontal }, .{
        .min_size_content = .{ .w = 14, .h = 14 },
        .max_size_content = .{ .w = 14, .h = 14 },
        .gravity_y = 0.5,
    });
    defer box.deinit();
    const t: f32 = @as(f32, @floatFromInt(@mod(now_ms, 100_000))) / 1000.0;
    const rates = [_]f32{ 7.1, 9.7, 5.3 };
    const phases = [_]f32{ 0.0, 1.7, 3.1 };
    for (rates, phases, 0..) |rate, phase, i| {
        const h = 4.0 + 10.0 * (0.5 + 0.5 * @sin(t * rate + phase));
        var bar = dvui.box(@src(), .{}, .{
            .id_extra = i,
            .min_size_content = .{ .w = 3, .h = h },
            .max_size_content = .{ .w = 3, .h = h },
            .background = true,
            .color_fill = wrap(theme.colors.accent),
            .corners = dvui.CornerRect.all(1),
            .gravity_y = 1.0,
            .margin = .{ .x = if (i == 0) 0 else 2 },
        });
        bar.deinit();
    }
}

fn renderCard(p: *player.MediaPlayer, idx: usize, snap: anytype, now_ms: i64) void {
    const anchor: dvui.Point.Physical = .{ .x = pill_rect.x + pill_rect.w, .y = pill_rect.y + pill_rect.h + 6 };
    var fw: dvui.FloatingWidget = undefined;
    fw.init(@src(), .{ .from = anchor, .from_gravity_x = 0.0, .from_gravity_y = 1.0 }, .{
        .min_size_content = .{ .w = CARD_W },
        .max_size_content = .{ .w = CARD_W, .h = std.math.floatMax(f32) },
        .background = true,
        .color_fill = wrap(theme.colors.bg_elevated),
        .color_border = wrap(theme.colors.border_subtle),
        .border = dvui.Rect.all(1),
        .corners = dvui.CornerRect.all(theme.radius.lg),
        .box_shadow = theme.elevation.sm(),
    });
    defer fw.deinit();
    card_rect = fw.data().borderRectScale().r;

    var col = dvui.box(@src(), .{ .dir = .vertical }, .{ .expand = .horizontal });
    defer col.deinit();

    // ── Media: live frame, cover art, or glyph — with a close button on top ──
    {
        var media = dvui.overlay(@src(), .{
            .expand = .horizontal,
            .min_size_content = .{ .w = CARD_W, .h = MEDIA_H },
            .max_size_content = .{ .w = CARD_W, .h = MEDIA_H },
            .background = true,
            .color_fill = wrap(theme.video_letterbox),
            .corners = .{ .tl = .theme(theme.radius.lg), .tr = .theme(theme.radius.lg), .bl = .square, .br = .square },
        });
        defer media.deinit();
        const has_video = !p.cached_vid_no and (p.mpv_gl != null or p.texture != null);
        if (has_video and p.mpv_gl != null) _ = @import("grid.zig").pumpFrame(p, media.data().contentRectScale().r, .fit);
        if (has_video and p.texture != null) {
            const tex = p.texture.?;
            const fit = @import("../player/playback_snapshot_pure.zig").frameSize(
                .{ .width = @floatFromInt(tex.width), .height = @floatFromInt(tex.height) },
                .{ .width = CARD_W, .height = MEDIA_H },
                .fit,
            );
            _ = dvui.image(@src(), .{ .source = .{ .texture = tex }, .shrink = .none }, .{
                .min_size_content = .{ .w = fit.width, .h = fit.height },
                .max_size_content = .{ .w = fit.width, .h = fit.height },
                .gravity_x = 0.5,
                .gravity_y = 0.5,
            });
        } else {
            p.tickNowPlayingArt();
            const art = p.np_art_tex orelse p.thumb_texture;
            if (art) |tex| {
                _ = dvui.image(@src(), .{ .source = .{ .texture = tex }, .shrink = .ratio }, .{
                    .expand = .ratio,
                    .gravity_x = 0.5,
                    .gravity_y = 0.5,
                    .padding = dvui.Rect.all(theme.spacing.md),
                });
            } else {
                dvui.icon(@src(), "np-art", if (p.cached_vid_no) icons.tvg.lucide.music else icons.tvg.lucide.film, .{}, .{
                    .min_size_content = .{ .w = 40, .h = 40 },
                    .gravity_x = 0.5,
                    .gravity_y = 0.5,
                    .color_text = wrap(theme.colors.text_tertiary),
                });
            }
        }
        if (p.is_loading and p.texture == null) {
            _ = dvui.label(@src(), "Loading…", .{}, .{
                .gravity_x = 0.5,
                .gravity_y = 0.85,
                .color_text = wrap(theme.colors.text_secondary),
                .font = dvui.themeGet().font_body.withSize(theme.font_size.small),
            });
        }
        // Close = stop and remove this player (same path as the player's X).
        var wd: dvui.WidgetData = undefined;
        if (dvui.buttonIcon(@src(), "np-card-close", icons.tvg.lucide.x, .{}, .{}, .{
            .data_out = &wd,
            .gravity_x = 1.0,
            .gravity_y = 0.0,
            .margin = dvui.Rect.all(6),
            .padding = dvui.Rect.all(5),
            .min_size_content = .{ .w = 14, .h = 14 },
            .max_size_content = .{ .w = 14, .h = 14 },
            .corners = dvui.CornerRect.all(theme.radius.pill),
            .border = dvui.Rect.all(0),
            .color_fill = wrap(theme.colors.scrim),
            .color_fill_hover = wrap(theme.colors.danger),
            .color_text = wrap(.{ .r = 255, .g = 255, .b = 255, .a = 255 }),
        })) {
            state.app.pending_remove_player_idx = @intCast(idx);
            card_open = false;
        }
        components.tip(@src(), wd, "Stop and close");
    }

    // ── Text + progress + transport ──
    var body = dvui.box(@src(), .{ .dir = .vertical }, .{
        .expand = .horizontal,
        .padding = .{ .x = theme.spacing.md, .y = theme.spacing.sm, .w = theme.spacing.md, .h = theme.spacing.sm },
    });
    defer body.deinit();

    const title = displayTitle(p, idx, now_ms);
    const tfont = dvui.themeGet().font_body.withSize(theme.font_size.subtitle).withWeight(.bold);
    var end: usize = title.len;
    _ = tfont.textSizeEx(title, .{ .max_width = @max(0, CARD_W - 2 * theme.spacing.md - tfont.textSizeEx("…", .{}).w), .end_idx = &end });
    var clipped: [256]u8 = undefined;
    _ = dvui.label(@src(), "{s}", .{footer_pure.compactTitle(&clipped, title, end)}, .{
        .font = tfont,
        .color_text = wrap(theme.colors.text_primary),
    });
    if (p.np_subtitle_len > 0) {
        var sb: [192]u8 = undefined;
        _ = dvui.label(@src(), "{s}", .{text.safeUtf8Buf(p.np_subtitle[0..p.np_subtitle_len], &sb)}, .{
            .font = dvui.themeGet().font_body.withSize(theme.font_size.small),
            .color_text = wrap(theme.colors.text_tertiary),
        });
    }

    // Progress: a bar + times, or LIVE for live / unbounded streams.
    const live = p.playback_origin == .live or snap.duration <= 0;
    {
        var prow = dvui.box(@src(), .{ .dir = .horizontal }, .{ .expand = .horizontal, .margin = .{ .y = theme.spacing.sm } });
        defer prow.deinit();
        if (live) {
            var dot = dvui.box(@src(), .{}, .{
                .min_size_content = .{ .w = 6, .h = 6 },
                .max_size_content = .{ .w = 6, .h = 6 },
                .background = true,
                .color_fill = wrap(theme.colors.danger),
                .corners = dvui.CornerRect.all(3),
                .gravity_y = 0.5,
                .margin = .{ .w = 5 },
            });
            dot.deinit();
            _ = dvui.label(@src(), "LIVE", .{}, .{
                .font = dvui.themeGet().font_body.withSize(theme.font_size.small).withWeight(.bold),
                .color_text = wrap(theme.colors.danger),
                .gravity_y = 0.5,
            });
        } else {
            const frac: f32 = @floatCast(std.math.clamp(snap.time_pos / snap.duration, 0, 1));
            var track = dvui.box(@src(), .{}, .{
                .expand = .horizontal,
                .min_size_content = .{ .h = 4 },
                .max_size_content = .{ .w = std.math.floatMax(f32), .h = 4 },
                .background = true,
                .color_fill = wrap(theme.colors.bg_hover),
                .corners = dvui.CornerRect.all(2),
                .gravity_y = 0.5,
                .margin = .{ .w = theme.spacing.sm },
            });
            {
                const tw = track.data().contentRect().w;
                var fill = dvui.box(@src(), .{}, .{
                    .min_size_content = .{ .w = tw * frac, .h = 4 },
                    .max_size_content = .{ .w = tw * frac, .h = 4 },
                    .background = true,
                    .color_fill = wrap(theme.colors.accent),
                    .corners = dvui.CornerRect.all(2),
                });
                fill.deinit();
            }
            track.deinit();
            var a: [16]u8 = undefined;
            var b: [16]u8 = undefined;
            _ = dvui.label(@src(), "{s} / {s}", .{
                footer_pure.formatTime(&a, @intFromFloat(@max(0, snap.time_pos))),
                footer_pure.formatTime(&b, @intFromFloat(@max(0, snap.duration))),
            }, .{
                .font = dvui.themeGet().font_body.withSize(theme.font_size.small),
                .color_text = wrap(theme.colors.text_tertiary),
                .gravity_y = 0.5,
            });
        }
    }

    // Transport.
    {
        var row = dvui.box(@src(), .{ .dir = .horizontal }, .{ .expand = .horizontal, .margin = .{ .y = theme.spacing.xs } });
        defer row.deinit();
        if (!live and cardButton(@src(), icons.tvg.lucide.@"rotate-ccw", "Back 10 seconds", false)) mpvCmd(p, "seek -10");
        if (cardButton(@src(), if (snap.paused) icons.tvg.lucide.play else icons.tvg.lucide.pause, if (snap.paused) "Play" else "Pause", true)) p.togglePause();
        if (!live and cardButton(@src(), icons.tvg.lucide.@"rotate-cw", "Forward 10 seconds", false)) mpvCmd(p, "seek 10");
        {
            var sp = dvui.box(@src(), .{}, .{ .expand = .horizontal });
            sp.deinit();
        }
        if (cardButton(@src(), icons.tvg.lucide.@"maximize-2", "Open player", false)) {
            card_open = false;
            state.app.router.navigate(.player);
        }
    }
    if (!live) components.pollRefresh(500_000); // progress ticks
}

fn cardButton(src: std.builtin.SourceLocation, icon: []const u8, tip_text: []const u8, primary: bool) bool {
    var wd: dvui.WidgetData = undefined;
    const clicked = dvui.buttonIcon(src, tip_text, icon, .{}, .{}, .{
        .data_out = &wd,
        .padding = dvui.Rect.all(if (primary) 8 else 6),
        .min_size_content = .{ .w = if (primary) 16 else 15, .h = if (primary) 16 else 15 },
        .max_size_content = .{ .w = if (primary) 16 else 15, .h = if (primary) 16 else 15 },
        .corners = dvui.CornerRect.all(theme.radius.pill),
        .border = dvui.Rect.all(0),
        .margin = .{ .w = 4 },
        .gravity_y = 0.5,
        .color_fill = wrap(if (primary) theme.colors.accent else theme.transparent),
        .color_fill_hover = wrap(if (primary) theme.colors.accent_hover else theme.colors.bg_hover),
        .color_text = wrap(if (primary) theme.colors.text_on_accent else theme.colors.text_secondary),
    });
    components.tip(src, wd, tip_text);
    return clicked;
}

/// Test hook: whether the hover card is open.
pub fn cardOpenForTest() bool {
    return card_open;
}

/// Test hook: force the card open (native screenshot of the hover state).
pub fn openCardForTest() void {
    card_open = true;
    last_inside_ms = std.math.maxInt(i64) / 2;
}
