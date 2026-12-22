# PITIR — Tasarım Önerileri V3.0
## Yaşayan karakterden yaşayan dünyaya

**Tarih:** 22.12.2026  
**Durum:** Tasarım önerisi / karar ve uygulama kabulü bekliyor  
**Ana kaynak:** `Pıtır – Oyun tasarım dokümanı (2).md` (21.12.2026)  
**Önceki turlar:** `PITIR_TASARIM_ONERILERI_V1.md` · `PITIR_TASARIM_ONERILERI_V2.md`

> **Belgenin işlevi:** Üçüncü GDD sürümünün tasarım denetimi, mevcut mekaniklerin bütünleştirilmesi ve sonraki üretim sırasının belirlenmesi. GDD'nin yerine geçmez. D01–D07 ve V2-D01–D07 kararlarının sahipliği GDD'de kalır. Bu turdaki yeni kararlar, eşikler ve teknik reçeteler öneridir. Kullanıcının V3 yönüne olumlu görüşü, her yeni sayısal ve teknik kararın ayrı ayrı onaylandığı anlamına gelmez. Uygulama durumları GDD beyanıdır; kaynak kod, cihaz, çocuk testi ve güncel mağaza/mevzuat uygunluğu bağımsız olarak doğrulanmamıştır.

## 1. Yönetici özeti

Pıtır'ın ürün kimliği artık klasik sanal evcil hayvan bakımından farklılaşmıştır. Ana imza **Karşılıklı Oyun** olarak kalır: çocuk veya Pıtır bir etkileşim başlatır, diğer taraf cevap verir, oyun doğal biçimde devam eder veya sona erer. V2 ile bu imza ritimden topa, ortak tarife ve köpük oyununa yayılmıştır. Taşınabilir saksılar ve Meyve Bağı, odalar arasında kalıcı anlam taşıyan ilk sistemlerdir.

Üçüncü turun hedefi yeni oda ve mini oyun sayısını artırmak değil, mevcut nesnelerin, karakter davranışlarının ve oda sistemlerinin birbirleriyle güvenli biçimde çalışmasını sağlamaktır. Hızlı içerik üretimi artık başlıca risklerden biridir: etkileşim çakışmaları, kayıt kaybı, fazla ses, çocuğun seçimini engelleyen animasyonlar ve arayüz kalabalığı ortaya çıkabilir.

**Ana ilke: Az sayıda eşya, çok sayıda oyun ihtimali.**

| Sütun | Tasarım karşılığı |
| --- | --- |
| Karşılıklılık | Çocuk ve Pıtır sırayla oynar; cevap zorunlu değildir. |
| Merak | Pıtır bağlama uygun, kısa ve kesilebilir davranışlar başlatır. |
| Hatıralar | Birlikte yapılan şeyler kalır; ilerleme sayacı veya koleksiyon baskısı yoktur. |
| Bağlantı | Bir odadaki nesne veya eylem başka odada yeni oyun fırsatı oluşturur. |

Bu dört sütun ayrı oyun ekonomileri veya zorunlu görev sistemleri değildir. Ana imzayı güçlendiren ortak bir tasarım dilidir. Çocuğun tercih ettiği basit bir dokunuş veya serbest oyun da tek başına yeterli bir oturumdur.

## 2. V2 durum denetimi

| Sistem | Güncel GDD'nin beyanı | Kalan doğrulama / iş |
| --- | --- | --- |
| Dört odada karşılıklı oyun (V2-D01) | Ritim, ce-e, top, ortak tarif, köpük var | Sıra alma, daveti reddetme, kesinti ve bağımsız kullanım |
| Ortak nesne modeli (V2-D02) | Çiçekli saksı odalar arasında taşınır; altı yer | Kimlik, geri taşıma, dolu yer, kapanış ve kayıt göçü |
| Oda içi hareket (V2-D03) | Zemine dokunarak yürüme, saksıya ve rüzgâr gülüne uzanma | Hareket/etkileşim çakışmaları; poz ve aksesuar kalitesi |
| Meyve Bağı | Ağaç, çilek, sepet ve mutfağa aktarım var | Sepet kapasitesi, yenilenme, aynı meyvenin iki kez kullanılması |
| Bağlamsal karakter davranışları | Bazı karşılıklı davranışlar ve olay zincirleri var | Genel davranış koordinasyonu ve bağlamsal çeşitlilik |
| İngilizce kelimeler | Altyapı hazır, ses kayıtları bekliyor | Telaffuz, sıklık, ses önceliği, ebeveyn kontrolü |
| Mikrofon (V2-D04) | Yayın davranışı kararlaştırılmadı; isteğe bağlı kip önerilmiş | Karar, uygulama ve cihaz güvenlik testi |
| Tercih belleği (V2-D05) | Henüz yapılmadı | Önce oturum içi; kalıcılık ayrı onay |
| Yeni odalar (V2-D06) | Atölye ve orman görselleri hazır, bekliyor | Çekirdek kabulü sonrası ayrı kapsam kararı |
| Dinlenme ve ebeveyn kapısı (V2-D07) | Ayrı süre kilidi ve çarpım sorusu uygulanmış olarak bildiriliyor | Yeniden açılış, süre kalıcılığı, kapı dayanıklılığı |
| Yaş kipleri, bilim, ekran dışı keşif | P1 planında | Uygulama, güvenlik ve yaş uygunluğu |
| Android / çocuk testleri | Bekliyor | K1–K8 ve önerilen ek kapılar |

