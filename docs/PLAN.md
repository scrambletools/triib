# triib: design and plan

triib is a lightweight ATDECC (IEEE 1722.1-2021) controller with first class
Milan 1.3 and AVB Lite support, for Linux, Windows and macOS, in the spirit
of Hive. It discovers entities, shows and edits their entity model, connects
streams, manages media clocks and diagnoses problems. On a Linux computer
with a hardware timestamping Ethernet interface it also runs entities of
its own, routed to the computer's audio, which appear in the connection
matrix like any other entity; on a Mac it shows the Mac's own AVB entity
as a host entity. Written in Rust with iced, sharing
prev's look, widgets and window layout through scramble-ui.

## Status

- Done: the controller on Linux, macOS and Windows (P0, P1, P2), in 38
  languages (P1.1), and host talkers and listeners on
  Linux, on AVB and AVB Lite networks (P3). Released as 0.9.0 on
  2026-10-10, with packages for Linux on x86_64, ARM64 and RISC-V,
  Windows on x64 and ARM64, the programs and installer signed, and macOS
  on Apple Silicon; the website is triib.run.
- Done for 1.0.0: AVB Wireless (P3.1); host entities with
  several streams, each with its own virtual audio device (P4); AI
  agents through `triib --mcp`; and on a Mac, the Mac's own entity
  through the AudioVideoBridging framework.
- Done for 1.1.0: on a Mac, the Mac's own AVB
  entity as a host entity, its configurations picked, and Listen,
  which plays what it receives or what apps send through it, routed by
  hand or through `triib --mcp`; the inspector's Streams tab, with a
  peak meter on each stream this computer carries, measured by
  `triib-endpointd` or, on a Mac, by `triib --meters`; host entities
  with media clock streams and any input as their clock source, set up
  by installing alone, the daemon starting ptp4l, reporting themselves
  out of sync more than a millisecond off the grandmaster, taking the
  Basic Audio profile's 2 and 8 channels on every stream, and sending
  each output in the SR class its format calls for; the inspector
  titled by its entity, short values beside their labels, one margin
  for every view, and on macOS the toolbar's color behind the
  transparent title bar; the macOS app and installer signed with
  Scramble Tools' Developer ID and notarized, and the installers saying
  when this computer cannot be an AVB endpoint.
- Next: P4's rest, whether macOS can run talkers and listeners of its
  own. Windows will not: on the I210 card too, it stamps no gPTP frame
  sent from user space (P4).
- Waiting on others: the atlantic driver's time stamps, native
  speakers' review of the translations, and Apple moving the developer
  account to the organization, for Developer ID signing and notarization
  of the macOS app, which the next release waits on.

## Guiding priorities

1. Correct on the wire: every frame we send is checked against 1722.1-2021,
   Milan 1.3 and the AVB Lite profile, and every frame we parse is tested
   against captures from real devices.
2. Small footprint: few dependencies, no async runtime, idle CPU near zero.
3. One portable core: protocol logic is plain Rust shared by every platform;
   platform code is confined to a thin layer.
4. Features follow capabilities, not operating systems: a feature is
   available wherever a backend can provide what it needs, and the
   architecture must never rule a platform out of one.

Hive is the reference for controller features; prev for look, layout and
code style; L-Acoustics avdecc is reference and test oracle, not a
dependency.

## Decisions

