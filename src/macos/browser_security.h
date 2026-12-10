#import <WebKit/WebKit.h>
#import <Network/Network.h>
void bananaflix_security_configure(NSDictionary *, NSString *, void (*)(void));
void bananaflix_security_install(WKWebViewConfiguration *, BOOL);
NSDictionary *bananaflix_security_pool_profile(void);
int bananaflix_security_route_ready(NSString *);
int bananaflix_security_tor_port(void);
void bananaflix_security_route_failed(void);
void bananaflix_security_shutdown(void);
