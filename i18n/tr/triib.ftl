# triib's interface text in Turkish. Term choices: docs/glossary/tr.md.

## Language

language-name = Türkçe

## Common

common-close = Kapat
common-more = Daha fazla
common-keep-toolbar-shown = Araç çubuğunu sürekli göster
common-auto-hide-toolbar = Araç çubuğunu otomatik gizle

## Settings

settings-title = Ayarlar
settings-general = Genel
settings-appearance = Görünüm
settings-language = Dil
settings-language-system = Sistem varsayılanı: { $language }
settings-language-note = Metin alanlarına sistemin giriş dilinde yazılır.
settings-appearance-system = Sistem
settings-appearance-light = Açık
settings-appearance-dark = Koyu
settings-colors = Renkler
settings-system-accent = Sistemin vurgu rengini kullan
settings-accent-picked = Aşağıdaki renk, triib'in renklerinin temelini oluşturur.
settings-accent-omarchy = Omarchy temasından: { $theme }.
settings-accent-desktop = Masaüstünün vurgu renginden.
settings-accent-none = Masaüstünün vurgu rengi yok, bu yüzden aşağıdaki renk kullanılıyor.
settings-motion = Hareket
settings-animations = Animasyonlar
settings-animations-note = Bir şey değiştiğinde yaylanma ve kayma efektleri.
settings-animations-reduced = Masaüstü azaltılmış hareket istiyor, bu yüzden triib hareketsiz kalıyor.
settings-outside-control = Dışarıdan denetim
settings-allow-outside-control = Dışarıdan denetime izin ver
settings-allow-outside-control-note = Claude Code gibi ajanlar, triib --mcp aracılığıyla AVB ağınızı görüp değiştirebilir. triib her yeni ajandan önce sorar.
settings-allowed-agents = İzin verilenler: { $agents }
settings-forget-agents = Unut
settings-phones = Telefonlar ve tabletler
settings-allow-phones = Telefonlara ve tabletlere izin ver
settings-allow-phones-note = Telefon veya tabletteki triib uygulaması bu bilgisayarı ağınızda bulabilir, onun üzerinden AVB ağınızı görebilir ve değiştirebilir. Her cihazı bir kez eşlersiniz.
settings-phones-port = Bir telefon triib'e ulaşamıyorsa bu bilgisayarın güvenlik duvarında { $port } numaralı TCP bağlantı noktasına izin verin.
settings-phones-failed = Telefonlar triib'e ulaşamıyor: { $error }
settings-phone-remove = Kaldır
update-restarts-entities = Güncelleme bu bilgisayarın AVB varlıklarını da yeniden başlatır, bu yüzden akışları kısa bir süre durur.
update-held-firmware = Bir cihaz yeni ürün yazılımı alıyor. Bu iş bitince güncelleyin.
settings-storage = Depolama
settings-storage-presets = Ön ayarlar klasörü
settings-storage-apply = Uygula
settings-storage-choose = Seç…
settings-storage-note = Eski bir konumda saklanan ön ayarlar orada kalır; kullanmaya devam etmek için onları yeni konuma taşıyın. triib ayarları { $file } dosyasına kaydedilir.
dialog-choose-presets = Ön ayarlar klasörünü seçin
settings-full-path = ~/Documents/triib gibi tam bir yol kullanın.
settings-folder-missing = { $path } adlı bir klasör yok. Önce oluşturun ya da bir klasör seçin.
settings-path-is-file = { $path } bir dosya, klasör değil.
settings-cannot-write = triib, { $path } konumuna yazamıyor: { $error }.
app-file-dialog-failed = Dosya iletişim kutusu gösterilemedi: { $error }
agent-prompt-title = { $agent } triib'i denetleyebilsin mi?
agent-prompt-body = { $agent }, triib'in dışarıdan denetimini kullanmak istiyor: ağınızdaki varlıkları görmek ve değiştirmek, akışları bağlamak, biçimleri, saatleri ve adları ayarlamak için. Dışarıdan denetimi Ayarlar'dan kapatabilirsiniz.
agent-prompt-allow = İzin ver
agent-prompt-deny = İzin verme

phone-prompt-title = { $phone } triib ile eşlensin mi?
phone-prompt-body = { $phone } şu rakamları gösteriyor: { $digits }. Yalnızca rakamlar aynıysa eşleyin. Ardından AVB ağınızı görebilir ve akışları bağlayabilir. Ayarlar'dan kaldırabilirsiniz.
phone-prompt-allow = Eşle

common-cancel = İptal
common-save = Kaydet
common-not-set = Ayarlanmadı
common-unnamed = Adsız
common-none = Yok
common-mac-address = MAC adresi
common-list-separator = {", "}

## Network interfaces

interface-up = etkin
interface-link-down = link yok
interface-wireless = kablosuz
interface-hardware-clock = donanım saati
interface-hardware-clock-named = donanım saati { $clock }
interface-virtual = sanal

## Toolbar

toolbar-choose-interface = Bir arayüz seçin
toolbar-interface = Ağ arayüzü
toolbar-filter-interfaces = Arayüzleri filtrele
toolbar-hide-virtual = Sanal arayüzleri gizle
toolbar-hide-wireless = Kablosuz arayüzleri gizle
toolbar-hide-unclocked = Donanım saati olmayan arayüzleri gizle
toolbar-connections = Bağlantılar
toolbar-network = Ağ
toolbar-entities = Varlıklar
toolbar-rediscover = Her varlıktan kendini duyurmasını iste
toolbar-rescan = Tüm varlıkları temizle ve yeniden tara
toolbar-search = Varlıklarda ve akışlarda ara
toolbar-presets = Ön ayarlar
toolbar-log = Günlük
toolbar-inspector = İnceleyici
toolbar-settings = Ayarlar
toolbar-close-window = Pencereyi kapat

## The macOS menu bar, named as in macOS's own apps

menu-about = triib Hakkında
menu-settings = Ayarlar…
menu-services = Hizmetler
menu-hide = triib'i Gizle
menu-hide-others = Diğerlerini Gizle
menu-show-all = Tümünü Göster
menu-quit = triib'den Çık
menu-file = Dosya
menu-presets = Ön ayarlar…
menu-close-window = Pencereyi Kapat
menu-edit = Düzen
menu-cut = Kes
menu-copy = Kopyala
menu-paste = Yapıştır
menu-select-all = Tümünü Seç
menu-view = Görüntü
menu-full-screen = Tam Ekrana Geç
menu-window = Pencere
menu-minimize = Simge Durumuna Küçült
menu-zoom = Büyüt/Küçült
menu-bring-all-to-front = Tümünü Öne Getir
menu-help = Yardım
menu-website = triib Web Sitesi
menu-release-notes = Sürüm Notları

## The network's state, in place of a view

