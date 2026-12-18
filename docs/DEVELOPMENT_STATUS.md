# Geliştirme durumu

## 18 Aralık 2026 · Oynanış düzeltmeleri

- Prolog ve Bölüm I’in Türkçe ve İngilizce metinleri yeniden düzenlendi. Açılışta karakter kendi sesini televizyondan duyuyor. Defterde çizimlerden faturalara geçiş, durak ve park kapısındaki karşılaşmalar, Mara’nın adını sorması ve salıncak anısı birbirine bağlandı.
- Başlangıç rehberi yataktan kalkınca en fazla 10 saniye görünüyor. İlk etkileşimde veya günlük açıldığında kapanıyor. Günlükteki Rehber düğmesi aynı sayfaya geri dönüyor. Mavi odak tuşu salıncaktan sonra rehbere ekleniyor.
- Daire haritası oda çizimini 1/8 ölçekte kullanıyor. Şifonyer ve takvim yeniden çizildi. Marketin açık girişi mavi odakta da korunuyor. Sokak yazıları çevredeki tabelalara yerleştirildi. Telefon ve seçimler ekranın altına alındı.

- Yeni oyunda önce yatağın üzerinden tavan çatlağı, ardından yatak kenarından botlar görülüyor. Kamera yatağın yanından yükselip oda görünümüne geçiyor. R geçişi atlıyor. Sabit görüntü ayarı kamera hareketini kapatıyor.
- Görev ve konuşma panelleri metne göre boyutlanıyor. Konuşmacı adı ve tırnaklı replik iki dilde de ayrı gösteriliyor. Tabaklar, not, takvim ve saat oda çiziminin parçası. Market kedisi altı yürüyüş karesiyle kaba yaklaşıyor, başını eğiyor ve yedikten sonra uzaklaşıyor.
- Parkta bankı tutmayı kabul edince hedef bankın sağ ucunu gösteriyor. Halkayı alınca hedef sağ çiçekliğin musluğuna geçiyor. İki yardım da isteğe bağlı. Salıncak anısından sonra harita önce park çıkışını, sokakta kafe camını işaretliyor.
- Mavi odakta taş basamaklar ve ıslak ayak izleri ikinci sokak çizimiyle beliriyor. Elias görüşü kapatıyorsa konuşma sırasında kenara çekiliyor. Okuldaki çocuk ve tren pervazın arkasında. Bölümün bitiş metni pencere konuşmasından sonra görünüyor.
- Ana menü ve duraklatma menüsü aynı Ayarlar ekranını açıyor. Dil, ses, hareket, tam ekran ve mini harita burada değiştiriliyor. Dil değişikliği açık konuşmaya, seçimlere ve telefona yansıyor.
- Devam Et otomatik kaydı açıyor. Oyun Yükle ekranında otomatik kaydın yanında beş manuel yuva var. Duraklatma menüsünden manuel kayıt yapılabiliyor. Her yuva kendi yedeğini tutuyor. Kayıtlar konumu ve son tamamlanmış olayı saklıyor. Ara sahnenin veya konuşmanın ortasında kaydedince son tamamlanmış olaydan devam ediliyor.
- Altı mekânın çizimli mini haritasında mavi ok oyuncunun yönünü, altın baklava hedefi, açık renk kareler çıkışları gösteriyor. Günlük düğmesi fareyle açılıyor. Soldan not seçilebiliyor. Metnin üzerinde tekerlekle veya alttaki düğmelerle sayfa değişiyor.
- Elias ve aynadaki yansıması aynı çizimden geliyor. Yandan yürüyüş sekiz kareli. Oyuncunun katettiği mesafe adımları ve sesleri eşliyor. Dört adım sesinin tepe seviyesi önceki sürüme göre 10,7 dB daha düşük. Kulaklıkla dinleme yapılmadı.
- Altı mekân için karakter boyları ayrı ayarlandı. Mara ve otomobil büyütüldü. Duraktaki yabancı, okul penceresindeki çocuk ve tren yeni çizimlerle gösteriliyor. Aracın çarpışma ve etkileşim alanları yeni gövdesine göre ayarlandı.
- Godot 4.8 ile `tests/polish_test.tscn` içinde 384 kontrol geçti. İki dilde metin yerleşimi, telefon ve seçim panelleri, harita koordinatları, geçici rehber, kayıtlar ve fareyle günlük kullanımı sınandı. İlerleme testinde 30, 60 ve 120 FPS hızlarının her birinde 498 kontrol geçti. Yürüyüş testi 17 etkileşimle okula ulaştı. Oyun görüntüleri 960 × 540 ve 1280 × 720 çözünürlüklerde kontrol edildi.

## 18 Aralık 2026 · 0.0.5-dev

