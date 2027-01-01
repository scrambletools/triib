# triib's interface text in Danish.

## Language

language-name = Dansk

## Common

common-close = Luk
common-more = Mere
common-keep-toolbar-shown = Vis altid værktøjslinjen
common-auto-hide-toolbar = Skjul værktøjslinjen automatisk

## Settings

settings-title = Indstillinger
settings-general = Generelt
settings-appearance = Udseende
settings-language = Sprog
settings-language-system = Systemstandard: { $language }
settings-language-note = Tekstfelter skriver på systemets inputsprog.
settings-appearance-system = System
settings-appearance-light = Lyst
settings-appearance-dark = Mørkt
settings-colors = Farver
settings-system-accent = Brug systemets accentfarve
settings-accent-picked = Farven nedenfor danner grundlag for farverne i triib.
settings-accent-omarchy = Fra Omarchy-temaet, { $theme }.
settings-accent-desktop = Fra skrivebordets accentfarve.
settings-accent-none = Skrivebordet har ingen accentfarve, så farven nedenfor bruges.
settings-motion = Bevægelse
settings-animations = Animationer
settings-animations-note = Fjedrende og glidende overgange, når noget ændrer sig.
settings-animations-reduced = Skrivebordet beder om mindre bevægelse, så triib holder sig i ro.
settings-outside-control = Ekstern styring
settings-allow-outside-control = Tillad ekstern styring
settings-allow-outside-control-note = Agenter som Claude Code kan se og ændre dit AVB-netværk via triib --mcp. triib spørger før hver ny agent.
settings-allowed-agents = Tilladt: { $agents }
settings-forget-agents = Glem
settings-phones = Telefoner og tablets
settings-allow-phones = Tillad telefoner og tablets
settings-allow-phones-note = triib-appen på en telefon eller tablet kan finde denne computer på dit netværk og se og ændre dit AVB-netværk gennem den. Du parrer hver enhed én gang.
settings-phones-port = Hvis en telefon ikke kan få forbindelse til triib, så tillad TCP-port { $port } i denne computers firewall.
settings-phones-failed = Telefoner kan ikke få forbindelse til triib: { $error }
settings-phone-remove = Fjern
update-restarts-entities = Opdateringen genstarter også denne computers AVB-entiteter, så deres streams stopper et øjeblik.
update-held-firmware = En enhed får ny firmware lige nu. Opdater, når det er færdigt.
settings-storage = Lagring
settings-storage-presets = Mappe til presets
settings-storage-apply = Anvend
settings-storage-choose = Vælg…
settings-storage-note = Presets, der allerede ligger et gammelt sted, bliver der; flyt dem, hvis du vil bruge dem fortsat. Indstillingerne for triib gemmes i { $file }.
dialog-choose-presets = Vælg mappen til presets
settings-full-path = Brug en fuld sti, f.eks. ~/Documents/triib.
settings-folder-missing = Mappen { $path } findes ikke. Opret den først, eller vælg en.
settings-path-is-file = { $path } er en fil, ikke en mappe.
settings-cannot-write = triib kan ikke skrive i { $path }: { $error }.
app-file-dialog-failed = Fildialogen kunne ikke vises: { $error }
agent-prompt-title = Vil du give { $agent } lov til at styre triib?
agent-prompt-body = { $agent } beder om at bruge ekstern styring af triib: at se entiteterne på dit netværk og ændre dem, forbinde streams og indstille formater, clocks og navne. Du kan slå ekstern styring fra i Indstillinger.
agent-prompt-allow = Tillad
agent-prompt-deny = Tillad ikke

phone-prompt-title = Vil du parre { $phone } med triib?
phone-prompt-body = { $phone } viser { $digits }. Par den kun, hvis cifrene er de samme. Den kan derefter se dit AVB-netværk og forbinde streams. Du kan fjerne den i Indstillinger.
phone-prompt-allow = Par

common-cancel = Annuller
common-save = Gem
common-not-set = Ikke angivet
common-unnamed = Unavngivet
common-none = Ingen
common-mac-address = MAC-adresse
common-list-separator = {", "}

## Network interfaces

interface-up = aktivt
interface-link-down = link nede
interface-wireless = trådløst
interface-hardware-clock = hardwareclock
interface-hardware-clock-named = hardwareclock { $clock }
interface-virtual = virtuelt

## Toolbar

toolbar-choose-interface = Vælg et interface
toolbar-interface = Netværksinterface
toolbar-filter-interfaces = Filtrér interfaces
toolbar-hide-virtual = Skjul virtuelle interfaces
toolbar-hide-wireless = Skjul trådløse interfaces
toolbar-hide-unclocked = Skjul interfaces uden hardwareclock
toolbar-connections = Forbindelser
toolbar-network = Netværk
toolbar-entities = Entiteter
toolbar-rediscover = Bed alle entiteter om at annoncere sig
toolbar-rescan = Ryd og scan alle entiteter igen
toolbar-search = Søg i entiteter og streams
toolbar-presets = Presets
toolbar-log = Log
toolbar-inspector = Inspektør
toolbar-settings = Indstillinger
toolbar-close-window = Luk vindue

## The macOS menu bar, named as in macOS's own apps

menu-about = Om triib
menu-settings = Indstillinger…
menu-services = Tjenester
menu-hide = Skjul triib
menu-hide-others = Skjul andre
menu-show-all = Vis alle
menu-quit = Slut triib
menu-file = Arkiv
menu-presets = Presets…
menu-close-window = Luk vindue
menu-edit = Rediger
menu-cut = Klip
menu-copy = Kopier
menu-paste = Indsæt
menu-select-all = Vælg alt
menu-view = Oversigt
menu-full-screen = Slå fuld skærm til
menu-window = Vindue
menu-minimize = Minimer
menu-zoom = Zoom
menu-bring-all-to-front = Anbring alle forrest
menu-help = Hjælp
menu-website = Webstedet for triib
menu-release-notes = Udgivelsesnoter

## The network's state, in place of a view

