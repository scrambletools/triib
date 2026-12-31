//! The network thread: one per chosen interface, running the ATDECC
//! controller and posting what it learns to the app.

use std::collections::{HashMap, HashSet};
use std::io;
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::mpsc::{self, Receiver, Sender};
use std::time::Duration;

use atdecc::aem::{AudioMapping, MappingChange, NAME_LENGTH, aem_name};
use atdecc::blocking::{Driver, Frame};
use atdecc::controller::{Advertise, CommandId, Controller, Outcome, Refusal};
use atdecc::descriptor::{DescriptorType, MemoryObjectOperation, SamplingRate};
use atdecc::model::EntityModel;
use atdecc::neighbor::NeighborListener;
pub use atdecc::neighbor::{Peer, Plugged};
use atdecc::pdu::{self, Pdu};
use atdecc::stream_format::StreamFormat;
use atdecc::time::Instant;
use atdecc::upload::{Failure as UploadFailure, Stage, Step as UploadStep, Upload};
use atdecc::{
    AecpMessageType, AemStatus, DiscoveredEntity, EntityId, EntityModelId, Event, OfflineReason,
};
use triib_devicelog::crash::{self as crash_dump, DumpRead};
use triib_devicelog::log::{Entry, Reader};

use crate::External;

/// The longest the thread waits before looking for commands and the stop
/// flag.
const TURN: Duration = Duration::from_millis(200);

/// triib's controller entity model ID, under the Scramble Tools MA-S
/// `8C-1F-64-36-C`.
pub const ENTITY_MODEL_ID: EntityModelId = EntityModelId(0x8c1f_6436_c000_0001);

/// How long other controllers keep triib after its last advertisement, in
/// units of 2 s: the standard's default of 62 s.
const VALID_TIME: u8 = 31;

/// What the network thread reports, tagged with the generation of the
/// thread that sent it so reports from a replaced thread can be ignored.
#[derive(Debug, Clone)]
pub struct Report {
    pub generation: u64,
    pub kind: ReportKind,
}

#[derive(Debug, Clone)]
pub enum ReportKind {
    Started {
        controller: EntityId,
    },
    Failed(Failure),
    Online(DiscoveredEntity),
    Changed(DiscoveredEntity),
    Restarted(DiscoveredEntity),
    Offline(EntityId, OfflineReason),
    /// What has been read of an entity, sent when reading starts, ends or
    /// fails, and when a notification changes it.
    Model(EntityId, Box<EntityModel>),
    /// An action the app asked for finished.
    Finished(Action, Outcome),
    /// Whether another controller holds an entity's lock, as it answered
    /// [`Network::ask_lock`].
    Locked(EntityId, bool),
    /// The ports sending gPTP peer delay requests on this computer's link,
    /// which tell what it is plugged into.
    Peers(Vec<Peer>),
    /// This computer cannot listen for gPTP on the interface, and why.
    CannotListen(String),
    /// ATDECC frames sent and received since the last report, oldest
    /// first.
    Frames(Vec<Frame>),
    /// Where an upload to one of an entity's memory objects has got to,
    /// sent as it moves on, a few times a second at most while it writes.
    Upload {
        entity: EntityId,
        index: u16,
        stage: Stage,
        /// The available_index the entity advertised then, unknown as it
        /// goes: an entity back from restarting on the image advertises
        /// a lower one.
        advertised: Option<u32>,
    },
    /// What reading a followed entity's log brought.
    DeviceLog(EntityId, Vec<Entry>),
    /// How reading or erasing an entity's crash dump goes.
    CrashDump(EntityId, CrashReport),
}

/// How reading or erasing an entity's crash dump goes.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum CrashReport {
    /// The entity keeps no crash dump, or was not read.
    NoDump,
    /// It keeps none now.
    Empty,
    /// Octets read so far, of how many.
    Reading {
        done: usize,
        total: usize,
    },
    /// The dump, read whole.
    Read(Vec<u8>),
    /// It was erased.
    Erased,
    Failed(String),
}

/// Something the app asks the network to do.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Action {
    /// Bind a listener's stream input to a talker's stream output.
    Connect {
        talker: (EntityId, u16),
        listener: (EntityId, u16),
    },
    /// Unbind a listener's stream input.
    Disconnect { listener: (EntityId, u16) },
    /// Tell a talker that a listener's stream input no longer takes a
    /// stream output (DISCONNECT_TX), as for a listener gone that the
    /// talker still counts.
    DisconnectTalker {
        talker: (EntityId, u16),
        listener: (EntityId, u16),
    },
    /// Make an entity identify itself for a few seconds.
    Identify(EntityId),
    /// Make another of an entity's configurations its current one.
    SetConfiguration {
        entity: EntityId,
        configuration: u16,
    },
    /// Rename an entity, its group or one of its descriptors.
    Rename { target: NameTarget, name: Name },
    /// Change a stream input's or output's format.
    SetStreamFormat {
        entity: EntityId,
        descriptor_type: DescriptorType,
        index: u16,
        format: StreamFormat,
    },
    /// Change a video stream's picture size at one of its VIDEO_CLUSTERs.
    SetPictureSize {
        entity: EntityId,
        descriptor_type: DescriptorType,
        index: u16,
        cluster: u16,
        size: (u16, u16),
    },
    /// Change an audio unit's sampling rate.
    SetSamplingRate {
        entity: EntityId,
        unit: u16,
        rate: SamplingRate,
    },
    /// Pick a clock domain's clock source.
    SetClockSource {
        entity: EntityId,
        domain: u16,
        source: u16,
    },
    /// Add or remove one of a stream port's dynamic mappings.
    Map {
        entity: EntityId,
        port: (DescriptorType, u16),
        change: MappingChange,
        mapping: AudioMapping,
    },
    /// Set a control's current values.
    SetControl {
        entity: EntityId,
        index: u16,
        values: ControlValues,
    },
    /// Set how far ahead of sending a stream output's presentation times
    /// are (Milan's SET_MAX_TRANSIT_TIME), in nanoseconds.
    SetMaxTransitTime {
        entity: EntityId,
        output: u16,
        nanoseconds: u64,
    },
}

/// The most octets of a control's values an action carries: a linear
/// control's at most (IEEE 1722.1-2021, Table 7-39).
const CONTROL_VALUES: usize = 72;

/// A control's new values, as SET_CONTROL carries them.
#[derive(Clone, Copy, PartialEq, Eq, Hash)]
pub struct ControlValues {
    octets: [u8; CONTROL_VALUES],
    length: u8,
}

impl ControlValues {
    /// `octets` as values, or `None` when there are none or too many.
    pub fn new(octets: &[u8]) -> Option<Self> {
        if octets.is_empty() || octets.len() > CONTROL_VALUES {
            return None;
        }
        let mut values = Self {
            octets: [0; CONTROL_VALUES],
            length: octets.len() as u8,
        };
        values.octets[..octets.len()].copy_from_slice(octets);
        Some(values)
    }

    pub fn as_slice(&self) -> &[u8] {
        &self.octets[..usize::from(self.length)]
    }
}

impl std::fmt::Debug for ControlValues {
    fn fmt(&self, formatter: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(formatter, "ControlValues({:02x?})", self.as_slice())
    }
}

/// A name an entity holds: for the entity, `name_index` 0 is its name and
/// 1 its group; for its other descriptors 0 is their name.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct NameTarget {
    pub entity: EntityId,
    pub descriptor_type: DescriptorType,
    pub index: u16,
    pub name_index: u16,
}

