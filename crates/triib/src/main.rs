// Release builds on Windows open no console window.
#![cfg_attr(all(windows, not(debug_assertions)), windows_subsystem = "windows")]

mod agents;
mod app;
mod column_resize;
mod controls_view;
mod crash;
mod describe;
mod device_log;
mod diagnostics_view;
mod edition;
mod entity_table;
mod firmware;
mod header_band;
mod heard;
mod host;
mod host_view;
mod i18n;
mod lite_view;
mod log_view;
mod logos;
#[cfg(target_os = "macos")]
mod mac;
#[cfg(target_os = "macos")]
mod mac_meters;
mod mapping_view;
mod matrix;
mod menu;
mod meters;
mod monitor;
mod netmap;
mod network;
mod phones;
mod presets;
mod preview;
mod rendering;
mod settings;
mod settings_view;
mod storage;
#[cfg(test)]
mod store_pictures;
mod text;
mod tools;
mod topology;
mod update;
mod vendor;
mod video;
mod view;
mod wireless_view;

use std::io::Write;

use scramble_control::{Call, channel, mcp};
use scramble_system::sandbox;
use scramble_ui::inbox::Inbox;
use scramble_ui::{font, menu_bar};

/// Events from background threads, delivered through a subscription.
#[derive(Debug, Clone)]
pub enum External {
    Interfaces(Vec<avb_net::Interface>),
    Network(network::Report),
    /// What avb-endpointd says it is doing, or `None` when it is not
    /// running.
    Endpoints(Option<Box<avb_endpointd::status::DaemonStatus>>),
    /// The interface another person's or root's avb-endpointd holds, the
    /// one this user's endpoints would run on.
    EndpointsElsewhere(Option<String>),
    /// Whether avb-endpointd is installed.
    EndpointsInstalled(bool),
    /// The audio devices' names: inputs, then outputs.
    AudioDevices(Vec<String>, Vec<String>),
    /// What the listening helper last said.
    Monitor(monitor::Status),
    /// A request on the control channel, for `triib --mcp` and other
    /// programs.
    Control(Call),
    Phone(phones::Event),
}

pub static EXTERNAL: Inbox<External> = Inbox::new();

/// Sends `event` to the app from any thread.
pub fn post(event: External) {
    EXTERNAL.send(event);
}

/// What agents read first over `triib --mcp`.
const INSTRUCTIONS: &str = "Controls triib, an ATDECC (IEEE 1722.1) and Milan controller for \
AVB networks, running on the user's desktop, where the user may be watching. It acts on the \
network interface chosen in triib. Entities are AVB devices, known by their entity ID, \
written as 0x and 16 hex digits; their stream outputs and inputs are numbered from 0. \
list_entities gives the entities, describe_entity one's streams, formats, clocks and \
controls, list_connections what each listener input is bound to. Changes go to the devices \
on the network and take effect there at once, for everyone; there is no undo.";

/// How often interfaces are looked at again, for links going up or down
/// and adapters plugged in.
const INTERFACE_POLL: std::time::Duration = std::time::Duration::from_secs(2);

