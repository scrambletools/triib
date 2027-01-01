# triib's interface text in English, the source for every other language.
#
# Each line is `key = text`. Keys stay the same in every language; only the
# text after `=` is translated. `{ $name }` is a value triib fills in, such
# as an entity's name or a count; keep it, and move it where the language
# needs it. Plural and other variants use Fluent's selectors:
# https://projectfluent.org/fluent/guide/selectors.html
#
# triib controls audio networks built on AVB, Milan and IEEE 1722.1
# (ATDECC). Their terms follow the glossary in docs/GLOSSARY.md: names the
# standards give, such as AVB, Milan, gPTP, CRF, AECP or a descriptor
# type, stay as written in every language, and so do units such as kHz
# and Mb/s.
#
# Sections follow the parts of the interface. Keys shared by several parts
# are under "Common".

## Language

# This language's name in itself, as the Settings language list shows it,
# such as English, Deutsch or עברית.
language-name = English (US)

## Common

common-close = Close
common-more = More
common-keep-toolbar-shown = Keep toolbar shown
common-auto-hide-toolbar = Hide toolbar automatically

## Settings

settings-title = Settings
settings-general = General
settings-appearance = Appearance
settings-language = Language
# The first choice in the language list: follow the system's language,
# named in itself, such as "System default: Deutsch".
settings-language-system = System default: { $language }
settings-language-note = Text fields type in the system's input language.
settings-appearance-system = System
settings-appearance-light = Light
settings-appearance-dark = Dark
settings-colors = Colors
settings-system-accent = Use the system accent color
settings-accent-picked = The color below seeds triib's colors.
# $theme is the name of the Omarchy desktop theme, such as Tokyo Night.
settings-accent-omarchy = From the Omarchy theme, { $theme }.
settings-accent-desktop = From the desktop's accent color.
settings-accent-none = The desktop has no accent color, so the color below is used.
settings-motion = Motion
settings-animations = Animations
settings-animations-note = Springs and slides as things change.
settings-animations-reduced = The desktop asks for reduced motion, so triib stays still.
settings-outside-control = Outside control
settings-allow-outside-control = Allow outside control
settings-allow-outside-control-note = Agents such as Claude Code can see and change your AVB network through triib --mcp. triib asks before each new agent.
# $agents is a list of agent names, such as claude-code.
settings-allowed-agents = Allowed: { $agents }
settings-forget-agents = Forget
settings-phones = Phones and tablets
settings-allow-phones = Allow phones and tablets
settings-allow-phones-note = The triib app on a phone or tablet can find this computer on your network, and see and change your AVB network through it. You pair each one once.
# $port is a number, such as 17221.
settings-phones-port = If a phone can't reach triib, let TCP port { $port } through this computer's firewall.
# $error is the system's own words.
settings-phones-failed = Phones can't reach triib: { $error }
# Takes a paired phone off the list, so it can't control triib any more.
settings-phone-remove = Remove
# Under an available update, on Linux: what installing it also restarts.
update-restarts-entities = Updating also restarts this computer's AVB entities, so their streams stop for a moment.
# Why Update and Restart is dimmed while a device takes new firmware.
update-held-firmware = A device is getting new firmware. Update once it's done.
settings-storage = Storage
settings-storage-presets = Presets folder
settings-storage-apply = Apply
settings-storage-choose = Choose…
# $file is where triib keeps its settings.
settings-storage-note = Presets already kept at an old place stay there; move them over to keep using them. triib's settings are saved in { $file }.
dialog-choose-presets = Choose the presets folder
settings-full-path = Use a full path, such as ~/Documents/triib.
# $path is a folder or file as typed or chosen.
settings-folder-missing = There is no folder { $path }. Create it first, or choose one.
settings-path-is-file = { $path } is a file, not a folder.
# $error is the system's reason.
settings-cannot-write = triib can't write in { $path }: { $error }.
app-file-dialog-failed = Could not show the file dialog: { $error }

## An agent asking to control triib

# $agent is the agent's name, such as Claude Code.
agent-prompt-title = Allow { $agent } to control triib?
agent-prompt-body = { $agent } asks to use triib's outside control: to see the entities on your network and change them, connecting streams and setting formats, clocks and names. You can turn outside control off in Settings.
agent-prompt-allow = Allow
agent-prompt-deny = Don't allow

## A phone asking to pair

# $phone is the phone's name, such as Dana's iPhone.
phone-prompt-title = Pair { $phone } with triib?
# $digits is a number of six digits that the phone shows too.
phone-prompt-body = { $phone } shows { $digits }. Pair it only if its digits are the same. It can then see your AVB network and connect streams. You can remove it in Settings.
phone-prompt-allow = Pair

common-cancel = Cancel
common-save = Save
# Shown for a name or text field an entity leaves empty.
common-not-set = Not set
common-unnamed = Unnamed
common-none = None
common-mac-address = MAC address
# Joins parts of a description, as in "enp6s0, up, hardware clock ptp0".
# Keep the quotes and braces; change only what is between the quotes, such
# as {"、"} in Japanese.
common-list-separator = {", "}

## Network interfaces
# A network interface of this computer, as the picker and status bar
# describe it: "enp6s0, 1 Gb/s, hardware clock".

interface-up = up
interface-link-down = link down
interface-wireless = wireless
# The interface's network adapter keeps time in hardware, which precise
# PTP timing needs.
interface-hardware-clock = hardware clock
# $clock is the clock's system name, such as ptp0.
interface-hardware-clock-named = hardware clock { $clock }
# A software interface, such as a bridge or a tunnel, not an adapter.
interface-virtual = virtual

## Toolbar

toolbar-choose-interface = Choose an interface
toolbar-interface = Network interface
toolbar-filter-interfaces = Filter interfaces
toolbar-hide-virtual = Hide virtual interfaces
toolbar-hide-wireless = Hide wireless interfaces
toolbar-hide-unclocked = Hide interfaces without a hardware clock
# The view of streams that can connect: talker outputs against listener
# inputs.
toolbar-connections = Connections
toolbar-network = Network
toolbar-entities = Entities
toolbar-rediscover = Ask every entity to announce itself
# The same button with Shift held: forgets every entity and what was kept
# of each, and reads them all again.
toolbar-rescan = Clear and rescan all entities
toolbar-search = Search entities and streams
toolbar-presets = Presets
toolbar-log = Log
toolbar-inspector = Inspector
toolbar-settings = Settings
toolbar-close-window = Close window

## The macOS menu bar, named as in macOS's own apps

menu-about = About triib
menu-settings = Settings…
menu-services = Services
menu-hide = Hide triib
menu-hide-others = Hide Others
menu-show-all = Show All
menu-quit = Quit triib
menu-file = File
menu-presets = Presets…
menu-close-window = Close Window
menu-edit = Edit
menu-cut = Cut
menu-copy = Copy
menu-paste = Paste
menu-select-all = Select All
menu-view = View
menu-full-screen = Enter Full Screen
menu-window = Window
menu-minimize = Minimize
menu-zoom = Zoom
menu-bring-all-to-front = Bring All to Front
menu-help = Help
menu-website = triib Website
menu-release-notes = Release Notes