/// A name as an entity holds it: up to 64 octets of UTF-8.
#[derive(Clone, Copy, PartialEq, Eq, Hash)]
pub struct Name([u8; NAME_LENGTH]);

impl Name {
    /// `text` as a name, or `None` when it is longer than an entity holds.
    pub fn new(text: &str) -> Option<Self> {
        aem_name(text).map(Self)
    }

    pub fn as_str(&self) -> &str {
        let end = self
            .0
            .iter()
            .position(|&octet| octet == 0)
            .unwrap_or(NAME_LENGTH);
        std::str::from_utf8(&self.0[..end]).unwrap_or_default()
    }
}

impl std::fmt::Debug for Name {
    fn fmt(&self, formatter: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(formatter, "{:?}", self.as_str())
    }
}

/// How long an entity identifies itself.
const IDENTIFY: Duration = Duration::from_secs(5);

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Failure {
    pub message: String,
    /// What gets raw Ethernet going again, when it is out of reach.
    pub remedy: Option<Remedy>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Remedy {
    /// A command that grants the missing permission, to copy.
    Command(String),
    /// Npcap is missing, from here.
    GetNpcap(String),
    /// Run as administrator, or set the system up again.
    Permission,
}

impl Failure {
    fn from_io(error: &io::Error) -> Self {
        // On Linux the helper holding the capability, triib-netraw.
        let program = || {
            #[cfg(target_os = "linux")]
            let program = avb_net::broker::needs_capability();
            #[cfg(not(target_os = "linux"))]
            let program = std::env::current_exe().ok();
            program
                .map(|path| path.display().to_string())
                .unwrap_or_else(|| "triib".to_owned())
        };
        let (message, remedy) = match avb_net::Blocked::of(error) {
            Some(avb_net::Blocked::RawCapability) => (
                crate::fl!("network-permission"),
                Remedy::Command(format!("sudo setcap cap_net_raw+ep {}", program())),
            ),
            // Until the next restart; the installer's helper keeps it.
            Some(avb_net::Blocked::CaptureDevices) => (
                crate::fl!("network-permission"),
                Remedy::Command(format!(
                    "sudo chown {} /dev/bpf*",
                    std::env::var("USER").unwrap_or_else(|_| "$USER".to_owned())
                )),
            ),
            Some(avb_net::Blocked::Npcap) => (
                crate::fl!("network-needs-npcap"),
                Remedy::GetNpcap(NPCAP_DOWNLOAD.to_owned()),
            ),
            Some(avb_net::Blocked::NpcapAdministrators) => (
                crate::fl!("network-npcap-administrators"),
                Remedy::Permission,
            ),
            _ => {
                return Self {
                    message: error.to_string(),
                    remedy: None,
                };
            }
        };
        Self {
            message,
            remedy: Some(remedy),
        }
    }
}

/// Where Npcap's installer is.
const NPCAP_DOWNLOAD: &str = "https://npcap.com/#download";

/// How often raw Ethernet is tried again while a command that grants it
/// is offered.
const PERMISSION_EVERY: Duration = Duration::from_secs(2);

/// A tick every [`PERMISSION_EVERY`] until the subscription ends, to try
/// raw Ethernet again on, as the command offered may have run since.
pub fn permission_checks() -> impl iced::futures::Stream<Item = ()> {
    let (mut sender, receiver) = iced::futures::channel::mpsc::channel(1);
    let _ = std::thread::Builder::new()
        .name("permission".into())
        .spawn(move || {
            while !sender.is_closed() {
                std::thread::sleep(PERMISSION_EVERY);
                let _ = sender.try_send(());
            }
        });
    receiver
}

enum Command {
    Discover,
    Act(Action),
    Watch(Watch),
    /// Ask an entity again how one of its streams stands.
    RefreshStream(EntityId, DescriptorType, u16),
    /// Upload an image to one of an entity's memory objects, as new
    /// firmware, storing it at the end and with `restart` restarting the
    /// entity on it.
    Upload {
        entity: EntityId,
        index: u16,
        image: Vec<u8>,
        restart: bool,
    },
    /// Stop an upload before it stores.
    AbortUpload(EntityId, u16),
    /// Follow an entity's log, or stop following it.
    FollowLog(EntityId, bool),
    /// Read an entity's crash dump, or erase it.
    CrashDump(EntityId, bool),
    /// Ask an entity whether another controller holds its lock.
    AskLock(EntityId),
}

/// What the window shows that entities can change unannounced: some, as
/// some ESP32 endpoints, send no notifications, so what other controllers
/// change on them reaches triib only when it asks again. Those that sent
/// triib a notification are asked nothing again.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Watch {
    /// The entities read again every ten seconds: their names, their
    /// streams' formats, sampling rates and clock sources.
    pub entities: Vec<EntityId>,
    /// The stream the inspector shows, asked every second how it stands.
    pub stream: Option<(EntityId, DescriptorType, u16)>,
    /// The stream previewed, asked every second for its ID and address
    /// even of an entity that notifies, as a camera may not tell the new
    /// ones it takes on restarting.
    pub preview: Option<(EntityId, DescriptorType, u16)>,
}

/// How often the stream the inspector shows is asked how it stands.
const STREAM_EVERY: Duration = Duration::from_secs(1);
/// How long an entity goes before it is read again, and the least time
/// between reading one entity and the next, which spreads them out.
const ENTITY_EVERY: Duration = Duration::from_secs(10);
const ENTITY_GAP: Duration = Duration::from_secs(1);

/// When what the window shows was last asked for.
#[derive(Default)]
struct Asked {
    stream_at: Option<std::time::Instant>,
    preview_at: Option<std::time::Instant>,
    /// When the last entity was read again.
    entity_at: Option<std::time::Instant>,
    /// When each entity watched was last read, or first watched.
    read_at: HashMap<EntityId, std::time::Instant>,
}

impl Asked {
    /// The entity of those `silent` to read again at `now`: the one read
    /// longest ago, once `ENTITY_EVERY` has passed since and `ENTITY_GAP`
    /// since any was. An entity first watched counts as read then, as
    /// entities are read in full as they come.
    fn next_entity(&mut self, silent: &[EntityId], now: std::time::Instant) -> Option<EntityId> {
        self.read_at.retain(|entity, _| silent.contains(entity));
        for &entity in silent {
            self.read_at.entry(entity).or_insert(now);
        }
        if self
            .entity_at
            .is_some_and(|at| now.saturating_duration_since(at) < ENTITY_GAP)
        {
            return None;
        }
        let entity = silent
            .iter()
            .copied()
            .filter(|entity| now.saturating_duration_since(self.read_at[entity]) >= ENTITY_EVERY)
            .min_by_key(|entity| self.read_at[entity])?;
        self.read(entity, now);
        Some(entity)
    }

    /// Notes that `entity` was read again at `now`.
    fn read(&mut self, entity: EntityId, now: std::time::Instant) {
        self.read_at.insert(entity, now);
        self.entity_at = Some(now);
    }
}

/// The entity that sent `frame` to `controller` as a notification, which
/// tells the controller what changes on it from then on.
fn notifier(frame: &Frame, controller: EntityId) -> Option<EntityId> {
    if frame.sent {
        return None;
    }
    let Ok(Pdu::Aem(aem)) = pdu::decode(&frame.bytes) else {
        return None;
    };
    (aem.unsolicited
        && aem.header.message_type == AecpMessageType::AEM_RESPONSE
        && aem.header.controller_entity_id == controller)
        .then_some(aem.header.target_entity_id)
}