state-no-interface = Intet interface
state-no-interface-note = Vælg interfacet på AVB-netværket for at opdage entiteter.
state-starting = Starter
state-starting-note = Åbner { $interface }.
state-listening = Lytter
state-listening-note = Entiteter på { $interface } vises her, efterhånden som de annoncerer sig.
state-permission-needed = Tilladelse påkrævet
state-npcap-needed = Npcap påkrævet
state-get-npcap = Hent Npcap
state-copy-command = Kopiér kommandoen
state-permission-watch = triib fortsætter af sig selv, når kommandoen er kørt.
state-cannot-use = Kan ikke bruge { $interface }
state-try-again = Prøv igen

## Entity list

entities-none-yet = Ingen entiteter endnu
entities-none-yet-note = Alle entiteter på netværket med deres roller, SR-klasser og clock.
entities-filter = Filtrér entiteter
entities-hide-others = Skjul entiteter på andre enheder
entities-hide-controllers = Skjul controllere
entities-hide-other-domains = Skjul entiteter uden for denne computers clockdomæne
entities-hidden = { $count ->
    [one] { $count } entitet skjult
   *[other] { $count } entiteter skjult
}

## Inspector

inspector-title = Inspektør
inspector-entity = Entitet
inspector-streams = Streams
inspector-controls = Kontroller
inspector-diagnostics = Diagnostik
inspector-descriptors = Deskriptorer
inspector-select = Vælg en entitet for at se dens detaljer.
inspector-offline = { $entity } er offline.
inspector-heard = Den annoncerer sig ikke: triib har hørt den i de kommandoer, den har sendt, og viser den, indtil der går 5 minutter uden en.
inspector-rename = Omdøb
inspector-name = Navn
inspector-identify = Identificer
inspector-model-not-read = Entitetsmodellen er ikke læst.
inspector-no-streams = Ingen streams.
inspector-no-controls = Ingen kontroller at vise.
inspector-no-diagnostics = Ingen interfaces eller tællere rapporteret.
inspector-reading = Læser deskriptorer, { $count } indtil videre.
inspector-read-failed = Kunne ikke læse entitetsmodellen: { $reason }.

entity-section = Entitet
entity-name = Navn
entity-triib-controller = triib-controller
entity-triib-on = triib på { $host }
entity-triib-here = triib på denne computer
entity-controller-on = Controller på { $host }
entity-controller-here = Controller på denne computer
entity-controller-at = Controller på { $mac }
entity-group = Gruppe
entity-product = Produkt
entity-firmware = Firmware
entity-serial-number = Serienummer
entity-configuration = Konfiguration
entity-configuration-of = { $name } ({ $number } af { $count })
entity-configuration-holds = { $inputs } ind, { $outputs } ud, streams med { $channels } kanaler
entity-configuration-holds-mixed = { $inputs } ind, { $outputs } ud
entity-configuration-numbered = Konfiguration { $number }
entity-milan = Milan
entity-media-clock = Medieclock
entity-clock-domain = Clockdomæne
entity-sampling-rate = Samplingfrekvens
clock-source-numbered = Kilde { $index }
rate-pull = pull { $pull }

stream-format = Format
stream-picture-size = Billedstørrelse
stream-id = Stream-ID
stream-destination = Destination
stream-max-transit = Maks. transittid
stream-listeners = Lyttere
stream-listener-gone = { $entity } indgang { $input }, ikke online
stream-disconnect-listener = Frakobl
stream-preview = Forhåndsvis
preview-stop = Stop
preview-waiting = Venter på billeder
preview-counts = Billeder { $pictures }, tabte rammer { $lost }, for sent { $late }
preview-failed = Ingen forhåndsvisning: { $reason }

avb-interfaces = AVB-interfaces
avb-interface = Interface
avb-interface-clock-identity = Clockidentitet
avb-interface-grandmaster = Grandmaster
avb-interface-grandmaster-domain = { $grandmaster }, domæne { $domain }
avb-interface-peer-delay = Peer delay
avb-interface-running = Kører
avb-interface-none-reported = Ingen rapporteret
avb-interface-path = Sti
avb-interface-own-grandmaster = Sin egen grandmaster
avb-interface-hops = { $count ->
    [one] { $count } hop fra grandmasteren
   *[other] { $count } hop fra grandmasteren
}
avb-interface-link-up = Link oppe
avb-interface-link-down = Link nede
avb-interface-grandmaster-changes = Grandmasterskift
avb-interface-frames-sent = Sendte rammer
avb-interface-frames-received = Modtagne rammer
avb-interface-crc-errors = CRC-fejl

tree-firmware = Firmware { $version }
tree-descriptor-types = { $count ->
    [one] { $count } deskriptortype
   *[other] { $count } deskriptortyper
}
tree-clock = Clock
tree-clock-source-from = { $kind }, fra { $location } { $index }
tree-clock-domain-using = Bruger { $source }
tree-clusters = { $count ->
    [one] { $count } klynge
   *[other] { $count } klynger
}
tree-maps = { $count ->
    [one] { $count } tildeling
   *[other] { $count } tildelinger
}

advert-not-advertised = Ikke annonceret
advert-identity = Identitet
advert-entity-id = Entitets-ID
advert-entity-model = Entitetsmodel
advert-roles = Roller
advert-talker = Talker
advert-listener = Listener
advert-clock = Clock
advert-gptp-domain = gPTP-domæne
advert-sr-classes = SR-klasser
advert-indexes = Indeks i entitetsmodellen
advert-identify-control = Identifikation
advert-avb-interface = AVB-interface
advert-advertising = Annoncering
advert-valid-time = Gyldighedstid
advert-available-index = Tilgængelighedsindeks
advert-association = Association
advert-capabilities = Egenskaber

## Status bar

status-entities = { $count ->
    [one] { $count } entitet
   *[other] { $count } entiteter
}
status-not-discovering = Opdager ikke
status-discovering = Opdager
status-discovering-as = Opdager som { $controller }
status-stopped = Stoppet af en fejl
status-alarm = Alarm
status-alarm-of = { $entity }: { $alarm }
status-alarm-more = { $alarm } og { $count } til

## Descriptions of entities, shared by the views

role-talker = talker { $count }
role-listener = listener { $count }
role-controller = controller
role-none = ingen roller
classes-a-and-b = A og B
clock-no-gptp = Ingen gPTP

