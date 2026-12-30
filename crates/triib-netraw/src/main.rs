#[cfg(target_os = "linux")]
fn main() {
    std::process::exit(avb_net::broker::serve());
}

#[cfg(not(target_os = "linux"))]
fn main() {
    eprintln!("triib-netraw is for Linux, which grants raw sockets by capability");
    std::process::exit(2);
}
