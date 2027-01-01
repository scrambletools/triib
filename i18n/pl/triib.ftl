## Language

language-name = Polski

## Common

common-close = Zamknij
common-more = Więcej
common-keep-toolbar-shown = Nie ukrywaj paska narzędzi
common-auto-hide-toolbar = Automatycznie ukrywaj pasek narzędzi

## Settings

settings-title = Ustawienia
settings-general = Ogólne
settings-appearance = Wygląd
settings-language = Język
settings-language-system = Język systemu: { $language }
settings-language-note = Pola tekstowe używają systemowego języka wprowadzania.
settings-appearance-system = Jak w systemie
settings-appearance-light = Jasny
settings-appearance-dark = Ciemny
settings-colors = Kolory
settings-system-accent = Użyj systemowego koloru akcentu
settings-accent-picked = Kolory triib powstają na bazie koloru poniżej.
settings-accent-omarchy = Z motywu Omarchy: { $theme }.
settings-accent-desktop = Z koloru akcentu pulpitu.
settings-accent-none = Pulpit nie ma koloru akcentu, więc używany jest kolor poniżej.
settings-motion = Ruch
settings-animations = Animacje
settings-animations-note = Sprężyste i płynne przejścia przy zmianach.
settings-animations-reduced = Pulpit prosi o ograniczenie ruchu, więc triib obywa się bez animacji.
settings-outside-control = Sterowanie zewnętrzne
settings-allow-outside-control = Zezwalaj na sterowanie zewnętrzne
settings-allow-outside-control-note = Agenci, tacy jak Claude Code, mogą przez triib --mcp widzieć i zmieniać Twoją sieć AVB. triib pyta przed każdym nowym agentem.
settings-allowed-agents = Dozwolone: { $agents }
settings-forget-agents = Zapomnij
settings-phones = Telefony i tablety
settings-allow-phones = Zezwalaj na telefony i tablety
settings-allow-phones-note = Aplikacja triib na telefonie lub tablecie może znaleźć ten komputer w Twojej sieci oraz przez niego wyświetlać i zmieniać Twoją sieć AVB. Każde urządzenie parujesz raz.
settings-phones-port = Jeśli telefon nie może połączyć się z triib, zezwól na port TCP { $port } w zaporze tego komputera.
settings-phones-failed = Telefony nie mogą połączyć się z triib: { $error }
settings-phone-remove = Usuń
update-restarts-entities = Aktualizacja uruchamia też ponownie encje AVB tego komputera, więc ich strumienie na chwilę się zatrzymają.
update-held-firmware = Urządzenie otrzymuje nowy firmware. Zaktualizuj, gdy to się skończy.
settings-storage = Przechowywanie
settings-storage-presets = Folder presetów
settings-storage-apply = Zastosuj
settings-storage-choose = Wybierz…
settings-storage-note = Presety przechowywane już w starym miejscu zostają tam; przenieś je, aby nadal z nich korzystać. Ustawienia triib są zapisywane w { $file }.
dialog-choose-presets = Wybierz folder presetów
settings-full-path = Użyj pełnej ścieżki, np. ~/Documents/triib.
settings-folder-missing = Folder { $path } nie istnieje. Najpierw go utwórz albo wybierz inny.
settings-path-is-file = { $path } to plik, a nie folder.
settings-cannot-write = triib nie może zapisywać w { $path }: { $error }.
app-file-dialog-failed = Nie można wyświetlić okna wyboru pliku: { $error }
agent-prompt-title = Zezwolić agentowi { $agent } na sterowanie triib?
agent-prompt-body = { $agent } prosi o użycie sterowania zewnętrznego triib: aby widzieć encje w Twojej sieci i zmieniać je, łączyć strumienie oraz ustawiać formaty, zegary i nazwy. Sterowanie zewnętrzne możesz wyłączyć w Ustawieniach.
agent-prompt-allow = Zezwól
agent-prompt-deny = Nie zezwalaj

phone-prompt-title = Sparować { $phone } z triib?
phone-prompt-body = { $phone } pokazuje { $digits }. Sparuj tylko wtedy, gdy cyfry są takie same. Urządzenie będzie mogło wyświetlać Twoją sieć AVB i łączyć strumienie. Możesz je usunąć w Ustawieniach.
phone-prompt-allow = Sparuj

common-cancel = Anuluj
common-save = Zapisz
common-not-set = Nie ustawiono
common-unnamed = Bez nazwy
common-none = Brak
common-mac-address = Adres MAC
common-list-separator = {", "}

## Network interfaces

interface-up = aktywny
interface-link-down = brak łącza
interface-wireless = bezprzewodowy
interface-hardware-clock = zegar sprzętowy
interface-hardware-clock-named = zegar sprzętowy { $clock }
interface-virtual = wirtualny

## Toolbar

toolbar-choose-interface = Wybierz interfejs
toolbar-interface = Interfejs sieciowy
toolbar-filter-interfaces = Filtruj interfejsy
toolbar-hide-virtual = Ukryj interfejsy wirtualne
toolbar-hide-wireless = Ukryj interfejsy bezprzewodowe
toolbar-hide-unclocked = Ukryj interfejsy bez zegara sprzętowego
toolbar-connections = Połączenia
toolbar-network = Sieć
toolbar-entities = Encje
toolbar-rediscover = Poproś wszystkie encje o ogłoszenie się
toolbar-rescan = Wyczyść i ponownie przeskanuj wszystkie encje
toolbar-search = Szukaj encji i strumieni
toolbar-presets = Presety
toolbar-log = Dziennik
toolbar-inspector = Inspektor
toolbar-settings = Ustawienia
toolbar-close-window = Zamknij okno

## The macOS menu bar, named as in macOS's own apps

menu-about = triib — informacje
menu-settings = Ustawienia…
menu-services = Usługi
menu-hide = Ukryj triib
menu-hide-others = Ukryj pozostałe
menu-show-all = Pokaż wszystko
menu-quit = Zakończ triib
menu-file = Plik
menu-presets = Presety…
menu-close-window = Zamknij okno
menu-edit = Edycja
menu-cut = Wytnij
menu-copy = Kopiuj
menu-paste = Wklej
menu-select-all = Zaznacz wszystko
menu-view = Widok
menu-full-screen = Włącz tryb pełnoekranowy
menu-window = Okno
menu-minimize = Minimalizuj
menu-zoom = Zmień rozmiar
menu-bring-all-to-front = Przenieś wszystko na wierzch
menu-help = Pomoc
menu-website = Witryna triib
menu-release-notes = Informacje o wersji

## The network's state, in place of a view

state-no-interface = Nie wybrano interfejsu
state-no-interface-note = Wybierz interfejs w sieci AVB, aby wykrywać encje.
state-starting = Uruchamianie
state-starting-note = Otwieranie { $interface }.
state-listening = Nasłuchiwanie
state-listening-note = Encje na { $interface } pojawiają się tutaj, gdy się ogłoszą.
state-permission-needed = Wymagane uprawnienia
state-npcap-needed = Wymagany Npcap
state-get-npcap = Pobierz Npcap
state-copy-command = Kopiuj polecenie
state-permission-watch = triib sam wznowi działanie, gdy polecenie zostanie wykonane.
state-cannot-use = Nie można użyć { $interface }
state-try-again = Spróbuj ponownie

## Entity list