read-not-read = Ikke læst
read-reading = Læser, { $count } indtil videre
read-ready-unreadable = Klar, { $count } kunne ikke læses
read-ready-cached = Klar, fra cache
read-ready = Klar
read-failed = Mislykkedes: { $reason }

milan-no = Nej
milan-before-1-3 = før 1.3
milan-certified = { $version }, certificeret { $certification }
milan-not-certified = { $version }, ikke certificeret

outcome-status = status { $status }
outcome-no-response = intet svar
outcome-not-possible = ikke muligt
outcome-connect = Kunne ikke forbinde { $talker } til { $listener }: { $reason }.
outcome-disconnect = Kunne ikke frakoble { $listener }: { $reason }.
outcome-disconnect-listener = Kunne ikke frakoble { $listener } fra { $talker }: { $reason }.
outcome-identify = Kunne ikke identificere { $entity }: { $reason }.
outcome-rename = Kunne ikke omdøbe { $what } til »{ $name }«: { $reason }.
outcome-rename-group = Kunne ikke omdøbe gruppen for { $entity } til »{ $name }«: { $reason }.
outcome-format-streaming = Kunne ikke ændre formatet for { $stream }: den streamer. Frakobl den først.
outcome-format = Kunne ikke ændre formatet for { $stream }: { $reason }.
outcome-picture-size-streaming = Kunne ikke ændre billedstørrelsen for { $stream }: den streamer. Frakobl den først.
outcome-picture-size = Kunne ikke ændre billedstørrelsen for { $stream }: { $reason }.
outcome-max-transit-time = Kunne ikke ændre maks. transittid for { $stream }: { $reason }.
outcome-max-transit-time-streaming = Kunne ikke ændre maks. transittid for { $stream }: den streamer. Frakobl den først.
outcome-sampling-rate = Kunne ikke ændre samplingfrekvensen for { $entity }: { $reason }.
outcome-clock-source = Kunne ikke ændre clockkilden for { $entity }: { $reason }.
outcome-configuration = Kunne ikke ændre konfigurationen for { $entity }: { $reason }.
outcome-configuration-streaming = { $entity } beholder sin konfiguration, mens dens streams kører: frakobl dem først.
outcome-map = Kunne ikke tildele kanalen på { $entity }: { $reason }.
outcome-unmap = Kunne ikke fjerne kanaltildelingen på { $entity }: { $reason }.
outcome-control = Kunne ikke indstille »{ $control }« på { $entity }: { $reason }.
outcome-control-numbered = Kunne ikke indstille kontrol { $index } på { $entity }: { $reason }.

stream-not-connected = Ikke forbundet
stream-from = Fra { $stream }
stream-from-receiving = Fra { $stream }, modtager
stream-from-waiting = Fra { $stream }, venter på talkeren
stream-from-failed = Fra { $stream }, talkerens reservation mislykkedes: { $reason }
stream-sending-to = Sender til { $destination }

failure-no-response = intet svar
failure-refused = afvist med { $status }
failure-malformed = svaret kunne ikke afkodes
failure-on-this-computer = kører på denne computer; læs den fra en anden

msrp-failure-1 = utilstrækkelig båndbredde
msrp-failure-2 = utilstrækkelige switchressourcer
msrp-failure-3 = utilstrækkelig båndbredde til trafikklassen
msrp-failure-4 = stream-ID bruges af en anden talker
msrp-failure-5 = destinationsadressen er allerede i brug
msrp-failure-6 = fortrængt af en stream med højere rang
msrp-failure-7 = den rapporterede latens er ændret
msrp-failure-8 = egress-porten er ikke AVB-kompatibel
msrp-failure-9 = brug en anden destinationsadresse
msrp-failure-10 = ikke flere MSRP-ressourcer
msrp-failure-11 = ikke flere MMRP-ressourcer
msrp-failure-12 = kan ikke gemme destinationsadressen
msrp-failure-13 = prioriteten er ikke en SR-klasseprioritet
msrp-failure-14 = rammerne er for store til mediet
msrp-failure-15 = portens fan-in-grænse er nået
msrp-failure-16 = første værdi ændret for en registreret stream
msrp-failure-17 = VLAN blokeret på egress-porten
msrp-failure-18 = VLAN-tagging deaktiveret på egress-porten
msrp-failure-19 = SR-klasseprioriteten stemmer ikke overens
msrp-failure-unknown = ukendt årsag
msrp-failure-at = { $reason }, ved switchen { $bridge }

## Entity list columns

column-vendor = Producent
column-entity-image = Entitetsbillede
column-vendor-image = Producentbillede
column-model = Model
column-state = Status
column-entity-model-id = Entitetsmodel-ID
column-talker-streams = Talker-streams
column-listener-streams = Listener-streams
column-avb-lite = AVB Lite
column-egress = Egress
column-wireless = Trådløst

## Settings file

settings-no-place = Indstillingerne kan ikke gemmes nogen steder: hjemmemappen er ukendt.
settings-unusable = Kunne ikke bruge { $path }: { $error }.
settings-unsaved = Kunne ikke gemme { $path }: { $error }.

column-remove = Fjern kolonne
column-move-left = Flyt til venstre
column-move-right = Flyt til højre
column-add = Tilføj en kolonne
common-percent = { $value }{" "}%

## Network view

