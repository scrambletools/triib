use iced::widget::{Column, Space, column, container, row, stack, text};
use iced::{Border, Center, Element, Fill, Padding, Theme};
use scramble_ui::button::{self, Kind};
use scramble_ui::font::{Type, styled};
use scramble_ui::icon::{self, Icon};
use scramble_ui::settings::{accent_row, appearance_row, note, switch_row};
use scramble_ui::{Scheme, component, style};

use crate::app::{App, Connecting, End, Link, Message, SEED, Tab};
use crate::session::{Connection, Entity, Listed, Network, Problem, Stream};

const WIDEST: f32 = 720.0;
const ROW: f32 = 64.0;

type Shown<'a> = Element<'a, Message>;

pub fn view(app: &App) -> Shown<'_> {
    let page = match &app.link {
        Link::Pairing {
            digits, matched, ..
        } => pairing(app, digits, *matched),
        _ if app.settings => settings(app),
        _ if app.controllers => controllers(app),
        Link::None => controllers(app),
        Link::Attaching => waiting(format!("Attaching to {}…", name(app))),
        Link::Attached | Link::Lost => attached(app),
    };
    let page = container(page)
        .padding(app.insets)
        .width(Fill)
        .height(Fill)
        .style(style::surface);
    let over = notice(app).unwrap_or_else(|| Space::new().into());
    stack![page, over].into()
}

fn name(app: &App) -> &str {
    app.target.as_ref().map_or("triib", |target| &target.name)
}

fn quiet<'a>(words: impl text::IntoFragment<'a>) -> text::Text<'a> {
    styled(words, Type::BodyMedium).style(style::on_surface_variant)
}

fn waiting<'a>(words: String) -> Shown<'a> {
    container(quiet(words).center())
        .center(Fill)
        .padding(24)
        .into()
}

fn empty<'a>(
    glyph: Icon,
    headline: impl text::IntoFragment<'a>,
    hint: impl text::IntoFragment<'a>,
) -> Shown<'a> {
    container(component::empty_state(glyph, headline, hint))
        .padding(24)
        .height(Fill)
        .into()
}

fn narrow<'a>(content: impl Into<Shown<'a>>) -> Shown<'a> {
    container(container(content).max_width(WIDEST).width(Fill))
        .center_x(Fill)
        .into()
}

fn page<'a>(bar: Shown<'a>, content: impl Into<Shown<'a>>) -> Shown<'a> {
    let content = container(narrow(content)).padding(Padding {
        top: 8.0,
        right: 16.0,
        bottom: 24.0,
        left: 16.0,
    });
    column![narrow(bar), component::scroll(content).height(Fill)].into()
}

fn title<'a>(words: impl text::IntoFragment<'a>, back: Option<Message>) -> Shown<'a> {
    let mut bar = row![].spacing(4).align_y(Center);
    if let Some(back) = back {
        let button = button::icon_button(Icon::ArrowBack).named("Back");
        bar = bar.push(button.on_press(back));
    }
    bar.push(styled(words, Type::TitleLarge).width(Fill))
        .padding([12, 16])
        .into()
}

fn card<'a>(content: impl Into<Shown<'a>>) -> Shown<'a> {
    container(content)
        .padding([12, 16])
        .width(Fill)
        .style(|theme: &Theme| container::Style {
            background: Some(Scheme::of(theme).surface_container.into()),
            border: Border::default().rounded(16),
            ..container::Style::default()
        })
        .into()
}

fn two_lines<'a>(
    first: impl text::IntoFragment<'a>,
    second: impl text::IntoFragment<'a>,
) -> Column<'a, Message> {
    let line = |words: text::Text<'a>| words.wrapping(text::Wrapping::None);
    column![line(styled(first, Type::BodyLarge)), line(quiet(second)),]
        .spacing(2)
        .width(Fill)
        .clip(true)
}

fn tapped<'a>(
    glyph: Icon,
    first: &'a str,
    second: impl text::IntoFragment<'a>,
    after: Option<Icon>,
    on_press: Message,
) -> Shown<'a> {
    let mut line = row![icon::icon(glyph, 24), two_lines(first, second)]
        .spacing(16)
        .align_y(Center)
        .width(Fill);
    if let Some(after) = after {
        line = line.push(icon::icon(after, 20));
    }
    button::custom(Kind::Row, line)
        .height(ROW)
        .width(Fill)
        .named(first)
        .on_press(on_press)
        .into()
}