**Öncelikli örnek:** Meyve Bağı birden çok fiili bir araya getirir: bahçede toplama → Pıtır'la taşıma → mutfakta birlikte hazırlama → besleme veya hatıra. Bu zincir tasarımsal açıdan değerlidir; ancak çocuğun yalnızca meyve toplamak veya yalnızca tarif yapmak istemesi de desteklenmelidir. GDD'de mevcut olan meyve toplama ile ileride önerilen meyve ağacı yetiştirme aynı özellik sayılmaz.

## 3. GDD tutarlılık ve açıklık denetimi — V3-B01–B14

| Kod | Bulgu | Önerilen düzeltme | Öncelik |
| --- | --- | --- | --- |
| V3-B01 | Arayüz girişinde kenar okları ve araç tepsisi; ayrıntıda alt oda ikonları var. | Gerçek uygulamayı denetle, tek navigasyon sözleşmesi yaz. Oklar ve ikonlar birlikte kalacaksa işlev ve yerleri açık olsun. | Kritik |
| V3-B02 | Teknik mimari diyagramında eski göstergeler yazıyor. | Göstergesiz UI ve kısa bağlamsal ipucu tanımıyla eşitle. | Yüksek |
| V3-B03 | Aşama B'de sayı dizili kapı; güncel arayüzde çarpım sorusu var. | Eski prototipi tarihsel olarak işaretle; güncel kapının tek sahibi arayüz/ayarlar bölümü olsun. | Kritik |
| V3-B04 | Çarpım sorusunun okuyabilen bütün 3–7 yaş çocukları durduracağı varsayılıyor. | Varsayımı kaldır; ebeveyn PIN'i veya uygun cihaz doğrulaması seçeneğini değerlendir. Ebeveyn kapısı güçlü kimlik doğrulama garantisi değildir. | Kritik |
| V3-B05 | Her dokunuşa 100 ms deniyor; K1 p95 kullanıyor. | Tasarım hedefi ile ölçülebilir kabul sınırını ayır; geçerli dokunuş ve ilk tepkiyi tanımla, yanıtsız olayları ayrıca say. | Yüksek |
| V3-B06 | Saksı için altı yer var; geri taşıma ve dolu yer davranışı eksik. | Benzersiz kimlik, tek konum, güvenli aktarım, iade ve yer değiştirme sözleşmesi. | Kritik |
| V3-B07 | Meyve yenileniyor; sepet kapasitesi ve taşma davranışı açık değil. | Sonlu kapasite; dolu sepette yeni giriş olmaz, meyve yok edilmez; yenilenme ve sahne nesnesi sınırları. | Yüksek |
| V3-B08 | Yürüme bazı etkinliklerde kapalı; zemine dokunma sonucu belirsiz. | Eylem güvenle tamamlanır veya kısa mimik/işaretle yanıtlanır; komut sessizce biriktirilmez. | Yüksek |
| V3-B09 | Ortak görsel prompt bütün pozları önden istiyor. | Ön, ¾, yan, oturma, uzanma ve taşıma için ayrı poz sözleşmesi; ayak, ölçek, temas ve aksesuar çapaları. | Yüksek |
| V3-B10 | Mikrofon yayın kararı hâlâ açık. | İsteğe bağlı kısa görünür dinleme önerisini karara bağla ve güvenlik kapısını geç. | Kritik |
| V3-B11 | Kelime sesleri ile ses taklidi önceliği tanımlanmamış. | Ortak ses/konuşma koordinatörü ve kesinti kuralları. Mikrofon kapalıyken konuşma algısı vaat etme. | Kritik |
| V3-B12 | Günlük süre sınırının kapanış, gün değişimi ve yeniden açılıştaki davranışı belirsiz. | Yerel kalıcı süre, gün sınırı ve ebeveyn değiştirme kurallarını yaz; kapanışla sıfırlanmasın. | Kritik |
| V3-B13 | Gerçek görseller girmiş; varlık listesi eski hazır/gerekli durumları içeriyor. | Gerçek dosya ve sahne referanslarından envanter çıkar; var/bağlı/testli durumlarını ayır. | Yüksek |
| V3-B14 | Kalıcı üretimler ve hatıralar zamanla çoğalabilir. | Kapasite, isteğe bağlı düzenleme, kayıpsız saklama ve silme yetkisi; sessiz silme yok. | Kritik |

Not: B03 tarihsel kayıt ile güncel karar arasındaki açıklık sorunudur; çarpım sorusunun hiç uygulanmadığını göstermez. B13'te varlıkların gerçekten eksik olduğu iddia edilmez. Balon renk/şekil seçimi artık açık iş olarak doğru biçimde belirtilmiş; eski V2 bulgusunun yeniden açılması gerekmez.

## 4. Çok işlevli nesne tasarım standardı

Her önemli interaktif nesne için en az iki anlamlı kullanım hedeflenir. İkinci kullanım yalnızca farklı bir ses/renk varyasyonu değil, çocuğun yapabildiği farklı bir eylem veya Pıtır'la yeni bir oyun ilişkisi olmalıdır. Dekorasyonlar, yönlendirme ikonları ve tek işlevli güvenlik araçları bu kuraldan muaftır. Bir nesneye ikinci kullanım eklemek arayüzü karıştırıyorsa, tek işlevli kalması daha doğrudur.

