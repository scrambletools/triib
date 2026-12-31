//! The macOS menu bar: the app menu, then File, Edit, View, Window and
//! Help, a basic set after Hive's. Each item does what its toolbar tool
//! does, and View checks the view and panels shown.

use scramble_ui::menu_bar::{About, Choice, Item as Entry, Key, Kind, Menu, System};

use crate::fl;
use crate::settings::{Settings, View};

/// What a menu item asks of the app.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Item {
    Settings,
    Quit,
    Presets,
    CloseWindow,
    View(View),
    Log,
    Inspector,
    Website,
    ReleaseNotes,
}

/// Menu item id and what it asks.
const ITEMS: &[(&str, Item)] = &[
    ("settings", Item::Settings),
    ("quit", Item::Quit),
    ("presets", Item::Presets),
    ("close", Item::CloseWindow),
    ("connections", Item::View(View::Matrix)),
    ("network", Item::View(View::Network)),
    ("entities", Item::View(View::Entities)),
    ("log", Item::Log),
    ("inspector", Item::Inspector),
    ("website", Item::Website),
    ("release-notes", Item::ReleaseNotes),
];

impl Item {
    pub fn of(id: &str) -> Option<Self> {
        let found = ITEMS.iter().find(|(known, _)| *known == id);
        found.map(|(_, item)| *item)
    }
}

/// The menus in the interface's language, their checks as `settings` has them.
pub fn menus(settings: &Settings) -> Vec<Menu> {
    let choice = |id: &str, title: String| Entry::Choice(Choice::new(id, title));
    let command =
        |id: &str, title: String, key| Entry::Choice(Choice::new(id, title).key(Key::command(key)));
    let checked =
        |id: &str, title: String, on| Entry::Choice(Choice::new(id, title).checked_if(on));
    let services = Menu::new(fl!("menu-services"), Vec::new()).kind(Kind::Services);
    vec![
        Menu::new(
            "triib",
            vec![
                Entry::About(fl!("menu-about"), About::default()),
                Entry::Line,
                command("settings", fl!("menu-settings"), ','),
                Entry::Line,
                Entry::Menu(services),
                Entry::Line,
                Entry::System(System::Hide, fl!("menu-hide")),
                Entry::System(System::HideOthers, fl!("menu-hide-others")),
                Entry::System(System::ShowAll, fl!("menu-show-all")),
                Entry::Line,
                command("quit", fl!("menu-quit"), 'q'),
            ],
        ),
        Menu::new(
            fl!("menu-file"),
            vec![
                choice("presets", fl!("menu-presets")),
                Entry::Line,
                command("close", fl!("menu-close-window"), 'w'),
            ],
        ),
        Menu::new(
            fl!("menu-edit"),
            vec![
                Entry::System(System::Cut, fl!("menu-cut")),
                Entry::System(System::Copy, fl!("menu-copy")),
                Entry::System(System::Paste, fl!("menu-paste")),
                Entry::System(System::SelectAll, fl!("menu-select-all")),
            ],
        ),
        Menu::new(
            fl!("menu-view"),
            vec![
                checked(
                    "connections",
                    fl!("toolbar-connections"),
                    settings.view == View::Matrix,
                ),
                checked(
                    "network",
                    fl!("toolbar-network"),
                    settings.view == View::Network,
                ),
                checked(
                    "entities",
                    fl!("toolbar-entities"),
                    settings.view == View::Entities,
                ),
                Entry::Line,
                checked("log", fl!("toolbar-log"), settings.log),
                checked("inspector", fl!("toolbar-inspector"), settings.inspector),
                Entry::Line,
                Entry::System(System::FullScreen, fl!("menu-full-screen")),
            ],
        ),
        Menu::new(
            fl!("menu-window"),
            vec![
                Entry::System(System::Minimize, fl!("menu-minimize")),
                Entry::System(System::Zoom, fl!("menu-zoom")),
                Entry::Line,
                Entry::System(System::AllToFront, fl!("menu-bring-all-to-front")),
            ],
        )
        .kind(Kind::Window),
        Menu::new(
            fl!("menu-help"),
            vec![
                choice("website", fl!("menu-website")),
                choice("release-notes", fl!("menu-release-notes")),
            ],
        )
        .kind(Kind::Help),
    ]
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_choice_asks_something_and_the_view_shown_is_checked() {
        let settings = Settings {
            view: View::Entities,
            ..Settings::default()
        };
        let mut ids = Vec::new();
        let mut checked = Vec::new();
        for item in menus(&settings).into_iter().flat_map(|menu| menu.items) {
            if let Entry::Choice(choice) = item {
                assert!(Item::of(&choice.id).is_some(), "{}", choice.id);
                if choice.checked {
                    checked.push(choice.id.clone());
                }
                ids.push(choice.id);
            }
        }
        assert_eq!(ids.len(), ITEMS.len());
        assert!(checked.contains(&"entities".to_owned()));
        assert!(!checked.contains(&"connections".to_owned()));
    }
}