netmap-empty = Intet netværk at vise endnu
netmap-empty-note = Entiteter vises her, når de er læst og har oplyst, hvilket clockdomæne de er i.
netmap-focus-clock-path = Clocksti for { $name }
netmap-focus-streams = Streams fra { $name }
netmap-showing = Viser { $what }
netmap-devices = { $count ->
    [one] { $count } enhed
   *[other] { $count } enheder
}
netmap-bridges = { $count ->
    [one] { $count } switch
   *[other] { $count } switche
}
netmap-help-toggle = Sådan læser du kortet
stream-numbered = Stream { $index }
netmap-bridge = Switch
netmap-access-point = Adgangspunkt
netmap-plain-switch = Switch uden AVB
netmap-device = Enhed
netmap-this-computer = Denne computer
netmap-connected = Forbundet
netmap-advertised = Annonceret, ingen listener klar
netmap-advertised-unknown-domain = Annonceret, ingen listener klar (clockdomænet for { $listener } er ukendt)
netmap-failed-at = Reservation mislykkedes ved { $bridge }: { $reason }
netmap-failed = Reservation mislykkedes: { $reason }
netmap-no-bridge-on = Ingen switch fundet på { $interface }
netmap-cannot-listen-on = Kan ikke lytte efter gPTP på { $interface }
netmap-behind-plain-switch = Bag en switch uden AVB
netmap-on-this-computer = På denne computer
netmap-path-not-reported = Sti ikke rapporteret
netmap-gptp-not-reported = gPTP ikke rapporteret
netmap-domain = gPTP-domæne { $domain }
netmap-ptp-domain = PTP-domæne { $domain }
netmap-domain-unknown = Domæne ukendt
netmap-synced = Synkroniseret
netmap-sync = Synkronisering
netmap-not-synced = Ikke synkroniseret
netmap-triib-on = triib på { $interface }
netmap-through-count = { $count } igennem
netmap-out = { $count } ud
netmap-in = { $count } ind
netmap-failed-count = { $count } mislykkedes
netmap-advertised-only = Kun annonceret
netmap-failed-state = Mislykkedes
netmap-stream-item = { $talker } → { $listener } · { $state }
netmap-sending-unheard = Sender, uden nogen kendt listener bundet til den
netmap-no-listener = Ingen kendt listener
netmap-apart-no-path = Stien er ikke rapporteret; følger grandmaster { $grandmaster }
netmap-apart-unreported = Har ikke rapporteret sin gPTP-tilstand
netmap-apart-no-neighbor = Ingen switch fundet på denne computers interface
netmap-apart-cannot-listen = Denne computer kan ikke lytte efter gPTP på sit interface
netmap-apart-plain-switch = Denne computer sidder bag en switch uden AVB, og ingen enhed, der deler den, kører AVB Lite der, så den er ikke i noget domæne
netmap-apart-on-this-computer = Den kører på denne computer; læs den fra en anden computer for at se dens gPTP-tilstand
netmap-switch-state = Deltager ikke i AVB: står for switchene foran enhederne nedenfor, som ikke fandt nogen AVB-switch, faldt tilbage til AVB Lite og følger samme PTP-grandmaster
netmap-clock-tree = Clocktræ
netmap-no-grandmaster = Ingen grandmaster fundet
netmap-grandmaster-is = Grandmaster: { $grandmaster }
netmap-needs-attention = Kræver opmærksomhed
netmap-nodes-below = Knuder nedenunder
netmap-bridges-below = Switche nedenunder
netmap-clock-path = Clocksti
netmap-hops = Hop fra grandmasteren
netmap-link-delay = Linkforsinkelse
netmap-bridge-port = Switchport
netmap-link-drops = Linkafbrud
netmap-synced-to-grandmaster = Synkroniseret med grandmasteren
netmap-host-no-gptp = Ikke synkroniseret: denne computer kører ikke gPTP
netmap-host-no-ptp = Ikke synkroniseret: denne computer følger ikke dette domænes grandmaster
netmap-link-no-gptp = Ikke synkroniseret: gPTP kører ikke på dens link
netmap-ptp-offset-high = Ikke synkroniseret: { $offset } fra grandmasteren, over de 50 µs, som AVB Lite tillader
netmap-ptp-no-offset = Ikke synkroniseret: den har ikke målt noget offset fra grandmasteren
netmap-audio = Lyd
netmap-video = Video
netmap-media-clock-streams = Medieclock-streams
netmap-audio-streams = Lydstreams
netmap-video-streams = Videostreams
netmap-bound = { $count } bundet
netmap-flowing = Flyder
netmap-advertised-state = Annonceret
netmap-media-clock-stream = Medieclock-stream
netmap-audio-stream = Lydstream
netmap-reaches = Når til
netmap-passing-count = { $count ->
    [one] { $count } stream igennem
   *[other] { $count } streams igennem
}
netmap-through = Igennem
netmap-passing-through = Går igennem
netmap-sending = Sender
netmap-receiving = Modtager
netmap-problems = Problemer
netmap-help-clock = Clocken går fra grandmasteren gennem hver switch til hver knude i træet. En stiplet grå linje er et link, som gPTP ikke kører på. Klik på en enhed eller dens ledning for at inspicere dens clocksti; klik på baggrunden for at fjerne markeringen.
netmap-help-domains = Hvert område er et clockdomæne. I et gPTP-domæne går clocken fra grandmasteren ned gennem AVB-switchene. I et PTP-domæne kører enhederne AVB Lite og følger deres grandmaster fra ende til ende, synkroniseret inden for 50 µs; et stiplet kort står for de switche uden AVB, som nogle af dem faldt tilbage til AVB Lite bag. En enhed, der ikke deler sit domæne med andre, har sit eget område.
netmap-help-media-clock = Kun medieclock-streams (CRF), tegnet på samme måde som lyd: én ledning for hver streams rammer på hvert link, farvet efter talker. Klik på en ledning for at inspicere dens stream, eller på en enhed for at se dens streams; klik på baggrunden for at fjerne markeringen.
netmap-help-video = Kun videostreams, tegnet på samme måde som lyd: én ledning for hver streams rammer på hvert link, farvet efter talker. Klik på en ledning for at inspicere dens stream, eller på en enhed for at se dens streams; klik på baggrunden for at fjerne markeringen.
netmap-help-audio = Hver ledning er en streams rammer på ét link og går ind i og ud af hver switch, den passerer. En multicast-stream har én ledning, så langt dens listeneres stier løber sammen, og forgrener sig, hvor de skilles; en unicast-stream, som AVB Lite kan sende, har sin egen ledning fra talkeren til hver listener. Farven følger talkeren: hver talker har sin egen farvetone, og hver af dens streams er en nuance af den på alle grene. Bevægelige prikker betyder, at der flyder lyd, også fra en talker, der sender uden nogen kendt listener; en stillestående rød linje er en mislykket reservation, og en stillestående grå linje er annonceret, uden at nogen listener er klar; begge stopper, hvor reservationen stopper. Enheder i den midterste kolonne forbinder direkte til grandmasterens switch. Klik på en ledning for at inspicere dens stream, på en delt ledning for at se alle dens listenere, eller på en enhed for at se dens streams; klik på baggrunden for at fjerne markeringen.