/// Asks again for what `watch` names, as it falls due, of the entities
/// but those `notifying`, which tell what changes, and the stream
/// previewed of any entity.
fn refresh(driver: &mut Driver, watch: &Watch, notifying: &HashSet<EntityId>, asked: &mut Asked) {
    let due = |at: Option<std::time::Instant>, every| at.is_none_or(|at| at.elapsed() >= every);
    let now = driver.now();
    let controller = driver.controller_mut();
    if let Some((entity, descriptor_type, index)) = watch.stream
        && !notifying.contains(&entity)
        && due(asked.stream_at, STREAM_EVERY)
    {
        asked.stream_at = Some(std::time::Instant::now());
        controller.refresh_stream(now, entity, descriptor_type, index);
        controller.refresh_descriptor(now, entity, descriptor_type, index);
    }
    let inspected = watch
        .stream
        .filter(|(entity, _, _)| !notifying.contains(entity));
    if let Some((entity, descriptor_type, index)) = watch.preview
        && watch.preview != inspected
        && due(asked.preview_at, STREAM_EVERY)
    {
        asked.preview_at = Some(std::time::Instant::now());
        controller.refresh_stream(now, entity, descriptor_type, index);
    }
    let silent: Vec<EntityId> = watch
        .entities
        .iter()
        .copied()
        .filter(|entity| !notifying.contains(entity))
        .collect();
    if let Some(entity) = asked.next_entity(&silent, std::time::Instant::now()) {
        read_again(controller, now, entity);
    }
}

/// Reads again what the window shows of `entity`: its name, its streams'
/// formats and picture sizes, sampling rates and clock sources.
fn read_again(controller: &mut Controller, now: Instant, entity: EntityId) {
    let Some(model) = controller.model(entity) else {
        return;
    };
    let descriptors: Vec<(DescriptorType, u16)> = [
        DescriptorType::STREAM_INPUT,
        DescriptorType::STREAM_OUTPUT,
        DescriptorType::VIDEO_CLUSTER,
        DescriptorType::AUDIO_UNIT,
        DescriptorType::CLOCK_DOMAIN,
    ]
    .into_iter()
    .flat_map(|descriptor_type| {
        model
            .descriptors(descriptor_type)
            .map(move |(index, _)| (descriptor_type, index))
    })
    .collect();
    controller.refresh_descriptor(now, entity, DescriptorType::ENTITY, 0);
    for (descriptor_type, index) in descriptors {
        controller.refresh_descriptor(now, entity, descriptor_type, index);
    }
}

/// A running network thread. Dropping it stops the thread.
pub struct Network {
    stop: Arc<AtomicBool>,
    commands: Sender<Command>,
}

impl Network {
    /// Starts reading `interface`, first forgetting the entity models kept
    /// between runs when `fresh`.
    pub fn start(interface: String, generation: u64, fresh: bool) -> Self {
        let stop = Arc::new(AtomicBool::new(false));
        let (commands, received) = mpsc::channel();
        let stopping = stop.clone();
        let spawned = std::thread::Builder::new()
            .name(format!("atdecc-{interface}"))
            .spawn(move || run(&interface, generation, fresh, &stopping, &received));
        if let Err(error) = spawned {
            report(generation, ReportKind::Failed(Failure::from_io(&error)));
        }
        Self { stop, commands }
    }

    /// Asks every entity to advertise itself now.
    pub fn discover(&self) {
        let _ = self.commands.send(Command::Discover);
    }

    /// Carries out `action`, reporting how it went.
    pub fn act(&self, action: Action) {
        let _ = self.commands.send(Command::Act(action));
    }

    /// Asks entities again for what the window shows, as `watch` says,
    /// from now on.
    pub fn watch(&self, watch: Watch) {
        let _ = self.commands.send(Command::Watch(watch));
    }

    /// Asks an entity again how one of its streams stands: its stream info
    /// and its counters, which reach the model as it answers.
    pub fn refresh_stream(&self, entity: EntityId, descriptor_type: DescriptorType, index: u16) {
        let _ = self
            .commands
            .send(Command::RefreshStream(entity, descriptor_type, index));
    }

    /// Uploads `image` to the memory object `index` of `entity`, storing
    /// it and with `restart` restarting the entity on it, reporting how it
    /// goes in [`ReportKind::Upload`].
    pub fn upload(&self, entity: EntityId, index: u16, image: Vec<u8>, restart: bool) {
        let _ = self.commands.send(Command::Upload {
            entity,
            index,
            image,
            restart,
        });
    }

    /// Stops an upload, unless it has begun storing.
    pub fn abort_upload(&self, entity: EntityId, index: u16) {
        let _ = self.commands.send(Command::AbortUpload(entity, index));
    }

    /// Follows an entity's log, reporting what it brings in
    /// [`ReportKind::DeviceLog`], or stops following it; following again
    /// goes on where it stopped.
    pub fn follow_log(&self, entity: EntityId, follow: bool) {
        let _ = self.commands.send(Command::FollowLog(entity, follow));
    }

    /// Reads an entity's crash dump, or with `erase` erases it, reporting
    /// how it goes in [`ReportKind::CrashDump`].
    pub fn crash_dump(&self, entity: EntityId, erase: bool) {
        let _ = self.commands.send(Command::CrashDump(entity, erase));
    }

    /// Asks an entity whether another controller holds its lock, reporting
    /// the answer in [`ReportKind::Locked`].
    pub fn ask_lock(&self, entity: EntityId) {
        let _ = self.commands.send(Command::AskLock(entity));
    }
}

impl Drop for Network {
    fn drop(&mut self) {
        self.stop.store(true, Ordering::Relaxed);
    }
}

/// The most frames waiting between two turns of the loop, the oldest
/// dropped past it.
const FRAMES_WAITING: usize = 4096;

fn report(generation: u64, kind: ReportKind) {
    crate::post(External::Network(Report { generation, kind }));
}