## The network's state, in place of a view

state-no-interface = No interface
state-no-interface-note = Choose the interface on the AVB network to discover entities.
state-starting = Starting
# $interface is the network interface's system name, such as enp6s0.
state-starting-note = Opening { $interface }.
state-listening = Listening
state-listening-note = Entities on { $interface } appear here as they announce themselves.
state-permission-needed = Permission needed
state-npcap-needed = Npcap needed
state-get-npcap = Get Npcap
state-copy-command = Copy the command
state-permission-watch = triib carries on by itself once the command has run.
state-cannot-use = Cannot use { $interface }
state-try-again = Try again

## Entity list

entities-none-yet = No entities yet
entities-none-yet-note = Every entity on the network, with its roles, SR classes and clock.
entities-filter = Filter entities
entities-hide-others = Hide entities on other devices
entities-hide-controllers = Hide controllers
entities-hide-other-domains = Hide entities outside this computer's clock domain
entities-hidden = { $count ->
    [one] { $count } entity hidden
   *[other] { $count } entities hidden
}

## Inspector

inspector-title = Inspector
inspector-entity = Entity
inspector-streams = Streams
inspector-controls = Controls
inspector-diagnostics = Diagnostics
inspector-descriptors = Descriptors
inspector-select = Select an entity to see its details.
# $entity is an entity ID, such as 0xe8f60ae092200000.
inspector-offline = { $entity } is offline.
inspector-heard = It does not advertise: triib heard it in the commands it sent, and lists it until 5 minutes pass without one.
inspector-rename = Rename
inspector-name = Name
# Makes the entity show itself, such as by blinking a light.
inspector-identify = Identify
inspector-model-not-read = Its entity model is not read.
inspector-no-streams = No streams.
inspector-no-controls = No controls to show.
inspector-no-diagnostics = No interfaces or counters reported.
inspector-reading = Reading descriptors, { $count } so far.
# $reason says what went wrong.
inspector-read-failed = Could not read the entity model: { $reason }.

entity-section = Entity
entity-name = Name
# triib's controller on another computer, which has no name of its own.
entity-triib-controller = triib controller
# $host is the name of an entity on the same computer, such as Mac mini.
entity-triib-on = triib on { $host }
entity-triib-here = triib on this computer
# A controller that does not advertise, heard in its commands; $host as above.
entity-controller-on = Controller on { $host }
entity-controller-here = Controller on this computer
# $mac is its MAC address.
entity-controller-at = Controller at { $mac }
entity-group = Group
entity-product = Product
entity-firmware = Firmware
entity-serial-number = Serial number
entity-configuration = Configuration
# The configuration in use: its name, its number and how many there are.
entity-configuration-of = { $name } ({ $number } of { $count })
# A configuration by what it holds, where its entity gives several the same
# name: its audio channels each way, and its audio streams' channels.
entity-configuration-holds = { $inputs } in, { $outputs } out, { $channels } ch streams
# As above, its audio streams having different channel counts.
entity-configuration-holds-mixed = { $inputs } in, { $outputs } out
# A configuration not read yet.
entity-configuration-numbered = Configuration { $number }
entity-milan = Milan
# The clock the entity's audio runs on.
entity-media-clock = Media clock
entity-clock-domain = Clock domain
entity-sampling-rate = Sampling rate
# A clock source with no name, by its number.
clock-source-numbered = Source { $index }
# A sampling rate's pull, a factor the standard numbers, when it has no
# usual name.
rate-pull = pull { $pull }

# The most time a stream output's frames take through the network.
stream-format = Format
# An H.264 stream's picture size, as in 1920×1080.
stream-picture-size = Picture size
# A stream's ID, as in 0xd111e597f5440000.
stream-id = Stream ID
# The MAC address a stream is sent to.
stream-destination = Destination
stream-max-transit = Max transit time
# The listeners a talker counts for a stream output, as it keeps them.
stream-listeners = Listeners
# A listener the talker still counts that is not on the network.
stream-listener-gone = { $entity } input { $input }, not online
# Tells the talker the listener no longer takes the stream.
stream-disconnect-listener = Disconnect
# Shows a video stream's pictures at the bottom of the inspector.
stream-preview = Preview
# Ends a video stream's preview.
preview-stop = Stop
preview-waiting = Waiting for pictures
# How a previewed stream comes: pictures received, frames lost on the way, and pictures that came after they were due.
preview-counts = Pictures { $pictures }, frames lost { $lost }, late { $late }
# The preview could not run, and the reason the system gave.
preview-failed = No preview: { $reason }

avb-interfaces = AVB interfaces
avb-interface = Interface
avb-interface-clock-identity = Clock identity
# The clock all others on the network follow.
avb-interface-grandmaster = Grandmaster
# $grandmaster is a clock identity, $domain the gPTP domain's number.
avb-interface-grandmaster-domain = { $grandmaster }, domain { $domain }
# The time a frame takes over the link to the next device.
avb-interface-peer-delay = Peer delay
avb-interface-running = Running
avb-interface-none-reported = None reported
avb-interface-path = Path
avb-interface-own-grandmaster = Its own grandmaster
avb-interface-hops = { $count ->
    [one] { $count } hop from the grandmaster
   *[other] { $count } hops from the grandmaster
}
avb-interface-link-up = Link up
avb-interface-link-down = Link down
avb-interface-grandmaster-changes = Grandmaster changes
avb-interface-frames-sent = Frames sent
avb-interface-frames-received = Frames received
avb-interface-crc-errors = CRC errors

# The Descriptors tab: each descriptor with what matters most about it.
tree-firmware = Firmware { $version }
tree-descriptor-types = { $count ->
    [one] { $count } descriptor type
   *[other] { $count } descriptor types
}
tree-clock = Clock
# $kind is the kind of clock source and $location where it comes from,
# both as the standard names them, such as "Input stream, from Stream
# input 0".
tree-clock-source-from = { $kind }, from { $location } { $index }
tree-clock-domain-using = Using { $source }
tree-clusters = { $count ->
    [one] { $count } cluster
   *[other] { $count } clusters
}
tree-maps = { $count ->
    [one] { $count } map
   *[other] { $count } maps
}

# What an entity advertises of itself (ADP).
advert-not-advertised = Not advertised
advert-identity = Identity
advert-entity-id = Entity ID
advert-entity-model = Entity model
advert-roles = Roles
advert-talker = Talker
advert-listener = Listener
advert-clock = Clock
advert-gptp-domain = gPTP domain
advert-sr-classes = SR classes
# The indexes, in its entity model, of what the entity advertises.
advert-indexes = Entity model indexes
advert-identify-control = Identify control
advert-avb-interface = AVB interface
advert-advertising = Advertising
# How long the advertisement holds before the entity counts as gone.
advert-valid-time = Valid time
advert-available-index = Available index
advert-association = Association
advert-capabilities = Capabilities

