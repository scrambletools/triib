//! The system's own Bonjour, which an iPhone allows without Apple's multicast entitlement.
#![allow(unsafe_code)]

use std::collections::BTreeMap;
use std::ffi::{CStr, CString, c_char, c_void};
use std::io;
use std::ptr::null_mut;
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering};
use std::time::Duration;

use super::{Found, listed};

const KIND: &CStr = c"_triib._tcp";
const ADD: u32 = 2;
const REFUSED: i32 = -65570;
const LOOK: i32 = 300;
const AGAIN: Duration = Duration::from_secs(2);

type Ref = *mut c_void;
type OnBrowse =
    extern "C" fn(Ref, u32, u32, i32, *const c_char, *const c_char, *const c_char, *mut c_void);
type OnResolve = extern "C" fn(
    Ref,
    u32,
    u32,
    i32,
    *const c_char,
    *const c_char,
    u16,
    u16,
    *const u8,
    *mut c_void,
);
type OnRegister =
    extern "C" fn(Ref, u32, i32, *const c_char, *const c_char, *const c_char, *mut c_void);

unsafe extern "C" {
    fn DNSServiceBrowse(
        service: *mut Ref,
        flags: u32,
        interface: u32,
        kind: *const c_char,
        domain: *const c_char,
        on_reply: OnBrowse,
        context: *mut c_void,
    ) -> i32;
    fn DNSServiceResolve(
        service: *mut Ref,
        flags: u32,
        interface: u32,
        name: *const c_char,
        kind: *const c_char,
        domain: *const c_char,
        on_reply: OnResolve,
        context: *mut c_void,
    ) -> i32;
    fn DNSServiceRegister(
        service: *mut Ref,
        flags: u32,
        interface: u32,
        name: *const c_char,
        kind: *const c_char,
        domain: *const c_char,
        host: *const c_char,
        port: u16,
        about_length: u16,
        about: *const c_void,
        on_reply: OnRegister,
        context: *mut c_void,
    ) -> i32;
    fn DNSServiceRefSockFD(service: Ref) -> i32;
    fn DNSServiceProcessResult(service: Ref) -> i32;
    fn DNSServiceRefDeallocate(service: Ref);
}

struct Service(Ref);

// SAFETY: a reference may move between threads as long as one uses it at a time.
unsafe impl Send for Service {}

impl Service {
    fn made(make: impl FnOnce(*mut Ref) -> i32) -> Result<Self, i32> {
        let mut service = null_mut();
        match make(&mut service) {
            0 => Ok(Self(service)),
            error => Err(error),
        }
    }

    fn socket(&self) -> libc::pollfd {
        libc::pollfd {
            // SAFETY: the reference is live until dropped.
            fd: unsafe { DNSServiceRefSockFD(self.0) },
            events: libc::POLLIN,
            revents: 0,
        }
    }

    fn process(&self) -> i32 {
        // SAFETY: as above.
        unsafe { DNSServiceProcessResult(self.0) }
    }
}

impl Drop for Service {
    fn drop(&mut self) {
        // SAFETY: nothing uses the reference after this.
        unsafe { DNSServiceRefDeallocate(self.0) };
    }
}

fn wait(sockets: &mut [libc::pollfd]) {
    // SAFETY: the pointer and length are of one slice.
    unsafe { libc::poll(sockets.as_mut_ptr(), sockets.len() as libc::nfds_t, LOOK) };
}

fn text(pointer: *const c_char) -> CString {
    if pointer.is_null() {
        return CString::default();
    }
    // SAFETY: the system passes strings that end in a zero.
    unsafe { CStr::from_ptr(pointer) }.to_owned()
}

fn told(error: i32) -> io::Error {
    io::Error::other(format!("Bonjour error {error}"))
}

pub struct Announcement(Arc<AtomicBool>);