fn run(
    interface: &str,
    generation: u64,
    fresh: bool,
    stop: &AtomicBool,
    commands: &Receiver<Command>,
) {
    // The helper, should it have lacked the capability before.
    #[cfg(target_os = "linux")]
    crate::use_netraw();
    let opened = Driver::open_with(interface, |config| {
        config.advertise = Some(Advertise {
            entity_model_id: ENTITY_MODEL_ID,
            valid_time: VALID_TIME,
        });
    });
    let mut driver = match opened {
        Ok(driver) => driver,
        Err(error) => {
            report(generation, ReportKind::Failed(Failure::from_io(&error)));
            return;
        }
    };
    driver.keep_frames(FRAMES_WAITING);
    report(
        generation,
        ReportKind::Started {
            controller: driver.controller().entity_id(),
        },
    );
    if fresh {
        models::clear();
    }
    for model in models::load() {
        driver.controller_mut().remember_model(model);
    }
    driver.controller_mut().discover(None);
    let mut steps: HashMap<CommandId, Step> = HashMap::new();
    // The entities asked whether another controller holds their lock.
    let mut locks: HashMap<CommandId, EntityId> = HashMap::new();
    let mut watch = Watch::default();
    let mut asked = Asked::default();
    // The entities that sent this controller notifications, until they
    // go or restart, and must register again.
    let mut notifying: HashSet<EntityId> = HashSet::new();
    let mut uploads = Uploads::new(generation);
    let mut logs = Logs::new(generation);
    // Without it the network view only lacks this computer's place. An
    // Ethernet channel for gPTP could keep it from macOS, whose clock runs
    // on it, so the App Store's triib opens none.
    let listener = if crate::edition::APP_STORE {
        Err(io::ErrorKind::Unsupported.into())
    } else {
        NeighborListener::open(interface)
    };
    let mut gptp = match listener {
        Ok(listener) => Some(listener),
        Err(error) => {
            report(generation, ReportKind::CannotListen(error.to_string()));
            None
        }
    };
    loop {
        if stop.load(Ordering::Relaxed) {
            // Tell other controllers triib is leaving.
            let _ = driver.close();
            return;
        }
        while let Ok(command) = commands.try_recv() {
            match command {
                Command::Discover => driver.controller_mut().discover(None),
                Command::Watch(watched) => watch = watched,
                Command::RefreshStream(entity, descriptor_type, index) => {
                    let now = driver.now();
                    driver
                        .controller_mut()
                        .refresh_stream(now, entity, descriptor_type, index);
                }
                Command::Act(action) => {
                    let now = driver.now();
                    let step = Step::Act(action);
                    let command = send(driver.controller_mut(), now, step);
                    steps.insert(command, step);
                }
                Command::Upload {
                    entity,
                    index,
                    image,
                    restart,
                } => uploads.start(&mut driver, entity, index, image, restart),
                Command::AbortUpload(entity, index) => uploads.abort(&mut driver, entity, index),
                Command::FollowLog(entity, follow) => logs.follow(&mut driver, entity, follow),
                Command::CrashDump(entity, erase) => logs.crash_dump(&mut driver, entity, erase),
                // An upload holds the lock itself, which asking would let go.
                Command::AskLock(entity) if uploads.has(entity) => {}
                Command::AskLock(entity) => {
                    let now = driver.now();
                    let command = ask_lock(driver.controller_mut(), now, entity);
                    locks.insert(command, entity);
                }
            }
        }
        refresh(&mut driver, &watch, &notifying, &mut asked);
        if let Err(error) = driver.turn(TURN) {
            report(generation, ReportKind::Failed(Failure::from_io(&error)));
            return;
        }
        if let Some(gptp) = &mut gptp
            && let Some(peers) = gptp.poll()
        {
            report(generation, ReportKind::Peers(peers));
        }
        let frames: Vec<Frame> = std::iter::from_fn(|| driver.poll_frame()).collect();
        let controller = driver.controller().entity_id();
        notifying.extend(
            frames
                .iter()
                .filter_map(|frame| notifier(frame, controller)),
        );
        if !frames.is_empty() {
            report(generation, ReportKind::Frames(frames));
        }
        while let Some(event) = driver.controller_mut().poll_event() {
            if uploads.take(&mut driver, event) || logs.take(&mut driver, event) {
                continue;
            }
            if let Event::EntityRestarted(entity_id) | Event::EntityOffline(entity_id, _) = event {
                notifying.remove(&entity_id);
            }
            let controller = driver.controller();
            let snapshot = |entity_id| controller.entity(entity_id).copied();
            let kind = match event {
                Event::EntityOnline(entity_id) => snapshot(entity_id).map(ReportKind::Online),
                Event::EntityChanged(entity_id) => snapshot(entity_id).map(ReportKind::Changed),
                Event::EntityRestarted(entity_id) => snapshot(entity_id).map(ReportKind::Restarted),
                Event::EntityOffline(entity_id, reason) => {
                    Some(ReportKind::Offline(entity_id, reason))
                }
                Event::CommandFinished(command, outcome) if locks.contains_key(&command) => locks
                    .remove(&command)
                    .map(|entity| ReportKind::Locked(entity, locked_elsewhere(outcome))),
                Event::CommandFinished(command, outcome) => {
                    match steps.remove(&command).map(|step| after(step, outcome)) {
                        Some(Then::Finished(action, outcome)) => {
                            if let Some(entity) = moves_more(action, outcome) {
                                let now = driver.now();
                                read_again(driver.controller_mut(), now, entity);
                                asked.read(entity, std::time::Instant::now());
                            }
                            Some(ReportKind::Finished(action, outcome))
                        }
                        Some(Then::Send(step)) => {
                            let now = driver.now();
                            let command = send(driver.controller_mut(), now, step);
                            steps.insert(command, step);
                            None
                        }
                        None => None,
                    }
                }
                Event::EntityEnumerated(entity_id) => {
                    // Read in full: kept, so entities of its model read
                    // faster from here on and next time.
                    if let Some(model) = controller.static_model(entity_id) {
                        models::save(&model);
                        driver.controller_mut().remember_model(model);
                    }
                    let controller = driver.controller();
                    controller
                        .model(entity_id)
                        .map(|model| ReportKind::Model(entity_id, Box::new(model.clone())))
                }
                Event::EnumerationStarted(entity_id)
                | Event::EnumerationFailed(entity_id, _)
                | Event::EntityModelChanged(entity_id) => controller
                    .model(entity_id)
                    .map(|model| ReportKind::Model(entity_id, Box::new(model.clone()))),
            };
            if let Some(kind) = kind {
                report(generation, kind);
            }
        }
        uploads.turn(&mut driver);
        logs.turn(&mut driver);
    }
}

/// How often a crash dump's reading is reported.
const CRASH_REPORTS: Duration = Duration::from_millis(250);

/// The logs followed, and a crash dump being read or erased.
struct Logs {
    generation: u64,
    logs: HashMap<EntityId, Followed>,
    crash: Option<CrashJob>,
}

/// A log followed, or followed before and kept to go on where it stopped.
struct Followed {
    /// None until the entity's model says where its log is.
    reader: Option<Reader>,
    following: bool,
    away: bool,
    out: Option<CommandId>,
}

/// A crash dump read or erased: the entity, and the command out.
struct CrashJob {
    entity: EntityId,
    index: u16,
    step: CrashStep,
    command: CommandId,
    reported: std::time::Instant,
}

enum CrashStep {
    /// Its length read afresh, before reading it.
    Length,
    Reading(DumpRead),
    Erasing,
    /// Its length read again after the erase.
    Erased,
}

impl Logs {
    fn new(generation: u64) -> Self {
        Self {
            generation,
            logs: HashMap::new(),
            crash: None,
        }
    }

    fn report(&self, entity: EntityId, kind: impl FnOnce(EntityId) -> ReportKind) {
        report(self.generation, kind(entity));
    }

    fn follow(&mut self, driver: &mut Driver, entity: EntityId, follow: bool) {
        let now = driver.now();
        let base = driver
            .controller()
            .model(entity)
            .and_then(triib_devicelog::log::log_object);
        let followed = self.logs.entry(entity).or_insert_with(|| Followed {
            reader: None,
            following: false,
            away: false,
            out: None,
        });
        followed.following = follow;
        match (&mut followed.reader, follow) {
            (Some(reader), true) => reader.resume(now),
            (Some(reader), false) => {
                reader.pause();
                followed.out = None;
            }
            (None, true) => followed.reader = base.map(|base| Reader::new(base, now)),
            (None, false) => {}
        }
    }