## Status bar

status-entities = { $count ->
    [one] { $count } entity
   *[other] { $count } entities
}
status-not-discovering = Not discovering
status-discovering = Discovering
# $controller is triib's own entity ID on the network.
status-discovering-as = Discovering as { $controller }
status-stopped = Stopped by an error
status-alarm = Alarm
# $entity is an entity's name and $alarm what is wrong.
status-alarm-of = { $entity }: { $alarm }
# $alarm is the first alarm, $count how many more there are.
status-alarm-more = { $alarm } and { $count } more

## Descriptions of entities, shared by the views

# An entity's roles, as in "Talker 2, listener 2". Each is written as in
# the middle of a list; triib capitalizes the first. A talker sends
# streams and a listener receives them; $count is how many streams.
role-talker = talker { $count }
role-listener = listener { $count }
# An entity that controls others, as triib does.
role-controller = controller
role-none = no roles
# SR classes are traffic classes A and B; keep the letters.
classes-a-and-b = A and B
clock-no-gptp = No gPTP

# How far reading an entity's model got.
read-not-read = Not read
read-reading = Reading, { $count } so far
read-ready-unreadable = Ready, { $count } unreadable
read-ready-cached = Ready, from cache
read-ready = Ready
read-failed = Failed: { $reason }

# Milan support: "1.3, certified 1.3", "1.3, not certified" or "No".
milan-no = No
milan-before-1-3 = before 1.3
milan-certified = { $version }, certified { $certification }
milan-not-certified = { $version }, not certified

# Why an action did not work. $reason is a status the standard names, kept
# as it writes it, or one of the reasons below.
outcome-status = status { $status }
outcome-no-response = no response
outcome-not-possible = not possible
# $talker and $listener are streams, as in "Mac mini: Audio Output Stream 1".
outcome-connect = Could not connect { $talker } to { $listener }: { $reason }.
outcome-disconnect = Could not disconnect { $listener }: { $reason }.
outcome-disconnect-listener = Could not disconnect { $listener } from { $talker }: { $reason }.
outcome-identify = Could not identify { $entity }: { $reason }.
# $what is an entity or a stream, $name the name it was to get.
outcome-rename = Could not rename { $what } to "{ $name }": { $reason }.
outcome-rename-group = Could not rename { $entity }'s group to "{ $name }": { $reason }.
outcome-format-streaming = Could not change the format of { $stream }: it is streaming. Disconnect it first.
outcome-format = Could not change the format of { $stream }: { $reason }.
outcome-picture-size-streaming = Could not change the picture size of { $stream }: it is streaming. Disconnect it first.
outcome-picture-size = Could not change the picture size of { $stream }: { $reason }.
outcome-max-transit-time = Could not change the max transit time of { $stream }: { $reason }.
outcome-max-transit-time-streaming = Could not change the max transit time of { $stream }: it is streaming. Disconnect it first.
outcome-sampling-rate = Could not change the sampling rate of { $entity }: { $reason }.
outcome-clock-source = Could not change the clock source of { $entity }: { $reason }.
outcome-configuration = Could not change the configuration of { $entity }: { $reason }.
outcome-configuration-streaming = { $entity } keeps its configuration while its streams run: disconnect them first.
outcome-map = Could not map the channel on { $entity }: { $reason }.
outcome-unmap = Could not unmap the channel on { $entity }: { $reason }.
# $control is a control's name, such as Speaker Volume.
outcome-control = Could not set "{ $control }" on { $entity }: { $reason }.
outcome-control-numbered = Could not set control { $index } on { $entity }: { $reason }.

# A stream input's state: the talker's stream it is bound to, and how that
# goes. A reservation is the bandwidth the network sets aside for a stream.
stream-not-connected = Not connected
stream-from = From { $stream }
stream-from-receiving = From { $stream }, receiving
stream-from-waiting = From { $stream }, waiting for the talker
stream-from-failed = From { $stream }, the talker's reservation failed: { $reason }
# A stream output's state; $destination is a MAC address.
stream-sending-to = Sending to { $destination }

# Why reading an entity's model failed. $status is a status the standard
# names, kept as it writes it.
failure-no-response = it did not respond
failure-refused = it refused with { $status }
failure-malformed = its response did not decode
failure-on-this-computer = it runs on this computer; read it from another one

# Why a stream's reservation failed, by the MSRP failure codes of IEEE
# 802.1Q (35.2.2.8.7). A bridge is an AVB switch; the egress port is the
# port a stream leaves a bridge by.
msrp-failure-1 = insufficient bandwidth
msrp-failure-2 = insufficient bridge resources
msrp-failure-3 = insufficient bandwidth for the traffic class
msrp-failure-4 = stream ID in use by another talker
msrp-failure-5 = destination address already in use
msrp-failure-6 = pre-empted by a stream of higher rank
msrp-failure-7 = reported latency has changed
msrp-failure-8 = egress port is not AVB capable
msrp-failure-9 = use a different destination address
msrp-failure-10 = out of MSRP resources
msrp-failure-11 = out of MMRP resources
msrp-failure-12 = cannot store the destination address
msrp-failure-13 = priority is not an SR class priority
msrp-failure-14 = frames too large for the medium
msrp-failure-15 = fan-in port limit reached
msrp-failure-16 = first value changed for a registered stream
msrp-failure-17 = VLAN blocked on the egress port
msrp-failure-18 = VLAN tagging disabled on the egress port
msrp-failure-19 = SR class priority mismatch
msrp-failure-unknown = unknown reason
# $bridge is the MAC address of the bridge reporting the failure.
msrp-failure-at = { $reason }, at the bridge { $bridge }

## Entity list columns
# Headings of the entity list's columns; the others share the inspector's
# words.

column-vendor = Vendor
# The entity's own logo, and its vendor's, as images; also in the
# inspector.
column-entity-image = Entity image
column-vendor-image = Vendor image
column-model = Model
column-state = State
column-entity-model-id = Entity model ID
column-talker-streams = Talker streams
column-listener-streams = Listener streams
# Whether an entity runs AVB Lite, a profile of AVB for networks without
# AVB switches. Keep "AVB Lite" as written.
column-avb-lite = AVB Lite
# What an entity's talker streams take of its link.
column-egress = Egress
# Whether an entity's interface is a Wi-Fi station or access point, as the
# AVB Wireless profile has it.
column-wireless = Wireless

## Settings file

settings-no-place = There is nowhere to keep the settings: the home folder is not known.
# $path is the settings file and $error what went wrong, from the system.
settings-unusable = Could not use { $path }: { $error }.
settings-unsaved = Could not save { $path }: { $error }.

column-remove = Remove column
column-move-left = Move left
column-move-right = Move right
column-add = Add a column
# A share, as in "80.0%"; write the space or sign as the language does,
# such as "{ $value } %".
common-percent = { $value }%

## Network view
# The network map: bridges (AVB switches) and devices in their clock
# domains, gPTP or PTP, with the clock or the streams flowing along their
# wires. "gPTP" and "CRF" (media clock streams) stay as written.

