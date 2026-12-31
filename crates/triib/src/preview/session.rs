//! The preview's threads: the stream's reservation, its frames from the port, and its pictures played for the pane.

use std::cell::RefCell;
use std::collections::HashSet;
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::mpsc::{self, RecvTimeoutError};
use std::time::{Duration, Instant};

use avb_net::MacAddress;
use avb_stream::cvf::receive::Receiving;
use avb_stream::cvf::{Codec, Coded, Counts};
use avb_stream::reservation::{Heard, Input, Reservation};
use avb_stream::rvf::{self, Packing, Picture, RawFormat};
use iced::futures::channel::mpsc::Sender;
use iced::mouse::Cursor;
use iced::widget::{canvas, image, stack};
use iced::{Element, Fill, Point, Rectangle, Size};
use scramble_media::{
    LiveCodec, LiveItem, LivePicture, LiveRaw, LiveVideo, Matrix, Options, Player, Sampling,
};
use scramble_media_view::{Screen, Video};

use super::{Event, Source};
use crate::app::Message;

/// Pictures waiting to be decoded, past which the receiver skips to the next key picture.
const WAITING: usize = 4;
/// How often the counts go to the pane.
const COUNTS_EVERY: Duration = Duration::from_millis(500);
/// The longest the threads wait before looking whether to stop.
const TICK: Duration = Duration::from_millis(100);
/// How long before trying again to reserve the stream where no participant could be had.
const RETRY: Duration = Duration::from_secs(1);

/// `colorspace` codes of IEEE 1722-2016's Table 43.
const BT709: u8 = 8;
const BT2020: u8 = 9;

/// The events of a stream previewed, from threads that run until the pane stops listening.
pub fn events(source: &Source) -> impl iced::futures::Stream<Item = Event> + use<> {
    let source = source.clone();
    let (sender, receiver) = iced::futures::channel::mpsc::channel(2);
    let _ = std::thread::Builder::new()
        .name("preview".into())
        .spawn(move || run(&source, sender));
    receiver
}

/// Reserves the stream, takes its frames and plays its pictures, until the pane goes.
fn run(source: &Source, mut events: Sender<Event>) {
    let _ = events.try_send(Event::Started);
    let stop = Arc::new(AtomicBool::new(false));
    let reserving = {
        let source = source.clone();
        let stop = stop.clone();
        std::thread::Builder::new()
            .name("preview-msrp".into())
            .spawn(move || reserve(&source, &stop))
    };
    match source.raw {
        Some(format) => raw(source, format, &mut events),
        None => coded(source, &mut events),
    }
    stop.store(true, Ordering::Relaxed);
    if let Ok(reserving) = reserving {
        let _ = reserving.join();
    }
}

/// Takes the stream's compressed pictures and plays them.
fn coded(source: &Source, events: &mut Sender<Event>) {
    let (sink, pictures) = mpsc::sync_channel(WAITING);
    let counts = Arc::new(Counts::default());
    let receiving = Receiving::start(
        &source.interface,
        source.stream_id,
        MacAddress(source.destination),
        sink,
        counts.clone(),
    );
    match receiving {
        Ok(_receiving) => show(pictures, coded_item, || counts.read(), events),
        Err(error) => {
            let _ = events.try_send(Event::Failed(error.to_string()));
        }
    }
}

/// Takes the stream's raw pictures and plays them.
fn raw(source: &Source, format: RawFormat, events: &mut Sender<Event>) {
    let (sink, pictures) = mpsc::sync_channel(WAITING);
    let counts = Arc::new(rvf::Counts::default());
    let receiving = rvf::receive::Receiving::start(
        &source.interface,
        source.stream_id,
        MacAddress(source.destination),
        format,
        sink,
        counts.clone(),
    );
    match receiving {
        Ok(_receiving) => {
            let item = |picture: Picture| raw_item(&picture);
            show(pictures, item, || counts.read(), events);
        }
        Err(error) => {
            let _ = events.try_send(Event::Failed(error.to_string()));
        }
    }
}