fn settings_button<'a>() -> Shown<'a> {
    let button = button::icon_button(Icon::Settings).named("Settings");
    button.on_press(Message::ShowSettings(true)).into()
}

fn settings(app: &App) -> Shown<'_> {
    let looks = &app.kept.looks;
    let wanted = app.wanted();
    let words = ["System", "Light", "Dark"].map(String::from);
    let mut colors = column![component::section("Color")].spacing(12);
    if app.system.look.accent.is_some() {
        colors = colors.push(switch_row(
            "Use the system's color",
            "",
            looks.system_accent,
            Message::SystemAccent,
        ));
    } else if cfg!(target_os = "ios") {
        colors = colors.push(note(
            "iPhone and iPad have no system color for apps to follow, so pick one for triib.",
        ));
    }
    if app.system.accent(&wanted).is_picked() {
        colors = colors.push(accent_row(&[SEED], wanted.accent, Message::Accent));
    }
    let still = app.system.look.animations == Some(false);
    let motion = if still {
        "The system asks for reduced motion, so triib stays still."
    } else {
        "Springs and slides as things change."
    };
    let content = column![
        component::section("Appearance"),
        appearance_row(looks.appearance, words, Message::Appearance),
        colors,
        component::section("Motion"),
        switch_row("Animations", motion, looks.animations, Message::Animations),
    ]
    .spacing(12);
    page(
        title("Settings", Some(Message::ShowSettings(false))),
        content,
    )
}

fn controllers(app: &App) -> Shown<'_> {
    let back = (app.link != Link::None).then_some(Message::ShowControllers(false));
    let bar = narrow(
        row![title("Choose a controller", back), settings_button()]
            .align_y(Center)
            .padding(Padding::ZERO.right(8)),
    );
    if app.refused {
        let state = empty(
            Icon::Lan,
            "triib can't look at your network",
            "Allow Local Network for triib in Settings, so it can find triib on your computers.",
        );
        let button = button::button(Kind::Filled, "Open Settings").on_press(Message::OpenSettings);
        return column![bar, state, container(button).center_x(Fill).padding(24)].into();
    }
    if app.found.is_empty() {
        let state = empty(
            Icon::Search,
            "Looking for triib…",
            "Open triib on a computer on this network, and turn on \"Allow phones and tablets\" \
             in its Settings.",
        );
        return column![bar, state].into();
    }
    let rows = app.found.iter().map(|found| {
        let here = app
            .target
            .as_ref()
            .is_some_and(|target| target.id == found.id);
        let state = match (here, app.is_known(found)) {
            (true, _) if app.link == Link::Attached => "Attached",
            (_, true) => "Paired",
            _ => "New",
        };
        let after = if here {
            Icon::Check
        } else {
            Icon::ChevronRight
        };
        let pick = Message::Pick(found.clone());
        tapped(Icon::Computer, &found.name, state, Some(after), pick)
    });
    page(bar, Column::with_children(rows).spacing(4))
}

fn pairing<'a>(app: &'a App, digits: &str, matched: bool) -> Shown<'a> {
    let (first, last) = digits.split_at(digits.len() / 2);
    let name = name(app);
    let hint = if matched {
        format!("Waiting for you to press Pair on {name}.")
    } else {
        format!("triib on {name} asks to pair this phone. Check that it shows the same digits.")
    };
    let mut answers = column![].spacing(8).max_width(320);
    if !matched {
        let same = button::button(Kind::Filled, "The digits match").size(button::Size::Medium);
        answers = answers.push(same.width(Fill).on_press(Message::DigitsMatch));
    }
    let stop = button::button(Kind::Text, "Cancel").size(button::Size::Medium);
    answers = answers.push(stop.width(Fill).on_press(Message::StopPairing));
    container(
        column![
            styled(format!("Pair with {name}"), Type::HeadlineSmall).center(),
            styled(format!("{first} {last}"), Type::DisplayLarge),
            container(quiet(hint).center()).max_width(320),
            answers,
        ]
        .spacing(24)
        .align_x(Center),
    )
    .padding(24)
    .center(Fill)
    .into()
}