state-no-interface = Arayüz yok
state-no-interface-note = Varlıkları keşfetmek için AVB ağındaki arayüzü seçin.
state-starting = Başlatılıyor
state-starting-note = { $interface } açılıyor.
state-listening = Dinleniyor
state-listening-note = { $interface } üzerindeki varlıklar kendilerini duyurdukça burada görünür.
state-permission-needed = İzin gerekli
state-npcap-needed = Npcap gerekli
state-get-npcap = Npcap'i indir
state-copy-command = Komutu kopyala
state-permission-watch = Komut çalıştırıldığında triib kendiliğinden devam eder.
state-cannot-use = { $interface } kullanılamıyor
state-try-again = Yeniden dene

## Entity list

entities-none-yet = Henüz varlık yok
entities-none-yet-note = Ağdaki her varlık; rolleri, SR sınıfları ve saatiyle birlikte.
entities-filter = Varlıkları filtrele
entities-hide-others = Diğer cihazların varlıklarını gizle
entities-hide-controllers = Denetleyicileri gizle
entities-hide-other-domains = Bu bilgisayarın saat alanı dışındaki varlıkları gizle
entities-hidden = { $count ->
    [one] { $count } varlık gizli
   *[other] { $count } varlık gizli
}

## Inspector

inspector-title = İnceleyici
inspector-entity = Varlık
inspector-streams = Akışlar
inspector-controls = Kontroller
inspector-diagnostics = Tanılama
inspector-descriptors = Tanımlayıcılar
inspector-select = Ayrıntılarını görmek için bir varlık seçin.
inspector-offline = { $entity } çevrim dışı.
inspector-heard = Kendini duyurmuyor: triib onu gönderdiği komutlardan duydu ve komutsuz 5 dakika geçene kadar listede tutar.
inspector-rename = Yeniden adlandır
inspector-name = Ad
inspector-identify = Tanımla
inspector-model-not-read = Varlık modeli okunmadı.
inspector-no-streams = Akış yok.
inspector-no-controls = Gösterilecek kontrol yok.
inspector-no-diagnostics = Arayüz veya sayaç bildirilmedi.
inspector-reading = Tanımlayıcılar okunuyor, şu ana kadar { $count }.
inspector-read-failed = Varlık modeli okunamadı: { $reason }.

entity-section = Varlık
entity-name = Ad
entity-triib-controller = triib denetleyicisi
entity-triib-on = { $host } üzerinde triib
entity-triib-here = Bu bilgisayarda triib
entity-controller-on = { $host } üzerinde denetleyici
entity-controller-here = Bu bilgisayarda denetleyici
entity-controller-at = { $mac } adresinde denetleyici
entity-group = Grup
entity-product = Ürün
entity-firmware = Ürün yazılımı
entity-serial-number = Seri numarası
entity-configuration = Yapılandırma
entity-configuration-of = { $name } ({ $number }/{ $count })
entity-configuration-holds = { $inputs } giriş, { $outputs } çıkış, { $channels } kanallı akışlar
entity-configuration-holds-mixed = { $inputs } giriş, { $outputs } çıkış
entity-configuration-numbered = Yapılandırma { $number }
entity-milan = Milan
entity-media-clock = Medya saati
entity-clock-domain = Saat alanı
entity-sampling-rate = Örnekleme hızı
clock-source-numbered = Kaynak { $index }
rate-pull = pull { $pull }

stream-format = Biçim
stream-picture-size = Görüntü boyutu
stream-id = Akış ID'si
stream-destination = Hedef
stream-max-transit = Azami geçiş süresi
stream-listeners = Dinleyiciler
stream-listener-gone = { $entity } giriş { $input }, çevrim dışı
stream-disconnect-listener = Bağlantıyı kes
stream-preview = Önizle
preview-stop = Durdur
preview-waiting = Görüntü bekleniyor
preview-counts = Görüntü { $pictures }, kayıp çerçeve { $lost }, geç { $late }
preview-failed = Önizleme yok: { $reason }

avb-interfaces = AVB arayüzleri
avb-interface = Arayüz
avb-interface-clock-identity = Saat kimliği
avb-interface-grandmaster = Grandmaster
avb-interface-grandmaster-domain = { $grandmaster }, alan { $domain }
avb-interface-peer-delay = Peer delay
avb-interface-running = Çalışan
avb-interface-none-reported = Bildirilmedi
avb-interface-path = Yol
avb-interface-own-grandmaster = Kendisi grandmaster
avb-interface-hops = { $count ->
    [one] Grandmaster'dan { $count } atlama uzakta
   *[other] Grandmaster'dan { $count } atlama uzakta
}
avb-interface-link-up = Link kuruldu
avb-interface-link-down = Link koptu
avb-interface-grandmaster-changes = Grandmaster değişiklikleri
avb-interface-frames-sent = Gönderilen çerçeveler
avb-interface-frames-received = Alınan çerçeveler
avb-interface-crc-errors = CRC hataları

tree-firmware = Ürün yazılımı { $version }
tree-descriptor-types = { $count ->
    [one] { $count } tanımlayıcı türü
   *[other] { $count } tanımlayıcı türü
}
tree-clock = Saat
tree-clock-source-from = { $kind }, kaynak: { $location } { $index }
tree-clock-domain-using = Kullanılan: { $source }
tree-clusters = { $count ->
    [one] { $count } küme
   *[other] { $count } küme
}
tree-maps = { $count ->
    [one] { $count } eşleme
   *[other] { $count } eşleme
}

advert-not-advertised = Duyurulmadı
advert-identity = Kimlik
advert-entity-id = Varlık ID'si
advert-entity-model = Varlık modeli
advert-roles = Roller
advert-talker = Talker
advert-listener = Listener
advert-clock = Saat
advert-gptp-domain = gPTP alanı
advert-sr-classes = SR sınıfları
advert-indexes = Varlık modeli dizinleri
advert-identify-control = Tanımlama kontrolü
advert-avb-interface = AVB arayüzü
advert-advertising = Duyuru
advert-valid-time = Geçerlilik süresi
advert-available-index = Kullanılabilirlik dizini
advert-association = İlişkilendirme
advert-capabilities = Yetenekler

## Status bar

status-entities = { $count ->
    [one] { $count } varlık
   *[other] { $count } varlık
}
status-not-discovering = Keşif yapılmıyor
status-discovering = Keşif yapılıyor
status-discovering-as = { $controller } olarak keşif yapılıyor
status-stopped = Bir hata nedeniyle durdu
status-alarm = Alarm
status-alarm-of = { $entity }: { $alarm }
status-alarm-more = { $alarm } ve { $count } tane daha

## Descriptions of entities, shared by the views

role-talker = talker { $count }
role-listener = listener { $count }
role-controller = denetleyici
role-none = rol yok
classes-a-and-b = A ve B
clock-no-gptp = gPTP yok

