//! The Mac App Store's screenshots: triib's window on a stage network made
//! up for them, whose devices are atdecc's own entities on a simulated
//! wire, read and connected by triib's controller as real ones are.
//! `scripts/store-screenshots.sh` draws them.

use std::collections::{BTreeMap, VecDeque};
use std::time::{Duration, SystemTime};

use atdecc::controller::{Config, Controller, DiscoveredEntity};
use atdecc::entity::{
    ClockQuality, EndpointModel, Entity, Gptp, InputReservation, OutputReservation, StreamModel,
};
use atdecc::model::{EntityModel, EnumerationState};
use atdecc::{
    ADP_ACMP_MULTICAST, ClockIdentity, DescriptorType, EntityId, EntityModelId, Instant,
    MacAddress, StreamFormat, StreamId,
};
use iced::Size;

use crate::app::{NetworkState, Triib};
use crate::settings::{EntityField, Settings, View};
use atdecc::blocking::Frame;

/// Integer audio in 32 bits at 48 kHz, eight channels, as AAF.
const AUDIO: StreamFormat = StreamFormat(0x0205_0220_0200_6000);
/// A 48 kHz media clock, as CRF.
const CLOCK: StreamFormat = StreamFormat(0x0410_6001_0000_bb80);

const CONTROLLER: EntityId = EntityId(0x0200_00ff_fe00_0100);
const CONTROLLER_MAC: MacAddress = MacAddress([0x02, 0, 0, 0, 0x01, 0]);

const CORE: u64 = 1;
const STAGE: u64 = 2;
const FRONT: u64 = 3;

/// A device: its name, group, product, bridge, stream outputs and inputs.
type Device = (
    &'static str,
    &'static str,
    &'static str,
    u64,
    &'static [&'static str],
    &'static [&'static str],
);

const DEVICES: [Device; 12] = [
    (
        "FOH console",
        "Front",
        "Console 64",
        FRONT,
        &["Mix", "Matrix", "Clock"],
        &["Stage A", "Stage B", "Radio mics"],
    ),
    (
        "Monitor console",
        "Stage",
        "Console 32",
        STAGE,
        &["Wedges", "In-ears"],
        &["Stage A", "Stage B", "Clock"],
    ),
    (
        "Stage box A",
        "Stage",
        "Stage box 16",
        STAGE,
        &["Inputs 1–8", "Inputs 9–16"],
        &["Outputs", "Clock"],
    ),
    (
        "Stage box B",
        "Stage",
        "Stage box 8",
        STAGE,
        &["Inputs 1–8"],
        &["Outputs", "Clock"],
    ),
    (
        "Radio mics",
        "Stage",
        "Receiver 8",
        STAGE,
        &["Receivers"],
        &["Clock"],
    ),
    (
        "In-ear rack",
        "Stage",
        "Transmitter 8",
        STAGE,
        &[],
        &["Mixes"],
    ),
    ("Wedge amp", "Stage", "Amplifier 8", STAGE, &[], &["Input"]),
    (
        "Main amp left",
        "Front",
        "Amplifier 8",
        FRONT,
        &[],
        &["Input"],
    ),
    (
        "Main amp right",
        "Front",
        "Amplifier 8",
        FRONT,
        &[],
        &["Input"],
    ),
    ("Sub amp", "Front", "Amplifier 4", FRONT, &[], &["Input"]),
    (
        "Recorder",
        "Production",
        "Recorder 16",
        CORE,
        &["Playback"],
        &["Tracks 1–8", "Tracks 9–16", "Clock"],
    ),
    (
        "Broadcast",
        "Production",
        "Interface 8",
        CORE,
        &[],
        &["Programme"],
    ),
];

