# PITIR — Tasarım Önerileri V2.0
## Karakter derinliği, karşılıklı oyun ve bağlantılı dünya

**Tarih:** 21.12.2026  
**Durum:** Öneri / onay bekliyor  
**Ana kaynak:** `Pıtır – Oyun tasarım dokümanı (1).md` (21.12.2026)  
**Önceki tur:** `PITIR_TASARIM_ONERILERI_V1.md`

> **Belgenin işlevi:** Güncellenmiş GDD'yi denetlemek, önceki önerilerin karşılığını görmek ve ikinci tasarım turunu tanımlamak. GDD'nin yerine geçmez. D01–D07 kararları kaynakta olduğu gibi korunur; yeni öneriler kullanıcı onayından sonra GDD'ye aktarılır. Uygulama durumu GDD'nin beyanına dayanır; kaynak kod, gerçek cihaz ve çocuk testleri bağımsız olarak incelenmemiştir. Bu belge güncel mağaza veya mevzuat uygunluk denetimi değildir.

## 1. Yönetici özeti

Pıtır artık bakım simülasyonu değil, karşılıklı oyun ve keşif odaklı bir sanal dost olarak tanımlanıyor. İlk tasarım turunun başlıca kararları GDD'ye girmiş: yıldız ekonomisi kaldırılmış, çevrimdışı ihtiyaç düşüşü yok, birlikte üretme ve hatıra sistemi tanımlanmış, ritim ve olay zincirleri prototipte uygulanmış olarak işaretlenmiş.

İkinci turun amacı yeni içerik sayısını artırmak değildir. Pıtır'ın bir karakter olarak gerçekten canlı, bağlama duyarlı ve karşılıklı oyun kurabilen bir dost gibi davranmasını sağlamaktır. Dört oda bunun için yeterli bir başlangıç alanıdır.

**Ana tez:** Çocuk Pıtır'a yalnızca bir şey yaptırmaz; Pıtır ile birlikte bir şey yapar. Pıtır'ın oyundaki varlığı sonuç üzerinde anlamlı bir fark oluşturur.

**Dört tasarım sütunu:**

1. **Yaşayan Pıtır:** Kendiliğinden hareket eder, çevresiyle etkileşir.
2. **Karşılıklı Pıtır:** Çocukla sırayla oyun kurar; çocuğun cevabı bir sonraki davranışı etkiler.
3. **Hatırlayan Pıtır:** Yalnızca yerel oyun içi deneyimlere dayanarak etkinlik çeşitliliğini uyarlayabilir; kişisel veri veya ses arşivi oluşturmaz.
4. **Bağlantılı dünya:** Bir odadaki üretim başka bir odada yeni bir oyun fırsatına dönüşür.

Karşılıklı Oyun ana imza olarak kalır. Diğer üç sütun bu imzanın destek katmanlarıdır; birbirinden kopuk dört yeni ana sistem olarak ele alınmamalıdır.

## 2. İlk tasarım turunun durum denetimi

