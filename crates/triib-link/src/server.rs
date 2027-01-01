use std::collections::BTreeSet;
use std::io::{self, BufReader};
use std::net::{Ipv4Addr, Ipv6Addr, SocketAddr, TcpListener, TcpStream};
use std::sync::atomic::{AtomicBool, AtomicUsize, Ordering};
use std::sync::{Arc, Mutex, mpsc};
use std::time::{Duration, Instant};

use rustls::{ServerConfig, ServerConnection};
use serde_json::{Value, json};

use crate::identity::{Identity, key_of};
use crate::wire::{Ask, Error, Reply, Tls, code, digits, nonce, promise, read_line, write_line};

const MOST_CONNECTIONS: usize = 16;
const LONGEST: u64 = 1 << 20;
const LONGEST_UNPAIRED: u64 = 4096;
const QUIET: Duration = Duration::from_secs(30);
const STUCK: Duration = Duration::from_secs(10);
const TO_ANSWER: Duration = Duration::from_secs(120);
const LOOK: Duration = Duration::from_millis(250);
const LONGEST_NAME: usize = 40;

pub enum Event {
    /// A phone asks to pair.
    Pair(Pairing),
    /// The phone with this key went away before it was answered.
    PairingGone(String),
    Request(Request),
}

#[derive(Debug, Clone)]
pub struct Pairing {
    pub name: String,
    pub key: String,
    /// The digits the phone shows too.
    pub digits: String,
    answer: mpsc::Sender<bool>,
}

impl Pairing {
    /// Add the phone with [`Server::set_paired`] before allowing it.
    pub fn answer(&self, allow: bool) {
        let _ = self.answer.send(allow);
    }
}

pub struct Request {
    pub method: String,
    pub params: Value,
    answer: mpsc::Sender<Result<Value, Error>>,
}

impl Request {
    pub fn answer(self, result: Result<Value, Error>) {
        let _ = self.answer.send(result);
    }
}

/// Listens for phones until dropped.
pub struct Server {
    port: u16,
    shared: Arc<Shared>,
}

struct Shared {
    config: Arc<ServerConfig>,
    key: String,
    name: String,
    version: String,
    paired: Mutex<BTreeSet<String>>,
    pairing: AtomicBool,
    connections: AtomicUsize,
    stopped: AtomicBool,
    on_event: Box<dyn Fn(Event) + Send + Sync>,
}

impl Server {
    /// `port` 0 takes any free one.
    pub fn start(
        identity: &Identity,
        name: String,
        version: String,
        port: u16,
        paired: BTreeSet<String>,
        on_event: impl Fn(Event) + Send + Sync + 'static,
    ) -> io::Result<Self> {
        let listener = listen(port)?;
        let port = listener.local_addr()?.port();
        let shared = Arc::new(Shared {
            config: identity.server()?,
            key: identity.key(),
            name,
            version,
            paired: Mutex::new(paired),
            pairing: AtomicBool::new(false),
            connections: AtomicUsize::new(0),
            stopped: AtomicBool::new(false),
            on_event: Box::new(on_event),
        });
        let accepting = Arc::clone(&shared);
        std::thread::Builder::new()
            .name("phones".into())
            .spawn(move || accept(&listener, &accepting))?;
        Ok(Self { port, shared })
    }

    pub fn port(&self) -> u16 {
        self.port
    }

    pub fn set_paired(&self, paired: BTreeSet<String>) {
        *lock(&self.shared.paired) = paired;
    }
}

impl Drop for Server {
    fn drop(&mut self) {
        self.shared.stopped.store(true, Ordering::Relaxed);
        for host in [
            SocketAddr::from((Ipv4Addr::LOCALHOST, self.port)),
            SocketAddr::from((Ipv6Addr::LOCALHOST, self.port)),
        ] {
            if TcpStream::connect_timeout(&host, LOOK).is_ok() {
                break;
            }
        }
    }
}

fn lock<T>(mutex: &Mutex<T>) -> std::sync::MutexGuard<'_, T> {
    mutex.lock().unwrap_or_else(|poison| poison.into_inner())
}

fn listen(port: u16) -> io::Result<TcpListener> {
    use socket2::{Domain, Socket, Type};
    let bind = |address: SocketAddr| -> io::Result<TcpListener> {
        let socket = Socket::new(Domain::for_address(address), Type::STREAM, None)?;
        if address.is_ipv6() {
            socket.set_only_v6(false)?;
        }
        #[cfg(unix)]
        socket.set_reuse_address(true)?;
        socket.bind(&address.into())?;
        socket.listen(16)?;
        Ok(socket.into())
    };
    let either = |port| {
        bind((Ipv6Addr::UNSPECIFIED, port).into())
            .or_else(|_| bind((Ipv4Addr::UNSPECIFIED, port).into()))
    };
    either(port).or_else(|_| either(0))
}

fn accept(listener: &TcpListener, shared: &Arc<Shared>) {
    loop {
        let accepted = listener.accept();
        if shared.stopped.load(Ordering::Relaxed) {
            return;
        }
        let Ok((stream, _)) = accepted else {
            std::thread::sleep(LOOK);
            continue;
        };
        if shared.connections.fetch_add(1, Ordering::Relaxed) >= MOST_CONNECTIONS {
            shared.connections.fetch_sub(1, Ordering::Relaxed);
            continue;
        }
        let serving = Arc::clone(shared);
        let started = std::thread::Builder::new()
            .name("phone".into())
            .spawn(move || {
                let _ = serve(stream, &serving);
                serving.connections.fetch_sub(1, Ordering::Relaxed);
            });
        if started.is_err() {
            shared.connections.fetch_sub(1, Ordering::Relaxed);
        }
    }
}

