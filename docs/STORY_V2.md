# How to Live Again v2 geliştirme kaydı

Kaynak metnin 42 sahnesi ile uygulama rehberi birlikte okundu. Karşılaştırma noktası `953decb`. Kurallar, örnek oynanışın gösterdiği sıraya göre önceliklidir.

| Kimlik | Önceki karşılık | Gerekli değişiklik |
| --- | --- | --- |
| P01 | `scenes/apartment.tscn`, `scripts/apartment.gd` | Telefonla başlayan açılışı yatağa taşı. Vuruş, takvim, tavan ve fincanı ekle. |
| P02 | `scripts/pixel_room_painter.gd`, `scripts/apartment.gd` | Durak fotoğrafını kıyı anısına çevir. Aynayı, notu, tabakları ve televizyonu ayır. |
| P03 | `scripts/apartment.gd`, `scripts/game_manager.gd` | Telefon ve fotoğraf tek başına yeterliydi. Çekmece ve ev anahtarı, bilet ve başlık eksikti. |
| I01 | `scenes/exterior.tscn`, `scripts/exterior.gd` | Koridor ve markete giriş yoktu. Kedi yalnız bir diyalog seçeneğiydi. |
| I02 | `scripts/exterior.gd`, `scripts/pixel_exterior_painter.gd` | Yabancı yalnız duraktaydı. Sorular, park girişi ve uyarı değişecek. |
| I03 | Aynı sokaktaki park resmi | Mara, bank, sulama ve çay yoktu. |
| I04 | Sokaktaki mavi parça ve HUD | Salıncak anısı, isim, simge, tekrar ve günlük yoktu. |
| I05 | Kapalı kafe | Yansıma iki ayrı odak noktasında işleyecek. |
| I06 | Kulübe ve altgeçit | Tek tetikle biten bölümde üç çağrı dalı, iki geçiş, yan merdiven ve okul eksikti. |
| II01 | `scripts/exterior.gd`, `scripts/hud.gd`, `scripts/conversation.gd` | İlk zil, kâğıttaki imza, üç yanıt ve cam kenarı kuralı v0.0.7’de oynanabilir. |
| II02 | `scripts/chapter_painter.gd`, `scripts/figure.gd`, `scripts/journal.gd` | İlk pas, gol, oturma, maçı atlama ve ritmi kopyalama v0.0.7’de oynanabilir. |
| II03 | `scripts/class_model.gd`, `scripts/world_art.gd` | Fincan yazısı, üç parçalı maket, öğretmenin anısı ve iki şehir çizimi oynanabilir. |
| II04 | `scripts/exterior.gd`, `scripts/hud.gd`, `scripts/journal.gd` | İade kutusu, haritanın iki yüzü ve çocukluk sokağına açılan kapı oynanabilir. |
| II05 | `scripts/childhood.gd`, `scripts/world_art.gd` | İsteğe bağlı kahvaltı kâğıdı, liste, pencere ve iki aşamalı yeşil bağlantı oynanabilir. |
| II06 | `scripts/childhood.gd`, `scripts/keepsake_ink.gd` | Noah’ın daveti, sol el ezgisi, dört simgeli şerit ve günlükte tekrar inceleme oynanabilir. |
| II07 | `scripts/childhood.gd`, `scripts/hud.gd` | Atkı eşleştirmesi, cuma bileti, iki ileti ve hastane ışıkları oynanabilir. |
| III01–III07 | Yok | İki hastane gecesini ayıran ipuçları, gölge, kırmızı, Noah, sarı, peron ve 0317 |
| IV01–IV07 | Yok | Göl, sinema, arşiv, mor, köprüde üç rota ve korunmuş karar kaydı |
| V01–V03 | Yok | Değişen sokak, açık kafe, oda ve ikinci karar kaydı |
| A01, B01, C01, D01, E01–E05 | Yok | Nesne onayı, kaşık telafisi, ayrı döngü ve dört çizimle prova. Puanla otomatik final seçilmez. |

Mevcut `scripts/player.gd`, `scripts/hud.gd`, `scripts/save_system.gd` ve `scripts/sound.gd` genişletildi. Mevcut oyuncu, diyalog sistemi, yönlü yürüyüş animasyonu, 960 × 540 tasarım alanı ve önceki çizimler korundu.

## Sahne ve kayıt kararları