fn main() -> iced::Result {
    if !edition::APP_STORE
        && let Some(code) = scramble_ui::update::run_helper(&update::APP)
    {
        std::process::exit(code);
    }
    crash::install();
    if let Some(argument) = std::env::args().nth(1) {
        match argument.as_str() {
            "--version" | "-V" => println!("triib {}", env!("CARGO_PKG_VERSION")),
            "--mcp" => {
                if let Err(error) = mcp::run(&edition::APP, env!("CARGO_PKG_VERSION"), INSTRUCTIONS)
                {
                    // eprintln! panics once the agent has closed stderr.
                    let _ = writeln!(std::io::stderr(), "triib --mcp: {error}");
                    std::process::exit(1);
                }
            }
            monitor::FLAG => {
                let arguments: Vec<String> = std::env::args().skip(2).collect();
                std::process::exit(monitor::serve(&arguments));
            }
            #[cfg(target_os = "macos")]
            mac_meters::FLAG => {
                let arguments: Vec<String> = std::env::args().skip(2).collect();
                std::process::exit(mac_meters::serve(&arguments));
            }
            _ => println!("usage: triib [--version | --mcp]"),
        }
        return Ok(());
    }

    #[cfg(target_os = "linux")]
    prefer_vulkan();
    #[cfg(target_os = "linux")]
    use_netraw();
    rendering::choose();
    scramble_ui::input::remember_interface_thread();
    sandbox::regain_folders(&edition::APP);
    watch_interfaces();
    serve_control();
    if host::SUPPORTED {
        watch_endpoints();
    } else if !edition::APP_STORE {
        watch_audio_devices();
    }

    iced::application(boot, update, app::Triib::view)
        .settings(iced::Settings {
            id: Some(app::APP_ID.to_owned()),
            fonts: font::files().collect(),
            default_font: font::TEXT,
            default_text_size: font::DEFAULT_SIZE.into(),
            antialiasing: true,
            ..iced::Settings::default()
        })
        .window(iced::window::Settings {
            size: iced::Size::new(1280.0, 800.0),
            icon: window_icon(),
            min_size: Some(iced::Size::new(360.0, 480.0)),
            // On Linux, the app id desktops match windows and launchers by.
            #[cfg(target_os = "linux")]
            platform_specific: iced::window::settings::PlatformSpecific {
                application_id: app::APP_ID.to_owned(),
                ..Default::default()
            },
            // On macOS, the title bar is transparent over triib's own chrome,
            // which runs up behind it; see `Triib::title_bar`.
            #[cfg(target_os = "macos")]
            platform_specific: iced::window::settings::PlatformSpecific {
                titlebar_transparent: true,
                fullsize_content_view: true,
                ..Default::default()
            },
            ..iced::window::Settings::default()
        })
        .title(app::Triib::title)
        .theme(app::Triib::theme)
        .subscription(app::Triib::subscription)
        .run()
}

fn boot() -> (app::Triib, iced::Task<app::Message>) {
    let (triib, task) = app::Triib::boot();
    show_menus(&triib);
    (triib, task)
}

fn update(triib: &mut app::Triib, message: app::Message) -> iced::Task<app::Message> {
    let task = triib.update(message);
    show_menus(triib);
    task
}

/// Puts up the menu bar, whose checks and language follow the settings.
fn show_menus(triib: &app::Triib) {
    if cfg!(target_os = "macos") {
        menu_bar::show(&menu::menus(&triib.settings));
    }
}

/// Has raw sockets come from triib-netraw, or avb-endpointd's helper where that cannot start.
#[cfg(target_os = "linux")]
pub fn use_netraw() {
    let _ = avb_net::broker::use_helper("triib-netraw", &[std::path::Path::new("/usr/lib/triib")])
        .or_else(|_| {
            avb_net::broker::use_helper(
                "avb-netraw",
                &[std::path::Path::new("/usr/lib/avb-endpointd")],
            )
        });
}

/// Asks wgpu for Vulkan alone, unless WGPU_BACKEND names others. Without
/// a Vulkan driver wgpu would turn to OpenGL, which panics configuring
/// the window's surface under some compositors, such as one without a
/// GPU; iced's software renderer draws instead.
#[cfg(target_os = "linux")]
#[allow(unsafe_code)]
fn prefer_vulkan() {
    if std::env::var_os("WGPU_BACKEND").is_none() {
        // SAFETY: called before any other thread starts.
        unsafe { std::env::set_var("WGPU_BACKEND", "vulkan") };
    }
}