/// Plays the pictures that come and hands the pane the player and the counts, until the pane stops listening or the player fails.
fn show<T: Send + 'static>(
    pictures: mpsc::Receiver<T>,
    item: impl Fn(T) -> LiveItem + Send + 'static,
    counted: impl Fn() -> [u64; 6],
    events: &mut Sender<Event>,
) {
    idle();
    let (heard, playing) = mpsc::channel();
    let player = play(pictures, item, move |event| {
        let _ = heard.send(event);
    });
    let player = Playing(Arc::new((player, Screen::default())));
    let mut counts_at = Instant::now();
    while !events.is_closed() {
        match playing.recv_timeout(TICK) {
            Ok(scramble_media::Event::Opened { .. }) => {
                let _ = events.try_send(Event::Playing(player.clone()));
            }
            Ok(scramble_media::Event::Failed(reason)) => {
                let _ = events.try_send(Event::Failed(reason));
                return;
            }
            Ok(_) | Err(RecvTimeoutError::Timeout) => {}
            Err(RecvTimeoutError::Disconnected) => return,
        }
        if counts_at.elapsed() >= COUNTS_EVERY {
            counts_at = Instant::now();
            let _ = events.try_send(Event::Counts(counted()));
        }
    }
}

/// A player of the pictures that come.
fn play<T: Send + 'static>(
    pictures: mpsc::Receiver<T>,
    item: impl Fn(T) -> LiveItem + Send + 'static,
    events: impl Fn(scramble_media::Event) + Send + 'static,
) -> Player {
    let next = move |wait| match pictures.recv_timeout(wait) {
        Ok(picture) => Some(item(picture)),
        Err(RecvTimeoutError::Timeout) => None,
        Err(RecvTimeoutError::Disconnected) => {
            std::thread::sleep(wait);
            None
        }
    };
    let options = Options {
        hardware: true,
        live_video: Some(LiveVideo::new(Box::new(next))),
        ..Options::default()
    };
    let source = scramble_media::Source::Live {
        id: "preview".to_owned(),
        name: "preview".to_owned(),
    };
    Player::open(source, options, events)
}

/// The stream's player, for the pane.
#[derive(Clone)]
pub struct Playing(Arc<(Player, Screen)>);

impl std::fmt::Debug for Playing {
    fn fmt(&self, formatter: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        formatter.write_str("Playing")
    }
}

impl Playing {
    pub fn view(&self) -> Element<'_, Message> {
        let (player, screen) = &*self.0;
        let software = canvas(Software(player)).width(Fill).height(Fill);
        stack![Video::new(player, screen), software].into()
    }
}

/// Draws the player's picture where the window is drawn in software, which has no shaders.
struct Software<'a>(&'a Player);

impl canvas::Program<Message> for Software<'_> {
    /// The picture last converted, by its ID.
    type State = RefCell<Option<(u64, image::Handle, Size)>>;

    fn draw(
        &self,
        state: &Self::State,
        renderer: &iced::Renderer,
        _theme: &iced::Theme,
        bounds: Rectangle,
        _cursor: Cursor,
    ) -> Vec<canvas::Geometry> {
        if !matches!(renderer, iced::Renderer::Secondary(_)) {
            return Vec::new();
        }
        let Some(picture) = self.0.picture() else {
            return Vec::new();
        };
        let mut shown = state.borrow_mut();
        if shown.as_ref().is_none_or(|(id, ..)| *id != picture.id) {
            *shown = picture.to_rgba().map(|(width, height, pixels)| {
                let size = Size::new(width as f32, height as f32);
                (
                    picture.id,
                    image::Handle::from_rgba(width, height, pixels),
                    size,
                )
            });
        }
        let Some((_, handle, size)) = &*shown else {
            return Vec::new();
        };
        let fitted = iced::ContentFit::Contain.fit(*size, bounds.size());
        let at = Point::new(
            (bounds.width - fitted.width) / 2.0,
            (bounds.height - fitted.height) / 2.0,
        );
        let mut frame = canvas::Frame::new(renderer, bounds.size());
        frame.draw_image(Rectangle::new(at, fitted), handle);
        vec![frame.into_geometry()]
    }
}