entities-none-yet = Brak encji
entities-none-yet-note = Każda encja w sieci wraz z rolami, klasami SR i zegarem.
entities-filter = Filtruj encje
entities-hide-others = Ukryj encje innych urządzeń
entities-hide-controllers = Ukryj kontrolery
entities-hide-other-domains = Ukryj encje spoza domeny zegara tego komputera
entities-hidden = { $count ->
    [one] { $count } encja ukryta
    [few] { $count } encje ukryte
    [many] { $count } encji ukrytych
   *[other] { $count } encji ukrytej
}

## Inspector

inspector-title = Inspektor
inspector-entity = Encja
inspector-streams = Strumienie
inspector-controls = Regulatory
inspector-diagnostics = Diagnostyka
inspector-descriptors = Deskryptory
inspector-select = Wybierz encję, aby zobaczyć szczegóły.
inspector-offline = { $entity } jest offline.
inspector-heard = Nie ogłasza się: triib usłyszał go w wysłanych przez niego poleceniach i pokazuje go, dopóki nie minie 5 minut bez polecenia.
inspector-rename = Zmień nazwę
inspector-name = Nazwa
inspector-identify = Identyfikuj
inspector-model-not-read = Model encji nie został odczytany.
inspector-no-streams = Brak strumieni.
inspector-no-controls = Brak regulatorów do wyświetlenia.
inspector-no-diagnostics = Brak zgłoszonych interfejsów i liczników.
inspector-reading = Odczyt deskryptorów, odczytano { $count }.
inspector-read-failed = Nie udało się odczytać modelu encji: { $reason }.

entity-section = Encja
entity-name = Nazwa
entity-triib-controller = Kontroler triib
entity-triib-on = triib na { $host }
entity-triib-here = triib na tym komputerze
entity-controller-on = Kontroler na { $host }
entity-controller-here = Kontroler na tym komputerze
entity-controller-at = Kontroler pod { $mac }
entity-group = Grupa
entity-product = Produkt
entity-firmware = Firmware
entity-serial-number = Numer seryjny
entity-configuration = Konfiguracja
entity-configuration-of = { $name } ({ $number } z { $count })
entity-configuration-holds = { $inputs } wej., { $outputs } wyj., strumienie po { $channels } kanałów
entity-configuration-holds-mixed = { $inputs } wej., { $outputs } wyj.
entity-configuration-numbered = Konfiguracja { $number }
entity-milan = Milan
entity-media-clock = Zegar mediów
entity-clock-domain = Domena zegara
entity-sampling-rate = Częstotliwość próbkowania
clock-source-numbered = Źródło { $index }
rate-pull = pull { $pull }

stream-format = Format
stream-picture-size = Rozmiar obrazu
stream-id = ID strumienia
stream-destination = Cel
stream-max-transit = Maks. czas przejścia
stream-listeners = Słuchacze
stream-listener-gone = { $entity } wejście { $input }, offline
stream-disconnect-listener = Rozłącz
stream-preview = Podgląd
preview-stop = Zatrzymaj
preview-waiting = Oczekiwanie na obraz
preview-counts = Obrazy { $pictures }, utracone ramki { $lost }, spóźnione { $late }
preview-failed = Brak podglądu: { $reason }

avb-interfaces = Interfejsy AVB
avb-interface = Interfejs
avb-interface-clock-identity = Identyfikator zegara
avb-interface-grandmaster = Grandmaster
avb-interface-grandmaster-domain = { $grandmaster }, domena { $domain }
avb-interface-peer-delay = Peer delay
avb-interface-running = Działa
avb-interface-none-reported = Brak danych
avb-interface-path = Ścieżka
avb-interface-own-grandmaster = Sam jest grandmasterem
avb-interface-hops = { $count ->
    [one] { $count } przeskok od grandmastera
    [few] { $count } przeskoki od grandmastera
    [many] { $count } przeskoków od grandmastera
   *[other] { $count } przeskoku od grandmastera
}
avb-interface-link-up = Łącze aktywne
avb-interface-link-down = Brak łącza
avb-interface-grandmaster-changes = Zmiany grandmastera
avb-interface-frames-sent = Wysłane ramki
avb-interface-frames-received = Odebrane ramki
avb-interface-crc-errors = Błędy CRC

tree-firmware = Firmware { $version }
tree-descriptor-types = { $count ->
    [one] { $count } typ deskryptora
    [few] { $count } typy deskryptorów
    [many] { $count } typów deskryptorów
   *[other] { $count } typu deskryptorów
}
tree-clock = Zegar
tree-clock-source-from = { $kind }, z { $location } { $index }
tree-clock-domain-using = Używa: { $source }
tree-clusters = { $count ->
    [one] { $count } klaster
    [few] { $count } klastry
    [many] { $count } klastrów
   *[other] { $count } klastra
}
tree-maps = { $count ->
    [one] { $count } mapa
    [few] { $count } mapy
    [many] { $count } map
   *[other] { $count } mapy
}

advert-not-advertised = Nie ogłoszono
advert-identity = Tożsamość
advert-entity-id = ID encji
advert-entity-model = Model encji
advert-roles = Role
advert-talker = Talker
advert-listener = Listener
advert-clock = Zegar
advert-gptp-domain = Domena gPTP
advert-sr-classes = Klasy SR
advert-indexes = Indeksy w modelu encji
advert-identify-control = Regulator identyfikacji
advert-avb-interface = Interfejs AVB
advert-advertising = Ogłaszanie
advert-valid-time = Czas ważności
advert-available-index = Indeks dostępności
advert-association = Asocjacja
advert-capabilities = Możliwości

## Status bar

status-entities = { $count ->
    [one] { $count } encja
    [few] { $count } encje
    [many] { $count } encji
   *[other] { $count } encji
}
status-not-discovering = Wykrywanie wyłączone
status-discovering = Wykrywanie
status-discovering-as = Wykrywanie jako { $controller }
status-stopped = Zatrzymano z powodu błędu
status-alarm = Alarm
status-alarm-of = { $entity }: { $alarm }
status-alarm-more = { $alarm } i jeszcze { $count }

## Descriptions of entities, shared by the views

role-talker = talker { $count }
role-listener = listener { $count }
role-controller = kontroler
role-none = brak ról
classes-a-and-b = A i B
clock-no-gptp = Brak gPTP

read-not-read = Nie odczytano
read-reading = Odczyt, odczytano { $count }
read-ready-unreadable = Gotowe, nieczytelne: { $count }
read-ready-cached = Gotowe, z pamięci podręcznej
read-ready = Gotowe
read-failed = Błąd: { $reason }

milan-no = Nie
milan-before-1-3 = przed 1.3
milan-certified = { $version }, certyfikacja { $certification }
milan-not-certified = { $version }, bez certyfikacji