| Öneri | GDD'deki durum | Açık nokta |
| --- | --- | --- |
| Karşılıklı oyun | D01 onaylı; dokunmatik ritim Aşama A'da tamamlanmış görünüyor | Gerçek cihaz ve çocukla sıra alma testi |
| Canlı karakter | Nefes, göz kırpma, sallanma prototipte var | Nesneyle ilişkili inisiyatif ve hareket |
| Olay zincirleri | Şapka düşmesi prototipte var | Oda değişimi, kesinti, tekrarlama ve farklı zincirler |
| Baskısız ihtiyaç | D02 onaylı; oturum içi bağlamsal ipuçları var | 24/72 saat yokluk senaryoları |
| Yıldız ekonomisinin kaldırılması | D03 onaylı | Eski belge ifadelerini ve olası kod kalıntılarını temizleme |
| Birlikte üretme | İçecek, saksı ve çiçek prototipte var | Birden çok odada kullanılabilen nesne modeli |
| Hatıra albümü | Prototipte var; boş yuva ve sayaç yok | Kayıt dayanıklılığı ve isteğe bağlı kullanım |
| Fiziksel hareket | Yer tutucu görsellerle uygulanmış olarak bildiriliyor | Güvenli ve oturarak oynanabilir cihaz testi |
| Ekran dışı keşif | P1 planı | Uygulama ve güvenlik testi |
| Oyunla bilim | P1 planı | Doğru fiziksel sonuçlar ve yaşa uygun etkileşim |
| Yaş kipleri | D05 ertelenmiş | Ebeveyn seçimi ve esnek karmaşıklık |
| Kişilik/tercih motoru | Tam sistem tanımlı değil | Yerel, sınırlı, kapatılabilir tercih belleği |
| Sesle çevreyi değiştirme | Üfleme ve rüzgâr gülü tasarımda; tam kapsam ve bağlantı doğrulanmamış | Mikrofon kararı sonrası prototip |
| Gerçek Android ve çocuk testi | Bekliyor | K1–K8 kabul kapıları |

**Hüküm:** Tasarımın benimsenmesi ile uygulamanın doğrulanması ayrı tutulmalıdır. Aşama C'de yer tutucu görsellerle üretilmiş içerik olması, Aşama A/B kabulünün gerçekleştiği anlamına gelmez.

## 3. GDD tutarlılık denetimi — B01–B11

| Kod | Kaynak bölüm ve sorun | Önerilen düzeltme | Öncelik |
| --- | --- | --- | --- |
| B01 | Çekirdek döngü: giriş metninde eski oyna-bakım-ödül ifadesi | Merak → karşılıklı oyun → isteğe bağlı üretim → paylaşım/dinlenme; her adım atlanabilir | P0 |
| B02 | Odalar ve eşyalar: Gösterge sütunu ve göstergeye bağlı oda anlatımı | Sütunu “oyun fırsatı” olarak değiştir; eski sayısal ihtiyaç değerleri geri gelmesin | P0 |
| B03 | İfade seti: düşük uyku göstergesi esnemeyi tetikliyor | Oturum bağlamı, gönüllü dinlenme veya belirli davranışla tetikle | P0 |
| B04 | İfade seti: mini oyun kazanma/hediye açma ile sevinç | Ortak etkinlik sonucu, keşif veya doğal sevinç; kazanma/kaybetme yok | P0 |
| B05 | Sanat varlıkları: `uzgun.png` üretim listesinde | Çocuğun yokluğu ve bakımıyla ilişkili üzgün yüzü üretim listesinden kaldır; varsa kullanım yerlerini denetle | P0 |
| B06 | Arayüz giriş metni ve teknik mimari: eski gösterge şeridi | Göstergesiz arayüz, bağlamsal ikon ipucu ve ebeveyn kapısı olarak eşitle | P0 |
| B07 | Mini oyun tablosunda balon renk/şekil üretimi; yol haritasında şişir-uçur-patlat prototipi | Hangilerinin onaylı kapsam, hangilerinin açık iş olduğunu açıkça belirt; renk/şekil seçimi yapılmadıysa tamamlandı yazma | P1 |
| B08 | Gizlilik bölümünde en az 5 çocuk; yol haritasında iki grupta 5'er çocuk | Tek protokol: ilk biçimlendirici test 3–4 yaş 5, 5–7 yaş 5; 10 çocuk toplam | P0 |
| B09 | Mikrofon davranışı ertelenmiş fakat ses taklidi prototipte var | Prototipteki kullanım ile yayın davranışını ayır; D04 kararı verildikten sonra test et | P0 |
| B10 | Ebeveyn kapısı: yazılı sayı dizisi okuma bilmeyen çocuk varsayımı | Okuyabilen 5–7 yaş çocukların da geçebileceğini kabul et; kritik ayarlar için daha sağlam ebeveyn doğrulaması seç | P0 |
| B11 | Gönüllü uyku bitişi ile ebeveyn süre sınırında zorunlu dinlenme aynı olay gibi | `GonulluUyku` ve `SureSiniri` ayrı durumlar; ikisi de güvenli kayıt/mikrofon kapatma yapar; süre sınırı ceza gibi sunulmaz | P0 |

