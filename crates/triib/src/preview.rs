//! A video stream's pictures, shown at the bottom of the inspector while it is previewed.

#[cfg(all(
    any(target_os = "linux", target_os = "macos"),
    feature = "video-preview"
))]
mod session;

/// Where this build cannot preview video.
#[cfg(not(all(
    any(target_os = "linux", target_os = "macos"),
    feature = "video-preview"
)))]
mod session {
    #[derive(Debug, Clone)]
    pub enum Playing {}

    impl Playing {
        pub fn view(&self) -> iced::Element<'_, crate::app::Message> {
            match *self {}
        }
    }
}

use atdecc::EntityId;
use atdecc::descriptor::{DescriptorType, StreamDescriptor};
use atdecc::model::EntityModel;
use avb_stream::rvf::RawFormat;
use iced::widget::container;
use iced::{Center, Color, Element, Fill, Length, Subscription, Task};
use scramble_ui::button::{self, Kind, Size};
use scramble_ui::font::{Type, styled};
use scramble_ui::icon::{self, Icon};
use scramble_ui::{column, row, style};

use crate::app::{Message, Triib};
use crate::fl;
use session::Playing;

/// The height of the picture's frame in the pane.
const PICTURE_HEIGHT: f32 = 200.0;

/// Where a previewed stream's frames come: the interface, its stream ID and its destination.
#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct Source {
    pub interface: String,
    pub stream_id: u64,
    pub destination: [u8; 6],
    /// The raw video it carries, or none for compressed video.
    pub raw: Option<RawFormat>,
}

/// The stream previewed and what it has shown so far.
#[derive(Debug)]
pub struct Preview {
    /// The entity, whether the stream is an input, and its index.
    pub stream: (EntityId, bool, u16),
    /// The stream's name and its entity's as the preview began, shown while the entity is away.
    pub names: (String, String),
    pub playing: Option<Playing>,
    /// Frames, lost, pictures, dropped, late and skipped, as `avb_stream::cvf::Counts` reads them.
    pub counts: [u64; 6],
    pub failure: Option<String>,
}

impl Preview {
    /// The stream's entity, descriptor type and index.
    pub fn descriptor(&self) -> (EntityId, DescriptorType, u16) {
        let (entity, input, index) = self.stream;
        let descriptor_type = if input {
            DescriptorType::STREAM_INPUT
        } else {
            DescriptorType::STREAM_OUTPUT
        };
        (entity, descriptor_type, index)
    }
}

/// What the preview's threads report.
#[derive(Debug, Clone)]
pub enum Event {
    /// The threads began on the stream's source, first or after it changed.
    Started,
    Playing(Playing),
    Counts([u64; 6]),
    Failed(String),
}

#[derive(Debug, Clone)]
pub enum Ask {
    /// Preview a stream: the entity, whether the stream is an input, and its index.
    Start(EntityId, bool, u16),
    Stop,
    Event(Event),
}

/// Whether this build can preview video.
pub fn supported() -> bool {
    cfg!(all(
        any(target_os = "linux", target_os = "macos"),
        feature = "video-preview"
    ))
}

pub fn update(triib: &mut Triib, ask: Ask) -> Task<Message> {
    match ask {
        Ask::Start(entity, input, index) => {
            let names = (
                triib
                    .models
                    .get(&entity)
                    .and_then(|model| name(triib, entity, model, input, index))
                    .unwrap_or_else(|| fl!("common-unnamed")),
                triib.entity_name_of(entity),
            );
            triib.preview = source_of(triib, entity, input, index).map(|_| Preview {
                stream: (entity, input, index),
                names,
                playing: None,
                counts: [0; 6],
                failure: None,
            });
        }
        Ask::Stop => triib.preview = None,
        Ask::Event(event) => {
            if let Some(preview) = &mut triib.preview {
                match event {
                    Event::Started => {
                        preview.playing = None;
                        preview.counts = [0; 6];
                        preview.failure = None;
                    }
                    Event::Playing(playing) => preview.playing = Some(playing),
                    Event::Counts(counts) => preview.counts = counts,
                    Event::Failed(reason) => preview.failure = Some(reason),
                }
            }
        }
    }
    Task::none()
}

