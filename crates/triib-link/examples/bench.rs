//! Stands in for triib while trying the phone app: `bench NAME PORT [KEY_FOLDER [ANSWERS]]` pairs with every phone.

use std::collections::BTreeSet;
use std::sync::{Mutex, mpsc};

use serde_json::{Value, json};
use triib_link::{Error, Event, Identity, Server, announce, code};

struct Input {
    device: usize,
    name: &'static str,
    from: Option<usize>,
}

const DEVICES: [(&str, &str); 4] = [
    ("Stage box", "Stage"),
    ("Mixer", "Front of house"),
    ("Left speaker", "Front of house"),
    ("Right speaker", "Front of house"),
];
const OUTPUTS: [(usize, &str); 3] = [(0, "Microphones"), (1, "Main mix"), (1, "Monitor mix")];

fn id(device: usize) -> String {
    format!("0x8c1f6436c00000{device:02x}")
}

fn output_index(output: usize) -> usize {
    let (device, _) = OUTPUTS[output];
    OUTPUTS[..output]
        .iter()
        .filter(|(other, _)| *other == device)
        .count()
}

fn input_index(inputs: &[Input], input: usize) -> usize {
    let device = inputs[input].device;
    inputs[..input]
        .iter()
        .filter(|other| other.device == device)
        .count()
}

fn format_of(device: usize) -> Value {
    let rate = if device == 3 { "96 kHz" } else { "48 kHz" };
    json!({ "code": rate, "words": format!("AAF, {rate}, 8 channels, 24-bit") })
}

fn answer(inputs: &mut [Input], method: &str, params: &Value) -> Result<Value, Error> {
    let receiving = |from: Option<usize>| match from {
        Some(output) => {
            let (device, name) = OUTPUTS[output];
            format!("From {} · {name}, receiving", DEVICES[device].0)
        }
        None => "Not connected".into(),
    };
    let input = || {
        let entity = params["listener_entity_id"].as_str()?;
        let index = params["input"].as_u64()? as usize;
        (0..inputs.len()).find(|input| {
            id(inputs[*input].device) == entity && input_index(inputs, *input) == index
        })
    };
    let wrong = || Error::new(code::INVALID, "There is no such stream.");
    Ok(match method {
        "status" => json!({ "network": "running", "interface": { "name": "en7" } }),
        "list_entities" => {
            let entities = DEVICES.iter().enumerate().map(|(device, (name, group))| {
                let roles = match device {
                    0 => "Talker, 1 stream",
                    1 => "Talker, 2 streams, and listener, 1 stream",
                    _ => "Listener, 1 stream",
                };
                json!({ "entity_id": id(device), "name": name, "group": group, "roles": roles,
                    "model_read": true })
            });
            json!({ "entities": entities.collect::<Vec<_>>() })
        }
        "list_connections" => {
            let bound = inputs.iter().enumerate().filter_map(|(input, one)| {
                let output = one.from?;
                let (talker, name) = OUTPUTS[output];
                Some(json!({
                    "listener_entity_id": id(one.device), "listener": DEVICES[one.device].0,
                    "input": input_index(inputs, input), "input_name": one.name,
                    "talker_entity_id": id(talker), "talker": DEVICES[talker].0,
                    "output": output_index(output), "output_name": name,
                    "state": receiving(one.from),
                }))
            });
            json!({ "connections": bound.collect::<Vec<_>>() })
        }
        "list_problems" => json!({ "problems": [{
            "severity": "warning", "entity": DEVICES[3].0,
            "says": "Its media clock unlocked 3 times since it started.",
        }] }),
        "describe_entity" => {
            let entity = params["entity_id"].as_str().unwrap_or_default();
            let device = (0..DEVICES.len()).find(|device| id(*device) == entity);
            let device = device.ok_or_else(wrong)?;
            let own_inputs = inputs.iter().filter(|input| input.device == device);
            let own_outputs = OUTPUTS.iter().filter(|(other, _)| *other == device);
            json!({
                "entity_id": entity, "name": DEVICES[device].0,
                "vendor": "Bench", "model": "Pretend device", "firmware": "1.0",
                "audio_units": [{ "sampling_rate": if device == 3 { 96000 } else { 48000 } }],
                "clock_domains": [{ "clock_source": 0,
                    "clock_sources": [{ "index": 0, "name": "Internal" }] }],
                "stream_inputs": own_inputs.enumerate().map(|(index, input)| json!({
                    "index": index, "name": input.name, "format": format_of(device),
                    "bound_to": input.from, "state": receiving(input.from),
                })).collect::<Vec<_>>(),
                "stream_outputs": own_outputs.enumerate().map(|(index, (_, name))| json!({
                    "index": index, "name": name, "format": format_of(device),
                })).collect::<Vec<_>>(),
            })
        }
        "connect" => {
            let input = input().ok_or_else(wrong)?;
            let entity = params["talker_entity_id"].as_str().unwrap_or_default();
            let index = params["output"].as_u64().unwrap_or_default() as usize;
            let output = (0..OUTPUTS.len())
                .find(|output| id(OUTPUTS[*output].0) == entity && output_index(*output) == index)
                .ok_or_else(wrong)?;
            if inputs[input].device == 3 && params["despite_formats"] != true {
                return Err(Error::new(code::INVALID, "They differ: despite_formats"));
            }
            inputs[input].from = Some(output);
            json!({ "text": "Connected." })
        }
        "disconnect" => {
            let input = input().ok_or_else(wrong)?;
            inputs[input].from = None;
            json!({ "text": "Disconnected." })
        }
        "identify" => json!({ "text": "Identifying." }),
        _ => return Err(Error::new(code::UNKNOWN, "There is no such request.")),
    })
}

