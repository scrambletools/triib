#import <Foundation/Foundation.h>
#import <Network/Network.h>
static nw_interface_t found(NSString *want) {
  __block nw_interface_t hit = nil; dispatch_semaphore_t s = dispatch_semaphore_create(0);
  nw_path_monitor_t m = nw_path_monitor_create(); nw_path_monitor_set_queue(m, dispatch_get_global_queue(0, 0));
  nw_path_monitor_set_update_handler(m, ^(nw_path_t p) { nw_path_enumerate_interfaces(p, ^bool(nw_interface_t i) {
    if (!strcmp(nw_interface_get_name(i), want.UTF8String)) { hit = i; return false; } return true; }); dispatch_semaphore_signal(s); });
  nw_path_monitor_start(m); dispatch_semaphore_wait(s, dispatch_time(0, 3 * NSEC_PER_SEC)); nw_path_monitor_cancel(m); return hit;
}
int main(int c, char **v) { @autoreleasepool {
  setvbuf(stdout, 0, _IONBF, 0);
  printf("container: %s\n", getenv("APP_SANDBOX_CONTAINER_ID") ?: "none (not sandboxed)");
  nw_interface_t i = found(@(v[1])); printf("interface %s: %s\n", v[1], i ? "found" : "missing"); if (!i) return 2;
  nw_ethernet_channel_t ch = nw_ethernet_channel_create(0x22f0, i); printf("create: %s\n", ch ? "ok" : "nil"); if (!ch) return 3;
  dispatch_queue_t q = dispatch_queue_create("t", 0); nw_ethernet_channel_set_queue(ch, q);
  nw_ethernet_channel_set_receive_handler(ch, ^(dispatch_data_t d, uint16_t t, nw_ethernet_address_t l, nw_ethernet_address_t r) { printf("received %zu octets\n", dispatch_data_get_size(d)); });
  nw_ethernet_channel_set_state_changed_handler(ch, ^(nw_ethernet_channel_state_t st, nw_error_t e) {
    printf("state %d (1 waiting 2 preparing 3 ready 4 failed 5 cancelled) error %d domain %d\n", st, e ? nw_error_get_error_code(e) : 0, e ? nw_error_get_error_domain(e) : 0);
    if (st == nw_ethernet_channel_state_ready) {
      uint8_t adp[68] = {0xfa, 2, 0, 56}; nw_ethernet_address_t to = {0x91, 0xe0, 0xf0, 1, 0, 0};
      nw_ethernet_channel_send(ch, dispatch_data_create(adp, sizeof adp, nil, DISPATCH_DATA_DESTRUCTOR_DEFAULT), 0, to, ^(nw_error_t x) { printf("send ENTITY_DISCOVER: %s\n", x ? "error" : "ok"); });
    } });
  nw_ethernet_channel_start(ch); sleep(4); nw_ethernet_channel_cancel(ch); sleep(1);
} return 0; }