/// Where the frames of an entity's stream come, when it is video this computer can decode and its address is known.
pub fn source_of(triib: &Triib, entity: EntityId, input: bool, index: u16) -> Option<Source> {
    let interface = triib.settings.interface.clone()?;
    let model = triib.models.get(&entity)?;
    let stream = model.streams(input).find(|stream| stream.index == index)?;
    let raw = avb_stream::rvf::raw_format(stream.current_format);
    match raw {
        Some(format) if format.packing().is_none() || format.interlaced => return None,
        Some(_) => {}
        None => {
            avb_stream::cvf::video_format(stream.current_format)?;
        }
    }
    let (stream_id, destination, _) = crate::view::addressing(model, &stream)?;
    let stream_id = stream_id.filter(|id| id.0 != 0)?.0;
    let destination = destination.filter(|mac| mac.0 != [0; 6])?.0;
    Some(Source {
        interface,
        stream_id,
        destination,
        raw,
    })
}

/// Why a stream previewed has no source now: its entity, `entity_name`, is away, or its input is bound to no talker.
fn sourceless(
    triib: &Triib,
    entity: EntityId,
    entity_name: &str,
    input: bool,
    index: u16,
) -> Option<String> {
    if !triib.entities.contains_key(&entity) {
        return Some(fl!("inspector-offline", entity = entity_name.to_owned()));
    }
    let model = triib.models.get(&entity)?;
    let unbound = input
        && model
            .binding(index)
            .is_none_or(|binding| binding.talker_stream().is_none());
    unbound.then(|| fl!("stream-not-connected"))
}

/// The Preview button of a stream the inspector shows, where it can be previewed.
pub fn start_button<'a>(
    triib: &Triib,
    entity: EntityId,
    stream: &StreamDescriptor<'_>,
) -> Option<Element<'a, Message>> {
    if !supported() {
        return None;
    }
    let input = stream.is_input();
    source_of(triib, entity, input, stream.index)?;
    let shown = triib
        .preview
        .as_ref()
        .is_some_and(|preview| preview.stream == (entity, input, stream.index));
    let start = Message::Preview(Ask::Start(entity, input, stream.index));
    Some(
        button::with_icon(Kind::Tonal, Icon::PlayArrow, fl!("stream-preview"))
            .on_press_maybe((!shown).then_some(start))
            .into(),
    )
}

/// The previewed stream's threads while the inspector is open, started again when its source changes.
#[cfg(all(
    any(target_os = "linux", target_os = "macos"),
    feature = "video-preview"
))]
pub fn subscription(triib: &Triib) -> Subscription<Message> {
    let source = triib
        .preview
        .as_ref()
        .filter(|_| triib.settings.inspector)
        .and_then(|preview| {
            let (entity, input, index) = preview.stream;
            source_of(triib, entity, input, index)
        });
    match source {
        Some(source) => Subscription::run_with(source, session::events)
            .map(|event| Message::Preview(Ask::Event(event))),
        None => Subscription::none(),
    }
}

#[cfg(not(all(
    any(target_os = "linux", target_os = "macos"),
    feature = "video-preview"
)))]
pub fn subscription(_triib: &Triib) -> Subscription<Message> {
    Subscription::none()
}

/// The inspector's `sheet` with the preview's pane under it while a stream is previewed.
pub fn under<'a>(
    triib: &'a Triib,
    sheet: Element<'a, Message>,
    width: Length,
) -> Element<'a, Message> {
    match pane(triib) {
        Some(pane) => column![sheet, container(pane).width(width).style(style::chrome)].into(),
        None => sheet,
    }
}