fn attached(app: &App) -> Shown<'_> {
    let Some(network) = &app.network else {
        return waiting(format!("Asking {} about its network…", name(app)));
    };
    if let Some(connecting) = &app.connecting {
        return choose(connecting);
    }
    if let Some((id, entity)) = &app.entity {
        return device(app, network, id, entity.as_ref());
    }
    let content = match app.tab {
        Tab::Devices => devices(&network.entities),
        Tab::Connections => connections(app, &network.connections),
        Tab::Problems => problems(&network.problems),
    };
    column![
        narrow(controller_bar(app, network)),
        container(content).height(Fill),
        narrow(tabs(app, network))
    ]
    .into()
}

fn controller_bar<'a>(app: &'a App, network: &'a Network) -> Shown<'a> {
    let lost = app.link == Link::Lost;
    let state = match &network.status.interface {
        _ if lost => "Not reachable. Trying again…".to_owned(),
        Some(interface) if network.status.network == "running" => {
            format!("Attached, on {}", interface.name)
        }
        _ => format!("Attached, {}", network.status.network),
    };
    let glyph = if lost { Icon::LinkOff } else { Icon::Computer };
    let show = Message::ShowControllers(true);
    let controller = tapped(glyph, name(app), state, Some(Icon::ExpandMore), show);
    row![controller, settings_button()]
        .spacing(4)
        .align_y(Center)
        .padding(8)
        .into()
}

fn tabs<'a>(app: &App, network: &Network) -> Shown<'a> {
    let tab = |tab: Tab, glyph: Icon, label: String| {
        let selected = app.tab == tab;
        let glyph = if selected {
            icon::filled(glyph, 24)
        } else {
            icon::icon(glyph, 24)
        };
        let named = label.clone();
        let content = column![glyph, styled(label, Type::LabelMedium)]
            .spacing(4)
            .align_x(Center)
            .width(Fill);
        button::custom(Kind::Row, content)
            .selected(selected)
            .named(named)
            .height(56.0)
            .width(Fill)
            .on_press(Message::Tab(tab))
    };
    let problems = match network.problems.len() {
        0 => "Problems".to_owned(),
        count => format!("Problems ({count})"),
    };
    row![
        tab(Tab::Devices, Icon::Speaker, "Devices".into()),
        tab(Tab::Connections, Icon::Cable, "Connections".into()),
        tab(Tab::Problems, Icon::Warning, problems),
    ]
    .spacing(8)
    .padding(8)
    .into()
}

fn list<'a>(rows: impl Iterator<Item = Shown<'a>>) -> Shown<'a> {
    let rows = Column::with_children(rows).spacing(8).padding([8, 16]);
    component::scroll(narrow(rows)).height(Fill).into()
}

fn devices(entities: &[Listed]) -> Shown<'_> {
    if entities.is_empty() {
        let hint = "triib has found no AVB devices on its network yet.";
        return empty(Icon::Speaker, "No devices", hint);
    }
    list(entities.iter().map(|entity| {
        let group = entity.group.as_deref().filter(|group| !group.is_empty());
        let about = match group {
            Some(group) => format!("{group} · {}", entity.roles),
            None => entity.roles.clone(),
        };
        let open = Message::Open(Some(entity.entity_id.clone()));
        tapped(
            Icon::Speaker,
            &entity.name,
            about,
            Some(Icon::ChevronRight),
            open,
        )
    }))
}

fn stream_name<'a>(name: Option<&'a str>, kind: &str, index: u16) -> std::borrow::Cow<'a, str> {
    match name.filter(|name| !name.is_empty()) {
        Some(name) => name.into(),
        None => format!("{kind} {}", index + 1).into(),
    }
}

