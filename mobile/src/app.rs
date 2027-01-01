use std::sync::{Mutex, PoisonError};
use std::time::{Duration, Instant};

use iced::futures::channel::mpsc::{UnboundedReceiver, UnboundedSender, unbounded};
use iced::futures::{Stream, StreamExt, stream};
use iced::{Color, Element, Padding, Subscription, Task, Theme};
use scramble_ui::appearance::{Appearance, hex_to_color};
use scramble_ui::desktop;
use scramble_ui::following::{self, Wanted};
use scramble_ui::mobile::{self, Screen};
use serde_json::json;
use triib_link::{Browser, Found, Phone};

use crate::kept::{self, Kept};
use crate::session::{Entity, Event, Network, Order, Session};
use crate::view;

/// triib's own color.
pub const SEED: Color = Color::from_rgb8(0x00, 0x89, 0x7b);
const TICK: Duration = Duration::from_secs(1);
/// How long the triib used last has to show up before another known one is taken.
const PATIENCE: Duration = Duration::from_secs(3);

type Heard = Result<Option<Vec<Found>>, (u64, Event)>;

static HEARD: Mutex<Option<UnboundedReceiver<Heard>>> = Mutex::new(None);

#[derive(Debug, Clone)]
pub enum Message {
    Heard(Heard),
    Tick,
    System(mobile::Event),
    Look(following::Change),
    ShowSettings(bool),
    Appearance(Appearance),
    SystemAccent(bool),
    Accent(String),
    Animations(bool),
    ShowControllers(bool),
    Pick(Found),
    DigitsMatch,
    StopPairing,
    Tab(Tab),
    Open(Option<String>),
    Identify(String),
    ChooseInput,
    ChooseOutput(End),
    StopConnecting,
    Connect(End),
    ConnectAnyway,
    ConnectOther,
    Disconnect(String, u16),
    DismissNotice,
    OpenSettings,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Tab {
    Devices,
    Connections,
    Problems,
}

/// One stream of an entity.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct End {
    pub entity: String,
    pub index: u16,
    pub name: String,
}

#[derive(Debug, Clone, PartialEq)]
pub enum Link {
    /// Looking, or waiting for a choice.
    None,
    Attaching,
    Pairing {
        digits: String,
        matched: bool,
        allowed: Option<(String, String)>,
    },
    Attached,
    /// It was there, and is tried again.
    Lost,
}

/// Connecting a stream: first the input, then the output it takes.
pub struct Connecting {
    pub streams: Option<Vec<Entity>>,
    pub input: Option<End>,
    pub output: Option<End>,
    pub waiting: bool,
    /// The two streams' formats differ, so they may not play.
    pub doubtful: bool,
}

pub struct App {
    phone: Option<Phone>,
    name: String,
    pub kept: Kept,
    pub system: following::System,
    theme: Theme,
    _browser: Option<Browser>,
    events: UnboundedSender<Heard>,
    session: Option<Session>,
    sessions: u64,
    /// When the first of the triibs here now showed up.
    first_found: Option<Instant>,
    chosen: bool,
    screen: Screen,
    pub insets: Padding,
    pub found: Vec<Found>,
    /// The person keeps the app off the local network.
    pub refused: bool,
    pub link: Link,
    pub target: Option<Found>,
    pub key: Option<String>,
    pub network: Option<Network>,
    pub controllers: bool,
    pub settings: bool,
    pub tab: Tab,
    pub entity: Option<(String, Option<Entity>)>,
    pub connecting: Option<Connecting>,
    pub busy: bool,
    pub notice: Option<String>,
}

fn heard() -> impl Stream<Item = Heard> {
    let receiver = HEARD.lock().unwrap_or_else(PoisonError::into_inner).take();
    match receiver {
        Some(receiver) => receiver.left_stream(),
        None => stream::pending().right_stream(),
    }
}

fn ticks() -> impl Stream<Item = ()> {
    let (sender, receiver) = unbounded();
    std::thread::spawn(move || {
        while sender.unbounded_send(()).is_ok() {
            std::thread::sleep(TICK);
        }
    });
    receiver
}

