# PITIR — Tasarım Önerileri ve Farklılaşma Stratejisi

**Sürüm:** 1.0 · **Tarih:** 21.12.2026 · **Durum:** Öneri / karar bekliyor  
**Ana kaynak:** `Pıtır – Oyun tasarım dokümanı.md` (21.12.2026)  
**Kapsam:** Oynanış kimliği, karakter davranışı, içerik, güvenlik, üretim ve kabul kriterleri.

> **Belge statüsü:** Mevcut GDD'nin yerine geçmez. Buradaki yeni kurallar, sayısal eşikler ve öncelikler öneridir; kullanıcı onayından sonra ana GDD'ye işlenir. Prototip ve çocuk testleri bağımsız olarak doğrulanmamıştır.

## 1. Yönetici özeti ve tasarım tezi

Mevcut Pıtır; ses taklidi, dokunma tepkileri, bakım, beş mini oyun, yıldız ekonomisi ve dört odadan oluşan, 3–7 yaşa yönelik sanal dost oyunudur. Reklamsız ve çevrimdışı çalışma, cezasız oyun, yazısız arayüz ve kısa oturumlar güçlü tasarım temelleridir. Ancak tek tek mekanikler sanal evcil hayvan türünde tanıdıktır. Daha çok oda veya kostüm eklemek tek başına farklılaşma sağlamaz.

**Önerilen konumlandırma:** Pıtır bir bakım simülasyonundan, karşılıklı oyun ve keşif deneyimine dönüşmelidir. Çocuk yalnızca Pıtır'a bir şey yaptırmaz; Pıtır ile birlikte bir şey yapar.

**İmza mekanik: Karşılıklı Oyun.** Çocuk bir ses, ritim, dokunuş veya hareket başlatır; Pıtır cevap verir, bazen kendi küçük önerisini sunar; sıra yeniden çocuğa geçer. Aynı dil müziğe, bahçeye, mutfağa ve mini oyunlara taşınır. Üretim, hatıra ve gerçek dünya keşifleri bu çekirdeğin destek katmanlarıdır, ayrı ayrı ana mekanikler değildir.

**Konumlandırma cümlesi:** Küçük dost, büyük keşifler. Birlikte oyna, birlikte üret, dünyayı keşfet.

| Boyut | Mevcut GDD | Önerilen yön |
| --- | --- | --- |
| İlişki | Çocuk bakar, karakter tepki verir | İki taraf sırayla oyun başlatır |
| Ses | Tiz ses tekrarı | Taklit, ritim, sıra alma ve sesle çevreyi etkileme |
| Mini oyun | Skor ve yıldız | Pıtır'la iş birliği ve doğal sonuç |
| İlerleme | Kozmetik satın alma | Kalıcı, kişisel üretimler ve hatıralar |
| Geri dönüş | Düşen ihtiyaçlar, ilk giriş yıldızı | Zorunluluk olmadan yeni keşif ve sıcak karşılama |
| Mekân | İhtiyaç odaları | Etkileşimli oyuncak kutuları |

Tür referansları: Talking Tom (ses taklidi), sanal evcil hayvan oyunları (bakım/kozmetik), Pok Pok (açık uçlu oyun). Bu belge kapsamlı pazar araştırması veya benzersizlik garantisi değildir; farklılaşma tasarım hipotezidir.

## 2. Korunacak temel ilkeler

- 3–7 yaş; çocuğun okuyamadan temel oyun akışını kullanabilmesi. Android öncelikli, iOS sonraki aşama; Godot 4.4+, GDScript, dikey ekran, GL Compatibility.
- Reklam, uygulama içi satın alma, sosyal giriş, analitik ve internet zorunluluğu yok. Ücretsiz/tek seferlik ücret kararı açık kalır.
- Her geçerli etkileşime ilk görsel veya işitsel tepki hedefi 100 ms altında; Pıtır ölmez, hastalanmaz, küsmez ve çocuğu suçlamaz.
- 3–10 dakikalık doğal oturumlar, herhangi bir noktada cezasız çıkış, otomatik kayıt ve gönüllü sakin uyku bitişi.
- Pıtır'ın mevcut yarı kedi-yarı tilki görünümü, renkleri, oranları ve temel kişiliği korunur. Yeni davranışlar karakteri değiştirmez.
- Oyun gerçek aile, arkadaş veya fiziksel oyunun yerine geçmez. Öğrenme hedefleri klinik, terapötik veya akademik başarı iddiasına dönüştürülmez.