**Kapanış:** GDD'nin ilgili bölümleri eşitlenir; eski kelimelerin geçtiği yerler bağlamıyla incelenir. Kodda eski gösterge, ödül, ihmal ve kilit mekaniklerinin hâlâ çalışıp çalışmadığı ayrıca doğrulanır. Yıldız biçimli görsel efekt veya kozmetik, yıldız ekonomisi değildir; kör kelime silme yapılmaz.

## 4. Karşılıklı oyun — ritim dışına yayılma

### 4.1 Davranış sözleşmesi

Bir karşılıklı etkileşimde iki tarafın da katkısı olmalıdır. Pıtır'ın bir nesneye bakması tek başına yeterli değildir. Bakış veya hareket bir oyun fırsatı açar, çocuğun tercihi sonucu değiştirir, Pıtır bağlama uygun cevap verir. Çocuk devam etmezse oyun daveti sessizce kapanır.

```text
SERBEST OYUN
  → Pıtır'ın veya çocuğun başlatması
  → görünür/sesli kısa oyun işareti
  → isteğe bağlı çocuk katkısı
  → bağlama uygun Pıtır cevabı
  → doğal sonuç veya serbest oyun
```

- Aynı anda tek gönüllü davet. Yeni dokunuş öncelikli; çocuk başka etkinlik seçerse önceki davet temizlenir.
- Cevap verilmemesi yanlış cevap değildir. Israr, geri sayım, ödül kaybı, üzüntü veya suçlama yoktur.
- Başlatma işaretleri metinsiz, düşük uyarımlı ve erişilebilir olur. Sadece renge veya sadece sese dayanmaz.
- Bir oyun en az bir anlamlı seçim içermeli; Pıtır'ın katkısı çıkarıldığında deneyim gerçekten değişmelidir.

### 4.2 Dört odada örnek oyun fırsatları

| Oda | Pıtır'ın başlatması | Çocuğun katkısı | Pıtır'ın cevabı / sonuç |
| --- | --- | --- | --- |
| Yatak odası | Penceredeki yıldızlara bakar veya bir oyuncak getirir | Yıldıza dokunur, bir şekil ya da oyuncak seçer | Seçimi takip eder, birlikte ışık deseni/oyun oluşturur |
| Mutfak | Meyveye uzanır veya kaseyi getirir | Elma, muz ya da başka malzemeyi seçer | Kaseyi tutar, karıştırır, tarife göre tepki verir |
| Banyo | Köpükten şapka yapar | Köpüğü sakala, bıyığa veya balona dönüştürür | Aynaya bakar, komik bir tepkiyle oyunu sürdürür |
| Bahçe | Kelebeği fark eder, çiçeğe bakar | Bir çiçek seçer veya hareket ettirir | Kelebeği izler, birlikte kısa bir keşif gerçekleşir |

Bunlar zorunlu görevler değildir. Elmaya yetişememe gibi durumlar Pıtır'ın sıkıntıda kaldığı izlenimini vermemeli; çocuk ilgilenmezse Pıtır başka oyuna dönebilmelidir.

### 4.3 Kabul önerisi

İlk sürümde her oda için bir karşılıklı etkileşim, en az iki geçerli çocuk tercihi ve cevapsız kalma yolu yeterli bir kapsam önerisidir. Mevcut K3 kapısı ritimle sınırlı ölçülürken ek gözlemde diğer odalardaki karşılıklılık da ayrı ayrı test edilir. Bu eşikler yeni öneridir, onaylanmış üretim kanonu değildir.

