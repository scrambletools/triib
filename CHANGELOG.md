# Changelog

All notable changes to triib. Versions follow
[Semantic Versioning](https://semver.org).

## [2.0.0] - 2026-12-31

triib is now under the GNU General Public License, version 3 or later.
On Linux it installs beside foon and plaa, avb-endpointd and gptpd
come as packages of their own, and there are ready-made Arch packages.
triib works with screen readers, and an H.264 stream's picture size can
be changed.

### Added

- An H.264 stream's picture size can be changed: the inspector's Streams
  tab offers the sizes its camera lists, set with IEEE 1722.1's
  SET_VIDEO_FORMAT. A stream that is running is stopped, set and started
  again, as for a format. Presets keep the size, `triib-cli size` sets it
  and `set_picture_size` does for agents.

- A ready-made Arch package, .pkg.tar.zst, for x86_64, ARM64 and RISC-V,
  beside the PKGBUILD that builds triib from source.

- On Linux triib works without avb-endpointd and gptpd: it finds,
  connects and sets up devices through a small helper of its own,
  triib-netraw. Only this computer's own entities need the two. Without
  avb-endpointd, Add entity is off and says why, and it turns on once
  avb-endpointd is installed, with triib running.

- One Linux download for each system and processor, as
  triib-X.Y.Z-debian-amd64.tar.gz. It holds the packages of triib,
  avb-endpointd and gptpd, and install.sh, which installs the three and
  leaves a newer avb-endpointd or gptpd in place.

- A triib installed by hand on Arch updates itself from Settings, as the
  Debian and Fedora packages do. After an update from 1.8.0 or earlier,
  the Arch package prints the command that installs avb-endpointd and
  gptpd, and the Entities view copies it while avb-endpointd is missing.

- Every package carries THIRD-PARTY-LICENSES.txt, the license notices of
  the third-party code in triib.

- triib works with screen readers: VoiceOver on macOS, Narrator and NVDA
  on Windows and Orca on Linux. The connection matrix and the network map
  say what they show, and each connection can be made from there.

- triib can be controlled from its app for iPhone and iPad, which is being
  tested. Turn on "Allow phones and tablets" in Settings, then compare the
  six digits on both screens once. It is off until you turn it on.

### Changed

- triib's Linux packages no longer carry avb-endpointd and gptpd, which
  come as packages of their own beside it. triib, foon and plaa now
  install on one computer, where their packages conflicted before.
- The video preview shows a stream's pictures at their full size and when
  they are due. On a Mac its graphics hardware decodes them.
- triib shares its settings files, dialogs, outside control and theme with
  Scramble Tools' other apps. Settings, saved keys and `triib --mcp` from
  1.8.0 keep working.
- A stream's bandwidth counts one more octet a frame, and at least a
  minimum frame, as AVB Core has it.
- triib is now under the GNU General Public License, version 3 or later,
  with a paid commercial license for those who cannot use it. Version 1.8.0
  and earlier stay under the MIT License or the Apache License 2.0.

### Fixed

- triib starts on RISC-V and on older computers whose software Vulkan has
  no half floats in hardware. It crashed there before its window opened.
- An update never puts an older avb-endpointd or gptpd over a newer one,
  and stops when it would remove another app.
- The Linux packages bring the X11 libraries triib loads as it starts.
  Without libXcursor or libxkbcommon-x11, triib stopped at once on an
  X11 desktop.
- Recalling a preset that changes the streams of this computer's
  entities no longer takes 20 seconds while another controller reads
  them. What the other controller asked could leave an entity shown as
  still being read (atdecc 0.6.1).
- The Linux downloads bring gptpd 0.2.5, which no longer takes a whole
  CPU when a network interface it runs on is set down.

## [1.8.0] - 2026-12-27

The preview shows raw video too, and follows a talker that restarts.
The Connections view can show only video streams, and recalling a
preset no longer waits 20 seconds for this computer's entities. The
Linux packages carry avb-endpointd 0.8.0.

### Added

- The Connections view can show only video streams: Video sits between
  Audio and Media clock among the streams it shows.
- Preview shows raw video (IEEE 1722 RVF) too: TSLAN Basic Video's
  8-bit 4:2:2, and the 8-bit 4:2:0 an ESP32-P4 camera sends. A raw
  video format is written out, such as "Raw video 320×240 progressive,
  4:2:2 8-bit BT.709, 30 fps", where it showed only its code before.

### Fixed

- A preview follows its stream when the talker restarts or takes a new
  stream ID or address. triib asks for the address of the stream it
  previews every second, where it asked only while the Streams tab
  showed that stream. While the talker is offline the preview says so,
  and an input bound to no talker says it isn't connected, where both
  said "Waiting for pictures".
- A preview of H.264 no longer counts about half its pictures late.
  Their due time now comes from the AVTP time alone, as `h264_timestamp`
  is a 90 kHz clock (avb-stream 0.7.1).
- Recalling a preset that changes this computer's entities goes on once
  the entities it changes have been read again, or after about three
  seconds when there is nothing new to read, as when only a name
  changed. It waited 20 seconds whenever avb-endpointd changed them
  without restarting, which it usually does.
- Recalling a preset no longer waits the full 20 seconds for one of this
  computer's entities that another controller has locked. After about
  six seconds triib asks the entity, says that it is locked and that its
  change applies once the lock is released, and goes on with the rest.

### Changed

- The Linux packages carry avb-endpointd 0.8.0. This computer's
  entities keep their video streams to TSLAN Basic Video: an input
  takes raw video at 240p, 720p and 1080p, a camera output also sends
  raw 240p, and an app's video output offers MJPEG at 720p first. A
  video output's clusters state its delay from capture, 40 ms for raw
  video, and the Call output states its sound's capture lag, so a call
  app can line up sound and pictures. A camera's MJPEG and H.264
  pictures leave at the delay its clusters state, and a video stream's
  pictures are due 50 ms after they're sent, Basic Video's transit
  time, where class B video had 12 ms. Audio talkers send the bits
  below the bit depth as zero, and the sample rate can't change while
  another stream is bound or streaming at the old one.
- With avb-endpointd 0.8.0, names a controller gives this computer's
  entities, their streams and their other parts come back after a
  restart. While another controller has one of the entities locked, a
  change to it waits until the lock goes. With video on, Playback and
  Listen move to a second audio unit, and Call and Mic stay on the
  first beside the video. A controller can stop and start a bound
  input. The model IDs change, so controllers read the entities again.
- A preset keeps the names controllers gave this computer's entities
  and restores them when recalled. A preset saved by an earlier version
  has none, so recalling it leaves the names as they are.
- triib's repository is now github.com/scrambletools/triib, and the
  packages, the installer, the AppStream metadata and the website link
  there. The old address leads to it, so Check for Updates in 1.6.0
  and 1.7.0 still finds new releases.

## [1.7.0] - 2026-12-15

On macOS too, a video stream's pictures show in the inspector. Update
and Restart installs a Windows MSI through Windows Installer and a
macOS package through Apple's Installer. The Linux packages carry
avb-endpointd 0.7.0.

### Added

- On macOS too, a video stream's Preview button in the inspector's
  Streams tab shows its pictures at the bottom of the inspector.
  triib.app carries its own FFmpeg libraries, built like the Linux
  packages' with only the H.264 and MJPEG decoders.

### Fixed

- On Windows, Update and Restart updates an MSI install through Windows
  Installer. 1.6.0 took it for the zip and replaced its files in place,
  so Windows went on listing the version installed before.
- On macOS, Update and Restart opens the update in Apple's Installer,
  as macOS 26 warned that it couldn't verify the script that asked for
  the administrator's password. triib reopens once the new version is
  in /Applications.
- Both fixes apply to updates from this version on. An update from
  1.6.0 still installs the way 1.6.0 does.
- `triib --mcp` no longer panics and leaves a `crash.log` when an agent
  closes its pipes before it has initialized the MCP session: it exits
  with an error, as when it can't reach triib.
- The log stops reading an MSRP message at an event value no message can
  hold, as avb-mrp 0.2 does, rather than listing the declarations after
  it.

### Changed

- The Linux packages carry avb-endpointd 0.7.0. This computer's
  entities tell a controller probing an output that the stream is on
  VLAN 2, where they declare it, rather than VLAN 0, and an input
  listening on another VLAN declares that VLAN, so a bridge passes the
  stream on. A talker whose reservation changes, as with its format,
  goes on at once under another of its stream IDs, so a bridge still
  holding the old one no longer refuses it. Writing a binding, mapping
  or format no longer undoes what plaa changed in the daemon's file.

## [1.6.0] - 2026-12-12

triib can update itself: Check for Updates in Settings finds a newer
release on GitHub, and Update and Restart installs it once triib has
verified the release's signature. On Linux, a video stream's pictures
show in the inspector. The Linux packages carry avb-endpointd 0.5.0,
and the Streams tab no longer keeps triib busy redrawing.

### Added

- Settings has Check for Updates in its General tab. triib asks GitHub
  for the latest release only when you click it, and installs a newer
  one only when you click Update and Restart. The Windows MSI and zip,
  the macOS package and the Debian and RPM packages update in place,
  then triib starts again; on Linux that also restarts this computer's
  entities. An Arch package or a Homebrew install gets the command
  that updates it, and the tarball is updated by hand. Each release's
  files are listed with their SHA-256 in a manifest signed with triib's
  own key, and triib refuses any it can't verify. Releases up to 1.5.7
  don't have it, so they update by hand once.
- On Linux, a video stream's Preview button in the inspector's Streams
  tab shows its pictures at the bottom of the inspector. The Debian and
  RPM packages carry the FFmpeg libraries that decode them, H.264 and
  MJPEG only, and the Arch package uses the system's FFmpeg.

### Changed

- The Linux packages carry avb-endpointd 0.5.0. Each daemon leaves out
  the entities on this computer's own network cards, so daemons on two
  cards no longer list each other or show each device twice. A device's
  unnamed streams are numbered, as in 8D Input 1 to 4.
- triib takes avb-endpointd and the AVB crates from crates.io again. In
  1.5.7 they came from git.

### Fixed

- The Streams tab reads the meters only while it shows a stream that
  has one. It read them 20 times a second for any entity, and each
  reading laid out the whole window again, which kept triib busy. The
  entity table also measures each cell's text once now, rather than on
  every redraw.
- The Streams tab's channel mapping menus measure each option once. They
  measured every option on every redraw, which kept triib busy on
  entities with many channels.
- On Wayland, triib redraws a window the compositor has just resized
  without waiting for its last frame, so the new size shows sooner.

## [1.5.7] - 2026-12-08

triib draws video streams on a Video map of their own and names their
formats, and its edits of a host entity's file keep the call settings
plaa saves there. The Linux packages carry avb-endpointd 0.4.1, which
plaa's calls need, and gptpd 0.2.4, and the arm64 .deb installs on
Raspberry Pi OS, as on a Raspberry Pi 5, where a window larger than 2048
pixels no longer closes triib.

### Added

- The network view draws video streams, such as a camera's H.264 and
  MJPEG, on a Video map of their own beside Sync, Audio and CRF, and
  the Audio map and the matrix's Audio streams leave them out. Where
  the labels leave no room, the map's choices show their icons alone.
- Video stream formats are named, such as MJPEG 1920×1080 progressive
  and H.264, where triib showed only their numbers.

### Fixed

- The Streams tab leaves an entity's audio channel mappings out of a
  video stream's details, as it does for a media clock stream's.
- Where a GPU offers a device but can't draw to triib's window, as on
  a Windows on ARM computer without a usable GPU, triib draws on the
  CPU instead of closing as it opens.
- A window wider or taller than 2048 pixels no longer closes triib on a
  Raspberry Pi 5: triib asks for the largest window the GPU can draw,
  and one larger still is drawn as far as the GPU reaches.

### Changed

- The Linux packages carry avb-endpointd 0.4.1, which plaa's calls
  need, with video inputs and outputs, PipeWire cameras and calls, all
  off until an entity's file turns them on. Its avb-link@ can set
  an AVB port's interrupt moderation, off by default: where
  /etc/avb-link/INTERFACE.conf sets `RX_USECS`, the port's rx-usecs is
  set to it, `RX_USECS=0` for none, and without the file nothing about
  it changes. The Intel I226's default moderation spaces its
  interrupts some 245 µs apart under bulk traffic. A network stream's
  audio device counts as in use while a PipeWire link ends at it, and
  triib's edits of a host entity's file keep the settings in it, plaa's
  calls among them, and those at the file's top level that triib does
  not know, as a later avb-endpointd may write.
- The Linux packages carry gptpd 0.2.4. A port's file can run a
  working clock on domain 1 beside domain 0, off by default, and
  nothing else about it changes.
- The .deb depends on pipewire-alsa, so ALSA's default device, which
  triib's audio goes to, is PipeWire, as on Raspberry Pi OS, which
  leaves it out.
- The .deb and .rpm replace avb-endpointd's own package, as they did
  gptpd's, where dpkg refused them and apt took it out first, as on a
  computer that had it for another app.
- The arm64 .deb is tested on Raspberry Pi OS (trixie), as on a
  Raspberry Pi 5: Debian 13 with the Pi's archive, replacing gptpd's
  and avb-endpointd's own packages.

## [1.5.6] - 2026-11-26

The app and `triib-cli firmware` read an entity's firmware once it has
restarted on the image, not in the moments after it says it departs,
so neither says an ESP32 went back to the firmware it had when it kept
the new one. The Linux packages carry gptpd 0.2.3 and avb-endpointd
0.3.5, as in 1.5.5.

### Fixed

- An entity that says it departs once it stores new firmware, then
  answers and advertises a while longer before it restarts, as an
  ESP32 does for 300 ms, is no longer taken as back from its restart:
  the app and `triib-cli firmware` wait for it to advertise again with
  a lower available_index, as a restarted entity does, before they
  read its version. Read sooner, the firmware it had made them say it
  went back to it. `triib-cli firmware` says whether the entity
  departed, stopped advertising or restarted.

## [1.5.5] - 2026-11-25

`triib-cli firmware` reads the firmware an entity runs once the entity
has restarted, so it no longer says an entity went back to the firmware
it had when it kept the new one. The Linux packages carry gptpd 0.2.3,
which keeps the grandmaster's time through a short gap in its Syncs,
and avb-endpointd 0.3.5, as in 1.5.4.

### Changed

- The Linux packages carry gptpd 0.2.3. When the grandmaster's Syncs
  stop for a moment, it keeps the time it followed for up to five
  seconds, standing in as grandmaster on it, so their return no longer
  gives the time a new base, nor steps it out and back when the first
  Sync back was stamped late. It holds back a time creeping later, as
  it did one jumping earlier, and its status socket goes on serving
  after a client it could not start. Its other changes are for Wi-Fi
  ports and bridges: a radio's clock is compared by a rule of its own,
  and settings, off by default, let an access point answer FTM from
  every station and a bridge wait for its last grandmaster as it
  starts.

### Fixed

- `triib-cli firmware` waits for the entity to restart before it reads
  the firmware it runs. A read of the entity under way as it stored the
  image ended as it went down, with the firmware it had, so triib-cli
  said it went back to that firmware when it had kept the new one. The
  update's steps now say when the entity stored the image, went down
  and was read again.

## [1.5.4] - 2026-11-22

The network view's panel beside the map gives way to the inspector: a
click on the map opens what it picks there, a device with its clock
path by name, and with nothing picked the inspector gives the map's
overview. An entity that is a Wi-Fi access point, as an ESP32 AVB
bridge is, shows on the map with the icon of a bridge with Wi-Fi. The
Linux packages carry avb-endpointd 0.3.5 and gptpd 0.2.1, as in 1.5.3.

### Changed

- The network view's panel beside the map is gone, the inspector taking
  its place: a click on the map opens what it picks there, a stream on
  its listener's Streams tab, a device on its Streams tab or, on the Sync
  map, under Diagnostics, and a bridge or a switch taking no part in AVB
  on a page of its own, with the streams passing through it or what is
  in sync below it. With nothing picked, the inspector gives the map's
  overview. Each AVB interface says whether it is in sync and why not,
  and its clock path by name; a bound stream input shows the path the
  network takes it by, and an output each listener's. How to read the
  map is behind a button over it.

### Fixed

- An entity that is a Wi-Fi access point, as an ESP32 AVB bridge is,
  shows on the network map with the icon of a bridge with Wi-Fi, a hub
  under Wi-Fi's arcs, as other bridges with Wi-Fi do, rather than an
  icon of the roles it advertises, which for one with no streams was the
  icon of a switch taking no part in AVB. It counts as an access point
  before any station joins it.

## [1.5.3] - 2026-11-22

triib reads a device's log and crash dump itself, in the app, in
triib-cli and through agents' tools, as avb-endpointd's `log` and
`crash` did until now, and the network view gives a bridge with Wi-Fi
an icon of its own. The Linux packages carry avb-endpointd 0.3.5 and
gptpd 0.2.1, as in 1.5.2.

### Added

- A device's log, such as an ESP32 board's console without its cable,
  and its crash dump, read over ATDECC from the LOG_OBJECT and
  CRASH_DUMP memory objects it keeps, as avb-endpointd's `log` and
  `crash` read them until now, on every system triib runs on. The
  inspector's Device log section shows the log in a panel under the
  view, following it as it is written, with each boot, restart and
  octets lost marked, and saves the crash dump to a file or erases it.
  `triib-cli log` prints logs, `--follow` keeps reading and `--stats`
  says what reading costs, and `triib-cli crash` saves and erases crash
  dumps. Agents read logs with `device_log` and save crash dumps with
  `save_crash_dump`.

### Changed

- The network view gives a bridge with Wi-Fi, an access point, one icon,
  a hub under Wi-Fi's arcs, whatever is plugged into it, and a bridge
  without Wi-Fi the hub alone: an access point no longer turns into a
  router as a wired entity joins it.

## [1.5.2] - 2026-11-21

The PKGBUILD builds triib on Arch Linux RISC-V too, beside Arch Linux on
x86_64 and Arch Linux ARM, as the .deb, .rpm and tarball already come
for RISC-V. The Linux packages carry avb-endpointd 0.3.5 and gptpd
0.2.1, as in 1.5.1.

### Added

- riscv64 in the PKGBUILD, for Arch's RISC-V port, beside x86_64 and
  ARM64. Only its x86_64 build is tested before a release.

## [1.5.1] - 2026-11-21

triib-cli and agents check stream formats before they connect, as the
matrix does, and triib draws in software where the GPU cannot draw its
window, rather than crashing. The Linux packages carry avb-endpointd
0.3.5, whose destinations connect again when their listener is unbound,
with gptpd 0.2.1.

### Host entities (Linux)

- The Linux packages carry avb-endpointd 0.3.5, and the app's library
  moves to it too. A destination whose listener is unbound while apps
  play into it is connected again, once. `new_stream_id_on_change`, off
  by default, has a talker whose reservation changes go on under its
  next stream ID, for bridges that keep the old one; triib's edits to
  the entities file keep the setting, where 0.3.4's dropped it.

### Fixed

- Two stream formats whose words read the same no longer look alike in
  the matrix's tooltip and format menu, or in what agents hear of a
  bound pair: AAF formats that differ only in samples per frame, each
  sending a frame a class A interval or faster, such as 12 and 6 at
  96 kHz, add each one's, and other formats their code.
- `triib-cli connect` and the agents' `connect` tool refuse an input
  set to another format than the output sends, as the matrix asks
  first, and say both formats with their codes; `--anyway` and
  `despite_formats` connect them all the same.
- On a computer whose GPU cannot draw triib's window, as a virtual
  machine without a usable one, where wgpu failed once the window's
  surface was set up, triib no longer crashes: it starts again drawing
  in software, with iced's tiny-skia renderer, and goes on doing so
  there until a new version tries the GPU again. `crash.log` says so,
  and `ICED_BACKEND` still picks a renderer.

## [1.5.0] - 2026-11-21

triib updates the firmware of entities that take it over ATDECC, a
coprocessor's too where the entity offers one, from the inspector,
`triib-cli firmware` and agents alike. Before a file goes, it says what
an ESP-IDF image is and why it doubts the file suits the entity, and
afterwards it watches the entity come back and shows one that went back
to the firmware it had. The Linux packages carry avb-endpointd 0.3.4
and gptpd 0.2.1, and their host entities give the desktop playback and
recording devices for the network's streams, as they have since 1.4.0.

### Controller

- triib updates the firmware of entities that take it over ATDECC, as
  IEEE 1722.1-2021 Annex D has it, each firmware image an entity offers
  a row of the inspector's Firmware updates: a device's own and, where
  it offers one, its coprocessor's. The file chosen goes to the entity
  once confirmed, which locks it against other controllers' changes,
  stores it and restarts on it; triib shows how far it has got, stops it
  on request until it stores, and says why the entity refused it.
  `triib-cli firmware` lists an entity's images and updates one from a
  file, and agents do the same through `firmware_status`,
  `update_firmware` and `stop_firmware_update`.
- Before a file goes, the confirmation says what an ESP-IDF app image is
  for, its project, version and chip, and why triib doubts it suits the
  image: a coprocessor's file for an image that is not a coprocessor's,
  or the other way round, or a file unlike the one the same model's
  image took last time. A coprocessor's image warns that it may keep no
  copy of the firmware it had. Agents' updates stop at the doubts
  unless the agent says the user still means it.
- Back on new firmware of its own, an entity is watched for 75 s, and
  one that goes back to the firmware it had, as an ESP32 does when the
  new firmware does not keep running, shows it. An ESP32's version ends
  with its firmware's ELF hash, which also tells an entity back on
  firmware other than the file sent. The confirmation notes a file that
  is not signed, which a device checking signatures refuses, and one the
  entity runs already.
- `triib-cli firmware` takes the file first and the image with
  `--image` where an entity has several, says what an ESP-IDF file is,
  refuses one for the other processor unless `--anyway`, and watches
  for the entity going back for 75 s or `--settle`. Updating devices'
  firmware lives in triib and triib-cli alone: the Linux packages carry
  avb-endpointd 0.3.4, which has no `firmware` command.

## [1.4.0] - 2026-11-19

Host entities on Linux run in avb-endpointd, the daemon plaa shares,
from login whether triib is open or not, beside a default entity any
app plays into and records from, and other devices' streams on the
network get audio devices of their own. Their talkers leave out a frame
that would arrive late rather than starting their media clock again,
and their links keep a stream's frames in order and moving under memory
load. Every Linux package carries gptpd 0.2.1 beside avb-endpointd
0.3.3, so installing it is all host entities take, macOS has an
installer package for Intel Macs, and when triib panics it writes what
happened to `crash.log`.

### Everywhere

- When triib panics, it writes what happened and where to `crash.log`:
  `%LOCALAPPDATA%\triib` on Windows, `~/.local/state/triib` on Linux,
  and `~/Library/Application Support/triib` on macOS. A release build
  on Windows has no console, so a crash showed nothing but its exit
  code.

### Controller

- Entities that send no notifications are read again every ten seconds
  each, rather than one every second, which read the streams, audio
  units and clock domains of an entity alone in sending none every
  second; what other controllers change on them shows within ten
  seconds. After setting a stream's format, triib reads its entity again
  at once, as its sampling rate and other streams may follow.
- The network view tells a Wi-Fi access point that bridges to one wired
  link from a switch with Wi-Fi, which has more: the first keeps its
  Wi-Fi icon, the second shows a router's. A bridge's node details show
  the same icon as its node.

### Host entities (Linux)

- This computer's entities run in avb-endpointd, from Linux-AVB-Endpoint,
  which plaa shares, in place of triib-endpointd. It runs as the
  person's `avb-endpointd@<interface>` unit, which triib starts and
  enables as it adds an entity, so the entities run from login whether
  triib is open or not, and systemd starts it again should it stop.
  Each interface has its own list,
  `~/.config/avb-endpointd/<interface>.toml`, and its own daemon; the
  first daemon on an interface takes triib's entities listed for it.
  The Entities file setting goes, and with it the warning that moving
  entities to another interface cuts off a program sharing the daemon.
  triib stops a triib-endpointd an older triib left running, which
  would hold the interface against the new daemon.
- Beside triib's entities, each interface's daemon runs a default
  entity named for the computer, with a stereo Playback output and
  Listen input that any app, such as plaa, plays into and records from.
  triib shows it with its own but doesn't remove it or change its
  streams, and leaves the daemon running for it when its own entities
  are gone, where it stopped the daemon before. The daemon holds back
  any entity whose ID another program on the computer advertises, as an
  older plaa does at the default entity's, rather than advertising a
  second entity with that ID.
- triib changes the entities' file under its lock, so another app's
  change or the daemon's in between is kept.
- triib's entities show controllers triib's model, its name, version and
  logo, from a model file the package installs, as the daemon no longer
  carries triib's.
- The entities' audio devices are named `avb-` rather than `triib-`, so
  an app that played into one picks it again once.
- Raw sockets come from avb-netraw, and the link units are avb-link@
  and avb-link-reset@, triib's own standing in until those are
  installed. The daemon tries the link unit again when polkit refused
  it, as before the person's session was there.
- A host entity's talker that wakes too late for a frame to arrive in
  time leaves that frame out and goes on along the same timeline,
  instead of starting its media clock again, which made its listeners
  relock. It checks again just before sending, so a frame held up after
  it was packed is left out too, rather than going out past its
  presentation time. After leaving frames out, it goes on at the first
  frame at most half its allowance late, rather than one at the very
  edge. triib-endpointd's log counts the frames left out.
- A host entity's talker no longer waits milliseconds on the audio it
  shares with PipeWire: a thread holding that audio while put off for
  others now runs at the talker's priority until it lets go.
- The link unit keeps the transmit queue's Byte Queue Limits from going
  below about 130 µs of the link's traffic, 16 KiB at a gigabit and
  1.6 KiB at 100 Mb/s. Under memory load the card's completions ran
  late, and the limit, down to a few hundred bytes, stopped the queue
  for milliseconds while a stream's frames waited. A floor already
  higher is kept.
- The link unit puts that transmit queue under fq_codel, whatever the
  system's default discipline, so frames leave in the order they come.
  Under fq, the default on some systems, a host entity's frames arrived
  late at its listeners. Where the queue has fq_codel already, it is
  kept, and nothing it holds is lost.
- A host entity's talker sends its frames named as AVTP, so fq_codel
  keeps a stream's frames in one flow, in order when the queue backs
  up. Named by their VLAN tag, nearly every frame took a flow of its
  own, as fq_codel doesn't go by the priority the talker sets.
- The link unit pins the stream queue after setting the queue
  disciplines, where replacing a root that divides the queues into
  classes, such as mqprio, wiped the pin and a stream's frames spread
  over the card's queues again. Such a root is first made one class of
  every queue, as the map from priorities to classes it left behind
  sent frames past the pin.
- The daemon gives other devices' streams on the network audio devices
  of their own, so any app plays to them or records from them as from
  speakers and a microphone. Every listener input found gets an output
  device, which connects the default entity's talker to it while an app
  plays into it; talker outputs get recording devices once pinned, as
  `sources = "pinned"` is the default. Each interface's file holds the
  modes and the pinned and hidden streams. triib's own entities are
  left out, and triib's features go on as before.
- triib keeps those settings, and the streams the daemon pins as an app
  first plays to them, when it changes the entities' file: on the
  daemon's 0.2 library it dropped them.
- The default entity leaves alone a stream input that another of this
  computer's talkers feeds, as it does one another controller connected,
  rather than taking it over for an app.

### Packages

- An installer package for Intel Macs (`x86_64`), beside the Apple
  Silicon one (`arm64`): macOS 11 and later, signed and notarized as it
  is, and tested on GitHub's macOS 15 Intel runner.
- Every Linux package carries gptpd, so installing it is all host
  entities take: 1.3.0's .deb and .rpm only recommended gptpd, which no
  distribution has, so apt and dnf left it out without a word. They make
  gptpd's group, and take the place of gptpd's own package where 1.3.0's
  is installed. The release no longer has gptpd packages of its own.
- The packages carry gptpd 0.2.1, which keeps the grandmaster through
  Syncs a card leaves without a time stamp, holds back a late step for
  five seconds, and takes `sync-receipt-timeout` for a switch that
  pauses its Syncs, and avb-endpointd 0.3.3, whose `log`, `crash` and
  `firmware` commands follow a device's log, save its crash dump and
  upload its firmware.
- The .deb and .rpm recommend polkit, whose rules let you start the
  link units and gptpd without a password.
- The Arch package builds gptpd in, which it provides, so `makepkg -si`
  installs it: 1.3.0's PKGBUILD depended on gptpd, which no repository
  has, so makepkg stopped. Where gptpd's own package is installed,
  pacman offers to replace it.
- Installing says what it changes on the system and why: the Linux
  packages as they install, and the macOS installer on its first page.
- The Linux packages depend on RealtimeKit, without which host entities'
  stream threads quietly ran at normal priority, and on iproute2 for
  `tc`, which Fedora keeps in iproute-tc. The .deb and .rpm also
  depend on ethtool, which they only recommended.
- `triib-link@` and `triib-link-reset@` say nothing for an interface
  that is gone.

## [1.3.0] - 2026-11-01

Host entities on Linux keep the network's time with gptpd, an 802.1AS
daemon whose packages come with triib's, in place of linuxptp's ptp4l:
their links and streams ride through grandmaster changes, restarts and
link bounces, and this computer can be the grandmaster. triib changes
the format of a running stream where the entity lets it, warns when a
Mac drops audio on its own clock, and names bridges' makers from the
IEEE's registries on every system.

Programs sharing triib-endpointd, such as plaa, keep their streams as it
stops or starts again, host entities' streams keep their frames in
order, and host entities send and analyze test tones and refuse the
format changes Milan 1.3 forbids while bound or streaming.

### Controller

- A stream input that will not take a new format while it runs, or a
  stream output whose entity can stop it, is stopped, set and started
  again, instead of asking for it to be disconnected first;
  `triib-cli format` does the same. Milan entities, triib's own host
  entities among them, take no new format on an input while it is bound
  or on an output while it streams, stopped or not, so those still ask.
- A Mac's AVB entity receiving a stream on its own clock, as macOS
  starts it on Mac System Clock, drops audio from what it receives. It
  now raises an alarm, with a button in its Diagnostics tab to follow
  the stream's clock instead, and agents find it in `list_problems`.

### Host entities (Linux)

- Host entities keep the network's time with gptpd, an 802.1AS daemon in
  a package of its own, where triib-endpointd ran linuxptp's ptp4l.
  gptpd never steps or slews the card's clock, which stamps the peer
  delay exchanges the neighbor measures the link with, so those stay
  clean through the first lock, grandmaster changes, restarts and link
  bounces, where ptp4l could slew the clock for seconds faster than a
  bridge accepts; and streams follow a new grandmaster within a Sync or
  two, where they held the old time through ptp4l's slew and then
  jumped. gptpd marks its messages PTP 2.0 on every distribution, as a
  PreSonus AVB switch needs. triib-endpointd starts `gptpd@<interface>`
  where none answers, and triib says when gptpd is not installed, or will
  not start because another PTP daemon, such as a ptp4l run by hand,
  holds the interface.
- This computer is grandmaster capable, with priority1 248 as Milan
  asks, where its entities never took the grandmaster's place.
  `priority1` in gptpd's `/etc/gptpd/<interface>.conf` sets it: 255 for
  never, 246 to be preferred. Behind a switch taking no part in AVB, the
  network map shows this computer as the grandmaster where it is one,
  rather than out of sync.
- gptpd decides when to fall back to AVB Lite and when to go back, and
  the entities follow it, where triib-endpointd weighed it and moved
  ptp4l between two units of triib's; a program sharing the port, such
  as plaa, sees the same decision.
- For testing streams with other devices, an output with
  `audio = "tones"` sends a tone of its own on each channel, 500 Hz and
  125 Hz more for each channel after, and an input with
  `audio = "analyze"` checks what it receives against the tones it
  carries: the log says, for each time it listens, its samples and
  each channel's clicks, gaps, tone and peak, when the first clicks
  and gaps came, the clock it recovered and its stream's counters.
- A talker that stops for want of listeners logs what it sent.
- A host entity refuses a new stream format on an input while it is
  bound, and a new format or max transit time on an output while it
  streams, as Milan 1.3 asks (5.4.2.7, 5.4.2.30), where it took them and
  started the stream again.
- triib-endpointd tells the programs sharing its MSRP participant, such
  as plaa, that it leaves as it stops or starts again, and keeps what
  they declared registered on the bridge for them to take over at once,
  where they lost their streams for 15 s; as it starts, they hand it
  back.
- triib warns of a program sharing triib-endpointd that cannot take its
  streams over, such as an older plaa, in the Entities view and under
  Settings' entities file, where a change would start triib-endpointd
  again.
- Starting, triib-endpointd has the bridge declare its streams again at
  once, rather than hearing of them at the bridge's next LeaveAll, up to
  10 s later.

### Fixed

- A host entity takes a stream format a controller adapts from one it
  offers as up to so many channels, such as AM824 at its exact
  channels, as Hive does on connecting; it refused all but the formats
  it lists.
- A host entity's stream at four times its audio device's rate, such
  as 192 kHz into a 48 kHz virtual device, no longer stops its listener
  after a few seconds.
- A host entity's output given a format that takes more bandwidth goes
  on as another of four stream IDs, which a bridge holds nothing of,
  where a MOTU switch went on policing the stream to its old frame size
  and dropped a third of its frames; listeners take the new ID as they
  connect. Where that ID was given up within 32 s, and for a talker of a
  program sharing the port such as plaa, the new format is declared
  once the bridge has let the old reservation go, two of its LeaveAlls
  later.
- triib-endpointd's LeaveAll goes for every MSRP attribute type, as a
  switch's does, where it went only for those it declared, so that a
  switch declared its talkers again only at its own LeaveAll.
- `triib-link@` sends all of the AVB interface's frames on its first
  transmit queue: a card with several, such as the Intel I210, spread a
  stream's frames over them, and some left out of order.
- A host entity's talker sends with priority 3, so the default fq_codel
  queue keeps a stream's frames in one flow, where each frame could take
  a flow of its own and leave out of order when the queue backed up, as
  when a talker catches up after waking late.
- A host entity's talker starting its media clock again twice with no
  frame sent between, as after a late send and then a jump of gPTP time,
  changes the mr bit once, where the two changes cancelled and a
  listener saw the stream's time jump with no media reset.
- A host entity withdrawing a declaration moments after making it sends
  its Leave, so a quick connect and disconnect no longer leaves a talker
  counting a listener that has gone.
- A host entity's input keeps its talker when a bridge declares the
  talker failed and then advertised again without withdrawing the
  advertisement, as a PreSonus switch does while the talker's port comes
  up, where the input lost the talker for good once the failure cleared.
- triib-endpointd answers a bridge's LeaveAll that carries the bridge's
  own declaration of VLAN 2 or an SR class domain with its own at once,
  where the bridge's registration of triib-endpointd's lapsed at each of
  those LeaveAlls until triib-endpointd's next one.
- The Diagnostics tab's egress bar shows its empty track when an
  interface sends nothing, where it was drawn full, and would have been
  drawn empty at a full link.
- The network map names a bridge's maker on macOS and Windows too, from
  the IEEE's registries built into triib, where it read the list a
  Linux system keeps. A bridge whose MAC address is in an MA-M, MA-S or
  IAB block is named by the company that block went to, where it showed
  as "IEEE Registration Authority".

### Packages

- The packages recommend gptpd, where they recommended linuxptp, and the
  PKGBUILD depends on it; gptpd's own packages come with triib's
  releases. The ptp4l units, their configurations and their polkit rule
  are gone, and installing stops any ptp4l unit an older triib started.
  Upgrading a Debian package removes the configurations in `/etc/triib`,
  keeping a changed one as `.dpkg-bak`, where dpkg would have kept them
  for good. A polkit rule still lets the person at the computer run `triib-link@`
  and `triib-link-reset@`.
- The AppStream data dates 1.2.0 October 24, the day it was released.
- The Windows installer's last page says this computer cannot be an AVB
  endpoint on Windows, no longer "yet": Windows gives no hardware time
  stamps for gPTP frames sent from user space, on the Intel I210 too.

## [1.2.0] - 2026-10-24

The network map draws the traffic on each link and places every device
in its clock domain, those running AVB Lite behind the non-AVB switch in
front of them, and the connection matrix keeps talkers and listeners in
different domains from connecting. triib follows entities that send no
notifications, shows entities' logos and their vendors', and on a Mac
has a menu bar. On Linux only a small helper holds `CAP_NET_RAW`, and
triib-endpointd shares its MSRP participant with other programs such as
plaa, hears other computers' AVB Lite declarations on the Intel I210 and
offers the same stream formats as plaa. The app ID is now `run.triib`.

The entity list and the connection matrix filter from menus and carry
their titles, agents can diagnose streams that do not play, and triib
carries on by itself once raw Ethernet is granted.

### Controller

- On a Mac, the menu bar has triib's menus: Settings and Quit in the
  triib menu, Presets and Close Window in File, Cut, Copy, Paste and
  Select All in Edit, the three views, the log and the inspector in
  View, and Window and Help menus, in the interface's language.
- The network map draws the traffic on each link: a multicast stream to
  several listeners takes one wire as far as their paths run together
  and branches where they part, all in its color, while a unicast stream,
  as AVB Lite can send, has a wire to each listener from its talker. A
  device counts each stream it sends once however many listeners it
  has, and a bridge each stream passing through. Clicking a shared wire
  brings the whole stream forward with all its listeners.
- A stream its talker says it sends with no known listener bound to it
  still shows, on a wire from the talker to its bridge.
- The network map shows every entity and bridge it hears in its clock
  domain, each labelled with its number: a gPTP domain from its
  grandmaster down through the AVB bridges, or a PTP domain whose devices
  run AVB Lite, those that found no AVB bridge and fell back to it hanging
  under a dashed card for the non-AVB switch in front of them, with their
  streams crossing it; their details say why they run AVB Lite. A device
  that shares its domain with no other, as an AVB device alone on a
  non-AVB switch, has an area of its own, and only those whose domain is
  not known sit apart. The map is the same whether this computer's
  entities run gPTP, AVB Lite or nothing, its choices always Sync, Audio
  and CRF.
- The connection matrix keeps talkers and listeners in different clock
  domains, as the network map shows them, from connecting: their cell
  says so and does nothing, and hiding what cannot connect hides them.
- Where this computer runs none of its own entities, the network map and
  `triib-cli network` tell what it is plugged into from the gPTP
  messages on its link: an AVB bridge's port, or a switch taking no part
  in AVB, which lets the endpoints' own peer delay requests through, AVB
  Lite's declaring themselves and others known by their clocks. Behind
  one it hangs under the card for the devices running AVB Lite there,
  rather than taking an endpoint for its bridge.
- Entities that send no notifications, as some ESP32 endpoints do not,
  stay current as other controllers change them: triib reads each
  entity's names, stream formats, sampling rates and clock sources again
  in turn, asks every second how the stream the inspector's Streams tab
  shows stands, and learns at once from the responses entities send
  another controller on this computer. An entity that sends triib a
  notification is asked nothing again until it goes or restarts.
- triib reads entities' logos, their own and their vendors', through
  Address Access: the entity list can show each in a column of its own,
  and the inspector's Entity tab shows both.
- The connection matrix and the entity list have their title at the
  start of the row above them, as the network map has. Each view's title
  shows wherever the row has room for it beside the rest, rather than
  only on windows over 1040 points wide: with the inspector open, say.
- Where raw Ethernet needs a permission a command grants, as `setcap`
  on the helper on Linux, triib tries again every 2 s and carries on as
  soon as the command has run, rather than waiting for a restart, and
  says so under the command.
- Opening Settings or Presets, or an agent's prompt, leaves the window
  under it as it was: the inspector no longer slides in again, nor do
  the lists scroll back.
- The entity list has a filter menu, as the interface picker has, in
  place of the button that showed only this computer's entities. It
  hides entities on other devices, on Linux and on a Mac; controllers;
  and entities outside this computer's clock domain, while this
  computer is in sync in one. Beside it, as beside the matrix's
  filters, is how many entities they hide.
- The connection matrix's option to hide what cannot connect is a filter
  menu, as the entity list's, which also hides entities running AVB
  Lite, not those only able to, and wireless entities, with all their
  streams. How many streams the filters hide shows while they hide any.
- Agents can diagnose streams that do not play: `list_problems` lists
  what triib finds wrong, errors first, from failed reservations and
  formats that differ to devices out of sync and counters gone wrong;
  `stream_diagnostics` asks a device afresh how one stream stands, and
  with `sample_seconds` what its counters did over that time; and
  `clock_tree` gives the gPTP tree as the network view shows it.
- Entity and vendor images in the entity list and the inspector are
  smooth: each is shrunk once to the pixels it shows at, averaging what
  each covers, rather than sampled jagged as it is drawn.
- Sheets and floating bars slide by whole pixels, so their icons and
  labels no longer hop against them as they settle.

### Linux

- triib, triib-cli and triib-endpointd no longer hold `CAP_NET_RAW`:
  `/usr/lib/triib/triib-netraw`, the one program the packages grant it,
  opens their raw sockets and passes them over. The desktop's portals
  answer triib directly again, and debuggers and crash reports see it as
  any other program.
- triib-endpointd shares its MSRP participant with other programs on
  this computer, such as plaa sending what it plays, which ask it on a
  socket in the user's runtime folder to declare their talkers and to
  listen to streams for them, and hear from it as their listeners and
  the talkers of the streams they listen to come and go, this computer's
  entities among them, which take those streams as they take their own;
  it withdraws a program's declarations when the program goes. It says
  hello to each program with its version and features, and answers each
  request to declare a talker, so a program can tell what it can do and
  why it refused. In AVB Lite it declares for the programs that run it
  too, by CVU SRP in their entities' names, admitting their listeners
  with its own entities' and telling them where to send each copy.
- Two of triib-endpointd's inputs on one stream no longer withdraw each
  other's listener declaration as one of them stops: a stream has one,
  for all its listeners on this computer, in AVB Lite too.
- This computer's entities carry triib's app icon as their logo and
  Scramble Tools' as their vendor's, PNG memory objects that controllers
  such as Hive read through Address Access.
- triib-endpointd rides out a fault of ptp4l's own, as a transmit time
  stamp coming late while the computer is busy, rather than falling
  back to AVB Lite as though no gPTP peer answered.
- triib-endpointd keeps its entities off AVB Lite on an interface
  without a PTP hardware clock, which AVB Lite needs: it no longer falls
  back to it there, says it can run it, or takes the link down to turn
  EEE and PAUSE off for it.
- triib starts triib-endpointd again whenever it stops while triib runs
  and this computer's entities are listed, as after a crash, not only
  as triib opens, waiting longer after each start that does not last;
  the log of the run before is kept as `endpointd.log.1`. A daemon triib
  started no longer lingers as a zombie once it stops, which triib took
  for one still running.
- An input of triib-endpointd's that stops listening while locked to its
  stream counts an unlock, so a controller reading its counters no
  longer takes it for still receiving.
- This computer's entities answer for their AVB interface's counters:
  how often its link came up and went down, and how often its gPTP
  grandmaster changed, as Milan has a controller ask.
- In AVB Lite, triib-endpointd hears other computers' CVU SRP on an
  interface that drops frames of unregistered VLANs in hardware, as the
  Intel I210 does: it holds the interface promiscuous while AVB Lite
  runs, where before it heard them only while one of its inputs
  listened.
- In AVB Lite, a talker of triib-endpointd's serves up to 5 listeners
  unicast unless `unicast_fanout` says otherwise, as the profile now
  recommends, where before it served 2.
- triib-endpointd's streams offer the same formats as plaa's, from avb's
  shared set: each of a stream's sizes at every rate where it fits a
  frame, as the Extended Audio profile asks, where before a size went
  only at the rates its stream's own channels fit. A stream of many
  channels now offers 96 and 192 kHz at the smaller sizes, and a new
  rate moves a stream too large for it to the most channels of its
  packing that fit. AM824 is declared as MOTU's 8D declares it, of its
  channels or fewer; a stream saved in the old AM824 comes back in the
  new one.
- An entity added to this computer is listed at once, greyed, its State
  saying what it waits on: triib-endpointd starting, the interface being
  set up for AVB, its link. The bar above the list says what the daemon
  is doing until it is done, such as setting up the interface or starting
  ptp4l, or that linuxptp is not installed.
- This computer's entities advertise again as soon as their link comes
  back up, as after triib-endpointd turns EEE and PAUSE off, rather than
  10 s later: a new entity reached triib's list only after that wait.

### Packages

- triib's app ID is `run.triib`, triib.run reversed, as registered with
  Apple, in place of `io.github.scrambletools.triib`: the Mac bundle and
  its BPF launch daemon, the desktop file, AppStream ID, icons and
  Wayland app ID. The Mac package removes the launch daemon and receipt
  earlier releases installed under the old ID, and the AppStream data
  says it replaces it. macOS asks again once for the microphone and
  audio capture, which it grants by bundle ID.

### Development

- The AVB crates moved, with their history, to
  [scrambletools/avb](https://github.com/scrambletools/avb), to be shared
  with other apps: `atdecc`, `avb-mrp`, `avb-net`, and `triib-stream` as
  `avb-stream`. They are published on crates.io, where triib takes them
  from.

## [1.1.1] - 2026-10-17

A close button in the toolbar under compositors that draw no title bar,
and fixes for computers that 1.1.0 did not start on or listed too many
interfaces on: a Windows without the Visual C++ runtime, Linux without a
Vulkan driver, and a Mac's Thunderbolt Bridge and USB-C interfaces. Every
package is now tested in clean systems before each release.

### Controller

- On Linux, under a compositor that draws no title bar, Hyprland, niri,
  river or dwl, the toolbar ends with a button that closes the window.
  `SCRAMBLE_UI_TITLE_BARS=0` shows it elsewhere, such as on sway set up
  without title bars, and `SCRAMBLE_UI_TITLE_BARS=1` hides it.

### Fixed

- On Windows, triib and triib-cli carry the C runtime they were built
  with, so they start on a Windows without the Visual C++ runtime, such
  as a fresh install, where 1.1.0 could not.
- On Linux without a Vulkan driver, triib draws with its software
  renderer rather than OpenGL, which made it quit as it opened under
  some compositors, such as one without a GPU on Debian 13 or Ubuntu
  26.04. `WGPU_BACKEND=gl` still asks for OpenGL.
- On a Mac, the interfaces without an Ethernet port of their own,
  Thunderbolt Bridge's and those of USB-C ports being USB network
  devices, count as virtual, so the interface picker leaves them out
  with the others; an M4 Mac mini listed six of them.

### Packages

- Every package is installed, upgraded from the last release, run and
  removed in clean systems before each release: fresh Debian, Ubuntu,
  Fedora and Arch containers, a Windows container and GitHub's Windows
  and macOS runners.

## [1.1.0] - 2026-10-16

The Streams tab with peak meters, max transit times, media clock streams
on host entities with one chosen as their clock source, and host talkers
and listeners folded into host entities. On a Mac, the Mac's own AVB
entity as a host entity, with its configurations, and Listen controls
for what it receives and sends. The macOS app and installer are signed
with Scramble Tools' Developer ID and notarized.

### Controller

- The Streams tab lists an entity's streams, outputs then inputs, five
  before it scrolls, and shows the picked one's details under the list:
  its name, format, state, stream ID, destination and VLAN, and for this
  computer's entities its audio and channels. The Entity tab no longer
  shows streams.
- Each stream in the Streams tab's list has a peak meter of its first two
  channels before its format, green, yellow from -12 dBFS and red from
  -6 dBFS, wherever this computer carries its audio: its own entities'
  streams, and other entities' streams connected to them.
  triib-endpointd measures its entities' streams and writes them 20
  times a second while the app shows them. On a Mac, a helper,
  `triib --meters`, measures the Mac's own entity's from its Core Audio
  device: what it receives from the device's input, what apps send it
  through a Core Audio tap. The list's rows line up with the inspector's
  headings and fields, and their formats with each other.
- An output's max transit time is picked in its details, from 0.25 ms to
  50 ms, on any entity that answers GET_MAX_TRANSIT_TIME, Milan or not,
  the Mac's AVB entity among them. A running stream's refusal says to
  disconnect it first.
- While a media clock stream is picked, the Streams tab leaves out the
  entity's channel mappings, which are its audio streams'.
- The matrix remembers which entities are folded, across restarts.
- An entity with several configurations has a configuration picker,
  each by its own name, read from its own strings, or by what it holds
  where names are missing or repeat: "16 in, 16 out, 8 ch streams".
  `triib-cli configuration` changes it, and `triib-cli describe` lists
  them.
- A stream output's details list its listeners where its talker keeps
  them, as talkers outside Milan do, those not online marked, each with
  a button that disconnects it; `triib-cli streams` lists them too.
- On a Mac, the Mac's own entity has Listen controls: a channel or a
  pair of what it receives, or of what apps send to one of its output
  streams, heard through a Core Audio tap (macOS 14.2 and later), played
  through an output picked, with a gain.
  The audio runs in a helper, `triib --monitor`, started again when it
  ends or hangs, which waits for a device that is not there, as the
  Mac's is not while none of its streams is connected; the choice is
  kept. Agents set it through the `set_audio_monitor`, `audio_monitor`
  and `list_audio_devices` tools. macOS asks once for the microphone,
  to hear what the Mac receives, and for audio recording, to hear what
  it sends. Before macOS 14.2, which has no taps, the controls offer
  what the Mac receives alone and say why.
- On a Mac, the Mac's own AVB entity shows as a host entity, with its
  Core Audio device, which macOS makes only while one of its streams is
  connected, and a button that opens Audio MIDI Setup; where AVB is
  off, the Entities view says where to turn it on.
- Controllers that do not advertise, as the Mac's own does not, are
  listed from the commands triib hears them send: their connection
  commands, which reach every station, and their commands to this
  computer's entities. Each is named for the computer it runs on, as
  "Controller on Mac mini", and stays listed for 5 minutes after its
  last command.
- The network view leaves out controllers, which take no part in the
  clock or the streams, and shows the local host as its host entities
  where there is one, rather than as This computer beside them.
- Controllers have an icon of their own, a traffic light, rather than
  the host's. triib's controller, which has no model to read, is
  named for the computer it runs on: "triib on Mac mini" after an entity
  from the same address, "triib on this computer", else "triib
  controller".
- Settings has a Storage tab, as prev has: the presets folder and the
  entities file, each typed or chosen with Choose…, and checked before
  it is taken.
- The interface picker's filter opens a menu that hides virtual
  interfaces, as before by default, wireless interfaces, and interfaces
  without a PTP hardware clock, each checked on its own.
- An entity advertising another model is read again in place: the list
  and the inspector keep showing what was read before until the new
  read is done.
- A stream that offers CRF formats counts as a media clock stream
  whatever it sends, as the Mac's media clock outputs sending one
  channel of AAF do.
- `triib-cli streams` prints each input's counters, and its probing
  state and last ACMP answer where Milan's stream info gives them.
- The new app icon.
- The entity list's column and the inspector's field for the gPTP
  grandmaster an entity advertises say Grandmaster, rather than BTC, as
  does `triib-cli discover`; a column kept as `btc` in the settings
  loads as it.
- The inspector is titled by the picked entity's name, cut short to
  leave the close button its room.
- In the inspector, a value short enough to sit beside its label does:
  a rate, a channel count, a format, or a picker whose widest choice
  fits. Longer ones stay under their labels.
- The entity list's rows are 40 pixels tall rather than 56, its Name
  heading lines up with the names rather than their icons, and the line
  after the names ends with the last row.
- Each view has the same 16 pixel margin at the window's sides, below
  the toolbar and above the status bar; the matrix's sides were 24.
- On a narrow window, the matrix's Hide what cannot connect shrinks to
  its icon, its label a tooltip, and the network view's "Showing …
  streams" goes below the map, so neither moves the view down.
- Every scroll bar is as thin as the matrix's; the stream list's was
  thicker.
- The Streams tab marks an output with an arrow out of a circle,
  pointing right, and an input with one into a circle, pointing left.
- Settings and Presets open at once, rather than growing in.
- On macOS, the toolbar's color runs up behind the title bar, which is
  transparent, rather than the system's tinted bar with a seam under
  it; a double-click there zooms or minimizes as the system's setting
  says.

### Host entities (Linux)

- Installing triib is all a host entity takes on an interface with a
  PTP hardware clock: where no ptp4l answers for the interface, the
  daemon starts triib's `triib-ptp4l-gptp@<interface>` unit itself,
  which the polkit rule lets it, rather than waiting for one to be
  enabled by hand. A ptp4l run another way on the interface stays as it
  is, and where linuxptp is missing the daemon says to install it.
- triib opens with the host entities listed for its interface back on
  the network, starting the daemon, as after a restart; it started only
  as one was added or a preset recalled.
- A host entity whose ptp4l clock is more than a millisecond off the
  grandmaster's reports itself not asCapable, so controllers show it out
  of sync, and the daemon says how far off it is; it reported asCapable
  however far off. Out of sync for 10 s, as when a driver reset the
  hardware clock, triib's own ptp4l unit starts again, ptp4l stepping
  the clock as it starts.
- A stream's report says how many frames its socket dropped, its thread
  behind, telling frames lost here from frames lost on the way, and the
  socket holds about a tenth of a second of a stream rather than a few
  hundredths, where the system allows.
- Every audio stream takes 2 and 8 channels as well as its own count, as
  the AVB community's Basic Audio profile has every talker and listener
  do, and the profile's 16 and 32 below a larger stream's own, at its
  own rates, so a stereo talker and an 8-channel input meet once a
  controller picks the format both take. A talker sends its audio's
  channels as the stream's first, with silence in the rest; a listener
  plays the stream's channels from the first, with silence where the
  stream has fewer. A format chosen so is kept. The entities' model IDs
  change, so controllers read them again once.
- An output's SR class follows its format: class B's own formats, a frame
  each 250 µs, send it in class B, and the others in class A, so a
  controller picks the class by picking the format, and a class B stream
  is never Milan's frames sent two to an interval. Its max transit time
  moves from one class's default to the other's, where a controller set
  none. `class = "B"` in `entities.toml` starts an output in class B's
  formats. Every stream's descriptor says which classes its formats go
  in, and an entity with audio streams advertises class B support.
- A change of sampling rate keeps a stream in its SR class: class B's own
  format moves to class B's own at the new rate, not to Milan's.
- Talkers and listeners are folded into entities of any number of
  streams, as one of one stream does what they did. The Entities view's
  one button, Add entity, adds an entity with a stream each way, and its
  Streams tab adds and removes streams. triib 1.0's talker and listener
  entries, in `entities.toml` and in presets, read as entities of their
  one stream, named as the entity is, with their audio, format, binding,
  transit time and class. Their entity IDs stay; their model IDs change,
  so controllers read them again once.
- One Add stream button, whose menu adds an audio input or output, or a
  media clock input or output.
- Media clock streams: CRF in Milan's format, 48 kHz with a timestamp
  every 96 samples, sent on the same timeline as the entity's audio,
  without channels, audio or mappings.
- An entity advertises the kinds of stream it has: a media clock source
  or sink for its media clock streams, an audio source or sink for its
  audio streams, rather than audio whatever it had.
- Any input can be the entity's clock source: its talkers then follow
  the clock recovered from a media clock's timestamps or an audio
  stream's presentation times, and gPTP time while it is not recovered.
  The choice is kept, and the clock domain's counters count each lock
  and loss.
- Controllers map an entity's inputs: their ports have dynamic
  mappings, as Milan has them, kept in `entities.toml` and played as
  mapped.
- An entity's input binds to its own output, which the matrix offers on
  host entities.
- The max transit times controllers set on an entity's outputs are kept
  in `entities.toml`.
- Adding, removing or changing an entity's stream keeps the entity on
  the network, where controllers read it again in place, and leaves its
  other streams running as they were, their stream addresses, bindings
  and reservations with them. A stream added runs at the entity's rate.
- The entities' model name is triib entity, and their model IDs change
  once for it.
- The entities are listed in `entities.toml`, to which 1.0's
  `endpoints.toml` moves, or in the file Settings, Storage name; the
  daemon starts again on a file named there, one not there yet starting
  as a copy of the one in use.

### Packages

- The Arch package depends on linuxptp and ethtool, as the Debian and
  Fedora packages recommend them, which those systems install by
  default; installing has systemd read triib's units again.
- The macOS app says why it asks for the microphone and for audio
  recording, which Listen needs. `packaging/macos/bundle.sh` signs with
  the identity named in `TRIIB_SIGN_IDENTITY`, from the keychain in
  `TRIIB_SIGN_KEYCHAIN`, rather than ad hoc where it is set: an ad hoc
  signature changes with every build, and macOS then asks for those
  permissions again.
- The macOS app and package are signed with Scramble Tools' Developer ID
  certificates and the package is notarized, so Gatekeeper opens them
  without Open Anyway and macOS keeps Listen's permissions across
  updates. Both programs run under the hardened runtime, the app with
  the microphone entitlement. The release workflow signs, notarizes and
  staples, then fails unless the app and package are signed by the
  identities its variables name.
- The installers say when this computer cannot be an AVB endpoint. The
  Linux packages check for a wired interface with a PTP hardware clock
  as they install and, finding none, say so with the Ethernet cards that
  have one: Intel's I210, I225 and I226 and Marvell's AQtion AQC107, and
  no Wi-Fi card yet. The macOS installer warns as it opens when the Mac
  has no AVB Ethernet port, and the Windows installer's last page says
  that this computer cannot be an AVB endpoint on Windows yet.
- The packages, the installer and the AppStream metadata link to the
  repository where it lives now, github.com/scrambletoolsllc/triib, and
  the metadata to the website, triib.run, with its screenshots and the
  host entities, AVB Wireless and AI agents among the features.

### Fixed

- Host entities hear their streams on network cards that filter VLANs in
  hardware, as Intel's I210 does: the card dropped every stream frame,
  tagged with its VLAN, unless that VLAN was registered with it, which
  takes an administrator. A stream's socket takes the interface
  promiscuous there, which the packet socket's own privilege allows.
- The packaged ptp4l configurations step the clock when it is a second
  or more off. igb resets an I210's hardware clock when its link goes
  down and up, as triib-link does to turn EEE and PAUSE off, and ptp4l
  then slewed for good, decades off, still reporting itself in sync.
- An entity advertising a new gPTP grandmaster or domain has its gPTP
  state and path read again, so one read while it was its own
  grandmaster joins the network view's tree.
- The AVB Lite offset alarm shows only where an interface runs AVB Lite,
  not where it is only capable of it, as an AVB Wireless station is.
- An entity running AVB that could run AVB Lite shows "AVB (AVB Lite
  capable)".
- Adding or removing a host entity leaves the others
  running, their stream addresses as they were.
- Host entities show as the host's from the moment they advertise.
- A refused SET_MAX_TRANSIT_TIME no longer shows the time asked for.
- A stream's own SR class sets its priority and its reservation, so an
  entity's class B stream is reserved as class B.
- A preset moved to another computer renames the talkers its entities'
  inputs are bound to.
- An entity lists each sampling rate once.
- Host entities tell a talker when an input lets go of its
  stream: unbound, bound elsewhere, removed or leaving with its entity.
  A talker outside Milan, such as the Mac, kept the connection a probe
  made and streamed on to a listener long gone.
- On Linux, the links triib opens open: the desktop portal refused
  them, as it does any app holding a capability, as triib holds
  `cap_net_raw`. triib now asks it from a helper without one.
- A Mac's streams no longer read as failing their reservation, "for an
  unknown reason". macOS marks a stream's MSRP failure fields valid
  while they hold no failure, with failure code 0, and triib took the
  mark alone for a failure; a failure now needs a failure code.

## [1.0.0] - 2026-10-12

AVB Wireless, devices of the computer's own with several streams each
way, AI agents through MCP, and on a Mac the Mac's own AVB entity.

### Controller

- AVB Wireless: triib asks each entity's AVB interfaces for their
  wireless status and shows it in the inspector, the entity list and the
  network map: the link, the time mode, and on an access point its
  stations and the frames a second it can deliver, which decide whether
  it admits Class A (12000 or more). Wi-Fi hops are marked on the map.
- A matrix cell whose input must change its format first opens a menu of
  the formats both ends take; picking one changes them and connects.
- The entity list keeps its headings and the names in view while the
  rest of it scrolls, and lines up plain media clock values with the
  menus.
- On a Mac, triib reads and controls the Mac's own AVB entity, through
  Apple's AudioVideoBridging framework, as macOS never hands that entity
  what a program writes to BPF.
- AI agents such as Claude Code can see and change the network through
  `triib --mcp`, a Model Context Protocol server: read the entities,
  their streams, formats, clocks and connections, connect and
  disconnect, change formats, sampling rates, clock sources and names,
  and identify. triib asks before each new agent, and Settings turns
  outside control off.
- Shift turns rediscover into clear and rescan.
- `triib-cli wireless` and `wireless-config` read AVB Wireless status
  and set whether an access point admits Class A; `triib-cli network`
  marks Wi-Fi hops.

### This computer's talkers and listeners (Linux)

- Devices: one entity with any number of streams each way, each set up
  on its own, with its own virtual audio device in PipeWire unless it
  uses a sound card. Its outputs send from one thread and its inputs
  take their streams on another.
- Talkers can send in SR class B, with class B's own formats.
- Talkers, listeners and devices each have their own icon.
- MRP runs once for the port, for all the endpoints, and the port
  declares both SR classes' domains, so a bridge passes class B
  streams as well.

### Packages

- The Linux packages are built on Ubuntu 24.04, as PipeWire's Rust
  bindings need its headers, so they need glibc 2.39 or newer: Ubuntu
  24.04, Debian 13, Fedora 40 and later. Ubuntu 22.04 and Debian 12 are
  no longer covered.

### Fixed

- Connections to a class B talker say so, and a class B talker
  advertises class B support.
- An output says it is sending only while a listener takes its stream.
- Entities sharing a clock each show in the map, and a Wi-Fi station
  without a gPTP path shows under its access point.
- Wireless status queries left unanswered are asked again.
- This computer's entities offer only their internal clock.
- `triib-cli` says when a listener's binding is not known.

## [0.9.0] - 2026-10-10

The first release: an ATDECC (IEEE 1722.1) controller with Milan and AVB
Lite support for Linux, Windows and macOS, and on Linux talkers and
listeners of the computer's own.

### Controller

- Discovers the ATDECC entities on the interface you pick, reads each
  entity model, its names, streams, clocks and Milan support, and keeps
  it, so a device seen before shows in full at once.
- A connection matrix, talker outputs across and listener inputs down,
  each cell showing whether the stream flows, waits or has failed, and
  whether the two formats can meet.
- A map of the network from each entity's gPTP path: bridges, devices,
  every stream as its own wire, failed reservations where they stop,
  and the clock tree from the grandmaster with each device in sync or
  not.
- Renames entities, changes stream formats, sampling rates and clock
  sources, maps channels to streams, sets controls such as gain and
  mute, and makes a device identify itself.
- Presets of each entity's clock sources, sampling rates, stream
  formats, controls and connections, recalled by changing only what
  differs.
- A log of every ATDECC frame sent and heard, decoded in plain words,
  with the frames that break the rules marked and the reason given.
- AVB Lite: each device's mode and why, its PTP offset, what its streams
  take of each link, and the alarms the profile calls for.
- `triib-cli` does the same from scripts.

### This computer's talkers and listeners (Linux)

- `triib-endpointd` runs Milan talkers and listeners streaming AAF or
  AM824 at 48, 96 or 192 kHz to and from the computer's audio devices,
  on a wired interface with a PTP hardware clock and linuxptp's ptp4l.
- Where no AVB bridge answers, they fall back to AVB Lite over switches
  that are not AVB bridges, and the daemon moves ptp4l between gPTP and
  the AVB Lite PTP profile through the `triib-ptp4l-gptp@` and
  `triib-ptp4l-lite@` units.
- `triib-link@` keeps Energy-Efficient Ethernet and PAUSE off the link,
  as AVB Lite asks, and `triib-link-reset@` restarts an interface whose
  driver keeps its time stamps on received PTP frames.

### Everywhere

- 38 languages, following the system's or the one picked in Settings,
  right-to-left languages mirrored.
- Material 3 design, light and dark, shared with prev.
- Packages for Linux on x86_64, ARM64 and RISC-V (.deb, .rpm, tarball,
  and a PKGBUILD for Arch), Windows on x64 and ARM64 (.msi and .zip,
  signed by Scramble Tools LLC), and macOS on Apple Silicon (.pkg), each
  setting up what triib needs to send and receive raw Ethernet.
- The protocols are Rust crates of their own, `atdecc`, `avb-mrp` and
  `avb-net`, which build without std for microcontrollers.

### Known limits

- The macOS package is not signed with a Developer ID or notarized, so
  macOS blocks it until you choose Open Anyway in System Settings,
  Privacy & Security.
- Talkers and listeners of the computer's own run on Linux only.
- The translations await review by native speakers.
- The AVB Lite Endpoint Declaration TLV goes out only while ptp4l does
  not run gPTP on the interface, until linuxptp can carry it.
- On Aquantia cards (Linux `atlantic`), the driver cuts unicast PTP
  frames short, so AVB Lite's delay requests stay multicast, and keeps
  time stamps on received PTP frames after the link renegotiates, which
  the daemon works around by restarting the interface.

[0.9.0]: https://github.com/scrambletoolsllc/triib/releases/tag/v0.9.0