/// Talker and its stream, listener and its stream, each by name.
const CONNECTIONS: [(&str, &str, &str, &str); 20] = [
    ("Stage box A", "Inputs 1–8", "FOH console", "Stage A"),
    ("Stage box B", "Inputs 1–8", "FOH console", "Stage B"),
    ("Radio mics", "Receivers", "FOH console", "Radio mics"),
    ("Stage box A", "Inputs 1–8", "Monitor console", "Stage A"),
    ("Stage box B", "Inputs 1–8", "Monitor console", "Stage B"),
    ("Monitor console", "Wedges", "Wedge amp", "Input"),
    ("Monitor console", "In-ears", "In-ear rack", "Mixes"),
    ("FOH console", "Mix", "Main amp left", "Input"),
    ("FOH console", "Mix", "Main amp right", "Input"),
    ("FOH console", "Matrix", "Sub amp", "Input"),
    ("FOH console", "Matrix", "Broadcast", "Programme"),
    ("Stage box A", "Inputs 1–8", "Recorder", "Tracks 1–8"),
    ("Stage box A", "Inputs 9–16", "Recorder", "Tracks 9–16"),
    ("FOH console", "Clock", "Monitor console", "Clock"),
    ("FOH console", "Clock", "Stage box A", "Clock"),
    ("FOH console", "Clock", "Stage box B", "Clock"),
    ("FOH console", "Clock", "Radio mics", "Clock"),
    ("FOH console", "Clock", "Recorder", "Clock"),
    ("Monitor console", "Wedges", "Stage box A", "Outputs"),
    ("Monitor console", "In-ears", "Stage box B", "Outputs"),
];

fn place(name: &str) -> usize {
    DEVICES
        .iter()
        .position(|device| device.0 == name)
        .expect("a device")
}

fn stream(names: &[&str], name: &str) -> u16 {
    names
        .iter()
        .position(|&stream| stream == name)
        .expect("a stream") as u16
}

fn mac(place: usize) -> MacAddress {
    MacAddress([0x02, 0, 0, 0, 0x02, 0x11 + 0x0b * place as u8])
}

fn clock(mac: MacAddress) -> ClockIdentity {
    let [a, b, c, d, e, f] = mac.0;
    ClockIdentity(u64::from_be_bytes([a, b, c, 0xff, 0xfe, d, e, f]))
}

fn bridge(number: u64) -> ClockIdentity {
    ClockIdentity(0x0200_00ff_fe00_0300 | number)
}

fn entity_id(place: usize) -> EntityId {
    EntityId(clock(mac(place)).0)
}

fn device(place: usize) -> Entity {
    let (name, group, product, _, outputs, inputs) = DEVICES[place];
    let stream = |name: &&str| {
        let clock = *name == "Clock";
        let format = if clock { CLOCK } else { AUDIO };
        StreamModel {
            name: (*name).to_owned(),
            formats: vec![format],
            current_format: format,
            channels: if clock { 0 } else { 8 },
            unit: 0,
        }
    };
    let clocked = inputs.iter().position(|&input| input == "Clock");
    let mac = mac(place);
    let model = EndpointModel {
        entity_id: entity_id(place),
        entity_model_id: EntityModelId(0x0200_0000_0000_0001 + place as u64),
        entity_name: name.to_owned(),
        group_name: group.to_owned(),
        vendor_name: "Example Audio".to_owned(),
        model_name: product.to_owned(),
        firmware_version: "2.4.1".to_owned(),
        serial_number: format!("EA-{:05}", 20_417 + 131 * place),
        mac,
        interface_name: "eth0".to_owned(),
        clock_identity: clock(mac),
        clock_quality: ClockQuality::grandmaster_capable(248),
        sampling_rates: vec![48_000, 96_000],
        current_sampling_rate: 48_000,
        outputs: outputs.iter().map(stream).collect(),
        inputs: inputs.iter().map(stream).collect(),
        // Its media clock from its clock input, where it has one.
        clock_source: u16::from(clocked.is_some()),
        clock_source_inputs: clocked.map(|input| input as u16).into_iter().collect(),
        logo: None,
        vendor_logo: None,
    };
    let streams: Vec<(StreamId, MacAddress)> = (0..outputs.len())
        .map(|output| {
            let [a, b, c, d, e, f] = mac.0;
            (
                StreamId(u64::from_be_bytes([a, b, c, d, e, f, 0, output as u8])),
                MacAddress([0x91, 0xe0, 0xf0, 0, place as u8, output as u8]),
            )
        })
        .collect();
    Entity::new(model, &streams)
}

