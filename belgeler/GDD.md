> Canlı ve güncel sürüm (diyagramlarla): https://claude.ai/artifact/1HRZduFj6QhYwdcepfdjqp

# Pıtır – Oyun tasarım dokümanı

Dec 21, 2026 · @mustafa kemal yenidünya

## Vizyon

Pıtır, 3-7 yaş çocukların **birlikte oynadığı** sevimli bir sanal dosttur: çocuk bir ses, ritim ya da dokunuşla oyunu başlatır, Pıtır cevap verir, bazen kendi küçük önerisini sunar ve sıra yeniden çocuğa geçer. Oyun bir bakım simülasyonu değil, karşılıklı oyun ve keşif deneyimidir; reklamsız ve internetsiz çalışır.

**Konumlandırma:** Küçük dost, büyük keşifler. Birlikte oyna, birlikte üret, dünyayı keşfet.

| Başlık | Karar |
| --- | --- |
| Hedef kitle | 3-7 yaş; okuma bilmeyen çocuk tek başına oynayabilmeli |
| Platform | Önce Android, sonra iOS; dikey ekran 1080x1920 |
| Motor | Godot 4.4+, GDScript, GL Compatibility renderer |
| Oturum süresi | 3-10 dakika; çocuk istediği an bırakabilir |
| İş modeli | Reklam ve uygulama içi satın alma yok (öneri: ücretsiz ya da tek seferlik ücret) |
| Dil | Yazısız arayüz; seslendirme ve kısa metinler Türkçe, sonra İngilizce |

**Tasarım ilkeleri**

1. Her dokunuş bir tepki alır. Hedef 100 ms içinde ses ya da harekettir; kabul ölçütü K1’dir.
2. Ceza yok: Pıtır hiç ölmez, hastalanmaz, ağlamaz; en kötü hali biraz uykulu veya acıkmış olmasıdır.
3. Yazı yok: her şey ikon, ses ve animasyonla anlaşılır.
4. Sakin bitiş: uyku sahnesi oyunu doğal olarak kapatır; bağımlılık yaratan bildirim, seri ödülü ya da geri sayım yok.
5. Gizlilik: ses kaydı cihazdan çıkmaz, hiçbir veri toplanmaz.

## İmza: Karşılıklı Oyun

Pıtır’ın farkı içerik sayısından değil, etkileşimlerin karşılıklı ve bağlama duyarlı olmasından gelir. Önce bu imza tek odada doğrulanır, sonra ev ve keşif dünyası genişletilir.

| Boyut | Önceki yaklaşım | Pıtır’ın yaklaşımı |
| --- | --- | --- |
| İlişki | Çocuk bakar, karakter tepki verir | İki taraf sırayla oyun başlatır |
| Ses | Tiz ses tekrarı | Taklit, ritim, sıra alma, sesle çevreyi etkileme |
| Mini oyun | Skor ve yıldız | Pıtır’la iş birliği ve doğal sonuç |
| İlerleme | Kozmetik satın alma | Kalıcı, kişisel üretimler ve hatıralar |
| Geri dönüş | Düşen ihtiyaçlar, günlük ödül | Zorunluluk olmadan sıcak karşılama ve yeni keşif |
| Mekân | İhtiyaç odaları | Etkileşimli oyuncak kutuları |

**Karşılıklı ritim (P0):** Pıtır kısa bir ritim çalar (2-4 vuruş) ve bekler. Çocuk aynısını davula vurabilir, kendi ritmini uydurabilir ya da bırakabilir. Çocuk kendi ritmini çalarsa Pıtır onu taklit eder. Puan, yanlış işareti ya da geri sayım yoktur; Pıtır algılamadığı bir ritmi anlamış gibi davranmaz. Önce dokunmatik davulla yapılır; alkışla oynama mikrofon kararından sonra eklenir.

**Canlı karakter (P0):** Pıtır boşta göz kırpar, nefes alır, sallanır, odadaki şeyleri inceler ve arada tek bir gönüllü davet sunar. İlgi görmezse daveti bırakır, tekrar tekrar ısrar etmez.

**Olay zincirleri (P0):** Bir tepki küçük bir sonraki olayı tetikler; çocuk isterse devam ettirir. Örnek: hapşırır → şapkası düşer → şapkaya bakar → çocuk tekrar takar. Zincir yarıda bırakılırsa hiçbir şey kaybedilmez.

**Birlikte üretme (P1):** Saksıya tohum ekme, sulama, saksı boyama, oyuncak yapma. Büyüme gerçek zamana değil çocuğun eylemlerine bağlıdır; oyuna dönülmediğinde bitki solmaz. Yapılanlar evde ve hatıra albümünde kalır.

**Ekran dışı keşifler (P1):** Pıtır güvenli bir iç mekân daveti sunar (yuvarlak bir eşya bul, kedi gibi gerin, evdeki birine güzel bir söz söyle). Doğrulama, kamera ya da puan yoktur; atlanabilir ve Pıtır üzülmez.

**Oyunla bilim (P1):** Suya yaprak ve taş bırakma, gölge büyütme, renk karıştırma, rüzgâr gülü döndürme. Sonuç görsel olarak anlaşılır, yanlış tahmin cezalandırılmaz; bilimsel içerik doğru kalır (her metal mıknatısa çekilmez).

## Karakter: Pıtır

Pıtır yarı kedi yarı tilki, tombul, meraklı ve biraz sakar bir yavrudur; çocuğun “küçük kardeşi” gibi davranır. Görünüşü sabittir: şeftali turuncusu tüy, krem göbek ve ağız çevresi, pembe içli büyük kulaklar, iri kahverengi gözler, kısa kabarık kuyruk, kalın koyu kahve kontur.

**Kişilik**

- Meraklı: sesi duyunca kulağını dikip başını eğer.
- Gıdıklanmaya dayanamaz, kolay güler.
- Sakar: zıplarken bazen tökezler, hapşırınca geri sıçrar.
- Yemeğe düşkün: en sevdiği elma; brokoliye komik bir surat yapar ama tercihleri nötrdür, denemek ya da atlamak serbesttir.
- Hiç kötü davranmaz, küsmez, üzülmez, çocuğu suçlamaz; çocuk her döndüğünde sevinçle karşılar.