netmap-empty = No network to show yet
netmap-empty-note = Entities appear here once they have been read and have said which clock domain they are in.
# What the map brings forward; $name is a device or bridge.
netmap-focus-clock-path = { $name }’s clock path
netmap-focus-streams = { $name }’s streams
# A button that stops bringing $what forward, such as "Showing Mac mini's
# streams".
netmap-showing = Showing { $what }
netmap-devices = { $count ->
    [one] { $count } device
   *[other] { $count } devices
}
netmap-bridges = { $count ->
    [one] { $count } bridge
   *[other] { $count } bridges
}
# The button over the network map that says how to read it.
netmap-help-toggle = How to read the map
# A stream with no name, by its number.
stream-numbered = Stream { $index }
# An AVB switch with no vendor known.
netmap-bridge = Bridge
# A bridge whose port is a Wi-Fi access point.
netmap-access-point = Access point
# A card standing in for the switches that take no part in AVB in front of
# devices that found no AVB bridge and fell back to AVB Lite.
netmap-plain-switch = Non-AVB switch
netmap-device = Device
netmap-this-computer = This computer
netmap-connected = Connected
# A talker offers the stream, but no listener has asked for it.
netmap-advertised = Advertised, no listener ready
netmap-advertised-unknown-domain = Advertised, no listener ready (the clock domain of { $listener } is not known)
netmap-failed-at = Reservation failed at { $bridge }: { $reason }
netmap-failed = Reservation failed: { $reason }
netmap-no-bridge-on = No bridge heard on { $interface }
netmap-cannot-listen-on = Cannot listen for gPTP on { $interface }
netmap-behind-plain-switch = Behind a non-AVB switch
netmap-on-this-computer = On this computer
netmap-path-not-reported = Path not reported
netmap-gptp-not-reported = gPTP not reported
# A gPTP domain's number. Also a label over its area, in capitals where the
# script has them.
netmap-domain = gPTP domain { $domain }
# A PTP domain's number, as devices running AVB Lite follow a grandmaster
# in it. Also a label over its area, in capitals where the script has them.
netmap-ptp-domain = PTP domain { $domain }
# Over the devices whose clock domain is not known, in capitals where the
# script has them; also on their cards.
netmap-domain-unknown = Domain not known
# In step with the grandmaster's clock: short for in sync.
netmap-synced = Sync
# The choice showing how the devices keep time, gPTP or PTP, over the map:
# synchronization, as short as the language allows.
netmap-sync = Sync
netmap-not-synced = No sync
netmap-triib-on = triib on { $interface }
# Streams passing through a bridge.
netmap-through-count = { $count } through
# Streams a device sends, receives, and that failed.
netmap-out = { $count } out
netmap-in = { $count } in
netmap-failed-count = { $count } failed
netmap-advertised-only = Advertised only
netmap-failed-state = Failed
# A stream in the details: its talker, its listener and its state.
netmap-stream-item = { $talker } → { $listener } · { $state }
# A talker says it sends a stream that no entity triib reads is bound to.
netmap-sending-unheard = Sending, with no known listener bound to it
# In place of a stream's listener, when none is known; also over a list of
# such streams.
netmap-no-listener = No known listener
netmap-apart-no-path = Its path was not reported; it follows grandmaster { $grandmaster }
netmap-apart-unreported = It has not reported its gPTP state
netmap-apart-no-neighbor = No bridge heard on this computer's interface
netmap-apart-cannot-listen = This computer cannot listen for gPTP on its interface
netmap-apart-plain-switch = This computer is behind a switch taking no part in AVB, and no device sharing it runs AVB Lite there, so it is in no domain
netmap-apart-on-this-computer = It runs on this computer; read it from another computer to see its gPTP state
# What the card for the switches that take no part in AVB stands for.
netmap-switch-state = Takes no part in AVB: it stands for the switches in front of the devices below, which found no AVB bridge and fell back to AVB Lite, following one PTP grandmaster
netmap-clock-tree = Clock tree
netmap-no-grandmaster = No grandmaster heard
netmap-grandmaster-is = Grandmaster: { $grandmaster }
netmap-needs-attention = Needs attention
netmap-nodes-below = Nodes below
netmap-bridges-below = Bridges below
netmap-clock-path = Clock path
netmap-hops = Hops from grandmaster
netmap-link-delay = Link delay
netmap-bridge-port = Bridge port
# How often the link went down.
netmap-link-drops = Link drops
netmap-synced-to-grandmaster = In sync with the grandmaster
netmap-host-no-gptp = No sync: this computer does not run gPTP
netmap-host-no-ptp = No sync: this computer does not follow this domain's grandmaster
netmap-link-no-gptp = No sync: gPTP does not run on its link
# In AVB Lite. $offset is a time such as "-72 µs".
netmap-ptp-offset-high = No sync: { $offset } from the grandmaster, past the 50 µs AVB Lite allows
netmap-ptp-no-offset = No sync: it has measured no offset from the grandmaster
netmap-audio = Audio
netmap-video = Video
netmap-media-clock-streams = Media clock streams
netmap-audio-streams = Audio streams
netmap-video-streams = Video streams
# Streams bound to a talker.
netmap-bound = { $count } bound
netmap-flowing = Flowing
netmap-advertised-state = Advertised
netmap-media-clock-stream = Media clock stream
netmap-audio-stream = Audio stream
# As far as a stream that is not flowing gets.
netmap-reaches = Reaches
netmap-passing-count = { $count ->
    [one] { $count } stream passing through
   *[other] { $count } streams passing through
}
netmap-through = Through
netmap-passing-through = Passing through
netmap-sending = Sending
netmap-receiving = Receiving
netmap-problems = Problems
netmap-help-clock = The clock flows from the grandmaster through each bridge to every node on the tree. A broken gray line is a link gPTP does not run on. Click a device or its wire to inspect its clock path; click the background to clear.
netmap-help-domains = Each area is a clock domain. In a gPTP domain the clock passes from the grandmaster down through the AVB bridges. In a PTP domain the devices run AVB Lite and follow their grandmaster end to end, in sync within 50 µs; a dashed card stands for the switches taking no part in AVB that some of them fell back to AVB Lite behind. A device that shares its domain with no other has an area of its own.
netmap-help-media-clock = Media clock (CRF) streams only, drawn the same way as audio: a wire for each stream's frames on each link, colored by talker. Click a wire to inspect its stream, or a device to see its streams; click the background to clear.
netmap-help-video = Video streams only, drawn the same way as audio: a wire for each stream's frames on each link, colored by talker. Click a wire to inspect its stream, or a device to see its streams; click the background to clear.
netmap-help-audio = Each wire is a stream's frames on a link, entering and leaving every bridge it crosses. A multicast stream has one wire as far as its listeners' paths run together and branches where they part; a unicast stream, as AVB Lite can send, has a wire of its own from the talker to each listener. Color is by talker: each talker has a hue, and each of its streams is a shade of it on every branch. Moving dots mean audio is flowing, even from a talker sending with no known listener; a still red line is a failed reservation and a still gray line is advertised with no listener ready; both stop where the reservation stops. Devices in the middle column connect straight to the grandmaster's bridge. Click a wire to inspect its stream, a shared wire to see all its listeners, or a device to see its streams; click the background to clear.

