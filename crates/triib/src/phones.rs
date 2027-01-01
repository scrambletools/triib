//! Phones and tablets that control triib over the network: listening for
//! them, pairing, and running what they ask for as tools.

use std::collections::BTreeSet;
use std::sync::{Arc, Mutex};
use std::time::Instant;

use iced::widget::space;
use iced::{Element, Fill, Task};
use scramble_control::{Call, Caller, READY};
use scramble_ui::button::{self, Kind};
use scramble_ui::component;
use scramble_ui::icon::Icon;
use serde_json::json;
use triib_link::{Announcement, Error, Identity, Pairing, Request, Server, code};

use crate::agents::ask_for_attention;
use crate::app::{Message, Triib};
use crate::settings::Phone;
use crate::{External, fl, post};

/// The tools a phone may use, which are fewer than an agent's.
const TOOLS: [&str; 9] = [
    "status",
    "list_entities",
    "describe_entity",
    "list_connections",
    "list_problems",
    "stream_diagnostics",
    "connect",
    "disconnect",
    "identify",
];

#[derive(Debug, Clone)]
pub enum Event {
    Pair(Pairing),
    PairingGone(String),
    Request(Asked),
}

/// A request in a message, which the app clones, for the one that takes it.
#[derive(Clone)]
pub struct Asked(Arc<Mutex<Option<Request>>>);

impl std::fmt::Debug for Asked {
    fn fmt(&self, formatter: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        formatter.write_str("Asked")
    }
}

#[derive(Default)]
pub struct Phones {
    listening: Option<Result<Listening, String>>,
    prompt: Option<(Pairing, Instant)>,
    /// Phones the user turned away, until phones are turned off or triib quits.
    declined: BTreeSet<String>,
}

struct Listening {
    server: Server,
    _announcement: Announcement,
}

impl Phones {
    /// The port phones come in by, or why they can't.
    pub fn state(&self) -> Option<Result<u16, &str>> {
        self.listening.as_ref().map(|listening| match listening {
            Ok(listening) => Ok(listening.server.port()),
            Err(error) => Err(error.as_str()),
        })
    }
}

fn listen(paired: BTreeSet<String>) -> std::io::Result<Listening> {
    let folder = crate::edition::APP
        .data_dir()
        .ok_or_else(|| std::io::Error::other("no folder for triib's key"))?;
    let identity = Identity::load_or_create(&folder.join("phones.pem"))?;
    let name = triib_link::computer_name();
    let version = env!("CARGO_PKG_VERSION").to_owned();
    let on_event = |event| {
        post(External::Phone(match event {
            triib_link::Event::Pair(pairing) => Event::Pair(pairing),
            triib_link::Event::PairingGone(key) => Event::PairingGone(key),
            triib_link::Event::Request(request) => {
                Event::Request(Asked(Arc::new(Mutex::new(Some(request)))))
            }
        }));
    };
    let server = Server::start(
        &identity,
        name.clone(),
        version,
        triib_link::PORT,
        paired,
        on_event,
    )?;
    let announcement = triib_link::announce(&name, &identity.key(), server.port())?;
    Ok(Listening {
        server,
        _announcement: announcement,
    })
}

impl Triib {
    /// Starts or stops listening for phones, as the settings say.
    pub fn serve_phones(&mut self) {
        self.phones = Phones::default();
        if self.settings.allow_phones {
            let listening = listen(self.paired_phones()).map_err(|error| error.to_string());
            self.phones.listening = Some(listening);
        }
    }

    fn paired_phones(&self) -> BTreeSet<String> {
        let phones = self.settings.phones.iter();
        phones.map(|phone| phone.key.clone()).collect()
    }

    fn phones_changed(&mut self) {
        self.save_settings();
        let paired = self.paired_phones();
        if let Some(Ok(listening)) = &self.phones.listening {
            listening.server.set_paired(paired);
        }
    }

    pub fn phone(&mut self, event: Event) -> Task<Message> {
        if !self.settings.allow_phones {
            return Task::none();
        }
        match event {
            Event::Pair(pairing) if self.phones.declined.contains(&pairing.key) => {
                pairing.answer(false);
            }
            Event::Pair(pairing) => {
                self.phones.prompt = Some((pairing, Instant::now()));
                return ask_for_attention();
            }
            Event::PairingGone(key) => {
                self.phones
                    .prompt
                    .take_if(|(pairing, _)| pairing.key == key);
            }
            Event::Request(Asked(asked)) => {
                let asked = asked
                    .lock()
                    .unwrap_or_else(|poison| poison.into_inner())
                    .take();
                if let Some(request) = asked {
                    return self.phone_asks(request);
                }
            }
        }
        Task::none()
    }

    fn phone_asks(&mut self, request: Request) -> Task<Message> {
        if !TOOLS.contains(&request.method.as_str()) {
            let error = format!("A phone can't use {}.", request.method);
            request.answer(Err(Error::new(code::UNKNOWN, error)));
            return Task::none();
        }
        let params = json!({ "name": request.method, "arguments": request.params });
        let call = Call::local("tools/call", params, |outcome| {
            request.answer(match outcome {
                Ok(mut result) => Ok(match result["structuredContent"].take() {
                    serde_json::Value::Null => json!({ "text": result["content"][0]["text"] }),
                    structured => structured,
                }),
                Err(error) => Err(Error::new(error.code, error.message)),
            });
        });
        self.run_tool(&scramble_control::Request::new(call, Caller::own("phone")))
    }

    pub fn phone_answered(&mut self, allow: bool) {
        let ready = |(_, since): &mut (Pairing, Instant)| since.elapsed() >= READY;
        let Some((pairing, _)) = self.phones.prompt.take_if(ready) else {
            return;
        };
        if allow {
            self.settings
                .phones
                .retain(|phone| phone.key != pairing.key);
            self.settings.phones.push(Phone {
                name: pairing.name.clone(),
                key: pairing.key.clone(),
            });
            self.phones_changed();
        } else {
            self.phones.declined.insert(pairing.key.clone());
        }
        pairing.answer(allow);
    }

    pub fn forget_phone(&mut self, key: &str) {
        self.settings.phones.retain(|phone| phone.key != key);
        self.phones_changed();
    }

    /// The prompt asking whether a phone may pair, for the layer over the window.
    pub fn phone_prompt(&self) -> Option<Element<'_, Message>> {
        let (pairing, since) = self.phones.prompt.as_ref()?;
        let ready = since.elapsed() >= READY;
        let phone = pairing.name.as_str();
        let (first, last) = pairing.digits.split_at(3);
        let answer = |kind, text, allow| {
            button::button(kind, text)
                .on_press_maybe(ready.then_some(Message::PhoneAnswered(allow)))
                .into()
        };
        Some(component::dialog(
            space().width(Fill).height(Fill),
            Some(Icon::Lock),
            fl!("phone-prompt-title", phone = phone),
            fl!(
                "phone-prompt-body",
                phone = phone,
                digits = format!("{first}\u{a0}{last}")
            ),
            vec![
                answer(Kind::Text, fl!("agent-prompt-deny"), false),
                answer(Kind::Filled, fl!("phone-prompt-allow"), true),
            ],
        ))
    }
}