/// The stream's name and its entity's, its latest picture, and how it comes.
fn pane(triib: &Triib) -> Option<Element<'_, Message>> {
    let preview = triib.preview.as_ref()?;
    let (entity, input, index) = preview.stream;
    let stream_name = triib
        .models
        .get(&entity)
        .and_then(|model| name(triib, entity, model, input, index))
        .unwrap_or_else(|| preview.names.0.clone());
    let entity_name = match triib.entity_or_heard(entity) {
        Some(_) => triib.entity_name_of(entity),
        None => preview.names.1.clone(),
    };
    let titles = column![
        styled(stream_name, Type::TitleSmall),
        styled(entity_name.clone(), Type::BodySmall).style(style::on_surface_variant),
    ]
    .spacing(2)
    .width(Fill);
    let stop = button::with_icon(Kind::Text, Icon::Stop, fl!("preview-stop"))
        .size(Size::ExtraSmall)
        .on_press(Message::Preview(Ask::Stop));
    let header = row![icon::icon(Icon::Videocam, 20), titles, stop]
        .spacing(12)
        .align_y(Center);
    let away = match source_of(triib, entity, input, index) {
        Some(_) => None,
        None => sourceless(triib, entity, &entity_name, input, index),
    };
    let shown: Element<'_, Message> = match (away, &preview.failure, &preview.playing) {
        (Some(reason), _, _) => note(reason),
        (None, Some(reason), _) => note(fl!("preview-failed", reason = reason.clone())),
        (None, None, Some(playing)) => playing.view(),
        (None, None, None) => note(fl!("preview-waiting")),
    };
    let frame = container(shown)
        .width(Fill)
        .height(PICTURE_HEIGHT)
        .align_x(Center)
        .align_y(Center)
        .style(|_| container::Style {
            background: Some(Color::BLACK.into()),
            border: iced::border::rounded(4.0),
            ..container::Style::default()
        });
    let [_, lost, pictures, _, late, _] = preview.counts;
    let counts = styled(
        fl!(
            "preview-counts",
            pictures = pictures,
            lost = lost,
            late = late
        ),
        Type::BodySmall,
    )
    .style(style::on_surface_variant);
    Some(
        column![header, frame, counts]
            .spacing(8)
            .padding(iced::Padding {
                top: 12.0,
                right: 24.0,
                bottom: 12.0,
                left: 24.0,
            })
            .into(),
    )
}

/// The name of an entity's stream, where its model has it.
fn name(
    triib: &Triib,
    entity: EntityId,
    model: &EntityModel,
    input: bool,
    index: u16,
) -> Option<String> {
    let stream = model.streams(input).find(|stream| stream.index == index)?;
    Some(crate::view::stream_name(triib, entity, model, &stream))
}