fn connections<'a>(app: &App, all: &'a [Connection]) -> Shown<'a> {
    let on_press = app.link == Link::Attached && !app.busy;
    let add = button::with_icon(Kind::Tonal, Icon::Add, "Connect a stream")
        .on_press_maybe(on_press.then_some(Message::ChooseInput));
    let add = container(add).center_x(Fill).padding([8, 0]);
    if all.is_empty() {
        let hint = "No listener is bound to a talker.";
        return column![empty(Icon::Cable, "No connections", hint), add].into();
    }
    let rows = all.iter().map(|one| {
        let output = stream_name(one.output_name.as_deref(), "Output", one.output);
        let input = stream_name(one.input_name.as_deref(), "Input", one.input);
        let disconnect = Message::Disconnect(one.listener_entity_id.clone(), one.input);
        let button = button::button(Kind::Text, "Disconnect")
            .named(format!("Disconnect {}", one.listener))
            .on_press_maybe(on_press.then_some(disconnect));
        card(
            column![
                styled(format!("{} · {output}", one.talker), Type::BodyLarge),
                row![
                    icon::icon(Icon::South, 16).style(style::on_surface_variant),
                    styled(format!("{} · {input}", one.listener), Type::BodyLarge).width(Fill),
                ]
                .spacing(8)
                .align_y(Center),
                row![
                    quiet(one.state.as_deref().unwrap_or_default()).width(Fill),
                    button
                ]
                .spacing(8)
                .align_y(Center),
            ]
            .spacing(4),
        )
    });
    list(rows.chain(std::iter::once(add.into())))
}

fn problems(all: &[Problem]) -> Shown<'_> {
    if all.is_empty() {
        let hint = "triib finds nothing wrong on its network.";
        return empty(Icon::CheckCircle, "No problems", hint);
    }
    list(all.iter().map(|problem| {
        let about = problem.stream.as_deref().or(problem.entity.as_deref());
        let glyph = if problem.severity == "error" {
            icon::icon(Icon::Error, 24).style(style::error_text)
        } else {
            icon::icon(Icon::Warning, 24).style(style::on_surface_variant)
        };
        let mut words = column![].spacing(2).width(Fill);
        if let Some(about) = about {
            words = words.push(styled(about, Type::TitleSmall));
        }
        words = words.push(styled(problem.says.as_str(), Type::BodyMedium));
        card(row![glyph, words].spacing(16))
    }))
}

fn fact<'a>(label: &'a str, value: impl text::IntoFragment<'a>) -> Shown<'a> {
    row![
        quiet(label).width(Fill),
        styled(value, Type::BodyMedium).width(iced::Length::FillPortion(2)),
    ]
    .spacing(16)
    .into()
}

fn device<'a>(
    app: &'a App,
    network: &'a Network,
    id: &'a str,
    entity: Option<&'a Entity>,
) -> Shown<'a> {
    let listed = network
        .entities
        .iter()
        .find(|listed| listed.entity_id == id);
    let bar = title(
        listed.map_or(id, |listed| &listed.name),
        Some(Message::Open(None)),
    );
    if listed.is_none() {
        let hint = "It is no longer on triib's network.";
        return column![bar, empty(Icon::Speaker, "Device gone", hint)].into();
    }
    let Some(entity) = entity else {
        return column![bar, waiting("Reading the device…".into())].into();
    };
    let free = app.link == Link::Attached && !app.busy;
    let mut facts = column![].spacing(8);
    for (label, value) in [
        ("Vendor", &entity.vendor),
        ("Model", &entity.model),
        ("Firmware", &entity.firmware),
    ] {
        if let Some(value) = value.as_deref().filter(|value| !value.is_empty()) {
            facts = facts.push(fact(label, value));
        }
    }
    for unit in &entity.audio_units {
        facts = facts.push(fact("Sampling rate", format!("{} Hz", unit.sampling_rate)));
    }
    for domain in &entity.clock_domains {
        let mut sources = domain.clock_sources.iter();
        let source = sources.find(|source| source.index == domain.clock_source);
        if let Some(name) = source.and_then(|source| source.name.as_deref()) {
            facts = facts.push(fact("Media clock", name));
        }
    }
    let identify = Message::Identify(id.to_owned());
    let identify = button::with_icon(Kind::Tonal, Icon::Lightbulb, "Identify")
        .on_press_maybe(free.then_some(identify));
    let mut content = column![card(facts), identify].spacing(16);
    if !entity.stream_inputs.is_empty() {
        content = content.push(component::section("Inputs"));
    }
    for input in &entity.stream_inputs {
        let act = if input.bound_to.is_some() {
            let disconnect = Message::Disconnect(id.to_owned(), input.index);
            button::button(Kind::Text, "Disconnect").on_press_maybe(free.then_some(disconnect))
        } else {
            let end = end(entity, input, "Input");
            let connect = free.then_some(Message::ChooseOutput(end));
            button::button(Kind::Tonal, "Connect").on_press_maybe(connect)
        };
        content = content.push(stream(input, "Input", Some(act.into())));
    }
    if !entity.stream_outputs.is_empty() {
        content = content.push(component::section("Outputs"));
    }
    for output in &entity.stream_outputs {
        content = content.push(stream(output, "Output", None));
    }
    page(bar, content)
}