| Nesne | Mevcut / temel işlev | Ek fırsat (öneri) |
| --- | --- | --- |
| Top | Karşılıklı atma | Yuvarlama, rampadan bırakma, yön verme |
| Ördek | Küvette yüzdürme | Su birikintisinde yüzdürme, köpükte saklambaç |
| Saksı | Çiçek yetiştirme | Oda dekorasyonu (var), kelebek çekme |
| Balon | Şişirme, uçurma, patlatma | Renk/şekil seçimi, rüzgârla hareket |
| Davul | Ritim oyunu | Çocuğun ritmine Pıtır'ın dans etmesi |
| Meyve | Tarif ve besleme | Renklerine göre ayırma, paylaşma |
| El feneri | Aydınlatma (aday) | Gölge oyunu, güvenli nesne keşfi |
| Ayna | Dekorasyon | Komik yüz ve mimik taklidi |
| Kutu | Saklama (aday) | Saklambaç, oyuncak taşıma |
| Sulama kabı | Bitki büyütme | Su çarkını döndürme (ileriki faz) |

**Üretim filtresi:** Nesne yeni bir karşılıklı oyun fırsatı yaratıyor mu? Bir kullanım başka odada anlam kazanıyor mu? Üç yaşındaki çocuk bunu yazı olmadan fark edebilir mi? Çocuğun dokunuşuna net ve sakin geri bildirim var mı? Cevaplar olumsuzsa sırf içerik sayısı artsın diye üretme.

## 5. Ortak nesne yaşam döngüsü ve kayıt bütünlüğü

Aşağıdaki teknik sözleşme öneridir; mevcut Godot kodunun bu modeli kullandığı doğrulanmamıştır. Var olan üç autoload mimarisi korunabilir; yeni bir global servis zorunlu değildir.

### 5.1 Kimlik ve tek sahiplik

- Her kalıcı taşınabilir nesnenin `nesne_id` değeri benzersiz ve değişmezdir. Aynı türden iki saksı iki farklı kimliğe sahiptir.
- Tür ve görsel tanımı ile örnek durumunu ayır: `tur_id`, `nesne_id`, renk/üretim verisi, konum, kayıt sürümü. Konumun tek sahibi `OyunDurumu` veya onun yönettiği tek kayıt modelidir.
- Bir nesne aynı anda yalnızca bir yerde olabilir: oda/yuva, Pıtır'ın elinde, güvenli saklama alanında veya açıkça silinmiş. Sahnedeki Sprite2D ve albüm kartı ikinci bir sahiplik kaydı değildir.
- Geçici meyve ve köpükler kalıcı saksıyla aynı kayıt sınıfına girmek zorunda değildir. Her parçacığa kalıcı ID vermek gereksizdir. Sepetteki tüketilebilir meyve için tek tüketim ve tutarlı miktar yeterlidir.
- Albüm geçmiş üretimin bir kaydıdır; albümden bakmak sahnede yeni eşya üretmez.

### 5.2 Taşıma ve kapasite

| Olay | Beklenen sonuç |
| --- | --- |
| Saksı alınır | Kaynak yuva boşalır, aynı kimlik elde görünür. |
| Oda değiştirilir | Nesne kimliği ve taşıma durumu korunur. |
| Hedef yuva boş | Nesne yerleşir, el boşalır; tek işlem olarak kaydedilir. |
| Hedef yuva dolu | Nesne kaybolmaz; elde kalabilir veya güvenle kaynak/önceden belirlenmiş boş alana döner. GDD'nin bahçede kalma kuralı ile eşitlenir. |
| Geri taşıma | Önceki oda geçerli bir hedef olarak seçilebilir. |
| İşlem yarıda kesilir | Kaynak veya hedef durumu tutarlı kalır; yarım kayıt yoktur. |
| Elde nesne varken uygulama kapanır | Yeniden açılışta aynı nesne elde, geçerli başlangıç odasında veya açıkça tanımlanmış güvenli konumda bulunur. |
| Sepet dolu | Yeni meyve sepete girmez; geri bildirim sakin ve doğal olur, mevcut meyve kaybolmaz. |

Altı yer mevcut GDD beyanıdır; bunun toplam mı oda başına mı olduğu ve hangi yuvaları kapsadığı doğrulanmalıdır. Sepet kapasitesi henüz belirlenmemiştir; ilk test için örneğin 6 meyve aday değer olabilir, ancak ekran boyutu ve kullanım testiyle seçilir. Kapasite hedefleri çocuğa sayı veya doldurma görevi olarak gösterilmez.

Kalıcı üretimler için otomatik yaşa bağlı silme yapılmaz. Dolulukta yeni nesne üretiminin güvenli davranışı, isteğe bağlı saklama ve kaldırma tasarlanır. Çocuğun önceki çalışması ebeveynin açık sıfırlama kararı dışında sessizce yok edilmez. Hatıra, dekor ve fiziksel nesne kapasitesi birbirinden ayrılabilir; birinin dolması diğerini otomatik silmez.

### 5.3 Kayıt dayanıklılığı

Mevcut 2 saniyelik gecikmeli kaydetme tek başına taşıma/üretim bütünlüğü garantisi değildir. Kritik sahiplik değişimlerinde doğrulanmış durumun güvenli şekilde diske aktarılması, geçici dosya + önceki geçerli kayıt + güvenli değiştirme yaklaşımı değerlendirilir. Platformdaki dosya değiştirme davranışı test edilmeden atomiklik garantisi verilmez.

Testler: hedef dolu, aynı nesneye iki parmak, oda geçişi sırasında sürükleme, üretim sonucu görünürken kapanış, bozuk JSON, eski sürümden göç, disk yazma hatası. Eski kayıt okunamazsa sessiz sıfırlama yapılmaz; mümkünse son geçerli kayıt geri yüklenir. Nesne kopyası, kaybı veya negatif meyve miktarı kabul edilmez.