impl App {
    pub fn new() -> (Self, Task<Message>) {
        let (events, receiver) = unbounded();
        *HEARD.lock().unwrap_or_else(PoisonError::into_inner) = Some(receiver);
        let sender = events.clone();
        let browser = triib_link::browse(move |found| {
            let _ = sender.unbounded_send(Ok(found));
        });
        let phone = kept::phone();
        let notice = match (&browser, &phone) {
            (Err(error), _) | (_, Err(error) | Ok((_, Some(error)))) => Some(error.to_string()),
            _ => None,
        };
        let mut app = Self {
            phone: phone.ok().map(|(phone, _)| phone),
            name: kept::phone_name(),
            kept: Kept::load(),
            system: following::System::new(),
            theme: Theme::Light,
            _browser: browser.ok(),
            events,
            session: None,
            sessions: 0,
            first_found: None,
            chosen: false,
            screen: Screen::default(),
            insets: Padding::ZERO,
            found: Vec::new(),
            refused: false,
            link: Link::None,
            target: None,
            key: None,
            network: None,
            controllers: false,
            settings: false,
            tab: Tab::Devices,
            entity: None,
            connecting: None,
            busy: false,
            notice,
        };
        app.look();
        (app, Task::none())
    }

    pub fn theme(&self) -> Theme {
        self.theme.clone()
    }

    pub fn wanted(&self) -> Wanted {
        let looks = &self.kept.looks;
        let accent = looks.accent.as_deref().and_then(hex_to_color);
        Wanted {
            appearance: looks.appearance,
            system_accent: looks.system_accent,
            accent: accent.unwrap_or(SEED),
            animations: looks.animations,
        }
    }

    fn look(&mut self) {
        self.theme = self.system.apply("triib", &self.wanted());
        self.screen.dark = self.theme.extended_palette().is_dark;
    }

    fn looks_changed(&mut self) {
        self.look();
        self.save();
    }

    pub fn subscription(&self) -> Subscription<Message> {
        Subscription::batch([
            Subscription::run(heard).map(Message::Heard),
            Subscription::run(ticks).map(|()| Message::Tick),
            mobile::events().map(Message::System),
            following::changes().map(Message::Look),
        ])
    }