## Connections
# The matrix of talker stream outputs against listener stream inputs, where
# a click on a cell binds an input to an output. Stream formats such as
# "48k 8ch" or "48k CRF" stay as written.

matrix-nothing-shown = No streams to show
matrix-nothing-shown-note = Change the search or the filters to see more streams.
matrix-empty = No streams to connect
matrix-empty-note = Talker streams and listener streams meet here once entities with them have been read.
matrix-all-streams = All streams
matrix-filter = Filter streams
matrix-hide-unconnectable = Hide streams that cannot connect
matrix-hide-lite = Hide entities running AVB Lite
matrix-hide-wireless = Hide wireless entities
matrix-hidden = { $count ->
    [one] { $count } stream hidden
   *[other] { $count } streams hidden
}
matrix-own = An entity's outputs do not connect to its own inputs.
matrix-working = Working on it.
matrix-waiting-change = Waiting for the last change to this input.
matrix-connected = Connected and receiving. Click to disconnect.
# Bound: the input is set to take the talker's stream.
matrix-bound-waiting = Bound, waiting for the talker's stream. Click to disconnect.
matrix-bound-failed = Bound, but the talker's reservation failed: { $reason }. Click to disconnect.
# $sent is the format the talker sends and $set the input's, such as
# "48k 8ch".
matrix-bound-formats-differ = Bound, but the formats differ: the talker sends { $sent }, the input is set to { $set }. Click to disconnect.
matrix-formats-match = Formats match ({ $format }). Click to connect.
matrix-format-must-change = The input takes { $sent } but is set to { $set }, so it may not play until its format changes. Click to choose a format.
# The menu a click on such a cell opens: the talker's format, which only
# the input changes to, then other formats both ends take, which both
# change to, each connecting once set; then connecting as they are.
matrix-format-input = Change the input to
matrix-format-both = Change both to
matrix-format-talker-busy = The talker streams to other listeners, so its format stays.
matrix-format-anyway = Connect without changing formats
matrix-incompatible = The input does not take { $sent }. It is set to { $set }.
format-samples-per-frame = { $count ->
    [one] { $format } ({ $count } sample per frame)
   *[other] { $format } ({ $count } samples per frame)
}
matrix-other-domain = They keep time in different clock domains, so no stream can pass between them.
# An entity's row or column folded into one cell.
matrix-group-none = Not connected. Expand to connect streams one by one.
matrix-group-connected = { $count } connected. Expand to see each one.
matrix-outputs-expand = { $count ->
    [one] { $count } stream output. Click the arrow to expand, the name to inspect it.
   *[other] { $count } stream outputs. Click the arrow to expand, the name to inspect it.
}
matrix-outputs-collapse = { $count ->
    [one] { $count } stream output. Click the arrow to collapse, the name to inspect it.
   *[other] { $count } stream outputs. Click the arrow to collapse, the name to inspect it.
}
matrix-inputs-expand = { $count ->
    [one] { $count } stream input. Click the arrow to expand, the name to inspect it.
   *[other] { $count } stream inputs. Click the arrow to expand, the name to inspect it.
}
matrix-inputs-collapse = { $count ->
    [one] { $count } stream input. Click the arrow to collapse, the name to inspect it.
   *[other] { $count } stream inputs. Click the arrow to collapse, the name to inspect it.
}
# $detail is the stream's format and state, $entity its entity's name.
matrix-stream-inspect = { $detail } Click to inspect { $entity }.
matrix-point = Point at a cell
# Follows "Point at a cell" on the same line.
matrix-point-note = to see its talker and listener and whether their formats meet.
matrix-legend-waiting = Bound, waiting for the stream
matrix-legend-trouble = Bound, something is wrong
matrix-legend-open = Can connect
matrix-legend-change = Input format must change first
matrix-legend-incompatible = Formats cannot meet
matrix-legend-other-domain = Other clock domain
# Over the matrix's corner: which way each side runs.
matrix-talker-outputs = Talker outputs
matrix-listener-inputs = Listener inputs

# Sets thousands apart in counts, as in 1,204,331. Keep the quotes and
# braces; change only what is between the quotes, such as {"."} or {" "}.
common-thousands-separator = {","}

## Diagnostics
# What each clock domain and stream counted since the entity started. Each
# fact is written as in the middle of a list; triib capitalizes the first.
# $count picks the words; $number is the same count with thousands set
# apart, to show. Exact matches such as [2] may be dropped where the
# language has no word like "twice".

diag-since-start = Counted since the entity started.
diag-stream-input = Stream input
diag-stream-output = Stream output
# A clock domain locked to its clock source.
diag-locked = { $count ->
    [0] not locked
    [1] locked once
    [2] locked twice
   *[other] locked { $number } times
}
diag-lost-lock = { $count ->
    [0] not lost lock
    [1] lost lock once
    [2] lost lock twice
   *[other] lost lock { $number } times
}
diag-frames-in = { $count ->
    [one] { $number } frame in
   *[other] { $number } frames in
}
diag-frames-out = { $count ->
    [one] { $number } frame out
   *[other] { $number } frames out
}
# The stream input locked to the media clock its stream carries.
diag-media-locked = { $count ->
    [0] not media locked
    [1] media locked once
    [2] media locked twice
   *[other] media locked { $number } times
}
diag-lost-media-lock = { $count ->
    [0] not lost media lock
    [1] lost media lock once
    [2] lost media lock twice
   *[other] lost media lock { $number } times
}
diag-interrupted = { $count ->
    [0] not interrupted
    [1] interrupted once
    [2] interrupted twice
   *[other] interrupted { $number } times
}
diag-out-of-sequence = { $count ->
    [one] { $number } frame out of sequence
   *[other] { $number } frames out of sequence
}
diag-media-resets = { $count ->
    [one] { $number } media reset
   *[other] { $number } media resets
}
diag-timestamps-uncertain = { $count ->
    [0] timestamps not uncertain
    [1] timestamps uncertain once
    [2] timestamps uncertain twice
   *[other] timestamps uncertain { $number } times
}
diag-no-timestamp = { $count ->
    [one] { $number } frame without a timestamp
   *[other] { $number } frames without a timestamp
}
diag-unsupported-format = { $count ->
    [one] { $number } frame in an unsupported format
   *[other] { $number } frames in an unsupported format
}
# Frames that came after, or before, the time they were to play.
diag-late = { $count ->
    [one] { $number } frame late
   *[other] { $number } frames late
}
diag-early = { $count ->
    [one] { $number } frame early
   *[other] { $number } frames early
}
diag-started = { $count ->
    [0] not started
    [1] started once
    [2] started twice
   *[other] started { $number } times
}
diag-stopped = { $count ->
    [0] not stopped
    [1] stopped once
    [2] stopped twice
   *[other] stopped { $number } times
}
diag-reservation-failed = the talker's reservation failed: { $reason }
# The latency the stream gathered on its way through the network.
diag-latency = { $microseconds } µs accumulated latency