## 6. Pıtır'ın Küçük Maceraları

Uzun görevler yerine yaklaşık 15–40 saniyelik, kesilebilir, bağlamsal küçük olaylar. Çocuk katılmazsa olay güvenli biçimde kapanır; ödül veya ceza yoktur. Süreler ilk tasarım adaylarıdır, geri sayım değildir.

| Kod | Olay | Çocuğun katkısı | Cevap gelmezse |
| --- | --- | --- | --- |
| H01 | Uçan şapka: bahçede rüzgâr şapkayı uçurur. | Şapkaya dokunarak Pıtır'ın yakalamasını sağlar. | Pıtır kendisi alır; giyili kozmetik kaybolmaz. |
| H02 | Meraklı kelebek: çiçekten Pıtır'ın burnuna konar. | Çiçeğe dokunur, kelebeğin hareketini yönlendirir. | Kelebek doğal biçimde uzaklaşır. |
| H03 | Unlu aşçı: tarifte un Pıtır'a bulaşır. | Temizler, aynada komik görüntüye bakar veya devam eder. | Geçici leke zamanla/oturum bitiminde temizlenir. |
| H04 | Saklanan ördek: köpüğün içinde gözden kaybolur. | Köpükleri patlatarak ördeği bulur. | Köpük söner ve ördek görünür. |
| H05 | Gölge oyunu: Pıtır kendi kulaklarının gölgesini fark eder. | Işığı hareket ettirir, gölgeyi değiştirir. | Işık güvenli başlangıç konumuna döner. |
| H06 | Uykucu oyuncak: Pıtır ayıcığının üstünü örter. | Gece lambasını açar veya oyuncağı seçer. | Pıtır kısa dinlenme pozundan serbest oyuna döner. |

Gölge oyununda korkutucu silüet ve ani kararma kullanılmaz. Olaylar tamamlanacak bir görev listesi, albümde kilitli koleksiyon veya gündelik giriş teşviki oluşturmaz.

**Tetik ve kesinti:** Olay yalnızca ilgili oda/nesne mevcutken ve çocuğun devam eden etkinliğini bölmeyecekse başlar. Aynı anda en fazla bir gönüllü olay/davet aktif olur. Çocuk başka bir şey yaptığında olay hemen veya güvenli kısa kapanışta biter. Aynı olay arka arkaya tekrarlanmaz; başlangıç sıklığı çocuk testiyle belirlenir. Çocuk bir daveti hiç görmeden geçebilir.

İlk üretim için mevcut şapka ve köpük altyapısına yakın H01/H04 adayları seçilebilir; yeni varlık gerektiren H05/H06 daha sonra değerlendirilir. Bu sıra ayrı kullanıcı kararı değildir, üretim önerisidir.

## 7. Ortak davranış yöneticisi

Karakter derinliğine yeni animasyon eklemeden önce davranışların birbirine müdahale etmesini önlemek gerekir. Ritim, tarif, köpük, yürüme, top ve ses taklidi aynı karakteri kullanmaktadır. Her etkinliğin doğrudan sprite, Tween ve ses üzerinde bağımsız kontrol sahibi olması yarış koşulları oluşturabilir.

Öneri: `pitir.tscn` içindeki davranış koordinatörü tek karakter örneğinin etkin davranışını yönetir. Odalar ve mini oyunlar davranış isteği gönderir; güvenli kesinti, geçiş ve bitiş bu koordinatörün sorumluluğundadır. Mevcut `OyunDurumu`, `SesYoneticisi` ve `Ayarlar` autoload'ları korunur. Aşağıdaki öncelikler üretim fazı P0–P2 ile karıştırılmaması için `B0–B5` olarak kodlanmıştır.

| Öncelik | Davranış ailesi | Örnek |
| --- | --- | --- |
| B0 | Güvenlik ve yaşam döngüsü | Arka plan, mikrofon izin kaybı, süre sınırı |
| B1 | Sahne/kip geçişi | Oda değişimi, gönüllü uyku, etkinlikten çıkış |
| B2 | Çocuğun doğrudan eylemi | Dokunma, sürükleme, nesne kullanımı |
| B3 | Karşılıklı oyun | Topu geri atma, ritim cevabı, ortak tarif |
| B4 | Kendiliğinden davranış | Ce-e, çevreyi inceleme, küçük macera |
| B5 | Boşta canlılık | Nefes, göz kırpma, kulak hareketi |

Öncelik sırası her yüksek öncelikli eylemin diğerini fiziksel olarak yok etmesi anlamına gelmez. Çocuğun geçerli dokunuşu en kısa sürede görsel/işitsel olarak karşılanır; nesne sahipliği gibi kritik işlemler güvenli noktada tamamlanır. B0 için mikrofon durdurma ve giriş kilidi bekletilemez. Gerekirse sahne güvenli kayıt durumuna geri alınır.

### 7.1 Kesinti sözleşmesi