fn stream<'a>(stream: &'a Stream, kind: &str, act: Option<Shown<'a>>) -> Shown<'a> {
    let name = stream_name(stream.name.as_deref(), kind, stream.index);
    let mut words = column![
        styled(name, Type::BodyLarge),
        quiet(stream.format.words.as_str()),
    ]
    .spacing(2)
    .width(Fill);
    if let Some(state) = &stream.state {
        words = words.push(quiet(state.as_str()));
    }
    card(row![words].push(act).spacing(8).align_y(Center))
}

fn end(entity: &Entity, stream: &Stream, kind: &str) -> End {
    let name = stream_name(stream.name.as_deref(), kind, stream.index);
    let device = entity.name.as_deref().unwrap_or(&entity.entity_id);
    End {
        entity: entity.entity_id.clone(),
        index: stream.index,
        name: format!("{device} · {name}"),
    }
}

fn choose(connecting: &Connecting) -> Shown<'_> {
    let stop = Some(Message::StopConnecting);
    let mut bar = title(
        if connecting.input.is_none() {
            "Choose an input"
        } else {
            "Choose an output"
        },
        stop,
    );
    if let Some(input) = &connecting.input {
        let about = container(quiet(format!("For {}", input.name))).padding([0, 16]);
        bar = column![bar, about].into();
    }
    if connecting.waiting {
        return column![bar, waiting("Connecting…".into())].into();
    }
    if connecting.doubtful {
        let anyway =
            button::button(Kind::Filled, "Connect anyway").on_press(Message::ConnectAnyway);
        let other = button::button(Kind::Text, "Choose another").on_press(Message::ConnectOther);
        let hint = "The output sends another format than the input is set to, so it may not play. \
                    You can change the format in triib on the computer.";
        return column![
            bar,
            empty(Icon::Warning, "The formats differ", hint),
            container(row![other, anyway].spacing(8))
                .center_x(Fill)
                .padding(24),
        ]
        .into();
    }
    let Some(streams) = &connecting.streams else {
        return column![bar, waiting("Reading the devices…".into())].into();
    };
    let mut content = column![].spacing(4);
    let mut any = false;
    for entity in streams {
        let (streams, kind) = match &connecting.input {
            None => (&entity.stream_inputs, "Input"),
            Some(input) if input.entity == entity.entity_id => continue,
            Some(_) => (&entity.stream_outputs, "Output"),
        };
        if streams.is_empty() {
            continue;
        }
        any = true;
        let device = entity.name.as_deref().unwrap_or(&entity.entity_id);
        content = content.push(component::section(device));
        for stream in streams {
            let end = end(entity, stream, kind);
            let on_press = match &connecting.input {
                None => Message::ChooseOutput(end),
                Some(_) => Message::Connect(end),
            };
            let name = stream_name(stream.name.as_deref(), kind, stream.index);
            let line = two_lines(name, stream.format.words.as_str());
            let row = button::custom(Kind::Row, line).height(ROW).width(Fill);
            content = content.push(row.on_press(on_press));
        }
    }
    if !any {
        let hint = "No other device has a stream for this.";
        return column![bar, empty(Icon::Cable, "Nothing to connect", hint)].into();
    }
    page(bar, content)
}

fn notice(app: &App) -> Option<Shown<'_>> {
    let words = app.notice.as_deref()?;
    let close = button::icon_button(Icon::Close).named("Close");
    let words = styled(words, Type::BodyMedium).width(Fill);
    let line = row![words, close.on_press(Message::DismissNotice)]
        .spacing(8)
        .align_y(Center);
    let bar = container(line)
        .padding([8, 16])
        .max_width(WIDEST)
        .style(style::dialog);
    Some(
        container(bar)
            .padding(Padding {
                top: 16.0,
                right: 16.0,
                bottom: app.insets.bottom + 88.0,
                left: 16.0,
            })
            .width(Fill)
            .height(Fill)
            .align_x(Center)
            .align_y(iced::Bottom)
            .into(),
    )
}