outcome-status = status { $status }
outcome-no-response = brak odpowiedzi
outcome-not-possible = niemożliwe
outcome-connect = Nie udało się połączyć { $talker } z { $listener }: { $reason }.
outcome-disconnect = Nie udało się rozłączyć { $listener }: { $reason }.
outcome-disconnect-listener = Nie udało się rozłączyć { $listener } od { $talker }: { $reason }.
outcome-identify = Nie udało się zidentyfikować { $entity }: { $reason }.
outcome-rename = Nie udało się zmienić nazwy { $what } na „{ $name }”: { $reason }.
outcome-rename-group = Nie udało się zmienić nazwy grupy encji { $entity } na „{ $name }”: { $reason }.
outcome-format-streaming = Nie udało się zmienić formatu strumienia { $stream }: trwa transmisja. Najpierw go rozłącz.
outcome-format = Nie udało się zmienić formatu strumienia { $stream }: { $reason }.
outcome-picture-size-streaming = Nie udało się zmienić rozmiaru obrazu strumienia { $stream }: trwa transmisja. Najpierw go rozłącz.
outcome-picture-size = Nie udało się zmienić rozmiaru obrazu strumienia { $stream }: { $reason }.
outcome-max-transit-time = Nie udało się zmienić maks. czasu przejścia strumienia { $stream }: { $reason }.
outcome-max-transit-time-streaming = Nie udało się zmienić maks. czasu przejścia strumienia { $stream }: trwa transmisja. Najpierw go rozłącz.
outcome-sampling-rate = Nie udało się zmienić częstotliwości próbkowania encji { $entity }: { $reason }.
outcome-clock-source = Nie udało się zmienić źródła zegara encji { $entity }: { $reason }.
outcome-configuration = Nie udało się zmienić konfiguracji encji { $entity }: { $reason }.
outcome-configuration-streaming = Encja { $entity } zachowuje konfigurację, dopóki działają jej strumienie: najpierw je rozłącz.
outcome-map = Nie udało się zmapować kanału w encji { $entity }: { $reason }.
outcome-unmap = Nie udało się usunąć mapowania kanału w encji { $entity }: { $reason }.
outcome-control = Nie udało się ustawić „{ $control }” w encji { $entity }: { $reason }.
outcome-control-numbered = Nie udało się ustawić regulatora { $index } w encji { $entity }: { $reason }.

stream-not-connected = Nie połączono
stream-from = Z { $stream }
stream-from-receiving = Z { $stream }, odbiór
stream-from-waiting = Z { $stream }, oczekiwanie na strumień od talkera
stream-from-failed = Z { $stream }, rezerwacja talkera nie powiodła się: { $reason }
stream-sending-to = Wysyłanie do { $destination }

failure-no-response = encja nie odpowiedziała
failure-refused = odmowa ze statusem { $status }
failure-malformed = nie udało się zdekodować odpowiedzi
failure-on-this-computer = encja działa na tym komputerze; odczytaj ją z innego

msrp-failure-1 = niewystarczające pasmo
msrp-failure-2 = niewystarczające zasoby przełącznika
msrp-failure-3 = niewystarczające pasmo dla klasy ruchu
msrp-failure-4 = ID strumienia używany przez innego talkera
msrp-failure-5 = adres docelowy jest już używany
msrp-failure-6 = wywłaszczony przez strumień o wyższej randze
msrp-failure-7 = zgłoszone opóźnienie zmieniło się
msrp-failure-8 = port wyjściowy nie obsługuje AVB
msrp-failure-9 = użyj innego adresu docelowego
msrp-failure-10 = brak zasobów MSRP
msrp-failure-11 = brak zasobów MMRP
msrp-failure-12 = nie można zapisać adresu docelowego
msrp-failure-13 = priorytet nie jest priorytetem klasy SR
msrp-failure-14 = ramki za duże dla medium
msrp-failure-15 = osiągnięto limit portów wejściowych (fan-in)
msrp-failure-16 = zmieniła się pierwsza wartość zarejestrowanego strumienia
msrp-failure-17 = VLAN zablokowany na porcie wyjściowym
msrp-failure-18 = tagowanie VLAN wyłączone na porcie wyjściowym
msrp-failure-19 = niezgodność priorytetu klasy SR
msrp-failure-unknown = nieznana przyczyna
msrp-failure-at = { $reason }, na przełączniku { $bridge }

## Entity list columns

column-vendor = Producent
column-entity-image = Obraz encji
column-vendor-image = Obraz producenta
column-model = Model
column-state = Stan
column-entity-model-id = ID modelu encji
column-talker-streams = Strumienie talkera
column-listener-streams = Strumienie listenera
column-avb-lite = AVB Lite
column-egress = Ruch wychodzący
column-wireless = Sieć bezprzewodowa

## Settings file

settings-no-place = Nie ma gdzie zapisać ustawień: folder domowy jest nieznany.
settings-unusable = Nie można użyć { $path }: { $error }.
settings-unsaved = Nie udało się zapisać { $path }: { $error }.

column-remove = Usuń kolumnę
column-move-left = Przesuń w lewo
column-move-right = Przesuń w prawo
column-add = Dodaj kolumnę
common-percent = { $value }%

## Network view

