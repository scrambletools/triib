use std::io::{self, BufReader};
use std::net::{SocketAddr, TcpStream, ToSocketAddrs};
use std::sync::Arc;
use std::time::Duration;

use rustls::ClientConnection;
use rustls::pki_types::ServerName;
use serde::Deserialize;
use serde::de::DeserializeOwned;
use serde_json::{Value, json};

use crate::discovery::Found;
use crate::identity::{Identity, key_of};
use crate::wire::{Ask, Error, Reply, Tls, digits, nonce, promise, read_line, write_line};

const TO_CONNECT: Duration = Duration::from_secs(4);
const TO_ANSWER: Duration = Duration::from_secs(20);
const TO_ALLOW: Duration = Duration::from_secs(130);
const LONGEST: u64 = 16 << 20;

/// What triib says of itself.
#[derive(Debug, Clone, Deserialize)]
pub struct Hello {
    pub protocol: u32,
    pub version: String,
    pub name: String,
    /// Whether it knows this phone.
    pub paired: bool,
}

/// A connection from a phone to triib.
pub struct Client {
    stream: BufReader<Tls<ClientConnection>>,
    phone: String,
    key: String,
    next_id: u64,
}

impl Client {
    /// With `expected`, fails unless triib has the key it had when the phone paired with it.
    pub fn connect(
        found: &Found,
        identity: &Identity,
        phone_name: &str,
        expected: Option<&str>,
    ) -> io::Result<(Self, Hello)> {
        let tcp = open(found)?;
        tcp.set_nodelay(true)?;
        tcp.set_read_timeout(Some(TO_ANSWER))?;
        tcp.set_write_timeout(Some(TO_ANSWER))?;
        let name = ServerName::try_from("triib").map_err(io::Error::other)?;
        let connection =
            ClientConnection::new(identity.client()?, name).map_err(io::Error::other)?;
        let mut stream = Tls::new(connection, tcp);
        while stream.conn.is_handshaking() {
            stream.conn.complete_io(&mut stream.sock)?;
        }
        let key = stream
            .conn
            .peer_certificates()
            .and_then(|certificates| certificates.first())
            .map(key_of)
            .ok_or_else(|| io::Error::other("triib has no key"))?;
        if expected.is_some_and(|expected| expected != key) {
            return Err(io::Error::new(
                io::ErrorKind::PermissionDenied,
                "this is not the triib that the phone was paired with",
            ));
        }
        let mut client = Self {
            stream: BufReader::new(stream),
            phone: identity.key(),
            key,
            next_id: 1,
        };
        let hello = client.ask("hello", json!({ "name": phone_name }))?;
        Ok((client, hello))
    }

    /// What to remember this triib by.
    pub fn key(&self) -> &str {
        &self.key
    }

    /// Starts pairing, and gives the digits that triib shows too.
    pub fn pair(&mut self) -> io::Result<String> {
        #[derive(Deserialize)]
        struct Theirs {
            nonce: String,
        }
        let ours = nonce()?;
        let promise = promise(&self.phone, &ours);
        let Theirs { nonce } = self.ask("pair", json!({ "promise": promise }))?;
        self.send("pair/show", json!({ "nonce": ours }))?;
        Ok(digits(&self.phone, &self.key, &ours, &nonce))
    }

    /// Waits for the person at triib to answer.
    pub fn allowed(&mut self) -> io::Result<bool> {
        let tcp = &self.stream.get_ref().sock;
        tcp.set_read_timeout(Some(TO_ALLOW))?;
        let answer = self.receive()?;
        self.stream
            .get_ref()
            .sock
            .set_read_timeout(Some(TO_ANSWER))?;
        Ok(answer.map_err(io::Error::other)?["paired"] == true)
    }

    /// Hangs up from another thread.
    pub fn hang_up(&self) -> io::Result<impl Fn() + Send + Sync + 'static> {
        let tcp = Arc::new(self.stream.get_ref().sock.try_clone()?);
        Ok(move || {
            let _ = tcp.shutdown(std::net::Shutdown::Both);
        })
    }

    /// The outer error is the connection's, the inner one triib's.
    pub fn call(&mut self, method: &str, params: Value) -> io::Result<Result<Value, Error>> {
        self.send(method, params)?;
        self.receive()
    }

    fn ask<T: DeserializeOwned>(&mut self, method: &str, params: Value) -> io::Result<T> {
        let answer = self.call(method, params)?.map_err(io::Error::other)?;
        Ok(serde_json::from_value(answer)?)
    }

    fn send(&mut self, method: &str, params: Value) -> io::Result<()> {
        let ask = Ask {
            id: self.next_id,
            method: method.to_owned(),
            params,
        };
        self.next_id += 1;
        write_line(self.stream.get_mut(), &ask)
    }

    fn receive(&mut self) -> io::Result<Result<Value, Error>> {
        let reply: Reply = read_line(&mut self.stream, LONGEST)?;
        if reply.id + 1 != self.next_id {
            return Err(io::Error::other("the answer is for another request"));
        }
        Ok(match reply.error {
            Some(error) => Err(error),
            None => Ok(reply.result.unwrap_or_default()),
        })
    }
}

fn open(found: &Found) -> io::Result<TcpStream> {
    let mut addresses: Vec<SocketAddr> = found.addresses.clone();
    if addresses.is_empty() {
        addresses.extend((found.host.as_str(), found.port).to_socket_addrs()?);
    }
    addresses.sort_by_key(|address| !address.is_ipv4());
    let mut last = io::Error::new(io::ErrorKind::NotFound, "no address");
    for address in addresses {
        match TcpStream::connect_timeout(&address, TO_CONNECT) {
            Ok(stream) => return Ok(stream),
            Err(error) => last = error,
        }
    }
    Err(last)
}