## 3. İmza sistemi — Karşılıklı Oyun

### P0-01 · Taklitten sıra almaya

Mevcut ses taklidi korunur ancak ayrı bir kısa oyun modu eklenir. Örnek: çocuk iki kez alkışlar, Pıtır iki kez alkışlar; sonra kendi ritmini sunar ve bekler. Çocuk taklit edebilir, farklı bir ritim uydurabilir veya oyunu bırakabilir. Ekranda puan, yanlış işareti veya geri sayım yoktur.

| Etkileşim | Çocuğun eylemi | Pıtır'ın cevabı |
| --- | --- | --- |
| Alkış | 1–3 kısa vuruş | Ritim taklidi ve karşılıklı sıra |
| Mırıldanma | Yumuşak ses | Sesin süresine/ritmine uygun dans |
| Hayvan sesi | Serbest ses çıkarma | Ses tekrarı ve komik poz; türü bildiğini iddia etmez |
| Dokunmatik ritim | Ekrandaki davula dokunma | Aynı ritimle karşılık verme |
| Serbest oyun | Bekleme veya başka nesneye dokunma | Daveti bırakır, normal oyuna döner |

Teknik yaklaşım: kısa süreli RAM tamponu, ses zarfı, vuruş aralığı ve sessizlik algılama; konuşma tanıma veya üretken yapay zekâ zorunlu değildir. Mikrofon gürültüde güvenilir ritim algılamazsa dokunmatik seçenek görünür. Sesin şiddeti ödüle dönüşmez. Kayıt ve Pıtır'ın kendi ses çıkışı eşzamanlı çalışmaz; hoparlör geri beslemesi engellenir.

**Kabul:** Çocuk, yazı okumadan sıra değişimini anlayabilmeli; mikrofon reddedildiğinde de aynı oyun oynanabilmeli. Pıtır'ın cevabı algılanmayan ritmi başarıyla anladığı izlenimi vermemeli.

### P0-02 · Canlı karakter ve olay zincirleri

Pıtır yalnızca ekrana dokunulmasını bekleyen bir sprite değildir. Boşta göz kırpar, kulak sallar, odadaki bir oyuncağı inceler; kısa ve gönüllü davetler sunar. Çocuk müdahale ettiğinde davranış kesilebilir. İlgisizlik durumunda davet tekrarlanıp baskıya dönüşmez.

Buruna dokunma için ilk deneme ağırlıkları: hapşırma %35, burnunu kaşıma %20, şaşkınlık %20, kıkırdama %15, patileriyle burnunu kapatma %10. Bunlar ölçülmüş değerler değil; testte ayarlanacak başlangıç parametreleridir. Aynı tepkinin arka arkaya gelmesi sınırlanır.

**Olay zinciri örnekleri:** Hapşırır → şapkası varsa düşer → şapkaya bakar → çocuk tekrar takabilir. Mutfakta un kabı devrilir → Pıtır komik surat yapar → çocuk isterse temizler. Banyoda köpükten şapka oluşturur → baloncuk patlar → güler. Bahçede kelebek gelir → Pıtır gözleriyle takip eder → çocuk çiçeği hareket ettirebilir.

**Kabul:** Her tepki ilk 100 ms içinde başlar; animasyonlar kilitlenmez, efekt ve sesler üst üste yığılmaz. Odadan çıkma, uyku, duraklama ve arka plana geçiş aktif zinciri güvenli biçimde sonlandırır. Zincirler tamamlanmadan çıkmak hiçbir kayıp doğurmaz.

### P1-01 · Birlikte üretme ve hatıra albümü

Çocuk Pıtır'la saksıya tohum eker, sular, saksıyı boyar, kuş evi veya oyuncak hazırlar. Büyüme ve üretim, gerçek zaman beklemeye değil çocuğun gönüllü eylemlerine bağlıdır. Oyuna dönülmediğinde bitki solmaz, eşya kaybolmaz. Tamamlanan işler çocuğun evinde ve isteğe bağlı hatıra albümünde saklanır.

