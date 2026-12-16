//! The preview's threads: the stream's reservation, its frames from the port, and its pictures decoded or converted for the pane.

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
use ffmpeg::software::scaling;
use ffmpeg::util::format::Pixel;
use ffmpeg_next as ffmpeg;
use iced::futures::channel::mpsc::Sender;
use iced::widget::image;

use super::{Event, Source};

/// The longest side of a picture as the pane gets it.
const LONGEST: u32 = 640;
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

/// swscale's codes of YCbCr coefficients.
const SWS_CS_ITU709: i32 = 1;
const SWS_CS_ITU601: i32 = 5;
const SWS_CS_BT2020: i32 = 9;

/// The events of a stream previewed, from threads that run until the pane stops listening.
pub fn events(source: &Source) -> impl iced::futures::Stream<Item = Event> + use<> {
    let source = source.clone();
    let (sender, receiver) = iced::futures::channel::mpsc::channel(2);
    let _ = std::thread::Builder::new()
        .name("preview".into())
        .spawn(move || run(&source, sender));
    receiver
}

/// Reserves the stream, takes its frames and makes its pictures RGBA, until the pane goes.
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

/// Takes the stream's compressed pictures and decodes them.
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
    let receiving = match receiving {
        Ok(receiving) => receiving,
        Err(error) => {
            let _ = events.try_send(Event::Failed(error.to_string()));
            return;
        }
    };
    let mut decoder: Option<Decoder> = None;
    show(
        &pictures,
        || counts.read(),
        events,
        |coded: Coded| {
            if decoder
                .as_ref()
                .is_none_or(|decoder| decoder.codec != coded.codec)
            {
                decoder = Some(Decoder::open(coded.codec).map_err(|error| error.to_string())?);
            }
            Ok(decoder
                .as_mut()
                .and_then(|decoder| decoder.picture(&coded.data)))
        },
    );
    drop(receiving);
}

/// Takes the stream's raw pictures and converts them.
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
    let receiving = match receiving {
        Ok(receiving) => receiving,
        Err(error) => {
            let _ = events.try_send(Event::Failed(error.to_string()));
            return;
        }
    };
    let mut converter = Converter::default();
    show(
        &pictures,
        || counts.read(),
        events,
        |picture: Picture| Ok(converter.picture(&picture)),
    );
    drop(receiving);
}

/// Hands the pane each picture that comes as `convert` makes it, and the
/// counts `counted` reads, until the pane stops listening or `convert`
/// fails.
fn show<T>(
    pictures: &mpsc::Receiver<T>,
    counted: impl Fn() -> [u64; 6],
    events: &mut Sender<Event>,
    mut convert: impl FnMut(T) -> Result<Option<image::Handle>, String>,
) {
    idle();
    ffmpeg::log::set_level(ffmpeg::log::Level::Quiet);
    if let Err(error) = ffmpeg::init() {
        let _ = events.try_send(Event::Failed(error.to_string()));
        return;
    }
    let mut counts_at = Instant::now();
    while !events.is_closed() {
        match pictures.recv_timeout(TICK) {
            Ok(picture) => match convert(picture) {
                Ok(Some(picture)) => {
                    let _ = events.try_send(Event::Picture(picture));
                }
                Ok(None) => {}
                Err(reason) => {
                    let _ = events.try_send(Event::Failed(reason));
                    return;
                }
            },
            Err(RecvTimeoutError::Timeout) => {}
            Err(RecvTimeoutError::Disconnected) => return,
        }
        if counts_at.elapsed() >= COUNTS_EVERY {
            counts_at = Instant::now();
            let _ = events.try_send(Event::Counts(counted()));
        }
    }
}

/// A codec's decoder, and the scaler of its pictures to RGBA.
struct Decoder {
    codec: Codec,
    video: ffmpeg::decoder::Video,
    decoded: ffmpeg::frame::Video,
    scaler: Scaler,
}

impl Decoder {
    fn open(codec: Codec) -> Result<Self, ffmpeg::Error> {
        let id = match codec {
            Codec::H264 => ffmpeg::codec::Id::H264,
            Codec::Mjpeg => ffmpeg::codec::Id::MJPEG,
        };
        let found = ffmpeg::decoder::find(id).ok_or(ffmpeg::Error::DecoderNotFound)?;
        let mut context = ffmpeg::codec::Context::new_with_codec(found);
        context.set_flags(ffmpeg::codec::Flags::LOW_DELAY);
        context.set_threading(ffmpeg::threading::Config::count(1));
        Ok(Self {
            codec,
            video: context.decoder().video()?,
            decoded: ffmpeg::frame::Video::empty(),
            scaler: Scaler::default(),
        })
    }

