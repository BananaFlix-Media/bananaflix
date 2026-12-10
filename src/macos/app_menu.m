// Native macOS menu bar for the SDL window. SDL only installs the application
// and Window menus, so build the complete desktop menu after the window exists.

#import <AppKit/AppKit.h>
#include <pthread.h>
#include <SDL2/SDL.h>
#include <SDL2/SDL_syswm.h>

enum {
    BANANAFLIX_MENU_NONE = 0,
    BANANAFLIX_MENU_OPEN = 1,
    BANANAFLIX_MENU_SETTINGS = 2,
    BANANAFLIX_MENU_HOME = 3,
    BANANAFLIX_MENU_SEARCH = 4,
    BANANAFLIX_MENU_BROWSE = 5,
    BANANAFLIX_MENU_PLAY_PAUSE = 6,
    BANANAFLIX_MENU_SEEK_BACK = 7,
    BANANAFLIX_MENU_SEEK_FORWARD = 8,
    BANANAFLIX_MENU_FULLSCREEN = 9,
    BANANAFLIX_MENU_ABOUT = 10,
    BANANAFLIX_MENU_NEW_BROWSER_TAB = 11,
    BANANAFLIX_MENU_CLOSE = 12,
};

#define BANANAFLIX_MENU_QUEUE_CAP 16
static pthread_mutex_t g_menu_lock = PTHREAD_MUTEX_INITIALIZER;
static int g_menu_queue[BANANAFLIX_MENU_QUEUE_CAP];
static int g_menu_head = 0;
static int g_menu_count = 0;
static void (*g_menu_wake)(void);
void bananaflix_app_menu_set_wake(void (*wake)(void)) { pthread_mutex_lock(&g_menu_lock); g_menu_wake = wake; pthread_mutex_unlock(&g_menu_lock); }
static BOOL g_browser_context;
void bananaflix_app_menu_browser_context(int active) { g_browser_context = active != 0; }
void bananaflix_app_close_window(void) { [NSApp.keyWindow performClose:nil]; }

static void bananaflix_menu_push(int action) {
    pthread_mutex_lock(&g_menu_lock);
    if (g_menu_count == BANANAFLIX_MENU_QUEUE_CAP) {
        g_menu_head = (g_menu_head + 1) % BANANAFLIX_MENU_QUEUE_CAP;
        g_menu_count--;
    }
    g_menu_queue[(g_menu_head + g_menu_count) % BANANAFLIX_MENU_QUEUE_CAP] = action;
    g_menu_count++;
    void (*wake)(void) = g_menu_wake;
    pthread_mutex_unlock(&g_menu_lock);
    if (wake) wake();
}

int bananaflix_app_menu_poll(void) {
    pthread_mutex_lock(&g_menu_lock);
    int action = BANANAFLIX_MENU_NONE;
    if (g_menu_count > 0) {
        action = g_menu_queue[g_menu_head];
        g_menu_head = (g_menu_head + 1) % BANANAFLIX_MENU_QUEUE_CAP;
        g_menu_count--;
    }
    pthread_mutex_unlock(&g_menu_lock);
    return action;
}

// SDL/AppKit read this before creating the application menu for bare binaries.
void bananaflix_app_identity_init(void) {
    [NSProcessInfo processInfo].processName = @"BananaFlix";
}

@interface BananaFlixMenuTarget : NSObject
@end