Albüm bir tamamlanma baskısı yaratmamalı: kilitli boş yuvalar, yüzde tamamlanma, nadirlik ve kaçırılan koleksiyon uyarıları yerine yapılanların görselleri yer alır. Pıtır'ın şapkasını takmak için tekrar tekrar bakım yapmak gerekmez.

**Kabul:** Çocuk yaptığı eseri bir sonraki oturumda aynı haliyle bulur. Tekrarlı bakım yapmadan veya yıldız biriktirmeden en az bir özelleştirmeyi kullanabilir.

### P1-02 · Ekran dışı keşifler

Pıtır görsel ve kısa sesli bir davet sunar: yuvarlak bir eşya bul, mavi bir şey göster (kamera gerekmez), iki kez alkışla, kedi gibi gerin, bir hayvanı taklit et veya evdeki birine güzel bir söz söyle. Çocuk telefonu güvenli bir yere koyup isterse etkinliği gerçekleştirir. Döndüğünde dokunarak devam eder; doğrulama, kayıt veya puanlama yoktur.

Etkinlikler yaşa ve hareket kabiliyetine uygun, güvenli iç mekân seçeneklerinden seçilir. Kamera, GPS, yabancılarla iletişim, ev dışına çıkma, sıcak/keskin nesneler, cihazı elde tutarak zıplama ve denge riski taşıyan görevler kullanılmaz. Ebeveyn etkinlikleri kapatabilir; oturarak yapılabilen alternatifler bulunur.

**Kabul:** Görev atlanabilir; çocuk geri dönmese de Pıtır üzülmez. Uygulama arka plandayken mikrofon kapalıdır ve dış etkinlik için süre tutulmaz.

### P1-03 · Oyunla bilim ve sesle çevreyi değiştirme

Ekrandaki suya yaprak ve taş bırakma, el feneriyle gölge büyütme, mıknatısla bazı nesneleri çekme, renkleri karıştırma, dokunarak veya üfleyerek rüzgâr gülü döndürme, hafif ritimlerle çiçekleri sallama. Sonuç görsel olarak anlaşılır; yanlış tahmin cezalandırılmaz. Bilimsel içerik fiziksel koşullara uygun olmalı (her metal mıknatısa çekilmez, yüzme-batma nesnenin yapısına da bağlıdır).

Sesle çalışan her etkinliğin eşdeğer dokunmatik yolu vardır. Bağırmak, mikrofona çok yaklaşmak veya uzun süre üflemek daha güçlü ödül üretmez. Gerçek mıknatıs, küçük parça veya elektrik deneyi talimatı verilmez; bunlar sanal keşiflerdir.

## 4. Yaşayan ev ve mini oyun dönüşümü

| Oda | Önerilen oynanış | Doğal çıktı |
| --- | --- | --- |
| Yatak odası (mevcut) | Gölge, ritim, oyuncak hikâyesi, müzik kutusu | Kısa hikâye ve sakin kapanış |
| Mutfak (mevcut) | Beraber karıştırma, meyve hazırlama, komik tarif | Hazırlanan tarif görseli |
| Banyo (mevcut) | Köpük şekilleri, ördek yarışı, su deneyi | Görsel köpük/su sonucu |
| Bahçe (mevcut) | Saksı, kelebek, rüzgâr gülü, uçurtma | Kişisel bahçe |
| Atölye (P2) | Boyama, oyuncak, mıknatıs ve düzenek | Yapılan oyuncak |
| Keşif ormanı (P2) | Hayvan sesleri, izler, yapraklar | Keşif hatırası |

İlk sürümde mevcut dört oda yeterlidir. Atölye etkinlikleri geçici olarak mutfak masası veya bahçede denenebilir; yeni oda üretimi çekirdeğin kabulünden sonra değerlendirilir.

**Mini oyun kuralı:** Pıtır çıkarıldığında oynanış değişmiyorsa oyun yeniden ele alınmalıdır. Bu kural basit serbest boyama gibi yardımcı oyuncakları dışlamaz; ancak ana mini oyunlar ortaklık hissi taşımalıdır.

