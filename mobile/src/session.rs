//! A thread that attaches to one triib, pairs when needed, and keeps asking how the network is.

use std::io;
use std::sync::mpsc::{self, Receiver, RecvTimeoutError, Sender};
use std::sync::{Arc, Mutex};
use std::time::{Duration, Instant};

use iced::futures::channel::mpsc::UnboundedSender;
use serde::Deserialize;
use serde_json::{Value, json};
use triib_link::{Client, Found, Identity, code};

const EVERY: Duration = Duration::from_secs(1);

#[derive(Debug, Clone)]
pub enum Event {
    /// The digits that both screens show.
    Pairing(String),
    Declined,
    Attached {
        key: String,
        name: String,
    },
    /// triib knew this phone and does not any more.
    Removed,
    Network(Box<Network>),
    Entity(Box<Entity>),
    /// Everything that can be connected.
    Streams(Vec<Entity>),
    Done(Result<String, String>),
    Lost(String),
}

#[derive(Debug, Clone, Default, PartialEq)]
pub struct Network {
    pub status: Status,
    pub entities: Vec<Listed>,
    pub connections: Vec<Connection>,
    pub problems: Vec<Problem>,
}

#[derive(Debug, Clone, Default, PartialEq, Deserialize)]
pub struct Status {
    #[serde(default)]
    pub network: String,
    pub interface: Option<Interface>,
}