    fn crash_dump(&mut self, driver: &mut Driver, entity: EntityId, erase: bool) {
        if self.crash.is_some() {
            return;
        }
        let object = driver
            .controller()
            .model(entity)
            .and_then(crash_dump::crash_dump);
        let Some(object) = object else {
            self.report(entity, |entity| {
                ReportKind::CrashDump(entity, CrashReport::NoDump)
            });
            return;
        };
        let now = driver.now();
        let controller = driver.controller_mut();
        let (step, command) = if erase {
            let command = controller.start_operation(
                now,
                entity,
                DescriptorType::MEMORY_OBJECT,
                object.index,
                MemoryObjectOperation::ERASE.0,
                &[],
            );
            (CrashStep::Erasing, command)
        } else {
            let command = controller.read_descriptor(
                now,
                entity,
                DescriptorType::MEMORY_OBJECT,
                object.index,
            );
            (CrashStep::Length, command)
        };
        self.crash = Some(CrashJob {
            entity,
            index: object.index,
            step,
            command,
            reported: std::time::Instant::now(),
        });
    }

    /// Hands the logs an event: whether it was theirs alone, a command
    /// they sent. They see entities come and go too, and their models
    /// read.
    fn take(&mut self, driver: &mut Driver, event: Event) -> bool {
        let now = driver.now();
        match event {
            Event::CommandFinished(command, outcome) => {
                if let Some((&entity, followed)) = self
                    .logs
                    .iter_mut()
                    .find(|(_, followed)| followed.out == Some(command))
                {
                    followed.out = None;
                    let answer = (outcome == Outcome::Done)
                        .then(|| driver.controller_mut().take_memory_read(command))
                        .flatten();
                    let Some(reader) = &mut followed.reader else {
                        return true;
                    };
                    let mut entries = Vec::new();
                    match answer {
                        Some(answer) => reader.handle_read(now, &answer, &mut entries),
                        None => reader.handle_failure(now, outcome == Outcome::NoResponse),
                    }
                    if !entries.is_empty() {
                        report(self.generation, ReportKind::DeviceLog(entity, entries));
                    }
                    return true;
                }
                if self
                    .crash
                    .as_ref()
                    .is_some_and(|job| job.command == command)
                {
                    self.crash_finished(driver, outcome);
                    return true;
                }
                false
            }
            Event::EntityOffline(entity, _) => {
                if let Some(followed) = self.logs.get_mut(&entity) {
                    followed.away = true;
                    followed.out = None;
                    if let Some(reader) = &mut followed.reader {
                        reader.pause();
                    }
                }
                if self.crash.as_ref().is_some_and(|job| job.entity == entity) {
                    self.crash = None;
                    report(
                        self.generation,
                        ReportKind::CrashDump(entity, CrashReport::Failed("gone".into())),
                    );
                }
                false
            }
            Event::EntityOnline(entity) => {
                if let Some(followed) = self.logs.get_mut(&entity) {
                    followed.away = false;
                    if followed.following
                        && let Some(reader) = &mut followed.reader
                    {
                        reader.resume(now);
                    }
                }
                false
            }
            Event::EntityEnumerated(entity) | Event::EntityModelChanged(entity) => {
                if let Some(followed) = self.logs.get_mut(&entity)
                    && followed.following
                    && followed.reader.is_none()
                    && let Some(base) = driver
                        .controller()
                        .model(entity)
                        .and_then(triib_devicelog::log::log_object)
                {
                    followed.reader = Some(Reader::new(base, now));
                }
                false
            }
            _ => false,
        }
    }

    fn crash_finished(&mut self, driver: &mut Driver, outcome: Outcome) {
        let Some(mut job) = self.crash.take() else {
            return;
        };
        let entity = job.entity;
        let now = driver.now();
        let failed = |what: &str| {
            ReportKind::CrashDump(entity, CrashReport::Failed(format!("{what}: {outcome:?}")))
        };
        let length = |driver: &Driver| {
            driver
                .controller()
                .model(entity)
                .and_then(crash_dump::crash_dump)
                .map(|object| object.length)
        };
        let next = match job.step {
            CrashStep::Length => match (
                outcome,
                driver
                    .controller()
                    .model(entity)
                    .and_then(crash_dump::crash_dump),
            ) {
                (Outcome::Done, Some(object)) if object.length == 0 => {
                    Err(ReportKind::CrashDump(entity, CrashReport::Empty))
                }
                (Outcome::Done, Some(object)) => match DumpRead::new(object) {
                    Ok(read) => Ok(CrashStep::Reading(read)),
                    Err(failure) => Err(ReportKind::CrashDump(
                        entity,
                        CrashReport::Failed(failure.to_string()),
                    )),
                },
                _ => Err(failed("its length")),
            },
            CrashStep::Reading(mut read) => {
                let answer = (outcome == Outcome::Done)
                    .then(|| driver.controller_mut().take_memory_read(job.command))
                    .flatten();
                match read.handle(outcome, answer.as_ref()) {
                    Err(failure) => Err(ReportKind::CrashDump(
                        entity,
                        CrashReport::Failed(failure.to_string()),
                    )),
                    Ok(()) if read.done() => Err(ReportKind::CrashDump(
                        entity,
                        CrashReport::Read(read.into_octets()),
                    )),
                    Ok(()) => Ok(CrashStep::Reading(read)),
                }
            }
            CrashStep::Erasing if outcome == Outcome::Done => Ok(CrashStep::Erased),
            CrashStep::Erasing => Err(failed("erasing it")),
            CrashStep::Erased => match (outcome, length(driver)) {
                (Outcome::Done, Some(0)) => Err(ReportKind::CrashDump(entity, CrashReport::Erased)),
                (Outcome::Done, Some(left)) => Err(ReportKind::CrashDump(
                    entity,
                    CrashReport::Failed(format!("{left} bytes left after the erase")),
                )),
                _ => Err(failed("its length after the erase")),
            },
        };
        match next {
            Err(kind) => report(self.generation, kind),
            Ok(step) => {
                let controller = driver.controller_mut();
                job.command = match &step {
                    CrashStep::Reading(read) => {
                        let Some(part) = read.next() else {
                            return;
                        };
                        controller.read_memory(now, entity, &[part])
                    }
                    CrashStep::Erased => controller.read_descriptor(
                        now,
                        entity,
                        DescriptorType::MEMORY_OBJECT,
                        job.index,
                    ),
                    CrashStep::Length | CrashStep::Erasing => return,
                };
                if let CrashStep::Reading(read) = &step
                    && job.reported.elapsed() >= CRASH_REPORTS
                {
                    let (done, total) = read.progress();
                    job.reported = std::time::Instant::now();
                    report(
                        self.generation,
                        ReportKind::CrashDump(entity, CrashReport::Reading { done, total }),
                    );
                }
                job.step = step;
                self.crash = Some(job);
            }
        }
    }

    /// Sends each followed log's read when it is due.
    fn turn(&mut self, driver: &mut Driver) {
        let now = driver.now();
        for (&entity, followed) in &mut self.logs {
            if !followed.following || followed.away || followed.out.is_some() {
                continue;
            }
            let Some(reader) = &mut followed.reader else {
                continue;
            };
            if let Some(reads) = reader.poll_read(now) {
                followed.out = Some(driver.controller_mut().read_memory(now, entity, &reads));
            }
        }
    }
}

/// How often an upload's progress is reported while it writes.
const UPLOAD_REPORTS: Duration = Duration::from_millis(250);