| Mevcut mini oyun | Önerilen dönüşüm |
| --- | --- |
| Meyve Yakala | Pıtır ağacı sallar, çocuk meyveleri sepete sürükler; acele yok. |
| Balon Patlat | Birlikte balon şişirme, şekil ve renk seçme; balonlar kaçarsa ceza yok. |
| Pıtır'la Egzersiz | Pıtır hareket gösterir, çocuk isterse eşlik eder; cihaz sabit, oturarak alternatif var. |
| Hayvan Sesleri | Pıtır hayvan sesini sunar, çocuk seçer veya kendi taklidini yapar; ses tanıma iddiası yok. |
| Diş Fırçala | Pıtır'ın dişlerini fırçalama ve isteğe bağlı iki dakikalık ritüel; erken çıkış serbest. |

Ek fikirler (çekirdekten sonra): Pıtır'ın sakladığı nesneyi bulma, dağıttığı yapbozu tamamlama, beraber çizim, ritim besteleme. Bunlar ilk sürüm taahhüdü değildir.

## 5. Kişilik motoru ve tepki mimarisi

Pıtır'ın sabit kişiliği meraklı, oyuncu, sakar, sıcak ve suçlamayan bir yavrudur. Görsel kimlik ve temel mizacı bütün oyuncularda aynıdır. Kişiselleşen unsur yalnızca davet ettiği etkinliklerin çeşididir.

Örnek geliştirici parametreleri: merak 90/100, oyunculuk 85, sakarlık 65, müzik sevgisi 70, keşif isteği 80, sakinlik 55. Bu değerler çocuk profili veya psikolojik ölçüm değildir; başlangıç ağırlıklarıdır, çocuk arayüzünde görünmez. Daha basit bir ağırlık tablosu yeterliyse altı ayrı parametre kullanılması şart değildir.

| Durum | Davranış ve geçiş |
| --- | --- |
| BOŞTA | Kısa, seyrek animasyon; uygun zamanda tek davet |
| DİNLİYOR | Açık mikrofon göstergesi; kısa süreli RAM tamponu |
| CEVAP | Kayıt kapalı; ses/animasyon/ritim cevabı |
| ETKİNLİK | Oda bağlamına uygun eylem; gönüllü sıra alma |
| SAKİN | Dinlenme, uyku veya serbest bekleme; davet yok |

Önerilen teknik kural: tek bir durum koordinatörü ve bağlama duyarlı tepki tablosu kullanılır. Uyku ve uygulamanın arka plana geçmesi en yüksek kesme önceliğine sahiptir; oda geçişi eski animasyonları iptal eder; ses tekrarı mikrofonu kapatır. Girişler sınırlı kuyrukla işlenir; uzun animasyon sırasında görsel kısa tepki verilebilir ancak efektler yığılmaz.

Kişiselleştirme için isteğe bağlı yerel etkinlik sayaçları (ör. müzik/bahçe seçimleri) kullanılabilir. Ses, konuşma içeriği, yaş tahmini, kimlik bilgisi ve zaman damgalı davranış geçmişi saklanmaz. Ebeveyn uyarlamayı kapatabilir ve yerel tercihleri sıfırlayabilir. Her etkinliğin asgari görünme olasılığı korunur; bir çocuğu yalnızca tek etkinliğe yönlendirme yapılmaz.

## 6. Mevcut GDD'ye önerilen değişiklikler

| GDD'deki mevcut karar | Risk veya tutarsızlık | Öneri |
| --- | --- | --- |
| Kapalıyken ihtiyaç düşüşü (12 saat tavan, 20 taban) | Dönüşte bakım borcu | Kapalıyken düşüşü kaldır; oturum içi hafif bağlamsal ihtiyaçlar |
| Neşe düşükken / bakılmayınca üzgün ifade | Suçluluk ve bağlılık baskısı | Her dönüşte sıcak karşıla; üzgünlük ihmal ile tetiklenmez |
| Bakımdan 1, ilk günlük girişten 2 yıldız | Tekrar ve giriş teşviki | Günlük ödülü kaldır; bakımın ödülü doğal animasyon |
| Mini oyunda 1–3 yıldız, yıldızla alışveriş | Performans kıyası ve kaynak biriktirme | Sonucu ve üretimi öne çıkar; kozmetiği serbest/etkinlikle aç |
| Dört gösterge halkası, yıldız sayacı | Ekran üstünde görev listesi hissi | Küçük, bağlamsal ikonlar; yıldız sayacı kaldırılırsa arayüzü sadeleştir |
| Varsayılan sürekli mikrofon | İstem dışı ortam sesi | Açık dinleme kipi; ikon ve karakter pozu, kolay kapatma |
| Telefon sallama, olası telefonla zıplama | Cihaz düşürme ve hareket riski | Parmağıyla sallama; sabit cihaz, oturarak alternatif |
| Brokoliye daha fazla tokluk; zorunlu olumlu tepki | Yiyeceği ahlaki/ödül ölçeğine bağlama | Tercihler komik ama nötr; denemek veya atlamak serbest |
| Dondurma haftada bir / günde bir | GDD içinde farklı zaman kısıtları | Gerçek takvim zorunluluğunu kaldır; tarif ve serbest seçim |
| Mini oyun 45–90 sn, diş fırçalama 120 sn | Genel süre kuralı ile özel etkinlik farkı | Kısa oyunlar esnek; 120 sn yalnız isteğe bağlı diş ritüeli |
| Ebeveyn kapısı 7+5 gibi basit işlem | 5–7 yaşta çözülebilir | Yaşa uygun daha güvenilir yetişkin kapısı; yayın öncesi test |