/// The wire between the devices and the controller, and every frame the
/// controller sent or heard.
struct Wire {
    controller: Controller,
    devices: Vec<Entity>,
    now: Instant,
    frames: Vec<Frame>,
}

impl Wire {
    fn new() -> Self {
        let mut wire = Self {
            controller: Controller::new(Config::new(CONTROLLER)),
            devices: (0..DEVICES.len()).map(device).collect(),
            now: Instant::ZERO,
            frames: Vec::new(),
        };
        for (place, device) in wire.devices.iter_mut().enumerate() {
            device.start(wire.now);
            let above = DEVICES[place].3;
            let mut path = vec![bridge(CORE)];
            if above != CORE {
                path.push(bridge(above));
            }
            path.push(clock(mac(place)));
            device.set_gptp(
                wire.now,
                Gptp {
                    grandmaster: bridge(CORE),
                    domain: 0,
                    propagation_delay: 212 + 37 * place as u32,
                    as_capable: true,
                    path,
                },
            );
            device.set_counters(DescriptorType::CLOCK_DOMAIN, 0, counters(&[(0, 1)]));
            device.set_counters(
                DescriptorType::AVB_INTERFACE,
                0,
                counters(&[(0, 1), (2, 48_211), (3, 1_204_377), (5, 1)]),
            );
        }
        wire.controller.discover(None);
        wire
    }

    fn heard(&mut self, sent: bool, peer: MacAddress, bytes: &[u8]) {
        self.frames.push(Frame {
            at: SystemTime::UNIX_EPOCH + self.now.since_start(),
            sent,
            peer,
            bytes: bytes.to_vec(),
        });
    }

    fn run(&mut self, time: Duration) {
        let end = self.now + time;
        while self.now < end {
            self.now += Duration::from_millis(5);
            self.controller.handle_timeout(self.now);
            for device in &mut self.devices {
                device.handle_timeout(self.now);
            }
            let mut moving = VecDeque::new();
            loop {
                let mut out = [0; 1500];
                while let Ok(Some(transmit)) = self.controller.poll_transmit(&mut out) {
                    let bytes = out[..transmit.length].to_vec();
                    self.heard(true, transmit.destination, &bytes);
                    moving.push_back((CONTROLLER_MAC, transmit.destination, bytes));
                }
                for (place, device) in self.devices.iter_mut().enumerate() {
                    while let Some((destination, bytes)) = device.poll_transmit() {
                        moving.push_back((mac(place), destination, bytes));
                    }
                }
                let Some((source, destination, bytes)) = moving.pop_front() else {
                    break;
                };
                let everyone = destination == ADP_ACMP_MULTICAST;
                if source != CONTROLLER_MAC && (everyone || destination == CONTROLLER_MAC) {
                    self.heard(false, source, &bytes);
                    let _ = self.controller.handle_frame(self.now, source, &bytes);
                }
                for (place, device) in self.devices.iter_mut().enumerate() {
                    if mac(place) != source && (everyone || destination == mac(place)) {
                        device.handle_frame(self.now, source, &bytes);
                    }
                }
            }
        }
    }

    /// Connects the streams, and has the bridges reserve them.
    fn connect(&mut self) {
        for (talker, output, listener, input) in CONNECTIONS {
            let (talker, listener) = (place(talker), place(listener));
            let output = stream(DEVICES[talker].4, output);
            let input = stream(DEVICES[listener].5, input);
            self.controller.connect(
                self.now,
                (entity_id(talker), output),
                (entity_id(listener), input),
            );
            self.run(Duration::from_millis(200));
            self.devices[talker].set_output_reservation(
                output,
                OutputReservation {
                    ready_listeners: 1,
                    registering: true,
                },
            );
            self.devices[listener].set_input_reservation(
                input,
                InputReservation {
                    talker_registered: true,
                    failure: None,
                    accumulated_latency: 412_000,
                    registering: true,
                },
            );
            self.devices[talker].set_counters(
                DescriptorType::STREAM_OUTPUT,
                output,
                counters(&[(0, 1), (4, 9_214_080)]),
            );
            self.devices[listener].set_counters(
                DescriptorType::STREAM_INPUT,
                input,
                counters(&[(0, 1), (11, 9_214_061)]),
            );
        }
        self.run(Duration::from_secs(2));
    }
}