netmap-empty = Brak sieci do pokazania
netmap-empty-note = Encje pojawią się tutaj, gdy zostaną odczytane i podadzą swoją domenę zegara.
netmap-focus-clock-path = Ścieżka zegara { $name }
netmap-focus-streams = Strumienie { $name }
netmap-showing = Pokazano: { $what }
netmap-devices = { $count ->
    [one] { $count } urządzenie
    [few] { $count } urządzenia
    [many] { $count } urządzeń
   *[other] { $count } urządzenia
}
netmap-bridges = { $count ->
    [one] { $count } przełącznik
    [few] { $count } przełączniki
    [many] { $count } przełączników
   *[other] { $count } przełącznika
}
netmap-help-toggle = Jak czytać mapę
stream-numbered = Strumień { $index }
netmap-bridge = Przełącznik
netmap-access-point = Punkt dostępowy
netmap-plain-switch = Przełącznik bez AVB
netmap-device = Urządzenie
netmap-this-computer = Ten komputer
netmap-connected = Połączono
netmap-advertised = Ogłoszono, brak gotowego listenera
netmap-advertised-unknown-domain = Ogłoszono, brak gotowego listenera (domena zegara { $listener } nieznana)
netmap-failed-at = Rezerwacja nie powiodła się na { $bridge }: { $reason }
netmap-failed = Rezerwacja nie powiodła się: { $reason }
netmap-no-bridge-on = Na { $interface } nie słychać przełącznika
netmap-cannot-listen-on = Nie można nasłuchiwać gPTP na { $interface }
netmap-behind-plain-switch = Za przełącznikiem bez AVB
netmap-on-this-computer = Na tym komputerze
netmap-path-not-reported = Nie podano ścieżki
netmap-gptp-not-reported = Brak danych gPTP
netmap-domain = Domena gPTP { $domain }
netmap-ptp-domain = Domena PTP { $domain }
netmap-domain-unknown = Domena nieznana
netmap-synced = Zsynchronizowano
netmap-sync = Synchronizacja
netmap-not-synced = Brak synchronizacji
netmap-triib-on = triib na { $interface }
netmap-through-count = tranzytowe: { $count }
netmap-out = wychodzące: { $count }
netmap-in = przychodzące: { $count }
netmap-failed-count = nieudane: { $count }
netmap-advertised-only = Tylko ogłoszono
netmap-failed-state = Błąd
netmap-stream-item = { $talker } → { $listener } · { $state }
netmap-sending-unheard = Wysyła, brak powiązanego znanego listenera
netmap-no-listener = Brak znanego listenera
netmap-apart-no-path = Nie podano ścieżki; synchronizuje się z grandmasterem { $grandmaster }
netmap-apart-unreported = Nie podano stanu gPTP
netmap-apart-no-neighbor = Na interfejsie tego komputera nie słychać przełącznika
netmap-apart-cannot-listen = Ten komputer nie może nasłuchiwać gPTP na swoim interfejsie
netmap-apart-plain-switch = Ten komputer jest za przełącznikiem niebiorącym udziału w AVB i żadne urządzenie, które go współdzieli, nie działa tam w AVB Lite, więc nie należy do żadnej domeny
netmap-apart-on-this-computer = Działa na tym komputerze; odczytaj ją z innego komputera, aby zobaczyć stan gPTP
netmap-switch-state = Nie uczestniczy w AVB: oznacza przełączniki przed urządzeniami poniżej, które nie znalazły przełącznika AVB, przeszły na AVB Lite i synchronizują się z tym samym grandmasterem PTP
netmap-clock-tree = Drzewo zegara
netmap-no-grandmaster = Nie słychać grandmastera
netmap-grandmaster-is = Grandmaster: { $grandmaster }
netmap-needs-attention = Wymaga uwagi
netmap-nodes-below = Węzły poniżej
netmap-bridges-below = Przełączniki poniżej
netmap-clock-path = Ścieżka zegara
netmap-hops = Przeskoki od grandmastera
netmap-link-delay = Opóźnienie łącza
netmap-bridge-port = Port przełącznika
netmap-link-drops = Zaniki łącza
netmap-synced-to-grandmaster = Zsynchronizowano z grandmasterem
netmap-host-no-gptp = Brak synchronizacji: na tym komputerze nie działa gPTP
netmap-host-no-ptp = Brak synchronizacji: ten komputer nie podąża za grandmasterem tej domeny
netmap-link-no-gptp = Brak synchronizacji: na jego łączu nie działa gPTP
netmap-ptp-offset-high = Brak synchronizacji: { $offset } od grandmastera, powyżej 50 µs dopuszczanych przez AVB Lite
netmap-ptp-no-offset = Brak synchronizacji: nie zmierzono przesunięcia względem grandmastera
netmap-audio = Audio
netmap-video = Wideo
netmap-media-clock-streams = Strumienie zegara mediów
netmap-audio-streams = Strumienie audio
netmap-video-streams = Strumienie wideo
netmap-bound = powiązane: { $count }
netmap-flowing = Przesyłany
netmap-advertised-state = Ogłoszono
netmap-media-clock-stream = Strumień zegara mediów
netmap-audio-stream = Strumień audio
netmap-reaches = Dociera do
netmap-passing-count = { $count ->
    [one] { $count } strumień tranzytowy
    [few] { $count } strumienie tranzytowe
    [many] { $count } strumieni tranzytowych
   *[other] { $count } strumienia tranzytowego
}
netmap-through = Przez
netmap-passing-through = Tranzyt
netmap-sending = Wysyła
netmap-receiving = Odbiera
netmap-problems = Problemy
netmap-help-clock = Zegar płynie od grandmastera przez każdy przełącznik do każdego węzła drzewa. Przerywana szara linia to łącze, na którym nie działa gPTP. Kliknij urządzenie lub jego przewód, aby otworzyć jego ścieżkę zegara w inspektorze; kliknij tło, aby wyczyścić zaznaczenie.
netmap-help-domains = Każdy obszar to domena zegara. W domenie gPTP zegar płynie od grandmastera w dół przez przełączniki AVB. W domenie PTP urządzenia działają w AVB Lite i podążają za swoim grandmasterem od końca do końca, zsynchronizowane w granicach 50 µs; przerywana karta oznacza przełączniki niebiorące udziału w AVB, za którymi część z nich przeszła na AVB Lite. Urządzenie, które nie dzieli swojej domeny z żadnym innym, ma własny obszar.
netmap-help-media-clock = Tylko strumienie zegara mediów (CRF), rysowane tak samo jak audio: jeden przewód dla ramek każdego strumienia na każdym łączu, kolor według talkera. Kliknij przewód, aby otworzyć jego strumień w inspektorze, lub urządzenie, aby zobaczyć jego strumienie; kliknij tło, aby wyczyścić zaznaczenie.
netmap-help-video = Tylko strumienie wideo, rysowane tak samo jak audio: jeden przewód dla ramek każdego strumienia na każdym łączu, kolor według talkera. Kliknij przewód, aby otworzyć jego strumień w inspektorze, lub urządzenie, aby zobaczyć jego strumienie; kliknij tło, aby wyczyścić zaznaczenie.
netmap-help-audio = Każdy przewód to ramki jednego strumienia na jednym łączu; wchodzi on do każdego przełącznika na swojej drodze i z niego wychodzi. Strumień multicast ma jeden przewód, dopóki ścieżki do jego listenerów biegną razem, i rozgałęzia się tam, gdzie się rozchodzą; strumień unicast, jaki potrafi wysyłać AVB Lite, ma własny przewód od talkera do każdego listenera. Kolor zależy od talkera: każdy talker ma swój odcień, a każdy jego strumień jest wariantem tego odcienia na każdej gałęzi. Poruszające się kropki oznaczają, że audio płynie, nawet od talkera, który wysyła bez znanego listenera; nieruchoma czerwona linia to nieudana rezerwacja, a nieruchoma szara to strumień ogłoszony bez gotowego listenera; obie kończą się tam, gdzie kończy się rezerwacja. Urządzenia w środkowej kolumnie łączą się bezpośrednio z przełącznikiem grandmastera. Kliknij przewód, aby otworzyć jego strumień w inspektorze, przewód współdzielony, aby zobaczyć wszystkich jego listenerów, lub urządzenie, aby zobaczyć jego strumienie; kliknij tło, aby wyczyścić zaznaczenie.

## Connections

