//! The Settings dialog: a header with the title, close button and tabs
//! that stays put, the chosen tab's settings under it, which scroll, and
//! triib's version at the foot.

use std::fmt;

use iced::widget::{container, space};
use iced::{Center, Element, Fill, Size};
use scramble_ui::button::{self, Kind};
use scramble_ui::component;
use scramble_ui::dropdown;
use scramble_ui::following::Accent;
use scramble_ui::font::{Type, aligned, styled};
use scramble_ui::settings::{
    Dialog, accent_row, appearance_row, error, footnote, note, switch_row,
};
use scramble_ui::spoken::{Meaning, spoken};
use scramble_ui::style;

use crate::app::{Message, TRIIB_SEED, Triib};
use crate::fl;
use crate::settings::SYSTEM_LANGUAGE;

/// The tabs Settings is split into.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum SettingsTab {
    #[default]
    General,
    Appearance,
    Storage,
}

/// The widest and tallest the dialog gets.
const SIZE: Size = Size::new(520.0, 640.0);

/// The dialog, dimming the window under it; a click outside the dialog
/// closes it.
pub fn dialog(triib: &Triib) -> Element<'_, Message> {
    let tab = |label: String, which: SettingsTab| component::Tab {
        label: crate::i18n::lasting(label),
        icon: None,
        selected: triib.settings_tab == which,
        on_press: Message::SettingsTab(which),
    };
    let mut content = match triib.settings_tab {
        SettingsTab::General => general(triib),
        SettingsTab::Appearance => appearance(triib),
        SettingsTab::Storage => storage(triib),
    };
    if let Some(problem) = &triib.settings_error {
        content = content.push(error(problem.as_str()));
    }
    scramble_ui::settings::dialog(Dialog {
        title: fl!("settings-title"),
        tabs: vec![
            tab(fl!("settings-general"), SettingsTab::General),
            tab(fl!("settings-appearance"), SettingsTab::Appearance),
            tab(fl!("settings-storage"), SettingsTab::Storage),
        ],
        content: content.into(),
        footer: footnote(format!("triib {}", env!("CARGO_PKG_VERSION"))),
        on_close: Message::SettingsClosed,
        size: SIZE,
        scroll: None,
    })
}

/// A language as the picker shows it.
#[derive(Debug, Clone, PartialEq)]
struct Language {
    tag: String,
    label: String,
}

impl fmt::Display for Language {
    fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        formatter.write_str(&self.label)
    }
}

/// The interface's language.
fn general(triib: &Triib) -> iced::widget::Column<'_, Message> {
    let mut choices = vec![Language {
        tag: SYSTEM_LANGUAGE.to_owned(),
        label: fl!(
            "settings-language-system",
            language = crate::i18n::system_language_name()
        ),
    }];
    choices.extend(crate::i18n::languages().iter().map(|(tag, name)| Language {
        tag: tag.clone(),
        label: name.clone(),
    }));
    let selected = choices
        .iter()
        .find(|choice| choice.tag == triib.settings.language)
        .unwrap_or(&choices[0])
        .clone();
    let general = scramble_ui::column![
        component::section(fl!("settings-language")),
        spoken(
            Meaning::hint(fl!("settings-language")),
            dropdown::pick(choices, Some(selected), |choice: Language| {
                Message::LanguageSelected(choice.tag)
            })
            .width(Fill)
        ),
        aligned(
            styled(fl!("settings-language-note"), Type::BodySmall).style(style::on_surface_variant),
        ),
        component::section(fl!("settings-outside-control")),
        switch_row(
            fl!("settings-allow-outside-control"),
            fl!("settings-allow-outside-control-note"),
            triib.settings.outside_control,
            Message::OutsideControlToggled,
        ),
        allowed_agents(triib),
        component::section(fl!("settings-phones")),
        switch_row(
            fl!("settings-allow-phones"),
            fl!("settings-allow-phones-note"),
            triib.settings.allow_phones,
            Message::PhonesToggled,
        ),
        phones(triib),
    ]
    .spacing(12);
    if !triib.updater.shown() {
        return general;
    }
    general
        .push(component::section(triib.updater.title()))
        .push(triib.updater.view(Message::Update))
}

/// The agents the user allowed to control triib, and forgetting them.
fn allowed_agents(triib: &Triib) -> Element<'_, Message> {
    if triib.settings.allowed_agents.is_empty() {
        return space().into();
    }
    scramble_ui::row![
        container(note(fl!(
            "settings-allowed-agents",
            agents = triib.settings.allowed_agents.join(", ")
        )))
        .width(Fill),
        button::button(Kind::Text, fl!("settings-forget-agents")).on_press(Message::ForgetAgents),
    ]
    .spacing(16)
    .align_y(Center)
    .into()
}