## Connections

matrix-nothing-shown = Ingen streams at vise
matrix-nothing-shown-note = Ændr søgningen eller filtrene for at se flere streams.
matrix-empty = Ingen streams at forbinde
matrix-empty-note = Talker-streams og listener-streams mødes her, når entiteter med streams er læst.
matrix-all-streams = Alle streams
matrix-filter = Filtrér streams
matrix-hide-unconnectable = Skjul streams, der ikke kan forbindes
matrix-hide-lite = Skjul entiteter, der kører AVB Lite
matrix-hide-wireless = Skjul trådløse entiteter
matrix-hidden = { $count ->
    [one] { $count } stream skjult
   *[other] { $count } streams skjult
}
matrix-own = En entitets udgange kan ikke forbindes til dens egne indgange.
matrix-working = Arbejder på det.
matrix-waiting-change = Venter på den seneste ændring af denne indgang.
matrix-connected = Forbundet og modtager. Klik for at frakoble.
matrix-bound-waiting = Bundet, venter på talkerens stream. Klik for at frakoble.
matrix-bound-failed = Bundet, men talkerens reservation mislykkedes: { $reason }. Klik for at frakoble.
matrix-bound-formats-differ = Bundet, men formaterne er forskellige: talkeren sender { $sent }, indgangen er sat til { $set }. Klik for at frakoble.
matrix-formats-match = Formaterne passer ({ $format }). Klik for at forbinde.
matrix-format-must-change = Indgangen kan tage { $sent }, men er sat til { $set }, så den spiller muligvis ikke, før formatet ændres. Klik for at vælge et format.
matrix-format-input = Skift indgangen til
matrix-format-both = Skift begge til
matrix-format-talker-busy = Talkeren streamer til andre listeners, så dens format bevares.
matrix-format-anyway = Forbind uden at ændre formater
matrix-incompatible = Indgangen kan ikke tage { $sent }. Den er sat til { $set }.
format-samples-per-frame = { $format } ({ $count } samples pr. frame)
matrix-other-domain = De holder tid i forskellige clockdomæner, så ingen stream kan gå mellem dem.
matrix-group-none = Ikke forbundet. Fold ud for at forbinde streams én ad gangen.
matrix-group-connected = { $count } forbundet. Fold ud for at se hver enkelt.
matrix-outputs-expand = { $count ->
    [one] { $count } stream-udgang. Klik på pilen for at folde ud, på navnet for at inspicere den.
   *[other] { $count } stream-udgange. Klik på pilen for at folde ud, på navnet for at inspicere den.
}
matrix-outputs-collapse = { $count ->
    [one] { $count } stream-udgang. Klik på pilen for at folde sammen, på navnet for at inspicere den.
   *[other] { $count } stream-udgange. Klik på pilen for at folde sammen, på navnet for at inspicere den.
}
matrix-inputs-expand = { $count ->
    [one] { $count } stream-indgang. Klik på pilen for at folde ud, på navnet for at inspicere den.
   *[other] { $count } stream-indgange. Klik på pilen for at folde ud, på navnet for at inspicere den.
}
matrix-inputs-collapse = { $count ->
    [one] { $count } stream-indgang. Klik på pilen for at folde sammen, på navnet for at inspicere den.
   *[other] { $count } stream-indgange. Klik på pilen for at folde sammen, på navnet for at inspicere den.
}
matrix-stream-inspect = { $detail } Klik for at inspicere { $entity }.
matrix-point = Peg på en celle
matrix-point-note = for at se dens talker og listener, og om deres formater passer sammen.
matrix-legend-waiting = Bundet, venter på streamen
matrix-legend-trouble = Bundet, noget er galt
matrix-legend-open = Kan forbindes
matrix-legend-change = Indgangens format skal ændres først
matrix-legend-incompatible = Formaterne passer ikke sammen
matrix-legend-other-domain = Andet clockdomæne
matrix-talker-outputs = Talker-udgange
matrix-listener-inputs = Listener-indgange

common-thousands-separator = {"."}

## Diagnostics

diag-since-start = Talt siden entiteten startede.
diag-stream-input = Stream-indgang
diag-stream-output = Stream-udgang
diag-locked = { $count ->
    [0] ikke låst
    [one] låst én gang
    [2] låst to gange
   *[other] låst { $number } gange
}
diag-lost-lock = { $count ->
    [0] ikke mistet lås
    [one] mistet lås én gang
    [2] mistet lås to gange
   *[other] mistet lås { $number } gange
}
diag-frames-in = { $count ->
    [one] { $number } ramme ind
   *[other] { $number } rammer ind
}
diag-frames-out = { $count ->
    [one] { $number } ramme ud
   *[other] { $number } rammer ud
}
diag-media-locked = { $count ->
    [0] ikke låst til medieclock
    [one] låst til medieclock én gang
    [2] låst til medieclock to gange
   *[other] låst til medieclock { $number } gange
}
diag-lost-media-lock = { $count ->
    [0] ikke mistet medieclock-lås
    [one] mistet medieclock-lås én gang
    [2] mistet medieclock-lås to gange
   *[other] mistet medieclock-lås { $number } gange
}
diag-interrupted = { $count ->
    [0] ikke afbrudt
    [one] afbrudt én gang
    [2] afbrudt to gange
   *[other] afbrudt { $number } gange
}
diag-out-of-sequence = { $count ->
    [one] { $number } ramme uden for rækkefølge
   *[other] { $number } rammer uden for rækkefølge
}
diag-media-resets = { $count ->
    [one] { $number } medienulstilling
   *[other] { $number } medienulstillinger
}
diag-timestamps-uncertain = { $count ->
    [0] tidsstempler ikke usikre
    [one] tidsstempler usikre én gang
    [2] tidsstempler usikre to gange
   *[other] tidsstempler usikre { $number } gange
}
diag-no-timestamp = { $count ->
    [one] { $number } ramme uden tidsstempel
   *[other] { $number } rammer uden tidsstempel
}
diag-unsupported-format = { $count ->
    [one] { $number } ramme i et ikke-understøttet format
   *[other] { $number } rammer i et ikke-understøttet format
}
diag-late = { $count ->
    [one] { $number } ramme for sent
   *[other] { $number } rammer for sent
}
diag-early = { $count ->
    [one] { $number } ramme for tidligt
   *[other] { $number } rammer for tidligt
}
diag-started = { $count ->
    [0] ikke startet
    [one] startet én gang
    [2] startet to gange
   *[other] startet { $number } gange
}
diag-stopped = { $count ->
    [0] ikke stoppet
    [one] stoppet én gang
    [2] stoppet to gange
   *[other] stoppet { $number } gange
}
diag-reservation-failed = talkerens reservation mislykkedes: { $reason }
diag-latency = { $microseconds } µs akkumuleret latens