| Senaryo | Beklenen davranış |
| --- | --- |
| Pıtır topu tutarken başka yere dokunulur | Kısa yanıt; top güvenli konuma bırakılır veya mevcut pas tamamlanır. Eski yürüme komutu bekletilmez. |
| Saksı taşırken hapşırma tetiklenir | Taşıma durumu korunur; uygun tepki seçilir. Saksı kaybolmaz. |
| Tarif sırasında oda değiştirilir | Geçerli tamamlanmış durum saklanır; geçici parçalar güvenli temizlenir. Yarım tarifin korunup korunmayacağı GDD'de tanımlanır. |
| Ritim sırasında ses taklidi istenir | Aynı anda iki sesli oyun çalışmaz; önceki kip güvenle kapanır. |
| Küçük macera sırasında çocuk başka oyunu seçer | Davet geri çekilir; zorunlu tamamlama yok. |
| Süre sınırı veya arka plan oluşur | Mikrofon durur, giriş kesilir, geçerli kayıt korunur, yarım animasyonlar ve gecikmeli callback'ler iptal edilir. |

Davranış istekleri tek bir etkinlik kimliği/nesliyle ilişkilendirilebilir. Sahne değiştikten sonra eski zamanlayıcı veya `tween.finished` sinyali yeni Pıtır durumunu değiştirmemelidir. Tekrarlı hızlı dokunuşlar kuyrukta birikerek dakikalar süren animasyon zinciri oluşturmamalıdır. Boşta nefes ve göz kırpma yalnızca görsel olarak uyumlu oldukları durumlarda paralel çalışabilir.

### 7.2 İnisiyatif ve tercih belleği

İnisiyatif, çocuğa sürekli yeni teklif sunmak değildir. Pıtır odaya, mevcut nesnelere, yapılan etkinliğe ve son tepkisine bakarak kısa bir davranış seçer. Aynı davetin yanıtsız kalması tekrar ısrar etme gerekçesi olmaz. Çocuk Pıtır'ın davetlerini tamamen yok sayabilmelidir.

V2-D05 korunur: önce yalnızca oturum içi tercih belleği. Son birkaç etkileşim türü ve yakın zamanda oynanan davranışlar kullanılabilir. Bu veri çocuk kimliği, ses içeriği, duygu analizi, gelişim puanı ya da kişilik profili değildir. Kalıcılık ayrı tasarım ve gizlilik onayına bağlıdır. Tek amaç çeşitliliği artırmak; kullanım süresini veya etkileşim sıklığını optimize etmek değildir. Uyarlama kapatılabilmeli, kapandığında varsayılan davranışlar çalışmalıdır.

## 8. Bağlamsal dil ve mikrofon sözleşmesi

GDD'deki İngilizce kelime altyapısı korunur. Dil desteği çocuğun o anda yaptığı eylemi adlandırır; ders, tekrar testi veya performans ölçümü oluşturmaz. "İngilizce öğretir" gibi doğrulanmamış ürün iddiaları kullanılmaz.

| Seviye | Örnek | Kapsam |
| --- | --- | --- |
| 1 — Nesne | Apple, ball, flower | Mevcut altyapıya en yakın başlangıç |
| 2 — Eylem | Jump, open, wash | Çocuğun eylemine bağlı, sonraki genişletme |
| 3 — Kısa ifade | A red apple! / Let's play! | Yaşa uygun, sınırlı ve bağlama duyarlı |

| Oda | Örnek kelime havuzu |
| --- | --- |
| Yatak odası | bed, moon, hat, toy, sleep, jump, good night |
| Mutfak | apple, banana, milk, cup, eat, mix, yummy |
| Banyo | water, duck, soap, bubble, wash, clean |
| Bahçe | tree, flower, bird, ball, grow, butterfly |

GDD'nin mevcut iki kelime arasında en az 2 saniye ve aynı kelimenin tekrarında en az 12 saniye sınırları korunur. Ek olarak **dakikada en fazla 4 kelime/kısa ifade** ilk test değeri önerilir. Bu bir konuşma hedefi değil üst sınırdır; boş zamanlarda konuşmak zorunlu değildir. Aynı etkinlikte her nesnenin adı söylenmez. Eski ses kuyruğu yeni odaya taşınmaz. İngilizce kelime kipi arayüz dilinden ayrı seçilebilir; ebeveyn Türkçe/İngilizce/kapalı seçimini açıkça anlayabilmelidir.

### 8.1 Ses koordinasyonu

`SesYoneticisi` içinde veya onun altında ortak konuşma koordinasyonu önerilir. Ses taklidi, kelime seslendirme, karakter sesleri ve müzik birbirinden habersiz çalışmaz. Mikrofonla dinleme sırasında Pıtır'ın konuşma çıkışı kapalıdır. Pıtır konuşurken tekrar kayıt başlatılmaz; dinleme durduktan sonra eski kayıt temizlenir. Ritim oyununda ritim sesleri önceliklidir; bağlamsal kelime gerekirse düşürülür, zorunlu kuyruğa alınmaz.

GDD'deki "çocuk konuşurken araya girmez" kuralı yalnızca izinli ve etkin dinleme sırasında konuşma algısı mevcutsa uygulanabilir. Mikrofon kapalıyken veya etkin dinleme dışında bu algı mümkün değildir. Bu durumda konuşma yoğunluğu azaltılır, fakat çocuk sesinin algılandığı iddia edilmez.

### 8.2 Yayın mikrofon kipi (karar bekliyor)

V2-D04'teki öneri sürdürülür: çocuğun açıkça başlattığı, kısa ve görünür bir dinleme kipi. İlk açılışta izin talebiyle karşılaşmak zorunlu değildir; ebeveyn mikrofon kullanımını etkinleştirir, sistem izni uygun zamanda istenir. Çocuk mikrofonu kapalı veya izin reddedilmiş halde tüm temel etkinlikleri oynayabilir. Dinleme animasyonu ve ikon yalnızca gerçekten kayıt alınırken gösterilir.