/// The picture as it comes, coded, for the player.
fn coded_item(coded: Coded) -> LiveItem {
    LiveItem::Coded(LivePicture {
        codec: match coded.codec {
            Codec::H264 => LiveCodec::H264,
            Codec::Mjpeg => LiveCodec::Mjpeg,
        },
        data: coded.data,
        key: coded.key,
        at: coded.at,
    })
}

/// The raw picture as it comes, for the player, its YCbCr in limited range.
fn raw_item(picture: &Picture) -> LiveItem {
    let planes = picture.planes();
    LiveItem::Raw(LiveRaw {
        width: u32::from(picture.format.width),
        height: u32::from(picture.format.height),
        sampling: match picture.packing {
            Packing::Uyvy => Sampling::Yuv422,
            Packing::Yuv420Pairs => Sampling::Yuv420,
        },
        y: planes.y,
        cb: planes.cb,
        cr: planes.cr,
        matrix: match picture.format.colorspace {
            BT709 => Matrix::Bt709,
            BT2020 => Matrix::Bt2020,
            _ => Matrix::Bt601,
        },
        full_range: false,
        at: picture.last_at,
    })
}

/// Runs the calling thread in the idle class, below every stream's thread.
#[cfg(target_os = "linux")]
#[allow(unsafe_code)]
fn idle() {
    let parameters = libc::sched_param { sched_priority: 0 };
    // SAFETY: `parameters` is valid for the call, and 0 names the calling thread.
    let _ = unsafe { libc::sched_setscheduler(0, libc::SCHED_IDLE, &parameters) };
}

/// Runs the calling thread as utility work, below the user's own and every stream's thread.
#[cfg(target_os = "macos")]
#[allow(unsafe_code)]
fn idle() {
    // SAFETY: takes no pointers and changes only the calling thread.
    let _ = unsafe { libc::pthread_set_qos_class_self_np(libc::qos_class_t::QOS_CLASS_UTILITY, 0) };
}

/// Declares this computer a listener of the stream, through the port's participant where a program shares it, else through participants of its own, until `stop`.
fn reserve(source: &Source, stop: &AtomicBool) {
    let started = Instant::now();
    let (sender, inputs) = mpsc::channel::<Input>();
    let listened = HashSet::from([source.stream_id]);
    let mut generation = 0;
    let mut reservation: Option<Reservation> = None;
    while !stop.load(Ordering::Relaxed) {
        let since = started.elapsed();
        let Some(held) = reservation.as_mut() else {
            generation += 1;
            reservation = reserved(source, &sender, generation, since);
            if reservation.is_none() {
                std::thread::sleep(RETRY);
            }
            continue;
        };
        let wait = held
            .poll_timeout()
            .map_or(TICK, |due| due.saturating_sub(since).min(TICK));
        let input = inputs.recv_timeout(wait);
        let since = started.elapsed();
        match input {
            Ok(Input::Msrp(bytes)) => held.handle_msrp(since, &bytes),
            Ok(Input::Mvrp(bytes)) => held.handle_mvrp(since, &bytes),
            Ok(Input::Shared(notice)) => {
                if let Some(heard) = held.handle_notice(notice, &listened) {
                    follow(held, since, heard);
                }
            }
            Ok(Input::SharedClosed(closed)) => {
                if held.generation() == Some(closed) {
                    reservation = None;
                    continue;
                }
            }
            Err(_) => {}
        }
        held.handle_timeout(since);
        for heard in held.poll_heard(&listened) {
            follow(held, since, heard);
        }
        held.send();
    }
    if let Some(mut held) = reservation {
        let since = started.elapsed();
        held.unlisten(since, source.stream_id);
        held.close(since);
    }
}

