use std::io;
use std::net::SocketAddr;

#[cfg(target_vendor = "apple")]
#[path = "discovery/apple.rs"]
mod system;
#[cfg(not(target_vendor = "apple"))]
#[path = "discovery/other.rs"]
mod system;

pub use system::{Announcement, Browser};

/// A triib on the network.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Found {
    /// The start of its [`crate::Identity::key`], a hint until the connection proves it.
    pub id: String,
    pub name: String,
    pub host: String,
    pub port: u16,
    /// Empty where the system looks up `host`.
    pub addresses: Vec<SocketAddr>,
}

impl Found {
    pub fn is(&self, key: &str) -> bool {
        self.id.len() == ID_LENGTH && key.starts_with(&self.id)
    }
}

const ID_LENGTH: usize = 16;

fn id_of(key: &str) -> &str {
    key.get(..ID_LENGTH).unwrap_or(key)
}

/// Lets phones find the triib with `key` until the announcement is dropped.
pub fn announce(name: &str, key: &str, port: u16) -> io::Result<Announcement> {
    let id = id_of(key);
    let instance: String = name
        .chars()
        .filter(|letter| *letter != '.')
        .take(12)
        .collect();
    Announcement::new(&format!("{instance}-{}", &id[..6]), name, id, port)
}

/// Tells `on_change` all that is there after each change, or `None` when the person keeps the app off the network.
pub fn browse(on_change: impl Fn(Option<Vec<Found>>) + Send + 'static) -> io::Result<Browser> {
    Browser::new(on_change)
}

fn listed<'a>(found: impl Iterator<Item = &'a Found>) -> Vec<Found> {
    let mut all: Vec<Found> = found.cloned().collect();
    all.sort_by(|one, other| (&one.name, &one.id).cmp(&(&other.name, &other.id)));
    all.dedup_by(|one, other| one.id == other.id);
    all
}