**İfade seti**

| İfade | Ne zaman | Durum |
| --- | --- | --- |
| Normal | Boşta | Hazır |
| Dinliyor | Ses algılanınca, kafaya dokununca | Hazır |
| Konuşuyor | Sesi tekrar ederken (ağız açık kare) | Hazır |
| Gıdıklanma | Göbeğe dokununca | Hazır |
| Hapşırma | Buruna dokununca, banyo köpüğünde | Hazır |
| Yemek | Yiyecek verilince | Hazır |
| Uyku | Uyku düğmesi, gece | Hazır |
| Göz kırpma | Boşta, 3-6 sn’de bir | Gerekli |
| Kulak sallama | Boşta, ara sıra | Gerekli |
| Esneme | Oturum içinde bir kez uykululuk ipucu olarak; süre sınırı dolunca | Gerekli |
| Brokoli yüzü | Sevmediği yemekte | Gerekli |
| Banyo / köpüklü | Banyoda | Gerekli |
| Sevinç / kollar havada | Ortak bir etkinlik ya da keşif tamamlanınca | Gerekli |
| Burnunu kaşıma / patilerle kapatma | Buruna dokununca (ağırlıklı tepki) | Gerekli |

## Çekirdek döngü ve etkileşimler

Oturum selamlamayla başlar, merak, karşılıklı oyun ve isteğe bağlı üretimle sürer, paylaşım ya da dinlenmeyle sakince biter. Her adım atlanabilir ve çocuk istediği an çıkabilir; ilerleme otomatik kaydedilir.

*Diagram: Merak et, birlikte oyna, üret; istersen uykuyla dinlen (çekirdek oyun döngüsü · 6 adım, uyku çıkışı)*

Selamlama · Pıtır uyanır, el sallar\
Oyna · Ritim, dokun, gıdıkla\
Bakım · Besle, yıka, uyut\
Mini oyun · Meyve, balon, egzersiz\
Birlikte üret · Bitki, oyuncak, hatıra\
Süsle · Kıyafet ve oda eşyası\
Uyku · Oturum sakince biter\
uyku vakti

**Etkileşimler**

| Etkileşim | Nasıl | Pıtır’ın tepkisi |
| --- | --- | --- |
| Ses taklidi | Çocuk konuşur, susar | Dinleme pozu; sonra sesi tiz (×1.6) tekrar eder, ağız sesle oynar |
| Burun | Dokunma | Ağırlıklı tepki: hapşırma, kaşıma, şaşkınlık, kıkırdama, burnu kapatma; aynısı üst üste gelmez |
| Göbek | Dokunma veya ovma | Kıkırdar, sallanır; kalpler çıkar |
| Kafa / kulak | Dokunma | Şaşırır, kulak diker, zıplar |
| Okşama | Kafada parmak sürükleme | Gözlerini kapatır, mırlar; kalpler |
| Gövde | Dokunma | Zıplar, “boing” sesi |
| Sallama | Parmakla ekranda sallama hareketi | Başı döner, sendeler (cihaz sabit kalır) |
| Üfleme | Mikrofona üflemek (mikrofon kararından sonra; dokunmatik karşılığı var) | Tüyleri savrulur, gözlerini kısar |
| Sürükle-bırak | Yiyecek, sabun, oyuncak | Ağzını açar, yer; köpürür; oyuncakla oynar |

Mikrofonun nasıl dinleyeceği (sürekli ve görünür kulak ikonlu ya da isteğe bağlı) sonraya bırakılan bir karardır. Her sesli etkileşimin eşdeğer bir dokunmatik yolu vardır; mikrofon izni verilmezse oyun eksiksiz oynanır. Kayıt ve Pıtır’ın ses çıkışı hiçbir zaman aynı anda çalışmaz.

## İhtiyaç sistemi

Bakım, rol yapma oyunu olarak vardır ama hiçbir zaman bir yük değildir. Dört hafif ihtiyaç yalnızca oturum içinde ve bağlama göre belirir; Pıtır çocuk yokken de iyi durumdadır ve uygulama kapalıyken hiçbir şey azalmaz.

| İhtiyaç | Ne zaman belirir | Nasıl karşılanır | Pıtır’ın işareti |
| --- | --- | --- | --- |
| Açlık | Oturumda bir süre oynadıktan sonra, ara sıra | Mutfakta yiyecek ya da tarif | Göbeğine dokunup mutfağa bakar |
| Uykululuk | Uzun oyundan sonra ya da akşam saatinde | Işığı kapat, uyut | Esner |
| Kirlilik | Çamurlu bahçe ya da unlu mutfak etkinliğinden sonra | Banyoda köpük ve duş | Üstünde görünen gerçek leke (çamur, un) |
| Oyun isteği | Boşta uzun kalınca | Ritim, oyuncak, mini oyun | Tek bir gönüllü davet |

**Kurallar**

- Uygulama kapalıyken hiçbir ihtiyaç azalmaz; dönüşte bakım borcu yoktur.
- İhtiyaçlar hiçbir etkinliği, odayı ya da kozmetiği kilitlemez.
- Ekranda sürekli gösterge halkası, sayı, kırmızı uyarı ya da bildirim yoktur; işaret yalnızca Pıtır’ın kısa bir hareketi ve ilgili oda ikonunda yumuşak bir parıltıdır.
- Karşılanmayan ihtiyaç ağlama, suçlama ya da üzüntü üretmez; bir süre sonra kendiliğinden kaybolur.
- Her bakım eyleminin ödülü doğal bir animasyondur (memnun çiğneme, köpükten şapka), yıldız ya da puan değil.

## Odalar ve eşyalar

Ev dört odadan oluşur; çocuk ekranın kenarındaki oklara ya da okun üstündeki oda resmine dokunarak geçer. Her oda kendi oyun fırsatını ve küçük etkileşimlerini taşır; hiçbir oda sayısal bir ihtiyaca bağlı değildir.

