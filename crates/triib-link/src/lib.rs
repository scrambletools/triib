//! What triib and its phone app say to each other: finding triib with Bonjour, pairing once, and requests over TLS.

mod client;
mod discovery;
mod identity;
mod server;
mod wire;

pub use client::{Client, Hello};
pub use discovery::{Announcement, Browser, Found, announce, browse};
pub use identity::{Identity, Phone};
pub use server::{Event, Pairing, Request, Server};
pub use wire::{Error, code};

/// Goes up when requests change in ways a phone must know about.
pub const PROTOCOL: u32 = 1;
/// The port triib listens on when it is free, so a firewall can let it through.
pub const PORT: u16 = 17221;

/// This computer's name, without its domain.
pub fn computer_name() -> String {
    let name = gethostname::gethostname().to_string_lossy().into_owned();
    let name = name.split('.').next().unwrap_or_default();
    if name.is_empty() { "triib" } else { name }.to_owned()
}