    /// The last picture `data` decodes to, scaled; none for a picture that does not decode.
    fn picture(&mut self, data: &[u8]) -> Option<image::Handle> {
        self.video.send_packet(&ffmpeg::Packet::borrow(data)).ok()?;
        let mut picture = None;
        while self.video.receive_frame(&mut self.decoded).is_ok() {
            if let Some(full) = full_range(self.decoded.format(), self.decoded.color_range()) {
                self.decoded.set_format(full);
            }
            picture = self.scaler.rgba(&self.decoded, None);
        }
        picture
    }
}

/// Raw pictures made frames ffmpeg reads, and scaled.
#[derive(Default)]
struct Converter {
    frame: Option<ffmpeg::frame::Video>,
    scaler: Scaler,
}

impl Converter {
    /// `picture` in RGBA within [`LONGEST`] pixels, its YCbCr read in limited range by its colour space's coefficients.
    fn picture(&mut self, picture: &Picture) -> Option<image::Handle> {
        let width = u32::from(picture.format.width);
        let height = u32::from(picture.format.height);
        let pixel = match picture.packing {
            Packing::Uyvy => Pixel::UYVY422,
            Packing::Yuv420Pairs => Pixel::YUV420P,
        };
        let reusable = self.frame.as_ref().is_some_and(|frame| {
            (frame.format(), frame.width(), frame.height()) == (pixel, width, height)
        });
        if !reusable {
            self.frame = Some(ffmpeg::frame::Video::new(pixel, width, height));
        }
        let frame = self.frame.as_mut()?;
        match picture.packing {
            Packing::Uyvy => {
                let line = picture.packing.line_octets(picture.format.width);
                copy_plane(frame, 0, &picture.data, line);
            }
            Packing::Yuv420Pairs => {
                let planes = picture.planes();
                copy_plane(frame, 0, &planes.y, planes.width);
                copy_plane(frame, 1, &planes.cb, planes.chroma_width);
                copy_plane(frame, 2, &planes.cr, planes.chroma_width);
            }
        }
        let matrix = match picture.format.colorspace {
            BT709 => SWS_CS_ITU709,
            BT2020 => SWS_CS_BT2020,
            _ => SWS_CS_ITU601,
        };
        self.scaler.rgba(frame, Some(matrix))
    }
}

/// Copies `rows`, each `row` octets, into `frame`'s plane `plane`, row by row at its stride.
fn copy_plane(frame: &mut ffmpeg::frame::Video, plane: usize, rows: &[u8], row: usize) {
    let stride = frame.stride(plane);
    let data = frame.data_mut(plane);
    for (line, samples) in rows.chunks(row).enumerate() {
        if let Some(place) = data.get_mut(line * stride..line * stride + row) {
            place.copy_from_slice(samples);
        }
    }
}

/// The scaler of pictures to RGBA within [`LONGEST`] pixels, made again as their format or size changes.
#[derive(Default)]
struct Scaler {
    context: Option<scaling::Context>,
    /// The coefficients the scaler reads limited range YCbCr by, where set.
    matrix: Option<i32>,
    rgba: Option<ffmpeg::frame::Video>,
}

impl Scaler {
    /// `frame` in RGBA, read in limited range by swscale's `matrix` where given, else as the frame's format says.
    fn rgba(&mut self, frame: &ffmpeg::frame::Video, matrix: Option<i32>) -> Option<image::Handle> {
        let (width, height) = (frame.width(), frame.height());
        if width == 0 || height == 0 {
            return None;
        }
        let (out_width, out_height) = fitted(width, height);
        let input = (frame.format(), width, height);
        let reusable = self.matrix == matrix
            && self.context.as_ref().is_some_and(|context| {
                let definition = context.input();
                (definition.format, definition.width, definition.height) == input
                    && context.output().width == out_width
                    && context.output().height == out_height
            });
        if !reusable {
            let mut context = scaling::Context::get(
                input.0,
                width,
                height,
                Pixel::RGBA,
                out_width,
                out_height,
                scaling::Flags::BILINEAR,
            )
            .ok()?;
            if let Some(matrix) = matrix {
                read_limited(&mut context, matrix);
            }
            self.context = Some(context);
            self.matrix = matrix;
            self.rgba = Some(ffmpeg::frame::Video::empty());
        }
        let rgba = self.rgba.as_mut()?;
        self.context.as_mut()?.run(frame, rgba).ok()?;
        let stride = rgba.stride(0);
        let row = out_width as usize * 4;
        let mut pixels = Vec::with_capacity(row * out_height as usize);
        for line in rgba.data(0).chunks(stride).take(out_height as usize) {
            pixels.extend_from_slice(line.get(..row)?);
        }
        Some(image::Handle::from_rgba(out_width, out_height, pixels))
    }
}