| Oda | Oyun fırsatı | Etkileşimler | Eşyalar (başlangıç / açılabilir) |
| --- | --- | --- | --- |
| Yatak odası (ana oda) | Ritim, hareket, giyinme, dinlenme | Ses taklidi, dokunma, ışığı kapat-uyut, gece lambası | Yatak, halı, raf / yıldızlı tavan, yeni yorgan, oyuncak kutusu |
| Mutfak | Birlikte tarif, tatma | Buzdolabından yiyecek sürükle; sevdiği-sevmediği yemek tepkileri | Elma, muz, havuç, süt, brokoli / dondurma, pasta (serbest tarif; takvim kısıtı yok) |
| Banyo | Köpük, su, diş fırçalama | Sabunla ovala (köpük), duş musluğu, havluyla kurula, diş fırçala | Sabun, duş, havlu / ördek oyuncak, kabarcık banyosu |
| Bahçe | Ekme, büyütme, keşif, top | Mini oyunların kapısı; kelebek kovalama, salıncak | Salıncak, top / uçurtma, su birikintisi, kardan adam (kış) |

**Yiyecek tepkileri**

| Yiyecek | Tepki |
| --- | --- |
| Elma, muz, havuç | Yanakları şişer, mutlu çiğneme |
| Süt | Bıyık izi kalır, çocuk dokununca siler |
| Brokoli | Komik surat; Pıtır ya dener ya da kenara koyar, ikisi de serbest ve nötr |
| Dondurma, pasta | Büyük sevinç; zaman kısıtı olmadan tarif olarak hazırlanır |

Yiyecekler tokluk puanı vermez ve “sağlıklı-sağlıksız” diye ödüllendirilmez; mutfağın değeri birlikte hazırlama ve komik tepkidir.

## Mini oyunlar

Mini oyunlar Pıtır’la iş birliğidir: Pıtır oyundan çıkarıldığında oyun değişmiyorsa yeniden tasarlanır. Kaybetme, skor, yıldız ve geri sayım yoktur; her oyun 45-90 saniyelik esnek bir oturumdur ve her an bırakılabilir.

| Oyun | Nasıl oynanır | Öğrettikleri | Doğal sonuç |
| --- | --- | --- | --- |
| Karşılıklı Ritim (imza) | Pıtır ritim çalar, çocuk davulla cevap verir ya da kendi ritmini uydurur; Pıtır onu taklit eder | Dinleme, sıra alma, ritim | Birlikte yapılan kısa şarkı |
| Meyve Bağı | Pıtır ağacı sallar, çocuk meyveleri sepete sürükler; acele yok | El-göz koordinasyonu | Dolu sepet, mutfakta tarif |
| Balon Atelyesi | Birlikte balon şişirme, renk ve şekil seçme; kaçan balon ceza değil | Renkler, şekiller, sayılar | Odaya asılan balonlar |
| Pıtır’la Hareket | Pıtır bir hareket gösterir (kolları aç, gerin, çömel), çocuk isterse eşlik eder | Kaba motor beceriler, beden farkındalığı | Pıtır’ın sevinç dansı |
| Hayvan Sesleri | Pıtır bir hayvanı taklit eder, çocuk resimden seçer ya da kendi taklidini yapar | Hayvanlar, dinleme | Bahçeye gelen hayvan |
| Diş Fırçala | Pıtır’ın dişlerini fırçala; isteğe bağlı 2 dakikalık şarkılı ritüel, erken çıkış serbest | Günlük alışkanlık | Parlayan gülümseme |

**Hareket oyunu kuralı:** Cihaz masada ya da yerde sabit durur; hiçbir hareket telefonu elde tutmayı gerektirmez. Hareketler oturma odasında güvenli yapılır ve her birinin oturarak yapılabilen bir karşılığı vardır (kolları açmak, başı sallamak). Kamera kullanılmaz. Oyun tıbbi tedavi ya da gelişim değerlendirmesi olarak sunulmaz.

## İlerleme, üretim ve hatıralar

Oyunda para birimi, günlük ödül ya da seri yoktur. İlerleme, çocuğun Pıtır’la birlikte yaptıklarının kalıcı olarak evde kalmasıdır; kozmetikler etkinlik yaparken açılır ve en az biri baştan serbesttir.

| Ne açılır | Nasıl | Örnekler |
| --- | --- | --- |
| Başta serbest | Hemen | Kasket, papyon, yıldızlı pijama |
| Etkinlikle | Etkinliği bir kez yapmak (sıralama ya da tekrar yok) | Ritimden davulçu şapkası, bahçeden çiçek tacı, mutfaktan aşçı şapkası |
| Üretimle | Çocuğun yaptığı şey eşya olur | Boyanan saksı, yapılan oyuncak, asılan balonlar |
| Keşifle | Bir şeyi ilk kez görmek | Bahçeye gelen kelebek, banyoda ördek |

**Hatıra albümü:** İsteğe bağlıdır ve yalnızca yapılanları gösterir. Kilitli boş yuva, yüzde tamamlanma, nadirlik ya da kaçırılan koleksiyon uyarısı yoktur.

**Kayıt:** Çocuk yaptığı eseri bir sonraki oturumda aynı haliyle bulur; zamanla hiçbir şey solmaz ya da kaybolmaz. Hatıralar sayıca sınırlanmaz ve kendiliğinden silinmez; albüm en yeni 90 hatırayı gösterir. Her kayıt önce geçici dosyaya yazılıp doğrulanır, bir önceki kayıt yedekte tutulur; bozulan kayıt yedekten geri yüklenir.

## Arayüz ve erişilebilirlik

Ekranın %70’i Pıtır ve odaya ayrılır; arayüz üstte albüm ve ebeveyn düğmesi, altta odanın araç tepsisi, kenarlarda oda oklarından oluşur; gösterge yoktur. Tüm butonlar ikon + ses ipucudur, yazı yoktur.