**İhtiyaç sistemi önerisi:** Tokluk, enerji, temizlik ve neşe tamamen kaldırılmak zorunda değil; bakımın role-play değerini koruyabilir. Hiçbiri yeni etkinlikleri kilitlemez. Düşük değerler ağlama, suçlama, kırmızı uyarı veya geri dönme çağrısı üretmez. Pıtır çocuk yokken de iyi durumdadır.

**Ödül önerisi:** P0'da günlük ödül ve bakım başına yıldız kaldırılır. P1'de yıldız ekonomisinin tamamen kaldırılması veya yalnızca para olmayan görsel hatıra simgesine dönüştürülmesi karara bağlanır. Mevcut yıldızlı kayıt varsa kozmetik haklar kaybedilmeden göç planı yapılır.

## 7. Yaş, erişilebilirlik ve güvenlik sözleşmesi

| 3–4 yaş için temel kip | 5–7 yaş için zenginleştirilmiş kip |
| --- | --- |
| Tek adım, büyük hedef, 1–2 seçenek | İsteğe bağlı 2–3 adım ve daha çok seçenek |
| Basit taklit ve dokunma | Ritim yaratma, basit sıra ve neden-sonuç |
| Renk/şekil ve kısa görsel olay | Tahmin, üretim ve hikâye oluşturma |
| Tekrarlanan gösterim | Birden fazla çözüm ve serbest deneme |

Her iki kip aynı evi ve karakteri kullanır. Yaş seçimi ebeveyn tarafından yapılabilir; çocuğun sesinden veya davranışından yaş, gelişim ya da sağlık çıkarımı yapılmaz. Etkinlikte kalıcı başarısızlık etiketi yoktur. İpucu önce animasyonla, gerekirse kısa sesle verilir; ses kapalıyken temel işlevler anlaşılır kalır.

Mevcut 96×96 px hedef ve 24 px aralık referansı 1080 px tasarım içindir. Farklı ekran yoğunluklarında gerçek dokunma alanı cihaz üzerinde ölçülür; Android erişilebilirlik boyutları ve küçük el kullanımı ayrıca kontrol edilir. Renk tek işaret değildir. Az hareket kipinde sarsıntı ve yoğun parçacıklar azaltılır. Sesler yumuşak ve ayarlanabilir olmalıdır.

**Gizlilik:** Mikrofon yalnız açıkça başlatılmış etkileşimde aktiftir. İzin yoksa oyun eksiksiz çalışır. RAM tamponu tekrar, iptal, oda değişimi, arka plan ve kapanışta temizlenir; ses dosyası, transkript, tanımlayıcı veya analitik oluşturulmaz. Yerel kayıt yalnız oyun ilerlemesi ve ebeveyn ayarlarını tutar. Ebeveyn bağlantıları ve sıfırlama çocuk ekranından ayrılır; veri silme işlemi ayrıca onaylanır. Mağaza, izin ve gizlilik beyanı yayın öncesinde güncel kurallara karşı doğrulanacaktır; bu belge hukuki uygunluk garantisi değildir.

## 8. Yeni çekirdek döngü ve örnek oturum

**Merak et → Birlikte oyna → Dene → Üret → Birlikte sevin → İstersen dinlen.**