extern "C" fn registered(
    _: Ref,
    _: u32,
    error: i32,
    _: *const c_char,
    _: *const c_char,
    _: *const c_char,
    context: *mut c_void,
) {
    if error != 0 {
        // SAFETY: the context is the thread's own flag, which outlives the call.
        unsafe { *context.cast::<bool>() = true };
    }
}

impl Announcement {
    pub(super) fn new(instance: &str, name: &str, id: &str, port: u16) -> io::Result<Self> {
        let instance = CString::new(instance)?;
        let mut about = Vec::new();
        for entry in [format!("id={id}"), format!("name={name}")] {
            let length = u8::try_from(entry.len()).map_err(io::Error::other)?;
            about.push(length);
            about.extend(entry.into_bytes());
        }
        let stopped = Arc::new(AtomicBool::new(false));
        let stop = Arc::clone(&stopped);
        std::thread::Builder::new()
            .name("announcement".into())
            .spawn(move || {
                while !stop.load(Ordering::Relaxed) {
                    let mut failed = false;
                    let context = (&raw mut failed).cast();
                    let service = Service::made(|service| {
                        // SAFETY: every pointer lives through the call, and the context as long as the service.
                        unsafe {
                            DNSServiceRegister(
                                service,
                                0,
                                0,
                                instance.as_ptr(),
                                KIND.as_ptr(),
                                std::ptr::null(),
                                std::ptr::null(),
                                port.to_be(),
                                about.len() as u16,
                                about.as_ptr().cast(),
                                registered,
                                context,
                            )
                        }
                    });
                    if let Ok(service) = service {
                        while !stop.load(Ordering::Relaxed) {
                            let mut sockets = [service.socket()];
                            wait(&mut sockets);
                            // SAFETY: only this thread's callbacks write it.
                            let failed = unsafe { context.cast::<bool>().read_volatile() };
                            if failed || (sockets[0].revents != 0 && service.process() != 0) {
                                break;
                            }
                        }
                    }
                    if !stop.load(Ordering::Relaxed) {
                        std::thread::sleep(AGAIN);
                    }
                }
            })?;
        Ok(Self(stopped))
    }
}

impl Drop for Announcement {
    fn drop(&mut self) {
        self.0.store(true, Ordering::Relaxed);
    }
}

type Place = (CString, u32);

#[derive(Default)]
struct Seen {
    came: Vec<(Place, CString)>,
    went: Vec<Place>,
    error: i32,
}

extern "C" fn browsed(
    _: Ref,
    flags: u32,
    interface: u32,
    error: i32,
    name: *const c_char,
    _: *const c_char,
    domain: *const c_char,
    context: *mut c_void,
) {
    // SAFETY: the context is the `Seen` of the thread that is processing.
    let seen = unsafe { &mut *context.cast::<Seen>() };
    if error != 0 {
        seen.error = error;
        return;
    }
    let place = (text(name), interface);
    if flags & ADD != 0 {
        seen.came.push((place, text(domain)));
    } else {
        seen.went.push(place);
    }
}

extern "C" fn resolved(
    _: Ref,
    _: u32,
    _: u32,
    error: i32,
    _: *const c_char,
    host: *const c_char,
    port: u16,
    length: u16,
    about: *const u8,
    context: *mut c_void,
) {
    if error != 0 || about.is_null() {
        return;
    }
    // SAFETY: the system passes the record with its length, and the context is this resolution's own.
    let (mut about, to) = unsafe {
        (
            std::slice::from_raw_parts(about, length.into()),
            &mut *context.cast::<Option<Found>>(),
        )
    };
    let mut found = Found {
        id: String::new(),
        name: String::new(),
        host: text(host).to_string_lossy().into_owned(),
        port: u16::from_be(port),
        addresses: Vec::new(),
    };
    while let Some((&length, rest)) = about.split_first() {
        let Some((entry, rest)) = rest.split_at_checked(length.into()) else {
            break;
        };
        let entry = String::from_utf8_lossy(entry);
        match entry.split_once('=') {
            Some(("id", id)) => found.id = id.to_owned(),
            Some(("name", name)) => found.name = name.to_owned(),
            _ => {}
        }
        about = rest;
    }
    *to = Some(found);
}