- v0.0.6 ile ana ipuçları sırayla açılıyor. Salondan geçmek veya televizyona yaklaşmak ekran olayını tetikler. Ardından defter, komodin çekmecesi, telefon, sehpadaki fotoğraf ve kapı gelir. Önceki sürümde fotoğrafı erken alan oyuncu onu korur.
- Çekmece açıldığında ev anahtarı ve bilet birlikte kaydedilir. Salıncak anısı bittiğinde isim ve mavi odak da tek işlemde kaydedilir. Salıncak anısının tekrarında eşya ve anı sayıları değişmez.
- Kediye mama vermek için paketi bırakıp geri çekilmek gerekir. Kedi güveni, bankı onarma, sulama ve ortak çay ayrı olaylardır. İkisi günlükte park çizimini, dördü isteğe bağlı kahve sohbetini açar. Mara’ya yardımı ertelemek mümkündür. Tahtayı tutmayı kabul eden veya hortum halkasını alan oyuncu önce o işi tamamlar.
- Kulübenin ilk zili kafeden duyulur. Son iki zil oyuncu kulübenin yakınındayken sayılır. Normal yürüme süresi erken cevap seçeneğini tüketmez. Kulübeyi atlayan oyuncu okul yönünü arızalı anonstan alır.
- I06 sonunda eski sokak düzeni geri gelir. Çocuk pencerede göründükten sonra okul kapısı açılır. Eski okul kayıtları da aynı kapıya yönelir.
- II01’de imza ve bilet yanıtı ayrı kaydedilir. Konuşma yarıda kalırsa çocuğa yeniden yaklaşılabilir. II02’de ilk pas hayat etkinliklerine bir kez eklenir. Maçı atlamak tekerlek anısını veya bölüm ilerlemesini engellemez.
- II03’te üç parçanın sırası serbesttir. Zemin ve geçiş sınırı kayıttaki doğru parçalara bağlıdır. İki çizimi görmeden kütüphaneye inilemez.
- II04’te Nora’nın adı haritanın ön yüzünde okunur. Arka yüzü incelemek `page` verir. Kitabı iade etmek için bu parça gerekmez. Günlükteki kopya daha sonra da açılabilir.
- II05’te kahvaltı kâğıdı atlanabilir. Pencereyi açmak yeşili verir. Kuru dal seçimi tekrarlanabilir. Sağlam dala bağlanan ipin öteki ucu kafese götürülür.
- II06’da Noah’ın teklifini ertelemek mümkün. Müzik şeridini okumak yarış makinesini açar. Tuşlar ve fincanlar bu aşamada kazanılmaz.
- II07’de fotoğraftaki atkı eşleştirilince Nora’nın yüzü, ardından cuma biletindeki peron görünür. İki telefon iletisi ayrı kaydedilir. Siren kırmızıyı açmaz. III01 henüz oynanamaz.
- Eski kayıtların ilk sürümdeki telefon ve parça bilgileri yeni ön koşullara dönüştürülür. Bitmiş birinci bölüm okul eşiğine bağlanır. İsteğe bağlı banka yardım ve sulama kendiliğinden verilmez. Sahne adı, hedef metni veya geçici menü kilidi dosyadan doğrudan yüklenmez.
- Sesler özgün sentezdir. Telefon, anons ve konuşma metinleri altyazıyla verilir. Seslendirme yapılmadı. Anıların sunumu resimli kareler ve oyun içi hareketlerden oluşur.

## Kabul testleri

Aşağıdaki durumlar belgedeki testlerin tamamı için geçerlidir. Kapsamı sonraki bölümlere uzanan bir teste yalnız ilk kısmı denendiği için geçti denmedi.

| Test | Durum | Kapsam |
| --- | --- | --- |
| T01 | Geçti | Erken kapı, küçük anahtar, çekmece, telefon, fotoğraf, başlık ve mesajın günlükte kalması |
| T02 | Tamamı çalıştırılmadı | Yardımsız rota II07 sonuna kadar geçti. Anons, mavi odak, yeşil bağlantı, maçsız tekerlek anısı, haritayı çevirmeden ve kahvaltı kâğıdını almadan ilerleme doğrulandı. V01 yok. |
| T03 | Tamamı çalıştırılmadı | Sessiz sabit görüntü modunda el izi ve salıncak geçti. III02 gölgesi ve doygunluk ayarı henüz yok. |
| T04 | Geçti | Üç farklı sıra, yanlış hamleyi geri alma, iki parçadan sonra kaydedip yükleme, zeminin korunması ve tek imza ödülü doğrulandı. |
| T05 | Çalıştırılmadı | Noah, sarı ve IV02 doğrulaması yok. |
| T06 | Çalıştırılmadı | Peron ve 0317 geçici zaman değişimi yok. |
| T07 | Çalıştırılmadı | V03 nesne onayları ve A, B, C finalleri yok. |
| T08 | Çalıştırılmadı | IV07 kararı, D ve ayrı döngü kaydı yok. |
| T09 | Çalıştırılmadı | Melodi, prova telafisi ve E rotası yok. |
| T10 | Tamamı çalıştırılmadı | Seçimde duraklatma ve salıncak anısının ortasında kaydedip dönme geçti. Köprü ve son oda henüz yok. |

## İlk oyuncu denemesi

İpucunu fark etme, çözümü uygulama, diyalog okuma ve isteğe bağlı keşif sürelerini ayrı kaydet. Okul eşiğinde oyuncunun Elias hakkında bildiği ve tahmin ettiği şeyleri kendi sözcükleriyle anlatmasını iste. Sonraki bölümlerde hastane çıkarımını ve son kararı ayrıca sor. Otomatik testlerin hızlı geçişlerini bu ölçümlere katma.