Bu bir zorunlu sıra değildir. Çocuk istediği odada bakım veya serbest oyun yapabilir, sonuç beklemeden çıkabilir. Pıtır'ın davetleri bir sonraki görevi dayatmaz.

Örnek 5 dakikalık oturum: Pıtır neşeyle selam verir → çocuk burnuna dokunur, Pıtır hapşırır → şapka düşer, çocuk takar → iki vuruşlu ritim oyunu başlar → bahçeye geçip çiçeği sular, rüzgâr gülünü döndürür → çocuğun isteğiyle odaya döner ve Pıtır'a iyi geceler der. Yıldız, görev kotası veya gün serisi yoktur. Süre ve sıra örnektir, hedef değildir.

## 9. Üretim ve entegrasyon öncelikleri

| ID | Öncelik | İş paketi | Tahmini yük | Katkı hipotezi |
| --- | --- | --- | --- | --- |
| P0-01 | P0 | Karşılıklı ritim, dokunmatik alternatif | Orta | Çok yüksek |
| P0-02 | P0 | Canlı boşta davranış, tepki zinciri | Orta | Çok yüksek |
| P0-03 | P0 | İhtiyaç, ödül ve mikrofon revizyonu | Düşük–orta | Yüksek |
| P1-01 | P1 | Kalıcı üretim ve hatıra albümü | Orta | Çok yüksek |
| P1-02 | P1 | Ekran dışı güvenli keşifler | Düşük | Yüksek |
| P1-03 | P1 | Sesle çevre ve sanal deneyler | Orta | Yüksek |
| P1-04 | P1 | Tercih ağırlıkları, yaş kipleri | Orta | Yüksek |
| P1-05 | P1 | Mevcut dört oda / mini oyun dönüşümü | Orta–yüksek | Yüksek |
| P2-01 | P2 | Atölye ve keşif ormanı | Yüksek | Teste bağlı |
| P2-02 | P2 | Hikâyeler, mevsimsel çeşitlilik | Yüksek | Teste bağlı |

Yük ve katkı etiketleri kod incelemesi veya süre ölçümü değil, göreli planlama tahminidir. İlk sürümde P0 + seçilmiş P1 içerikleri hedeflenir; P2 çekirdek kabulünden önce başlatılmaz.

**Mevcut mimariyi genişletme:** `pitir.tscn` yeniden kullanılabilir kalır; `pitir.gd` davranış ve tepki yürütür. `OyunDurumu` ihtiyaçlar, hatıralar ve yerel tercihleri; `SesYoneticisi` mikrofon/oynatma karşılıklı kilidini ve ses miksini; `Ayarlar` ebeveyn kiplerini yönetir. Ritmi algılama ayrı bir bileşen olabilir. Oda ve mini oyunlar sinyallerle çalışır. Yeni sistemlerin isimleri uygulamaya yön veren önerilerdir; mevcut kod deposu görülmemiştir.

**Varlık önceliği:** Hazır karakter ve yatak odasıyla P0 doğrulanır. Ek kareler: alkış, ritme eşlik, oyuncağı gösterme, merakla bakma, burnu kapatma, şaşkınlık, esneme, okşanma, köpük, sevinç. Mevcut 1024×1024 şeffaf karakter kareleri, ayak tabanı ve merkez hizası standardı korunur; oda varlıkları 1080×1920. Şapka düşmesi için ayrı aksesuar katmanı kullanılır. Hazır olduğu GDD'de bildirilen varlıklar bu belgede yeniden üretilmez.

## 10. Prototip, test ve kabul kapıları

**Aşama A — İmza prototipi:** Tek oda, mevcut Pıtır, burun tepki zinciri, iki vuruşlu karşılıklı ritim ve mikrofon kapalı alternatif. Amaç karakterin yalnızca tepki veren bir kukladan farklı hissedip hissettirmediğini gözlemek.

**Aşama B — Dikey dilim:** Yatak odası ve mutfak, baskısız bakım, kayıt, basit üretim ve doğal bitiş. Ardından banyo/bahçe ve diğer P1 içerikleri. P0 başarısızsa yeni oda eklemek yerine etkileşim dili düzeltilir.

