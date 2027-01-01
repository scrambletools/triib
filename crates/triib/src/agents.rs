//! Outside control: the calls programs make over the control channel,
//! mostly AI agents through `triib --mcp`. triib asks the user before an
//! agent it has not seen gets to act.

use iced::futures::channel::oneshot;
use iced::widget::space;
use iced::{Element, Fill, Task, window};
use scramble_control::{Answer, Call, Consent, Error, Heard, READY, Request, Rules, code};
use scramble_ui::button::{self, Kind};
use scramble_ui::component;
use scramble_ui::icon::Icon;
use serde_json::json;

use crate::app::{Message, Triib};
use crate::fl;
use crate::network::Action;
use crate::tools;

/// Agents waiting for the user to allow them, the ones turned away, and
/// the changes agents wait on.
pub struct Agents {
    consent: Consent<(), ()>,
    /// Actions agents asked for, answered once the network has done them.
    pub waits: Vec<(Action, Answer)>,
    /// Firmware updates agents asked for, by entity and memory object,
    /// answered once they end.
    pub firmware_waits: Vec<((atdecc::EntityId, u16), Answer)>,
    /// Crash dumps agents asked to save, by entity, answered once read.
    pub crash_waits: Vec<(atdecc::EntityId, Answer)>,
}

impl Default for Agents {
    fn default() -> Self {
        let about = json!({
            "version": env!("CARGO_PKG_VERSION"),
            "development": !crate::edition::PRODUCTION,
        });
        Self {
            consent: Consent::new("triib", about),
            waits: Vec::new(),
            firmware_waits: Vec::new(),
            crash_waits: Vec::new(),
        }
    }
}

impl Triib {
    pub fn control(&mut self, call: Call) -> Task<Message> {
        let rules = Rules {
            on: self.settings.outside_control,
            allowed: &self.settings.allowed_agents,
        };
        match self.agents.consent.hear(call, rules) {
            Heard::Ask => return ask_for_attention(),
            Heard::List(call) => call.reply(Ok(json!({ "tools": tools::list() }))),
            Heard::Run(request) => return self.run_tool(&request),
            Heard::Other(call) => call.unknown(),
            Heard::Nothing => {}
        }
        Task::none()
    }

    /// Runs the tool a call names.
    pub fn run_tool(&mut self, request: &Request) -> Task<Message> {
        let Some(tool) = tools::find(&request.tool) else {
            request.unknown();
            return Task::none();
        };
        tool.start(self, request.arguments.clone(), &request.answer)
            .unwrap_or_else(Task::none)
    }

    /// The user answered the first prompt.
    pub fn agent_answered(&mut self, allow: bool) -> Task<Message> {
        let Some(answered) = self.agents.consent.answer(allow) else {
            return Task::none();
        };
        if answered.allowed {
            self.settings.allowed_agents.push(answered.caller.name);
            self.save_settings();
        }
        let mut tasks: Vec<_> = answered
            .run
            .iter()
            .map(|request| self.run_tool(request))
            .collect();
        if answered.asks {
            tasks.push(ask_for_attention());
        }
        Task::batch(tasks)
    }

    /// Outside control was turned off: waiting agents hear so.
    pub fn outside_control_off(&mut self) {
        self.agents.consent.turned_off();
    }

    /// The network finished `action`: the agent that asked for it hears
    /// how it went.
    pub fn agent_action_finished(&mut self, action: Action, outcome: atdecc::controller::Outcome) {
        if let Some(position) = self
            .agents
            .waits
            .iter()
            .position(|(waiting, _)| *waiting == action)
        {
            let (_, answer) = self.agents.waits.remove(position);
            answer.send(tools::finished(self, action, outcome));
        }
    }

    /// The network stopped: the changes agents wait on will not finish.
    pub fn agent_actions_dropped(&mut self) {
        let waits = self.agents.waits.drain(..).map(|(_, answer)| answer);
        let updates = self
            .agents
            .firmware_waits
            .drain(..)
            .map(|(_, answer)| answer);
        let crashes = self.agents.crash_waits.drain(..).map(|(_, answer)| answer);
        for answer in waits.chain(updates).chain(crashes) {
            answer.send(Err(Error::new(
                code::INTERNAL_ERROR,
                "triib's network stopped before the device answered",
            )));
        }
    }

    /// The prompt asking whether the first agent may control triib, for
    /// the layer over the window, while one asks.
    pub fn agent_prompt(&self) -> Option<Element<'_, Message>> {
        let (caller, ready) = self.agents.consent.asks_about()?;
        let agent = caller.shown.as_str();
        Some(component::dialog(
            // Over nothing of its own: the window is in the layer below.
            space().width(Fill).height(Fill),
            Some(Icon::Lock),
            fl!("agent-prompt-title", agent = agent),
            fl!("agent-prompt-body", agent = agent),
            vec![
                button::button(Kind::Text, fl!("agent-prompt-deny"))
                    .on_press_maybe(ready.then_some(Message::AgentAnswered(false)))
                    .into(),
                button::button(Kind::Filled, fl!("agent-prompt-allow"))
                    .on_press_maybe(ready.then_some(Message::AgentAnswered(true)))
                    .into(),
            ],
        ))
    }
}

/// A prompt came up: its buttons take clicks after a moment, and the
/// window asks for attention until the user comes to it, as triib may be
/// behind other windows.
pub fn ask_for_attention() -> Task<Message> {
    let (ready, waited) = oneshot::channel();
    std::thread::spawn(move || {
        std::thread::sleep(READY);
        let _ = ready.send(());
    });
    Task::batch([
        Task::perform(waited, |_| Message::AgentPromptReady),
        window::latest().and_then(|id| {
            window::request_user_attention(id, Some(window::UserAttention::Critical))
        }),
    ])
}

#[cfg(test)]
mod tests {
    use iced::Size;
    use scramble_control::Call;
    use serde_json::json;

    use crate::app::Triib;

    /// The prompt about an agent comes over the whole window, in the layer
    /// above it, with the window still there under it.
    #[test]
    fn the_prompt_comes_over_the_whole_window() {
        let (entities, models) = crate::view::tests::bench();
        let interface = avb_net::Interface {
            name: "enp6s0".to_owned(),
            mac: avb_net::MacAddress([0x9c, 0x6b, 0x00, 0x30, 0x9a, 0x2b]),
            up: true,
            speed: None,
            physical: true,
            wireless: false,
            hardware_clock: None,
        };
        let settings = crate::settings::Settings {
            view: crate::settings::View::Entities,
            ..crate::settings::Settings::default()
        };
        let mut triib = Triib::sample(settings, interface, entities, models);
        let agent = json!({ "name": "claude-code", "title": "Claude Code" });
        let _ = triib.control(Call::local("agent/hello", agent, drop));
        let mut simulator = crate::view::tests::simulate(&triib, Size::new(1280.0, 800.0));
        let title = simulator
            .find("Allow Claude Code to control triib?")
            .expect("the prompt")
            .bounds();
        assert!(title.width > 0.0, "{title:?}");
        assert!((title.center_x() - 640.0).abs() < 40.0, "{title:?}");
        assert!(simulator.find("Entities").is_ok());
    }
}