Önerilen durum akışı: `Kapali → Hazir → Dinliyor → Isliyor → TaklitOynatiyor → Hazir`. Oda değişimi, süre sınırı, arka plan, izin kaybı ve ayar kapatma tüm durumları `Kapali` durumuna alır ve bellek tamponlarını temizler. Dinleme süresinin üst sınırı ilk cihaz prototipinde belirlenir. Ses dosyası, transkript, konuşmacı kimliği veya ses profili saklanmaz. Bağırma veya yüksek ses etkileşimi ödüllendirilmez. Tam gizlilik ve mağaza uygunluğu ancak paket izinleri, veri akışı ve güncel mağaza koşulları denetlenince değerlendirilebilir.

## 9. Yaş kipleri ve arayüz

Ayrı iki oyun üretmek yerine aynı nesne ve davranışların farklı karmaşıklıkta kullanılmasını sağla. Yaş kipleri katı gelişim sınıflandırması değildir; ebeveyn seçebilir, çocuk daha basit yolu istediği zaman kullanabilir.

| Etkinlik | Basit kip (3–4 yaş için aday) | Geniş kip (5–7 yaş için aday) |
| --- | --- | --- |
| Ritim | 2 vuruş, dokun-cevap | 3–5 vuruş, serbest beste |
| Tarif | 1–2 malzeme | 3–4 malzeme, renk karışımı |
| Bahçe | Tohum ve sulama | Bitki seçimi, düzenleme |
| Top | Dokunarak atma | Yön ve hız seçimi |
| Boyama | Geniş renk alanı | Serbest desen |
| Gölge | Büyütme/küçültme | Şekil oluşturma |
| Atölye (P2) | İki parçayı birleştirme | Çok parçalı oyuncak |

**Arayüz sözleşmesi:** Mevcut 96 × 96 px asgari hedefi (1080 referans genişliği) gerçek cihazda fiziksel boyut ve dokunma rahatlığı açısından ölçülür. Nesne sürükleme ile oda kaydırma hareketinin çakışması çözülür; sürükle-bırak için dokun-seç/dokun-bırak alternatifi değerlendirilir. Ses kapalıyken ikon ve hareket tek başına anlamlı olmalıdır. Renk tek bilgi kanalı değildir. Az hareket kipinde olay zincirlerinin sonucu korunur, yalnızca hareket yoğunluğu azalır.

Çarpım sorusu ebeveyn kapısı için bir erişim sürtünmesidir; bütün çocukların geçemeyeceği söylenemez. Özel PIN ve cihaz doğrulaması seçenekleri yaş, erişilebilirlik, unutulan PIN ve sıfırlama senaryolarıyla değerlendirilir. Günlük süre sınırı gönüllü uyku değildir; ayrı kalıcı kilit durumu olarak ele alınır. Süre uygulama arka plandayken veya kapalıyken artmaz; yeniden başlatma ile sıfırlanmaz. Yerel gün sınırı ve saat değişikliği davranışı yayın öncesinde belirlenir. Bu çevrimdışı ürün için mutlak saat manipülasyonu koruması vaat edilmez.

## 10. Gelecek faz — Pıtır'ın İcatları

Atölye odasının işi başka bir mini oyun menüsü olmak değil, mevcut odalara yeni kullanım sağlayan oyuncaklar üretmektir. **V2-D06 erteleme kararı korunur:** atölye ve keşif ormanı görsellerinin hazır olması uygulamaya başlama kabulü değildir.

| Sanal parçalar | Oyuncak | Başka odadaki kullanım |
| --- | --- | --- |
| Kâğıt + ip | Uçurtma | Bahçede uçurma |
| Kutu + tekerlekler | Oyuncak araba | Yatak odasında yuvarlama |
| Kâğıt + çubuk | Rüzgâr gülü | Bahçede rüzgâr oyunu |
| Karton + renkler | Kukla | Yatak odasında küçük hikâye |
| Tahta parçaları | Oyuncak köprü | Top/araba rotası |
| Tekerlek + su düzeneği | Su çarkı | Banyo veya bahçe |
| Oyuncak müzik parçaları | Müzik aleti | Ritim oyununa katılma |
| Ayna + renkli parçalar | Kaleydoskop | Renk ve şekil keşfi |

Bunlar gerçek yapım talimatı değil, güvenli sanal birleştirme oyunlarıdır. Tehlikeli alet, keskin parça veya gerçek dünyada gözetimsiz deney teşviki yoktur. Oyuncak üretimi kaynak kıtlığı, zorunlu malzeme toplama, tarif kilidi veya başarısız üretim cezasına dönüşmez. İlk prototipte sadece iki oyuncak seçilir; ikisinin de başka odada kullanım değeri bulunmalıdır. Yeni atölye içeriğinin ana döngüye katkısı gözlenmeden içerik sayısı artırılmaz.

Bilimsel keşiflerde görsel sonuç bilimsel olarak doğru olmalıdır. Örneğin her metal mıknatısa çekilmez; yüzme/batma yalnızca nesnenin büyüklüğüyle açıklanmaz. Bu etkinlikler gelişim veya eğitim başarısını ölçtüğünü iddia etmez. Ekran dışı keşifler güvenli iç mekân etkinlikleriyle sınırlı, gönüllü, kamerasız ve doğrulamasız kalır.

## 11. Doğrulama ve kabul kapıları