## 5. Bağlantılı dünya — odalar arası etkileşim

Mevcut çamur → banyo bağlantısı iyi bir başlangıç örneğidir. Yeni öneri, odaları bağımsız mini oyun menüleri yerine nesne ve deneyimlerin taşınabildiği tek bir ev olarak ele almaktır.

### 5.1 Örnek zincir

```text
Bahçede meyve yetiştir / topla
              ↓ (isteğe bağlı)
Mutfakta Pıtır ile içecek hazırla
              ↓
Hazırlanan bardağı rafta veya albümde gör
              ↓ (ancak gerçekten leke oluştuysa)
Banyoda köpükle yeni bir oyun başlat
```

Bir zincirin bütün adımları isteğe bağlıdır. Meyve üretmeyen çocuk mutfaktaki temel malzemeleri kullanmaya devam eder. Çamur temizlenmezse başka oda ve oyunlar kilitlenmez. Albüm bir kontrol listesine dönüşmez.

| Kaynak eylem | İkinci kullanım | Kalıcılık |
| --- | --- | --- |
| Bahçede çiçek yetiştirme | Yatak odasında dekor olarak sergileme | Kalıcı üretim |
| Mutfakta meyve kullanma | Bahçede isteğe bağlı yeni tohum oyunu | Tohum/bitki durumu |
| Banyoda ördekle oynama | Bahçedeki su birikintisinde yüzdürme | Yeniden kullanılabilir oyuncak |
| Balon üretme | Başka odada dekorasyon | Mevcut üst sınır korunarak |
| Davul ritmi | Aynı örüntüyü Pıtır'ın dansında kullanma | Oturum içi; kalıcı ritim için ayrı karar |
| Saksı boyama | Evin farklı odalarında sergileme | Kalıcı üretim |
| Oyuncak yapma | Yatak odasında oyuncakla oynama | P1 üretim kapsamı |

Elma ağacı ve oyuncak yapımı gibi yeni içerikler mevcut prototipin parçası olarak kabul edilmez; öneridir. İlk teknik doğrulama mevcut saksı/çiçek ve içecek varlıklarıyla yapılabilir.

### 5.2 Teknik öneri — ortak nesne modeli

Mevcut `OyunDurumu` autoload'u kalıcı üretimlerin sahibi olarak kalır. Oda sahneleri kendi bağımsız kopyalarını kaydetmez. Nesne kimliği, türü, renk/şekil seçimi, mevcut sergileme konumu ve kayıt şema sürümü tek veri modelinden okunur. Sürükleme sırasında nesnenin görseli geçicidir; bırakma tamamlandığında konum güncellenir.

- Nesnenin taşınması ile albümde temsil edilmesi ayrı işlemdir. Albüm kaydı nesnenin ikinci fiziksel kopyası değildir.
- Oda değişimi sırasında yarım sürükleme güvenle iptal edilir. Nesne kaybolmaz veya çoğalmaz.
- Geçici lekeler oturum durumunda kalır; kalıcı bakım borcu yaratılmaz.
- Saklama kapasitesi ve balon sınırı gibi teknik sınırlar görünür kayıp tehdidine dönüşmez. Yeni nesne ekleme/yer değiştirme davranışı önceden tanımlanır.
- Hiçbir bağlantı zinciri temel etkinlik için ön koşul oluşturmaz.

## 6. Karakter davranış mimarisi

| Katman | İşlev | Örnek | Durum |
| --- | --- | --- | --- |
| L1 Temel canlılık | Nefes, göz kırpma, kulak, gövde | Boşta doğal hareket | GDD'ye göre temeli var |
| L2 Bağlamsal tepki | Oda/nesne/dokunuş bağlamı | Köpüklüyken farklı hapşırma | Kısmi; genişletilecek |
| L3 Olay zinciri | Bir olay diğerini açar | Şapka düşer, yeniden takılabilir | İlk zincir bildiriliyor |
| L4 İnisiyatif | Pıtır kendi oyun fırsatını başlatır | Oyuncağa gider ve çocuğa gösterir | Tasarımda var; kapsamlı uygulama doğrulanmamış |
| L5 Hatırlama | Yerel oyun tercihine göre çeşitlilik | Bahçeyi seven çocuk için zaman zaman çiçek oyunu | Yeni öneri |