**P01–P03 ve I01–I06 oynanabilir.** Bu yerel geliştirme sürümünün son sahnesi okul penceresindeki çocuktur. **İlk eksik sahne II01, İlk yoklama.** İmzalı kâğıt, tam ad ve çocuğun üç diyalog dalı bu aşamada açılmıyor. II–V ve beş final henüz oynanamıyor. Kayıtta final alanı boş kalıyor.

Kaynak olarak `How_to_Live_Again_v2.md` kullanıldı. Anlatı ile uygulama koşulları arasındaki farklarda rehberdeki dal koşulları izlendi. [Sahne karşılaştırması ve kabul testleri](STORY_V2.md) ayrıntıları veriyor.

| Kimlik | Oynanabilir bölüm | İlgili dosyalar |
| --- | --- | --- |
| P01–P02 | Yatakta vuruşlar, 03.17, takvim, tabaklar, not, televizyon, fotoğraf ve ayna | `scenes/apartment.tscn`, `scripts/apartment.gd`, `scripts/pixel_room_painter.gd` |
| P03 | Defter, küçük anahtar, çekmece, bilet, ev anahtarı, mesaj, eşik başlığı | `scripts/apartment.gd`, `scripts/game_manager.gd` |
| I01–I02 | Yedi kapı, pano, market, kedi, araba, durak ve park kapısında alternatif karşılaşma | `scenes/exterior.tscn`, `scripts/exterior.gd`, `scripts/chapter_painter.gd` |
| I03–I04 | Mara, bank, sulama, çay, salıncağın anısı, ad, mavi odak ve tekrar oynatma | `scripts/exterior.gd`, `scripts/chapter_painter.gd`, `scripts/hud.gd` |
| I05–I06 | Kafe camında iki ayrı odak, kulübenin üç dalı, değişen sokak, ters yağmur, yan merdiven ve okul | `scripts/exterior.gd`, `scripts/pixel_exterior_painter.gd`, `scripts/rain.gd` |
| Ortak sistemler | İngilizce ve Türkçe, sabit görüntü ve anında metin, günlük, kayıt dönüşümü, ses | `scripts/story_text.gd`, `scripts/main_menu.gd`, `scripts/journal.gd`, `scripts/save_system.gd`, `scripts/sound.gd` |

## Doğrulama

Godot 4.8 konsol sürümü, geçici proje kopyaları ve ayrı test kayıtları kullanıldı. Oyuncunun gerçek kayıt dosyası test sırasında değiştirilmedi.

| Kontrol | Sonuç |
| --- | --- |
| Başlangıç sürümü `953decb` | 30, 60 ve 120 FPS’de ayrı ayrı 176 kontrol geçti. |
| Temiz içe aktarma, `tests/smoke_test.gd`, ana menü, `tests/gameplay_flow_test.tscn` | Geçti. |
| `tests/progression_test.tscn` | 30, 60 ve 120 FPS’de ayrı ayrı 471 kontrol geçti. Üç rotada da 0 başarısız kontrol. |
| `tests/walk_test.tscn` | 60 FPS’de yataktan okul penceresine kadar 17 etkileşim geçti. Karakterin konumu ve hikâye durumu test tarafından değiştirilmedi. |
| Eski kayıt dönüşümü | Tamamlanmış bir Bölüm I kaydının kopyası I06 okul eşiğinde açıldı. Mavi odak açık, final alanı boş kaldı. Oluşan `.v1.bak` dosyasının SHA-256 değeri eski kayıtla eşleşti. |
| Görüntü kontrolü | Godot grafik modunda 1280 × 720 Türkçe ekranlar alındı. Oda, koridor, market, sokak, park, anı, okul, günlük ve menü incelendi. |

Senaryo testleri belirli etkileşimleri yakın mesafeden sınar. Ayrı yürüyüş testi rotayı hareket eylemleri ve tuş olaylarıyla geçer. Bunlar okuma süresi ölçümü değildir. 20–30 dakikalık ilk kesit ve tam bölüm süreleri gerçek oyuncularla doğrulanmadı. Fiziksel kontrolcü, hoparlör, Windows dışa aktarımı ve Steam paketi denenmedi.

## Yeni oyuna başlarken

Ana menüden dil ve sunum biçimi seçilebilir. Varsayılan dil İngilizcedir. Eski tamamlanmış kayıt okul eşiğine gelir. Güncellenen başlangıcı görmek için yeni oyun seçilir. Kayıt biçimi yükseltilirken eski dosyanın ayrı kopyası saklanır. `Tab` günlük, `P` telefon, `Q` mavi odak, `E` etkileşim, `R` açılış veya salıncak anısını atlama, `Esc` geri veya duraklatmadır.