- **Üst şerit:** Sürekli gösterge ya da sayaç yok; yalnızca bir ihtiyaç belirdiğinde ilgili oda ikonunda yumuşak bir parıltı ve sağ üstte ebeveyn düğmesi.
- **Alt şerit:** Yalnızca o odanın araçları: yatak odasında gardrop, hareket, davul, balon ve ay; öbür odalarda yiyecek ya da araç tepsisi.
- **Oda içi çekmece:** Mutfakta yiyecekler, banyoda sabun-duş-havlu alttan kayan bir tepside durur; sürükle-bırak ile kullanılır.
- **Ebeveyn kapısı:** Sağ üst köşede küçük dişli; 3 saniye basılı tutulur, ardından yazıyla verilen bir çarpımın (ör. “yedi x sekiz”) sonucu girilir; okumayı yeni öğrenen çocuğu büyük ölçüde durdurur ama kesin bir kimlik doğrulama değildir, çarpım bilen çocuk geçebilir. Üç yanlışta kapı kapanır ve 30 saniye açılmaz. İçinde: ses seviyesi, müzik aç/kapa, mikrofon aç/kapa, günlük süre sınırı (15/30/60 dk; süre dolunca Pıtır esneyip uyur), dil, ilerlemeyi sıfırla.

| Kural | Değer |
| --- | --- |
| En küçük dokunma alanı | 96 x 96 px (1080 genişlikte), aralarında en az 24 px |
| Tepki gecikmesi | 100 ms altı (ses veya hareket) |
| Renk | Hiçbir bilgi yalnız renkle verilmez; ikon şekli farklıdır |
| Ses | Her ikonun dokununca söylenen adı var (“Mutfak!”) |
| Mikrofon yoksa | Ses taklidi yerine Pıtır dokunuşa “mırıltı” ile cevap verir; oyun eksiksiz oynanır |
| Hareket hassasiyeti | Ebeveyn ayarında “az hareket”: sallanma ve titreme animasyonları yumuşatılır |

## Animasyon listesi

Animasyonlar üç katmanla yapılır: poz değiştirme (sprite kareleri), gövde hareketi (Tween ile ezilme-esneme, sallanma, nefes) ve parçacık efektleri (kalp, Zzz, kırıntı, köpük). Bu sayede az sayıda çizimle canlı bir karakter elde edilir; ileride iskeletli (Skeleton2D) animasyona geçilebilir.

| Animasyon | Katman | Tetikleyici | Süre | Ses |
| --- | --- | --- | --- | --- |
| Boşta nefes | Tween: dikey %2 esneme döngüsü | Her zaman (boşta) | 2.4 sn döngü | Yok |
| Göz kırpma | Kare: göz kapalı | Boşta 2.5-6 sn’de bir | 0.12 sn | Yok |
| Boşta sallanma | Tween: ±3° dönüş | Boşta 8-15 sn’de bir | 1.2 sn | Yok |
| Dinleme | Kare: dinliyor + Tween kafa eğme | Ses algılanınca | Konuşma boyu | Yok |
| Konuşma | Kare: ağız açık/kapalı, sesle eş | Taklit sırasında | Kayıt boyu | Taklit sesi |
| Zıplama | Tween: ezil-esne-otur | Gövdeye dokunma, taklit başı | 0.3 sn | boing |
| Gıdıklanma | Kare + Tween titreme + kalp parçacığı | Göbeğe dokunma | 1.5 sn | kıkırdama |
| Hapşırma | Kare + Tween nefes çek-patla + bulut parçacığı | Buruna dokunma | 1.2 sn | hapşu |
| Şaşkınlık | Kare: dinliyor + zıplama + ünlem | Kafaya dokunma | 0.9 sn | pop |
| Yemek | Kare + Tween çiğneme + kırıntı parçacığı | Yiyecek verme | 2.0 sn | çatır çutur |
| Uyku | Kare + yavaş nefes + Zzz parçacığı + oda kararması | Uyku düğmesi | Uyanana dek | horlama, ninni |
| Uyanma | Zıplama + parıltı | Dokunma | 0.5 sn | ding |
| Sevinç | Zıplama ×2 + yıldız parıltısı | Bir etkinlik ya da üretim tamamlanınca | 0.8 sn | yıldız sesi |
| Banyo | Kare (gerekli) + köpük baloncuğu parçacığı | Sabunla ovma | Ovma boyu | köpük, su |

**Gerekli ek kareler:** esneme, brokoli yüzü, banyo-köpüklü, kollar havada sevinç, alkış, ritme eşlik, burnunu kaşıma, patilerle burnu kapatma, okşanırken gözleri kapalı mutlu. Göz kırpma karesi mevcut normal kareden üretilir (gözlerin üstüne kapalı göz çizilir).

## Ses ve müzik

Ses dünyası yumuşak, parlak ve akıldır: marimba, glockenspiel, müzik kutusu, ukulele hissi; sert davul, alarm ya da korkutucu ses yok. Müzik konuşma tekrarı sırasında otomatik olarak kısılır (ducking) ki taklit net duyulsun. Prototip sesleri prosedürel olarak üretildi ve projede; son sürümde aşağıdaki promptlarla kaliteli versiyonları üretilip aynı dosya adlarıyla değiştirilir.

**Müzik**

| Dosya | Nerede | Tempo / ton | Hissi |
| --- | --- | --- | --- |
| muzik\_ana.ogg | Odalar, gündüz | 100 BPM, Do major, 16 ölçü döngü | Neşeli, hafif zıplayan marimba + glockenspiel |
| muzik\_ninni.ogg | Uyku | 66 BPM, Fa major, 8 ölçü döngü | Müzik kutusu ninnisi |
| muzik\_oyun.ogg | Mini oyunlar | 124 BPM, Sol major | Hareketli, pizzicato hissi |

**Efektler**

| Dosya | Olay | Karakter |
| --- | --- | --- |
| boing.ogg | Zıplama | Yaylı, yukarı kayan ton |
| kikirdama.ogg | Gıdıklanma | Hızlı, tiz “hihihi” cıvıltıları |
| hapsu.ogg | Hapşırma | Nefes çekme + kısa patlama |
| pop.ogg | Şaşkınlık, balon | Kısa, yuvarlak pop |
| citir.ogg | Yemek | Çıtır çiğneme, 4 ısırık |
| horlama.ogg | Uyku (döngü) | Yumuşak horlama + ıslak |
| ding.ogg | Uyanma, menü | Tek çan |
| yildiz.ogg | Etkinlik ya da üretim tamamlanması | Yukarı çıkan arpej pırıltısı |
| tik.ogg | Buton | Yumuşak ahşap tık |
| kopuk.ogg | Banyo | Baloncuk patlamaları |
| isik.ogg | Işık aç/kapa | Yumuşak şalter |