### 6.1 Davranış seçici

Yeni bir yapay zekâ servisi gerekmez. `Pıtır` bileşenindeki davranış seçici, oda bağlamı, görünür nesneler, aktif animasyon, son davranışlar, geçerli dokunuş ve erişilebilirlik ayarlarından uygun davranış adaylarını filtreler. Rastgelelik yalnız geçerli adaylar arasında çalışır.

Önerilen kesme önceliği:

1. Uygulama arka plana geçişi / ebeveyn süre sınırı / güvenli durma.
2. Gönüllü uyku ve oda geçişi.
3. Çocuğun geçerli yeni dokunuşu veya sürüklemesi.
4. Aktif karşılıklı oyunun cevabı.
5. Bağlamsal inisiyatif ve boşta davranış.

Her davranışın giriş, aktif aşama, tamamlanma ve kesilme yolu olmalı. İlk tepki K1'e uygun şekilde başlatılır; tam animasyonun tamamlanması 100 ms şartı değildir. Mikrofon kapatma ve kaynak temizliği animasyonun bitmesini beklemez.

### 6.2 Tercih motoru — minimal sürüm

Pıtır'ın temel meraklı, oyuncu ve sakar kişiliği sabit kalır. Çocuk profili oluşturmak yerine son birkaç tamamlanmış oyun içi etkinliğin kategorisi kullanılarak gelecekteki gönüllü oyun seçenekleri çeşitlendirilebilir. İlk prototipte yalnız oturum içi bellek yeterlidir. Oturumlar arası kalıcılık ayrı onaya bağlanır.

| Sinyal | Olası davranış | Sınır |
| --- | --- | --- |
| Ritimle oynandı | Ara sıra davul getirir | Aynı davet arka arkaya gelmez |
| Bahçede üretim yapıldı | Çiçeği inceleyebilir | Bakıma dönüş çağrısı yok |
| Bir davet cevaplanmadı | Serbest oyuna döner | İlgisizlik çocuğa ait negatif özellik olarak kaydedilmez |
| Tercih belli değil | Dengeli davranış havuzu | Yaş, duygu, sağlık veya kişilik çıkarımı yok |

Süre, giriş sıklığı veya etkileşim sayısını yükseltmeye yönelik optimizasyon yapılmaz. Ses, konuşma içeriği ve gerçek dünya görevi sonucu kaydedilmez. Kalıcı uyarlama yapılırsa ebeveyn kapatabilir ve sıfırlayabilir. Bu özellik kullanıcı tarafından henüz onaylanmadığından GDD'ye kesin karar olarak yazılmaz.

## 7. Görsel ve animasyon gelişim planı

Pıtır'ın mevcut tasarım kimliği (renk, kalın kontur, oran, yüz) korunur. Sürekli ön cephede aynı noktada durma, canlılık ve eşya ilişkisini sınırlayabilir. Bunun çözümü önce kontrollü hareket alanı, sonra gerekli pozlardır.

| Poz / animasyon | Oyun gerekçesi | Önerilen sıra |
| --- | --- | --- |
| 3/4 yan görünüş | Nesneye yönelme ve bakış | 1 |
| Kısa yürüme/sekme | Odada ilgi noktasına ulaşma | 1 |
| Oturma | Oyuncak, ritim ve dinlenme | 2 |
| Uzanma / tutma | Meyve, kase, saksı ve oyuncak | 2 |
| Yerde oynama | Top, oyuncak ve bahçe | 3 |
| Saklanma / bakma | Güvenli saklambaç ve keşif | 3 |

