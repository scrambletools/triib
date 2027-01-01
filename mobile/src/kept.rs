//! What the app remembers: the triibs it paired with, and its own key.

use std::io;
use std::path::PathBuf;

use serde::{Deserialize, Serialize};
use triib_link::Identity;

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

pub fn identity() -> io::Result<Identity> {
    Identity::load_or_create(&folder().join("phone.pem"))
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