## AVB Lite
# AVB Lite is a profile of AVB for networks without AVB switches; keep
# "AVB Lite", "AVB", "PTP", "gPTP" and "VLAN" as written. An entity falls
# back to AVB Lite when it finds no AVB bridge (AVB switch) on its link.

# How an entity runs, in the entity list.
lite-active = Active
lite-active-untagged = Active, untagged
# $vlan is the number of the VLAN its streams use.
lite-active-vlan = Active, VLAN { $vlan }
lite-capable = Capable
lite-mode = Mode
lite-mode-capable = AVB (AVB Lite capable)
# Why the entity fell back to AVB Lite, after "Because".
lite-because = Because
lite-fallback-none = no reason given
lite-fallback-endpoint = another endpoint's declaration came through, so no AVB bridge is between them
lite-fallback-unanswered = nine peer delay requests went unanswered
lite-fallback-responders = two or more answered one peer delay request, so the switch is not an AVB bridge
lite-fallback-configured = the operator or a controller set it
lite-fallback-other = a reason the profile does not name
lite-other-profile = Another profile
# $profile is a PTP profile, such as "gPTP (802.1AS)", and $domain its
# domain number.
lite-ptp-domain = { $profile }, domain { $domain }
# How far the entity's clock is from the grandmaster's.
lite-offset = Offset
lite-offset-from = { $offset } from { $grandmaster }
lite-media-vlan = Media VLAN
# Streams sent without a VLAN tag.
lite-untagged = Untagged
lite-unicast = Unicast
# A talker sends each stream to up to $count listeners one by one, then to
# all at once.
lite-fanout = { $count ->
    [one] Up to { $count } listener a stream, then multicast
   *[other] Up to { $count } listeners a stream, then multicast
}
lite-link = Link
lite-bandwidth = Bandwidth
# $used and $link are rates such as "16.5 Mb/s", $share a share such as
# "1.7%".
lite-egress-of = { $used } of { $link }, { $share }
lite-egress-of-assumed = { $used } of { $link }, { $share }, a gigabit link assumed
lite-egress-reported = As the entity counts its admitted streams.
lite-egress-worked-out = From the formats of its connected stream outputs.
# Alarms. $offset is a time such as "-72 µs".
lite-alarm-offset = PTP offset { $offset }, past the 50 µs AVB Lite allows
# $share is how much of the link streams take, $limit the most they may.
lite-alarm-egress = Egress at { $share } of the link, past the { $limit } streams may take

## AVB Wireless
# AVB Wireless is a profile of AVB for one Wi-Fi hop: an access point that
# is an AVB bridge on its wired port, and stations that are talkers and
# listeners. Keep "AVB", "FTM", "TM", "BSSID", "asCapable", "Wi-Fi",
# "802.1AS", "Mode A", "Mode B" and "Class A" as written.

# A Wi-Fi interface's role.
wireless-station = Station
wireless-access-point = Access point
wireless-role = Role
# How a station gets the grandmaster's time: 802.1AS over Fine Timing
# Measurement or Timing Measurement frames, or the time the access point
# puts in its beacons.
wireless-mode = Mode
wireless-time = Time
wireless-mode-a-ftm = Mode A, 802.1AS over FTM
wireless-mode-a-tm = Mode A, 802.1AS over TM
wireless-mode-b = Mode B, from beacons
wireless-no-time = No time
wireless-other-mode = A mode the profile does not name
# How a station's time holds: locked to the access point, keeping time on
# its own after losing it, or not locked.
wireless-locked = Locked
wireless-holdover = Holding over
wireless-not-locked = Not locked
# A Wi-Fi interface in the entity list: a station and how its time holds,
# or an access point and how many stations it has.
wireless-row-locked = Station, locked
wireless-row-holdover = Station, holding over
wireless-row-not-locked = Station, not locked
wireless-row-access-point = { $count ->
    [one] Access point, { $count } station
   *[other] Access point, { $count } stations
}
wireless-link = Link
wireless-channel = channel { $channel }
wireless-not-known = Not known
# The strength of the access point's signal at the station.
wireless-signal = Signal
# The rate the station sends at.
wireless-rate = Rate
# $share is a share such as "98%".
wireless-ftm-valid = { $share } valid
# The round trip time of the last measurement; $rtt is a time such as
# "42 ns".
wireless-rtt = round trip { $rtt }
wireless-bursts = { $count ->
    [one] bursts of { $count } frame
   *[other] bursts of { $count } frames
}
# Why the station's link is not an 802.1AS link; $reason is one of the
# reasons below.
wireless-not-as-capable = FALSE, { $reason }
wireless-reason-bursts = the access point grants FTM bursts of other than three or two frames
wireless-reason-measurement = neither FTM nor TM with the access point
wireless-reason-signaling = no gPTP-capable Signaling from the access point
wireless-reason-other = a reason the profile does not name
# The station's own estimate of how far its clock is off.
wireless-servo = Servo error
wireless-stations = Stations
wireless-station-count = { $count ->
    [one] { $count } station
   *[other] { $count } stations
}
# A station that cannot measure with FTM.
wireless-no-ftm = without FTM
# Listeners the access point does not serve, past its unicast limit.
wireless-unserved = Listeners not served
# The frames a second the access point can send on Wi-Fi, and how many its
# streams take, each listener's own copy counted.
wireless-frame-budget = Frame budget
wireless-frame-use = { $used } of { $budget } frames a second
wireless-stream-frames = Stream frames
# What the access point did with stream frames: sent to each station on
# its own, found no listener for, dropped, and gave back their address.
wireless-frames-of = { $readdressed } to stations, { $unmapped } without a listener, { $dropped } dropped, { $restored } from stations
wireless-class-a-allowed = Allowed
wireless-class-a-not-allowed = Not allowed
# Alarms.
wireless-alarm-not-locked = Wi-Fi time not locked to the access point
wireless-alarm-holdover = Wi-Fi time holding over, lost from the access point
wireless-alarm-unserved = { $count ->
    [one] { $count } listener on the Wi-Fi port not served, past the unicast limit
   *[other] { $count } listeners on the Wi-Fi port not served, past the unicast limit
}

## Firmware updates, in the inspector: an entity's firmware images, each a
## memory object it takes new firmware in, such as "Firmware" and
## "Coprocessor firmware" named by the device

