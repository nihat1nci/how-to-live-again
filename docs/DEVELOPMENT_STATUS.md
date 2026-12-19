# Geliştirme durumu

## 19 Aralık 2026 · v0.0.9 · Unutulmuş Hatıralar

**Bölüm II’nin yedi sahnesi oynanabilir.** Öykü II07 sonunda, oyun salonunun camından hastane göründüğünde durur. III01 ve sonrası henüz oynanamaz. Kayıt biçimi sürüm 2 olarak kaldı.

### Oynama sırası

1. v0.0.7’de koridordaki üst kat kapısından ilerle. v0.0.8’in son kaydındaysan kütüphanenin sağındaki kapıdan eve gir.
2. **II05 · Tatil listesi**. Mutfak masasındaki kahvaltı notunu istersen al. Odada oyuncak trenin altındaki çekmeceyi aç. Çocukla birlikte pencereyi kaldır. Balkonda saksının canlı dalını seç, ipi sağdaki kafese bağla ve avluya çık.
3. **II06 · Noah’ın sol eli**. Piyanistin yanına otur. Konuşma bitince piyanoyu tekrar incele. Dört çizimi ve tatil listesini günlükten yeniden açabilirsin. Melodinin devamı sonraki bölümlere ait.
4. **II07 · Kaybeden kahve alır**. Yarış makinesindeki görüntüyle Prolog’da aldığın fotoğrafı karşılaştır. Atkıyı eşleştir, cuma biletini ve iki iletiyi oku. Sağdaki pencereden hastaneye bak.

### Denetim

- Godot 4.8 ile sahne yükleme, temel oynanış ve iki dilde 668 arayüz kontrolü geçti. 30, 60 ve 120 FPS’de ayrı ayrı 1.221 ilerleme kontrolü geçti. Klavye turunda yataktan hastane ışıklarına kadar 43 etkileşim kullanıldı.
- Eski kütüphane kaydı, kahvaltı kâğıdını atlama, kuru dalı seçip yeniden deneme, iki yeşil uç arasında kaydetme, oturmayı erteleme, müzik şeridini günlükten okuma ve hatalı atkı eşleştirmesinden dönme sınandı.
- Nora’nın konuşmasında ve iletilerin arasında kayıt yükleme denendi. İkinci iletiden önce hastane açılmadı. Bölüm sonunda mavi ve yeşil açık, kırmızı kapalı kaldı. Döngü sayacı ve final alanı değişmedi.
- Oyun içi görseller Türkçe ve İngilizce incelendi. Fiziksel oyun kumandasıyla tam tur ve oyuncu süre ölçümü yapılmadı. Seslendirme yerine altyazı, piyano motifi ve uzaktan siren efekti kullanıldı.

## 19 Aralık 2026 · v0.0.8 ön izlemesi · Unutulmuş Hatıralar

**II03 · Zemini olmayan sınıf** ve **II04 · Haritanın iki sahibi** oynanabilir. Koridordaki çocuk Elias’a dönüyor. Maçtan önce topu tutuyor, bahçeden dönünce eli cebinde bekliyor.

1. v0.0.7’de üst kat zilini duyduğun kaydı aç. Koridorun ortasındaki kapıdan yukarı çık.
2. Kapıya iğnelenen fotoğrafı incele. Fincandaki yazıyı okumak için fotoğrafı çevir. İstersen büyüt.
3. Pencereyi, öğretmen masasını ve saksılı sırayı istediğin sırayla yerleştir. Yanlışı geri alabilir veya bir parçanın yerini gösterebilirsin. Her doğru hamle kaydedilir.
4. Öğretmenin anısından sonra tahtanın yanındaki çizimi incele. İki taslağı karşılaştır ve sağdaki merdivenlerden kütüphaneye in.
5. İade kutusundaki kitabı incele. Haritayı şimdi çevirebilir ya da sonra **Günlük → Harita → Haritayı incele** yoluyla açabilirsin. Kitabı iade edip arka kapıdan dışarı bak.

Ön izleme çocukluk sokağında bitiyor. Sıradaki sahne **II05 · Tatil listesi**. Final seçimi yapılmıyor. Kayıt biçimi sürüm 2 olarak kaldı.

### Denetim

