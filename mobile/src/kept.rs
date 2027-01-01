//! What the app remembers: the triibs it paired with, and its own key.

use std::io;
use std::path::PathBuf;

use serde::{Deserialize, Serialize};
use triib_link::Phone;

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct Known {
    pub key: String,
    pub name: String,
}

/// The triibs paired with, the one used last first.
#[derive(Debug, Clone, Default, PartialEq, Eq, Serialize, Deserialize)]
pub struct Kept {
    pub known: Vec<Known>,
}

fn folder() -> PathBuf {
    if let Some(folder) = std::env::var_os("TRIIB_MOBILE_DATA") {
        return folder.into();
    }
    let home = PathBuf::from(std::env::var_os("HOME").unwrap_or_default());
    if cfg!(target_vendor = "apple") {
        home.join("Library/Application Support/triib-mobile")
    } else {
        home.join(".local/share/triib-mobile")
    }
}

impl Kept {
    pub fn load() -> Self {
        let text = std::fs::read(folder().join("kept.json")).unwrap_or_default();
        serde_json::from_slice(&text).unwrap_or_default()
    }

    pub fn save(&self) -> io::Result<()> {
        let folder = folder();
        std::fs::create_dir_all(&folder)?;
        let new = folder.join("kept.json.new");
        std::fs::write(&new, serde_json::to_vec(self)?)?;
        std::fs::rename(new, folder.join("kept.json"))
    }

    pub fn used(&mut self, key: &str, name: &str) {
        self.known.retain(|known| known.key != key);
        let known = Known {
            key: key.to_owned(),
            name: name.to_owned(),
        };
        self.known.insert(0, known);
    }

    pub fn forget(&mut self, key: &str) {
        self.known.retain(|known| known.key != key);
    }
}

/// The phone's key, and why it will be another one next time if it will.
pub fn phone() -> io::Result<(Phone, Option<io::Error>)> {
    match secret::read() {
        Ok(Some(secret)) => Ok((Phone::kept(&secret)?, None)),
        Ok(None) => {
            let phone = Phone::new()?;
            let error = secret::write(phone.to_keep()).err();
            Ok((phone, error))
        }
        Err(error) => Ok((Phone::new()?, Some(error))),
    }
}

#[cfg(target_os = "ios")]
mod secret {
    use std::io;

    use security_framework::passwords::{get_generic_password, set_generic_password};

    const NOT_FOUND: i32 = -25300;
    const PLACE: (&str, &str) = ("run.triib", "phone");

    pub fn read() -> io::Result<Option<Vec<u8>>> {
        match get_generic_password(PLACE.0, PLACE.1) {
            Ok(secret) => Ok(Some(secret)),
            Err(error) if error.code() == NOT_FOUND => Ok(None),
            Err(error) => Err(io::Error::other(error)),
        }
    }

    pub fn write(secret: &[u8]) -> io::Result<()> {
        set_generic_password(PLACE.0, PLACE.1, secret).map_err(io::Error::other)
    }
}

#[cfg(not(target_os = "ios"))]
mod secret {
    use std::io::{self, Write};

    pub fn read() -> io::Result<Option<Vec<u8>>> {
        match std::fs::read(super::folder().join("phone.key")) {
            Ok(secret) => Ok(Some(secret)),
            Err(error) if error.kind() == io::ErrorKind::NotFound => Ok(None),
            Err(error) => Err(error),
        }
    }

    pub fn write(secret: &[u8]) -> io::Result<()> {
        std::fs::create_dir_all(super::folder())?;
        let mut options = std::fs::OpenOptions::new();
        options.write(true).create_new(true);
        #[cfg(unix)]
        std::os::unix::fs::OpenOptionsExt::mode(&mut options, 0o600);
        options
            .open(super::folder().join("phone.key"))?
            .write_all(secret)
    }
}

pub fn phone_name() -> String {
    #[cfg(target_os = "ios")]
    if let Some(main) = objc2::MainThreadMarker::new() {
        return objc2_ui_kit::UIDevice::currentDevice(main)
            .name()
            .to_string();
    }
    triib_link::computer_name()
}