## AVB Lite

lite-active = Aktiv
lite-active-untagged = Aktiv, utagget
lite-active-vlan = Aktiv, VLAN { $vlan }
lite-capable = Understøttet
lite-mode = Tilstand
lite-mode-capable = AVB (AVB Lite understøttet)
lite-because = Årsag
lite-fallback-none = ingen angivet
lite-fallback-endpoint = et andet endepunkts erklæring kom igennem, så der er ingen AVB-switch imellem
lite-fallback-unanswered = ni peer delay-forespørgsler blev ikke besvaret
lite-fallback-responders = to eller flere svarede på én peer delay-forespørgsel, så switchen er ikke AVB-kompatibel
lite-fallback-configured = operatøren eller en controller har indstillet det
lite-fallback-other = en årsag, som profilen ikke nævner
lite-other-profile = En anden profil
lite-ptp-domain = { $profile }, domæne { $domain }
lite-offset = Offset
lite-offset-from = { $offset } fra { $grandmaster }
lite-media-vlan = Medie-VLAN
lite-untagged = Utagget
lite-unicast = Unicast
lite-fanout = { $count ->
    [one] Op til { $count } listener pr. stream, derefter multicast
   *[other] Op til { $count } listenere pr. stream, derefter multicast
}
lite-link = Link
lite-bandwidth = Båndbredde
lite-egress-of = { $used } af { $link }, { $share }
lite-egress-of-assumed = { $used } af { $link }, { $share }, gigabit-link antaget
lite-egress-reported = Sådan som entiteten tæller sine godkendte streams.
lite-egress-worked-out = Ud fra formaterne på dens forbundne stream-udgange.
lite-alarm-offset = PTP-offset { $offset }, over de 50 µs, som AVB Lite tillader
lite-alarm-egress = Egress på { $share } af linket, over de { $limit }, som streams må optage

## AVB Wireless

wireless-station = Station
wireless-access-point = Adgangspunkt
wireless-role = Rolle
wireless-mode = Tilstand
wireless-time = Tid
wireless-mode-a-ftm = Mode A, 802.1AS over FTM
wireless-mode-a-tm = Mode A, 802.1AS over TM
wireless-mode-b = Mode B, fra beacon-rammer
wireless-no-time = Ingen tid
wireless-other-mode = En tilstand, som profilen ikke nævner
wireless-locked = Låst
wireless-holdover = I holdover
wireless-not-locked = Ikke låst
wireless-row-locked = Station, låst
wireless-row-holdover = Station, i holdover
wireless-row-not-locked = Station, ikke låst
wireless-row-access-point = { $count ->
    [one] Adgangspunkt, { $count } station
   *[other] Adgangspunkt, { $count } stationer
}
wireless-link = Link
wireless-channel = kanal { $channel }
wireless-not-known = Ukendt
wireless-signal = Signal
wireless-rate = Sendehastighed
wireless-ftm-valid = { $share } gyldige
wireless-rtt = tur-retur { $rtt }
wireless-bursts = { $count ->
    [one] bursts på { $count } ramme
   *[other] bursts på { $count } rammer
}
wireless-not-as-capable = FALSE, { $reason }
wireless-reason-bursts = adgangspunktet tildeler FTM-bursts med et andet antal rammer end tre eller to
wireless-reason-measurement = hverken FTM eller TM med adgangspunktet
wireless-reason-signaling = ingen gPTP-capable Signaling fra adgangspunktet
wireless-reason-other = en årsag, som profilen ikke nævner
wireless-servo = Servofejl
wireless-stations = Stationer
wireless-station-count = { $count ->
    [one] { $count } station
   *[other] { $count } stationer
}
wireless-no-ftm = uden FTM
wireless-unserved = Ikke-betjente listenere
wireless-frame-budget = Rammebudget
wireless-frame-use = { $used } af { $budget } rammer pr. sekund
wireless-stream-frames = Stream-rammer
wireless-frames-of = { $readdressed } til stationer, { $unmapped } uden listener, { $dropped } kasseret, { $restored } fra stationer
wireless-class-a-allowed = Tilladt
wireless-class-a-not-allowed = Ikke tilladt
wireless-alarm-not-locked = Wi-Fi-tid ikke låst til adgangspunktet
wireless-alarm-holdover = Wi-Fi-tid i holdover, mistet lås til adgangspunktet
wireless-alarm-unserved = { $count ->
    [one] { $count } listener på Wi-Fi-porten betjenes ikke, over unicast-grænsen
   *[other] { $count } listenere på Wi-Fi-porten betjenes ikke, over unicast-grænsen
}

## Firmware updates, in the inspector: an entity's firmware images, each a
## memory object it takes new firmware in, such as "Firmware" and
## "Coprocessor firmware" named by the device

