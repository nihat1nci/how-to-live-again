# Geliştirme durumu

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