struct Resolving {
    service: Service,
    found: Box<Option<Found>>,
}

impl Resolving {
    fn start(place: &Place, domain: &CStr) -> Option<Self> {
        let mut found = Box::new(None);
        let context = (&raw mut *found).cast();
        let service = Service::made(|service| {
            // SAFETY: the box stays where it is as long as the service.
            unsafe {
                DNSServiceResolve(
                    service,
                    0,
                    place.1,
                    place.0.as_ptr(),
                    KIND.as_ptr(),
                    domain.as_ptr(),
                    resolved,
                    context,
                )
            }
        });
        Some(Self {
            service: service.ok()?,
            found,
        })
    }
}

pub struct Browser(Arc<AtomicBool>);

impl Browser {
    pub(super) fn new(on_change: impl Fn(Option<Vec<Found>>) + Send + 'static) -> io::Result<Self> {
        let stopped = Arc::new(AtomicBool::new(false));
        let stop = Arc::clone(&stopped);
        std::thread::Builder::new()
            .name("discovery".into())
            .spawn(move || {
                while !stop.load(Ordering::Relaxed) {
                    let error = look(&stop, &on_change);
                    if stop.load(Ordering::Relaxed) {
                        return;
                    }
                    on_change((error != REFUSED).then(Vec::new));
                    std::thread::sleep(AGAIN);
                }
            })
            .map_err(|error| told(error.raw_os_error().unwrap_or_default()))?;
        Ok(Self(stopped))
    }
}

/// Browses until stopped, or until the system ends it, as it does while an app is in the background.
fn look(stop: &AtomicBool, on_change: &dyn Fn(Option<Vec<Found>>)) -> i32 {
    let seen: *mut Seen = Box::into_raw(Box::default());
    let error = look_with(seen, stop, on_change);
    // SAFETY: the service that wrote to it is gone.
    drop(unsafe { Box::from_raw(seen) });
    error
}

fn look_with(seen: *mut Seen, stop: &AtomicBool, on_change: &dyn Fn(Option<Vec<Found>>)) -> i32 {
    let browsing = Service::made(|service| {
        // SAFETY: the caller frees `seen` after the service.
        unsafe {
            DNSServiceBrowse(
                service,
                0,
                0,
                KIND.as_ptr(),
                std::ptr::null(),
                browsed,
                seen.cast(),
            )
        }
    });
    let browsing = match browsing {
        Ok(browsing) => browsing,
        Err(error) => return error,
    };
    let mut all: BTreeMap<Place, Resolving> = BTreeMap::new();
    let mut last = Vec::new();
    while !stop.load(Ordering::Relaxed) {
        let mut sockets = vec![browsing.socket()];
        sockets.extend(all.values().map(|resolving| resolving.service.socket()));
        wait(&mut sockets);
        for (socket, resolving) in sockets[1..].iter().zip(all.values()) {
            if socket.revents != 0 {
                let error = resolving.service.process();
                if error != 0 {
                    return error;
                }
            }
        }
        if sockets[0].revents != 0 {
            let error = browsing.process();
            // SAFETY: only `process` above writes it, on this thread.
            let news = unsafe { std::mem::take(&mut *seen) };
            if error != 0 || news.error != 0 {
                return if news.error != 0 { news.error } else { error };
            }
            for place in news.went {
                all.remove(&place);
            }
            for (place, domain) in news.came {
                if let Some(resolving) = Resolving::start(&place, &domain) {
                    all.insert(place, resolving);
                }
            }
        }
        let now = listed(
            all.values()
                .filter_map(|resolving| (*resolving.found).as_ref()),
        );
        if now != last {
            on_change(Some(now.clone()));
            last = now;
        }
    }
    0
}

impl Drop for Browser {
    fn drop(&mut self) {
        self.0.store(true, Ordering::Relaxed);
    }
}