matrix-nothing-shown = Brak strumieni do pokazania
matrix-nothing-shown-note = Zmień wyszukiwanie lub filtry, aby zobaczyć więcej strumieni.
matrix-empty = Brak strumieni do połączenia
matrix-empty-note = Strumienie talkerów i listenerów spotkają się tutaj, gdy encje, które je mają, zostaną odczytane.
matrix-all-streams = Wszystkie strumienie
matrix-filter = Filtruj strumienie
matrix-hide-unconnectable = Ukryj strumienie, których nie można połączyć
matrix-hide-lite = Ukryj encje działające w AVB Lite
matrix-hide-wireless = Ukryj encje bezprzewodowe
matrix-hidden = { $count ->
    [one] { $count } strumień ukryty
    [few] { $count } strumienie ukryte
    [many] { $count } strumieni ukrytych
   *[other] { $count } strumienia ukrytego
}
matrix-own = Wyjścia encji nie łączą się z jej własnymi wejściami.
matrix-working = W toku.
matrix-waiting-change = Oczekiwanie na ostatnią zmianę tego wejścia.
matrix-connected = Połączono, trwa odbiór. Kliknij, aby rozłączyć.
matrix-bound-waiting = Powiązano, oczekiwanie na strumień talkera. Kliknij, aby rozłączyć.
matrix-bound-failed = Powiązano, ale rezerwacja talkera nie powiodła się: { $reason }. Kliknij, aby rozłączyć.
matrix-bound-formats-differ = Powiązano, ale formaty się różnią: talker wysyła { $sent }, wejście jest ustawione na { $set }. Kliknij, aby rozłączyć.
matrix-formats-match = Formaty są zgodne ({ $format }). Kliknij, aby połączyć.
matrix-format-must-change = Wejście przyjmuje { $sent }, ale jest ustawione na { $set }, więc może nie odtwarzać dźwięku, dopóki format się nie zmieni. Kliknij, aby wybrać format.
matrix-format-input = Zmień wejście na
matrix-format-both = Zmień oba na
matrix-format-talker-busy = Talker przesyła strumień do innych listenerów, więc jego format zostaje.
matrix-format-anyway = Połącz bez zmiany formatów
matrix-incompatible = Wejście nie przyjmuje { $sent }. Jest ustawione na { $set }.
format-samples-per-frame = { $format } ({ $count } próbek na ramkę)
matrix-other-domain = Utrzymują czas w różnych domenach zegara, więc żaden strumień nie może między nimi przejść.
matrix-group-none = Nie połączono. Rozwiń, aby łączyć strumienie pojedynczo.
matrix-group-connected = Połączono: { $count }. Rozwiń, aby zobaczyć każde połączenie.
matrix-outputs-expand = { $count ->
    [one] { $count } wyjście strumienia. Kliknij strzałkę, aby rozwinąć, lub nazwę, aby otworzyć w inspektorze.
    [few] { $count } wyjścia strumieni. Kliknij strzałkę, aby rozwinąć, lub nazwę, aby otworzyć w inspektorze.
    [many] { $count } wyjść strumieni. Kliknij strzałkę, aby rozwinąć, lub nazwę, aby otworzyć w inspektorze.
   *[other] { $count } wyjścia strumienia. Kliknij strzałkę, aby rozwinąć, lub nazwę, aby otworzyć w inspektorze.
}
matrix-outputs-collapse = { $count ->
    [one] { $count } wyjście strumienia. Kliknij strzałkę, aby zwinąć, lub nazwę, aby otworzyć w inspektorze.
    [few] { $count } wyjścia strumieni. Kliknij strzałkę, aby zwinąć, lub nazwę, aby otworzyć w inspektorze.
    [many] { $count } wyjść strumieni. Kliknij strzałkę, aby zwinąć, lub nazwę, aby otworzyć w inspektorze.
   *[other] { $count } wyjścia strumienia. Kliknij strzałkę, aby zwinąć, lub nazwę, aby otworzyć w inspektorze.
}
matrix-inputs-expand = { $count ->
    [one] { $count } wejście strumienia. Kliknij strzałkę, aby rozwinąć, lub nazwę, aby otworzyć w inspektorze.
    [few] { $count } wejścia strumieni. Kliknij strzałkę, aby rozwinąć, lub nazwę, aby otworzyć w inspektorze.
    [many] { $count } wejść strumieni. Kliknij strzałkę, aby rozwinąć, lub nazwę, aby otworzyć w inspektorze.
   *[other] { $count } wejścia strumienia. Kliknij strzałkę, aby rozwinąć, lub nazwę, aby otworzyć w inspektorze.
}
matrix-inputs-collapse = { $count ->
    [one] { $count } wejście strumienia. Kliknij strzałkę, aby zwinąć, lub nazwę, aby otworzyć w inspektorze.
    [few] { $count } wejścia strumieni. Kliknij strzałkę, aby zwinąć, lub nazwę, aby otworzyć w inspektorze.
    [many] { $count } wejść strumieni. Kliknij strzałkę, aby zwinąć, lub nazwę, aby otworzyć w inspektorze.
   *[other] { $count } wejścia strumienia. Kliknij strzałkę, aby zwinąć, lub nazwę, aby otworzyć w inspektorze.
}
matrix-stream-inspect = { $detail } Kliknij, aby otworzyć { $entity } w inspektorze.
matrix-point = Wskaż komórkę
matrix-point-note = — zobaczysz, który talker i listener się w niej spotykają i czy ich formaty są zgodne.
matrix-legend-waiting = Powiązano, oczekiwanie na strumień
matrix-legend-trouble = Powiązano, coś jest nie tak
matrix-legend-open = Można połączyć
matrix-legend-change = Najpierw trzeba zmienić format wejścia
matrix-legend-incompatible = Formaty niezgodne
matrix-legend-other-domain = Inna domena zegara
matrix-talker-outputs = Wyjścia talkerów
matrix-listener-inputs = Wejścia listenerów

common-thousands-separator = {" "}

## Diagnostics

diag-since-start = Zliczono od uruchomienia encji.
diag-stream-input = Wejście strumienia
diag-stream-output = Wyjście strumienia
diag-locked = { $count ->
    [0] bez synchronizacji
    [one] { $number } synchronizacja
    [few] { $number } synchronizacje
    [many] { $number } synchronizacji
   *[other] { $number } synchronizacji
}
diag-lost-lock = { $count ->
    [0] bez utraty synchronizacji
    [one] { $number } utrata synchronizacji
    [few] { $number } utraty synchronizacji
    [many] { $number } utrat synchronizacji
   *[other] { $number } utraty synchronizacji
}
diag-frames-in = { $count ->
    [one] { $number } odebrana ramka
    [few] { $number } odebrane ramki
    [many] { $number } odebranych ramek
   *[other] { $number } odebranej ramki
}
diag-frames-out = { $count ->
    [one] { $number } wysłana ramka
    [few] { $number } wysłane ramki
    [many] { $number } wysłanych ramek
   *[other] { $number } wysłanej ramki
}
diag-media-locked = { $count ->
    [0] bez synchronizacji z zegarem mediów
    [one] { $number } synchronizacja z zegarem mediów
    [few] { $number } synchronizacje z zegarem mediów
    [many] { $number } synchronizacji z zegarem mediów
   *[other] { $number } synchronizacji z zegarem mediów
}
diag-lost-media-lock = { $count ->
    [0] bez utraty synchronizacji z zegarem mediów
    [one] { $number } utrata synchronizacji z zegarem mediów
    [few] { $number } utraty synchronizacji z zegarem mediów
    [many] { $number } utrat synchronizacji z zegarem mediów
   *[other] { $number } utraty synchronizacji z zegarem mediów
}
diag-interrupted = { $count ->
    [0] bez przerw
    [one] { $number } przerwa
    [few] { $number } przerwy
    [many] { $number } przerw
   *[other] { $number } przerwy
}
diag-out-of-sequence = { $count ->
    [one] { $number } ramka poza kolejnością
    [few] { $number } ramki poza kolejnością
    [many] { $number } ramek poza kolejnością
   *[other] { $number } ramki poza kolejnością
}
diag-media-resets = { $count ->
    [one] { $number } reset mediów
    [few] { $number } resety mediów
    [many] { $number } resetów mediów
   *[other] { $number } resetu mediów
}
diag-timestamps-uncertain = { $count ->
    [0] znaczniki czasu pewne
    [1] niepewne znaczniki czasu raz
    [one] niepewne znaczniki czasu { $number } raz
    [few] niepewne znaczniki czasu { $number } razy
    [many] niepewne znaczniki czasu { $number } razy
   *[other] niepewne znaczniki czasu { $number } razy
}
diag-no-timestamp = { $count ->
    [one] { $number } ramka bez znacznika czasu
    [few] { $number } ramki bez znacznika czasu
    [many] { $number } ramek bez znacznika czasu
   *[other] { $number } ramki bez znacznika czasu
}
diag-unsupported-format = { $count ->
    [one] { $number } ramka w nieobsługiwanym formacie
    [few] { $number } ramki w nieobsługiwanym formacie
    [many] { $number } ramek w nieobsługiwanym formacie
   *[other] { $number } ramki w nieobsługiwanym formacie
}
diag-late = { $count ->
    [one] { $number } spóźniona ramka
    [few] { $number } spóźnione ramki
    [many] { $number } spóźnionych ramek
   *[other] { $number } spóźnionej ramki
}
diag-early = { $count ->
    [one] { $number } przedwczesna ramka
    [few] { $number } przedwczesne ramki
    [many] { $number } przedwczesnych ramek
   *[other] { $number } przedwczesnej ramki
}
diag-started = { $count ->
    [0] bez uruchomień
    [one] { $number } uruchomienie
    [few] { $number } uruchomienia
    [many] { $number } uruchomień
   *[other] { $number } uruchomienia
}
diag-stopped = { $count ->
    [0] bez zatrzymań
    [one] { $number } zatrzymanie
    [few] { $number } zatrzymania
    [many] { $number } zatrzymań
   *[other] { $number } zatrzymania
}
diag-reservation-failed = rezerwacja talkera nie powiodła się: { $reason }
diag-latency = skumulowane opóźnienie { $microseconds } µs

