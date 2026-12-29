#import <Foundation/Foundation.h>
#import <AudioVideoBridging/AudioVideoBridging.h>
#include <fcntl.h>
#include <errno.h>
#include <string.h>
#include <unistd.h>
#include <sys/socket.h>
#include <net/if.h>
@interface Seen : NSObject <AVB17221EntityDiscoveryDelegate>
@end
@implementation Seen
- (void)didAddRemoteEntity:(AVB17221Entity *)e on17221EntityDiscovery:(AVB17221EntityDiscovery *)d { printf("remote entity added\n"); }
- (void)didRemoveRemoteEntity:(AVB17221Entity *)e on17221EntityDiscovery:(AVB17221EntityDiscovery *)d {}
- (void)didRediscoverRemoteEntity:(AVB17221Entity *)e on17221EntityDiscovery:(AVB17221EntityDiscovery *)d {}
- (void)didUpdateRemoteEntity:(AVB17221Entity *)e changedProperties:(AVB17221EntityPropertyChanged)c on17221EntityDiscovery:(AVB17221EntityDiscovery *)d {}
- (void)didAddLocalEntity:(AVB17221Entity *)e on17221EntityDiscovery:(AVB17221EntityDiscovery *)d { printf("local entity added\n"); }
- (void)didRemoveLocalEntity:(AVB17221Entity *)e on17221EntityDiscovery:(AVB17221EntityDiscovery *)d {}
- (void)didRediscoverLocalEntity:(AVB17221Entity *)e on17221EntityDiscovery:(AVB17221EntityDiscovery *)d {}
- (void)didUpdateLocalEntity:(AVB17221Entity *)e changedProperties:(AVB17221EntityPropertyChanged)c on17221EntityDiscovery:(AVB17221EntityDiscovery *)d {}
@end
int main(void) { @autoreleasepool {
  printf("container: %s\n", getenv("APP_SANDBOX_CONTAINER_ID") ?: "none (not sandboxed)");
  int fd = -1, e = 0;
  for (int i = 0; i < 16 && fd < 0; i++) { char p[32]; snprintf(p, sizeof p, "/dev/bpf%d", i); fd = open(p, O_RDWR); e = errno; if (e == EPERM || e == EACCES) break; }
  printf("open /dev/bpf: %s\n", fd >= 0 ? "ok" : strerror(e)); if (fd >= 0) close(fd);
  printf("supported: %s\n", [[AVBInterface supportedInterfaces] description].UTF8String ?: "nil");
  NSMutableArray *names = [NSMutableArray array];
  struct if_nameindex *l = if_nameindex();
  for (struct if_nameindex *i = l; i && i->if_name; i++) if (!strncmp(i->if_name, "en", 2)) [names addObject:@(i->if_name)];
  for (NSString *n in names) {
    AVBEthernetInterface *f = [[AVBEthernetInterface alloc] initWithInterfaceName:n];
    printf("%s: enabled %d, mac %s, interface %s, aecp %d, acmp %d, discovery %d\n", n.UTF8String,
      [AVBInterface isAVBEnabledOnInterfaceNamed:n], [[[AVBInterface macAddressForInterfaceNamed:n] stringRepresentation] UTF8String] ?: "nil",
      f ? "made" : "nil", f.aecp != nil, f.acmp != nil, f.entityDiscovery != nil);
    if (f.entityDiscovery) { Seen *s = [Seen new]; f.entityDiscovery.discoveryDelegate = s; [f.entityDiscovery primeIterators]; [f.entityDiscovery discoverEntities];
      [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:3]]; }
  }
} return 0; }