read-not-read = Okunmadı
read-reading = Okunuyor, şu ana kadar { $count }
read-ready-unreadable = Hazır, { $count } okunamayan
read-ready-cached = Hazır, önbellekten
read-ready = Hazır
read-failed = Başarısız: { $reason }

milan-no = Hayır
milan-before-1-3 = 1.3 öncesi
milan-certified = { $version }, sertifikalı { $certification }
milan-not-certified = { $version }, sertifikasız

outcome-status = durum { $status }
outcome-no-response = yanıt yok
outcome-not-possible = mümkün değil
outcome-connect = { $talker } ile { $listener } bağlanamadı: { $reason }.
outcome-disconnect = { $listener } bağlantısı kesilemedi: { $reason }.
outcome-disconnect-listener = { $listener }, { $talker } bağlantısından ayrılamadı: { $reason }.
outcome-identify = { $entity } tanımlanamadı: { $reason }.
outcome-rename = { $what } “{ $name }” olarak yeniden adlandırılamadı: { $reason }.
outcome-rename-group = { $entity } varlığının grubu “{ $name }” olarak yeniden adlandırılamadı: { $reason }.
outcome-format-streaming = { $stream } akışının biçimi değiştirilemedi: akış sürüyor. Önce bağlantısını kesin.
outcome-format = { $stream } akışının biçimi değiştirilemedi: { $reason }.
outcome-picture-size-streaming = { $stream } akışının görüntü boyutu değiştirilemedi: akış sürüyor. Önce bağlantısını kesin.
outcome-picture-size = { $stream } akışının görüntü boyutu değiştirilemedi: { $reason }.
outcome-max-transit-time = { $stream } akışının azami geçiş süresi değiştirilemedi: { $reason }.
outcome-max-transit-time-streaming = { $stream } akışının azami geçiş süresi değiştirilemedi: akış sürüyor. Önce bağlantısını kesin.
outcome-sampling-rate = { $entity } varlığının örnekleme hızı değiştirilemedi: { $reason }.
outcome-clock-source = { $entity } varlığının saat kaynağı değiştirilemedi: { $reason }.
outcome-configuration = { $entity } varlığının yapılandırması değiştirilemedi: { $reason }.
outcome-configuration-streaming = { $entity }, akışları sürerken yapılandırmasını korur: önce bağlantılarını kesin.
outcome-map = { $entity } varlığında kanal eşlenemedi: { $reason }.
outcome-unmap = { $entity } varlığında kanal eşlemesi kaldırılamadı: { $reason }.
outcome-control = { $entity } varlığında “{ $control }” ayarlanamadı: { $reason }.
outcome-control-numbered = { $entity } varlığında { $index } numaralı kontrol ayarlanamadı: { $reason }.

stream-not-connected = Bağlı değil
stream-from = Kaynak: { $stream }
stream-from-receiving = Kaynak: { $stream }, alınıyor
stream-from-waiting = Kaynak: { $stream }, talker bekleniyor
stream-from-failed = Kaynak: { $stream }, talker'ın rezervasyonu başarısız: { $reason }
stream-sending-to = { $destination } adresine gönderiliyor

failure-no-response = yanıt vermedi
failure-refused = { $status } ile reddetti
failure-malformed = yanıtı çözümlenemedi
failure-on-this-computer = bu bilgisayarda çalışıyor; başka bir bilgisayardan okuyun

msrp-failure-1 = yetersiz bant genişliği
msrp-failure-2 = yetersiz köprü kaynakları
msrp-failure-3 = trafik sınıfı için yetersiz bant genişliği
msrp-failure-4 = akış ID'si başka bir talker tarafından kullanılıyor
msrp-failure-5 = hedef adres zaten kullanılıyor
msrp-failure-6 = daha yüksek dereceli bir akış tarafından yerinden edildi
msrp-failure-7 = bildirilen gecikme değişti
msrp-failure-8 = çıkış portu AVB uyumlu değil
msrp-failure-9 = farklı bir hedef adres kullanın
msrp-failure-10 = MSRP kaynakları tükendi
msrp-failure-11 = MMRP kaynakları tükendi
msrp-failure-12 = hedef adres saklanamıyor
msrp-failure-13 = öncelik bir SR sınıfı önceliği değil
msrp-failure-14 = çerçeveler ortam için çok büyük
msrp-failure-15 = fan-in port sınırına ulaşıldı
msrp-failure-16 = kayıtlı bir akışın ilk değeri değişti
msrp-failure-17 = VLAN çıkış portunda engellendi
msrp-failure-18 = VLAN etiketleme çıkış portunda devre dışı
msrp-failure-19 = SR sınıfı önceliği uyuşmuyor
msrp-failure-unknown = bilinmeyen neden
msrp-failure-at = { $reason }, { $bridge } köprüsünde

## Entity list columns

column-vendor = Üretici
column-entity-image = Varlık görseli
column-vendor-image = Üretici görseli
column-model = Model
column-state = Durum
column-entity-model-id = Varlık modeli ID'si
column-talker-streams = Talker akışları
column-listener-streams = Listener akışları
column-avb-lite = AVB Lite
column-egress = Çıkış trafiği
column-wireless = Kablosuz

## Settings file

settings-no-place = Ayarları saklayacak bir yer yok: ana klasör bilinmiyor.
settings-unusable = { $path } kullanılamadı: { $error }.
settings-unsaved = { $path } kaydedilemedi: { $error }.

column-remove = Sütunu kaldır
column-move-left = Sola taşı
column-move-right = Sağa taşı
column-add = Sütun ekle
common-percent = %{ $value }

## Network view