**Son kalite için promptlar**

- Müzik (Suno, Udio vb.): `Instrumental children's game background loop, cheerful marimba and glockenspiel melody, soft ukulele chords, light shaker, 100 BPM, C major, gentle and warm, no vocals, no drums kit, seamless loop, 60 seconds`
- Ninni: `Instrumental music box lullaby, slow 66 BPM, F major, soft and dreamy, gentle bell tones, no vocals, seamless loop, 45 seconds`
- Efektler (ElevenLabs SFX vb.): `cute cartoon creature giggle, high pitched, short, child-friendly` · `tiny cartoon sneeze, inhale then cute achoo` · `cartoon springy boing jump` · `soft crunchy apple bite, cartoon` · `gentle cartoon snoring, small creature`

Lisans: üretilen her ses için aracın ticari kullanım izni kontrol edilir ve `audio/LISANS.md` dosyasına kaynak yazılır.

## Sanat varlıkları ve görsel promptları

Karakter kareleri 1024x1024 şeffaf PNG, odalar 1080x1920 PNG olarak üretilir. Karakter karelerinde ayaklar aynı tabana basmalı ve aynı yatay merkezde durmalı; projedeki `araclar/hizala.py` bunu otomatik düzeltir.

**Hazır:** iki paketle gelen 101 görselin tamamı işlendi. Güncel envanter ve durumlar üretim listesindedir; aşağıdaki tablo ilk promptların kaydıdır.

**Karakter karesi ortak başı (önden pozlar için; ¾ ve yan pozlarda “front view” yerine poz satırındaki yön geçerlidir):**

```
Use the attached Pitir character exactly (same colors, proportions, outline style). Full body, front view, centered, character fills about 80% of the canvas height, feet touching the same baseline. 1024x1024 PNG, fully transparent background, no shadow, no text.
```

| Varlık | Poz / içerik promptu |
| --- | --- |
| esneme.png | `Pose: big sleepy yawn, mouth wide open, eyes squeezed, one paw near mouth, ears slightly drooping.` |
| brokoli.png | `Pose: holding a small broccoli, funny disgusted face with tongue out, one eye squinting.` |
| banyo.png | `Pose: covered in white soap foam bubbles on head and body, happy closed-eye smile.` |
| sevinc.png | `Pose: jumping with both arms raised high, huge open smile, sparkles around.` |
| oksanma.png | `Pose: being petted, eyes closed in bliss, soft smile, head tilted, blush on cheeks.` |
| mutfak.png | `Cozy cartoon kitchen background for a 2D mobile game, portrait 1080x1920, pastel colors, fridge on the left, table and fruit bowl, empty floor area in the center bottom for a character. Same style: soft dark-brown outlines, flat colors. No characters, no text.` |
| banyo\_oda.png | `Cozy cartoon bathroom background, portrait 1080x1920, pastel tiles, bathtub on the right, sink and mirror, rubber duck, empty floor in the center bottom. Same style, no characters, no text.` |
| bahce.png | `Sunny cartoon garden background, portrait 1080x1920, green grass, flowers, a small tree with a swing, blue sky with clouds, empty grass area in the center bottom. Same style, no characters, no text.` |
| ikonlar.png | `Set of 12 round mobile game UI icons in the same cartoon style, transparent background, evenly spaced grid: apple, moon, water drop, star, bed, fork and spoon, bathtub, tree, wardrobe, gear, play button, gift box. Soft dark-brown outlines, flat pastel colors, no text.` |
| kozmetik.png | `Sprite sheet of cartoon accessories for the attached character, transparent background, grid: baseball cap, small crown, frog hat, chef hat, round glasses, star glasses, sunglasses, bow tie, red scarf, small bell collar. Same style, no text.` |

Kozmetik eşyalar karaktere ayrı bir Sprite2D katmanı olarak giydirilir; her eşyanın kafa veya boyun noktasına göre ofseti bir tabloda tutulur.

## Teknik mimari (Godot)

Oyun Godot 4.4+ ile GDScript’te yazılır; Pıtır tek bir yeniden kullanılabilir sahnedir (`pitir.tscn`) ve her oda ile mini oyun onu içine koyar. Ortak durum üç autoload serviste tutulur; sahneler birbirine doğrudan bağlı değildir, sinyallerle konuşur.

*Diagram: Tüm sahneler tek Pıtır bileşenini ve üç servisi paylaşır (teknik mimari · 3 servis, 5 sahne katmanı)*

Autoload: her sahneden erişilir\
OyunDurumu · Üretimler, hatıralar, kayıt\
SesYoneticisi · Müzik, efekt, + Kelimeler\
Ayarlar · Ebeveyn ayarları, süre\
okur / yazar\
Ana sahne · Oda geçişi, yürüme, açılış\
Oda sahneleri · Yatak, mutfak, banyo, bahçe\
Arayüz · Araç tepsisi, oda okları\
Mini oyunlar · Her biri ayrı sahne\
Pıtır bileşeni · Pozlar, ses taklidi, dokunma

| Parça | Sorumluluk | Not |
| --- | --- | --- |
| OyunDurumu | Üretimler, açılan kozmetikler, hatıralar, ebeveyn ayarları dışındaki ilerleme | `user://kayit.json`; her değişiklikten 2 sn sonra ve uygulama arka plana geçerken kaydeder |
| SesYoneticisi | Müzik geçişleri (0.8 sn çapraz), efekt havuzu, taklit sırasında müziği -12 dB kısma | Bus’lar: Master, Muzik, Efekt, Pitir, Mic |
| Ayarlar | Ses, mikrofon, süre sınırı, dil, az hareket | `user://ayarlar.cfg` (ConfigFile) |
| Pıtır bileşeni | Pozlar, Tween animasyonları, parçacıklar, dokunma bölgeleri, ağırlıklı tepki tablosu, ritim, ses taklidi; uyku ve arka plana geçiş en yüksek kesme önceliğidir | Sinyaller: `tepki_bitti`, `dokunuldu(bolge)`, `konusma_basladi/bitti` |
| Kayıt formatı | JSON, `surum` alanı ile | Yeni sürümde eski kayıt göç fonksiyonuyla yükseltilir |