@implementation BananaFlixMenuTarget
- (void)showAbout:(id)sender {
    (void)sender;
    bananaflix_menu_push(BANANAFLIX_MENU_ABOUT);
}
- (void)openFile:(id)sender { (void)sender; bananaflix_menu_push(BANANAFLIX_MENU_OPEN); }
- (void)newBrowserTab:(id)sender { (void)sender; bananaflix_menu_push(BANANAFLIX_MENU_NEW_BROWSER_TAB); }
- (void)closeTabOrWindow:(id)sender { (void)sender; bananaflix_menu_push(BANANAFLIX_MENU_CLOSE); }
- (BOOL)validateMenuItem:(NSMenuItem *)item {
    if (item.action == @selector(closeTabOrWindow:)) item.title = g_browser_context ? @"Close Tab" : @"Close Window";
    return YES;
}
- (void)openSettings:(id)sender { (void)sender; bananaflix_menu_push(BANANAFLIX_MENU_SETTINGS); }
- (void)showHome:(id)sender { (void)sender; bananaflix_menu_push(BANANAFLIX_MENU_HOME); }
- (void)showSearch:(id)sender { (void)sender; bananaflix_menu_push(BANANAFLIX_MENU_SEARCH); }
- (void)showBrowse:(id)sender { (void)sender; bananaflix_menu_push(BANANAFLIX_MENU_BROWSE); }
- (void)playPause:(id)sender { (void)sender; bananaflix_menu_push(BANANAFLIX_MENU_PLAY_PAUSE); }
- (void)seekBack:(id)sender { (void)sender; bananaflix_menu_push(BANANAFLIX_MENU_SEEK_BACK); }
- (void)seekForward:(id)sender { (void)sender; bananaflix_menu_push(BANANAFLIX_MENU_SEEK_FORWARD); }
- (void)toggleBananaFlixFullscreen:(id)sender { (void)sender; bananaflix_menu_push(BANANAFLIX_MENU_FULLSCREEN); }
- (void)openHelp:(id)sender {
    (void)sender;
    [[NSWorkspace sharedWorkspace] openURL:[NSURL URLWithString:@"https://github.com/BananaFlix-Media/bananaflix"]];
}
@end

void bananaflix_app_menu_test_new_tab(void) { [[BananaFlixMenuTarget new] newBrowserTab:nil]; }
void bananaflix_app_menu_test_close(void) { [[BananaFlixMenuTarget new] closeTabOrWindow:nil]; }

static NSMenuItem *bananaflix_item(NSString *title, SEL action, NSString *key, id target) {
    NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:title action:action keyEquivalent:key ?: @""];
    if (target) item.target = target;
    return item;
}

static void bananaflix_add_menu(NSMenu *bar, NSString *title, NSMenu *submenu) {
    NSMenuItem *root = [[NSMenuItem alloc] initWithTitle:title action:nil keyEquivalent:@""];
    root.submenu = submenu;
    [bar addItem:root];
}

