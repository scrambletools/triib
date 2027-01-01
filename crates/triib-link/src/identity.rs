use std::fmt::Write as _;
use std::io;
use std::net::TcpStream;
use std::path::Path;

use scramble_tls::Stream;
use sha2::{Digest, Sha256};

/// What triib on a computer proves itself with, made once and kept.
#[derive(Clone)]
pub struct Identity(scramble_tls::Identity);

impl Identity {
    /// The one in `folder`, or a new one kept there.
    pub fn kept(folder: &Path) -> io::Result<Self> {
        scramble_tls::Identity::kept(folder, &["triib".to_owned()]).map(Self)
    }

    /// What phones remember this triib by.
    pub fn key(&self) -> String {
        key_of(self.0.certificate())
    }

    pub(crate) fn accept(&self, socket: TcpStream) -> io::Result<Stream> {
        self.0.accept(socket)
    }
}

/// The secret a phone proves itself with, made once and kept.
#[derive(Clone)]
pub struct Phone([u8; 32]);

impl Phone {
    pub fn new() -> io::Result<Self> {
        let mut secret = [0; 32];
        scramble_tls::random(&mut secret)?;
        Ok(Self(secret))
    }

    /// The phone with this secret, as [`Self::to_keep`] gave it.
    pub fn kept(secret: &[u8]) -> io::Result<Self> {
        let damaged = |_| io::Error::new(io::ErrorKind::InvalidData, "the phone's key is damaged");
        secret.try_into().map(Self).map_err(damaged)
    }

    pub fn to_keep(&self) -> &[u8] {
        &self.0
    }

    /// The secret for one triib alone, so that no triib can pass for the phone at another.
    pub(crate) fn secret(&self, triib: &str) -> String {
        digest(&[b"triib phone 1", &self.0, triib.as_bytes()])
    }

    /// What the triib with this key remembers the phone by.
    pub fn key(&self, triib: &str) -> String {
        phone_key(&self.secret(triib))
    }
}

pub(crate) fn phone_key(secret: &str) -> String {
    digest(&[b"triib phone key 1", secret.as_bytes()])
}

pub(crate) fn key_of(certificate: &[u8]) -> String {
    hex(&Sha256::digest(certificate))
}

pub(crate) fn digest(parts: &[&[u8]]) -> String {
    let mut hash = Sha256::new();
    for part in parts {
        hash.update((part.len() as u64).to_be_bytes());
        hash.update(part);
    }
    hex(&hash.finalize())
}

pub(crate) fn hex(bytes: &[u8]) -> String {
    bytes.iter().fold(String::new(), |mut text, byte| {
        let _ = write!(text, "{byte:02x}");
        text
    })
}
