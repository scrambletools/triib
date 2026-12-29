//! The folders the App Store's triib may use: macOS keeps it in a sandbox,
//! where a folder the person chose in Settings is triib's only until it
//! quits. A security-scoped bookmark of each, kept with triib's state,
//! opens it again at the next start.
#![allow(unsafe_code)]

use std::path::{Path, PathBuf};

use objc2::rc::Retained;
use objc2::runtime::Bool;
use objc2_foundation::{
    NSData, NSString, NSURL, NSURLBookmarkCreationOptions, NSURLBookmarkResolutionOptions,
};

/// Where the bookmarks are, one file for each folder Settings choose.
fn bookmarks() -> Option<PathBuf> {
    triib_store::paths::state_dir().map(|dir| dir.join("folders"))
}

/// Keeps `folder`, just chosen in a dialog, triib's for later starts, under
/// the setting's `name`, in place of the one before.
pub fn keep(name: &str, folder: &Path) {
    let url = NSURL::fileURLWithPath(&NSString::from_str(&folder.to_string_lossy()));
    if let Err(error) = write(name, &url) {
        eprintln!(
            "triib: {} opens only until triib quits: {error}",
            folder.display()
        );
    }
}

fn write(name: &str, url: &NSURL) -> Result<(), String> {
    let data = url
        .bookmarkDataWithOptions_includingResourceValuesForKeys_relativeToURL_error(
            NSURLBookmarkCreationOptions::WithSecurityScope,
            None,
            None,
        )
        .map_err(|error| error.localizedDescription().to_string())?;
    let dir = bookmarks().ok_or("no folder for triib's state")?;
    std::fs::create_dir_all(&dir)
        .and_then(|()| std::fs::write(dir.join(name), data.to_vec()))
        .map_err(|error| error.to_string())
}

/// Opens the folders kept, for as long as triib runs; call it as triib
/// starts, before anything is saved to one.
pub fn restore() {
    let Some(files) = bookmarks().and_then(|dir| std::fs::read_dir(dir).ok()) else {
        return;
    };
    for file in files.filter_map(Result::ok) {
        let name = file.file_name().to_string_lossy().into_owned();
        let Ok(data) = std::fs::read(file.path()) else {
            continue;
        };
        if let Err(error) = open(&name, &data) {
            eprintln!("triib: could not open the folder kept as {name}: {error}");
        }
    }
}

fn open(name: &str, data: &[u8]) -> Result<(), String> {
    let mut stale = Bool::NO;
    // SAFETY: `stale` outlives the call, which writes to it.
    let url: Retained<NSURL> = unsafe {
        NSURL::URLByResolvingBookmarkData_options_relativeToURL_bookmarkDataIsStale_error(
            &NSData::with_bytes(data),
            NSURLBookmarkResolutionOptions::WithSecurityScope,
            None,
            &mut stale,
        )
    }
    .map_err(|error| error.localizedDescription().to_string())?;
    // SAFETY: the URL came from a security-scoped bookmark. triib uses the
    // folder until it quits, so it never stops.
    if !unsafe { url.startAccessingSecurityScopedResource() } {
        return Err("macOS did not allow it".to_owned());
    }
    if stale.as_bool() {
        write(name, &url)?;
    }
    Ok(())
}
