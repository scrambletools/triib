<img src="data/icons/hicolor/scalable/apps/run.triib.svg" width="128" alt="The triib icon: an electric guitar and a microphone cabled into a network switch">

# triib

A lightweight ATDECC (IEEE 1722.1) controller with Milan and AVB Lite
support, for Linux, Windows and macOS. On a computer with a hardware
timestamping Ethernet interface it will also run its own talkers and
listeners, routed to the computer's audio. Built in Rust with
[iced](https://iced.rs), sharing its look with
[prev](https://github.com/scrambletools/prev) through
[scramble-ui](https://github.com/scrambletools/scramble-ui).

Website: **[triib.run](https://triib.run)**, with
[a tour](https://triib.run/guide.html) and
[the specifications](https://triib.run/specs.html).

> **Status:** 2.0.0. On Linux, macOS and Windows, triib discovers ATDECC entities, reads their
> entity models (names, streams, clocks, Milan support) and keeps them for
> next time, shows and changes stream connections in a matrix, maps the
> network from each entity's gPTP path, identifies entities, renames
> them, changes their configurations, stream formats, sampling rates,
> clock sources (each entity's media clock right in the entity list) and
> outputs' max transit times, lists a talker's listeners, shows and
> changes how their channels map to streams, shows and sets their
> controls, such as gain and mute, saves and recalls presets of all of
> that and the connections, updates the firmware of entities that take
> it over ATDECC, a coprocessor's too where the entity offers it, shows
> the log a device keeps, such as an ESP32 board's console, and saves
> its crash dump, logs every ATDECC frame sent and heard,
> marking those that break the rules, and shows how entities run AVB
> Lite, what their streams take of each link and the alarms the AVB Lite
> profile calls for, and what Wi-Fi stations and access points report
> under [AVB Wireless](https://github.com/avbcommunity/profiles/blob/main/avb_wireless.md),
> each station under its access point in the network view. AI agents can
> use it through `triib --mcp`. On Linux it runs entities on the local
> host, Milan entities with any number of streams each way: AAF or AM824 audio
> at 48, 96 or 192 kHz to and from the computer's audio devices, each
> stream with its own virtual audio device by default, and CRF media
> clock streams, any input the entity's clock source. Each stream it
> carries has a peak meter in the inspector. On a Mac it shows
> the Mac's own AVB entity as a host entity, and plays what that entity
> receives or sends through an output picked. It speaks 38 languages,
> following the system's or the one picked in Settings. See the
> [plan](docs/PLAN.md).

![triib in dark mode with the connection matrix of three entities, a Wi-Fi speaker, a lectern and a Mac mini, talker outputs across the top and listener inputs down the side, an audio stream and two media clock streams connected, and the inspector on the right showing the selected Mac mini's name, product, firmware, configuration, media clock and sampling rate](docs/screenshots/matrix.png)

![The network map of a show, its audio moving along the wires: a core bridge, a stage bridge and a front of house bridge, eighteen devices from stage boxes to amps, and each audio stream as its own colored wire, with two failed reservations marked](docs/screenshots/network.gif)

## Installing

[Releases](https://github.com/scrambletools/triib/releases) have
packages for Linux on x86_64, ARM64 and RISC-V (Debian 13, Ubuntu 24.04,
Fedora 40 and later, Arch, or any with glibc 2.39), Windows on x64 and ARM64,
and macOS on Apple Silicon and Intel, each setting up what triib needs to
send and receive raw Ethernet:

| System | Package | What it sets up |
|---|---|---|
| Linux | .tar.gz for Debian and Ubuntu, Fedora or Arch: unpack it and run `sh install.sh` in it | `CAP_NET_RAW` for `/usr/lib/triib/triib-netraw`, which opens raw sockets for `triib` and `triib-cli`; the avb-endpointd and gptpd packages, for host entities, which foon and plaa share |
| Linux | .deb, .rpm, .pkg.tar.zst, PKGBUILD | the same, without avb-endpointd and gptpd, whose packages are beside it in the release |
| Linux | .tar.gz for any distribution, triib-X.Y.Z-ARCH-linux.tar.gz | nothing: once it is unpacked into / (`sudo tar -C / -xzf`), run `sudo setcap cap_net_raw+ep /usr/lib/triib/triib-netraw`, the same for `/usr/lib/avb-endpointd/avb-netraw`, and `sudo systemd-sysusers gptpd.conf` |
| macOS (Apple Silicon and Intel) | .pkg | access to `/dev/bpf*` for the user installing it, at every start, as Wireshark's ChmodBPF does; `triib-cli` in /usr/local/bin |
| macOS, with Homebrew | `brew install --cask scrambletools/tap/triib` | the same .pkg; `brew upgrade` brings each release within a day, once the tap's daily check moves to it |
| Windows | .msi, .zip | nothing itself: install [Npcap](https://npcap.com) first, which the installer and triib point to when it is missing |

Npcap's free edition is [licensed](https://github.com/nmap/npcap/blob/master/LICENSE) for up to five computers.

On macOS, triib reaches the Mac's own AVB entity through Apple's
AudioVideoBridging framework, as the system never hands that entity the
commands a program writes to BPF; see [the Mac's own entity](#the-macs-own-entity).
[docs/RELEASING.md](docs/RELEASING.md) has the details.

## Host entities

They are the one part of triib that needs avb-endpointd and gptpd.
Without them triib still discovers, connects and sets up the devices on
the network: Add entity is off, the Entities view says that
avb-endpointd is not installed, and it turns on within seconds of
installing it. Without gptpd alone the host entities run, and triib says
that they cannot keep gPTP time.

On Linux, the Entities view adds entities running on the local host,
which `avb-endpointd` runs, on a wired interface with a PTP hardware clock
(`ethtool -T <interface>` shows one), as Intel's I210, I225 and I226 and
Marvell's AQtion AQC107 have; the packages say as they install when no
interface has one. Installing the package is all they take: it carries
gptpd, an 802.1AS daemon, which runs gPTP on that interface, and where
none answers there the daemon starts its unit, `gptpd@<interface>`. gptpd
never steps or slews the card's clock, which stamps the peer delay
exchanges the neighbor measures the link with, and gives the
grandmaster's time against it in `/run/gptpd/<interface>.time` instead.
triib reads gptpd's state from `/run/gptpd/<interface>.sock`, and says
when gptpd isn't installed, or won't start because another PTP daemon,
such as a ptp4l run by hand, holds the interface. This computer is
grandmaster capable, with priority1 248 as Milan asks; `priority1` in
`/etc/gptpd/<interface>.conf` sets it, 255 for never and 246 to be
preferred. A host entity whose time stands more than a millisecond off
the last Sync reports itself out of sync, as controllers then show it.
avb-endpointd, from the [avb crates](https://github.com/scrambletools/avb)
and shared with plaa, runs as the person's `avb-endpointd@<interface>`
unit, one for each interface, which triib starts and enables as it adds
an entity there: the entities run from each desktop login after, whether
triib is open or not, and systemd starts the daemon again should it
stop. They are listed in `~/.config/avb-endpointd/<interface>.toml`; the
first daemon on an interface takes the entities an older triib listed
for it. triib's Linux downloads bring
avb-endpointd's own package. triib opens with the host entities listed for its
interface back on the network, starting the daemon where it does not
run. Each is a Milan
entity with any number of streams each way, which controllers,
triib among them, bind like any other. Add entity adds one with an
audio stream each way, listed at once, greyed, saying what it waits on
until triib hears it, and the inspector's Streams tab adds and removes
streams: audio streams of AAF or AM824 at 48, 96 or 192 kHz, 8 channels
unless it picks another count, each taking 2 and 8 channels too, as the
[Basic Audio](https://github.com/avbcommunity/profiles/blob/main/audio_basic.md)
profile has every stream do, each size at every rate where it fits a
frame, as the
[Extended Audio](https://github.com/avbcommunity/profiles/blob/main/audio_extended.md)
profile asks (a new rate moves a stream too large for it to the most
channels that fit), and each by default with a virtual audio device of
its own that apps play into or record from, or a test tone, silence or
one of the computer's devices; and media clock streams of
CRF. An output sends in SR class B in class B's own formats, a frame
each 250 µs, and in class A in the others, so a controller picks its
class by picking its format; `class = "B"` starts it in class B's. Any input can be the entity's clock source, its talkers then
following the clock recovered from that stream. Talkers take their
stream addresses with MAAP, and the stream threads ask RealtimeKit for
real-time scheduling, as PipeWire does. The Streams tab's list shows a
peak meter of each audio stream's first two channels, which the daemon
measures while the app shows them, on other entities' streams too where
they connect to a host entity's.

<img src="docs/screenshots/device.png" width="320" alt="The inspector's Streams tab for Host entity 1, a host entity: its streams Out 1, whose peak meter shows one channel at full scale and the other lower, and In 1, and an Add stream button, and Out 1's name, audio from a virtual device, 8 channels, format AAF 48 kHz, 8 ch, 32-bit, and a Remove stream button">

The entities are listed in `entities.toml` in triib's data folder
(`~/.local/share/triib` on Linux), or in another file Settings, Storage
name, which the app writes and the daemon reads again whenever it
changes;
the names, formats, bindings, clock sources and mappings controllers
give are kept in it, so an input binds again after a restart, and
presets keep it too:

```toml
interface = "enp2s0"

[[endpoint]]
instance = 0
name = "Host entity 1"

[[endpoint.stream]]
direction = "out"
channels = 8          # audio "virtual" when left out: its own virtual device

[[endpoint.stream]]
direction = "in"
channels = 2
audio = "default"     # or "discard", "analyze", or an output's name

[[endpoint.stream]]
direction = "in"
clock = true          # a media clock stream
clock_source = true   # which the entity follows
```

For testing streams with other devices, an output's `audio = "tones"`
sends a tone of its own on each channel, 500 Hz and 125 Hz more for each
channel after, and an input's `audio = "analyze"` checks what it
receives against the tones it carries, logging for each time it listens
its samples and each channel's clicks, gaps, tone and peak, the clock it
recovered and its stream's counters.

triib 1.0's `endpoints.toml` moves to `entities.toml`, and its talkers
and listeners, `kind = "talker"` and `kind = "listener"` entries, read
as entities of their one stream. The `ptp4l_socket` older releases wrote
is ignored.

Where no AVB bridge answers on the interface, the entities fall back to
[AVB Lite](https://github.com/avbcommunity/profiles/blob/main/avb_lite.md),
a working if degraded path over switches that are not AVB bridges: CVU
SRP declarations in place of MSRP, and streams unicast to each listener.
At the top of the file:

- `avb_lite = "off"` keeps them on AVB, and `"on"` puts them on AVB Lite
  from the start.
- `unicast_fanout` sets how many listeners a talker serves unicast, 5 if
  not given. A listener beyond that is refused with Talker Failed,
  unless `multicast_escalation = true` lets the talker move the stream
  to multicast, which non-AVB switches flood to every port; allow it
  only where the media VLAN is confined. Controllers can set it too
  (`triib-cli lite-config`).
- `media_vlan` sets the VLAN of AVB Lite's streams, 2 if not given, or 0
  for a priority tag only on switches whose VLANs cannot be set up.

gptpd decides when to fall back to AVB Lite's PTP profile, by the
profile's rule (2.2), and goes back to gPTP whenever the link comes up
again; the entities follow it, unless `avb_lite` says otherwise. A driver
resetting the card's clock, as igb does on an I210 when its link goes
down and up, starts gptpd's time afresh rather than stepping a clock.
gptpd marks its messages PTP 2.0, as 802.1AS-2011 devices do: a PreSonus
AVB switch ignores peer delay requests marked 2.1. To have gptpd run
from boot rather than from the daemon's start,
`systemctl enable --now gptpd@enp2s0`.

AVB Lite also asks for Energy-Efficient Ethernet and PAUSE off the
interface's link. The `avb-link@<interface>` unit turns them off with
`ethtool`, which the daemon runs where it finds them on, through a polkit
rule that lets the person at the computer run it, or
`systemctl enable --now avb-link@enp2s0` runs it at every boot.
Where a card filters VLANs in hardware, as the I210 does, a stream's
socket takes the interface promiscuous, as the card would otherwise drop
every stream frame, tagged with its VLAN. Where
it changes them on an interface that is up, it takes the interface down
and up again, as some drivers keep PTP from working after the change
otherwise. Should they come back on, as after the driver starts again,
the daemon runs the unit once more. Some drivers, atlantic's among them
(Aquantia cards), also keep their time stamps on received PTP frames
after the link renegotiates, as when a cable goes back in, and gptpd
can use none of them until the interface goes down and up; the daemon
sees them and restarts the interface through `avb-link-reset@<interface>`.

The daemon runs MSRP and MVRP once for the port, for all its entities,
as MRP runs per port: two participants on one point-to-point port do not
hear each other's Leave, so one withdrawing VLAN 2 would take it from the
bridge while the other still needs it. So one daemon runs on an interface
whichever user starts it, and triib says when another user's holds it, or
when another program on this computer declares MSRP or MVRP on the port.
Other programs on this computer share the daemon's participant instead
of running their own, such as plaa sending what it plays: on a socket in
the user's runtime folder, `avb-mrp-<interface>.sock`, they ask it to
declare and withdraw their talkers, and it tells them as their listeners
come and go (`avb_mrp::sharing`). As the daemon stops, or starts again
on a changed file, it tells them it leaves and keeps what they declared
registered on the bridge, so that those that can take it over run
their own participant at once and their streams go on; as it starts,
they hand it back, and a LeaveAll has the bridge declare its streams
again at once. triib warns where a change would start it again while a
program that cannot take its streams over, such as an older plaa,
shares it.

## The Mac's own entity

On a Mac with AVB turned on in Audio MIDI Setup's Network Device Browser,
triib shows the Mac's own AVB entity as a host entity, in the entity
list and the network view. Its inspector names the Core Audio device
apps play into and record from, which macOS makes only while one of the
entity's streams is connected, and opens Audio MIDI Setup. The entity's
configurations are picked by name, as any entity's are. Where AVB is
off, the Entities view says where to turn it on.

<img src="docs/screenshots/listen.png" width="320" alt="The inspector for the Mac's own entity: its audio device, Mac mini:Ethernet, a button that opens Audio MIDI Setup, and Listen playing channels 1 and 2 of what it receives through the Mac mini's speakers at 0 dB">

Listen plays a channel or a pair of what the entity receives, or of what
apps send to one of its output streams, through an output picked, with
a gain. Hearing what it sends takes a Core Audio tap, which macOS 14.2
and later have; on older systems Listen offers what it receives alone
and says why. macOS asks once for the microphone, to hear what the Mac
receives, and for audio recording, to hear what it sends. The audio
plays in a helper, `triib --monitor`, which triib starts again should it
end or hang, and which waits for a device that is not there yet; the
choice is kept across restarts. AI agents set it through the
`set_audio_monitor` tool. The Streams tab's meters of the entity's audio
streams come from the same device, measured in another helper,
`triib --meters`, while the tab shows, with the same grants.

## Using triib with AI agents

`triib --mcp` serves the Model Context Protocol on stdin and stdout, so
an agent such as Claude Code can see and change the network through the
triib on your desktop, which it starts when it is not running. To add it
to Claude Code:

```sh
claude mcp add triib -- triib --mcp
```

The tools read what triib knows (its status, the entities, an entity's
streams, formats and clocks, the connections) and change what a click
would: connecting and disconnecting streams, setting a stream's format, a
sampling rate or a clock source, renaming and identifying, and routing an
audio input on this computer to an output with the audio monitor, as the
Mac's own AVB entity's Listen controls do. A change
answers once the device has, with what it said. For streams that do not
play, `list_problems` gives what triib finds wrong across the network,
`stream_diagnostics` asks a device afresh how one stream stands, its
reservation and counters, sampling them over a few seconds to tell a
problem now from an old one, and `clock_tree` gives the gPTP tree as the
network view shows it. The first time an agent
connects, triib asks whether to let it in; Settings lists the agents
allowed and has a switch to turn outside control off.

## Building

```
git clone https://github.com/scrambletools/triib
cd triib
cargo run -p triib          # the app
cargo run -p triib-cli -- interfaces
cargo run -p triib-cli -- discover <interface>
cargo run -p triib-cli -- describe <interface> [entity-id]
cargo run -p triib-cli -- network <interface>
cargo run -p triib-cli -- name <interface> <entity-id> <entity|group|type:index> <name>
cargo run -p triib-cli -- format <interface> <entity-id> <stream-input:N|stream-output:N> <hex>
cargo run -p triib-cli -- size <interface> <entity-id> <stream-input:N|stream-output:N> <width>x<height>
cargo run -p triib-cli -- rate <interface> <entity-id> <audio-unit> <hertz>
cargo run -p triib-cli -- clock <interface> <entity-id> <clock-domain> <clock-source>
cargo run -p triib-cli -- clocks <interface>
cargo run -p triib-cli -- maps <interface> [entity-id]
cargo run -p triib-cli -- map <interface> <entity-id> <add|remove> <stream-port-input:N|stream-port-output:N> <stream:channel=cluster:channel>...
cargo run -p triib-cli -- controls <interface> [entity-id]
cargo run -p triib-cli -- control <interface> <entity-id> <control> <value>...
cargo run -p triib-cli -- connect <interface> <talker-id>:<output> <listener-id>:<input>
cargo run -p triib-cli -- disconnect <interface> <listener-id>:<input>
cargo run -p triib-cli -- disconnect-talker <interface> <talker-id>:<output> <listener-id>:<input>
cargo run -p triib-cli -- configuration <interface> <entity-id> <configuration>
cargo run -p triib-cli -- identify <interface> <entity-id> [seconds]
cargo run -p triib-cli -- streams <interface> <entity-id>
cargo run -p triib-cli -- lite <interface> <entity-id> [seconds]
cargo run -p triib-cli -- lite-config <interface> <entity-id> <avb-interface> <on|off>
cargo run -p triib-cli -- wireless <interface> <entity-id>
cargo run -p triib-cli -- wireless-config <interface> <entity-id> <avb-interface> <on|off>
cargo run -p triib-cli -- transit <interface> <entity-id> <output> [nanoseconds]
cargo run -p triib-cli -- descriptor <interface> <entity-id> <type:index>
cargo run -p triib-cli -- harvest <interface> <entity-id> [repeat]
cargo run -p triib-cli -- firmware <interface> <entity-id> [<file> [--image <image>] [--anyway] [--no-restart] [--settle <seconds>]]
cargo run -p triib-cli -- log <interface> <entity>... [--follow] [--stats] [--stats-json <file>] [--poll <ms>]
cargo run -p triib-cli -- crash <interface> <entity> [-o <file>] [--erase]
```

`log` prints the log a device keeps for controllers to read, such as
an ESP32 board's console without its cable: a LOG_OBJECT memory object,
read through Address Access, each device named by its entity ID or its
entity name. Before a boot's lines it says the boot's ID, how long it
has run, and, where the device tells, why it began and how many boots
began unexpectedly. `--follow` keeps reading, `--stats` says what
reading costs every 10 s on stderr, and `--stats-json` writes the same
as JSON. `crash` saves the crash dump a device keeps the same way, a
CRASH_DUMP memory object, to a file, and `--erase` erases it after. An
ESP32 board's is ESP-IDF's core dump, which `esp-coredump` reads with the
crashed firmware's ELF. A device is asked nothing unless one of them
runs.

The daemon builds in the avb repository:
`cargo run -p avb-endpointd --features daemon -- --interface <interface>`.

triib uses [scramble-ui](https://github.com/scrambletools/scramble-ui)
at the revision `Cargo.toml` pins, as prev does. To change both together,
clone scramble-ui beside triib and build with
`cargo --config .cargo/scramble-ui-local.toml build`, a git-ignored file
pointing at that checkout (for clippy and test, put `--config` after the
subcommand):

```toml
[patch."https://github.com/scrambletools/scramble-ui"]
scramble-ui = { path = "../scramble-ui" }

[patch.crates-io]
iced_graphics = { path = "../scramble-ui/vendor/iced_graphics" }
iced_wgpu = { path = "../scramble-ui/vendor/iced_wgpu" }
iced_widget = { path = "../scramble-ui/vendor/iced_widget" }
winit = { path = "../scramble-ui/vendor/winit" }
```

Once the scramble-ui change is pushed, move the pin to its revision and
build once without the file, so `Cargo.lock` names the revision again.

On Linux, sending and receiving ATDECC frames needs `CAP_NET_RAW`, which
only `triib-netraw` holds: it opens the raw sockets for triib and
triib-cli and passes them over, so they hold no capability and
the desktop's portals still answer triib (a program holding one is one
they may not look into). The packages install it in `/usr/lib/triib`;
where it cannot start, triib takes avb-endpointd's
`/usr/lib/avb-endpointd/avb-netraw`. For a build of your own, build it
and grant it once per build:

```
cargo build -p triib-netraw
sudo setcap cap_net_raw+ep target/debug/triib-netraw
```

triib, if already running and offering the command, carries on by
itself once it has run.

Building on Linux needs ALSA's and PipeWire's headers for audio, and
clang for PipeWire's bindings (`libasound2-dev`, `libpipewire-0.3-dev`
and `libclang-dev` on Debian and Ubuntu; `alsa-lib-devel`,
`pipewire-devel` and `clang-devel` on Fedora; `alsa-lib`, `libpipewire`
and `clang` on Arch).

The video preview, which shows a video stream's pictures at the bottom
of the inspector, is a build feature on Linux and macOS:
`cargo build -p triib --features video-preview`. It needs FFmpeg's
headers (`libavcodec-dev`, `libavdevice-dev`, `libavfilter-dev`,
`libavformat-dev`, `libswresample-dev` and `libswscale-dev` on Debian and
Ubuntu, `ffmpeg-free-devel` on Fedora, `ffmpeg` on Arch). On a Mac, build the
FFmpeg the app carries with `scripts/ffmpeg-build.sh` and set
`FFMPEG_DIR` to the folder it installed in, for cargo and for
`packaging/macos/bundle.sh`.

On macOS it needs access to `/dev/bpf*`, as Wireshark's ChmodBPF or
triib's package gives (or, until the next restart,
`sudo chown $USER /dev/bpf*`). It reaches the Mac's own AVB entity
through Apple's AudioVideoBridging framework, as the system never shows
that entity what a program writes to BPF. On Windows it needs
[Npcap](https://npcap.com). `cargo run -p triib-cli -- interfaces` says
whether raw Ethernet is ready.

## Workspace

| Crate | What it does |
|---|---|
| `triib` | The app |
| `triib-cli` | Headless controller |

The AVB crates live in [scrambletools/avb](https://github.com/scrambletools/avb),
shared with other apps and taken from crates.io: `atdecc` (IEEE 1722.1
ATDECC with Milan, frames and state machines, no I/O), `avb-mrp` (MRP,
MSRP and MVRP, no I/O), `avb-net` (raw Ethernet, interfaces and the PTP
hardware clock per operating system), `avb-stream` (AAF and AM824
streams, the media clock and audio devices) and `avb-endpointd` (the
files triib shares with the daemon that runs host entities). To change
them together with
triib, put a checkout beside this one and build with
`cargo --config .cargo/avb-local.toml build`, a git-ignored file with:

```toml
[patch.crates-io]
atdecc = { path = "../avb/crates/atdecc" }
avb-mrp = { path = "../avb/crates/avb-mrp" }
avb-net = { path = "../avb/crates/avb-net" }
avb-stream = { path = "../avb/crates/avb-stream" }
avb-endpointd = { path = "../avb/crates/avb-endpointd" }
```

It writes local paths into Cargo.lock, so build once without it before
committing.

## License

triib is free software under the [GNU General Public License, version 3 or
later](LICENSE). You can use it for anything, including at work, and you can
change it and share it under the same license.

If the GPL does not suit you, for example because you want to build triib
into a closed source product, Scramble Tools LLC also offers a
[commercial license](COMMERCIAL.md). Write to
[legal@scramble.tools](mailto:legal@scramble.tools).

Version 1.8.0 and earlier were released under the MIT License or the
Apache License 2.0, at your option, and stay under them.

Contributions are accepted under the [Contributor License
Agreement](CLA.md). See [CONTRIBUTING.md](CONTRIBUTING.md).

The libraries and fonts triib is built from keep their own licenses, listed
in [docs/THIRD-PARTY.md](docs/THIRD-PARTY.md).

triib's Debian and RPM packages, Linux archives and macOS app carry
FFmpeg's libraries for the video preview, under the GNU LGPL 2.1 or
later. They are built from FFmpeg's own source, which is beside the
packages in each release, with only its H.264 and MJPEG decoders. Their
licenses and build options install in `/usr/share/licenses/triib/ffmpeg`,
and on a Mac are in `triib.app/Contents/Resources/licenses/ffmpeg`.

Milan is a trademark of Avnu Alliance. triib is not certified by Avnu
Alliance.