**Performans hedefi:** 2 GB RAM’li Android’de 60 FPS; tüm dokular ETC2/ASTC sıkıştırmalı, karakter kareleri 1024 px, ilk açılış 3 sn altı.

**Repo yapısı**

```
pitir/
  project.godot
  sahneler/      ana.tscn, pitir.tscn, odalar/, mini_oyunlar/, arayuz/
  scriptler/     pitir.gd, oyun_durumu.gd, ses_yoneticisi.gd, ayarlar.gd
  gorseller/     karakter/, odalar/, ikonlar/, efektler/
  ses/           muzik/, efekt/, LISANS.md
  araclar/       hizala.py, ses_uret.py (Godot dışı, varlık hazırlama)
  belgeler/      GDD.md
  .gitignore     .godot/, *.import dışı build çıktıları
```

## Gizlilik, çocuk güvenliği ve mağaza

Oyun hiçbir kişisel veri toplamaz ve internet izni istemez; bu hem çocuk güvenliği hem de mağaza onayı için en sağlam yoldur. Mağaza kuralları zamanla değiştiğinden yayın öncesi güncel metinleri tekrar kontrol edilmelidir.

- **Ses kaydı:** Yalnızca bellekte tutulur, tekrar çalınınca silinir; diske yazılmaz, cihazdan çıkmaz.
- **İzinler:** Yalnızca `RECORD_AUDIO`. İnternet izni manifestten kaldırılır.
- **Analitik, reklam, sosyal giriş:** Yok. Godot’un kendisi veri göndermez.
- **Dış bağlantılar:** Yalnızca ebeveyn kapısının arkasında (gizlilik politikası sayfası).
- **Google Play:** “Families” programı ve hedef kitle 3-5, 6-8 seçilir; Veri güvenliği formunda “veri toplanmıyor” işaretlenir; mikrofon kullanımı açıklamada belirtilir.
- **App Store (sonra):** Kids kategorisi; ebeveyn kapısı zorunlu, bizde zaten var.
- **Gizlilik politikası:** Kısa, Türkçe ve İngilizce bir sayfa (GitHub Pages yeterli); KVKK ve COPPA’ya atıf.
- **İçerik:** Şiddet, korku, utandırma yok; Pıtır çocuğu hiç eliştirmez ya da suçlamaz.
- **Test:** Yayın öncesi 3-4 yaşta 5, 5-7 yaşta 5 olmak üzere toplam 10 çocukla (ebeveyn yanında) kısa oyun testi; okuma gerektiren bir yer kalıp kalmadığına bakılır.

## Yol haritası

Geliştirme önce imzayı tek odada doğrular, sonra ev ve keşif dünyasını genişletir. P0 başarısız olursa yeni oda eklemek yerine etkileşim dili düzeltilir; P2 çekirdek kabul edilmeden başlamaz. Tarihler henüz belirlenmedi.

**Aşama A – İmza prototipi (tek oda)**

- [x] Ses taklidi, ağız animasyonu, dokunma bölgeleri, okşama
- [x] Boşta nefes, göz kırpma, sallanma; parçacıklar, prototip müzik ve efektler
- [x] Karşılıklı ritim (dokunmatik davul)
- [x] Ağırlıklı burun tepkileri ve ilk olay zinciri (şapka düşmesi)
- [x] Sıcak karşılama, kayıt, arka plana geçişte güvenli durma
- [ ] Gerçek Android cihazda test

**Aşama B – Dikey dilim:** Yatak odası + mutfak, baskısız bakım, basit üretim (tarif), hatıra kaydı, ebeveyn kapısı, doğal bitiş. Prototipte yapıldı: zıplayarak oda geçişi, dokun-yedir ve sürükle-bırak, nötr brokoli, kasede 3 malzemeyle renkleri karışan içecek ve rafta kalıcı duran bardaklar, oturum içi tek seferlik açlık ve uykululuk ipuçları, ebeveyn kapısı (güncel hali Arayüz bölümünde) ve ayarlar, süre sınırında dinlenme. Hatıra albümü ekranı da yapıldı. Gerçek mutfak görseli de girdi. Eksik: cihaz testi.

**Aşama C – İçerik (P1):** Banyo ve bahçe, saksı ve oyuncak üretimi, ekran dışı keşifler, oyunla bilim, mini oyun dönüşümü, yaş kipleri, son kalite ses ve seslendirme.

Aşama C’den yapılanlar (karakter, oda, kozmetik ve eşyalarda gerçek görsellerle):

- **Banyo:** Sabun köpük biriktirir, çoğalınca köpükten şapka olur; duş köpüğü ve lekeleri temizler, Pıtır silkelenir; havlu kurular; ördek küvette yüzer.
- **Bahçe:** Üç saksıda tohum, sulama, filiz, tomurcuk ve çiçek; saksı boyama; çimene serbest çiçek ekme; kelebek ve rüzgâr gülü. Büyüme yalnızca sulamayla ilerler, hiçbir şey solmaz.
- **Odalar arası bağ:** Sulama Pıtır’a çamur sıçratır, banyo temizler. Leke oturumla birlikte silinir, dönüşte bakım borcu kalmaz.
- **Albüm:** Yalnızca yapılan içecekler ve çiçekler görünür; boş yuva, yüzde ve sayaç yoktur.