GDD'nin K1–K8 kapıları yürürlüktedir. V2 belgesindeki EK1–EK4 kontrolleri kaybolmaz; aşağıdaki yeni önerilerle kapsamları birleştirilebilir. Yeni kapı numaraları GDD'ye aktarılmadan önce tek test tablosunda eşitlenmelidir.

| Kapı | Ölçüt / senaryo |
| --- | --- |
| K1 | Referans cihazda geçerli dokunuşların p95 ilk tepki süresi ≤100 ms. Yanıtsız dokunuşları ayrıca raporla; p95 tek başına bütün dokunuşların 100 ms içinde cevaplandığını göstermez. |
| K2 | Her yaş grubunda 5 çocuktan en az 4'ü ilk etkinliği yetişkin anlatımı olmadan keşfeder. |
| K3 | Her grupta 5 çocuktan en az 4'ü bir karşılıklı sırayı tamamlar; oda ve etkinlik türü ayrıca not edilir. |
| K4 | Her etkinlikten çıkılabilir; 24/72 saat sonra bakım borcu, kayıp veya ihmal tepkisi yok. |
| K5 | Mikrofon izni reddi, uyku, oda değişimi, arka plan, ses çıkışı ve süre sınırında güvenli kapanış; kalıcı ses dosyası ve uygulamadan kaynaklanan ağ trafiği yok. |
| K6 | Hızlı dokunma, çoklu dokunma, art arda geçiş ve kayıt sırasında kapanış; kilitlenme veya nesne bütünlüğü kaybı yok. |
| K7 | GDD hedefi: 2 GB RAM Android cihazda 60 FPS, soğuk açılış <3 sn. Cihaz, sürüm, grafik ayarı, ölçüm süresi, kare zamanı dağılımı, bellek ve yükleme koşulu kaydedilir. |
| K8 | Mikrofon/ ses kapalı, az hareket, süre sınırı ve sıfırlama eksiksiz çalışır. |
| K9 (yeni) | Çocuk Pıtır'ın bir oyun başlatma işaretini anlayabiliyor mu? Her grupta 4/5 ilk test adayı; zorlama yok. |
| K10 (yeni) | Bir nesnenin ikinci kullanımını yönlendirmesiz keşfetme gözlenir. İlk testte keşif oranı kaydedilir, eşik başlangıç verisine göre seçilir. |
| K11 (yeni) | Çocuk ürettiği veya topladığı bir nesneyi başka odada kullanabilir; saksı/meyve zincirinin en az bir örneği gözlenir. |
| K12 (yeni) | Davranış çakışması senaryolarında yanlış poz, çift ses, kilitli kontrol, geç gelen callback veya nesne kaybı yok. |
| K13 (yeni) | Ses ve mikrofon birlikte kapalıyken temel oyunlar görsel olarak anlaşılabilir ve kullanılabilir. |
| K14 (yeni) | Taşıma/üretim sırasında zorla kapanış, bozuk kayıt ve eski kayıt göçü senaryolarında geçerli nesne/konum korunur; çoğalma yok. |
| K15 (yeni) | Çocuk daveti görmezden gelerek başka etkinliğe geçebilir; ısrar, puan kaybı veya suçlama yok. |
| K16 (yeni) | Ebeveyn günlük süre sınırı normal yeniden açılış ve sahne değişimiyle aşılamaz; gün değişim kuralı doğru çalışır. |

**V2 ek kapıları:** EK1 (inisiyatif) → K9/K15; EK2 (nesne bütünlüğü) → K11/K14; EK3 (poz/aksesuar/dokunma alanı) → K12 altında ayrı görsel kontrol senaryosu; EK4 (tercih belleği, kapatma ve sıfırlama) → K8/K5 altında ayrı senaryo. Kapsam birleştirilirken hiçbir kontrol silinmez.

### 11.1 Cihaz ve regresyon testi

İlk gerçek Android testinde sürüm ve cihaz kaydedilir. En az bir düşük kaynaklı hedef cihaz ve mümkünse bir farklı ekran oranı/Android sürümü seçilir. Önce mevcut dört odanın temel akışı denenir; daha sonra davranış yöneticisi ve nesne modeli eklendikçe aynı senaryolar yeniden çalıştırılır. Emülatör veya masaüstü prototip gerçek Android cihaz kabulü yerine geçmez.

Özellikle gerçek mikrofon izni, Android arka plan/ön plan döngüsü, ses odağı kaybı, hızlı geçiş, uzun oturum ve kayıt yazma kesintisi test edilir. Görsel varlığın dosyada bulunması, sahnede doğru kullanılması ve cihazda iyi görünmesi üç ayrı doğrulama durumudur.

### 11.2 Çocuk testi

İlk biçimlendirici örneklem GDD'deki gibi 3–4 yaş grubunda 5, 5–7 yaş grubunda 5 olmak üzere toplam 10 çocuktur. Ebeveyn onayı ve gözetimiyle kısa serbest oyun; çocuk istemezse test biter. İlk keşif sırasında yönlendirme verilmez, daha sonra gerekli yardım ve çocuğun tepkisi anonim not edilir. Ses/video kaydı, kişisel gelişim puanı veya kimlik profili oluşturulmaz.

Gözlem: İlk dokunulan nesne, karşılıklı sırayı fark etme, başka odaya geçiş, bir nesneyi ikinci biçimde kullanma, daveti reddetme, bekleme/karışıklık, istediği anda oyunu bırakma. Testte her çocuğa bütün etkinlikleri zorla yaptırmak gerekmez; görülmeyen davranış başarısızlık olarak kodlanmaz, gözlenmedi olarak ayrılır. Önceden tanımlı görev gözlemlerinde fırsat sunulduğu halde yapılamayan eylemler ayrıca kaydedilir.