## AVB Lite

lite-active = Aktywny
lite-active-untagged = Aktywny, bez tagu
lite-active-vlan = Aktywny, VLAN { $vlan }
lite-capable = Obsługiwany
lite-mode = Tryb
lite-mode-capable = AVB (obsługuje AVB Lite)
lite-because = Przyczyna
lite-fallback-none = nie podano przyczyny
lite-fallback-endpoint = dotarła deklaracja innego urządzenia końcowego, więc nie ma między nimi przełącznika AVB
lite-fallback-unanswered = dziewięć żądań peer delay pozostało bez odpowiedzi
lite-fallback-responders = na jedno żądanie peer delay odpowiedziały co najmniej dwa urządzenia, więc przełącznik nie obsługuje AVB
lite-fallback-configured = ustawił to operator lub kontroler
lite-fallback-other = przyczyna, której profil nie wymienia
lite-other-profile = Inny profil
lite-ptp-domain = { $profile }, domena { $domain }
lite-offset = Przesunięcie
lite-offset-from = { $offset } od { $grandmaster }
lite-media-vlan = VLAN mediów
lite-untagged = Bez tagu
lite-unicast = Unicast
lite-fanout = { $count ->
    [one] Do { $count } listenera na strumień, potem multicast
    [few] Do { $count } listenerów na strumień, potem multicast
    [many] Do { $count } listenerów na strumień, potem multicast
   *[other] Do { $count } listenera na strumień, potem multicast
}
lite-link = Łącze
lite-bandwidth = Pasmo
lite-egress-of = { $used } z { $link }, { $share }
lite-egress-of-assumed = { $used } z { $link }, { $share }, przyjęto łącze gigabitowe
lite-egress-reported = Według zliczeń encji dla jej dopuszczonych strumieni.
lite-egress-worked-out = Obliczono z formatów jej połączonych wyjść strumieni.
lite-alarm-offset = Przesunięcie PTP { $offset }, powyżej 50 µs dopuszczanych przez AVB Lite
lite-alarm-egress = Ruch wychodzący na poziomie { $share } łącza, powyżej { $limit } dopuszczalnych dla strumieni

## AVB Wireless

wireless-station = Stacja
wireless-access-point = Punkt dostępowy
wireless-role = Rola
wireless-mode = Tryb
wireless-time = Czas
wireless-mode-a-ftm = Mode A, 802.1AS przez FTM
wireless-mode-a-tm = Mode A, 802.1AS przez TM
wireless-mode-b = Mode B, z ramek beacon
wireless-no-time = Bez synchronizacji czasu
wireless-other-mode = Tryb, którego profil nie wymienia
wireless-locked = Zsynchronizowano
wireless-holdover = Tryb holdover
wireless-not-locked = Brak synchronizacji
wireless-row-locked = Stacja, zsynchronizowana
wireless-row-holdover = Stacja, tryb holdover
wireless-row-not-locked = Stacja, bez synchronizacji
wireless-row-access-point = { $count ->
    [one] Punkt dostępowy, { $count } stacja
    [few] Punkt dostępowy, { $count } stacje
    [many] Punkt dostępowy, { $count } stacji
   *[other] Punkt dostępowy, { $count } stacji
}
wireless-link = Łącze
wireless-channel = kanał { $channel }
wireless-not-known = Nieznane
wireless-signal = Sygnał
wireless-rate = Szybkość
wireless-ftm-valid = { $share } poprawnych
wireless-rtt = czas obiegu { $rtt }
wireless-bursts = { $count ->
    [one] serie po { $count } ramce
    [few] serie po { $count } ramki
    [many] serie po { $count } ramek
   *[other] serie po { $count } ramki
}
wireless-not-as-capable = FALSE, { $reason }
wireless-reason-bursts = punkt dostępowy przydziela serie FTM o długości innej niż trzy lub dwie ramki
wireless-reason-measurement = ani FTM, ani TM z punktem dostępowym
wireless-reason-signaling = brak komunikatu Signaling gPTP-capable od punktu dostępowego
wireless-reason-other = przyczyna, której profil nie wymienia
wireless-servo = Błąd serwa
wireless-stations = Stacje
wireless-station-count = { $count ->
    [one] { $count } stacja
    [few] { $count } stacje
    [many] { $count } stacji
   *[other] { $count } stacji
}
wireless-no-ftm = bez FTM
wireless-unserved = Nieobsłużone listenery
wireless-frame-budget = Budżet ramek
wireless-frame-use = { $budget ->
    [one] { $used } z { $budget } ramki na sekundę
    [few] { $used } z { $budget } ramek na sekundę
    [many] { $used } z { $budget } ramek na sekundę
   *[other] { $used } z { $budget } ramki na sekundę
}
wireless-stream-frames = Ramki strumieni
wireless-frames-of = do stacji: { $readdressed }, bez listenera: { $unmapped }, odrzucone: { $dropped }, od stacji: { $restored }
wireless-class-a-allowed = Dozwolona
wireless-class-a-not-allowed = Niedozwolona
wireless-alarm-not-locked = Czas Wi-Fi nie jest zsynchronizowany z punktem dostępowym
wireless-alarm-holdover = Czas Wi-Fi w trybie holdover, utracono synchronizację z punktem dostępowym
wireless-alarm-unserved = { $count ->
    [one] { $count } listener na porcie Wi-Fi bez obsługi, ponad limit unicast
    [few] { $count } listenery na porcie Wi-Fi bez obsługi, ponad limit unicast
    [many] { $count } listenerów na porcie Wi-Fi bez obsługi, ponad limit unicast
   *[other] { $count } listenera na porcie Wi-Fi bez obsługi, ponad limit unicast
}

## Firmware updates, in the inspector: an entity's firmware images, each a
## memory object it takes new firmware in, such as "Firmware" and
## "Coprocessor firmware" named by the device