/// The uploads going on.
struct Uploads {
    generation: u64,
    going: Vec<Going>,
}

/// An upload, what was last reported of it, and when.
struct Going {
    upload: Upload,
    reported: Option<Stage>,
    at: std::time::Instant,
}

impl Uploads {
    fn new(generation: u64) -> Self {
        Self {
            generation,
            going: Vec::new(),
        }
    }

    fn start(
        &mut self,
        driver: &mut Driver,
        entity: EntityId,
        index: u16,
        image: Vec<u8>,
        restart: bool,
    ) {
        if self.find(entity, index).is_some() {
            return;
        }
        let now = driver.now();
        let controller = driver.controller_mut();
        let model = controller.model(entity).cloned();
        let object = model
            .as_ref()
            .and_then(|model| model.memory_objects().find(|object| object.index == index));
        let Some(object) = object else {
            // Gone, or not read: nothing goes to it.
            let stage = Stage::Failed(UploadFailure::Refused(
                UploadStep::Upload,
                Outcome::NotPossible,
            ));
            report(
                self.generation,
                ReportKind::Upload {
                    entity,
                    index,
                    stage,
                    advertised: None,
                },
            );
            return;
        };
        let upload = Upload::start(controller, now, entity, &object, image, restart);
        self.going.push(Going {
            upload,
            reported: None,
            at: std::time::Instant::now(),
        });
    }

    fn find(&mut self, entity: EntityId, index: u16) -> Option<&mut Going> {
        self.going
            .iter_mut()
            .find(|going| going.upload.entity_id() == entity && going.upload.index() == index)
    }

    /// Whether an upload to `entity` is under way.
    fn has(&self, entity: EntityId) -> bool {
        self.going
            .iter()
            .any(|going| going.upload.entity_id() == entity)
    }

    fn abort(&mut self, driver: &mut Driver, entity: EntityId, index: u16) {
        let now = driver.now();
        if let Some(going) = self.find(entity, index) {
            going.upload.abort(driver.controller_mut(), now);
        }
    }

    /// Hands the uploads an event: whether it was theirs alone, a command
    /// one of them sent.
    fn take(&mut self, driver: &mut Driver, event: Event) -> bool {
        let now = driver.now();
        match event {
            Event::CommandFinished(command, outcome) => self.going.iter_mut().any(|going| {
                going
                    .upload
                    .handle_finished(driver.controller_mut(), now, command, outcome)
            }),
            Event::EntityOffline(entity_id, _) | Event::EntityRestarted(entity_id) => {
                for going in &mut self.going {
                    going
                        .upload
                        .handle_gone(driver.controller_mut(), now, entity_id);
                }
                // Before the entity's own report, which the app reads as
                // the entity back from its restart.
                self.report_moved(None);
                false
            }
            _ => false,
        }
    }

    /// Hands the uploads the OPERATION_STATUS reports and their timeouts,
    /// reports how they have moved on, and lets go of those ended.
    fn turn(&mut self, driver: &mut Driver) {
        while let Some(status) = driver.controller_mut().poll_operation_status() {
            let now = driver.now();
            for going in &mut self.going {
                if going
                    .upload
                    .handle_status(driver.controller_mut(), now, &status)
                {
                    break;
                }
            }
        }
        let now = driver.now();
        for going in &mut self.going {
            if going.upload.poll_timeout().is_some_and(|due| due <= now) {
                going.upload.handle_timeout(driver.controller_mut(), now);
            }
        }
        self.report_moved(Some(driver.controller()));
        self.going.retain(|going| {
            !(going.upload.is_over() && going.reported == Some(going.upload.stage()))
        });
    }

    /// Reports the uploads that moved on, a few times a second at most
    /// while they write, with the available_index each entity advertises
    /// as `controller` knows it, none while one goes.
    fn report_moved(&mut self, controller: Option<&Controller>) {
        let clock = std::time::Instant::now();
        for going in &mut self.going {
            let stage = going.upload.stage();
            // While it writes, a few times a second.
            let writing = matches!(
                (stage, going.reported),
                (Stage::Writing { .. }, Some(Stage::Writing { .. }))
            );
            if going.reported != Some(stage)
                && (!writing || clock.duration_since(going.at) >= UPLOAD_REPORTS)
            {
                report(
                    self.generation,
                    ReportKind::Upload {
                        entity: going.upload.entity_id(),
                        index: going.upload.index(),
                        stage,
                        advertised: controller
                            .and_then(|controller| controller.entity(going.upload.entity_id()))
                            .map(|entity| entity.adp.available_index),
                    },
                );
                going.reported = Some(stage);
                going.at = clock;
            }
        }
    }
}

/// Asks `entity` whether another controller holds its lock, by letting go
/// of a lock triib does not hold: an entity locked by another refuses
/// with ENTITY_LOCKED, and one not locked stays as it is (IEEE 1722.1,
/// 7.4.2). Asking to lock it instead would take a free lock.
fn ask_lock(controller: &mut Controller, now: Instant, entity: EntityId) -> CommandId {
    controller.lock_entity(now, entity, true)
}

/// Whether what an entity answered [`ask_lock`] says that another
/// controller holds its lock. No answer, or any other, does not.
fn locked_elsewhere(outcome: Outcome) -> bool {
    outcome == Outcome::Refused(Refusal::Aem(AemStatus::ENTITY_LOCKED))
}

/// Sends what `action` asks.
fn act(controller: &mut Controller, now: Instant, action: Action) -> CommandId {
    match action {
        Action::Connect { talker, listener } => controller.connect(now, talker, listener),
        Action::Disconnect { listener } => controller.disconnect(now, listener),
        Action::DisconnectTalker { talker, listener } => {
            controller.disconnect_talker(now, talker, listener)
        }
        Action::Identify(entity_id) => controller.identify(now, entity_id, IDENTIFY),
        Action::SetConfiguration {
            entity,
            configuration,
        } => controller.set_configuration(now, entity, configuration),
        Action::Rename { target, name } => controller.set_name(
            now,
            target.entity,
            target.descriptor_type,
            target.index,
            target.name_index,
            name.as_str(),
        ),
        Action::SetStreamFormat {
            entity,
            descriptor_type,
            index,
            format,
        } => controller.set_stream_format(now, entity, descriptor_type, index, format),
        Action::SetPictureSize {
            entity,
            cluster,
            size,
            ..
        } => controller.set_frame_size(now, entity, cluster, size),
        Action::SetSamplingRate { entity, unit, rate } => {
            controller.set_sampling_rate(now, entity, DescriptorType::AUDIO_UNIT, unit, rate)
        }
        Action::SetClockSource {
            entity,
            domain,
            source,
        } => controller.set_clock_source(now, entity, domain, source),
        Action::Map {
            entity,
            port,
            change: MappingChange::Add,
            mapping,
        } => controller.add_audio_mappings(now, entity, port, &[mapping]),
        Action::Map {
            entity,
            port,
            change: MappingChange::Remove,
            mapping,
        } => controller.remove_audio_mappings(now, entity, port, &[mapping]),
        Action::SetControl {
            entity,
            index,
            values,
        } => controller.set_control(now, entity, index, values.as_slice()),
        Action::SetMaxTransitTime {
            entity,
            output,
            nanoseconds,
        } => controller.set_max_transit_time(now, entity, output, nanoseconds),
    }
}