firmware-section = Firmwareopdateringer
firmware-image = Firmware
firmware-takes = Op til { $size }
firmware-update = Opdater fra en fil…
firmware-stop = Stop opdateringen
firmware-dismiss = Ryd
firmware-choose-title = Vælg filen til { $image }
firmware-read-failed = Kunne ikke læse { $file }: { $error }
firmware-empty = { $file } er tom.
firmware-too-large = { $file } fylder { $size }, mere end de { $most }, som »{ $image }« kan rumme.
firmware-no-network = triib er ikke på netværket.
firmware-busy = En opdatering af den er allerede i gang.
firmware-size-mb = { $size } MB
firmware-size-kb = { $size } KB
firmware-starting = Starter med { $file }…
firmware-sending = Sender { $file }: { $percent }{" "}%
firmware-stopping = Stopper…
firmware-storing-percent = Gemmer: { $percent }{" "}%
firmware-storing = Gemmer…
firmware-restarting = Gemt. Genstarter…
firmware-updated = Opdateret med { $file }
firmware-checking = Opdateret med { $file }. Kontrollerer, at den beholder den nye firmware…
firmware-went-back = Den gik tilbage til sin hidtidige firmware, { $version }: den nye firmware blev ikke ved med at køre.
firmware-came-back-other = Den kom tilbage og kører { $version }, ikke den nye firmware.
firmware-stopped = Stoppet. Den beholder sin hidtidige firmware.
firmware-failed-size = Filen er større, end entiteten kan rumme.
firmware-failed-locked = En anden controller har låst den.
firmware-failed-no-response = Den holdt op med at svare.
firmware-failed-gone = Den gik offline.
firmware-failed = Kunne ikke opdatere: { $reason }.
firmware-failed-write = Den afviste filen ved byte { $offset }: { $reason }.
firmware-failed-rejected = Den kontrollerede filen og afviste den. Den beholder sin hidtidige firmware.
firmware-failed-no-status = Den oplyste ikke, om den gemte filen.
firmware-confirm-title = Vil du opdatere firmwaren?
firmware-confirm-body = { $entity } installerer { $file } ({ $size }) som »{ $image }« og genstarter derefter med den. Nuværende version: { $version }. Dens streams stopper, indtil den er tilbage, så hold den tændt og forbundet.
firmware-confirm-cancel = Annuller
firmware-confirm-update = Opdater
firmware-confirm-anyway = Opdater alligevel
firmware-file = Filen er { $project } { $version } til { $chip }, ELF { $elf }.
firmware-confirm-coprocessor = En coprocessor beholder måske ingen kopi af sin hidtidige firmware: hvis denne fil ikke kører, kan det kræve et kabel at gendanne enheden. Send kun en fil, der er testet på denne enhed.
firmware-doubt-coprocessor = Denne fil hører til en coprocessor, og det gør »{ $image }« ikke.
firmware-doubt-not-coprocessor = Denne fil ser ikke ud til at høre til en coprocessor, og det gør »{ $image }«.
firmware-doubt-learned = Sidste gang tog »{ $image }« imod { $project } til { $chip }.
firmware-doubt-other = Denne fil ligner den, »{ $image }« tog imod sidste gang.
firmware-unsigned = Filen er ikke signeret: en enhed, der kontrollerer signaturer, afviser den.
firmware-runs-already = Den kører allerede denne fil.

## Device log

device-log-section = Enhedslog
device-log-log = Log
device-log-show = Vis loggen
device-log-title = Log fra { $entity }
device-log-following = Følger med
device-log-paused = På pause
device-log-away = Offline
device-log-copy = Kopier
device-log-save = Gem…
device-log-empty = Enhedens log vises her, efterhånden som den læses.
device-log-boot = Opstart { $boot }, oppetid { $seconds } s
device-log-boot-reason = , nulstillet af { $reason }
device-log-boot-resets = { $count ->
    [one] , { $count } uventet nulstilling
   *[other] , { $count } uventede nulstillinger
}
device-log-restarted = Enheden genstartede.
device-log-lost = { $count ->
    [one] { $count } byte tabt, skrevet hurtigere end læst.
   *[other] { $count } bytes tabt, skrevet hurtigere end læst.
}
device-log-dropped = { $count ->
    [one] Enheden kasserede { $count } linje.
   *[other] Enheden kasserede { $count } linjer.
}
device-log-went-away = Enheden gik offline.
device-log-came-back = Enheden er tilbage.
device-log-save-title = Gem loggen fra { $entity }
device-log-saved = Gemt i { $path }
device-log-save-failed = Kunne ikke gemme i { $path }: { $error }
device-log-crash = Crashdump
device-log-crash-kept = { $size ->
    [one] { $size } byte
   *[other] { $size } bytes
}
device-log-crash-empty = Intet
device-log-crash-starting = Læser…
device-log-crash-reading = Læser: { $done } af { $total } bytes
device-log-crash-saved = Gemte { $size } bytes i { $path }
device-log-crash-erasing = Sletter…
device-log-crash-erased = Slettet
device-log-crash-none = Den gemmer ikke noget crashdump.
device-log-crash-busy = Et andet crashdump er ved at blive læst.
device-log-crash-save = Gem i en fil…
device-log-crash-save-title = Gem crashdumpet fra { $entity }
device-log-crash-erase = Slet
device-log-erase-title = Vil du slette crashdumpet?
device-log-erase-body = { $entity } beholder ikke længere det crashdump, den har. Gem det først for at undersøge nedbruddet.
device-log-erase-cancel = Annuller
device-log-erase-confirm = Slet
device-log-network-stopped = Netværket i triib stoppede.

## Log

log-all = Alle
log-warnings = Advarsler
log-pause = Pause
log-resume = Genoptag
log-clear = Ryd
log-empty = Alle ATDECC-rammer, som triib sender og modtager, vises her, nyeste først.
log-none-match = Ingen gemt ramme matcher filteret.
log-frames = { $count ->
    [one] { $count } ramme
   *[other] { $count } rammer
}
log-shown-of = { $shown } af { $all } rammer
log-sent = Sendt
log-heard = Modtaget
log-not-decoded = Ikke afkodet
log-warning-short = Feltet control_data_length angiver { $missing } oktetter ud over rammens slutning.
log-warning-undecodable = Kan ikke afkodes: { $error }.
log-warning-long-acmp = I den lange ACMP-form, som en Milan-entitet ikke må sende (Milan 1.3, 5.5.2.2).

## Channel mappings

mapping-section = Kanaltildelinger
mapping-inputs = Indgange
mapping-outputs = Udgange
mapping-port = port { $number }
mapping-fixed = fast
mapping-not-read = Ikke læst endnu.
mapping-no-clusters = Ingen klynger.
mapping-no-streams = Ingen lydstreams.
mapping-none = Ingen tildelinger.
mapping-not-mapped = Ikke tildelt
mapping-cluster-numbered = Klynge { $index }