fn counters(values: &[(usize, u32)]) -> [u32; 32] {
    let mut counters = [0; 32];
    for &(place, value) in values {
        counters[place] = value;
    }
    counters
}

/// Writes the screenshots to the PNG files the variable `STORE_PICTURE`
/// names, with what each shows added.
#[test]
#[ignore = "writes pictures to look at"]
fn pictures() {
    let Ok(path) = std::env::var("STORE_PICTURE") else {
        return;
    };
    let language = std::env::var("WINDOW_LANGUAGE").ok();
    crate::i18n::set_language(language.as_deref());
    let theme = crate::view::tests::picture_theme();
    scramble_ui::motion::set_reduced(true);
    let mut wire = Wire::new();
    wire.run(Duration::from_secs(10));
    wire.connect();
    let entities: BTreeMap<EntityId, DiscoveredEntity> = wire
        .controller
        .entities()
        .map(|entity| (entity.entity_id(), *entity))
        .collect();
    let models: BTreeMap<EntityId, EntityModel> = entities
        .keys()
        .map(|&id| (id, wire.controller.model(id).expect("read").clone()))
        .collect();
    assert_eq!(entities.len(), DEVICES.len(), "every device found");
    for model in models.values() {
        assert_eq!(model.state, EnumerationState::Complete, "read in full");
    }

    for (name, view, inspector) in [
        ("1-connections", View::Matrix, false),
        ("2-network", View::Network, true),
        ("3-stream", View::Network, true),
        ("4-entities", View::Entities, true),
        ("5-log", View::Entities, true),
    ] {
        let interface = interface();
        let settings = Settings {
            interface: Some(interface.name.clone()),
            view,
            inspector,
            entity_columns: vec![
                EntityField::Group,
                EntityField::Product,
                EntityField::Firmware,
                EntityField::Roles,
                EntityField::MediaClock,
            ],
            ..Settings::default()
        };
        let mut triib = Triib::sample(settings, interface, entities.clone(), models.clone());
        triib.presets.clear();
        triib.network_state = NetworkState::Running {
            controller: CONTROLLER,
        };
        let console = entity_id(place("FOH console"));
        triib.selected = Some(console);
        match name {
            "1-connections" | "2-network" => triib.selected = None,
            "3-stream" => {
                triib.network_focus = Some(crate::netmap::Focus::Node(
                    crate::netmap::NodeKey::Entity(console),
                ));
                triib.inspector_tab = crate::view::InspectorTab::Streams;
            }
            "4-entities" => triib.inspector_tab = crate::view::InspectorTab::Entity,
            _ => {
                triib.inspector_tab = crate::view::InspectorTab::Diagnostics;
                let last = wire.frames.len().saturating_sub(60);
                let lines = wire.frames[last..]
                    .iter()
                    .map(|frame| (frame.clone(), crate::log_view::describe(&triib, frame)))
                    .collect();
                triib.log.add(lines);
                triib.settings.log = true;
                triib.settings.log_height = 360.0;
            }
        }
        triib.logos.rescaled(2.0);
        // Two pixels to a point: 2880 by 1800, as the App Store takes.
        let mut simulator = crate::view::tests::simulate(&triib, Size::new(1440.0, 900.0));
        let _ = std::fs::remove_file(format!("{path}-{name}-tiny-skia.png"));
        let snapshot = simulator.snapshot(&theme).expect("draws");
        assert!(
            snapshot
                .matches_image(format!("{path}-{name}.png"))
                .expect("writes")
        );
    }
}

fn interface() -> avb_net::Interface {
    avb_net::Interface {
        name: "en0".to_owned(),
        mac: CONTROLLER_MAC,
        up: true,
        speed: Some(1000),
        physical: true,
        wireless: false,
        hardware_clock: None,
    }
}
