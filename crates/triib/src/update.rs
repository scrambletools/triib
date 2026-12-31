//! What scramble-ui's updater needs to know about triib; docs/RELEASING.md says how releases are signed.

use scramble_ui::update::{App, Kind, MacFormat, Restart, Updater};

/// The public half of the key `UPDATE_SIGNING_KEY` signs each release's update.json with, in hex.
pub const KEY: &str = "9f1a06f8b6417677cf15ffa4ef4722cc86b41e682e0147aa86435701805c5167";

pub const APP: App = App {
    name: "triib",
    repo: "scrambletools/triib",
    version: env!("CARGO_PKG_VERSION"),
    // The App Store updates the triib it sells.
    production: triib_store::paths::PRODUCTION && !triib_store::paths::APP_STORE,
    key: KEY,
    mac: MacFormat::Package,
    installs: &[
        Kind::WindowsMsi,
        Kind::WindowsZip,
        Kind::MacPackage,
        Kind::Deb,
        Kind::Rpm,
        Kind::Pacman,
    ],
    arch: Some(ARCH),
};

/// How an Arch install that can't update itself does: by building the PKGBUILD from the latest release.
const ARCH: &str = "mkdir -p triib && cd triib && curl -fL -O https://github.com/scrambletools/triib/releases/latest/download/PKGBUILD -O https://github.com/scrambletools/triib/releases/latest/download/triib.install && makepkg -si";

/// The Updates row, set up for triib.
pub fn updater() -> Updater {
    let mut updater = Updater::new(APP);
    updater.set_restart(restart());
    note(&mut updater);
    updater
}

/// Says under an available update, in the language in use, what else it restarts.
pub fn note(updater: &mut Updater) {
    updater.set_note(cfg!(target_os = "linux").then(|| crate::fl!("update-restarts-entities")));
}

/// Restarts the entities' daemon after a Linux package updates it.
fn restart() -> Restart {
    Restart {
        relaunch: None,
        after_install: cfg!(target_os = "linux").then(|| {
            [
                "systemctl",
                "--user",
                "try-restart",
                "avb-endpointd@*.service",
            ]
            .map(str::to_owned)
            .to_vec()
        }),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn key_is_an_ed25519_public_key() {
        assert_eq!(KEY.len(), 64);
        assert!(KEY.bytes().all(|byte| byte.is_ascii_hexdigit()));
    }

    #[test]
    fn arch_steps_fetch_the_release_files() {
        for file in ["PKGBUILD", "triib.install"] {
            assert!(ARCH.contains(&format!("/releases/latest/download/{file}")));
        }
        assert!(ARCH.ends_with("makepkg -si"));
    }
}