* **Gardrop:** Şapka, gözlük ve boyun olmak üzere üç yuva, 12 parça. Üçü baştan serbest, kalanı ilgili etkinliği bir kez yapınca hediye olarak gelir. Panel yalnızca açılmış parçaları gösterir.
* **Balonlar:** Düğmeye basılı tutunca balon şişer, bırakınca tavana uçar ve odada kalır (en çok 10). Çok şişen balon patlamaz, kendiliğinden uçar; dokununca patlar. Balon düğmesine dokununca açılan şeritten üç şekil ve altı renk seçilebilir; seçilmezse sırayla değişir.
* **Pıtır’la Hareket:** Pıtır müzikle sekiz hareket yapar, çocuk karşısında eşlik eder. Telefon sabit durur, ekrana dokunmak gerekmez. Ebeveyn ayarından yalnızca oturarak yapılabilen hareketler seçilebilir.

- **Diş Fırçala:** Banyo tepsisindeki fırçayla Pıtır’ın ağzı yakından açılır; çocuk sürükleyerek ya da dişe dokunarak on iki dişi parlatır. Kum saati iki dakikalık eşlik modunu açar: Pıtır’ın fırçası kendi kendine dolaşırken çocuk kendi dişini fırçalar. İlerlemeyi yalnızca parlayan dişler gösterir, her an çıkılabilir.

**Aşama D – Yayın:** Çocuk testleri, gizlilik sayfası, mağaza görselleri, Google Play kapalı test.

**P2 (teste bağlı):** Atelye ve keşif ormanı odaları, hikâyeler, mevsimsel çeşitlilik.

**Kabul kapıları**

| Kapı | Ölçüt |
| --- | --- |
| K1 – İlk tepki | Referans cihazda geçerli dokunuşların p95 ilk tepki süresi ≤100 ms |
| K2 – Temel erişim | Her yaş grubunda 5 çocuktan en az 4’ü ilk etkinliği yetişkin anlatımı olmadan keşfeder |
| K3 – Karşılıklılık | Her yaş grubunda 5 çocuktan en az 4’ü en az bir karşılıklı sırayı tamamlar |
| K4 – Baskısız çıkış | Her etkinlikten çıkış mümkün; 24/72 saat sonra kayıp ve ihmal tepkisi yok |
| K5 – Mikrofon ve gizlilik | İzin reddi, uyku, oda değişimi, arka plan; kalıcı ses dosyası ve ağ trafiği yok |
| K6 – Dayanıklılık | Hızlı dokunma, iki parmak, art arda oda değişimi, kayıt sırasında kapanış; kilitlenme yok |
| K7 – Performans | 2 GB RAM Android’de 60 FPS, ilk açılış <3 sn |
| K8 – Ebeveyn / erişilebilirlik | Mikrofon kapalı, az hareket, ses kapalı, süre sınırı, sıfırlama senaryoları eksiksiz |

İlk test: 3-4 yaşta 5, 5-7 yaşta 5 çocuk, ebeveyn onayı ve gözetimiyle; amaç kullanılabilirlik sorunlarını erken bulmaktır. Ses ya da video kaydı alınmaz, çocuk istediğinde test biter.

**Kararlar**

| Karar | Sonuç |
| --- | --- |
| D01 – Ürün kimliği | Karşılıklı Oyun ana imza (onaylandı) |
| D02 – İhtiyaçlar | Kapalıyken düşüş yok, oyun kilidi yok (onaylandı) |
| D03 – Ekonomi | Para birimi, günlük ve bakım ödülü yok; kozmetik etkinlik ve üretimle açılır (onaylandı) |
| D04 – Mikrofon | Ertelendi. Prototipteki sürekli dinleme yayın davranışı değildir; öneri, çocuğun başlattığı kısa ve görünür dinleme (V2-D04) |
| D05 – Yaş kipleri | P1’e ertelendi; ebeveyn seçer, zorluk esnek |
| D06 – Kapsam | İlk prototip tek oda; P2 ertelendi (onaylandı) |
| D07 – İş modeli ve dil | Açık: ücretsiz ya da tek seferlik ücret, seslendirme, ilk dil |

**V2 kararlarıyla eklenenler**

- **Karşılıklı top:** Çocuk topa dokunur ya da fırlatır; Pıtır tutar, kafa atar ya da havaya atıp yakalar ve geri atar. Düşürme, sayı ve süre yoktur; cevap gelmezse Pıtır topa bir kez bakar ve bırakır.
- **Ortak tarif:** Çocuk ilk malzemeyi koyup beklerse Pıtır da bir malzeme gösterip kaseye atar. Her tarifte değil, iki tarifte bir; çocuk kaseye dokunursa Pıtır vazgeçip elindekini yer.
- **Karşılıklı köpük:** Çocuk Pıtır’ı köpürtüp durunca Pıtır üç köpük üfler, çocuk patlatır, Pıtır yeniden üfler (en çok üç tur). Patlatılmayan köpük kendiliğinden söner.
- **Ce-e:** Pıtır boştayken bazen gözlerini kapatır; dokununca “ce” yapar, dokunan olmazsa kendisi açar.
- **Taşınan eşya:** Açan çiçek saksısıyla Pıtır’a verilir ve başka odada yerine konur. Toplam altı yer vardır: yatak odası penceresinde üç, mutfak penceresinde iki, banyo rafında bir. Duran saksı yeniden alınıp başka odaya ya da bahçedeki boş saksı yerine geri götürülebilir. Her yer doluysa saksı bahçeden alınmaz, Pıtır bir anda tek eşya taşır; hiçbir eşya kaybolmaz ya da çoğalmaz. Oyun taşırken kapansa bile saksı Pıtır’ın elinde bulunur.
- **Oda içinde yürüme:** Çocuk zemine dokununca Pıtır oraya yürür. Küvetteyken, tarif sürerken ve top havadayken yürümez; Pıtır dokunuşa kısa bir bakışla cevap verir ve komut birikmez.

* **Meyve Bağı:** Çocuk bahçedeki ağacı sallar, elma ve armut düşer; çilek çimenden koparılır. Meyveler sepete toplanır, Pıtır sepeti mutfağa taşır ve oradan kaseye ya da Pıtır’a verilir. Toplanmayan meyveyi Pıtır da toplar. Sepet altı meyve alır; doluyken yeni meyve yerde hoplar ve kalır. Sayaç, hedef ve çürüme yoktur; boşalan dalda birkaç saniye içinde yeni meyve belirir.

**Küçük Maceralar**