firmware-section = Firmware updates
firmware-image = Firmware
firmware-takes = Up to { $size }
firmware-update = Update from a file…
firmware-stop = Stop the update
firmware-dismiss = Clear
firmware-choose-title = Choose the file for { $image }
firmware-read-failed = Could not read { $file }: { $error }
firmware-empty = { $file } is empty.
firmware-too-large = { $file } is { $size }, more than the { $most } that "{ $image }" takes.
firmware-no-network = triib is not on the network.
firmware-busy = An update to it is under way.
firmware-size-mb = { $size } MB
firmware-size-kb = { $size } KB
firmware-starting = Starting with { $file }…
firmware-sending = Sending { $file }: { $percent }%
firmware-stopping = Stopping…
firmware-storing-percent = Storing: { $percent }%
firmware-storing = Storing…
firmware-restarting = Stored. Restarting…
firmware-updated = Updated with { $file }
firmware-checking = Updated with { $file }. Checking that it keeps it…
firmware-went-back = It went back to the firmware it had, { $version }: the new firmware did not keep running.
firmware-came-back-other = It came back running { $version }, not the new firmware.
firmware-stopped = Stopped. It keeps the firmware it had.
firmware-failed-size = The file is larger than it takes.
firmware-failed-locked = Another controller has it locked.
firmware-failed-no-response = It stopped answering.
firmware-failed-gone = It went offline.
firmware-failed = Could not update: { $reason }.
firmware-failed-write = It refused the file at byte { $offset }: { $reason }.
firmware-failed-rejected = It checked the file and refused it. It keeps the firmware it had.
firmware-failed-no-status = It did not say whether it stored the file.
firmware-confirm-title = Update the firmware?
firmware-confirm-body = { $entity } will take { $file } ({ $size }) as its "{ $image }", then restart on it. Its firmware now: { $version }. Its streams stop until it is back, so keep it powered and connected.
firmware-confirm-cancel = Cancel
firmware-confirm-update = Update
firmware-confirm-anyway = Update anyway
firmware-file = The file is { $project } { $version } for { $chip }, ELF { $elf }.
firmware-confirm-coprocessor = A coprocessor may keep no copy of the firmware it had: if this file does not run, recovering the device can take a cable. Send only a file tested on this device.
firmware-doubt-coprocessor = This file is a coprocessor's, and "{ $image }" is not.
firmware-doubt-not-coprocessor = This file does not look like a coprocessor's, and "{ $image }" is one.
firmware-doubt-learned = Last time, "{ $image }" took { $project } for { $chip }.
firmware-doubt-other = This file is like the one "{ $image }" took last time.
firmware-unsigned = The file is not signed: a device that checks signatures refuses it.
firmware-runs-already = It runs this file already.

## Device log
# The log a device keeps for controllers to read, such as an ESP32 board's
# console, and the crash dump it keeps after a crash. A boot is one run of
# the device from its start; ESP-IDF's reset reasons (PANIC, BROWNOUT and
# such) stay as written.

device-log-section = Device log
device-log-log = Log
device-log-show = Show the log
device-log-title = { $entity }'s log
device-log-following = Following
device-log-paused = Paused
device-log-away = Offline
device-log-copy = Copy
device-log-save = Save…
device-log-empty = The device's log appears here as it is read.
# $boot is the boot's ID in hex, $seconds how long the device had run.
device-log-boot = Boot { $boot }, up { $seconds } s
# Follows device-log-boot. $reason is ESP-IDF's name and number, such as PANIC (4).
device-log-boot-reason = , reset { $reason }
# Follows device-log-boot: boots that began after a panic, a watchdog or a brownout.
device-log-boot-resets = { $count ->
    [one] , { $count } unexpected reset
   *[other] , { $count } unexpected resets
}
device-log-restarted = The device restarted.
device-log-lost = { $count ->
    [one] { $count } byte lost, written faster than read.
   *[other] { $count } bytes lost, written faster than read.
}
device-log-dropped = { $count ->
    [one] The device dropped { $count } line.
   *[other] The device dropped { $count } lines.
}
device-log-went-away = The device went offline.
device-log-came-back = The device is back.
device-log-save-title = Save { $entity }'s log
device-log-saved = Saved to { $path }
device-log-save-failed = Could not save to { $path }: { $error }
device-log-crash = Crash dump
device-log-crash-kept = { $size ->
    [one] { $size } byte
   *[other] { $size } bytes
}
device-log-crash-empty = None
device-log-crash-starting = Reading…
device-log-crash-reading = Reading: { $done } of { $total } bytes
device-log-crash-saved = Saved { $size } bytes to { $path }
device-log-crash-erasing = Erasing…
device-log-crash-erased = Erased
device-log-crash-none = It keeps no crash dump.
device-log-crash-busy = Another crash dump is being read.
device-log-crash-save = Save to a file…
device-log-crash-save-title = Save { $entity }'s crash dump
device-log-crash-erase = Erase
device-log-erase-title = Erase the crash dump?
device-log-erase-body = { $entity } will no longer keep the crash dump it holds. Save it first to look into the crash.
device-log-erase-cancel = Cancel
device-log-erase-confirm = Erase
device-log-network-stopped = triib's network stopped.

## Log
# The ATDECC frames triib sends and hears. Each frame's summary stays in the
# standards' words, as packet analyzers show them; ADP, AECP and ACMP are
# protocol names.

log-all = All
log-warnings = Warnings
log-pause = Pause
log-resume = Resume
log-clear = Clear
log-empty = Every ATDECC frame triib sends and hears appears here, newest first.
log-none-match = No frame kept matches the filter.
log-frames = { $count ->
    [one] { $count } frame
   *[other] { $count } frames
}
# Frames the filter shows, of all kept.
log-shown-of = { $shown } of { $all } frames
# Which way a frame went: sent by triib, or heard from the network.
log-sent = Sent
log-heard = Heard
log-not-decoded = Not decoded
# control_data_length is a field of the frame; keep it as written.
log-warning-short = Its control_data_length claims { $missing } octets past the end of the frame.
# $error says what does not decode, in the standard's words.
log-warning-undecodable = It does not decode: { $error }.
log-warning-long-acmp = It is in the long ACMP form, which a Milan entity may not send (Milan 1.3, 5.5.2.2).

## Channel mappings
# How an entity's audio channels map to the channels of its streams. A
# cluster is a group of the entity's own audio channels, as IEEE 1722.1
# names it; a stream port joins streams to clusters.

mapping-section = Channel mappings
mapping-inputs = Inputs
mapping-outputs = Outputs
mapping-port = port { $number }
# Mappings the entity sets itself, which a controller cannot change.
mapping-fixed = fixed
mapping-not-read = Not read yet.
mapping-no-clusters = No clusters.
mapping-no-streams = No audio streams.
mapping-none = No mappings.
mapping-not-mapped = Not mapped
mapping-cluster-numbered = Cluster { $index }

## Presets
# A preset keeps the network's settings and connections, to bring back
# later.