netmap-empty = Henüz gösterilecek ağ yok
netmap-empty-note = Varlıklar okunup hangi saat alanında olduklarını bildirdikten sonra burada görünür.
netmap-focus-clock-path = { $name } saat yolu
netmap-focus-streams = { $name } akışları
netmap-showing = { $what } gösteriliyor
netmap-devices = { $count ->
    [one] { $count } cihaz
   *[other] { $count } cihaz
}
netmap-bridges = { $count ->
    [one] { $count } köprü
   *[other] { $count } köprü
}
netmap-help-toggle = Harita nasıl okunur
stream-numbered = Akış { $index }
netmap-bridge = Köprü
netmap-access-point = Erişim noktası
netmap-plain-switch = AVB olmayan switch
netmap-device = Cihaz
netmap-this-computer = Bu bilgisayar
netmap-connected = Bağlı
netmap-advertised = Duyuruldu, hazır listener yok
netmap-advertised-unknown-domain = Duyuruldu, hazır listener yok ({ $listener } için saat alanı bilinmiyor)
netmap-failed-at = { $bridge } köprüsünde rezervasyon başarısız: { $reason }
netmap-failed = Rezervasyon başarısız: { $reason }
netmap-no-bridge-on = { $interface } üzerinde köprü algılanmadı
netmap-cannot-listen-on = { $interface } üzerinde gPTP dinlenemiyor
netmap-behind-plain-switch = AVB olmayan switch'in arkasında
netmap-on-this-computer = Bu bilgisayarda
netmap-path-not-reported = Yol bildirilmedi
netmap-gptp-not-reported = gPTP bildirilmedi
netmap-domain = gPTP alanı { $domain }
netmap-ptp-domain = PTP alanı { $domain }
netmap-domain-unknown = Alan bilinmiyor
netmap-synced = Senkronize
netmap-sync = Senkronizasyon
netmap-not-synced = Senkronize değil
netmap-triib-on = { $interface } üzerinde triib
netmap-through-count = { $count } geçen
netmap-out = { $count } giden
netmap-in = { $count } gelen
netmap-failed-count = { $count } başarısız
netmap-advertised-only = Yalnızca duyuruldu
netmap-failed-state = Başarısız
netmap-stream-item = { $talker } → { $listener } · { $state }
netmap-sending-unheard = Gönderiliyor, atanmış bilinen listener yok
netmap-no-listener = Bilinen listener yok
netmap-apart-no-path = Yolu bildirilmedi; { $grandmaster } grandmaster'ını izliyor
netmap-apart-unreported = gPTP durumunu bildirmedi
netmap-apart-no-neighbor = Bu bilgisayarın arayüzünde köprü algılanmadı
netmap-apart-cannot-listen = Bu bilgisayar kendi arayüzünde gPTP dinleyemiyor
netmap-apart-plain-switch = Bu bilgisayar AVB'ye katılmayan bir switch'in arkasında ve onu paylaşan hiçbir cihaz orada AVB Lite çalıştırmıyor, bu yüzden hiçbir alanda değil
netmap-apart-on-this-computer = Bu bilgisayarda çalışıyor; gPTP durumunu görmek için başka bir bilgisayardan okuyun
netmap-switch-state = AVB'ye katılmaz: aşağıdaki cihazların önündeki switch'leri temsil eder; bu cihazlar AVB köprüsü bulamadı, AVB Lite'a geçti ve aynı PTP grandmaster'ını izliyor
netmap-clock-tree = Saat ağacı
netmap-no-grandmaster = Grandmaster algılanmadı
netmap-grandmaster-is = Grandmaster: { $grandmaster }
netmap-needs-attention = Dikkat gerektiriyor
netmap-nodes-below = Alttaki düğümler
netmap-bridges-below = Alttaki köprüler
netmap-clock-path = Saat yolu
netmap-hops = Grandmaster'dan atlama sayısı
netmap-link-delay = Link gecikmesi
netmap-bridge-port = Köprü portu
netmap-link-drops = Link kopmaları
netmap-synced-to-grandmaster = Grandmaster ile senkronize
netmap-host-no-gptp = Senkronize değil: bu bilgisayar gPTP çalıştırmıyor
netmap-host-no-ptp = Senkronize değil: bu bilgisayar bu alanın grandmaster'ını izlemiyor
netmap-link-no-gptp = Senkronize değil: linkinde gPTP çalışmıyor
netmap-ptp-offset-high = Senkronize değil: grandmaster'dan { $offset } sapma, AVB Lite için izin verilen 50 µs sınırının üzerinde
netmap-ptp-no-offset = Senkronize değil: grandmaster'dan hiçbir sapma ölçmedi
netmap-audio = Ses
netmap-video = Video
netmap-media-clock-streams = Medya saati akışları
netmap-audio-streams = Ses akışları
netmap-video-streams = Video akışları
netmap-bound = { $count } atanmış
netmap-flowing = Akıyor
netmap-advertised-state = Duyuruldu
netmap-media-clock-stream = Medya saati akışı
netmap-audio-stream = Ses akışı
netmap-reaches = Ulaştığı yer
netmap-passing-count = { $count ->
    [one] { $count } geçen akış
   *[other] { $count } geçen akış
}
netmap-through = Geçen
netmap-passing-through = Geçtiği köprüler
netmap-sending = Gönderilen
netmap-receiving = Alınan
netmap-problems = Sorunlar
netmap-help-clock = Saat, grandmaster'dan her köprü üzerinden ağaçtaki her düğüme akar. Kesik gri çizgi, gPTP çalışmayan bir linktir. Saat yolunu incelemek için bir cihaza veya kablosuna tıklayın; seçimi temizlemek için arka plana tıklayın.
netmap-help-domains = Her bölge bir saat alanıdır. Bir gPTP alanında saat, grandmaster'dan AVB köprüleri üzerinden aşağı iner. Bir PTP alanında cihazlar AVB Lite çalıştırır ve grandmaster'larını uçtan uca izler; 50 µs içinde senkronize sayılır. Kesik çizgili kart, bazı cihazların arkasında AVB Lite'a geçtiği, AVB'ye katılmayan switch'leri temsil eder. Alanını başka hiçbir cihazla paylaşmayan bir cihazın kendi bölgesi vardır.
netmap-help-media-clock = Yalnızca medya saati (CRF) akışları, ses gibi çizilir: her linkte her akışın çerçeveleri için bir kablo, talker'a göre renklendirilmiş. Akışını incelemek için bir kabloya, akışlarını görmek için bir cihaza tıklayın; seçimi temizlemek için arka plana tıklayın.
netmap-help-video = Yalnızca video akışları, ses gibi çizilir: her linkte her akışın çerçeveleri için bir kablo, talker'a göre renklendirilmiş. Akışını incelemek için bir kabloya, akışlarını görmek için bir cihaza tıklayın; seçimi temizlemek için arka plana tıklayın.
netmap-help-audio = Her kablo bir akışın bir linkteki çerçevelerini gösterir; geçtiği her köprüye girer ve oradan çıkar. Multicast bir akışın, listener'larına giden yollar birlikte ilerlediği sürece tek bir kablosu vardır ve yolların ayrıldığı yerde dallanır; AVB Lite'ın gönderebildiği türden unicast bir akışın ise talker'dan her listener'a kendi kablosu vardır. Renk talker'a göredir: her talker'ın bir tonu vardır ve akışlarının her biri her dalda bu tonun bir açık ya da koyu halidir. Hareket eden noktalar, bilinen bir listener'ı olmadan gönderen bir talker'dan bile olsa, sesin aktığını gösterir; duran kırmızı çizgi başarısız bir rezervasyon, duran gri çizgi ise hazır listener'ı olmayan duyurulmuş bir akıştır; ikisi de rezervasyonun durduğu yerde biter. Ortadaki sütundaki cihazlar doğrudan grandmaster'ın köprüsüne bağlanır. Akışını incelemek için bir kabloya, tüm listener'larını görmek için paylaşılan bir kabloya, akışlarını görmek için bir cihaza tıklayın; seçimi temizlemek için arka plana tıklayın.

## Connections