/// Opens the control channel, whose calls the app answers; triib runs
/// without it where it cannot be opened.
fn serve_control() {
    let opened = channel::Address::of(&edition::APP)
        .and_then(|address| channel::serve(address, |call| post(External::Control(call))));
    if let Err(error) = opened {
        eprintln!("triib: running without the control channel: {error}");
    }
}

/// The app's icon on its windows, where the desktop takes it from them,
/// as X11 and Windows do; Wayland desktops take it from the desktop entry.
fn window_icon() -> Option<iced::window::Icon> {
    let file: &[u8] = include_bytes!("../../../data/icons/hicolor/256x256/apps/run.triib.png");
    let mut reader = png::Decoder::new(std::io::Cursor::new(file))
        .read_info()
        .ok()?;
    let mut rgba = vec![0; reader.output_buffer_size()?];
    let frame = reader.next_frame(&mut rgba).ok()?;
    if frame.color_type != png::ColorType::Rgba || frame.bit_depth != png::BitDepth::Eight {
        return None;
    }
    rgba.truncate(frame.buffer_size());
    iced::window::icon::from_rgba(rgba, frame.width, frame.height).ok()
}

/// Posts the interface list whenever it changes.
fn watch_interfaces() {
    let _ = std::thread::Builder::new()
        .name("interface-watch".into())
        .spawn(|| {
            let mut last = Vec::new();
            loop {
                let now = avb_net::interfaces();
                if now != last {
                    post(External::Interfaces(now.clone()));
                    last = now;
                }
                std::thread::sleep(INTERFACE_POLL);
            }
        });
}

/// Posts what avb-endpointd says whenever it changes, and the audio
/// devices now and then.
/// Looks for audio devices every few seconds where the endpoints'
/// watcher does not, for listening.
fn watch_audio_devices() {
    let _ = std::thread::Builder::new()
        .name("audio devices".into())
        .spawn(|| {
            let mut devices = None;
            loop {
                let found = avb_stream::audio::device_names();
                if Some(&found) != devices.as_ref() {
                    post(External::AudioDevices(found.0.clone(), found.1.clone()));
                    devices = Some(found);
                }
                std::thread::sleep(std::time::Duration::from_secs(5));
            }
        });
}

fn watch_endpoints() {
    let _ = std::thread::Builder::new()
        .name("endpoint-watch".into())
        .spawn(|| {
            let mut last = None;
            let mut last_elsewhere = None;
            let mut last_installed = None;
            let mut devices = None;
            let mut turn = 0u64;
            loop {
                turn += 1;
                let installed = host::installed();
                if Some(installed) != last_installed {
                    post(External::EndpointsInstalled(installed));
                    last_installed = Some(installed);
                }
                let now = host::status();
                let recalling = host::RECALLING.load(std::sync::atomic::Ordering::Relaxed);
                // Without a daemon of this user's, whether another holds
                // the interface its endpoints would run on.
                let elsewhere = if now.is_none() {
                    host::elsewhere()
                } else {
                    None
                };
                // This computer's entities come back as triib opens, and
                // whenever the daemon stops while it runs.
                if installed && now.is_none() && elsewhere.is_none() {
                    host::bring_back();
                }
                if recalling || Some(&now) != last.as_ref() {
                    post(External::Endpoints(now.clone().map(Box::new)));
                    last = Some(now);
                }
                if Some(&elsewhere) != last_elsewhere.as_ref() {
                    post(External::EndpointsElsewhere(elsewhere.clone()));
                    last_elsewhere = Some(elsewhere);
                }
                if turn % 15 == 1 {
                    let found = avb_stream::audio::device_names();
                    if Some(&found) != devices.as_ref() {
                        post(External::AudioDevices(found.0.clone(), found.1.clone()));
                        devices = Some(found);
                    }
                }
                std::thread::sleep(std::time::Duration::from_secs(2));
            }
        });
}

#[cfg(test)]
mod icon_tests {
    #[test]
    fn the_window_icon_decodes() {
        assert!(super::window_icon().is_some());
    }
}