/// Whether phones can reach triib, and the paired ones.
fn phones(triib: &Triib) -> Element<'_, Message> {
    let mut rows = scramble_ui::column![].spacing(12);
    let quiet =
        |text: String| aligned(styled(text, Type::BodySmall).style(style::on_surface_variant));
    match triib.phones.state() {
        None => {}
        Some(Ok(port)) => {
            rows = rows.push(quiet(fl!("settings-phones-port", port = port.to_string())));
        }
        Some(Err(error)) => {
            rows = rows.push(aligned(
                styled(
                    fl!("settings-phones-failed", error = error),
                    Type::BodySmall,
                )
                .style(style::error_text),
            ));
        }
    }
    for phone in &triib.settings.phones {
        rows = rows.push(
            scramble_ui::row![
                container(aligned(styled(phone.name.as_str(), Type::BodyMedium))).width(Fill),
                button::button(Kind::Text, fl!("settings-phone-remove"))
                    .on_press(Message::PhoneForgotten(phone.key.clone())),
            ]
            .spacing(16)
            .align_y(Center),
        );
    }
    rows.into()
}

/// Where triib keeps its files, as prev's Storage tab has it: each path
/// typed, then applied with Enter or Apply, which shows once it is
/// changed, or chosen with the folder dialog; why one is refused under
/// its row.
fn storage(triib: &Triib) -> iced::widget::Column<'_, Message> {
    use crate::storage::{Storage, shown_path};
    let mut rows = scramble_ui::column![].spacing(12);
    for storage in Storage::shown() {
        let draft = &triib.storage_drafts[storage.index()];
        let changed = *draft != shown_path(storage.path(&triib.settings));
        let mut entry = scramble_ui::row![
            container(component::text_field(
                storage.label(),
                draft,
                component::Backdrop::ContainerHigh,
                move |input| {
                    input
                        .on_input(move |text| Message::StorageDraft(storage, text))
                        .on_submit(Message::StorageApply(storage))
                },
            ))
            .width(Fill),
        ]
        .spacing(8)
        .align_y(Center);
        if changed {
            entry = entry.push(component::beside_field(
                button::button(Kind::Filled, fl!("settings-storage-apply"))
                    .on_press(Message::StorageApply(storage)),
            ));
        }
        entry = entry.push(component::beside_field(
            button::button(Kind::Tonal, fl!("settings-storage-choose"))
                .on_press(Message::StorageChoose(storage)),
        ));
        rows = rows.push(entry);
        if let Some(problem) = &triib.storage_errors[storage.index()] {
            rows = rows.push(error(problem.as_str()));
        }
    }
    let file = crate::edition::APP
        .config_file()
        .as_deref()
        .map(shown_path)
        .unwrap_or_default();
    rows = rows.push(aligned(
        styled(fl!("settings-storage-note", file = file), Type::BodySmall)
            .style(style::on_surface_variant),
    ));
    rows
}

/// Light or dark, colors, and motion.
fn appearance(triib: &Triib) -> iced::widget::Column<'_, Message> {
    let settings = &triib.settings;
    let wanted = triib.wanted();
    let accent = triib.system.accent(&wanted);
    let accent_note = match accent {
        Accent::Picked => fl!("settings-accent-picked"),
        Accent::Omarchy(theme) => fl!("settings-accent-omarchy", theme = theme),
        Accent::System => fl!("settings-accent-desktop"),
        Accent::Missing => fl!("settings-accent-none"),
    };
    let swatches = if accent.is_picked() {
        accent_row(&[TRIIB_SEED], wanted.accent, Message::AccentPicked)
    } else {
        space().into()
    };
    let animations_note = if triib.system.look.animations == Some(false) {
        fl!("settings-animations-reduced")
    } else {
        fl!("settings-animations-note")
    };
    scramble_ui::column![
        appearance_row(
            settings.appearance,
            [
                fl!("settings-appearance-system"),
                fl!("settings-appearance-light"),
                fl!("settings-appearance-dark"),
            ],
            Message::AppearanceSelected,
        ),
        component::section(fl!("settings-colors")),
        switch_row(
            fl!("settings-system-accent"),
            accent_note,
            settings.system_accent,
            Message::SystemAccentToggled,
        ),
        swatches,
        component::section(fl!("settings-motion")),
        switch_row(
            fl!("settings-animations"),
            animations_note,
            settings.animations,
            Message::AnimationsToggled,
        ),
    ]
    .spacing(12)
}