| Area | Decision |
|---|---|
| Language | Rust stable, edition 2024, same toolchain floor as prev (1.95) |
| GUI | iced 0.14, with scramble-ui's vendored patches, as prev, until scramble-ui needs none (see scramble-ui's README) |
| Design | Material 3 Expressive, with Omarchy's or the system's accent, from `scramble-ui`, the crate prev and triib share |
| License | GPL-3.0-or-later, and a commercial license (see Licensing) |
| Devices | Milan entities first class; plain 1722.1 entities get what they offer |
| Virtual endpoints | ATDECC entities running on the local host, each with any number of stream inputs and outputs, audio or CRF; 1.0's talkers and listeners, entities of one stream, folded into them |
| Controller entity | triib advertises itself as a controller (valid time 62 s, entity model ID `0x8c1f6436c0000001` under the Scramble Tools MA-S `8C-1F-64-36-C`), answers CONTROLLER_AVAILABLE, and registers for unsolicited notifications from each entity it reads |
| ATDECC | Our own Rust stack, controller and entity roles, in the reusable `atdecc` crate, see below |
| PTP | gptpd on Linux, our own 802.1AS daemon from the gptp repository, one per interface and shared with plaa, in gPTP or the AVB Lite PTP profile; it never moves the PHC, and gives the grandmaster's time as a mapping the media clock reads. Elsewhere only where P4 shows a platform needs it |
| SRP | Our own MRP, MSRP and MVRP in the reusable `avb-mrp` crate; MAAP and AVB Lite's CVU SRP framing in `atdecc`, its attribute lists in `avb-mrp` |
| Concurrency | No tokio. Network thread per interface with a poll loop and timers; real time threads for streaming and audio; `std::sync::mpsc` into an iced subscription (prev's `External` + `post()` pattern) |
| Processes | GUI process (controller) and `avb-endpointd`, the person's `avb-endpointd@<interface>` unit from the avb crates, shared with plaa, for the host entities, so they run with or without triib open; on a Mac, `triib --monitor` for Listen, so a Core Audio call that hangs leaves the app alone |
| Platform layer | `avb-net`: raw Ethernet frames, interfaces and hardware timestamps per operating system, the only platform code the protocol crates use. Audio (cpal) and the media clock live in `avb-stream` |
| Settings, cache, presets | TOML settings through `triib-store`; the entity model cache keeps raw descriptor bytes, decoded by `atdecc` on load, so the protocol crates need no serde; TOML presets in the data folder |
| Interface text | Fluent files under `i18n/`, 38 languages, as prev |
| Packages | .deb, .rpm, AUR, tarball, macOS .pkg, Windows .msi and .zip. No Flatpak or AppImage: raw sockets cannot be granted to either |

## Our own ATDECC stack

L-Acoustics avdecc, which Hive uses, would bring years of field quirks, but
it would gate triib's core: host entities, AVB Lite's CVU SRP
and status query, and vendor extensions would mean patching or forking a
C++17 library behind FFI, under the LGPL. Its focus is the controller, so a
Milan talker or listener (AEM responder, listener binding, MVU) would be
our code anyway. Quirks are met instead with captures from every device on
the bench, Hive beside triib as an oracle, and fuzzing the codecs.

## Reusable protocol crates

The protocol implementations are crates of their own, meant for other
applications with very different constraints (a blocking CLI, an async
daemon, a GUI, firmware on a microcontroller), not only for triib:

- **`atdecc`**: IEEE 1722.1-2021 with Milan 1.3, MAAP and the AVB Lite
  vendor unique messages: frame codecs, controller state machines
  (discovery, AECP command tracking, enumeration, ACMP, unsolicited
  notifications) and entity state machines (AEM responder, Milan listener
  binding, ACMP talker), and the entity model as data.
- **`avb-mrp`**: IEEE 802.1Q MRP (applicant, registrar, LeaveAll, periodic
  timers), MSRP and MVRP. MSRP attribute lists are also usable outside
  MRPDUs, for AVB Lite's CVU SRP.
- **`avb-net`**: raw Ethernet per operating system: interfaces, frames,
  multicast membership, hardware timestamps, link settings. The only crate
  with unsafe code, and the only dependency of the two above.
- Perhaps later, on the same rules: `avb-ptp` (gPTP, the AVB Lite PTP
  profile and its fallback detection), and an AVTP streaming crate.

Rules for these crates:

1. **Sans-I/O core.** No sockets, threads, clock or runtime in the protocol
   code. The caller feeds received frames and the current time
   (`handle_frame(now, bytes)`, `handle_timeout(now)`) and drains frames
   to send, events and the next deadline (`poll_transmit`, `poll_event`,
   `poll_timeout`). Commands return an ID and complete as an event. This
   fits a blocking loop, tokio, embassy or a firmware main loop alike.
2. **`no_std`.** Codecs need neither std nor alloc: fixed-size PDUs decode
   into plain values, variable ones as views over the received bytes, and
   both encode into the caller's buffer. Reserved values are kept, so a
   frame decodes and encodes back unchanged. State machines need `alloc`
   only. The `std` feature (default) adds the `avb-net` transports and a
   small blocking driver for simple apps.
3. **No dependencies beyond `avb-net`**, and `avb-net` only depends on
   what its platform needs (`libc` on Linux and macOS, `pcap` on Windows).
   No serde, no logging framework, no async runtime.
4. **Never panic on input.** Malformed frames are errors, fuzzed in CI.
5. **No knowledge of each other.** Glue between protocols, such as CVU SRP
   (`atdecc` framing around `avb-mrp` attribute lists) or MSRP state in a
   Milan stream input's flags, lives in the application.
6. **Enforced in CI**: each crate tested on its own, and built with
   `--no-default-features` for `riscv32imac-unknown-none-elf` (the ESP32-C6).
7. **Published** to crates.io under these names once the API settles, with
   their own semver.

On 2026-10-19, once plaa needed them for its own talker entity, they moved
with their history to [scrambletools/avb](https://github.com/scrambletools/avb),
with `triib-stream` as `avb-stream`. On 2026-10-23 they were published on
crates.io, where triib takes them from.

## Workspace layout

```
crates/
  triib-store     settings and cache files
  triib-cli       headless controller
  triib           the iced app, including the entity store the GUI draws
```

## Platform layer

| Capability | Linux | macOS | Windows |
|---|---|---|---|
| Controller frames (`0x22F0`) and listening to gPTP | `AF_PACKET`, bound to every protocol with a BPF filter, so it hears other programs' frames | BPF, one device per socket | Npcap |
| Hardware timestamps, PTP | gptpd on the PHC (`/dev/ptpN`), which it never moves | The system's own gPTP; open (P4) | None for frames sent from user space, so no host entities (P4) |
| Paced transmit | User space pacing on gPTP time, from gptpd's mapping | Open (P4) | None needed: no host entities |
| Audio | cpal (PipeWire, ALSA, JACK) | cpal (Core Audio) | cpal (WASAPI) |
| What an interface can do | `ETHTOOL_GET_TS_INFO`, the PHC index, link speed | `getifaddrs`, `SIOCGIFMEDIA` | `GetAdaptersAddresses` |

`avb_net::check_access` says whether raw Ethernet is ready and, when not,
why: no `CAP_NET_RAW`, no access to `/dev/bpf*`, or Npcap missing or for
administrators only. The app shows the fix. Host entities are
offered per interface where it reports a PTP hardware clock and a wired
link.

On Linux the app, `triib-cli` and `avb-endpointd` hold no capability:
`triib-netraw`, for the first two, and `avb-netraw`, for the daemon,
which the packages grant `CAP_NET_RAW`, open their raw sockets and pass
them over (`avb_net::broker`), as plaa's helper does for it. A program holding a capability is one other programs
may not look into, so the desktop portal would refuse it dialogs, which
triib once worked around by asking from a copy of itself without one.
gptpd's time file and status socket are readable by everyone. gptpd runs
under its own unit, which its package's polkit rule lets the person at
the computer start and stop, as the daemon does, and triib's link units
run as root under a polkit rule of triib's.

## PTP

On Linux, gptpd runs gPTP on the interface, `gptpd@<interface>`, one for
every program there, plaa too. It never steps or slews the PHC, which
stamps the Pdelay exchanges the neighbor measures the link with, and
writes the grandmaster's time against the PHC and CLOCK_MONOTONIC to
`/run/gptpd/<interface>.time`, which the media clock reads.
`avb-endpointd` takes each entity's GET_AVB_INFO, GET_AS_PATH and
counters from its status socket, `/run/gptpd/<interface>.sock`, starts
its unit where none answers, and says when gptpd is not installed or will
not start beside a ptp4l run by hand. gptpd is grandmaster capable, with
priority1 248 unless `/etc/gptpd/<interface>.conf` sets 255 (never) or
246 (preferred). triib's own systemd units:

- `avb-link@<interface>` keeps Energy-Efficient Ethernet and PAUSE off
  the link, as AVB Lite asks, and sends every frame on the card's first
  transmit queue; the daemon runs it again should they come back.
- `avb-link-reset@<interface>` takes the interface down and up when the
  daemon sees received PTP frames keep the driver's time stamp, as the
  atlantic driver leaves them after the link renegotiates.

gptpd decides the fallback to the AVB Lite PTP profile (end to end, L2,
domain 0, delay requests multicast) by the profile's 2.2 to 2.5, and the
entities follow it into CVU SRP and back as the link comes up again. Its
own Pdelay_Req carry the Endpoint Declaration TLV, and it applies the
grandmaster's link speed from its Grandmaster Link TLV.

This computer's card is a TP-Link TX401 (Marvell AQtion AQC107, Linux
`atlantic`, firmware 3.1.100): hardware time stamps, the PTP v2 L2 event
filter, two-step, PHC `ptp0`. Its driver mishandles received time stamps:
it leaves them on multicast PTP frames after a renegotiation, which the
daemon works around, and cuts 12 octets from unicast PTP frames, so delay
requests stay multicast. Both are reported to the driver's maintainer. Its
PHC now and then reads 2^32 ns off, a torn read, or about 167 us off for a
tenth of a second, so the media clock takes the median of a burst of
readings and follows a jump only once three measurements in a row show it.
Intel's i210, i225 and i226 are the known choices with launch time.

## Virtual endpoints: host entities

- Added and removed in the Entities view, on interfaces with a PTP
  hardware clock and a wired link; the inspector adds each one's streams
  and picks their audio, channels and format. They show as this
  computer's in the list, the matrix and the network view, and presets
  keep them.
- Each is a Milan entity with an entity ID from the interface's address
  and an instance number, advertised on the wire, so Hive and other
  controllers see and bind them too: any number of streams each way, of
  AAF or AM824 at 48, 96 or 192 kHz, 8 channels unless another count is
  picked, or of CRF.
- 1.0's talkers and listeners, entities of one stream each, are folded
  into the entities of any streams: one of one stream does what they
  did, and two kinds of entity doing the same were confusing. Their
  `entities.toml` entries and presets read as entities of their one
  stream, named as the entity is. The app calls them entities, as AEM
  does.
- `avb-endpointd` runs them from `<interface>.toml` in
  `~/.config/avb-endpointd`, which the app writes and the daemon reads
  again when it changes, keeping the names, formats and bindings
  controllers give. Until 1.3.0 triib's own `triib-endpointd` ran them.
- Audio to and from any cpal device, a test tone or nothing. The device's
  clock is not the network's, so the resampler follows its drift, and the
  listener plays each sample at its presentation time, or a fixed delay
  after it where the device cannot keep up.
- Streams are paced in user space on the PHC's time, the threads under
  RealtimeKit's real-time scheduling.
- On an AVB network they reserve through MSRP and MVRP; on AVB Lite they
  declare with CVU SRP and send unicast to each listener, to a fan-out
  that is configurable, multicast beyond it only where allowed.

## AVB Lite

Per the AVB Lite profile in avbcommunity/profiles:

- As a controller, triib asks each entity GET_LITE_STATUS and hears CVU SRP
  declarations, and shows how each interface runs: mode, why it fell back,
  PTP profile and domain, offset, media VLAN, unicast fan-out, link, and
  what its streams take of the link. Alarms for an offset past 50 us and
  egress past 75% show in Diagnostics and on the status bar. Where entities
  run AVB Lite and no AVB bridge is heard, the network view draws the PTP
  tree, each device in sync or not.
- Its own endpoints do all of the profile's endpoint side: the fallback and
  beacon, the Endpoint Declaration TLV, CVU SRP, admission against their
  link, escalation to multicast only where allowed (SET_LITE_CONFIG, or
  `entities.toml`), the media VLAN, the link-speed correction, and
  GET_LITE_STATUS answers.
- The profile's informative 2.5 gives the start-up sequences that triib's
  fallback follows.

## Licensing

triib is GPL-3.0-or-later from the first version after 1.8.0, and also
offered under a paid commercial license (`COMMERCIAL.md`). Things to keep
both possible:

- **Shared code**, scramble-ui and the AVB crates, stays MIT OR Apache-2.0.
- **Contributions** from others go in once they accept `CLA.md`.
- **Dependencies** are permissive (MIT, Apache, BSD, 0BSD); MPL-2.0 is fine
  as file level copyleft used unmodified. triib's `deny.toml` allows only
  those.
- **System libraries** loaded dynamically: libasound and JACK (LGPL) through
  cpal stay dynamically linked; libpcap is BSD.
- **Npcap** (Windows) is proprietary and may not be redistributed without an
  OEM license: users install it themselves, as with Hive and Wireshark.
- **Avoid**: GPL or AGPL crates, which would end the commercial offer, and
  statically linked LGPL.
- **Reference code**: la_avdecc (LGPL-3.0) and Hive (GPL) are for
  behavior, never copied; the IEEE and Avnu specifications are the source
  for implementation. Do not paste standard text into code or docs beyond
  field names and short citations.
- **Fonts**: Roboto Flex (OFL-1.1) and Material Symbols (Apache-2.0) ship
  with their license files; the vendored iced crates carry iced's MIT
  notice.
- **Trademarks**: "Milan" and "AVB" belong to Avnu Alliance. Say "Milan
  compatible", never "certified", unless certified.

## Window layout

- **Toolbar**: interface picker with link and timestamping capability,
  and a filter of virtual, wireless and PTP-less interfaces, the views
  (Connections, Network, Entities), asking every entity to announce
  itself, search, presets, log, inspector and settings. Tools that do
  not fit move into a "More" menu, as in prev. On macOS its color runs
  up behind the system's title bar, which is transparent.
- **Content**: the active view, Connections by default. Each view selects
  entities its own way (the matrix's headings, the entity table, the
  network's cards); there is no entity sidebar.
- **Right inspector**: the selected entity, titled by its name, in tabs
  (Entity, Streams, Controls, Diagnostics, Descriptors), a short value
  beside its label and a longer one under it; for host
  entities also their audio and stream state, and for the Mac's own its
  audio device and Listen.
- **Log**: a panel under the view, resized from its top edge.
- **Status bar**: the interface and its state, AVB Lite alarms, the entity
  count and the controller's entity ID.
- **Narrow windows**, down to a phone's width: the toolbar keeps the
  interface picker and the inspector button with the rest under "More",
  the inspector takes the view's place until closed, tables scroll
  sideways, and the network view shows its map or its panel.

## Use cases

### P0: controller daily driver (done)

Interfaces and live discovery; the entity list with columns picked,
moved, resized and kept; the connection matrix; identify; the inspector's
tabs; names, stream formats, sampling rates and clock sources edited;
unsolicited notifications; the entity model cache, so a known model is
read again only where entities differ.

### P1: Hive parity and AVB Lite control (done)

The media clock in the entity list; channel mappings and controls in the
inspector; diagnostics from each entity's counters and each bound input's
reservation; the network view with the gPTP tree, audio and CRF streams on
wires of their own; the log of every ATDECC frame with the rule breakers
marked; AVB Lite status and alarms; presets; and `triib-cli` doing the
same from scripts.

### P1.1: every language prev speaks (done)

triib's text in prev's 38 languages, as Fluent files, following the system
or picked in Settings, right to left languages mirrored; the terms follow
`docs/GLOSSARY.md`, with each language's choices in `docs/glossary/`.

- To do: review by native speakers.

### P2: macOS and Windows, everything but virtual endpoints (done)

The controller through BPF on macOS and Npcap on Windows, everything of P0
and P1 on both, and packages with what each system needs set up. The Mac's
own AVB entity could not be read from the same Mac, which triib said;
since 1.0.0 triib reaches it through the AudioVideoBridging framework.

- To do: try the macOS package's install on a Mac (it needs an
  administrator's password); its contents, scripts and app are checked.

### P3: virtual endpoints on Linux (done)

`triib-endpointd` with MSRP, MVRP, MAAP and CVU SRP, gPTP and the AVB Lite
PTP profile from gptpd, which took over from ptp4l's two profiles the
daemon switched, AAF and AM824 talkers and listeners routed to the
computer's audio, shown in the matrix and inspector, kept in presets.
Checked against Milan endpoints, macOS's AVB listener, and an AVB Lite ESP
endpoint through a non-AVB switch.

- To do:
  - The atlantic driver's time stamps, reported to its maintainer and
    netdev: answer the thread, and drop the workaround once a fix is in
    the kernels triib's users run.
  - Sinc resampling (`rubato`) if cubic ever falls short.

### P3.1: AVB Wireless (done)

The AVB Wireless profile (avbcommunity/profiles, `avb_wireless.md`)
extends AVB and AVB Lite over one 802.11 hop: an access point that is a
bridge on its wired port, and Wi-Fi stations as talkers and listeners,
timed by 802.1AS over FTM or, in the interim, by the grandmaster's time
in the access point's beacons, and streamed unicast on the air.

- **The profile** (1.1-draft): done. Two time modes that never combine,
  Mode A, 802.1AS over FTM or TM, preferred, and Mode B, the beacon
  carrier with FTM for link delay only, where a platform cannot run
  Mode A, with what the ESP's work measured; the beacon time element identified
  by the full MA-S and sub-ID `0x006`; and a first-pass discovery and
  status query, GET_WIRELESS_STATUS under sub-protocol `0x005`, answered
  per wireless interface by stations and by access points that run an
  ATDECC entity. It reports the role, PHY, link, time mode and how well
  it holds, the access point a station follows (BSSID and gPTP port
  identity), and on an access point its stream translation counters,
  the listeners it cannot serve and its stations, with an unsolicited
  response on change. Admission toward the hop counts frames against a
  budget, Class B the hop's own class with formats at 4000 frames a
  second, and Class A only on an access point that delivers 12000;
  SET_WIRELESS_CONFIG only allows Class A or keeps it off.
- **The ESP:** the station answers the status query, flashed and
  checked. The bridge runs no ATDECC entity, as AVB switches mostly do,
  so it does not answer; the profile asks it only of access points that
  run one, and triib places stations from their own reports. To do: the
  beacon element's new identifier in Mode B, which still sends and
  parses the earlier `8C:1F:64` type `0x00` element, and the access
  point keeping the element's grandmaster fields current (§2.4.1).
- **triib, as a controller:** done. atdecc asks each AVB interface once
  an entity is read and the wireless ones every 5 s, and follows
  unsolicited responses. The inspector's Wireless section, an entity
  list column, each station under its access point in the network view
  with its hop dotted and in sync while locked, alarms for a station not
  locked and listeners an access point cannot serve, the log, and
  `triib-cli wireless` and `wireless-config`.
- **Checked** against the ESP station: `triib-cli wireless` reads and
  decodes its answer, which is now a test, and its path places it
  under the bridge as its access point. Its unsolicited responses reach
  triib within about a second of each change as it locks and unlocks in
  Mode B, and a query the Wi-Fi hop loses is asked again.
- Not in P3.1: this computer as a wireless station, which needs its Wi-Fi
  card's own PTP clock and timing support; a later phase.

### P4: virtual endpoints on macOS (next), not Windows, and entities with several streams (done)

- **Windows.** Windows reports no time stamps on the Intel I226-V and the
  Realtek RTL8111 here (`GetInterfaceSupportedTimestampCapabilities`
  answers ERROR_NOT_SUPPORTED), and its API names PTP over UDP only, so
  L2 gPTP would rely on its all-receive and tagged-transmit flags. Npcap
  does not pass on NDIS hardware time stamps yet (its issue 581). Intel's
  I210 driver (e1r 14.1.24.0) keeps the time sync interface Avnu's gPTP
  daemon used: the hidden `TimeSync` setting beside
  `*PtpHardwareTimestamp`, and the private OIDs for the transmit and
  receive stamps and the clock.
- **Windows, as decided:** no `avb-endpointd`, as its hardware support
  is too weak (2026-10-28). On an I210 in a Windows 11 PC, with Intel's
  driver 31.3 (e1r 14.1.28.0) and with Windows' own 12.19.1.32, the
  private OIDs answer once `TimeSync` is on, but no gPTP frame sent from
  user space through Npcap gets a transmit stamp: Windows offers tagged
  transmit only, for sends a protocol driver tags, so gPTP would lack
  its Pdelay_Req and Pdelay_Resp times. The clock the OIDs read is the
  sample of the last cross time stamp, which itself lags a call. Only a
  signed NDIS filter driver tagging gPTP's sends could go further.
- **macOS.** Whether user space can read the system's gPTP time and its
  relation to the card, or get hardware time stamps at all; if not, the
  system's own AVB audio device, controlled by triib like any entity.
- **macOS, as built:** the Mac's own entity, which macOS runs with its
  gPTP, reservations and timing, is a host entity: the computer icon,
  its Core Audio device (whose UID carries the entity ID, as
  `AAA:0xd111e597f5448000:0x0000:0x0000`), and Audio MIDI Setup, which
  alone turns AVB on, as the AudioVideoBridging framework only reports
  it. Its ten configurations, one media clock input and three media
  clock outputs beside 1 to 8 audio streams of 8, 16 or 32 channels, are
  picked with SET_CONFIGURATION, which it refuses while its streams run.
  A talker outside Milan, it keeps a connection until its listener sends
  DISCONNECT_TX; GET_TX_CONNECTION lists them, and the host entities'
  listeners let go of theirs.
- **macOS, Listen:** the Mac's entity's audio played on this computer,
  in a helper (`triib --monitor`) that the app starts again when it ends
  or hangs, as a Core Audio call can block for good when the AVB device
  goes. What it receives is its Core Audio device's input, which takes
  the microphone permission. What apps send to one of its output streams
  comes from a Core Audio process tap (macOS 14.2 and later, with the
  audio recording permission), in a private aggregate device of its own,
  read by an I/O callback, as audio libraries do not list a private
  device. The tap's functions are looked up when used and CoreAudio is
  linked weakly, so triib still starts on older macOS. macOS keeps the
  permissions for a build signed by the same identity, so development
  builds are signed with a local certificate, and the app is quit before
  its bundle is rewritten.
- Our own entities on macOS, with their own shapes, stay a later
  investigation.

#### Host entities with several streams

Beside today's endpoints, one stream each, this computer runs entities
with several stream inputs and outputs on one audio unit and clock
domain, as hardware presents itself: this computer as one device for a
DAW, say 8 in and 8 out at 48 kHz, with a single talker at 96 kHz or a
test tone beside it. Both kinds share the interface, the daemon and its
budgets: 240 instances, 75% of the link, and the real-time threads.

- **The entity.** One Milan entity: its streams at the audio unit's one
  sampling rate, each with its own format and channels; the clock
  sources its internal clock and each stream input. The entity role
  models this already: `EndpointModel` takes any number of inputs and
  outputs, with a cluster for each channel and a fixed audio map for
  each stream. Its stream IDs come from its instance and each output's
  index, as today's do.
- **entities.toml.** An entry gains `inputs` and `outputs`, 0 and 1 for
  a talker and 1 and 0 for a listener when not given, so today's files
  read as before; `kind = "device"` takes both, with one `source` for
  all its outputs and one `sink` for all its inputs. Stream k carries
  the device's channels from k × its channels on, in order.
- **Entity model IDs.** One for each shape, as the descriptors change
  with the counts: `0x8C1F6436C001` and then the inputs and the outputs,
  each an octet, such as `0x8C1F6436C0010808` for 8 in and 8 out, so
  entities of one shape share one cached model. Channel counts that
  differ change the configuration's descriptor counts, which the cache
  compares, so it reads such a model again rather than mixing them up.
- **The daemon.** One pacing thread sends every output's frame in turn
  each class interval, and one takes every input's, so an entity takes
  two real-time threads whatever its streams, against RealtimeKit's 25
  for a user; today's endpoints take one each. One audio stream each
  way: the talker side reads the device's channels and splits them into
  streams, the listener side merges its streams into the device's
  channels, each way with one drift estimate against the device's clock.
  Stream inputs from talkers on other media clocks each keep their own
  presentation times and drift correction; the clock source says which
  the domain follows.
- **Reservations.** As now, stream by stream: a Talker Advertise for each
  output and a Listener declaration for each input, through the port's
  one MSRP participant; addresses from the daemon's one MAAP range; in
  AVB Lite, CVU SRP and the unicast fan-out for each stream.
- **The app.** A third button in the Entities view's bar adds one,
  asking for its inputs and outputs. The inspector gives its audio in
  and out, the shared sampling rate and each stream's channels; the
  matrix shows its streams as it shows a hardware entity's; presets keep
  it. Changing its counts gives it another model, so it departs and
  advertises again, which controllers read as a new model.
- **Steps.** The daemon's endpoint from one talker or listener to any
  number of each, with today's endpoints as the case of one; then the
  file and the model IDs; then the app. Checked by binding several of
  its streams from Hive and from the Mac mini, with today's endpoints
  running beside it.
- **As built, revised:** a device lists its streams, `[[endpoint.stream]]`
  in `entities.toml`, each with its way, name, channels and audio, and
  its format, binding and class as controllers set them. Each stream's
  audio is by default its own virtual audio device on PipeWire, a
  playback device apps play into for an output and a recording device
  apps record from for an input, named for the device and the stream;
  or a test tone, silence or one of the computer's devices. The app adds
  a device with a stream each way and its inspector adds, removes and
  sets up each stream. Its model ID comes from its streams' static
  details, as controllers keep a model's descriptors by ID. Every
  output sends from the entity's one thread, its samples counted on one
  clock, so the outputs present together; each stream reads its own
  source. Checked on the bench: a tone played into one device's output
  came out of another's input at its level, clean, the drift settled
  within 40 s.
- **Inputs** take their streams on the entity's one thread too, waiting
  on all their sockets at once, each with its own sink and counters;
  checked with two inputs taking two tones at once, each its own, on one
  thread beside one for the outputs.
- **Media clock streams.** The Streams tab's Add stream menu adds an
  audio or a media clock stream either way. A media clock stream is CRF
  in Milan's format, 48 kHz with a timestamp every 96 samples, without
  channels, audio or mappings; its talker sends on the outputs' timeline,
  so the clock lines up with the audio. A media clock input is a clock
  source: chosen, the device's talkers follow the clock recovered from
  its timestamps, and gPTP time while it is not recovered. Checked on the
  bench following the Mac's clock at -5 ppm.
- **Since.** Any input, audio or media clock, can be the clock source,
  an audio input's clock recovered from its presentation times. Inputs'
  mappings are dynamic, as Milan has them, kept in `entities.toml`;
  outputs keep static maps. An input binds to its own entity's output,
  the daemon handing its entities their own frames, and the matrix
  offers it on host entities. A change to an entity's streams
  leaves those that run as before going, their threads, devices,
  reservations and probes carried into the entity taking over.
- **Open.** Streams at other sampling rates, which stay entities of
  their own; dynamic mappings on outputs.

### Later

- Pacing streams in hardware: launch time (SO_TXTIME with the etf qdisc)
  or CBS where the card has them.
- Unicast delay requests in AVB Lite, as ptp4l's hybrid_e2e, as a gptpd
  option, on cards that receive unicast PTP whole.
- The matrix showing AVB Lite transport: unicast, fan-out, escalated.
- Electing a media clock reference by priority and connecting the CRF
  streams to it.
- Switch ports on the network view, from LLDP tables over SNMP.
- Saving the log, and warnings for timing rules such as an
  ENTITY_DISCOVER answered late.
- Editing array and text controls, Bode plots, and meters drawn as bars;
  a grid editor for channel mappings with many channels.
- Firmware update over MVU, several interfaces at once.
- More for agents over MCP: channel mappings and controls, presets, and
  host entities.

### Not in scope

Dante, AES67, video streams, acting as an AVB bridge or AVB/Lite gateway.

## Footprint targets

- GUI binary under 20 MB; daemon under 10 MB (its release build is 1.3 MB,
  about 10 MB resident).
- Cold start to window under 300 ms.
- Idle CPU under 1% with 200 entities; memory under 100 MB.
- Virtual endpoint: under 5% of one core per 8 channel 48 kHz stream (4%
  to send, 3% to receive).