### 7.1 Üretim ve entegrasyon

- Oda başına önceden tanımlanmış birkaç güvenli ilgi noktası; serbest ve karmaşık yol bulma zorunlu değil. Karakter dokunulabilir alanda kalır.
- Mevcut sprite + Tween yaklaşımı ile kısa bir 3/4 dönüş, yürüme ve uzanma testi yapılır. Skeleton2D veya katmanlı sprite alternatifi aynı sahnede maliyet, görsel kalite, poz geçişi ve kozmetik uyumu açısından kıyaslanır.
- Yeni çizimlerde aynı ölçek, ayak tabanı, renk paleti, kontur ve şeffaf alfa doğrulanır. Karakterin görünüşü pozdan poza kaymamalıdır.
- Şapka, gözlük ve boyun aksesuarlarının bağlantı noktaları poz bazında doğrulanır. Şapka düşme olayı yeni pozlarda da doğru çalışmalıdır.
- `Az hareket` ayarında hareketler yumuşatılır; Pıtır'ın oyun davetleri anlaşılır kalır. Yeni pozlar çocuğun dokunma bölgelerini yanlış hizalamaz.

## 8. Mikrofon, süre sınırı ve erişilebilirlik

### 8.1 D04 için öneri: isteğe bağlı dinleme

Yayın sürümünde mikrofon varsayılan olarak sürekli kayıt yapmamalıdır. Belirgin kulak/mikrofon kontrolü ile kısa dinleme penceresi açılır; dinleme pozu ve görünür durum işareti kullanılır. Çocuk için sesli oyun deneyimi sürer, ebeveyn ise mikrofonu tamamen kapatabilir. Bu bir öneridir, D04 hâlâ açık karardır.

| Durum | Beklenen davranış |
| --- | --- |
| İzin yok / reddedildi | İzin döngüsü yok; dokunmatik oyun çalışır |
| Dinleme açık | Kısa RAM tamponu ve belirgin işaret; süre sınırı tanımlı |
| Pıtır ses çıkarıyor | Mikrofon kaydı kapalı; kendi sesini tekrar yakalamaz |
| Gürültü / algı başarısız | Anladığını iddia etmez; dokunmatik alternatif sunar |
| Oda geçişi, uyku, arka plan, süre sınırı | Kaydı durdurur, geçici tamponu temizler; kendiliğinden yeniden başlamaz |
| Ebeveyn mikrofonu kapatıyor | Açık dinleme anında biter, tekrar izin istenmez |

Ses şiddeti ödül mekanizmasına dönüşmez; bağırma teşvik edilmez. Ham ses diske, günlüğe veya ağ üzerinden herhangi bir sisteme yazılmaz. İzin ve kayıt yaşam döngüsü gerçek Android cihazda incelenir. Android ve iOS mağaza şartları yayın öncesi güncel resmî kaynaklardan ayrıca doğrulanmalıdır.

### 8.2 Yaş kipleri

| 3–4 yaş | 5–7 yaş |
| --- | --- |
| Büyük hedef, tek dokunuşla alternatif | İsteğe bağlı sürükleme ve çok aşamalı üretim |
| 1–2 vuruşluk örnek | Daha uzun veya serbest ritim örüntüsü |
| Tek aşamalı neden-sonuç | Basit tahmin, karıştırma ve karşılaştırma |
| İşaret ve animasyon ağırlıklı | Ek seçenekler; yine okuma zorunluluğu yok |

Yaş kipinin seçimi ebeveynde olur. Yaş grupları katı gelişim sınırı olarak kullanılmaz; her çocuk basit etkileşime geri dönebilir. Oturarak hareket, mikrofon kapalı ve ses kapalı senaryoları korunur. Ebeveyn kapısı okumayı öğrenmiş çocukların da bulunacağı düşünülerek değerlendirilir; süre sınırı ve ilerlemeyi sıfırlama gibi işlemler için daha güvenli doğrulama seçeneği araştırılır. Çocuk testleri kimlik bilgisi, ses veya video arşivi oluşturmaz.