matrix-nothing-shown = Gösterilecek akış yok
matrix-nothing-shown-note = Daha fazla akış görmek için aramayı veya filtreleri değiştirin.
matrix-empty = Bağlanacak akış yok
matrix-empty-note = Talker ve listener akışları, bu akışlara sahip varlıklar okunduğunda burada buluşur.
matrix-all-streams = Tüm akışlar
matrix-filter = Akışları filtrele
matrix-hide-unconnectable = Bağlanamayan akışları gizle
matrix-hide-lite = AVB Lite çalıştıran varlıkları gizle
matrix-hide-wireless = Kablosuz varlıkları gizle
matrix-hidden = { $count ->
    [one] { $count } akış gizli
   *[other] { $count } akış gizli
}
matrix-own = Bir varlığın çıkışları kendi girişlerine bağlanmaz.
matrix-working = Üzerinde çalışılıyor.
matrix-waiting-change = Bu girişteki son değişiklik bekleniyor.
matrix-connected = Bağlı ve alıyor. Bağlantıyı kesmek için tıklayın.
matrix-bound-waiting = Atanmış, talker'ın akışı bekleniyor. Bağlantıyı kesmek için tıklayın.
matrix-bound-failed = Atanmış, ancak talker'ın rezervasyonu başarısız: { $reason }. Bağlantıyı kesmek için tıklayın.
matrix-bound-formats-differ = Atanmış, ancak biçimler farklı: talker'ın gönderdiği { $sent }, girişin ayarı { $set }. Bağlantıyı kesmek için tıklayın.
matrix-formats-match = Biçimler uyuşuyor ({ $format }). Bağlamak için tıklayın.
matrix-format-must-change = Giriş { $sent } biçimini kabul ediyor ancak { $set } olarak ayarlı, bu yüzden biçimi değişene kadar çalmayabilir. Bir biçim seçmek için tıklayın.
matrix-format-input = Girişi şuna değiştir
matrix-format-both = İkisini de şuna değiştir
matrix-format-talker-busy = Talker başka listener'lara yayın yapıyor, bu yüzden biçimi değişmez.
matrix-format-anyway = Biçimleri değiştirmeden bağla
matrix-incompatible = Giriş { $sent } biçimini kabul etmiyor. Ayarı: { $set }.
format-samples-per-frame = { $format } (çerçeve başına { $count } örnek)
matrix-other-domain = Farklı saat alanlarında zaman tutuyorlar, bu yüzden aralarından hiçbir akış geçemez.
matrix-group-none = Bağlı değil. Akışları tek tek bağlamak için genişletin.
matrix-group-connected = { $count } bağlı. Her birini görmek için genişletin.
matrix-outputs-expand = { $count ->
    [one] { $count } akış çıkışı. Genişletmek için oka, incelemek için ada tıklayın.
   *[other] { $count } akış çıkışı. Genişletmek için oka, incelemek için ada tıklayın.
}
matrix-outputs-collapse = { $count ->
    [one] { $count } akış çıkışı. Daraltmak için oka, incelemek için ada tıklayın.
   *[other] { $count } akış çıkışı. Daraltmak için oka, incelemek için ada tıklayın.
}
matrix-inputs-expand = { $count ->
    [one] { $count } akış girişi. Genişletmek için oka, incelemek için ada tıklayın.
   *[other] { $count } akış girişi. Genişletmek için oka, incelemek için ada tıklayın.
}
matrix-inputs-collapse = { $count ->
    [one] { $count } akış girişi. Daraltmak için oka, incelemek için ada tıklayın.
   *[other] { $count } akış girişi. Daraltmak için oka, incelemek için ada tıklayın.
}
matrix-stream-inspect = { $detail } { $entity } varlığını incelemek için tıklayın.
matrix-point = Bir hücrenin üzerine gelin
matrix-point-note = ve talker'ını, listener'ını ve biçimlerinin uyuşup uyuşmadığını görün.
matrix-legend-waiting = Atanmış, akış bekleniyor
matrix-legend-trouble = Atanmış, bir sorun var
matrix-legend-open = Bağlanabilir
matrix-legend-change = Önce giriş biçimi değişmeli
matrix-legend-incompatible = Biçimler uyuşamaz
matrix-legend-other-domain = Başka saat alanı
matrix-talker-outputs = Talker çıkışları
matrix-listener-inputs = Listener girişleri

common-thousands-separator = {"."}

## Diagnostics

diag-since-start = Varlık başladığından beri sayıldı.
diag-stream-input = Akış girişi
diag-stream-output = Akış çıkışı
diag-locked = { $count ->
    [0] kilitlenmedi
    [one] bir kez kilitlendi
   *[other] { $number } kez kilitlendi
}
diag-lost-lock = { $count ->
    [0] kilit kaybedilmedi
    [one] kilit bir kez kaybedildi
   *[other] kilit { $number } kez kaybedildi
}
diag-frames-in = { $count ->
    [one] { $number } gelen çerçeve
   *[other] { $number } gelen çerçeve
}
diag-frames-out = { $count ->
    [one] { $number } giden çerçeve
   *[other] { $number } giden çerçeve
}
diag-media-locked = { $count ->
    [0] medya saatine kilitlenmedi
    [one] medya saatine bir kez kilitlendi
   *[other] medya saatine { $number } kez kilitlendi
}
diag-lost-media-lock = { $count ->
    [0] medya kilidi kaybedilmedi
    [one] medya kilidi bir kez kaybedildi
   *[other] medya kilidi { $number } kez kaybedildi
}
diag-interrupted = { $count ->
    [0] kesilmedi
    [one] bir kez kesildi
   *[other] { $number } kez kesildi
}
diag-out-of-sequence = { $count ->
    [one] { $number } sıra dışı çerçeve
   *[other] { $number } sıra dışı çerçeve
}
diag-media-resets = { $count ->
    [one] { $number } medya sıfırlaması
   *[other] { $number } medya sıfırlaması
}
diag-timestamps-uncertain = { $count ->
    [0] belirsiz zaman damgası yok
    [one] bir kez belirsiz zaman damgası
   *[other] { $number } kez belirsiz zaman damgası
}
diag-no-timestamp = { $count ->
    [one] { $number } zaman damgasız çerçeve
   *[other] { $number } zaman damgasız çerçeve
}
diag-unsupported-format = { $count ->
    [one] { $number } desteklenmeyen biçimde çerçeve
   *[other] { $number } desteklenmeyen biçimde çerçeve
}
diag-late = { $count ->
    [one] { $number } geç kalan çerçeve
   *[other] { $number } geç kalan çerçeve
}
diag-early = { $count ->
    [one] { $number } erken gelen çerçeve
   *[other] { $number } erken gelen çerçeve
}
diag-started = { $count ->
    [0] başlamadı
    [one] bir kez başladı
   *[other] { $number } kez başladı
}
diag-stopped = { $count ->
    [0] durmadı
    [one] bir kez durdu
   *[other] { $number } kez durdu
}
diag-reservation-failed = talker'ın rezervasyonu başarısız: { $reason }
diag-latency = { $microseconds } µs birikmiş gecikme

