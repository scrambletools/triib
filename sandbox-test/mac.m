#import <Foundation/Foundation.h>
#import <IOKit/IOKitLib.h>
#import <Network/Network.h>
#include <ifaddrs.h>
#include <net/if.h>
#include <net/if_dl.h>
#include <net/if_media.h>
#include <net/route.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <sys/sysctl.h>
#include <dlfcn.h>
static void hex(const char *how, const char *name, const unsigned char *m) { printf("%s %s %02x:%02x:%02x:%02x:%02x:%02x\n", how, name, m[0], m[1], m[2], m[3], m[4], m[5]); }
static void paths(const char *how, nw_path_monitor_t m) {
  dispatch_semaphore_t s = dispatch_semaphore_create(0); nw_path_monitor_set_queue(m, dispatch_get_global_queue(0, 0));
  nw_path_monitor_set_update_handler(m, ^(nw_path_t p) { nw_path_enumerate_interfaces(p, ^bool(nw_interface_t i) { printf("%s %s type %d\n", how, nw_interface_get_name(i), nw_interface_get_type(i)); return true; }); dispatch_semaphore_signal(s); });
  nw_path_monitor_start(m); printf("%s: %s\n", how, dispatch_semaphore_wait(s, dispatch_time(0, 3 * NSEC_PER_SEC)) ? "no answer" : "answered"); nw_path_monitor_cancel(m);
}
int main(void) { @autoreleasepool {
  setvbuf(stdout, 0, _IONBF, 0);
  printf("container: %s\n", getenv("APP_SANDBOX_CONTAINER_ID") ?: "none (not sandboxed)");
  struct ifaddrs *a = 0; int q = socket(AF_INET, SOCK_DGRAM, 0); printf("getifaddrs %d, socket %s\n", getifaddrs(&a), q < 0 ? strerror(errno) : "ok");
  for (struct ifaddrs *i = a; i; i = i->ifa_next) if (i->ifa_addr && i->ifa_addr->sa_family == AF_LINK) {
    struct sockaddr_dl *l = (void *)i->ifa_addr; printf("link %s type %d alen %d len %d flags %x data %d\n", i->ifa_name, l->sdl_type, l->sdl_alen, l->sdl_len, i->ifa_flags, i->ifa_data != 0);
    if (l->sdl_alen == 6) hex("getifaddrs", i->ifa_name, (void *)LLADDR(l));
    if (!strncmp(i->ifa_name, "en", 2)) {
      struct ifmediareq r = {0}; strcpy(r.ifm_name, i->ifa_name); int e = q < 0 ? -1 : ioctl(q, SIOCGIFMEDIA, &r); printf("media %s %d %s status %x\n", i->ifa_name, e, e ? strerror(errno) : "", r.ifm_status);
      io_service_t s = IOServiceGetMatchingService(0, IOBSDNameMatching(0, 0, i->ifa_name)), c = 0; printf("iokit %s service %d\n", i->ifa_name, s != 0);
      if (s) { IORegistryEntryGetParentEntry(s, kIOServicePlane, &c); NSData *d = c ? CFBridgingRelease(IORegistryEntryCreateCFProperty(c, CFSTR("IOMACAddress"), 0, 0)) : nil; if (d.length == 6) hex("iokit", i->ifa_name, d.bytes); else puts("iokit none"); }
    } }
  int mib[] = {CTL_NET, PF_ROUTE, 0, 0, NET_RT_IFLIST, 0}; size_t n = 0; int e = sysctl(mib, 6, 0, &n, 0, 0); printf("sysctl %d %s\n", e, e ? strerror(errno) : "");
  if (!e && n) { char *b = malloc(n); if (!sysctl(mib, 6, b, &n, 0, 0)) for (char *p = b; p < b + n;) { struct if_msghdr *h = (void *)p; if (h->ifm_type == RTM_IFINFO) { struct sockaddr_dl *l = (void *)(h + 1); char nm[32] = {0}; memcpy(nm, l->sdl_data, l->sdl_nlen < 31 ? l->sdl_nlen : 31); if (l->sdl_alen == 6) hex("sysctl", nm, (void *)LLADDR(l)); } p += h->ifm_msglen; } }
  paths("default path", nw_path_monitor_create()); paths("wired path", nw_path_monitor_create_with_type(nw_interface_type_wired));
  if (@available(macOS 13.0, *)) paths("ethernet channel path", nw_path_monitor_create_for_ethernet_channel());
} return 0; }