- Godot 4.8’de sahne yükleme ve temel oynanış geçti. İki dilde 538 arayüz ve kayıt kontrolü, 30, 60 ve 120 FPS’de ayrı ayrı 946 ilerleme kontrolü geçti. Son test günlüklerinde motor hatası veya uyarı yok.
- T04 için üç farklı parça sırası, yanlış hamleyi geri alma, iki parça yerindeyken elle kaydetme ve yükleme, son parçadan sonra yarıda kalan anıya dönme ve imza ödülünün tek olması sınandı.
- Klavyeyle yataktan çocukluk sokağına kadar 32 etkileşimle gidildi. İsteğe bağlı etkinliklere katılmadan ve haritanın arkasını açmadan ilerlenebildi. Kitabı iade ettikten sonra kayıt yükleyip günlükten eksik sayfayı edinme ve tekrar okuma da geçti.
- Oyun içi görseller, fare ve klavye kontrol edildi. Fiziksel oyun kumandasıyla tam tur yapılmadı. Diyaloglar ve anılardaki sesler altyazıyla aktarılıyor. Sayfa için iki uzun, bir kısa notadan oluşan bir ses eklendi.

## 19 Aralık 2026 · v0.0.7 ön izlemesi · Unutulmuş Hatıralar

**II01 · İlk yoklama** ve **II02 · Maçın sonu** oynanabilir. İlk eksik sahne **II03 · Zemini olmayan sınıf**. Önceki sürümün okul kaydından devam edilebilir.

1. Penceredeki çocuğu gördükten sonra okulun ışıklı kapısına git. En soldaki çıkış hâlâ sokağa açılıyor.
2. Koridorun sağındaki son sınıfa gir. Önce tahtayı oku, ardından pencere kenarındaki kâğıdı kaldır. Üç yanıtta da imza ve cam kenarı kuralı günlüğe geçer. Konuşma yarım kalmışsa sınıftaki çocuğa dön.
3. Sınıftan soldaki kapıyla çık. Koridor penceresinin önünde bekleyen çocuğun yanından bahçeye geç. İlk pastan sonra şut çekebilir veya oturabilirsin. Süre sınırı yok. Maçı atlamak için doğrudan iki çanta arasındaki basamağa git.
4. Tekerlek izlerini incele ve okulun kapısından içeri dön. Çocuğun son sözü maça katılıp katılmadığına göre değişir. Üst kattan gelen zille ön izleme biter.

Yüz yüze konuşmalarda iki portre, konuşmacı adı ve yanıt seçenekleri aynı pencerede kalır. Önceki kayıt biçimi korunur. İlk pas gizli etkinlik sayısına yalnız bir kez eklenir. Eşya listesi kayıt dosyasında tutulur. Ayrı envanter ekranı veya görünür puan sayacı eklenmedi.

### Denetim

- Godot 4.8 ile sahne yükleme ve temel akış geçti. İki dilde arayüz ve kayıt testinde 488 kontrol, ilerleme testinde 30, 60 ve 120 FPS’de ayrı ayrı 785 kontrol hatasız geçti. Klavyeyle yataktan II02 sonuna ulaşmak 25 etkileşim sürdü. Bu rotada isteğe bağlı etkinlik sayısı sıfır kaldı.
- Üç bilet yanıtı, ilk pas sonrası oturma, gol, maçı reddetme ve doğrudan basamağa gitme denendi. İmza sonrası elle kayıt, pas sonrası otomatik kayıt, üçüncü yanıta fareyle tıklama ve duraklatıp dil değiştirme sınandı.
- Portreler, çizim, sınıf tahtası, pas, şut ve günlük Godot görüntülerinde incelendi. Fiziksel kontrolcüyle tam oynanış ve oyuncu süre ölçümü yapılmadı.

## 18 Aralık 2026 · v0.0.6 · Hikâye sırası ve sokak döngüleri

Ana hikâye Prolog ve Bölüm I’i kapsıyor. İlk eksik sahne **II01 · İlk yoklama**. Bu sürümde yeni bölüm açılmıyor.

### Yeni oyunda deneme sırası