fn main() -> std::io::Result<()> {
    let words: Vec<String> = std::env::args().skip(1).collect();
    let [name, port, file @ ..] = &words[..] else {
        eprintln!("usage: bench NAME PORT [KEY_FOLDER [ANSWERS]]");
        std::process::exit(2);
    };
    let folder = match file.first() {
        Some(folder) => folder.into(),
        None => std::env::temp_dir().join(format!("triib-bench-{}", std::process::id())),
    };
    let identity = Identity::kept(&folder)?;
    let input = |device, name, from| Input { device, name, from };
    let inputs = Mutex::new(vec![
        input(1, "From the stage", Some(0)),
        input(2, "Speaker", Some(1)),
        input(3, "Speaker", None),
    ]);
    let written: Option<Value> = match file.get(1) {
        Some(file) => Some(serde_json::from_slice(&std::fs::read(file)?)?),
        None => None,
    };
    let (sender, pairings) = mpsc::channel();
    let on_event = move |event| match event {
        Event::Pair(pairing) => {
            let _ = sender.send(pairing);
        }
        Event::PairingGone(_) => println!("gone"),
        Event::Request(request) => {
            let mut inputs = inputs.lock().unwrap_or_else(|poison| poison.into_inner());
            if !request.method.starts_with("list") && request.method != "status" {
                println!("{} {}", request.method, request.params);
            }
            let answer = match &written {
                Some(written) => {
                    let about = request.params["entity_id"].as_str();
                    let missing = || Error::new(code::UNKNOWN, "It isn't written down.");
                    let found = written.get(about.unwrap_or(&request.method));
                    found.cloned().ok_or_else(missing)
                }
                None => answer(&mut inputs, &request.method, &request.params),
            };
            request.answer(answer);
        }
    };
    let port = port.parse().unwrap_or(0);
    let version = env!("CARGO_PKG_VERSION").to_owned();
    let paired = BTreeSet::new();
    let server = Server::start(&identity, name.clone(), version, port, paired, on_event)?;
    let _announcement = announce(name, &identity.key(), server.port())?;
    println!("{name} on {}", server.port());
    let mut paired = BTreeSet::new();
    for pairing in pairings {
        println!("{} shows {}", pairing.name, pairing.digits);
        paired.insert(pairing.key.clone());
        server.set_paired(paired.clone());
        std::thread::sleep(std::time::Duration::from_secs(2));
        pairing.answer(true);
    }
    Ok(())
}
