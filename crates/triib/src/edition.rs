//! Which triib this is, and the name its files go by.

use scramble_system::App;

/// Set by release builds. Every other build is a development build, which
/// keeps its own settings and cache so it never disturbs the installed copy.
pub const PRODUCTION: bool = option_env!("TRIIB_PRODUCTION").is_some();

/// The Mac App Store's triib, which macOS keeps in its sandbox, with files
/// of its own and no others but those the person chooses. It reaches the
/// network through an Ethernet channel rather than the capture devices, so
/// it has ATDECC but no gPTP, nor the Mac's own AVB entity, which hears
/// nothing while the channel is open. Left out too are the video preview,
/// which captures frames, listening, and triib's own updates. Built on
/// another system it is only for drawing that edition's pictures.
pub const APP_STORE: bool = cfg!(feature = "app-store");

pub const APP: App = App::new("triib", PRODUCTION);
