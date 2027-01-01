use std::collections::BTreeMap;
use std::io;
use std::net::SocketAddr;

use mdns_sd::{ServiceDaemon, ServiceEvent, ServiceInfo};

use super::{Found, listed};

const KIND: &str = "_triib._tcp.local.";

pub struct Announcement(ServiceDaemon);

impl Announcement {
    pub(super) fn new(instance: &str, name: &str, id: &str, port: u16) -> io::Result<Self> {
        let daemon = ServiceDaemon::new().map_err(io::Error::other)?;
        let host = format!("triib-{id}.local.");
        let about = [("id", id), ("name", name)];
        let service = ServiceInfo::new(KIND, instance, &host, "", port, &about[..])
            .map_err(io::Error::other)?
            .enable_addr_auto();
        daemon.register(service).map_err(io::Error::other)?;
        Ok(Self(daemon))
    }
}

impl Drop for Announcement {
    fn drop(&mut self) {
        let _ = self.0.shutdown();
    }
}

pub struct Browser(ServiceDaemon);

impl Browser {
    pub(super) fn new(on_change: impl Fn(Option<Vec<Found>>) + Send + 'static) -> io::Result<Self> {
        let daemon = ServiceDaemon::new().map_err(io::Error::other)?;
        let events = daemon.browse(KIND).map_err(io::Error::other)?;
        std::thread::Builder::new()
            .name("discovery".into())
            .spawn(move || {
                let mut all = BTreeMap::new();
                while let Ok(event) = events.recv() {
                    match event {
                        ServiceEvent::ServiceResolved(service) => {
                            let port = service.get_port();
                            let about = |key| {
                                let value = service.get_property_val_str(key);
                                value.unwrap_or_default().to_owned()
                            };
                            let addresses = service.get_addresses_v4().into_iter();
                            let found = Found {
                                id: about("id"),
                                name: about("name"),
                                host: service.get_hostname().to_owned(),
                                port,
                                addresses: addresses
                                    .map(|address| SocketAddr::from((address, port)))
                                    .collect(),
                            };
                            all.insert(service.get_fullname().to_owned(), found);
                        }
                        ServiceEvent::ServiceRemoved(_, name) => {
                            all.remove(&name);
                        }
                        _ => continue,
                    }
                    on_change(Some(listed(all.values())));
                }
            })?;
        Ok(Self(daemon))
    }
}

impl Drop for Browser {
    fn drop(&mut self) {
        let _ = self.0.shutdown();
    }
}