#[derive(Debug, Clone, Default, PartialEq, Deserialize)]
pub struct Interface {
    pub name: String,
}

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct Listed {
    pub entity_id: String,
    pub name: String,
    pub group: Option<String>,
    #[serde(default)]
    pub roles: String,
    #[serde(default)]
    pub model_read: bool,
}

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct Connection {
    pub listener_entity_id: String,
    pub listener: String,
    pub input: u16,
    pub input_name: Option<String>,
    pub talker: String,
    pub output: u16,
    pub output_name: Option<String>,
    pub state: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct Problem {
    pub severity: String,
    pub says: String,
    pub entity: Option<String>,
    pub stream: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct Entity {
    pub entity_id: String,
    pub name: Option<String>,
    pub vendor: Option<String>,
    pub model: Option<String>,
    pub firmware: Option<String>,
    #[serde(default)]
    pub audio_units: Vec<AudioUnit>,
    #[serde(default)]
    pub clock_domains: Vec<ClockDomain>,
    #[serde(default)]
    pub stream_inputs: Vec<Stream>,
    #[serde(default)]
    pub stream_outputs: Vec<Stream>,
}

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct AudioUnit {
    pub sampling_rate: u32,
}

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct ClockDomain {
    pub clock_source: u16,
    #[serde(default)]
    pub clock_sources: Vec<ClockSource>,
}

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct ClockSource {
    pub index: u16,
    pub name: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct Stream {
    pub index: u16,
    pub name: Option<String>,
    pub format: Format,
    pub bound_to: Option<Value>,
    pub state: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct Format {
    pub words: String,
}

pub enum Order {
    /// Keep telling about this entity.
    Watch(Option<String>),
    Streams,
    Act(&'static str, Value),
}

type HangUp = Box<dyn Fn() + Send>;

/// Ends when dropped.
pub struct Session {
    pub number: u64,
    orders: Sender<Order>,
    hang_up: Arc<Mutex<Option<HangUp>>>,
}

impl Session {
    pub fn start(
        number: u64,
        found: Found,
        identity: Identity,
        phone: String,
        expected: Option<String>,
        events: UnboundedSender<(u64, Event)>,
    ) -> io::Result<Self> {
        let (orders, ordered) = mpsc::channel();
        let hang_up = Arc::new(Mutex::new(None));
        let mut worker = Worker {
            tell: Box::new(move |event| {
                let _ = events.unbounded_send((number, event));
            }),
            ordered,
            watched: None,
        };
        let shared = Arc::clone(&hang_up);
        std::thread::Builder::new()
            .name("session".into())
            .spawn(move || {
                let ended = worker.run(&found, &identity, &phone, expected.as_deref(), &shared);
                if let Err(error) = ended {
                    (worker.tell)(Event::Lost(error.to_string()));
                }
            })?;
        Ok(Self {
            number,
            orders,
            hang_up,
        })
    }

    pub fn order(&self, order: Order) {
        let _ = self.orders.send(order);
    }
}

impl Drop for Session {
    fn drop(&mut self) {
        let hang_up = self
            .hang_up
            .lock()
            .unwrap_or_else(|poison| poison.into_inner());
        if let Some(hang_up) = &*hang_up {
            hang_up();
        }
    }
}

struct Worker {
    tell: Box<dyn Fn(Event) + Send>,
    ordered: Receiver<Order>,
    watched: Option<String>,
}

impl Worker {
    fn run(
        &mut self,
        found: &Found,
        identity: &Identity,
        phone: &str,
        expected: Option<&str>,
        hang_up: &Mutex<Option<HangUp>>,
    ) -> io::Result<()> {
        let (mut client, hello) = Client::connect(found, identity, phone, expected)?;
        let hanging = client.hang_up()?;
        *hang_up.lock().unwrap_or_else(|poison| poison.into_inner()) = Some(Box::new(hanging));
        if !hello.paired {
            if expected.is_some() {
                (self.tell)(Event::Removed);
                return Ok(());
            }
            (self.tell)(Event::Pairing(client.pair()?));
            if !client.allowed()? {
                (self.tell)(Event::Declined);
                return Ok(());
            }
        }
        let key = client.key().to_owned();
        let name = hello.name;
        (self.tell)(Event::Attached { key, name });
        let mut last = Network::default();
        loop {
            let Some(network) = self.look(&mut client)? else {
                return Ok(());
            };
            if network != last {
                (self.tell)(Event::Network(Box::new(network.clone())));
                last = network;
            }
            if let Some(entity) = self.watched.clone()
                && let Some(Ok(entity)) = self.entity(&mut client, &entity)?
            {
                (self.tell)(Event::Entity(Box::new(entity)));
            }
            let next = Instant::now() + EVERY;
            loop {
                let wait = next.saturating_duration_since(Instant::now());
                match self.ordered.recv_timeout(wait) {
                    Ok(order) => {
                        if !self.obey(&mut client, order, &last)? {
                            break;
                        }
                    }
                    Err(RecvTimeoutError::Timeout) => break,
                    Err(RecvTimeoutError::Disconnected) => return Ok(()),
                }
            }
        }
    }

    /// Whether to go on waiting, rather than look at the network at once.
    fn obey(&mut self, client: &mut Client, order: Order, network: &Network) -> io::Result<bool> {
        match order {
            Order::Watch(entity) => {
                self.watched = entity;
                return Ok(self.watched.is_none());
            }
            Order::Streams => {
                let mut all = Vec::new();
                for listed in network.entities.iter().filter(|listed| listed.model_read) {
                    if let Some(Ok(entity)) = self.entity(client, &listed.entity_id)? {
                        all.push(entity);
                    }
                }
                (self.tell)(Event::Streams(all));
                return Ok(true);
            }
            Order::Act(method, params) => {
                let outcome = client.call(method, params)?;
                (self.tell)(Event::Done(match outcome {
                    Ok(answer) => Ok(answer["text"].as_str().unwrap_or_default().to_owned()),
                    Err(error) => Err(error.message),
                }));
            }
        }
        Ok(false)
    }

    fn entity(
        &self,
        client: &mut Client,
        entity: &str,
    ) -> io::Result<Option<Result<Entity, String>>> {
        let params = json!({ "entity_id": entity });
        Ok(match client.call("describe_entity", params)? {
            Ok(answer) => Some(serde_json::from_value(answer).map_err(|error| error.to_string())),
            Err(_) => None,
        })
    }

    /// `None` once triib has removed this phone.
    fn look(&self, client: &mut Client) -> io::Result<Option<Network>> {
        let mut answers = Vec::new();
        for method in [
            "status",
            "list_entities",
            "list_connections",
            "list_problems",
        ] {
            match client.call(method, json!({}))? {
                Ok(answer) => answers.push(answer),
                Err(error) if error.code == code::NOT_PAIRED => {
                    (self.tell)(Event::Removed);
                    return Ok(None);
                }
                Err(error) => return Err(io::Error::other(error)),
            }
        }
        let [status, entities, connections, problems] = &mut answers[..] else {
            return Err(io::Error::other("answers are missing"));
        };
        Ok(Some(Network {
            status: serde_json::from_value(status.take())?,
            entities: serde_json::from_value(entities["entities"].take())?,
            connections: serde_json::from_value(connections["connections"].take())?,
            problems: serde_json::from_value(problems["problems"].take())?,
        }))
    }
}