fn invalid(message: &str) -> Error {
    Error::new(code::INVALID, message)
}

fn serve(tcp: TcpStream, shared: &Shared) -> io::Result<()> {
    tcp.set_nodelay(true)?;
    tcp.set_read_timeout(Some(STUCK))?;
    tcp.set_write_timeout(Some(STUCK))?;
    let watched = tcp.try_clone()?;
    let connection = ServerConnection::new(Arc::clone(&shared.config)).map_err(io::Error::other)?;
    let mut stream = Tls::new(connection, tcp);
    let deadline = Instant::now() + STUCK;
    while stream.conn.is_handshaking() {
        if Instant::now() > deadline {
            return Err(io::ErrorKind::TimedOut.into());
        }
        stream.conn.complete_io(&mut stream.sock)?;
    }
    let phone = stream
        .conn
        .peer_certificates()
        .and_then(|certificates| certificates.first())
        .map(key_of)
        .ok_or_else(|| io::Error::other("a phone without a key"))?;
    let mut stream = BufReader::new(stream);
    let mut name = String::new();
    let mut promised = None;
    loop {
        let paired = lock(&shared.paired).contains(&phone);
        watched.set_read_timeout(Some(QUIET))?;
        let longest = if paired { LONGEST } else { LONGEST_UNPAIRED };
        let ask: Ask = read_line(&mut stream, longest)?;
        if shared.stopped.load(Ordering::Relaxed) {
            return Ok(());
        }
        let paired = paired && lock(&shared.paired).contains(&phone);
        let outcome = match ask.method.as_str() {
            "hello" => {
                name = tidy(ask.params["name"].as_str().unwrap_or_default());
                Ok(json!({
                    "protocol": crate::PROTOCOL,
                    "version": shared.version,
                    "name": shared.name,
                    "paired": paired,
                }))
            }
            "pair" if !paired => match ask.params["promise"].as_str() {
                Some(promise) => {
                    let ours = nonce()?;
                    promised = Some((promise.to_owned(), ours.clone()));
                    Ok(json!({ "nonce": ours }))
                }
                None => Err(invalid("no promise")),
            },
            "pair/show" if !paired => match (promised.take(), ask.params["nonce"].as_str()) {
                (Some((promised, ours)), Some(theirs)) if promise(&phone, theirs) == promised => {
                    let digits = digits(&phone, &shared.key, theirs, &ours);
                    pair(shared, &watched, &name, &phone, digits)?
                }
                _ => Err(invalid("the promise was not kept")),
            },
            _ if !paired => Err(Error::new(code::NOT_PAIRED, "This phone is not paired.")),
            _ => {
                let (answer, answered) = mpsc::channel();
                (shared.on_event)(Event::Request(Request {
                    method: ask.method,
                    params: ask.params,
                    answer,
                }));
                answered
                    .recv()
                    .unwrap_or_else(|_| Err(Error::new(code::NO_ANSWER, "triib did not answer.")))
            }
        };
        let (result, error) = match outcome {
            Ok(result) => (Some(result), None),
            Err(error) => (None, Some(error)),
        };
        let reply = Reply {
            id: ask.id,
            result,
            error,
        };
        write_line(stream.get_mut(), &reply)?;
    }
}

fn tidy(name: &str) -> String {
    let name: String = name
        .chars()
        .filter(|letter| {
            letter.is_alphanumeric() || letter.is_ascii_punctuation() || " ’‘".contains(*letter)
        })
        .take(LONGEST_NAME)
        .collect();
    let name = name.trim();
    if name.is_empty() { "Phone" } else { name }.to_owned()
}

/// Asks triib about the phone, one phone at a time, until it is answered or the phone is gone.
fn pair(
    shared: &Shared,
    watched: &TcpStream,
    name: &str,
    phone: &str,
    digits: String,
) -> io::Result<Result<Value, Error>> {
    if shared.pairing.swap(true, Ordering::AcqRel) {
        return Ok(Err(invalid("Another phone is pairing. Try again shortly.")));
    }
    let (answer, answered) = mpsc::channel();
    (shared.on_event)(Event::Pair(Pairing {
        name: name.to_owned(),
        key: phone.to_owned(),
        digits,
        answer,
    }));
    let deadline = Instant::now() + TO_ANSWER;
    let outcome = loop {
        match answered.recv_timeout(LOOK) {
            Ok(allowed) => break Ok(allowed),
            Err(mpsc::RecvTimeoutError::Disconnected) => break Ok(false),
            Err(mpsc::RecvTimeoutError::Timeout) => {}
        }
        let stopped = shared.stopped.load(Ordering::Relaxed);
        if stopped || Instant::now() > deadline || spoke(watched) {
            (shared.on_event)(Event::PairingGone(phone.to_owned()));
            break Err(io::ErrorKind::ConnectionAborted.into());
        }
    };
    shared.pairing.store(false, Ordering::Release);
    outcome.map(|allowed| Ok(json!({ "paired": allowed })))
}

/// A phone that waits says nothing, so anything heard means that it hung up.
fn spoke(stream: &TcpStream) -> bool {
    if stream.set_nonblocking(true).is_err() {
        return true;
    }
    let heard = stream.peek(&mut [0]);
    let _ = stream.set_nonblocking(false);
    !matches!(heard, Err(error) if error.kind() == io::ErrorKind::WouldBlock)
}
