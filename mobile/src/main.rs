mod app;
mod kept;
mod session;
mod view;

use scramble_ui::{font, mobile};

fn main() -> iced::Result {
    #[cfg(target_os = "ios")]
    mobile::start();
    iced::application(app::App::new, app::App::update, app::App::view)
        .settings(iced::Settings {
            fonts: font::files().chain(mobile::fonts()).collect(),
            default_font: font::TEXT,
            default_text_size: font::DEFAULT_SIZE.into(),
            antialiasing: true,
            ..iced::Settings::default()
        })
        .window(iced::window::Settings {
            size: iced::Size::new(390.0, 844.0),
            ..iced::window::Settings::default()
        })
        .title("triib")
        .theme(app::App::theme)
        .subscription(app::App::subscription)
        .run()
}
