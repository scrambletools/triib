use std::collections::BTreeSet;
use std::io::ErrorKind;
use std::net::{Ipv4Addr, SocketAddr};
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::mpsc;
use std::time::Duration;

use serde_json::json;
use triib_link::{Client, Event, Found, Identity, Pairing, Phone, Server, announce, browse, code};

const SOON: Duration = Duration::from_secs(10);

fn identity() -> Identity {
    static MADE: AtomicUsize = AtomicUsize::new(0);
    let made = MADE.fetch_add(1, Ordering::Relaxed);
    let name = format!("triib-link-{}-{made}", std::process::id());
    let folder = std::env::temp_dir().join(name);
    let identity = Identity::kept(&folder).unwrap();
    assert_eq!(Identity::kept(&folder).unwrap().key(), identity.key());
    std::fs::remove_dir_all(folder).unwrap();
    identity
}

struct Bench {
    server: Server,
    triib: Identity,
    found: Found,
    pairings: mpsc::Receiver<Result<Pairing, String>>,
}

fn bench(paired: &[&Phone]) -> Bench {
    let triib = identity();
    let (sender, pairings) = mpsc::channel();
    let paired = paired.iter().map(|phone| phone.key(&triib.key())).collect();
    let on_event = move |event| match event {
        Event::Pair(pairing) => sender.send(Ok(pairing)).unwrap(),
        Event::PairingGone(key) => sender.send(Err(key)).unwrap(),
        Event::Request(request) => {
            let answer = json!({ "asked": request.method, "with": request.params });
            request.answer(Ok(answer));
        }
    };
    let server = Server::start(&triib, "desk".into(), "1.0".into(), 0, paired, on_event).unwrap();
    let found = Found {
        id: triib.key()[..16].into(),
        name: "desk".into(),
        host: "localhost".into(),
        port: server.port(),
        addresses: vec![SocketAddr::from((Ipv4Addr::LOCALHOST, server.port()))],
    };
    Bench {
        server,
        triib,
        found,
        pairings,
    }
}

#[test]
fn a_phone_pairs_once_and_is_known_after() {
    let bench = bench(&[]);
    let phone = Phone::new().unwrap();
    let (mut client, hello) =
        Client::connect(&bench.found, &phone, "My\u{202e} iPhone\n", None).unwrap();
    assert!(!hello.paired);
    assert_eq!(client.key(), bench.triib.key());
    let refused = client.call("status", json!({})).unwrap().unwrap_err();
    assert_eq!(refused.code, code::NOT_PAIRED);
    let digits = client.pair().unwrap();
    let pairing = bench.pairings.recv_timeout(SOON).unwrap().unwrap();
    assert_eq!(pairing.digits, digits);
    assert_eq!(pairing.name, "My iPhone");
    bench
        .server
        .set_paired(BTreeSet::from([pairing.key.clone()]));
    pairing.answer(true);
    assert!(client.allowed().unwrap());
    let answer = client.call("status", json!({ "a": 1 })).unwrap().unwrap();
    assert_eq!(answer, json!({ "asked": "status", "with": { "a": 1 } }));

    let key = bench.triib.key();
    let (mut again, hello) = Client::connect(&bench.found, &phone, "", Some(&key)).unwrap();
    assert!(hello.paired);
    bench.server.set_paired(BTreeSet::new());
    let refused = again.call("status", json!({})).unwrap().unwrap_err();
    assert_eq!(refused.code, code::NOT_PAIRED);
    let (mut again, hello) = Client::connect(&bench.found, &phone, "", Some(&key)).unwrap();
    assert!(!hello.paired);
    assert!(again.call("status", json!({})).unwrap().is_err());
}

#[test]
fn a_refused_phone_stays_out() {
    let bench = bench(&[]);
    let phone = Phone::new().unwrap();
    let (mut client, _) = Client::connect(&bench.found, &phone, "Phone", None).unwrap();
    client.pair().unwrap();
    bench
        .pairings
        .recv_timeout(SOON)
        .unwrap()
        .unwrap()
        .answer(false);
    assert!(!client.allowed().unwrap());
    assert!(client.call("status", json!({})).unwrap().is_err());
}

#[test]
fn another_triib_in_its_place_is_refused() {
    let phone = Phone::new().unwrap();
    let bench = bench(&[&phone]);
    let other = identity().key();
    let error = Client::connect(&bench.found, &phone, "Phone", Some(&other)).err();
    assert_eq!(error.unwrap().kind(), ErrorKind::PermissionDenied);
}

#[test]
fn a_phone_that_hangs_up_takes_its_question_along() {
    let bench = bench(&[]);
    let phone = Phone::new().unwrap();
    let (mut client, _) = Client::connect(&bench.found, &phone, "Phone", None).unwrap();
    client.pair().unwrap();
    let _asked = bench.pairings.recv_timeout(SOON).unwrap().unwrap();
    drop(client);
    let gone = bench.pairings.recv_timeout(SOON).unwrap().unwrap_err();
    assert_eq!(gone, phone.key(&bench.triib.key()));
    let (mut client, _) = Client::connect(&bench.found, &phone, "Phone", None).unwrap();
    client.pair().unwrap();
    assert!(bench.pairings.recv_timeout(SOON).unwrap().is_ok());
}

#[test]
fn a_stopped_triib_answers_no_more() {
    let phone = Phone::new().unwrap();
    let bench = bench(&[&phone]);
    let key = bench.triib.key();
    let (mut client, _) = Client::connect(&bench.found, &phone, "Phone", Some(&key)).unwrap();
    drop(bench.server);
    assert!(client.call("status", json!({})).is_err());
    assert!(Client::connect(&bench.found, &phone, "Phone", None).is_err());
}

#[test]
fn a_known_phone_is_known_only_by_its_secret() {
    let phone = Phone::new().unwrap();
    let bench = bench(&[&phone]);
    let (mut client, hello) = Client::connect(&bench.found, &phone, "Phone", None).unwrap();
    assert!(!hello.paired);
    let refused = client.call("status", json!({})).unwrap().unwrap_err();
    assert_eq!(refused.code, code::NOT_PAIRED);
    let key = bench.triib.key();
    let other = Phone::new().unwrap();
    let (_, hello) = Client::connect(&bench.found, &other, "Phone", Some(&key)).unwrap();
    assert!(!hello.paired);
    let again = Phone::kept(phone.to_keep()).unwrap();
    let (_, hello) = Client::connect(&bench.found, &again, "Phone", Some(&key)).unwrap();
    assert!(hello.paired);
}

#[test]
#[ignore = "needs a network that carries multicast"]
fn an_announced_triib_is_found_until_it_goes() {
    let triib = identity().key();
    let (sender, found) = mpsc::channel();
    let _browser = browse(move |all| sender.send(all.unwrap()).unwrap()).unwrap();
    let here = |all: &Vec<Found>| {
        all.iter()
            .any(|one| one.is(&triib) && one.name == "Desk, 2")
    };
    let announcement = announce("Desk, 2", &triib, 4321).unwrap();
    while !here(&found.recv_timeout(SOON).unwrap()) {}
    drop(announcement);
    while here(&found.recv_timeout(SOON).unwrap()) {}
}