/// A line of text on the picture's dark frame.
fn note<'a>(text: String) -> Element<'a, Message> {
    styled(text, Type::BodyMedium)
        .style(|_| iced::widget::text::Style {
            color: Some(Color::from_rgb(0.8, 0.8, 0.8)),
        })
        .into()
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;

    use std::collections::BTreeMap;

    use atdecc::descriptor::DescriptorType;
    use atdecc::stream_format::StreamFormat;
    use atdecc::{DiscoveredEntity, MacAddress};
    use avb_net::Interface;

    use crate::settings::{Settings, View};
    use crate::view::tests::{WIFI_ESP, WIRED_ESP, bench, camera, reread};

    /// The wired ESP32 as a monitor: its stream input 0 takes MJPEG and is bound to the Wi-Fi ESP32's output 2.
    pub(crate) fn monitor(
        entities: &BTreeMap<EntityId, DiscoveredEntity>,
        models: &BTreeMap<EntityId, EntityModel>,
    ) -> EntityModel {
        monitor_of(entities, models, MJPEG, &[(0, WIFI_ESP, 2)])
    }

    /// The wired ESP32 as a monitor whose stream input 0 takes `format`, bound as `bound` says.
    fn monitor_of(
        entities: &BTreeMap<EntityId, DiscoveredEntity>,
        models: &BTreeMap<EntityId, EntityModel>,
        format: StreamFormat,
        bound: &[(u16, EntityId, u16)],
    ) -> EntityModel {
        reread(
            entities,
            models,
            WIRED_ESP,
            |descriptors| {
                only(
                    descriptors
                        .get_mut(&(DescriptorType::STREAM_INPUT.0, 0))
                        .unwrap(),
                    format,
                );
            },
            &[],
            bound,
            true,
        )
    }

    /// The wired ESP32 as the lectern's camera: its stream output 0, named Camera, sends MJPEG.
    pub(crate) fn lectern_camera(
        entities: &BTreeMap<EntityId, DiscoveredEntity>,
        models: &BTreeMap<EntityId, EntityModel>,
    ) -> EntityModel {
        reread(
            entities,
            models,
            WIRED_ESP,
            |descriptors| {
                let output = descriptors
                    .get_mut(&(DescriptorType::STREAM_OUTPUT.0, 0))
                    .unwrap();
                output[4..68].fill(0);
                output[4..10].copy_from_slice(b"Camera");
                only(output, MJPEG);
            },
            &[],
            &[],
            true,
        )
    }

    /// MJPEG at 1920×1080.
    const MJPEG: StreamFormat = StreamFormat(0x0302_0080_0001_f087);

    /// Sets a stream descriptor's format, and every format it lists, to `format`.
    fn only(stream: &mut [u8], format: StreamFormat) {
        let octets = format.0.to_be_bytes();
        stream[74..82].copy_from_slice(&octets);
        let offset = usize::from(u16::from_be_bytes([stream[82], stream[83]]));
        let count = usize::from(u16::from_be_bytes([stream[84], stream[85]]));
        for place in 0..count {
            let at = offset + 8 * place;
            stream[at..at + 8].copy_from_slice(&octets);
        }
    }

    /// Color bars playing, for pictures of the pane; none where this build cannot play them.
    #[cfg(not(all(
        any(target_os = "linux", target_os = "macos"),
        feature = "video-preview"
    )))]
    pub(crate) fn bars() -> Option<Playing> {
        None
    }

    /// Color bars playing, 640×360, for pictures of the pane.
    #[cfg(all(
        any(target_os = "linux", target_os = "macos"),
        feature = "video-preview"
    ))]
    pub(crate) fn bars() -> Option<Playing> {
        use scramble_media::{LiveItem, LiveRaw, Matrix, Sampling};

        const COLORS: [[u8; 3]; 7] = [
            [180, 128, 128],
            [162, 44, 142],
            [131, 156, 44],
            [112, 72, 58],
            [84, 184, 198],
            [65, 100, 212],
            [35, 212, 114],
        ];
        let plane = |sample: usize, width: usize| -> Vec<u8> {
            let row = (0..width).map(|column| COLORS[column * COLORS.len() / width][sample]);
            row.collect::<Vec<u8>>().repeat(360)
        };
        Some(session::tests::playing(LiveItem::Raw(LiveRaw {
            width: 640,
            height: 360,
            sampling: Sampling::Yuv422,
            y: plane(0, 640),
            cb: plane(1, 320),
            cr: plane(2, 320),
            matrix: Matrix::Bt601,
            full_range: false,
            at: None,
        })))
    }

    fn sample(
        entities: BTreeMap<EntityId, DiscoveredEntity>,
        models: BTreeMap<EntityId, EntityModel>,
    ) -> Triib {
        let interface = Interface {
            name: "enp6s0".to_owned(),
            mac: MacAddress([0x9c, 0x6b, 0x00, 0x30, 0x9a, 0x2b]),
            up: true,
            speed: Some(1000),
            physical: true,
            wireless: false,
            hardware_clock: Some(0),
        };
        let settings = Settings {
            interface: Some(interface.name.clone()),
            view: View::Entities,
            inspector: true,
            ..Settings::default()
        };
        Triib::sample(settings, interface, entities, models)
    }

    /// A bound MJPEG input is previewed from its talker's stream and address; its audio streams, and a camera's output whose address is not known, have nothing to preview.
    #[test]
    fn video_streams_have_a_source_to_preview() {
        let (entities, mut models) = bench();
        let model = monitor(&entities, &models);
        models.insert(WIRED_ESP, model);
        let mut triib = sample(entities, models);
        let source = source_of(&triib, WIRED_ESP, true, 0).expect("its source");
        assert_eq!(
            source,
            Source {
                interface: "enp6s0".to_owned(),
                stream_id: (WIFI_ESP.0 & !0xffff) | 2,
                destination: [0x91, 0xe0, 0xf0, 0x00, 0x6a, 0x20],
                raw: None,
            }
        );
        let model = triib.models.get(&WIRED_ESP).unwrap();
        let audio = model
            .streams(false)
            .find(|stream| !crate::video::is_video(stream) && !stream.is_media_clock())
            .map(|stream| stream.index)
            .unwrap();
        assert_eq!(source_of(&triib, WIRED_ESP, false, audio), None);
        let _ = update(&mut triib, Ask::Start(WIRED_ESP, true, 0));
        assert!(triib.preview.is_some());
        let _ = update(&mut triib, Ask::Event(Event::Counts([9, 1, 3, 0, 2, 0])));
        assert_eq!(triib.preview.as_ref().unwrap().counts[2], 3);
        let _ = update(&mut triib, Ask::Stop);
        assert!(triib.preview.is_none());
        let (entities, mut models) = bench();
        let model = camera(&entities, &models);
        models.insert(WIRED_ESP, model);
        let triib = sample(entities, models);
        assert_eq!(source_of(&triib, WIRED_ESP, false, 0), None);
    }

    /// Raw video is previewed as Basic Video's 4:2:2 and the ESP32-P4's 4:2:0, interlaced or 10-bit not; a new source shows no old picture; an unbound input and an entity away say so.
    #[test]
    fn raw_video_is_previewed_and_its_absence_said() {
        let basic = avb_stream::rvf::basic_format(320, 240, 0x15);
        let esp = StreamFormat(0x0701_1215_0140_00f0);
        for format in [basic, esp] {
            let (entities, mut models) = bench();
            let model = monitor_of(&entities, &models, format, &[(0, WIFI_ESP, 2)]);
            models.insert(WIRED_ESP, model);
            let triib = sample(entities, models);
            let source = source_of(&triib, WIRED_ESP, true, 0).expect("its source");
            assert_eq!(source.raw, avb_stream::rvf::raw_format(format));
        }
        for unread in [
            StreamFormat(0x0718_1315_0140_00f0),
            StreamFormat(0x0708_2315_0140_00f0),
        ] {
            let (entities, mut models) = bench();
            let model = monitor_of(&entities, &models, unread, &[(0, WIFI_ESP, 2)]);
            models.insert(WIRED_ESP, model);
            let triib = sample(entities, models);
            assert_eq!(source_of(&triib, WIRED_ESP, true, 0), None, "{unread}");
        }
        let (entities, mut models) = bench();
        let model = monitor_of(&entities, &models, basic, &[(0, WIFI_ESP, 2)]);
        models.insert(WIRED_ESP, model);
        let mut triib = sample(entities, models);
        let _ = update(&mut triib, Ask::Start(WIRED_ESP, true, 0));
        if let Some(playing) = bars() {
            let _ = update(&mut triib, Ask::Event(Event::Playing(playing)));
            assert!(triib.preview.as_ref().unwrap().playing.is_some());
        }
        let _ = update(&mut triib, Ask::Event(Event::Counts([9, 1, 3, 0, 2, 0])));
        let _ = update(&mut triib, Ask::Event(Event::Started));
        let preview = triib.preview.as_ref().unwrap();
        assert!(preview.playing.is_none() && preview.counts == [0; 6]);
        assert_eq!(
            preview.descriptor(),
            (WIRED_ESP, DescriptorType::STREAM_INPUT, 0)
        );
        assert_eq!(sourceless(&triib, WIRED_ESP, "monitor", true, 0), None);
        let names = triib.preview.as_ref().unwrap().names.clone();
        assert_eq!(names.1, triib.entity_name_of(WIRED_ESP));
        triib.entities.remove(&WIRED_ESP);
        triib.models.remove(&WIRED_ESP);
        let away = sourceless(&triib, WIRED_ESP, "monitor", true, 0).expect("why");
        assert!(
            away.contains("monitor") && away.contains("offline"),
            "{away}"
        );
        let (entities, mut models) = bench();
        let model = monitor_of(&entities, &models, basic, &[]);
        models.insert(WIRED_ESP, model);
        let triib = sample(entities, models);
        assert_eq!(source_of(&triib, WIRED_ESP, true, 0), None);
        assert_eq!(
            sourceless(&triib, WIRED_ESP, "monitor", true, 0),
            Some(fl!("stream-not-connected"))
        );
    }
}