firmware-section = Aktualizacje firmware
firmware-image = Firmware
firmware-takes = Do { $size }
firmware-update = Aktualizuj z pliku…
firmware-stop = Zatrzymaj aktualizację
firmware-dismiss = Wyczyść
firmware-choose-title = Wybierz plik dla { $image }
firmware-read-failed = Nie udało się odczytać { $file }: { $error }
firmware-empty = Plik { $file } jest pusty.
firmware-too-large = Plik { $file } ma { $size }, a „{ $image }” przyjmuje najwyżej { $most }.
firmware-no-network = triib nie jest połączony z siecią.
firmware-busy = Aktualizacja encji już trwa.
firmware-size-mb = { $size } MB
firmware-size-kb = { $size } KB
firmware-starting = Rozpoczynanie aktualizacji z pliku { $file }…
firmware-sending = Wysyłanie { $file }: { $percent }%
firmware-stopping = Zatrzymywanie…
firmware-storing-percent = Zapisywanie: { $percent }%
firmware-storing = Zapisywanie…
firmware-restarting = Zapisano. Ponowne uruchamianie…
firmware-updated = Zaktualizowano z pliku { $file }
firmware-checking = Zaktualizowano z pliku { $file }. Sprawdzanie, czy encja zachowuje nowy firmware…
firmware-went-back = Encja wróciła do poprzedniego firmware, { $version }: nowy firmware nie działał dalej.
firmware-came-back-other = Encja wróciła z działającą wersją { $version }, a nie z nowym firmware.
firmware-stopped = Zatrzymano. Encja zachowuje dotychczasowy firmware.
firmware-failed-size = Plik jest większy, niż encja może przyjąć.
firmware-failed-locked = Encja jest zablokowana przez inny kontroler.
firmware-failed-no-response = Encja przestała odpowiadać.
firmware-failed-gone = Encja przeszła w tryb offline.
firmware-failed = Nie udało się zaktualizować: { $reason }.
firmware-failed-write = Encja odrzuciła plik przy bajcie { $offset }: { $reason }.
firmware-failed-rejected = Encja sprawdziła plik i go odrzuciła. Zachowuje dotychczasowy firmware.
firmware-failed-no-status = Encja nie podała, czy zapisała plik.
firmware-confirm-title = Zaktualizować firmware?
firmware-confirm-body = Encja { $entity } przyjmie { $file } ({ $size }) jako „{ $image }”, a następnie uruchomi się ponownie z nowym firmware. Obecnie działa w wersji { $version }. Jej strumienie zatrzymają się do czasu jej powrotu, więc nie odłączaj jej od zasilania ani od sieci.
firmware-confirm-cancel = Anuluj
firmware-confirm-update = Aktualizuj
firmware-confirm-anyway = Aktualizuj mimo to
firmware-file = Plik to { $project } { $version } dla { $chip }, ELF { $elf }.
firmware-confirm-coprocessor = Koprocesor może nie zachować żadnej kopii dotychczasowego firmware: jeśli ten plik nie zadziała, odzyskanie urządzenia może wymagać kabla. Wysyłaj tylko plik przetestowany na tym urządzeniu.
firmware-doubt-coprocessor = Ten plik jest plikiem koprocesora, a „{ $image }” nie należy do koprocesora.
firmware-doubt-not-coprocessor = Ten plik nie wygląda na plik koprocesora, a „{ $image }” należy do koprocesora.
firmware-doubt-learned = Ostatnio do „{ $image }” wgrano { $project } dla { $chip }.
firmware-doubt-other = Ten plik przypomina plik, który ostatnio wgrano do „{ $image }”.
firmware-unsigned = Plik nie jest podpisany: urządzenie, które sprawdza podpisy, go odrzuca.
firmware-runs-already = Na encji już działa ten plik.

## Device log

device-log-section = Dziennik urządzenia
device-log-log = Dziennik
device-log-show = Pokaż dziennik
device-log-title = Dziennik encji { $entity }
device-log-following = Na bieżąco
device-log-paused = Wstrzymano
device-log-away = Offline
device-log-copy = Kopiuj
device-log-save = Zapisz…
device-log-empty = Dziennik urządzenia pojawia się tutaj w miarę odczytywania.
device-log-boot = Rozruch { $boot }, czas pracy { $seconds } s
device-log-boot-reason = , reset { $reason }
device-log-boot-resets = { $count ->
    [one] , { $count } nieoczekiwany reset
    [few] , { $count } nieoczekiwane resety
    [many] , { $count } nieoczekiwanych resetów
   *[other] , { $count } nieoczekiwanego resetu
}
device-log-restarted = Urządzenie uruchomiło się ponownie.
device-log-lost = { $count ->
    [one] Utracono { $count } bajt: zapis był szybszy niż odczyt.
    [few] Utracono { $count } bajty: zapis był szybszy niż odczyt.
    [many] Utracono { $count } bajtów: zapis był szybszy niż odczyt.
   *[other] Utracono { $count } bajtu: zapis był szybszy niż odczyt.
}
device-log-dropped = { $count ->
    [one] Urządzenie odrzuciło { $count } wiersz.
    [few] Urządzenie odrzuciło { $count } wiersze.
    [many] Urządzenie odrzuciło { $count } wierszy.
   *[other] Urządzenie odrzuciło { $count } wiersza.
}
device-log-went-away = Urządzenie przeszło w tryb offline.
device-log-came-back = Urządzenie wróciło.
device-log-save-title = Zapisz dziennik encji { $entity }
device-log-saved = Zapisano w { $path }
device-log-save-failed = Nie udało się zapisać w { $path }: { $error }
device-log-crash = Zrzut awaryjny
device-log-crash-kept = { $size ->
    [one] { $size } bajt
    [few] { $size } bajty
    [many] { $size } bajtów
   *[other] { $size } bajtu
}
device-log-crash-empty = Brak
device-log-crash-starting = Odczytywanie…
device-log-crash-reading = { $total ->
    [one] Odczytywanie: { $done } z { $total } bajtu
    [few] Odczytywanie: { $done } z { $total } bajtów
    [many] Odczytywanie: { $done } z { $total } bajtów
   *[other] Odczytywanie: { $done } z { $total } bajtu
}
device-log-crash-saved = { $size ->
    [one] Zapisano { $size } bajt w { $path }
    [few] Zapisano { $size } bajty w { $path }
    [many] Zapisano { $size } bajtów w { $path }
   *[other] Zapisano { $size } bajtu w { $path }
}
device-log-crash-erasing = Wymazywanie…
device-log-crash-erased = Wymazano
device-log-crash-none = Urządzenie nie przechowuje zrzutu awaryjnego.
device-log-crash-busy = Trwa odczyt innego zrzutu awaryjnego.
device-log-crash-save = Zapisz do pliku…
device-log-crash-save-title = Zapisz zrzut awaryjny encji { $entity }
device-log-crash-erase = Wymaż
device-log-erase-title = Wymazać zrzut awaryjny?
device-log-erase-body = Encja { $entity } nie będzie już przechowywać obecnego zrzutu awaryjnego. Najpierw go zapisz, aby zbadać awarię.
device-log-erase-cancel = Anuluj
device-log-erase-confirm = Wymaż
device-log-network-stopped = Sieć triib zatrzymała się.

## Log

log-all = Wszystkie
log-warnings = Ostrzeżenia
log-pause = Wstrzymaj
log-resume = Wznów
log-clear = Wyczyść
log-empty = Tutaj pojawia się każda ramka ATDECC, którą triib wysyła i słyszy, od najnowszej.
log-none-match = Żadna zachowana ramka nie pasuje do filtra.
log-frames = { $count ->
    [one] { $count } ramka
    [few] { $count } ramki
    [many] { $count } ramek
   *[other] { $count } ramki
}
log-shown-of = { $all ->
    [one] { $shown } z { $all } ramki
    [few] { $shown } z { $all } ramek
    [many] { $shown } z { $all } ramek
   *[other] { $shown } z { $all } ramki
}
log-sent = Wysłano
log-heard = Odebrano
log-not-decoded = Nie zdekodowano
log-warning-short = { $missing ->
    [one] Pole control_data_length wykracza o { $missing } oktet poza koniec ramki.
    [few] Pole control_data_length wykracza o { $missing } oktety poza koniec ramki.
    [many] Pole control_data_length wykracza o { $missing } oktetów poza koniec ramki.
   *[other] Pole control_data_length wykracza o { $missing } oktetu poza koniec ramki.
}
log-warning-undecodable = Nie da się zdekodować ramki: { $error }.
log-warning-long-acmp = Ramka ma długą postać ACMP, której encja Milan nie może wysyłać (Milan 1.3, 5.5.2.2).