/// Has `context` read limited range YCbCr by swscale's coefficients `matrix`, into full range RGB.
#[allow(unsafe_code)]
fn read_limited(context: &mut scaling::Context, matrix: i32) {
    // SAFETY: the context is valid for the call, and sws_getCoefficients gives swscale's own static tables.
    let _ = unsafe {
        let table = ffmpeg::ffi::sws_getCoefficients(matrix);
        let output = ffmpeg::ffi::sws_getCoefficients(SWS_CS_ITU601);
        ffmpeg::ffi::sws_setColorspaceDetails(
            context.as_mut_ptr(),
            table,
            0,
            output,
            1,
            0,
            1 << 16,
            1 << 16,
        )
    };
}

/// A picture's size within [`LONGEST`] pixels on its longer side, as even numbers.
fn fitted(width: u32, height: u32) -> (u32, u32) {
    let longer = width.max(height);
    if longer <= LONGEST {
        return (width, height);
    }
    let scale =
        |side: u32| ((u64::from(side) * u64::from(LONGEST) / u64::from(longer)) as u32).max(2) & !1;
    (scale(width), scale(height))
}

/// The JPEG-range twin of a YUV format a decoder marks full range, which the scaler reads as such.
fn full_range(format: Pixel, range: ffmpeg::color::Range) -> Option<Pixel> {
    if range != ffmpeg::color::Range::JPEG {
        return None;
    }
    match format {
        Pixel::YUV420P => Some(Pixel::YUVJ420P),
        Pixel::YUV422P => Some(Pixel::YUVJ422P),
        Pixel::YUV444P => Some(Pixel::YUVJ444P),
        _ => None,
    }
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
mod tests {
    use super::*;

    #[test]
    fn pictures_fit_the_pane() {
        assert_eq!(fitted(1920, 1080), (640, 360));
        assert_eq!(fitted(800, 1280), (400, 640));
        assert_eq!(fitted(640, 480), (640, 480));
    }

    /// A JPEG and an H.264 key picture decode to RGBA, the JPEG's red at full range.
    #[test]
    fn pictures_decode_to_rgba() {
        ffmpeg::init().unwrap();
        let mut jpeg = Decoder::open(Codec::Mjpeg).unwrap();
        let picture = jpeg
            .picture(include_bytes!("../../tests/video/red.jpg"))
            .expect("a picture");
        let image::Handle::Rgba {
            width,
            height,
            pixels,
            ..
        } = picture
        else {
            panic!("RGBA pixels");
        };
        assert_eq!((width, height), (16, 16));
        let &[red, green, blue, alpha] = &pixels[..4] else {
            panic!("a pixel");
        };
        assert!(red > 240 && green < 16 && blue < 16 && alpha == 255);
        let mut h264 = Decoder::open(Codec::H264).unwrap();
        let picture = h264
            .picture(include_bytes!("../../tests/video/key.h264"))
            .expect("a picture");
        let image::Handle::Rgba { width, height, .. } = picture else {
            panic!("RGBA pixels");
        };
        assert_eq!((width, height), (64, 48));
    }

    /// The first pixel of `picture` converted, and its size.
    fn first_pixel(converter: &mut Converter, picture: &Picture) -> ((u32, u32), [u8; 4]) {
        let image::Handle::Rgba {
            width,
            height,
            pixels,
            ..
        } = converter.picture(picture).expect("a picture")
        else {
            panic!("RGBA pixels");
        };
        let &[red, green, blue, alpha] = &pixels[..4] else {
            panic!("a pixel");
        };
        ((width, height), [red, green, blue, alpha])
    }

    /// Basic Video's limited range red reads as red only by BT.709's coefficients, and the ESP32-P4's 4:2:0 white as white.
    #[test]
    fn raw_pictures_convert_to_rgba() {
        ffmpeg::init().unwrap();
        let mut converter = Converter::default();
        let format = rvf::raw_format(rvf::basic_format(16, 4, 0x15)).unwrap();
        let red = Picture {
            format,
            packing: Packing::Uyvy,
            data: [102, 63, 240, 63].repeat(32),
            at: None,
            last_at: None,
            missing: 0,
        };
        let (size, [red_level, green, blue, alpha]) = first_pixel(&mut converter, &red);
        assert_eq!(size, (16, 4));
        assert!(
            red_level > 245 && green < 12 && blue < 12 && alpha == 255,
            "{red_level} {green} {blue}"
        );
        let format =
            rvf::raw_format(atdecc::stream_format::StreamFormat(0x0701_1215_0010_0004)).unwrap();
        let white = Picture {
            format,
            packing: Packing::Yuv420Pairs,
            data: [128, 235, 235].repeat(32),
            at: None,
            last_at: None,
            missing: 0,
        };
        let (size, [red_level, green, blue, _]) = first_pixel(&mut converter, &white);
        assert_eq!(size, (16, 4));
        assert!(
            red_level > 250 && green > 250 && blue > 250,
            "{red_level} {green} {blue}"
        );
    }
}