/// A stream format or picture size set by stopping the stream, which would
/// not take it while it ran, setting it and starting the stream again.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
struct Restart {
    entity: EntityId,
    descriptor_type: DescriptorType,
    index: u16,
    action: Action,
}

impl Restart {
    fn of(action: Action) -> Option<Self> {
        match action {
            Action::SetStreamFormat {
                entity,
                descriptor_type,
                index,
                ..
            }
            | Action::SetPictureSize {
                entity,
                descriptor_type,
                index,
                ..
            } => Some(Self {
                entity,
                descriptor_type,
                index,
                action,
            }),
            _ => None,
        }
    }
}

/// What a command sent was for.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Step {
    /// An action.
    Act(Action),
    /// Stopping the stream.
    Stop(Restart),
    /// Setting the format or picture size while it is stopped.
    Set(Restart),
    /// Starting it again, with how setting it went.
    Start(Restart, Outcome),
}

/// What comes after a step.
#[derive(Debug, PartialEq, Eq)]
enum Then {
    /// The action is done, as the outcome says.
    Finished(Action, Outcome),
    Send(Step),
}

const RUNNING: Outcome = Outcome::Refused(Refusal::Aem(AemStatus::STREAM_IS_RUNNING));

/// What follows `step` finishing with `outcome`.
fn after(step: Step, outcome: Outcome) -> Then {
    match step {
        Step::Act(action) => match Restart::of(action) {
            Some(restart) if outcome == RUNNING => Then::Send(Step::Stop(restart)),
            _ => Then::Finished(action, outcome),
        },
        Step::Stop(restart) if outcome == Outcome::Done => Then::Send(Step::Set(restart)),
        // It goes on as it was, so the change is still refused.
        Step::Stop(restart) => Then::Finished(restart.action, RUNNING),
        // Started again whether or not it took the change.
        Step::Set(restart) => Then::Send(Step::Start(restart, outcome)),
        Step::Start(restart, set) => Then::Finished(restart.action, set),
    }
}

/// The entity `action`, finished as `outcome` says, may have changed more
/// of than it asked, to be read again: a stream's new format can move its
/// entity's sampling rate, and its other streams' formats with it, which
/// the controller does not read again, nor need the entity notify of.
fn moves_more(action: Action, outcome: Outcome) -> Option<EntityId> {
    match action {
        Action::SetStreamFormat { entity, .. } if outcome == Outcome::Done => Some(entity),
        _ => None,
    }
}

/// Sends what `step` asks.
fn send(controller: &mut Controller, now: Instant, step: Step) -> CommandId {
    match step {
        Step::Act(action) => act(controller, now, action),
        Step::Stop(restart) => {
            controller.stop_streaming(now, restart.entity, restart.descriptor_type, restart.index)
        }
        Step::Set(restart) => act(controller, now, restart.action),
        Step::Start(restart, _) => {
            controller.start_streaming(now, restart.entity, restart.descriptor_type, restart.index)
        }
    }
}

/// Entity models kept between runs in the cache folder, one file each.
mod models {
    use std::path::PathBuf;

    use atdecc::cache::{CachedModel, ModelKey};

    fn folder() -> Option<PathBuf> {
        crate::edition::APP
            .cache_dir()
            .map(|dir| dir.join("models"))
    }

    /// The file a model is kept in, named by what it is for.
    fn file(key: &ModelKey) -> Option<PathBuf> {
        // FNV-1a, which stays the same between builds, unlike the hasher
        // the standard library picks.
        let firmware = key
            .firmware
            .bytes()
            .fold(0xcbf2_9ce4_8422_2325u64, |hash, octet| {
                (hash ^ u64::from(octet)).wrapping_mul(0x0100_0000_01b3)
            });
        folder().map(|folder| {
            folder.join(format!(
                "{:016x}-{}-{firmware:016x}.aem",
                key.entity_model_id.0, key.configuration
            ))
        })
    }

    /// Every model kept, leaving out files that do not read as one.
    pub fn load() -> Vec<CachedModel> {
        let Some(entries) = folder().and_then(|folder| std::fs::read_dir(folder).ok()) else {
            return Vec::new();
        };
        entries
            .flatten()
            .filter(|entry| {
                entry
                    .path()
                    .extension()
                    .is_some_and(|extension| extension == "aem")
            })
            .filter_map(|entry| std::fs::read(entry.path()).ok())
            .filter_map(|bytes| CachedModel::decode(&bytes).ok())
            .collect()
    }

    /// Forgets every model kept.
    pub fn clear() {
        let Some(entries) = folder().and_then(|folder| std::fs::read_dir(folder).ok()) else {
            return;
        };
        for entry in entries.flatten() {
            let path = entry.path();
            if path.extension().is_some_and(|extension| extension == "aem")
                && let Err(error) = std::fs::remove_file(&path)
            {
                eprintln!("triib: could not forget {}: {error}", path.display());
            }
        }
    }