1. **Daire** — Televizyonun yanına git veya salonun ortasından geç. Konuşma bittikten sonra sehpadaki defteri aç. Küçük anahtarla yatağın yanındaki komodini aç. Ev anahtarıyla bileti al. Kanepenin yanındaki telefonda mesajı oku. Sehpadan fotoğrafı alıp sağdaki kapıdan çık.
2. **Koridor ve sokak** — Koridorun sağından çık. Durakta veya park girişinde şemsiyeli adamla konuş. Panodaki numara, market, kedi ve araba isteğe bağlı. Kedinin peşinden gitmek için mamayı bırakıp geri çekil ve yemesini bekle.
3. **Park** — Mara’yla konuş. Yardımı ertelersen doğrudan salıncağa gidebilirsin. Yardımı kabul edersen bankın sağ ucunu tut. Arabadan hortum halkasını alırsan sağdaki musluğa tak. Zincire dokun. Anı bitince mavi odak açılır.
4. **Kafe** — Parktan sola çık. Kafenin önünde Q ile mavi odağı aç. E ile önce camın solundaki halkayı, sonra sağdaki peçeteyi incele.
5. **Telefon** — Soldaki kulübeyi hemen açabilir, yanında üç zili bekleyebilir veya doğrudan sağdaki altgeçide yürüyebilirsin. Son yolda okul yönünü anons verir.
6. **İlk geçiş** — Durağın yanındaki 7 numaralı kapıya, marketin içine ve arabanın kapısına bak. Marketin ışıkları sönmüş, araba sarmaşıklarla kaplanmış olmalı. Market ve koridor çıkışları doğru noktaya dönmeli. Kaydedip yükleyince aynı sokak görünmeli.
7. **İkinci geçiş** — Sağdaki altgeçide tekrar gir. Parkın yerinde bina olmalı ve yağmur yukarı akmalı. Altgeçidin önünde Q ile mavi odağı açıp E ile sudaki yansımayı incele. Merdiven görünür olunca E ile çık. Okul penceresi Bölüm I’i bitirir. Sokağa geri dönünce park ve normal yağmur geri gelir.

### Doğrulama

- Godot 4.8 ile açılış, ana menü ve oynanış akışı geçti. Arayüz ve kayıt testinde 397 kontrol geçti. İlerleme testinde 30, 60 ve 120 FPS’de ayrı ayrı 581 kontrol geçti. Sadece klavyeyle yürüyüş testi 17 etkileşimde okul penceresine ulaştı.
- Eski kayıtların fotoğrafı ve anahtarı korundu. Erken ve uzaktan tıklama, silmeden vazgeçme, bozuk kayıtla yedeğini silme, boşalan yuvaya yeniden yazma, otomatik kaydı silme ve bir sonraki olayda yeniden oluşturma test edildi. Testler ayrı bir kayıt dizininde çalıştı.
- Altı mekânın mini haritası, döngünün iki sokak görünümü, karanlık market, el uzatma kareleri ve silme onayı Godot görüntülerinde kontrol edildi. Yağmur yönü, sıçramalar ve sabit görüntü ayarı otomatik olarak sınandı.

### Önerilen sonraki sürümler

| Sürüm | Sahne ve oynanış | Tamamlanma ölçütü |
| --- | --- | --- |
| v0.0.7 | II01–II02 · İlk yoklama ve Maçın sonu | Ön izleme hazır. İmzalı kâğıt, üç yanıt ve maçın alternatifleri birlikte sınandı. |
| v0.0.8 | II03–II04 · Zemini olmayan sınıf ve Haritanın iki sahibi | Ön izleme hazır. Sınıf maketi, çift taraflı harita, kitap ve günlük ipuçları kayıtla geri gelir. |
| v0.0.9 | II05–II07 · Tatil listesi, Noah’ın sol eli ve Kaybeden kahve alır | Bölüm II tamamlandı. Yeşil bağlantı, ilk müzik şeridi, atkı ve hastane ışıkları sınandı. |
| v0.1.0 | Prolog ile ilk iki bölümün birlikte testi | Baştan sona oynanış ve eski kayıtlardan devam doğrulanır. |
| v0.2.0 | Bölüm III · Kaybettiklerimiz | Hastane, Noah, peron ve 03.17 rotaları tamamlanır. |
| v0.3.0 | Bölüm IV · Geçmişi Serbest Bırakmak | Arşiv ve köprü kararları ayrı ayrı kaydedilir. |
| v0.4.0 | Bölüm V · Yeniden Yaşamayı Öğrenmek | Dört ana final ve gizli final ayrı testlerle doğrulanır. |
| v1.0.0 | Yayın adayı sonrası tam sürüm | Dil, erişilebilirlik, kayıt geçişi ve Windows paket testleri tamamlanır. |

## 18 Aralık 2026 · v0.0.5 · Oynanış düzeltmeleri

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

## v0.0.5 kapsamı

**P01–P03 ve I01–I06 oynanabilir.** Sürüm, okul penceresindeki çocukla bitiyor. **İlk eksik sahne II01, İlk yoklama.** İmzalı kâğıt, tam ad ve çocuğun üç diyalog dalı bu aşamada açılmıyor. II–V ve beş final henüz oynanamıyor. Kayıtta final alanı boş kalıyor.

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