| Kapı | Önerilen kabul ölçütü |
| --- | --- |
| K1 — İlk tepki | Referans cihazda geçerli dokunuşların p95 ilk tepki süresi ≤100 ms; sesin bitmesini bekleyen taklit ayrıca ölçülür. |
| K2 — Temel erişim | Her yaş grubunda 5 çocuktan en az 4'ü ilk etkinliği yetişkin anlatımı olmadan keşfedebilmeli. |
| K3 — Karşılıklılık | Her yaş grubunda 5 çocuktan en az 4'ü en az bir karşılıklı sırayı anlayıp tamamlayabilmeli; denemeyi reddetmek ayrı kaydedilir. |
| K4 — Baskısız çıkış | Her etkinlikten çıkış mümkün; 24/72 saat sonra kayıt/bitki/kozmetik kaybı ve ihmal tepkisi yok. |
| K5 — Mikrofon ve gizlilik | İzin red/iptal, uyku, oda değişimi, arka plan, kesinti, hoparlör geri beslemesi; kalıcı ses dosyası ve ağ trafiği yok. |
| K6 — Dayanıklılık | Hızlı dokunma, iki parmak, art arda oda değişimi, kayıt sırasında kapanış; kilitlenme ve yinelenen ödül yok. |
| K7 — Performans | GDD hedefi: 2 GB RAM Android'de 60 FPS, ilk açılış <3 sn; gerçek cihazda kare süresi, bellek, ısınma ölçülür. |
| K8 — Ebeveyn / erişilebilirlik | Mikrofon kapalı, az hareket, ses kapalı, ebeveyn süre sınırı ve sıfırlama senaryoları eksiksiz. |

İlk test için önerilen örneklem: 3–4 yaşta 5, 5–7 yaşta 5 çocuk; ebeveyn onayı ve gözetimiyle. Bu sayı istatistiksel genelleme sağlamaz; kullanılabilirlik sorunlarını erken bulma amaçlıdır. Çocuk rahatsız olduğunda veya bırakmak istediğinde test sona erer. Ses/video kayıtları varsayılan olarak alınmaz. Gözlem formu kişisel kimlik olmadan, dışarıda tutulur; oyun içi analitik eklenmez.

Gözlenecekler: ilk kendiliğinden etkileşim, sıra almayı anlama, yanlış dokunuş sonrası toparlanma, Pıtır'ın davetine tepki, mikrofon olmadan eşdeğer oyun, odalar arası geçiş, doğal bırakma. Başarı yalnız ekranda geçirilen süreyle ölçülmez. GDD'deki “5 dakika oynuyor” kapısı bu ölçütlerle tamamlanmalı veya değiştirilmelidir.

## 11. Tasarım sınırları ve onay bekleyen kararlar

**Kapsam dışı:** Çevrimiçi yapay zekâ sohbeti, kişisel ses arşivi, reklam, uygulama içi satın alma, günlük giriş zinciri, sürpriz ödül kutusu, enerjiyle oyun kilitleme, utandırma, yalnızlık söylemi, zorunlu eğitim seviyesi, kamera/konumla görev doğrulama. Fiziksel etkinlikler tıbbi tedavi veya gelişim değerlendirmesi olarak pazarlanmaz.

| Karar | Öneri | Durum |
| --- | --- | --- |
| D01 — Ürün kimliği | Karşılıklı Oyun ana imza | Onay bekliyor |
| D02 — İhtiyaçlar | Kapalıyken düşüş yok, oyun kilidi yok | Onay bekliyor |
| D03 — Ekonomi | Günlük/bakım yıldızı kaldır; üretim ve hatıra öncelikli | Onay bekliyor |
| D04 — Mikrofon | Açık ve isteğe bağlı dinleme kipi | Onay bekliyor |
| D05 — Yaş kipleri | Ebeveyn seçimi, esnek zorluk | Onay bekliyor |
| D06 — Kapsam | İlk prototip tek oda; P2 ertelenir | Onay bekliyor |
| D07 — İş modeli ve dil | GDD'deki ücretsiz/ücretli, seslendirme ve dil kararları açık kalır | Onay bekliyor |

**Son hüküm:** Pıtır'ın farklılaşması içerik sayısından değil, etkileşimlerin karşılıklı ve bağlama duyarlı olmasından gelmelidir. Önce karakterin bu imzası doğrulanmalı, ardından ev ve keşif dünyası genişletilmelidir. Mevcut GDD değiştirilmemiştir; bu belge öneri katmanıdır.