void bananaflix_app_menu_init(const unsigned char *logo, size_t logo_len) {
    static BOOL initialized = NO;
    if (initialized) return;
    initialized = YES;

    @autoreleasepool {
        NSImage *icon = [[NSImage alloc] initWithData:[NSData dataWithBytes:logo length:logo_len]];
        if (icon) NSApp.applicationIconImage = icon;
        static BananaFlixMenuTarget *target;
        target = [BananaFlixMenuTarget new];
        NSMenu *bar = [NSMenu new];

        NSMenu *app = [[NSMenu alloc] initWithTitle:@"BananaFlix"];
        [app addItem:bananaflix_item(@"About BananaFlix", @selector(showAbout:), @"", target)];
        [app addItem:[NSMenuItem separatorItem]];
        [app addItem:bananaflix_item(@"Settings…", @selector(openSettings:), @",", target)];
        [app addItem:[NSMenuItem separatorItem]];
        NSMenu *services = [[NSMenu alloc] initWithTitle:@"Services"];
        NSMenuItem *servicesItem = bananaflix_item(@"Services", nil, @"", nil);
        servicesItem.submenu = services;
        [app addItem:servicesItem];
        [NSApp setServicesMenu:services];
        [app addItem:[NSMenuItem separatorItem]];
        [app addItem:bananaflix_item(@"Hide BananaFlix", @selector(hide:), @"h", nil)];
        NSMenuItem *hideOthers = bananaflix_item(@"Hide Others", @selector(hideOtherApplications:), @"h", nil);
        hideOthers.keyEquivalentModifierMask = NSEventModifierFlagCommand | NSEventModifierFlagOption;
        [app addItem:hideOthers];
        [app addItem:bananaflix_item(@"Show All", @selector(unhideAllApplications:), @"", nil)];
        [app addItem:[NSMenuItem separatorItem]];
        [app addItem:bananaflix_item(@"Quit BananaFlix", @selector(terminate:), @"q", nil)];
        bananaflix_add_menu(bar, @"BananaFlix", app);

        NSMenu *file = [[NSMenu alloc] initWithTitle:@"File"];
        [file addItem:bananaflix_item(@"Open…", @selector(openFile:), @"o", target)];
        [file addItem:bananaflix_item(@"New Browser Tab", @selector(newBrowserTab:), @"t", target)];
        [file addItem:[NSMenuItem separatorItem]];
        [file addItem:bananaflix_item(@"Close Window", @selector(closeTabOrWindow:), @"w", target)];
        bananaflix_add_menu(bar, @"File", file);

        NSMenu *edit = [[NSMenu alloc] initWithTitle:@"Edit"];
        [edit addItem:bananaflix_item(@"Undo", @selector(undo:), @"z", nil)];
        NSMenuItem *redo = bananaflix_item(@"Redo", @selector(redo:), @"Z", nil);
        redo.keyEquivalentModifierMask = NSEventModifierFlagCommand | NSEventModifierFlagShift;
        [edit addItem:redo];
        [edit addItem:[NSMenuItem separatorItem]];
        [edit addItem:bananaflix_item(@"Cut", @selector(cut:), @"x", nil)];
        [edit addItem:bananaflix_item(@"Copy", @selector(copy:), @"c", nil)];
        [edit addItem:bananaflix_item(@"Paste", @selector(paste:), @"v", nil)];
        [edit addItem:bananaflix_item(@"Select All", @selector(selectAll:), @"a", nil)];
        bananaflix_add_menu(bar, @"Edit", edit);

        NSMenu *view = [[NSMenu alloc] initWithTitle:@"View"];
        [view addItem:bananaflix_item(@"Home", @selector(showHome:), @"1", target)];
        [view addItem:bananaflix_item(@"Search", @selector(showSearch:), @"f", target)];
        [view addItem:bananaflix_item(@"Browse", @selector(showBrowse:), @"2", target)];
        [view addItem:[NSMenuItem separatorItem]];
        NSMenuItem *fullscreen = bananaflix_item(@"Toggle Full Screen", @selector(toggleBananaFlixFullscreen:), @"f", target);
        fullscreen.keyEquivalentModifierMask = NSEventModifierFlagCommand | NSEventModifierFlagControl;
        [view addItem:fullscreen];
        bananaflix_add_menu(bar, @"View", view);

        NSMenu *playback = [[NSMenu alloc] initWithTitle:@"Playback"];
        [playback addItem:bananaflix_item(@"Play/Pause", @selector(playPause:), @" ", target)];
        [playback addItem:bananaflix_item(@"Jump Back 10 Seconds", @selector(seekBack:), @"[", target)];
        [playback addItem:bananaflix_item(@"Jump Forward 10 Seconds", @selector(seekForward:), @"]", target)];
        bananaflix_add_menu(bar, @"Playback", playback);

        NSMenu *window = [[NSMenu alloc] initWithTitle:@"Window"];
        [window addItem:bananaflix_item(@"Minimize", @selector(performMiniaturize:), @"m", nil)];
        [window addItem:bananaflix_item(@"Zoom", @selector(performZoom:), @"", nil)];
        [window addItem:[NSMenuItem separatorItem]];
        [window addItem:bananaflix_item(@"Bring All to Front", @selector(arrangeInFront:), @"", nil)];
        bananaflix_add_menu(bar, @"Window", window);
        [NSApp setWindowsMenu:window];

        NSMenu *help = [[NSMenu alloc] initWithTitle:@"Help"];
        [help addItem:bananaflix_item(@"BananaFlix Help", @selector(openHelp:), @"?", target)];
        bananaflix_add_menu(bar, @"Help", help);
        [NSApp setHelpMenu:help];

        NSApp.mainMenu = bar;
    }
}

/// Unified title bar (opt-in): content extends under a transparent title bar
/// so BananaFlix's own top bar shares the row with the window buttons. Returns the
/// width (pt) the bar must leave free on the left for the traffic lights, or 0
/// when the window could not be reached (nothing changed).
double bananaflix_window_unify_titlebar(void *sdl_window) {
    SDL_SysWMinfo info; SDL_VERSION(&info.version);
    if (!sdl_window || !SDL_GetWindowWMInfo(sdl_window, &info)) return 0;
    NSWindow *w = info.info.cocoa.window;
    if (!w) return 0;
    w.titlebarAppearsTransparent = YES;
    w.titleVisibility = NSWindowTitleHidden;
    w.styleMask |= NSWindowStyleMaskFullSizeContentView;
    if (@available(macOS 11.0, *)) w.titlebarSeparatorStyle = NSTitlebarSeparatorStyleNone;
    NSButton *zoom = [w standardWindowButton:NSWindowZoomButton];
    return zoom ? NSMaxX(zoom.frame) + 10.0 : 78.0;
}
