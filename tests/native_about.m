// zig build test-native-about
// A bare executable must retain the BananaFlix name and route to the full About page.
#import "../src/macos/app_menu.m"
#include <assert.h>
int main(void) {
    @autoreleasepool {
        bananaflix_app_identity_init();
        assert([[NSProcessInfo processInfo].processName isEqualToString:@"BananaFlix"]);
        [NSApplication sharedApplication];
        NSData *png = [NSData dataWithContentsOfFile:@"src/ui/bananaflix_logo_64.png"];
        assert(png.length > 0);
        bananaflix_app_menu_init(png.bytes, png.length);
        NSMenuItem *app = [NSApp.mainMenu itemAtIndex:0];
        assert([app.title isEqualToString:@"BananaFlix"]);
        NSMenuItem *about = [app.submenu itemAtIndex:0];
        assert([about.title isEqualToString:@"About BananaFlix"]);
        assert(about.target != nil && about.action == @selector(showAbout:));
        NSUInteger windows = NSApp.windows.count;
        [NSApp sendAction:about.action to:about.target from:about];
        assert(bananaflix_app_menu_poll() == BANANAFLIX_MENU_ABOUT);
        assert(bananaflix_app_menu_poll() == BANANAFLIX_MENU_NONE);
        assert(NSApp.windows.count == windows); // No duplicate standard About popup.
        NSLog(@"PASS: BananaFlix identity and native menu action for the existing About page");
    }
    return 0;
}