## Presets

presets-note = Et preset gemmer hver entitets clockkilder, samplingfrekvenser, streamformater, kontroller og forbindelser. Når det hentes, ændres det, der afviger.
presets-none = Ingen presets gemt endnu.
presets-connections = { $count ->
    [one] { $count } forbindelse
   *[other] { $count } forbindelser
}
presets-recall = Hent
presets-delete = Slet
presets-no-place = Presets kan ikke gemmes nogen steder: hjemmemappen er ukendt.
presets-undeletable = Kunne ikke slette { $path }: { $error }.
presets-saved = { $count ->
    [one] Gemte »{ $name }« med { $count } entitet.
   *[other] Gemte »{ $name }« med { $count } entiteter.
}
presets-nothing-differs = Intet afviger fra »{ $name }«.
presets-recalling = { $count ->
    [one] Henter »{ $name }«: { $count } ændring.
   *[other] Henter »{ $name }«: { $count } ændringer.
}
presets-missing = { $report } Ikke til stede eller ikke læst: { $missing }.
presets-locked = Låst af en anden controller: { $locked }. Ændringerne dér træder i kraft, når låsen frigives.
presets-deleted = Slettede »{ $name }«.
presets-host-note = Det gemmer også denne computers egne entiteter og starter dem igen, når det hentes.
presets-host-endpoints = { $count } på denne computer
presets-starting-host = Starter denne computers entiteter for »{ $name }«; resten følger, når de er tilbage.

## Controls

control-numbered = Kontrol { $index }
control-not-shown = Vises ikke her
control-option = Mulighed { $number }

## Network errors

network-permission = triib skal have tilladelse til at sende og modtage rå Ethernet-rammer.
network-needs-npcap = triib skal bruge Npcap til at sende og modtage rå Ethernet-rammer.
network-npcap-administrators = Npcap lader kun administratorer sende og modtage rå Ethernet-rammer. Kør triib som administrator, eller installér Npcap igen uden indstillingen kun for administratorer.

matrix-stream-format = { $format }.
matrix-stream-format-state = { $format }. { $state }.

common-decimal-separator = {","}

## This computer's own entities

host-add-entity = Tilføj entitet
host-new-entity = Værtsentitet { $number }
host-failed = Kunne ikke tilføje den til denne computer: { $reason }
host-needs-clock = Denne computers egne entiteter kræver et kablet interface med en PTP-hardwareclock
host-no-endpointd = Denne computers egne entiteter kræver avb-endpointd, som ikke er installeret
host-gptpd-silent = gptpd svarer ikke, så denne computers streams kan ikke holde gPTP-tid
host-starting = Starter
host-starting-entity = Starter { $name }
host-setting-up = Klargør { $interface } til AVB
host-no-link = Intet link på { $interface }
host-starting-gptpd = Starter gptpd
host-no-gptpd = gptpd er ikke installeret, så denne computers streams kan ikke holde gPTP-tid. Installér gptpd fra udgivelserne af triib eller plaa.
host-gptpd-refused = Et andet PTP-program, såsom en manuelt startet ptp4l, kører på { $interface }, så gptpd starter ikke
host-waiting-network = Venter på netværket
host-elsewhere = avb-endpointd kører på { $interface } for en anden bruger eller som root, så denne computers entiteter kører der, ikke her
host-foreign-mrp = Et andet program erklærer MSRP eller MVRP på { $interface } fra denne computers adresse og kan dermed trække det tilbage, som denne computers streams har brug for
host-alarm-foreign-mrp = Et andet program på denne computer erklærer MSRP eller MVRP på { $interface }
host-state = Tilstand
host-streaming = Streamer
host-waiting = Venter på en listener
host-listening = Lytter
host-bound = Bundet, venter på talkeren
host-unbound = Ikke bundet
host-audio-from = Lyd fra
host-audio-to = Lyd til
host-channels = Kanaler
host-virtual-device = Virtuel enhed
host-add-stream = Tilføj stream
host-add-audio-input = Lydindgang
host-add-audio-output = Lydudgang
host-add-clock-input = Medieclock-indgang
host-add-clock-output = Medieclock-udgang
host-remove-stream = Fjern stream
host-silence = Stilhed
host-tone = Testtone
host-nowhere = Ingen steder
host-default-device = Standardenhed
host-remove = Fjern fra denne computer

mac-audio-device = Lydenhed
mac-no-audio-device = Ingen, så længe ingen stream er forbundet
mac-entity-note = macOS kører denne entitet. Så længe en af dens streams er forbundet, laver macOS den lydenhed, apps afspiller til og optager fra, med så mange kanaler hver vej, som konfigurationen angiver.
mac-open-audio-midi-setup = Åbn Lyd-MIDI-opsætning
mac-avb-off = AVB er slået fra på { $interface }, så denne Mac har ingen egen AVB-entitet. Slå det til i netværksenhedsbrowseren i Lyd-MIDI-opsætning.
mac-avb-held = Mens triib er åben, svarer denne Macs egen AVB på { $interface } ikke andre controllere.
mac-alarm-own-clock = Taber lyd, den modtager, mens den følger { $clock }
mac-follow-clock = Følg { $source }

listen-section = Lyt
listen-start = Lyt
listen-stop = Stop med at lytte
listen-source = Lytter til
listen-received = Det, den modtager
listen-sent = Det, den sender på stream { $number } ({ $channels } kanaler)
listen-sent-needs-macos = Det kræver macOS 14.2 eller nyere at lytte til det, denne Mac sender.
listen-channels = Kanaler
listen-channel = Kanal { $number }
listen-channel-pair = Kanaler { $first }–{ $last }
listen-output = Udgang
listen-default-output = Standardudgang
listen-gain = Forstærkning
listen-gain-db = { $db } dB
listen-starting = Starter…
listen-waiting-input = Venter på { $device }, som macOS laver, så længe en af entitetens streams er forbundet.
listen-waiting-output = Venter på { $device }.
listen-playing = Afspiller, topper ved { $db } dB
listen-playing-silent = Afspiller, stille
