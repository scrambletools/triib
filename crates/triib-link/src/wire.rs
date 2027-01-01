use std::io::{self, BufRead, Read, Write};

use serde::{Deserialize, Serialize};
use serde_json::Value;

use crate::identity::{digest, hex};

pub mod code {
    pub const NO_ANSWER: i64 = -32000;
    /// The phone is not paired, or not any more.
    pub const NOT_PAIRED: i64 = -32002;
    pub const INVALID: i64 = -32600;
    pub const UNKNOWN: i64 = -32601;
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Error {
    pub code: i64,
    pub message: String,
}

impl Error {
    pub fn new(code: i64, message: impl Into<String>) -> Self {
        Self {
            code,
            message: message.into(),
        }
    }
}

impl std::fmt::Display for Error {
    fn fmt(&self, formatter: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        formatter.write_str(&self.message)
    }
}

impl std::error::Error for Error {}

#[derive(Serialize, Deserialize)]
pub struct Ask {
    pub id: u64,
    pub method: String,
    #[serde(default)]
    pub params: Value,
}

#[derive(Serialize, Deserialize)]
pub struct Reply {
    pub id: u64,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub result: Option<Value>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub error: Option<Error>,
}

pub fn write_line(to: &mut impl Write, message: &impl Serialize) -> io::Result<()> {
    let mut line = serde_json::to_vec(message)?;
    line.push(b'\n');
    to.write_all(&line)?;
    to.flush()
}

pub fn read_line<T: for<'de> Deserialize<'de>>(
    from: &mut impl BufRead,
    longest: u64,
) -> io::Result<T> {
    let mut line = Vec::new();
    from.take(longest).read_until(b'\n', &mut line)?;
    match line.last() {
        None => Err(io::ErrorKind::UnexpectedEof.into()),
        Some(b'\n') => Ok(serde_json::from_slice(&line)?),
        Some(_) => Err(io::Error::new(
            io::ErrorKind::InvalidData,
            "a line too long",
        )),
    }
}

pub fn nonce() -> io::Result<String> {
    let mut bytes = [0; 32];
    scramble_tls::random(&mut bytes)?;
    Ok(hex(&bytes))
}

/// The phone promises its number before it sees triib's, so nobody between them can steer the digits.
pub fn promise(phone_key: &str, phone_nonce: &str) -> String {
    let parts = ["triib promise 1", phone_key, phone_nonce];
    digest(&parts.map(str::as_bytes))
}

pub fn digits(phone_key: &str, key: &str, phone_nonce: &str, nonce: &str) -> String {
    let parts = ["triib digits 1", phone_key, key, phone_nonce, nonce];
    let digest = digest(&parts.map(str::as_bytes));
    let number = u64::from_str_radix(&digest[..16], 16).unwrap_or_default();
    format!("{:06}", number % 1_000_000)
}