    pub fn view(&self) -> Element<'_, Message> {
        view::view(self)
    }

    pub fn update(&mut self, message: Message) -> Task<Message> {
        let task = self.act(message);
        mobile::dress(self.screen);
        task
    }

    pub fn is_known(&self, found: &Found) -> bool {
        self.kept.known.iter().any(|known| found.is(&known.key))
    }

    fn act(&mut self, message: Message) -> Task<Message> {
        match message {
            Message::Heard(Ok(found)) => {
                self.refused = found.is_none();
                self.found = found.unwrap_or_default();
                self.first_found = match self.first_found {
                    _ if self.found.is_empty() => None,
                    at => at.or_else(|| Some(Instant::now())),
                };
                self.settle();
            }
            Message::Heard(Err((number, event))) => {
                if self
                    .session
                    .as_ref()
                    .is_some_and(|session| session.number == number)
                {
                    self.told(event);
                }
            }
            Message::Tick => self.settle(),
            Message::System(mobile::Event::Insets(insets)) => self.insets = insets,
            Message::System(_) => {}
            Message::Look(change) => {
                self.system.update(change);
                self.look();
            }
            Message::ShowSettings(show) => self.settings = show,
            Message::Appearance(appearance) => {
                self.kept.looks.appearance = appearance;
                self.looks_changed();
            }
            Message::SystemAccent(system) => {
                self.kept.looks.system_accent = system;
                self.looks_changed();
            }
            Message::Accent(accent) => {
                self.kept.looks.accent = Some(accent);
                self.looks_changed();
            }
            Message::Animations(animations) => {
                self.kept.looks.animations = animations;
                self.looks_changed();
            }
            Message::ShowControllers(show) => self.controllers = show,
            Message::Pick(found) => {
                self.controllers = false;
                let here = self
                    .target
                    .as_ref()
                    .is_some_and(|target| target.id == found.id);
                if !here || !matches!(self.link, Link::Attached | Link::Pairing { .. }) {
                    self.leave();
                    self.attach(found);
                }
            }
            Message::DigitsMatch => {
                if let Link::Pairing { matched, .. } = &mut self.link {
                    *matched = true;
                }
                self.paired();
            }
            Message::StopPairing => self.leave(),
            Message::Tab(tab) => {
                self.tab = tab;
                return self.act(Message::Open(None));
            }
            Message::Open(entity) => {
                self.order(Order::Watch(entity.clone()));
                self.entity = entity.map(|entity| (entity, None));
            }
            Message::Identify(entity) => {
                self.do_it("identify", json!({ "entity_id": entity }));
            }
            Message::ChooseInput => self.choose(None),
            Message::ChooseOutput(input) => match &mut self.connecting {
                Some(connecting) => connecting.input = Some(input),
                None => self.choose(Some(input)),
            },
            Message::StopConnecting => self.connecting = None,
            Message::Connect(output) => {
                if let Some(connecting) = &mut self.connecting {
                    connecting.output = Some(output);
                }
                self.connect(false);
            }
            Message::ConnectAnyway => self.connect(true),
            Message::Disconnect(listener, input) => {
                let params = json!({ "listener_entity_id": listener, "input": input });
                self.do_it("disconnect", params);
            }
            Message::DismissNotice => self.notice = None,
            Message::ConnectOther => {
                if let Some(connecting) = &mut self.connecting {
                    connecting.doubtful = false;
                    connecting.output = None;
                }
            }
            Message::OpenSettings => {
                return Task::perform(desktop::open_uri("app-settings:".into()), |_| Message::Tick);
            }
        }
        Task::none()
    }

    /// Attaches by itself to the triib used last, or to another known one, or at first to the only one there is.
    fn settle(&mut self) {
        if self.session.is_some() || self.chosen && self.link == Link::None {
            return;
        }
        if self.link == Link::Lost {
            let back = |key: &String| self.found.iter().find(|found| found.is(key)).cloned();
            if let Some(found) = self.key.as_ref().and_then(back) {
                self.attach(found);
            }
            return;
        }
        let mut known = self.kept.known.iter();
        let waited = self.first_found.is_some_and(|at| at.elapsed() > PATIENCE);
        let there = |key: &str| self.found.iter().find(|found| found.is(key)).cloned();
        let first = known.next().and_then(|known| there(&known.key));
        let found = match (first, &self.found[..]) {
            (Some(found), _) => Some(found),
            (None, _) if waited && !self.kept.known.is_empty() => {
                known.find_map(|known| there(&known.key))
            }
            (None, [only]) if waited && self.kept.known.is_empty() => Some(only.clone()),
            _ => None,
        };
        if let Some(found) = found {
            self.attach(found);
        }
    }

    fn attach(&mut self, found: Found) {
        let Some(phone) = self.phone.clone() else {
            return;
        };
        self.chosen = true;
        if self.link != Link::Lost {
            self.link = Link::Attaching;
        }
        let known = self.kept.known.iter().find(|known| found.is(&known.key));
        let expected = known.map(|known| known.key.clone());
        self.key = expected.clone();
        self.target = Some(found.clone());
        self.sessions += 1;
        let (told, mut tell) = unbounded();
        let events = self.events.clone();
        let session = Session::start(
            self.sessions,
            found,
            phone,
            self.name.clone(),
            expected,
            told,
        );
        std::thread::spawn(move || {
            while let Some(event) = iced::futures::executor::block_on(tell.next()) {
                if events.unbounded_send(Err(event)).is_err() {
                    return;
                }
            }
        });
        match session {
            Ok(session) => self.session = Some(session),
            Err(error) => self.notice = Some(error.to_string()),
        }
    }

    fn leave(&mut self) {
        self.session = None;
        self.link = Link::None;
        self.target = None;
        self.key = None;
        self.network = None;
        self.entity = None;
        self.connecting = None;
        self.busy = false;
        self.notice = None;
    }

    fn told(&mut self, event: Event) {
        match event {
            Event::Pairing(digits) => {
                self.link = Link::Pairing {
                    digits,
                    matched: false,
                    allowed: None,
                };
            }
            Event::Attached { key, name } => match &mut self.link {
                Link::Pairing { allowed, .. } => {
                    *allowed = Some((key, name));
                    self.paired();
                }
                _ => self.attached(key, name),
            },
            Event::Declined => {
                let name = self.target_name();
                self.leave();
                self.notice = Some(format!("{name} did not allow this phone."));
            }
            Event::Removed => {
                let name = self.target_name();
                if let Some(key) = self.key.take() {
                    self.kept.forget(&key);
                    self.save();
                }
                self.leave();
                self.notice = Some(format!("{name} no longer knows this phone. Pair it again."));
            }
            Event::Network(network) => self.network = Some(*network),
            Event::Entity(entity) => {
                if let Some((open, shown)) = &mut self.entity
                    && *open == entity.entity_id
                {
                    *shown = Some(*entity);
                }
            }
            Event::Streams(streams) => {
                if let Some(connecting) = &mut self.connecting {
                    connecting.streams = Some(streams);
                }
            }
            Event::Done(outcome) => {
                self.busy = false;
                match (outcome, &mut self.connecting) {
                    (Ok(_), Some(connecting)) if connecting.waiting => self.connecting = None,
                    (Ok(_), _) => {}
                    (Err(error), connecting) => {
                        if let Some(connecting) = connecting {
                            connecting.waiting = false;
                            if error.contains("despite_formats") {
                                connecting.doubtful = true;
                                return;
                            }
                            connecting.output = None;
                        }
                        self.notice = Some(error);
                    }
                }
            }
            Event::Lost(error) => {
                self.session = None;
                self.busy = false;
                if self.network.is_some() {
                    self.link = Link::Lost;
                    self.connecting = None;
                } else {
                    let name = self.target_name();
                    self.leave();
                    self.notice = Some(format!("Can't attach to {name}: {error}"));
                }
            }
        }
    }

    fn target_name(&self) -> String {
        let target = self.target.as_ref();
        target.map_or_else(|| "triib".to_owned(), |target| target.name.clone())
    }

    fn paired(&mut self) {
        if let Link::Pairing {
            matched: true,
            allowed: Some((key, name)),
            ..
        } = &self.link
        {
            let (key, name) = (key.clone(), name.clone());
            self.attached(key, name);
        }
    }

    fn attached(&mut self, key: String, name: String) {
        self.kept.used(&key, &name);
        self.save();
        self.key = Some(key);
        self.link = Link::Attached;
        if let Some((entity, _)) = &self.entity {
            self.order(Order::Watch(Some(entity.clone())));
        }
    }

    fn save(&mut self) {
        if let Err(error) = self.kept.save() {
            self.notice = Some(error.to_string());
        }
    }

    fn order(&self, order: Order) {
        if let Some(session) = &self.session {
            session.order(order);
        }
    }

    fn do_it(&mut self, method: &'static str, params: serde_json::Value) {
        self.notice = None;
        self.busy = true;
        self.order(Order::Act(method, params));
    }

    fn choose(&mut self, input: Option<End>) {
        self.connecting = Some(Connecting {
            streams: None,
            input,
            output: None,
            waiting: false,
            doubtful: false,
        });
        self.order(Order::Streams);
    }

    fn connect(&mut self, anyway: bool) {
        let Some(connecting) = &mut self.connecting else {
            return;
        };
        let (Some(input), Some(output)) = (&connecting.input, &connecting.output) else {
            return;
        };
        connecting.waiting = true;
        connecting.doubtful = false;
        let params = json!({
            "talker_entity_id": output.entity,
            "output": output.index,
            "listener_entity_id": input.entity,
            "input": input.index,
            "despite_formats": anyway,
        });
        self.do_it("connect", params);
    }
}