## 9. Üretim sırası ve bağımlılıklar

| Kod | İş | Öncelik | Kapanış kanıtı |
| --- | --- | --- | --- |
| P01 | GDD B01–B11 eşitlemesi | Kritik | Onaylı kurallar ve uygulama durumları ayrı; eski karar kalıntıları temiz |
| P02 | D04 mikrofon sözleşmesi | Kritik | İzin, kapanış, RAM ve geri besleme senaryoları |
| P03 | Gerçek Android testi | Kritik | K1, K5, K6, K7, K8 ölçüm çıktısı |
| P04 | Karşılıklı oyunun çocuk testi | Kritik | K2, K3, K4; iki yaş grubunda gözlem |
| P05 | Oda içinde kontrollü hareket | Yüksek | Yönelme, yürüme, dokunma alanı ve kozmetik uyumu |
| P06 | Bağlamsal inisiyatif | Yüksek | Dört odada karşılıklı etkileşim; reddetme/atlama yolu |
| P07 | Odalar arası nesne bağlantısı | Yüksek | En az bir kalıcı nesne aktarımı; kayıp/çoğalma yok |
| P08 | Yerel tercih motoru | Yüksek | Bağlam ve çeşitlilik testi; kapatma/sıfırlama |
| P09 | Yaş kipi ve erişilebilirlik | Yüksek | Basit/karmaşık alternatif, ses ve mikrofon kapalı oyun |
| P10 | Bilimsel keşif | Orta | Doğru fiziksel sonuç, puansız ve isteğe bağlı oyun |
| P11 | Ekran dışı keşif | Orta | Güvenli iç mekân davetleri; doğrulama/ödül baskısı yok |
| P12 | Nihai görsel/ses kalitesi | Yüksek | Gerçek cihazda görsel ve işitsel cila; lisans kayıtları |
| P13 | Atölye, keşif ormanı, hikâye, mevsimler | Sonraki faz | Ana imza kabul edilmeden başlanmaz |

P01–P04 erken doğrulama şerididir. P03/P04, P05–P08'den önce mevcut prototiple başlangıç verisi toplar; yeni sistemler eklendiğinde yeniden koşulur. P05–P07, mevcut dört odada karakter derinliğinin temelini oluşturur. P08 ve P09 bunun üzerine gelir. P12 için görsel tasarım hazırlıkları paralel yürüyebilir; ancak kapsam genişletme temel kabulün önüne geçmez. P13 açık bir erteleme önerisidir.

## 10. Kabul ve doğrulama sözleşmesi

GDD'nin K1–K8 kapıları korunur. Aşağıdaki ek kontroller ikinci turun önerilen doğrulama kapsamıdır; bunlar geçilmiş test sonuçları değildir.