Bu örneklem kullanılabilirlik sorunları bulmaya yarar; nüfus geneline, öğrenme başarısına veya pazar başarısına ilişkin istatistiksel kanıt değildir. 4/5 eşiği küçük grup tasarım kapısıdır; çocuk gelişimi için norm değildir. Uzun ekran süresi başarı metriği olarak kullanılmaz.

## 12. Üretim planı ve karar bekleyen maddeler

| Dalga | İş | Çıkış koşulu |
| --- | --- | --- |
| A — Temeli doğrula | GDD temizliği, gerçek Android başlangıç testi, mikrofon kararı, kayıt ve ebeveyn kapısı | Kritik kusurlar belirlenmiş; güvenlik ve veri kaybı riskleri çözülmüş veya yayın engeli olarak kayıtlı |
| B — Etkileşimleri sağlamlaştır | Ortak davranış yöneticisi, nesne yaşam döngüsü, mevcut karşılıklı oyunların iyileştirilmesi | K12/K14 ve ilgili K1–K8 regresyonları geçilmiş |
| C — İlk çocuk testleri | İki yaş grubunda toplam 10 çocuk; K2/K3/K9–K11/K13/K15 gözlemleri | Sorunlar önceliklendirilmiş; kritik kullanılabilirlik kusurları giderilmiş ve yeniden denenmiş |
| D — Karakter derinliği | Küçük maceralar, çok işlevli mevcut nesneler, oturum içi tercih belleği, dil ve yaş kipleri | Her ek sistem temel imzayı destekliyor; regresyon ve çocuk testi yenilenmiş |
| E — Dünyayı genişlet | Bilim, ekran dışı keşifler, atölye, keşif ormanı ve yeni nesne bağlantıları | P0/P1 çekirdek kabulü ve ayrı kapsam kararı; P2 otomatik başlamaz |

Dalga A'da test sonucu beklenirken yeni görsel üretimi yapmak bir sistemin kabul edildiği anlamına gelmez. Kapsam büyütmeden önce cihazda temel akışın doğrulanması gerekir. Güvenlik ve kayıt engelleri çözülmeden çocukla test yapılmaz; mevcut prototiple güvenli bir başlangıç gözlemi mümkünse yeni sistemler tamamlanmadan da yapılabilir.

| Karar | Öneri | Durum |
| --- | --- | --- |
| V3-D01 | Mevcut dört odada derinlik ve güvenilirlik; yeni oda uygulamasını temel kabul sonrasına bırak. | V3 yön önerisi; V2-D06 korunur |
| V3-D02 | Önemli interaktif nesneler için en az iki anlamlı kullanım hedefi; dekor/sade araç istisnası. | Onay bekliyor |
| V3-D03 | Küçük Maceralar: kısa, gönüllü, kesilebilir bağlamsal olaylar. | Onay bekliyor |
| V3-D04 | Ortak davranış ve ses koordinasyonu; kesinti ve yaşam döngüsü sözleşmesi. | Teknik öneri |
| V3-D05 | Tek kimlikli taşınabilir nesne modeli, güvenli kayıt ve kapasite kuralları. | Teknik öneri |
| V3-D06 | Bağlamsal dilin üç düzeyi ve konuşma sıklığı sınırı. | GDD altyapısını genişletme önerisi |
| V3-D07 | Aynı etkinliğin esnek basit/geniş kipleri. | V2 yaş kiplerini somutlaştırma önerisi |
| V3-D08 | Atölyede üretilen oyuncağın başka odada kullanılması. | P2 adayı |
| V3-D09 | K9–K16 ek kapıları ve V2 ek kontrollerinin tek test tablosunda birleştirilmesi. | Kabul önerisi |

D04/V2-D04 mikrofon yayın kararı, V2-D05 bellek kalıcılığı, D07 iş modeli ve dil kararı bu belgeyle kapanmaz. Ebeveyn PIN'i, sepet kapasitesi, günlük süre sınırının teknik ayrıntıları ve kayıt yazma reçetesi uygulama öncesi karara bağlanmalıdır. GDD'nin mevcut değerleri gizlice değiştirilmez.

## 13. Son hüküm ve uzun vadeli yön

| Tur | Ana hedef |
| --- | --- |
| V1 | Sanal evcil hayvandan oyun arkadaşına |
| V2 | Oyun arkadaşından yaşayan karaktere |
| V3 | Yaşayan karakterden yaşayan dünyaya |
| V4 (aday) | Kişisel keşif ve yaratıcılık |
| V5 (aday) | Yayın kalitesi ve bütünsel deneyim |

V4 ve V5 kesinleşmiş faz veya takvim değildir. Üçüncü turun en değerli katkı adayları: Küçük Maceralar, çok işlevli nesneler, ortak davranış yöneticisi, bağlamsal dil desteği ve ileride birlikte icat etme. Bunlar ölçülmüş katkılar değil tasarım hipotezleridir. Üretim önceliğinde güvenlik, kayıt bütünlüğü ve gerçek cihaz testi yeni içerikten önce gelir.

**Pıtır'ın başarısı çocuğun ne kadar uzun süre ekranda kaldığıyla değil, kısa bir oturumda ne kadar anlamlı, gönüllü ve karşılıklı oyun kurabildiğiyle değerlendirilmelidir.**