## Channel mappings

mapping-section = Mapowanie kanałów
mapping-inputs = Wejścia
mapping-outputs = Wyjścia
mapping-port = port { $number }
mapping-fixed = stałe
mapping-not-read = Jeszcze nie odczytano.
mapping-no-clusters = Brak klastrów.
mapping-no-streams = Brak strumieni audio.
mapping-none = Brak mapowań.
mapping-not-mapped = Nie zmapowano
mapping-cluster-numbered = Klaster { $index }

## Presets

presets-note = Preset zachowuje źródła zegara, częstotliwości próbkowania, formaty strumieni, regulatory i połączenia każdej encji. Przywołanie zmienia to, co się różni.
presets-none = Brak zapisanych presetów.
presets-connections = { $count ->
    [one] { $count } połączenie
    [few] { $count } połączenia
    [many] { $count } połączeń
   *[other] { $count } połączenia
}
presets-recall = Przywołaj
presets-delete = Usuń
presets-no-place = Nie ma gdzie zapisać presetów: folder domowy jest nieznany.
presets-undeletable = Nie udało się usunąć { $path }: { $error }.
presets-saved = { $count ->
    [one] Zapisano „{ $name }” z { $count } encją.
    [few] Zapisano „{ $name }” z { $count } encjami.
    [many] Zapisano „{ $name }” z { $count } encjami.
   *[other] Zapisano „{ $name }” z { $count } encji.
}
presets-nothing-differs = Nic nie różni się od „{ $name }”.
presets-recalling = { $count ->
    [one] Przywoływanie „{ $name }”: { $count } zmiana.
    [few] Przywoływanie „{ $name }”: { $count } zmiany.
    [many] Przywoływanie „{ $name }”: { $count } zmian.
   *[other] Przywoływanie „{ $name }”: { $count } zmiany.
}
presets-missing = { $report } Brak w sieci lub nie odczytano: { $missing }.
presets-locked = Zablokowane przez inny kontroler: { $locked }. Zmiany zostaną tam zastosowane po zwolnieniu blokady.
presets-deleted = Usunięto „{ $name }”.
presets-host-note = Zachowuje też własne encje tego komputera i uruchamia je ponownie przy przywołaniu.
presets-host-endpoints = { $count } na tym komputerze
presets-starting-host = Uruchamianie encji tego komputera dla „{ $name }”; reszta nastąpi, gdy wrócą.

## Controls

control-numbered = Regulator { $index }
control-not-shown = Nie pokazano tutaj
control-option = Opcja { $number }

## Network errors

network-permission = triib potrzebuje uprawnień do wysyłania i odbierania surowych ramek Ethernet.
network-needs-npcap = triib potrzebuje Npcap do wysyłania i odbierania surowych ramek Ethernet.
network-npcap-administrators = Npcap pozwala wysyłać i odbierać surowe ramki Ethernet tylko administratorom. Uruchom triib jako administrator albo zainstaluj Npcap ponownie bez opcji tylko dla administratorów.

matrix-stream-format = { $format }.
matrix-stream-format-state = { $format }. { $state }.

common-decimal-separator = {","}

## This computer's own entities

host-add-entity = Dodaj encję
host-new-entity = Encja hosta { $number }
host-failed = Nie można dodać do tego komputera: { $reason }
host-needs-clock = Własne encje tego komputera wymagają przewodowego interfejsu ze sprzętowym zegarem PTP
host-no-endpointd = Własne encje tego komputera wymagają avb-endpointd, który nie jest zainstalowany
host-gptpd-silent = gptpd nie odpowiada, więc strumienie tego komputera nie mogą trzymać czasu gPTP
host-starting = Uruchamianie
host-starting-entity = Uruchamianie: { $name }
host-setting-up = Przygotowywanie { $interface } do AVB
host-no-link = Brak łącza na { $interface }
host-starting-gptpd = Uruchamianie gptpd
host-no-gptpd = gptpd nie jest zainstalowany, więc strumienie tego komputera nie mogą trzymać czasu gPTP. Zainstaluj gptpd z wydań triib lub plaa.
host-gptpd-refused = Na { $interface } działa inny program PTP, na przykład ptp4l uruchomiony ręcznie, więc gptpd się nie uruchomi
host-waiting-network = Czeka na sieć
host-elsewhere = avb-endpointd działa na { $interface } dla innego użytkownika lub jako root, więc encje tego komputera działają tam, nie tutaj
host-foreign-mrp = Inny program deklaruje MSRP lub MVRP na { $interface } z adresu tego komputera i może wycofać to, czego potrzebują strumienie tego komputera
host-alarm-foreign-mrp = Inny program na tym komputerze deklaruje MSRP lub MVRP na { $interface }
host-state = Stan
host-streaming = Nadaje
host-waiting = Czeka na listener
host-listening = Nasłuchuje
host-bound = Powiązany, czeka na talker
host-unbound = Niepowiązany
host-audio-from = Dźwięk z
host-audio-to = Dźwięk do
host-channels = Kanały
host-virtual-device = Urządzenie wirtualne
host-add-stream = Dodaj strumień
host-add-audio-input = Wejście audio
host-add-audio-output = Wyjście audio
host-add-clock-input = Wejście zegara mediów
host-add-clock-output = Wyjście zegara mediów
host-remove-stream = Usuń strumień
host-silence = Cisza
host-tone = Ton testowy
host-nowhere = Donikąd
host-default-device = Urządzenie domyślne
host-remove = Usuń z tego komputera

mac-audio-device = Urządzenie audio
mac-no-audio-device = Brak, dopóki żaden strumień nie jest połączony
mac-entity-note = Tę encję uruchamia macOS. Dopóki któryś z jej strumieni jest połączony, macOS tworzy urządzenie audio, przez które aplikacje odtwarzają i nagrywają, z taką liczbą kanałów w każdą stronę, jaką określa konfiguracja.
mac-open-audio-midi-setup = Otwórz Ustawienia Audio MIDI
mac-avb-off = AVB jest wyłączone na { $interface }, więc ten Mac nie ma własnej encji AVB. Włącz je w przeglądarce urządzeń sieciowych w Ustawieniach Audio MIDI.
mac-avb-held = Gdy triib jest otwarty, własne AVB tego Maca na { $interface } nie odpowiada innym kontrolerom.
mac-alarm-own-clock = Gubi odbierane audio, gdy synchronizuje się z { $clock }
mac-follow-clock = Synchronizuj z { $source }

listen-section = Odsłuch
listen-start = Odsłuchuj
listen-stop = Zatrzymaj odsłuch
listen-source = Odsłuchuje
listen-received = To, co odbiera
listen-sent = To, co wysyła w strumieniu { $number } ({ $channels } kan.)
listen-sent-needs-macos = Słuchanie tego, co wysyła ten Mac, wymaga systemu macOS 14.2 lub nowszego.
listen-channels = Kanały
listen-channel = Kanał { $number }
listen-channel-pair = Kanały { $first }–{ $last }
listen-output = Wyjście
listen-default-output = Wyjście domyślne
listen-gain = Wzmocnienie
listen-gain-db = { $db } dB
listen-starting = Uruchamianie…
listen-waiting-input = Oczekiwanie na { $device }, które macOS tworzy, dopóki któryś ze strumieni encji jest połączony.
listen-waiting-output = Oczekiwanie na { $device }.
listen-playing = Odtwarzanie, szczyty { $db } dB
listen-playing-silent = Odtwarzanie, cisza