/// The participants the stream is reserved through, listening to it.
fn reserved(
    source: &Source,
    sender: &mpsc::Sender<Input>,
    generation: u64,
    since: Duration,
) -> Option<Reservation> {
    let mut reservation = Reservation::share(&source.interface, sender, generation, since)
        .or_else(|| {
            let mac = avb_net::interfaces::mac_of(&source.interface)?;
            Reservation::own(&source.interface, mac, sender).ok()
        })?;
    reservation.begin(since);
    reservation.leave_all(since);
    if let Some(heard) = reservation.listen(source.stream_id) {
        follow(&mut reservation, since, heard);
    }
    reservation.send();
    Some(reservation)
}

/// Declares the listener for the talker heard, or withdraws it while none declares the stream.
fn follow(reservation: &mut Reservation, since: Duration, heard: Heard) {
    if let Heard::Talker(stream_id, talker) = heard {
        reservation.follow(since, stream_id, talker.as_ref());
    }
}

#[cfg(test)]
pub mod tests {
    use super::*;

    /// A player shown `item`, once it has a picture.
    pub fn playing(item: LiveItem) -> Playing {
        let (sink, pictures) = mpsc::sync_channel(1);
        let player = play(pictures, |item| item, |_| {});
        sink.send(item).unwrap();
        let playing = Playing(Arc::new((player, Screen::default())));
        let started = Instant::now();
        while playing.0.0.picture().is_none() {
            assert!(started.elapsed() < Duration::from_secs(20), "no picture");
            std::thread::sleep(Duration::from_millis(5));
        }
        playing
    }

    /// The picture's size and first pixel in RGBA.
    fn shown(item: LiveItem) -> ((u32, u32), [u8; 4]) {
        let picture = playing(item).0.0.picture().expect("a picture");
        let (width, height, pixels) = picture.to_rgba().expect("RGBA pixels");
        let &[red, green, blue, alpha] = &pixels[..4] else {
            panic!("a pixel");
        };
        ((width, height), [red, green, blue, alpha])
    }

    /// A JPEG and an H.264 key picture as a stream carries them play, the JPEG's red at full range.
    #[test]
    fn coded_pictures_play() {
        let coded = |codec, data: &[u8]| {
            coded_item(Coded {
                codec,
                data: data.to_vec(),
                key: true,
                at: None,
            })
        };
        let red = coded(Codec::Mjpeg, include_bytes!("../../tests/video/red.jpg"));
        let (size, [red, green, blue, alpha]) = shown(red);
        assert_eq!(size, (16, 16));
        assert!(
            red > 240 && green < 16 && blue < 16 && alpha == 255,
            "{red} {green} {blue}"
        );
        let key = coded(Codec::H264, include_bytes!("../../tests/video/key.h264"));
        assert_eq!(shown(key).0, (64, 48));
    }

    /// Raw pictures play in their stream's colors: Basic Video's by BT.709's coefficients, and the ESP32-P4's 4:2:0 white as white.
    #[test]
    fn raw_pictures_play() {
        let raw = |format, packing, data| {
            raw_item(&Picture {
                format,
                packing,
                data,
                at: None,
                last_at: None,
                missing: 0,
            })
        };
        let format = rvf::raw_format(rvf::basic_format(16, 4, 0x15)).unwrap();
        let red = raw(format, Packing::Uyvy, [102, 63, 240, 63].repeat(32));
        let picture = playing(red).0.0.picture().expect("a picture");
        assert_eq!((picture.width, picture.height), (16, 4));
        assert_eq!(picture.colors.matrix, Matrix::Bt709);
        assert!(!picture.colors.full_range);
        let format =
            rvf::raw_format(atdecc::stream_format::StreamFormat(0x0701_1215_0010_0004)).unwrap();
        let white = raw(format, Packing::Yuv420Pairs, [128, 235, 235].repeat(32));
        let (size, [red, green, blue, _]) = shown(white);
        assert_eq!(size, (16, 4));
        assert!(
            red > 250 && green > 250 && blue > 250,
            "{red} {green} {blue}"
        );
    }
}
