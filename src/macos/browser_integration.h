#import <WebKit/WebKit.h>
void bananaflix_browser_integration_install(WKWebExtensionController *, BOOL, void (*)(void));
void bananaflix_browser_integration_close(void);
BOOL bananaflix_browser_integration_message(WKWebExtensionContext *, id, WKWebView *, void (^)(id, NSError *));
void bananaflix_browser_integration_policy(NSDictionary *);