| Kapı | Ölçüt / senaryo |
| --- | --- |
| K1 İlk tepki | Referans cihazda geçerli dokunuşların p95 ilk tepki süresi ≤100 ms; tam animasyon değil ilk tepki |
| K2 Temel erişim | Her yaş grubunda 5 çocuktan en az 4'ü ilk etkinliği yetişkin anlatımı olmadan keşfeder |
| K3 Karşılıklılık | Her grupta 5 çocuktan en az 4'ü en az bir karşılıklı sırayı tamamlar; ritim dışı örnekler ayrıca gözlenir |
| K4 Baskısız çıkış | Her etkinlikten çıkılabilir; 24/72 saat sonra bakım borcu, kayıp veya ihmal tepkisi yok |
| K5 Gizlilik | İzin reddi, arka plan, oda geçişi, uyku, süre sınırı, ses çıkışı ve mikrofon ayarı; ses dosyası ve ağ trafiği yok |
| K6 Dayanıklılık | Hızlı dokunma, iki parmak, geçiş, kayıt sırasında kapanış; kilitlenme/kayıp yok |
| K7 Performans | GDD hedefi: 2 GB RAM Android, 60 FPS ve 3 sn altı açılış; gerçek cihaz modeli, koşul ve kare süreleri raporlanır |
| K8 Ebeveyn/erişilebilirlik | Mikrofon kapalı, az hareket, ses kapalı, süre sınırı, sıfırlama; erişilebilir alternatifler çalışır |
| EK1 İnisiyatif | Cevapsız davet güvenle kapanır; başka oyuna geçiş engellenmez; ısrar yok |
| EK2 Nesne bütünlüğü | Odadan odaya aktarım, yarım sürükleme, yeniden başlatma ve eski kayıt göçünde kimlik/konum korunur |
| EK3 Poz bütünlüğü | Yeni pozlarda ayak hizası, aksesuar, dokunma bölgesi, az hareket ve kesinti kontrolleri |
| EK4 Tercih belleği | Kapalıyken uyarlama yapılmaz; sıfırlama gerçekten siler; ses veya kişisel profil saklanmaz |

**Çocuk testi yöntemi:** Ebeveyn onayı ve gözetimiyle 3–4 yaşta 5, 5–7 yaşta 5 çocuk. İlk serbest oyun sırasında yardım verilmeden etkileşim keşfi, sıra alma, gönüllü bırakma ve hata toparlama gözlenir. Güvenlik veya rahatsızlık halinde test anında kesilir; yardım gerekirse kaydedilir. Ses/video kaydı yoktur; anonim gözlem notları yeterlidir. Bu küçük örneklem kullanılabilirlik sorunlarını bulmak içindir, genel pazar veya gelişim etkisi hakkında istatistiksel kanıt değildir.

## 11. Karar bekleyen yeni öneriler

| Kod | Önerilen karar | Etki |
| --- | --- | --- |
| V2-D01 | Karşılıklı oyunu dört odada en az bir bağlamsal etkileşime yay | Ana imza derinleşir |
| V2-D02 | Ortak nesne ve odalar arası aktarım modeli | Oda bağlantısı ve tekrar kullanılabilir içerik |
| V2-D03 | Kontrollü oda hareketi + temel poz genişletmesi | Canlılık ve nesne etkileşimi |
| V2-D04 | D04'ü isteğe bağlı dinleme lehine kapat | Mikrofon güvenliği ve öngörülebilirlik |
| V2-D05 | Yerel tercih belleğini önce oturum içi prototiple; kalıcılık ayrı onay | Uyarlama, gizlilik ve kapsam kontrolü |
| V2-D06 | Yeni oda üretimini temel kabul sonrasına bırak | Oda sayısı yerine karakter derinliği |
| V2-D07 | Gönüllü uyku ve ebeveyn süre sınırını ayır; ebeveyn kapısını güçlendir | Güvenlik ve davranış tutarlılığı |

Mevcut GDD'nin D01–D07 numaraları yeniden kullanılmaz; V2-D kodları bu öneri turuna aittir. Sayısal hedefler, davranış öncelikleri ve teknik mimari önerileri kod veya cihaz üzerinde doğrulanmadıkça kesinleşmiş uygulama kabulü sayılmaz.

## 12. Son hüküm

Pıtır için yeni içerik üretiminin en değerli ölçütü, bir nesnenin veya animasyonun kaç yeni karşılıklı oyun fırsatı doğurduğudur. Dört mevcut oda, ritim, mutfak, banyo ve bahçe deneyimleriyle bu yaklaşımı sınamak için yeterlidir. Önce canlı karakter, karşılıklılık ve oda bağlantıları doğrulanmalı; ardından bilimsel keşif, ekran dışı oyun ve yeni alanlar büyütülmelidir.

**Pıtır'ın hedefi daha uzun ekran süresi değil; kısa sürede anlamlı, gönüllü ve birlikte yaşanan bir oyun deneyimidir.**