    /// Keeps a model, replacing one kept for the same entities.
    pub fn save(model: &CachedModel) {
        let Some(path) = file(&model.key) else {
            return;
        };
        if let Some(folder) = path.parent()
            && std::fs::create_dir_all(folder).is_err()
        {
            return;
        }
        if let Err(error) = scramble_system::atomic::write(&path, &model.encode()) {
            eprintln!("triib: could not keep {}: {error}", path.display());
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    use atdecc::aecp::AemPdu;
    use atdecc::{AecpHeader, AemCommandType, AemStatus, MacAddress};

    const CONTROLLER: EntityId = EntityId(0x9c6b_00ff_fe30_9a2b);
    const AMP: EntityId = EntityId(0xe8f6_0ae0_9220_0000);

    fn frame(sent: bool, message_type: AecpMessageType, unsolicited: bool, to: EntityId) -> Frame {
        let pdu = AemPdu {
            header: AecpHeader {
                message_type,
                status: AemStatus::SUCCESS.0,
                target_entity_id: AMP,
                controller_entity_id: to,
                sequence_id: 7,
            },
            unsolicited,
            controller_request: false,
            command_type: AemCommandType::GET_COUNTERS,
            payload: &[0, 5, 0, 0],
        };
        let mut out = [0; 128];
        let length = pdu.encode(&mut out).unwrap();
        Frame {
            at: std::time::SystemTime::UNIX_EPOCH,
            sent,
            peer: MacAddress([0; 6]),
            bytes: out[..length].to_vec(),
        }
    }

    /// A stream that will not take a format while it runs is stopped,
    /// set and started again, and the action finishes as setting went.
    #[test]
    fn a_running_stream_is_stopped_for_its_format() {
        let action = Action::SetStreamFormat {
            entity: AMP,
            descriptor_type: DescriptorType::STREAM_OUTPUT,
            index: 0,
            format: StreamFormat(0x0205_0220_0040_0800),
        };
        let restart = Restart::of(action).unwrap();
        assert_eq!(
            after(Step::Act(action), Outcome::Done),
            Then::Finished(action, Outcome::Done)
        );
        assert_eq!(
            after(Step::Act(action), RUNNING),
            Then::Send(Step::Stop(restart))
        );
        assert_eq!(
            after(Step::Stop(restart), Outcome::Done),
            Then::Send(Step::Set(restart))
        );
        let bad = Outcome::Refused(Refusal::Aem(AemStatus::BAD_ARGUMENTS));
        assert_eq!(
            after(Step::Set(restart), bad),
            Then::Send(Step::Start(restart, bad))
        );
        // However starting goes, the format went as setting it did.
        assert_eq!(
            after(Step::Start(restart, bad), Outcome::Done),
            Then::Finished(action, bad)
        );
        assert_eq!(
            after(Step::Start(restart, Outcome::Done), Outcome::NoResponse),
            Then::Finished(action, Outcome::Done)
        );
    }

    /// A stream that will not stop keeps refusing the format, and other
    /// refusals finish as they are.
    #[test]
    fn a_stream_that_will_not_stop_keeps_its_format() {
        let format = Action::SetStreamFormat {
            entity: AMP,
            descriptor_type: DescriptorType::STREAM_INPUT,
            index: 1,
            format: StreamFormat(0x0205_0220_0040_0800),
        };
        let restart = Restart::of(format).unwrap();
        let not_implemented = Outcome::Refused(Refusal::Aem(AemStatus::NOT_IMPLEMENTED));
        assert_eq!(
            after(Step::Stop(restart), not_implemented),
            Then::Finished(format, RUNNING)
        );
        assert_eq!(
            after(Step::Act(format), not_implemented),
            Then::Finished(format, not_implemented)
        );
        let size = Action::SetPictureSize {
            entity: AMP,
            descriptor_type: DescriptorType::STREAM_OUTPUT,
            index: 2,
            cluster: 1,
            size: (1280, 720),
        };
        assert_eq!(
            after(Step::Act(size), RUNNING),
            Then::Send(Step::Stop(Restart::of(size).unwrap()))
        );
        // No other change is worth stopping a stream for.
        let rate = Action::SetSamplingRate {
            entity: AMP,
            unit: 0,
            rate: SamplingRate(96_000),
        };
        assert_eq!(
            after(Step::Act(rate), RUNNING),
            Then::Finished(rate, RUNNING)
        );
    }

    /// The entities `next_entity` picks, polled every turn for `seconds`
    /// as the network thread does, with when each was picked.
    fn reads(asked: &mut Asked, silent: &[EntityId], seconds: u64) -> Vec<(Duration, EntityId)> {
        let start = std::time::Instant::now();
        let turns =
            u32::try_from(Duration::from_secs(seconds).as_millis() / TURN.as_millis()).unwrap();
        (0..=turns)
            .map(|turn| TURN * turn)
            .filter_map(|at| {
                asked
                    .next_entity(silent, start + at)
                    .map(|entity| (at, entity))
            })
            .collect()
    }

    /// An entity that sends no notifications is read again every ten
    /// seconds, counting from when it came, not every second.
    #[test]
    fn a_silent_entity_is_read_every_ten_seconds() {
        let at: Vec<Duration> = reads(&mut Asked::default(), &[AMP], 60)
            .into_iter()
            .map(|(at, _)| at)
            .collect();
        let seconds = [10, 20, 30, 40, 50, 60].map(Duration::from_secs);
        assert_eq!(at, seconds);
    }

    /// Entities due together are read a second apart, the one read
    /// longest ago first, and each still every ten seconds.
    #[test]
    fn silent_entities_are_read_a_second_apart() {
        const ESP: EntityId = EntityId(0x0012_3456_789a_0001);
        let read = reads(&mut Asked::default(), &[AMP, ESP], 30);
        let seconds = |entity| {
            read.iter()
                .filter(|(_, read)| *read == entity)
                .map(|(at, _)| at.as_secs())
                .collect::<Vec<_>>()
        };
        assert_eq!(seconds(AMP), [10, 20, 30]);
        assert_eq!(seconds(ESP), [11, 21]);
        // So many that a second apart takes longer than ten seconds, and
        // each is read as often as its turn comes.
        let many: Vec<EntityId> = (1..=20).map(EntityId).collect();
        let read = reads(&mut Asked::default(), &many, 60);
        assert!(
            read.windows(2)
                .all(|pair| pair[1].0 - pair[0].0 >= ENTITY_GAP)
        );
        let first: Vec<Duration> = read
            .iter()
            .filter(|(_, entity)| *entity == many[0])
            .map(|(at, _)| *at)
            .collect();
        assert_eq!(first, [10, 30, 50].map(Duration::from_secs));
    }

    /// An entity read after triib changes it waits ten seconds from then,
    /// and one watched again counts as come anew.
    #[test]
    fn reading_an_entity_starts_its_ten_seconds_again() {
        let start = std::time::Instant::now();
        let at = |seconds| start + Duration::from_secs(seconds);
        let mut asked = Asked::default();
        assert_eq!(asked.next_entity(&[AMP], at(0)), None);
        asked.read(AMP, at(5));
        assert_eq!(asked.next_entity(&[AMP], at(10)), None);
        assert_eq!(asked.next_entity(&[AMP], at(15)), Some(AMP));
        // Gone from the window, as it went offline, then back.
        assert_eq!(asked.next_entity(&[], at(16)), None);
        assert_eq!(asked.next_entity(&[AMP], at(30)), None);
        assert_eq!(asked.next_entity(&[AMP], at(40)), Some(AMP));
    }

    /// Only a new stream format that took is worth reading its entity
    /// again for.
    #[test]
    fn a_new_stream_format_reads_its_entity_again() {
        let format = Action::SetStreamFormat {
            entity: AMP,
            descriptor_type: DescriptorType::STREAM_INPUT,
            index: 0,
            format: StreamFormat(0x0205_0220_0040_0800),
        };
        assert_eq!(moves_more(format, Outcome::Done), Some(AMP));
        assert_eq!(moves_more(format, RUNNING), None);
        assert_eq!(moves_more(format, Outcome::NoResponse), None);
        let rate = Action::SetSamplingRate {
            entity: AMP,
            unit: 0,
            rate: SamplingRate(96_000),
        };
        assert_eq!(moves_more(rate, Outcome::Done), None);
    }

    /// Only an entity saying another controller holds its lock counts as
    /// locked, not one that knows no locks or does not answer.
    #[test]
    fn only_a_refusal_for_a_lock_shows_one() {
        let refused = |status| Outcome::Refused(Refusal::Aem(status));
        assert!(locked_elsewhere(refused(AemStatus::ENTITY_LOCKED)));
        for outcome in [
            Outcome::Done,
            refused(AemStatus::NOT_IMPLEMENTED),
            refused(AemStatus::NOT_SUPPORTED),
            Outcome::NoResponse,
            Outcome::NotPossible,
        ] {
            assert!(!locked_elsewhere(outcome), "{outcome:?}");
        }
    }

    /// Only a notification an entity sends this controller shows that it
    /// tells it what changes.
    #[test]
    fn a_notification_to_us_shows_an_entity_notifies() {
        let response = AecpMessageType::AEM_RESPONSE;
        assert_eq!(
            notifier(&frame(false, response, true, CONTROLLER), CONTROLLER),
            Some(AMP)
        );
        // A response to a command, ours or overheard.
        assert_eq!(
            notifier(&frame(false, response, false, CONTROLLER), CONTROLLER),
            None
        );
        // A notification to another controller.
        assert_eq!(
            notifier(&frame(false, response, true, EntityId(1)), CONTROLLER),
            None
        );
        // What we sent.
        assert_eq!(
            notifier(&frame(true, response, true, CONTROLLER), CONTROLLER),
            None
        );
        let command = AecpMessageType::AEM_COMMAND;
        assert_eq!(
            notifier(&frame(false, command, true, CONTROLLER), CONTROLLER),
            None
        );
    }
}