## AVB Lite

lite-active = Etkin
lite-active-untagged = Etkin, etiketsiz
lite-active-vlan = Etkin, VLAN { $vlan }
lite-capable = Destekleniyor
lite-mode = Mod
lite-mode-capable = AVB (AVB Lite destekli)
lite-because = Neden
lite-fallback-none = neden belirtilmedi
lite-fallback-endpoint = başka bir uç noktanın bildirimi geldi, yani aralarında AVB köprüsü yok
lite-fallback-unanswered = dokuz peer delay isteği yanıtsız kaldı
lite-fallback-responders = bir peer delay isteğine iki veya daha fazla yanıt geldi, yani switch bir AVB köprüsü değil
lite-fallback-configured = operatör veya bir denetleyici ayarladı
lite-fallback-other = profilin adlandırmadığı bir neden
lite-other-profile = Başka bir profil
lite-ptp-domain = { $profile }, alan { $domain }
lite-offset = Sapma
lite-offset-from = { $offset } (grandmaster: { $grandmaster })
lite-media-vlan = Medya VLAN'ı
lite-untagged = Etiketsiz
lite-unicast = Unicast
lite-fanout = { $count ->
    [one] Akış başına en fazla { $count } listener, sonra multicast
   *[other] Akış başına en fazla { $count } listener, sonra multicast
}
lite-link = Link
lite-bandwidth = Bant genişliği
lite-egress-of = { $used } / { $link }, { $share }
lite-egress-of-assumed = { $used } / { $link }, { $share }, gigabit link varsayıldı
lite-egress-reported = Varlığın kabul ettiği akışları kendi saydığı şekliyle.
lite-egress-worked-out = Bağlı akış çıkışlarının biçimlerinden hesaplandı.
lite-alarm-offset = PTP sapması { $offset }, AVB Lite için izin verilen 50 µs sınırının üzerinde
lite-alarm-egress = Çıkış trafiği linkin { $share } kadarı, akışlara izin verilen { $limit } sınırının üzerinde

## AVB Wireless

wireless-station = İstasyon
wireless-access-point = Erişim noktası
wireless-role = Rol
wireless-mode = Mod
wireless-time = Zaman
wireless-mode-a-ftm = Mode A, FTM üzerinden 802.1AS
wireless-mode-a-tm = Mode A, TM üzerinden 802.1AS
wireless-mode-b = Mode B, beacon çerçevelerinden
wireless-no-time = Zaman yok
wireless-other-mode = Profilin adlandırmadığı bir mod
wireless-locked = Kilitli
wireless-holdover = Holdover modunda
wireless-not-locked = Kilitli değil
wireless-row-locked = İstasyon, kilitli
wireless-row-holdover = İstasyon, holdover modunda
wireless-row-not-locked = İstasyon, kilitli değil
wireless-row-access-point = { $count ->
    [one] Erişim noktası, { $count } istasyon
   *[other] Erişim noktası, { $count } istasyon
}
wireless-link = Link
wireless-channel = kanal { $channel }
wireless-not-known = Bilinmiyor
wireless-signal = Sinyal gücü
wireless-rate = İletim hızı
wireless-ftm-valid = { $share } geçerli
wireless-rtt = gidiş-dönüş süresi { $rtt }
wireless-bursts = { $count ->
    [one] { $count } çerçevelik burst'ler
   *[other] { $count } çerçevelik burst'ler
}
wireless-not-as-capable = FALSE, { $reason }
wireless-reason-bursts = erişim noktası FTM burst'lerini üç veya iki dışında bir çerçeve sayısıyla veriyor
wireless-reason-measurement = erişim noktasıyla FTM de TM de yok
wireless-reason-signaling = erişim noktasından gPTP-capable Signaling mesajı yok
wireless-reason-other = profilin adlandırmadığı bir neden
wireless-servo = Servo hatası
wireless-stations = İstasyonlar
wireless-station-count = { $count ->
    [one] { $count } istasyon
   *[other] { $count } istasyon
}
wireless-no-ftm = FTM desteksiz
wireless-unserved = Hizmet verilmeyen listener'lar
wireless-frame-budget = Çerçeve bütçesi
wireless-frame-use = saniyede { $used } / { $budget } çerçeve
wireless-stream-frames = Akış çerçeveleri
wireless-frames-of = { $readdressed } istasyonlara, { $unmapped } listener'sız, { $dropped } düşürüldü, { $restored } istasyonlardan
wireless-class-a-allowed = İzin veriliyor
wireless-class-a-not-allowed = İzin verilmiyor
wireless-alarm-not-locked = Wi-Fi zamanı erişim noktasına kilitli değil
wireless-alarm-holdover = Wi-Fi zamanı holdover modunda, erişim noktasına olan kilit kaybedildi
wireless-alarm-unserved = { $count ->
    [one] Wi-Fi portunda { $count } listener hizmet almıyor, unicast sınırının üzerinde
   *[other] Wi-Fi portunda { $count } listener hizmet almıyor, unicast sınırının üzerinde
}

## Firmware updates, in the inspector: an entity's firmware images, each a
## memory object it takes new firmware in, such as "Firmware" and
## "Coprocessor firmware" named by the device