- **Uçan şapka:** Çocuk birkaç saniye bir şeye dokunmadıysa rüzgâr Pıtır’ın şapkasını alıp salıncağa ya da çite kondurur. Dokununca şapka geri uçar; dokunulmazsa Pıtır uzanıp kendisi alır. İki bahçe ziyaretinde bir, en çok bir kez olur.
- **Saklanan ördek:** Ördek küvetteyken çocuk Pıtır’ı köpürtüp durunca ördek dört köpükten birinin arkasına saklanır ve ara sıra başını uzatır. Çocuk köpükleri patlatıp bulur; bulmazsa ördek küvete kendisi döner. Ziyaret başına bir kez olur.

İkisi de her an yarıda bırakılabilir: çocuk başka bir şey yapınca macera kendini toplar, şapka ve ördek yerine döner.

**İngilizce kelimeler (20 kelime sesiyle oyunda; Türkçe kayıtlar henüz yok)**

Pıtır, çocuğun o an dokunduğu nesnenin adını kısaca söyler: elma düşünce “apple”, top gelince “ball”. Soru, tekrar isteği, sınav ya da puan yoktur. Ebeveyn bölümünde Türkçe, İngilizce ve kapalı seçenekleri bulunur ve ebeveyn bunu açıkça bilir. Mağaza metninde “İngilizce öğretir” denmez. Sesler ElevenLabs ile üretilir; oyuna girmeden önce her kelimenin telaffuzu dinlenerek kontrol edilir. İki kelime arasında en az 2 saniye boşluk kalır, aynı kelime 12 saniye içinde yinelenmez ve mikrofon açıkken algılanan konuşmanın üstüne Pıtır kelime söylemez. Mikrofon kapalıyken çocuğun konuştuğu algılanamaz, bu yüzden orada böyle bir söz verilmez.

**İkinci öneri turu (V2) – kararlar ve durum**

| Karar | Öneri | Not |
| --- | --- | --- |
| V2-D01 – Karşılıklı oyun | Dört odanın her birinde en az bir karşılıklı etkileşim | Yapıldı: yatak odasında ritim ve ce-e, bahçede top, mutfakta ortak tarif, banyoda köpük |
| V2-D02 – Ortak nesne modeli | Eşya odadan odaya taşınabilir | Yapıldı: çiçekli saksı bahçeden yatak odası, mutfak ve banyoya taşınır |
| V2-D03 – Oda içi hareket | Pıtır eşyaya doğru yürür, yeni pozlar | Yapıldı: zemine dokununca yürür, saksıya ve rüzgâr gülüne uzanır |
| V2-D04 – Mikrofon | Çocuğun başlattığı kısa, görünür dinleme | Mikrofon aşamasında yapılır |
| V2-D05 – Tercih belleği | Önce yalnızca oturum içinde | Henüz yapılmadı; kalıcılık ayrı onay ister |
| V2-D06 – Yeni odalar | Atölye ve orman, temel kabulden sonra | Görselleri hazır, bekliyor |
| V2-D07 – Dinlenme ve ebeveyn kapısı | Gönüllü uyku ile süre sınırı ayrı; kapı güçlensin | Yapıldı: süre sınırı ayrı kilit, kapı çarpım sorusu |

**Üçüncü öneri turu (V3) – kararlar ve durum**

Durum sütunu kodun incelenmesine ve simüle testlere dayanır; gerçek cihaz ve çocuk testi yapılmadı.

| Karar | Koddaki durum | Öneri |
| --- | --- | --- |
| V3-D01 – Önce derinlik | Yeni oda eklenmedi | Uygulansın |
| V3-D02 – Nesneye iki kullanım | Meyve, saksı, ördek (yüzdürme, saklambaç) ve balon (seçme, uçurma, patlatma) sağlıyor; davul tek işlevli | Ördek ve balon yapıldı; sırada davulla dans var |
| V3-D03 – Küçük Maceralar | Hapşırık zinciri, uçan şapka ve saklanan ördek var | İlk ikisi yapıldı; kalanlar çocuk testinden sonra |
| V3-D04 – Davranış ve ses koordinasyonu | Tek durum makinesi ve sıra numarası eski zamanlayıcıları iptal ediyor; 845 rastgele adımda çakışma ya da kilitlenme çıkmadı | Yeniden yazmaya gerek yok; yeni özellik geldikçe aynı test koşulur |
| V3-D05 – Nesne modeli ve kayıt | Eşya tek listede tek konumla duruyor; kayıt yedekli ve doğrulamalı | Tamam; ayrı kimlik alanı ancak eşyalara ad ya da geçmiş eklenirse gerekir |
| V3-D06 – Dilin üç düzeyi | 20 nesne adı İngilizce sesiyle oyunda | Önce nesneler; dakikada en çok 4 kelime sınırı eklendi |
| V3-D07 – Basit ve geniş kip | Yok | Çocuk testinden sonra |
| V3-D08 – Atölye oyuncakları | Yok | Beklesin |
| V3-D09 – K9-K16 kapıları | K12 ve K14 için otomatik testler var | Kabul edilsin |

**Günlük süre sınırı (onaylandı, yapıldı).** Süre güne göre tutulur ve yalnızca oyun açıkken ilerler; uygulamayı kapatıp açmak ya da ilerlemeyi sıfırlamak sayacı sıfırlamaz. Gece yarısı sıfırlanır. Telefonun saati geri alınırsa sayaç korunur; ileri alınmasına karşı koruma yoktur. Ebeveyn sınırı yükseltince Pıtır uyandırılabilir ve ayar ekranı bugün kaç dakika oynandığını gösterir.

**Ebeveyn PIN’i (şimdilik yok, onaylandı).** Oyunda satın alma ve dış bağlantı olmadığı için çarpım sorusu şimdilik yeterli görünüyor; PIN unutulma sorunu getirir.

**Kapsam dışı:** Çevrimiçi yapay zekâ sohbeti, kişisel ses arşivi, reklam, uygulama içi satın alma, günlük giriş zinciri, sürpriz ödül kutusu, enerjiyle oyun kilitleme, utandırma ya da yalnızlık söylemi, kamera veya konumla görev doğrulama.