presets-note = A preset keeps each entity's clock sources, sampling rates, stream formats, controls and connections. Recalling it changes what differs.
presets-none = No presets saved yet.
presets-connections = { $count ->
    [one] { $count } connection
   *[other] { $count } connections
}
presets-recall = Recall
presets-delete = Delete
presets-no-place = There is nowhere to keep presets: the home folder is not known.
presets-undeletable = Could not delete { $path }: { $error }.
# $name is the preset's name.
presets-saved = { $count ->
    [one] Saved "{ $name }" with { $count } entity.
   *[other] Saved "{ $name }" with { $count } entities.
}
presets-nothing-differs = Nothing differs from "{ $name }".
presets-recalling = { $count ->
    [one] Recalling "{ $name }": { $count } change.
   *[other] Recalling "{ $name }": { $count } changes.
}
# $report is one of the two above; $missing lists the entities the preset
# holds that are not on the network or not read yet.
presets-missing = { $report } Not here or not read: { $missing }.
# $locked lists this computer's entities another controller has locked,
# which take the preset's changes once it lets them go.
presets-locked = Locked by another controller: { $locked }. What the preset changes there applies once the lock is released.
presets-deleted = Deleted "{ $name }".
# Follows presets-note where this computer can run entities of its own
# of its own.
presets-host-note = It also keeps this computer's own entities, and starts them again on recall.
# Beside the counts of entities and connections in a preset's row.
presets-host-endpoints = { $count } on this computer
# While a recalled preset waits for this computer's endpoints to start.
presets-starting-host = Starting this computer's entities for "{ $name }"; the rest follows once they are back.

## Controls
# An entity's CONTROL descriptors, such as gain or mute.

control-numbered = Control { $index }
control-not-shown = Not shown here
# A choice of a selector control that has no name.
control-option = Option { $number }

## Network errors

network-permission = triib needs permission to send and receive raw Ethernet frames.
network-needs-npcap = triib needs Npcap to send and receive raw Ethernet frames.
network-npcap-administrators = Npcap lets only administrators send and receive raw Ethernet frames. Run triib as administrator, or install Npcap again without its administrators only option.

# A stream's format, such as "48k 8ch", and a stream input's state.
matrix-stream-format = { $format }.
matrix-stream-format-state = { $format }. { $state }.

# The mark between a number's whole part and its fraction, as in 44.1 kHz.
# Keep the quotes and braces; change only what is between them, such as
# {","}.
common-decimal-separator = {"."}

## This computer's own entities

# This computer as an entity with stream outputs and inputs.
host-add-entity = Add entity
host-new-entity = Host entity { $number }
host-failed = Could not add it to this computer: { $reason }
host-needs-clock = This computer's own entities need a wired interface with a PTP hardware clock
host-no-endpointd = This computer's own entities need avb-endpointd, which is not installed
host-gptpd-silent = gptpd does not answer, so this computer's streams cannot keep gPTP time
# What one of this computer's entities, just added, waits on before triib
# hears it on the network, and what avb-endpointd is setting up. gptpd
# and ptp4l are programs; keep their names as written.
host-starting = Starting
host-starting-entity = Starting { $name }
host-setting-up = Setting up { $interface } for AVB
host-no-link = No link on { $interface }
host-starting-gptpd = Starting gptpd
host-no-gptpd = gptpd is not installed, so this computer's streams cannot keep gPTP time. Install gptpd, from triib's or plaa's releases.
host-gptpd-refused = Another PTP program, such as a ptp4l run by hand, runs on { $interface }, so gptpd will not start
host-waiting-network = Waiting for the network
# Another user's avb-endpointd, or root's, runs this computer's entities
# on the interface; this user's cannot run beside it.
host-elsewhere = avb-endpointd runs on { $interface } for another user or as root, so this computer's entities run there, not here
# MSRP and MVRP are protocols that reserve bandwidth and VLANs; keep them as
# written. Another program on this computer runs them on the same port.
host-foreign-mrp = Another program declares MSRP or MVRP on { $interface } from this computer's address, which can withdraw what this computer's streams need
host-alarm-foreign-mrp = Another program on this computer declares MSRP or MVRP on { $interface }
host-state = State
host-streaming = Streaming
host-waiting = Waiting for a listener
host-listening = Listening
host-bound = Bound, waiting for the talker
host-unbound = Not bound
host-audio-from = Audio from
host-audio-to = Audio to
host-channels = Channels
# One of an entity's streams with an audio device of its own on this
# computer, which apps play into or record from.
host-virtual-device = Virtual device
host-add-stream = Add stream
host-add-audio-input = Audio input
host-add-audio-output = Audio output
host-add-clock-input = Media clock input
host-add-clock-output = Media clock output
host-remove-stream = Remove stream
host-silence = Silence
host-tone = Test tone
host-nowhere = Nowhere
host-default-device = Default device
host-remove = Remove from this computer

## The Mac's own AVB entity, which macOS runs

# The Core Audio device macOS makes of the Mac's own entity.
mac-audio-device = Audio device
mac-no-audio-device = None while no stream is connected
mac-entity-note = macOS runs this entity. While one of its streams is connected, macOS makes the audio device apps play into and record from, with as many channels each way as the configuration sets.
# Audio MIDI Setup is the macOS app's name.
mac-open-audio-midi-setup = Open Audio MIDI Setup
# $interface is a network interface, such as en0.
mac-avb-off = AVB is off on { $interface }, so this Mac has no AVB entity of its own. Turn it on in Audio MIDI Setup's Network Device Browser.
# The Mac App Store's triib, which takes AVB's control messages from
# macOS while it is open. $interface is a network interface, such as en0.
mac-avb-held = While triib is open, this Mac's own AVB on { $interface } doesn't answer other controllers.
# A Mac's AVB entity receiving a stream while it keeps its own clock,
# which leaves silent gaps in what it plays. $clock is a clock source's
# name, such as Mac System Clock.
mac-alarm-own-clock = Drops audio it receives while it follows { $clock }
# A button making it follow the stream's clock instead. $source is a
# clock source's name, such as Audio Input Stream 1.
mac-follow-clock = Follow { $source }

## Listening on this computer to the Mac's own entity

listen-section = Listen
listen-start = Listen
listen-stop = Stop listening
# What the Mac's entity receives, or sends on one of its output streams.
listen-source = Listens to
listen-received = What it receives
# $number is the output stream, from 1; $channels its channels.
listen-sent = What it sends on stream { $number } ({ $channels } ch)
# Under the source picker, on a Mac before macOS 14.2, which lacks the tap
# that hearing what the Mac sends takes; also the monitor's status then.
listen-sent-needs-macos = Listening to what this Mac sends takes macOS 14.2 or later.
listen-channels = Channels
listen-channel = Channel { $number }
# Two channels listened to as a pair, such as Channels 1–2.
listen-channel-pair = Channels { $first }–{ $last }
listen-output = Output
listen-default-output = Default output
listen-gain = Gain
# $db is signed, such as +6 or -12.
listen-gain-db = { $db } dB
listen-starting = Starting…
# $device is an audio device, such as Mac mini:Ethernet.
listen-waiting-input = Waiting for { $device }, which macOS makes while one of the entity's streams is connected.
listen-waiting-output = Waiting for { $device }.
# $db is the loudest level in the last second, such as -12.
listen-playing = Playing, peaking at { $db } dB
listen-playing-silent = Playing, silent