firmware-section = Ürün yazılımı güncellemeleri
firmware-image = Ürün yazılımı
firmware-takes = En fazla { $size }
firmware-update = Dosyadan güncelle…
firmware-stop = Güncellemeyi durdur
firmware-dismiss = Temizle
firmware-choose-title = { $image } için dosyayı seçin
firmware-read-failed = { $file } dosyası okunamadı: { $error }
firmware-empty = { $file } dosyası boş.
firmware-too-large = { $file } dosyası { $size } boyutunda, “{ $image }” ise en fazla { $most } alır.
firmware-no-network = triib ağda değil.
firmware-busy = Bu varlık için bir güncelleme zaten sürüyor.
firmware-size-mb = { $size } MB
firmware-size-kb = { $size } KB
firmware-starting = { $file } dosyasıyla başlatılıyor…
firmware-sending = { $file } dosyası gönderiliyor: %{ $percent }
firmware-stopping = Durduruluyor…
firmware-storing-percent = Kaydediliyor: %{ $percent }
firmware-storing = Kaydediliyor…
firmware-restarting = Kaydedildi. Yeniden başlıyor…
firmware-updated = { $file } dosyasıyla güncellendi
firmware-checking = { $file } dosyasıyla güncellendi. Yeni ürün yazılımını koruyup korumadığı denetleniyor…
firmware-went-back = Önceki ürün yazılımına, { $version } sürümüne geri döndü: yeni ürün yazılımı çalışmayı sürdürmedi.
firmware-came-back-other = Yeni ürün yazılımıyla değil, { $version } sürümüyle çalışarak geri geldi.
firmware-stopped = Durduruldu. Önceki ürün yazılımını korur.
firmware-failed-size = Dosya, alabileceğinden büyük.
firmware-failed-locked = Başka bir denetleyici bu varlığı kilitlemiş.
firmware-failed-no-response = Yanıt vermeyi bıraktı.
firmware-failed-gone = Çevrim dışı oldu.
firmware-failed = Güncellenemedi: { $reason }.
firmware-failed-write = Dosyayı bayt { $offset } konumunda reddetti: { $reason }.
firmware-failed-rejected = Dosyayı denetledi ve reddetti. Önceki ürün yazılımını korur.
firmware-failed-no-status = Dosyayı kaydedip kaydetmediğini bildirmedi.
firmware-confirm-title = Ürün yazılımı güncellensin mi?
firmware-confirm-body = { $entity }, { $file } dosyasını ({ $size }) “{ $image }” olarak alacak, ardından yeni ürün yazılımıyla yeniden başlayacak. Şu anda { $version } sürümünü çalıştırıyor. Geri gelene kadar akışları durur; bu yüzden gücünü ve bağlantısını kesmeyin.
firmware-confirm-cancel = İptal
firmware-confirm-update = Güncelle
firmware-confirm-anyway = Yine de güncelle
firmware-file = Bu dosya { $chip } için { $project } { $version }, ELF { $elf }.
firmware-confirm-coprocessor = Bir yardımcı işlemci, önceki ürün yazılımının hiçbir kopyasını saklamayabilir: bu dosya çalışmazsa cihazı kurtarmak için kablo gerekebilir. Yalnızca bu cihazda test edilmiş bir dosya gönderin.
firmware-doubt-coprocessor = Bu dosya bir yardımcı işlemciye ait, ancak “{ $image }” yardımcı işlemciye ait değil.
firmware-doubt-not-coprocessor = Bu dosya bir yardımcı işlemciye ait görünmüyor, ancak “{ $image }” bir yardımcı işlemciye ait.
firmware-doubt-learned = Geçen sefer “{ $image }”, { $chip } için { $project } aldı.
firmware-doubt-other = Bu dosya, geçen sefer “{ $image }” için alınan dosyaya benziyor.
firmware-unsigned = Dosya imzalı değil: imzaları denetleyen bir cihaz onu reddeder.
firmware-runs-already = Bu dosyayı zaten çalıştırıyor.

## Device log

device-log-section = Cihaz günlüğü
device-log-log = Günlük
device-log-show = Günlüğü göster
device-log-title = { $entity } varlığının günlüğü
device-log-following = İzleniyor
device-log-paused = Duraklatıldı
device-log-away = Çevrim dışı
device-log-copy = Kopyala
device-log-save = Kaydet…
device-log-empty = Cihazın günlüğü okundukça burada görünür.
device-log-boot = Önyükleme { $boot }, çalışma süresi { $seconds } sn
device-log-boot-reason = , sıfırlama nedeni { $reason }
device-log-boot-resets = { $count ->
    [one] , { $count } beklenmedik sıfırlama
   *[other] , { $count } beklenmedik sıfırlama
}
device-log-restarted = Cihaz yeniden başladı.
device-log-lost = { $count ->
    [one] { $count } bayt kayboldu, okunduğundan hızlı yazıldı.
   *[other] { $count } bayt kayboldu, okunduğundan hızlı yazıldı.
}
device-log-dropped = { $count ->
    [one] Cihaz { $count } satır düşürdü.
   *[other] Cihaz { $count } satır düşürdü.
}
device-log-went-away = Cihaz çevrim dışı oldu.
device-log-came-back = Cihaz geri geldi.
device-log-save-title = { $entity } varlığının günlüğünü kaydet
device-log-saved = { $path } konumuna kaydedildi
device-log-save-failed = { $path } konumuna kaydedilemedi: { $error }
device-log-crash = Çökme dökümü
device-log-crash-kept = { $size ->
    [one] { $size } bayt
   *[other] { $size } bayt
}
device-log-crash-empty = Yok
device-log-crash-starting = Okunuyor…
device-log-crash-reading = Okunuyor: { $done } / { $total } bayt
device-log-crash-saved = { $size } bayt, { $path } konumuna kaydedildi
device-log-crash-erasing = Siliniyor…
device-log-crash-erased = Silindi
device-log-crash-none = Çökme dökümü saklamıyor.
device-log-crash-busy = Başka bir çökme dökümü okunuyor.
device-log-crash-save = Dosyaya kaydet…
device-log-crash-save-title = { $entity } varlığının çökme dökümünü kaydet
device-log-crash-erase = Sil
device-log-erase-title = Çökme dökümü silinsin mi?
device-log-erase-body = { $entity }, elindeki çökme dökümünü artık saklamayacak. Çökmeyi incelemek için önce dökümü kaydedin.
device-log-erase-cancel = İptal
device-log-erase-confirm = Sil
device-log-network-stopped = triib'in ağı durdu.

## Log

log-all = Tümü
log-warnings = Uyarılar
log-pause = Duraklat
log-resume = Sürdür
log-clear = Temizle
log-empty = triib'in gönderdiği ve aldığı her ATDECC çerçevesi, en yenisi en üstte olmak üzere burada görünür.
log-none-match = Saklanan hiçbir çerçeve filtreyle eşleşmiyor.
log-frames = { $count ->
    [one] { $count } çerçeve
   *[other] { $count } çerçeve
}
log-shown-of = { $shown } / { $all } çerçeve
log-sent = Gönderildi
log-heard = Alındı
log-not-decoded = Çözümlenmedi
log-warning-short = control_data_length alanına göre çerçevenin sonundan { $missing } sekizli fazla veri var.
log-warning-undecodable = Çözümlenemiyor: { $error }.
log-warning-long-acmp = Bir Milan varlığının gönderemeyeceği uzun ACMP biçiminde (Milan 1.3, 5.5.2.2).

## Channel mappings

mapping-section = Kanal eşlemeleri
mapping-inputs = Girişler
mapping-outputs = Çıkışlar
mapping-port = port { $number }
mapping-fixed = sabit
mapping-not-read = Henüz okunmadı.
mapping-no-clusters = Küme yok.
mapping-no-streams = Ses akışı yok.
mapping-none = Eşleme yok.
mapping-not-mapped = Eşlenmedi
mapping-cluster-numbered = Küme { $index }

## Presets

presets-note = Bir ön ayar, her varlığın saat kaynaklarını, örnekleme hızlarını, akış biçimlerini, kontrollerini ve bağlantılarını saklar. Geri çağrıldığında yalnızca farklı olanlar değişir.
presets-none = Henüz kayıtlı ön ayar yok.
presets-connections = { $count ->
    [one] { $count } bağlantı
   *[other] { $count } bağlantı
}
presets-recall = Geri çağır
presets-delete = Sil
presets-no-place = Ön ayarları saklayacak bir yer yok: ana klasör bilinmiyor.
presets-undeletable = { $path } silinemedi: { $error }.
presets-saved = { $count ->
    [one] “{ $name }”, { $count } varlıkla kaydedildi.
   *[other] “{ $name }”, { $count } varlıkla kaydedildi.
}
presets-nothing-differs = “{ $name }” ön ayarından farklı bir şey yok.
presets-recalling = { $count ->
    [one] “{ $name }” geri çağrılıyor: { $count } değişiklik.
   *[other] “{ $name }” geri çağrılıyor: { $count } değişiklik.
}
presets-missing = { $report } Burada olmayan veya okunmamış: { $missing }.
presets-locked = Başka bir denetleyici kilitlemiş: { $locked }. Buradaki değişiklikler kilit kaldırıldığında uygulanır.
presets-deleted = “{ $name }” silindi.
presets-host-note = Bu bilgisayarın kendi varlıklarını da saklar ve geri çağrıldığında yeniden başlatır.
presets-host-endpoints = bu bilgisayarda { $count }
presets-starting-host = “{ $name }” için bu bilgisayarın varlıkları başlatılıyor; geri kalanı onlar dönünce gelecek.

## Controls

control-numbered = Kontrol { $index }
control-not-shown = Burada gösterilmiyor
control-option = Seçenek { $number }

## Network errors

network-permission = triib'in ham Ethernet çerçeveleri gönderip alabilmesi için izin gerekiyor.
network-needs-npcap = triib'in ham Ethernet çerçeveleri gönderip alabilmesi için Npcap gerekiyor.
network-npcap-administrators = Npcap ham Ethernet çerçevelerini yalnızca yöneticilerin gönderip almasına izin veriyor. triib'i yönetici olarak çalıştırın veya Npcap'i yalnızca yöneticiler seçeneği olmadan yeniden yükleyin.

matrix-stream-format = { $format }.
matrix-stream-format-state = { $format }. { $state }.

common-decimal-separator = {","}

## This computer's own entities

host-add-entity = Varlık ekle
host-new-entity = Ana bilgisayar varlığı { $number }
host-failed = Bu bilgisayara eklenemedi: { $reason }
host-needs-clock = Bu bilgisayarın kendi varlıkları PTP donanım saati olan kablolu bir arayüze ihtiyaç duyar
host-no-endpointd = Bu bilgisayarın kendi varlıkları avb-endpointd'ye ihtiyaç duyar, ancak kurulu değil
host-gptpd-silent = gptpd yanıt vermiyor, bu yüzden bu bilgisayarın akışları gPTP zamanını tutamıyor
host-starting = Başlatılıyor
host-starting-entity = { $name } başlatılıyor
host-setting-up = { $interface }, AVB için hazırlanıyor
host-no-link = { $interface } üzerinde bağlantı yok
host-starting-gptpd = gptpd başlatılıyor
host-no-gptpd = gptpd kurulu değil, bu yüzden bu bilgisayarın akışları gPTP zamanını tutamıyor. gptpd'yi triib'in ya da plaa'nın sürümlerinden yükleyin.
host-gptpd-refused = { $interface } üzerinde elle çalıştırılmış bir ptp4l gibi başka bir PTP programı çalışıyor, bu yüzden gptpd başlamayacak
host-waiting-network = Ağ bekleniyor
host-elsewhere = avb-endpointd { $interface } üzerinde başka bir kullanıcı için ya da root olarak çalışıyor, bu yüzden bu bilgisayarın varlıkları burada değil, orada çalışıyor
host-foreign-mrp = Başka bir program { $interface } üzerinde bu bilgisayarın adresinden MSRP veya MVRP bildirimleri yapıyor ve bu bilgisayarın akışlarının ihtiyaç duyduğu şeyleri geri çekebilir
host-alarm-foreign-mrp = Bu bilgisayardaki başka bir program { $interface } üzerinde MSRP veya MVRP bildirimleri yapıyor
host-state = Durum
host-streaming = Yayın yapıyor
host-waiting = Bir listener bekleniyor
host-listening = Dinleniyor
host-bound = Bağlı, talker bekleniyor
host-unbound = Bağlı değil
host-audio-from = Ses kaynağı
host-audio-to = Ses hedefi
host-channels = Kanallar
host-virtual-device = Sanal cihaz
host-add-stream = Akış ekle
host-add-audio-input = Ses girişi
host-add-audio-output = Ses çıkışı
host-add-clock-input = Medya saati girişi
host-add-clock-output = Medya saati çıkışı
host-remove-stream = Akışı kaldır
host-silence = Sessizlik
host-tone = Test tonu
host-nowhere = Hiçbir yere
host-default-device = Varsayılan aygıt
host-remove = Bu bilgisayardan kaldır

mac-audio-device = Ses aygıtı
mac-no-audio-device = Hiçbir akış bağlı değilken yok
mac-entity-note = Bu varlığı macOS çalıştırır. Akışlarından biri bağlı olduğu sürece macOS, uygulamaların çalıp kaydettiği ses aygıtını oluşturur; her yöndeki kanal sayısını yapılandırma belirler.
mac-open-audio-midi-setup = Audio MIDI Ayarı’nı aç
mac-avb-off = { $interface } üzerinde AVB kapalı, bu yüzden bu Mac’in kendine ait bir AVB varlığı yok. Audio MIDI Ayarı’nın ağ aygıtı tarayıcısında açın.
mac-avb-held = triib açıkken bu Mac’in kendi AVB’si { $interface } üzerinde diğer denetleyicilere yanıt vermez.
mac-alarm-own-clock = { $clock } kaynağını izlerken aldığı seste kayıp oluyor
mac-follow-clock = { $source } kaynağını izle

listen-section = Dinle
listen-start = Dinle
listen-stop = Dinlemeyi durdur
listen-source = Dinlenen
listen-received = Aldığı
listen-sent = { $number }. akışta gönderdiği ({ $channels } kanal)
listen-sent-needs-macos = Bu Mac’in gönderdiğini dinlemek için macOS 14.2 veya sonrası gerekir.
listen-channels = Kanallar
listen-channel = Kanal { $number }
listen-channel-pair = Kanal { $first }–{ $last }
listen-output = Çıkış
listen-default-output = Varsayılan çıkış
listen-gain = Kazanç
listen-gain-db = { $db } dB
listen-starting = Başlatılıyor…
listen-waiting-input = { $device } bekleniyor; macOS bunu, varlığın akışlarından biri bağlı olduğu sürece oluşturur.
listen-waiting-output = { $device } bekleniyor.
listen-playing = Çalıyor, tepe { $db } dB
listen-playing-silent = Çalıyor, sessiz
