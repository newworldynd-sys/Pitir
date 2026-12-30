# Pıtır

3-7 yaş çocuklar için, sesini taklit eden ve dokununca tepki veren sanal dost oyunu. Godot 4.4+, Android öncelikli.
Tasarım dokümanı: `belgeler/GDD.md`

## Çalıştırma
Godot 4.4 veya üstünde **Import** → `project.godot` → F5.

## Şu an oynanabilir olanlar
| Etkileşim | Tepki |
| --- | --- |
| Açılış | Pıtır her seferinde aynı sevinçle karşılar (ne kadar ara verilmiş olursa olsun) |
| Davul | **Karşılıklı ritim:** çocuk çalar, Pıtır taklit eder; bazen kendi ritmini önerip bekler. Aynı sayıda vuruşla cevap gelirse sevinç dansı. Puan, yanlış, geri sayım yok |
| Boşta | Nefes, göz kırpma, sallanma; bir kez kendiliğinden ritim daveti (cevapsız kalırsa tekrar etmez) |
| Konuş, sus | Pıtır sesini tiz tekrar eder, ağzı sesle oynar; müzik otomatik kısılır |
| Buruna dokun | Ağırlıklı, art arda tekrarsız tepki: hapşırma, şaşkınlık, kıkırdama, kaşıma, burnu kapatma |
| Hapşırık zinciri | Şapka uçup yere düşer → Pıtır şapkaya bakar → çocuk dokunursa şapka kafaya geri zıplar |
| Göbeğe dokun | Kıkırdar, titrer, kalpler |
| Kafaya dokun / sürükle | Şaşırır / gözlerini kapatıp mırlar, kalpler |
| Elma | Çıtır çıtır yer, kırıntı düşer |
| Ay (ya da yatağın kendisi) | Pıtır esner, yatağa yürür, atlayıp yorganın altına girer; kamera onu izler. Işık kararır, ninni, horlama, Zzz; tavanda renkli yıldızlar yanar ve dokununca çınlar. Pıtır'a dokununca, düğmeyle ya da davulla uyanır, yataktan atlayıp yerine döner (`yatak.gd`; yatağın sol yarısı oda resminin aynasıdır) |
| Oyun parkı | Sol üstteki dört renkli kareli düğme oyun seçme ekranını açar: oyunlar türüne göre dört renkli şeritte (kelime, sayı, düşünme, sanat ve duygu) büyük düğmelerle durur. Pıtır her gün en az oynanan oyunlardan birini önerir; o düğme yıldız taşır, Pıtır'a dokununca açılır. Oyun kapanınca parka dönülür. Yeni oyun `oyun_parki.gd` → `SERITLER`'e eklenir |
| Su | Küvet, Pıtır girince musluktan dolar ve dalgalanır; suya dokununca sıçrar, musluğa dokununca rengi değişir (mavi, pembe, yeşil, mor, sarı) ve adı söylenir. Deniz, dere ve şelale akar (`su.gdshader`, maskeler `araclar/su_maske_uret.py`); dokununca halka yayılır |
| Fıskiye | Bahçede, çitin önünde. Dokununca yedi renkli su fışkırır, arkasında gökkuşağı açılır, Pıtır sevinir; yeniden dokununca yükselir, kendiliğinden kapanır |
| Havai fişek | Oyun parkında. Gece göğünde nereye dokunulursa oraya fişek çıkar, renkli bir şekil olarak açılır (daire, yıldız, kalp, çiçek). Dört fişekte bir rengin adı söylenir ve yıldız yanar; beşinci yıldızda büyük gösteri. Yanlış yoktur |
| Ayıkla | Oyun parkında. Nesneler ait olduğu sepete sürüklenir: önce renge, sonra büyük–küçüğe, sonra yere göre (orman, plaj, yol, mutfak). İlkini Pıtır koyar. Yanlışta nesne yerine döner, doğru sepet hoplar. İki sepet → üç, dört nesne → altı; üç tur bir set |
| Renk karıştır | Oyun parkında. Pıtır bir renk ister, çocuk iki boya seçer; boyalar palette karışır ve çıkan rengin adı söylenir (kırmızı + sarı = turuncu...). Başka renk çıkarsa palet temizlenir; iki denemeden sonra doğru boyalar hoplar. İlk setten sonra beyaz ve pembe gelir. Üç renk bir set |
| Doğum günü pastası | Oyun parkında. Çocuk kremanın rengini seçer, altı süs koyar, gösterilen sayı kadar mum diker. Işık söner; telefona üfleyince ya da mumlara dokununca mumlar söner. Üç pasta bir set |
| Kardan adam | Oyun parkında. Kartopu sağa sola sürüklendikçe büyür; üç top üst üste gelir, sonra burun, şapka ve atkı ya da papyon takılır. Üç kardan adam bir set |
| Uzay yolculuğu | Oyun parkında. Roket parmağı izler, toplanan yıldızlar sayılır; yetince bir gezegene inilir, uzaylı el sallar, gezegenin rengi söylenir. Son durak Ay |
| Uçurtma | Oyun parkında. Pıtır bir renk gösterir, uçurtmayla o renkten üç kurdele yakalanır; kurdeleler kuyruğa eklenir. Üç renk bir set |
| Meyve suyu | Oyun parkında. Üç meyve seçilir, blendera dokununca karışır, suyun rengi meyvelerden çıkar, Pıtır içer. Üç bardak bir set |
| Dalış | Oyun parkında ve plajdaki denizaltıda. Denizaltı parmağa gider, deniz sağa sola kayar; Pıtır'ın gösterdiği canlı aranır. Bulunamazsa ok yön gösterir. Dört canlı bir set |
| Dans partisi | Yatak odasında lambaya dokununca disko topu iner, renkli ışıklar ağır ağır döner (yanıp sönmez), Pıtır dans eder. Lambaya bir daha dokununca biter |
| Ateş böcekleri | Ormanda güneşe dokununca akşam olur. Dokunulan böcek kendi renginde yanar, yananlar sayılır; yedisi de yanınca kalp çizerler |
| Oto yıkama | Oyun parkında. Çamurlu taşıt sabunla köpürtülür, duşla durulanır, havluyla kurulanır; araç parmağı izler. Üç taşıt bir set |
| Pizza | Oyun parkında. Sos parmakla sürülür, sekiz malzeme sayılarak konur, fırında pişer, dilimlere dokununca Pıtır yer. Üç pizza bir set |
| Keşif parıltısı | Dokununca bir şey olan ama belli olmayan yerler (lamba, ayna, güneş, denizaltı...) ilk dokunuşa kadar ışıldar |
| Banyo aynası | Banyoda aynaya dokununca Pıtır komik yüzler yapar; her dokunuşta sıradaki yüz gelir |
| Arka plana geçiş | Mikrofon, kayıt ve sesler hemen durur; dönüşte temiz başlar |
| Odalar | Yatak odası ↔ mutfak ↔ banyo ↔ bahçe: kenardaki oka dokun, Pıtır zıplayarak yürür; uyurken oda değişmez |
| Mutfak tepsisi | Yiyeceğe **dokun** → Pıtır'a uçar ve yenir; **sürükle** → kaseye ya da Pıtır'a bırak |
| Brokoli | Komik surat; Pıtır ya dener ya kenara koyar, ikisi de nötr |
| Birlikte tarif | Kaseye 3 malzeme (ya da 1-2 koyup kaseye dokun) → Pıtır karıştırır → renkleri karışan içecek → tadına bakar → bardak rafa konur ve kalıcı durur (son 3) |
| Banyo | Pıtır odaya girince küvete atlar. Araçları **sürükle** ya da **dokun**: sabun köpük biriktirir (çoğalınca köpükten şapka), duş köpüğü ve lekeleri temizler, havlu kurular, ördek yüzer ve vıklar |
| Diş Fırçala | Banyoda fırçaya dokun: dişleri sürükleyerek ya da dokunarak parlat. Kum saati = 2 dakikalık eşlik modu, çocuk aynı anda kendi dişini fırçalar |
| Bahçe | Saksıya tohum ek, sula (her sulamada bir aşama), çiçek açsın; saksıyı boya; tohumu çimene bırakınca serbest çiçek; kelebeğe, rüzgâr gülüne, topa ve çiçeğe dokun |
| Karşılıklı top | Bahçede topa dokun ya da fırlat: Pıtır tutar, kafa atar ya da havaya atıp yakalar, geri atar |
| Ortak tarif | İlk malzemeyi koyup bekle: Pıtır da bir malzeme gösterip kaseye atar (iki tarifte bir) |
| Karşılıklı köpük | Pıtır'ı köpürtüp dur: üç köpük üfler, patlatınca yeniden üfler (en çok 3 tur) |
| Ce-e | Pıtır boştayken bazen gözlerini kapatır; dokun, "ce" yapsın |
| Saksı taşıma | Açan çiçeği Pıtır'a sürükle (ya da iki kez dokun); başka odada pencereye ya da rafa koyar |
| Meyve Bağı | Bahçedeki ağaca dokun: elma ve armut düşer; çileği çimenden kopar. Dokun ya da sürükle, sepete girsin. Dolu sepete dokun: Pıtır mutfağa taşır, meyveleri oradan kaseye ya da Pıtır'a ver |
| Uçan şapka | Bahçede sakin bir anda rüzgâr şapkayı uçurur; dokun, geri gelsin. Dokunmazsan Pıtır kendisi alır |
| Saklanan ördek | Ördek küvetteyken Pıtır'ı köpürt ve bekle: ördek bir köpüğün arkasına saklanır, köpükleri patlatıp bul |
| Kelimeler | Pıtır, dokunulan nesnenin adını bir kez söyler (137 kelime: yiyecek, renk, şekil, beden, eşya, oda adı; dakikada en çok 4). Ebeveyn ayarı: Türkçe + İngilizce (önce Türkçe, sonra İngilizce), İngilizce, Türkçe, kapalı; seçilmediyse cihaz diline göre. Ses dosyası yoksa sessiz geçer |
| Bul bakalım | Oyun parkında (sol üstteki dört renkli kareli düğme açar; her odada). Pıtır bir kelime söyler, çocuk kartlardan doğrusuna dokunur; yanlışta ceza yok, kart solar ve kelime yinelenir. Beş tur bir set; ilk set iki kartla ve yalnız nesnelerle, sonra üç kart, renkler (balon) ve sayılar (bir–beş yıldız) eklenir; harf sesleri üretilince dördüncü setten itibaren harf turu da çıkar (harfler İngilizce öğretilir, Türkçe telefonda da; ebeveyn dili "Türkçe" seçtiyse Türkçe) (doğru harfin ardından o harfle başlayan bir kelime gösterilir). Pıtır'a dokununca kelime yeniden söylenir |
| Gölgesini bul | Oyun parkında. Üstte gölgeler, altta resimler; çocuk her resmi kendi gölgesine sürükler, yerine oturan resmin adı söylenir. Yanlış gölgede resim yerine döner; ceza yok. Bitirilen tur arttıkça 3, 4 ve 6 parça |
| Müzik | Oyun parkında. Sekiz çubuklu ksilofon (nota sesleri kodla üretilir); dokununca ya da parmak kaydırınca çalar, Pıtır dans eder. Pıtır'a dokununca kısa bir ezgi çalar; çocuk aynı sırayla çalarsa ezgi bir nota uzar (2–5 nota), tutmazsa Pıtır yeniden çalar |
| Günün sürprizi | Her takvim günü yatak odasında bir hediye kutusu bekler; dokununca açılır, içinden albümde olmayan bir kelime çıkartması çıkar ve adı söylenir. Seri ya da "kaçırdın" yok |
| Gün ışığı | Cihaz saatine göre odaların tonu hafifçe değişir (sabah ılık, akşam turuncu, gece mavimsi); hiçbir şeyi kilitlemez |
| Plaj (7. oda) | Denizden zıplayan balık, kıyıda yürüyen yengeç, kayaya konan martı, deniz yıldızı: dokununca hoplar, adı söylenir. Kıyıya vuran üç kabuk toplanıp kovaya girer ve sayılır. Kovaya dokundukça kumdan kule çıkar ve sayılır; beşinci kulede kale tamamdır, kovaya bir daha dokununca kum düzlenir. |
| Elma ağacı | Ormanda. Oyun her yeni günde açıldığında bir aşama büyür (filiz → fidan → genç ağaç → çiçekli → elmalı); beş günde tamamlanır, hiç solmaz. Büyümüş ağaç günde beş elma verir: dokundukça tek tek düşer ve sayılır |
| Duygular ve büyük–küçük | "Bul bakalım"da duygu turu (Pıtır'ın yüzleri: mutlu, üzgün, şaşkın, uykulu, kızgın; harf turuyla dönüşümlü) ve "Düşün"de setin son sorusu olarak büyük–küçük (aynı nesnenin üç boyu). İkisi de kelime sesleri üretilince kendiliğinden açılır (`belgeler/URETIM_LISTESI.md`) |
| Çizim canlanır | "Resim yap" kapanınca son resim cihazda saklanır (`user://cizim.png`, yalnız son resim) ve yatak odasındaki şövalede durur; oyun kapanıp açılsa da oradadır. Resme dokununca kâğıttan çıkar, gözleri açılır, halının önünde zıplayarak bir tur atıp yerine döner. Resim yokken şövaleye dokunmak "Resim yap"ı açar |
| Kalıcı dünya | Bahçedeki yuva gün gün değişir: yumurta, çatlak yumurta, civciv, tavuk (her yeni takvim gününde bir aşama, geri dönmez); tavuk her gün bir yumurta bırakır, dokununca civciv çıkar (en çok üç). Plajda boş kuma dokununca pati izi kalır ve kaydedilir (en çok 24). Bahçenin havası mevsime göre değişir: kışın kar, sonbaharda yaprak, ilkbahar ve yazın polen |
| Üfle ve eğ | Bahçedeki karahindibaya dokununca öne gelir; telefona üfleyince tohumları uçar, rüzgâr gülü döner (mikrofondan yalnız ses seviyesi okunur, o sırada Pıtır taklit etmez; mikrofon kapalıysa bir daha dokunmak yeter). Telefonu eğince odanın havası (toz, polen, kar) o yana süzülür, plajda deniz topu yuvarlanır. Telefonu sallayınca ormanda ağaç sallanır ve elması düşer, bahçede rüzgâr gülü döner, plajda balık zıplar. İvmeölçer izin gerektirmez |
| İki dilli arkadaş | İki dil seçiliyken (Türkçe telefonda olağan durum) kelimenin Türkçesini Pıtır, İngilizcesini sağ üstte dalında oturan papağan söyler; papağanın sesi aynı kaydın ince perdesidir. Papağana dokununca son kelimeyi İngilizce yineler. Tek dil seçiliyken papağan görünmez |
| Düşün | Oyun parkında. Üç tür akıl sorusu sırayla, beş soru bir set: farklı olanı bul (dört karttan üçü aynı), örüntüyü tamamla (elma, muz, elma, muz, elma, ?), kaç tane (1–5 nesne, doğru rakam). Doğru cevabın adı ya da sayısı söylenir; yanlışta kart solar, ceza yok. Setler ilerledikçe örüntüler uzar (AB → AAB/ABB → ABC) ve seçenek üçe çıkar; dört setten sonra örüntünün boşluğu ortada da olabilir. Dördüncü soru sıralamadır: aynı nesnenin üç (sonra dört) boyu karışık durur, çocuk küçükten büyüğe sırayla dokunur ve her biri basamağına oturur ("küçük" ... "büyük"); üç setten sonra kimi zaman rakamlar sıralanır ve her dokunuşta sayı söylenir |
| Kendi sesini taklit etmeme | Oyunun müziği ve efektleri hoparlörden mikrofona döner. Pıtır ana çıkışın o anki düzeyini izler, mikrofona dönen yankıyı dinlerken öğrenir ve yalnız onu en az 8 dB aşan sesi çocuğun sesi sayar (`pitir.gd` → `yanki_esigi`, `yanki_payi_db`). Üfleme de aynı eşiği kullanır. Açılışta eşik bilerek yüksektir, birkaç saniyede cihaza göre iner |
| Yakala | Oyun parkında. Yukarıdan meyveler (ilk setten sonra kimi turda renkli balonlar) düşer; sepet parmakla ya da telefonu eğerek sağa sola gider. Pıtır bir şey söyler ve balonunda gösterir; yalnız o yakalanır, sayılır ("bir, iki...") ve beşincide tur biter. Aranmayan sepetten geri seker, kaçan bir şey kaybettirmez. Üç tur bir set; setler ilerledikçe düşüş hızlanır |
| Hangisi eksik | Oyun parkında. Rafta üç (sonra dört, beş) nesne durur; perde iner, biri kaybolur, perde kalkar. Çocuk alttaki kartlardan gideni seçer; kart soru işaretli yuvaya uçar, adı söylenir. Görsel hafıza. Beş soru bir set |
| Seksek | Oyun parkında. Derenin üstünde rakamlı taşlar durur; çocuk sırayla dokunur (1, 2, 3...), Pıtır taştan taşa zıplar ve sayıyı söyler. Yanlış taş sallanır, sıradaki taş zıplayarak kendini gösterir. İlk setlerde taşlar yol gibi dizilidir, sonra karışır ve çoğalır (5 → 7 → 10); ilk setten sonra setin son turu geriye sayılır. Üç tur bir set |
| Balık tut | Oyun parkında. Denizde üstünde rakam yazan balıklar yüzer. Pıtır bir sayı söyler ve balonunda o kadar yıldız gösterir; çocuk o rakamı taşıyan balığa dokunur, balık kovaya atlar. Yanlış balık kaçar. Beş balık bir set; setler ilerledikçe balıklar çoğalır, hızlanır, sayılar ona çıkar |
| Yapboz | Oyun parkında. Bir resim parçalara ayrılır; tahtada silik hali durur. Çocuk parçayı sürükler, yerine yaklaşınca oturur; yanlış yere bırakılan tepsiye döner. Tamamlanınca Pıtır adını söyler. 2×2 → 2×3 → 3×3; üç resim bir set |
| Labirent | Oyun parkında. Pıtır labirentin köşesinde, aradığı şey en uzak yerde. Çocuk parmağını yol boyunca sürükler ya da kareye dokunur; Pıtır duvara kadar o yöne yürür, varınca bulduğu şeyin adını söyler. Her seferinde yeni labirent (her kareye tek yol); 4×5 → 5×6 → 6×7. Üç labirent bir set |
| İlk ses treni | Oyun parkında (sesi hazır harf yoksa görünmez). Lokomotifte bir harf yazar, Pıtır söyler; adı o harfle başlayan resim vagona biner, adı söylenir, tren yola çıkar. Yanlış resim sallanır ve solar. Harfler harflerin öğretildiği dildedir. Üç, sonra dört resim; beş vagon bir set |
| Sayıyla boya | Oyun parkında. Karelerden bir resim; her karede rakam. Çocuk rakamlı boyalardan birini seçer (rengin adı söylenir), o rakamlı karelere dokunur ya da parmağını gezdirir. Başka rakamlı kare boyanmaz. Kalp, ağaç, ev, çiçek, gökkuşağı (iki renkten beşe); üç resim bir set |
| Terazi | Oyun parkında. Sol kefede birkaç meyve, sağda daha azı; terazi ağır yana eğik. Çocuk "kaç tane daha" gerektiğini rakamlardan seçer, o kadar meyve sağ kefeye konur. Eşitlenirse terazi düzelir ("eşit"); değilse eklenenler geri alınır. Kefelerin altında meyve sayısı yazar. Toplamaya giriş; beş soru bir set, setler ilerledikçe sayılar dokuza kadar çıkar |
| Söyle | Oyun parkında (mikrofon kapalıysa görünmez). Pıtır'ın ses taklidi telaffuz alıştırmasına dönüşür: bir resim belirir, Pıtır adını söyler ve kulağını uzatır; çocuk söyler, Pıtır çocuğun sesini kendi ince sesiyle tekrar eder, sonra kelimeyi bir kez daha doğru söyler. Konuşma tanıma yoktur, yanlış diye bir şey olmaz; ses gelmezse Pıtır bir kez daha söyler, sonra sıradaki kelimeye geçer. Ses yalnız o an çalınır, saklanmaz. Beş kelime bir set |
| Rüya | Pıtır uyuyunca başının üstünde rüya balonu belirir; bugün duyulan resimli kelimelerden en çok üçü sırayla geçer. Balona dokununca Pıtır uyanmaz, resmin adı söylenir. Gün sonu sakin bir tekrardır; bugün kelime duyulmadıysa rüya çıkmaz (`ruya.gd`) |
| Akıllı tekrar | Çocuğun yanıldığı kelime ve sayılar puan alır, bildikçe düşer (`oyun_durumu.gd` → `zor_isaretle`, `zor_bildi`, `zor_sec`). Bul bakalım, Düşün'ün "kaç tane" sorusu ve Söyle zorlanılanları daha sık getirir; Düşün, İyi gel ve Pıtır'a öğret'teki yanlışlar da işaretlenir. Ebeveynin Bugün kartında "Zorlandıkları" satırı görünür |
| Dükkân | Sol üstte, albümün yanında; düğmesinin üstünde yıldız sayısı yazar. Para birimi yıldızdır ve yalnız oynayarak kazanılır (bitirilen her set 1–3 yıldız, `oyun_durumu.gd` → `YILDIZ_KAZANCI`; başlangıçta 5 yıldız). Gerçek para ve reklam yoktur. Yazısız: her eşyanın altında bir yıldız ve fiyatın rakamı durur; yetmeyen eşya soluktur, dokununca Pıtır fiyatı söyler. İki raf: giysiler (6; alınınca gardroba girer, Pıtır hemen giyer) ve oda süsleri (4; yatak odasında kalır: flama, ışık zinciri, oyuncak ayı, mobil). Tezgâhın arkasında Pıtır durur. Oynayarak açılan eski giysiler hediye olarak kalır |
| Bugün kartı (ebeveyne) | Ebeveyn kapısından geçince önce bu kart açılır: bugün kaç dakika oynandığı, bugün duyulan son altı kelime iki dilde ve bu kelimelerden biriyle ekransız bir öneri ("Evde kırmızı (red) bir şey bulup getirmesini isteyin", "Birlikte beş tane şey sayın"). Öneri türü günden güne değişir. Karttan "Ayarlar"a geçilir. Bugünün kelimeleri kayıtta `bugun` altında tutulur, ertesi gün sıfırlanır |
| Önce–sonra | "Düşün"ün sıralama sorusu tek sayılı setlerde bir hikâyedir: üç resim karışık durur (tohum, filiz, çiçek / yumurta, çatlak yumurta, civciv / yumurta, civciv, tavuk / fidan, ağaç, elmalı ağaç). Çocuk olanları sırasıyla dizer; yuvalarda bir, iki, üç nokta vardır. Bitince resimler sırayla hoplar |
| Pıtır'a öğret | Oyun parkında. Roller değişir: ortada bir resim durur, Pıtır onun için bir şey söyler ve kimi zaman yanılır (muza "elma", kırmızıya "mavi", üç topa "beş"; sayıda söylediği rakam balonunda görünür). Çocuk yeşil tik ("evet") ya da kırmızı çarpıya ("hayır") basar. Pıtır yanılmışsa çocuk doğrusunu gösterir: elma hangisi, ya da doğru rakam hangisi. Sonra Pıtır doğrusunu söyler ve sevinir. Beş soru bir set; ceza yok |
| Paylaş | Oyun parkında. İki (sonra üç) orman arkadaşı gelir, ortada bir avuç meyve durur. Tabağa her dokunuşta yığından bir meyve o tabağa gider; tabağın üstünde kaç meyve olduğu rakamla yazar. Herkesin payı eşitse arkadaşlar sevinir ve pay sayısı söylenir; değilse az alan üzülür, fazlalar yığına döner. Dört paylaştırma bir set |
| İyi gel | Oyun parkında. Pıtır'ın bir derdi vardır, çocuk ona iyi geleni seçer: üzgün → sarıl (kalp), korkmuş → ışık (karanlık ekran aydınlanır), kızgın → nefes (Pıtır'la iki derin nefes, halka büyüyüp küçülür), uykulu → yatak, üşümüş → atkı. Pıtır yalnız duygunun adını söyler; doğru seçimde çarenin adı ve "mutlu" gelir. Dört dert bir set; ilk sette iki kart, sonra üç. Yanlışta kart solar, ceza yok |
| Gece, gündüz ve yağmur | Cihazın saatine göre akşam sekizden sabah altıya pencerelerde ve bahçe ile plajın göğünde ay ve yıldızlar görünür; dört günde bir (takvimden hesaplanır, internet gerekmez) gök grileşir ve yağmur yağar (kışın bahçede kar sürer). Pencere camına ya da açık havada güneşe/aya dokununca Pıtır gördüğünü söyler: güneş, bulut, gündüz; ay, yıldız, gece; yağmur. Gök katmanları `araclar/gok_uret.py` ile oda resimlerinden üretilir |
| Zıt anlamlar | "Düşün"ün son sorusu büyük–küçük ile zıt çiftler arasında dönüşür: sıcak–soğuk, dolu–boş, açık–kapalı, hızlı–yavaş, gündüz–gece. İki resim durur, Pıtır birini söyler. Ormanda salyangoz çok yavaş sürünür (dokununca "salyangoz", "yavaş"); tavşan her ikinci dokunuşta hızla koşar ("hızlı"). Mutfakta dolan bardak "dolu" der. Sesi olmayan çift sorulmaz |
| Sayma (1–10) | Sayarak oynanan her yerde (sepete meyve, patlayan balon, düşen elma, yakalanan yaprak, toplanan kabuk, kum kulesi) sayma artık ona kadar sürer ve söylenen sayının rakamı dokunulan yerin üstünde belirir. Tavuğa dokununca civcivleri sırayla hoplar ve sayılır. "Düşün"ün "kaç tane" sorusu üç setten sonra ona kadar çıkar (altıdan ona sesler hazırsa) |
| Havaya göre giyinme | Kışın karlı bahçede ya da yağmurlu günde açık havada Pıtır ürperir, başının üstünde bir düşünce balonu belirir: karda bere, sonra atkı; yağmurda sarı yağmur şapkası. Balona dokununca giyer, adı söylenir; giysi gardropta yoksa açılır. Balon kendiliğinden kaybolur, giymemek bir şey kaybettirmez. Tam giyinik çıkınca günde bir kez sevinir |
| Hayvan bakımı | Bahçede civciv çıktıktan sonra iki kap durur: yem ve su. Boş kaba dokununca dolar, tavuk ve civcivler koşup yer ya da içer; kaplar her yeni gün boşalır. Girişte yem kabı boşsa civcivler öter ("aç"), yiyince "tok". İkisi de doldurulan günün ertesinde yuvanın yanında bir tüy bekler; dokununca çite takılır ve tüyler sayılır. Bakmamak bir şey kaybettirmez. "Düşün"ün zıt çiftlerine aç–tok eklendi |
| Gün düzeni | Cihazın saatine göre Pıtır günün işini düşünür ve başının üstünde balonla gösterir: sabah (06–11) diş fırçası, öğle (11–15) yemek, akşam (17–20) banyo, gece (20–06) uyku. Balona dokununca o odaya gider. İş yapılınca sevinir, o gün bir daha istenmez. Balon kendiliğinden kaybolur ve seyrek geri gelir (oturumda en çok üç kez); yapmamak bir şey kaybettirmez, hiçbir oyun kilitlenmez |
| Ebeveyn ayarları (eğme, üfleme) | Ebeveyn kapısının arkasında: "Eğme ve sallama" aç/kapa, "Eğme yönünü ters çevir" (cihazda ters çıkarsa), "Üfleme: kolay / orta / zor" (eşiği 6 dB kaydırır) |
| Yol (taşıtlar odası) | Sekizinci oda, plajın sağında. Denizde gemi, rayda tren, yolda araba ve otobüs, gökte uçak. Taşıta dokununca sesi duyulur, adı söylenir ve bir hareket yapar (araba yola çıkıp dolanır, uçak takla atar, raya dokununca tren gelir). Otobüs, tren ve uçak arada bir kendiliğinden geçer. Trafik ışığına dokununca kırmızı ile yeşil arasında değişir ("dur", "geç"); kırmızıda araba ve otobüs dur çizgisinde bekler. Telefon eğilince araba yuvarlanır, sallanınca korna çalar. Odaya girince Pıtır halının soluna geçer; yolun sağ yarısı, park yeri ve ışık açıkta kalır |
| Mevsim görünüşü | Bahçenin resmi cihazın takvimine göre değişir: kışın karlı, sonbaharda sarı-turuncu yapraklı, ilkbaharda çiçekli, yazın özgün hali. Resimler `araclar/mevsim_uret.py` ile özgün bahçe resminden yeniden boyanır; çizgiler ve yerleşim aynı kaldığı için nesnelerin yerleri değişmez |
| Yaz | Oyun parkında. Ekranda büyük, soluk bir rakam ya da harf durur; çocuk parmağıyla üstünden geçer, büyük kısmı boyanınca harf renklenir ve adı söylenir (rakamda o kadar yıldız, harfte o harfle başlayan bir kelimenin resmi). Sıra 1–5, sonra alfabe; kalınan yer kayıtta tutulur. Yön ve süre denetimi yok |
| Resim yap | Oyun parkında. Kâğıt düğmesi boyama sayfaları arasında gezer (boş kâğıt + mevcut görsellerin dış çizgilerinden üretilen on sayfa, `araclar/boyama_uret.py`); çizgiler boyanın üstünde durur, sayfanın adı söylenir. Parmakla boyama tuvali: renk balonuna dokununca renk seçilir ve adı söylenir; damga (yıldız, kalp, çiçek, kelebek) seçilince adı söylenir, tuvale her dokunuş bir damga basar. Sabun tuvali temizler. Resim oyun açıkken tuvalde kalır, kaydedilmez |
| Eşini bul | Oyun parkında. Hafıza kartları: kartlar kısa bir an açık gösterilir, sonra kapanır; çocuk ikişer ikişer açar, açılan her kartın adı söylenir. Aynı resimler açık kalır, tutmayanlar biraz bekleyip kapanır; ceza ve süre yok. Bitirilen oyun arttıkça 2, 3, 4 ve 6 çift; üç çiftten itibaren araya bir renk, dört çiftten itibaren bir sayı girer |
| Atölye | Beşinci oda. Tepsideki şekil (daire, kare, üçgen, yıldız, kalp) tahtadaki kendi boşluğuna sürüklenir, oturunca adı söylenir; yanlış boşluk sallanır, ceza yok. Beşi de oturunca tahta yeni sırayla boşalır. Raftaki boya kavanozuna dokununca rengi söylenir |
| Orman | Altıncı oda. Hayvanlar (tavşan, sincap, kuş, kirpi, baykuş, kurbağa) saklandıkları yerden sırayla çıkar; dokununca sesi ve adı duyulur. Düşen yapraklar yakalanınca sayılır. Dere ve mantarlar dokununca ses verir |
| Kelime albümü | Albümün ikinci sekmesi (elma). Duyulan her kelime çıkartma olur; dokununca Pıtır yeniden söyler. Boş yuva ya da sayaç yoktur |
| Sayarak oynama | Sepete giren meyveler ve art arda patlatılan balonlar sayılır (bir–beş). İki dilde her sayış tek dildedir, diller sırayla değişir |
| Yürüme | Zemine dokun: Pıtır oraya yürür; saksıya ve rüzgâr gülüne uzanır |
| Leke | Sulama Pıtır'a çamur sıçratır, banyo temizler. Oturumla birlikte silinir |
| Gardrop | Yatak odasında dolap düğmesi: dokun giy, tekrar dokun çıkar. 12 parça; kalanlar ilgili etkinlik bir kez yapılınca hediye gelir |
| Balonlar | Balon düğmesine basılı tut, şişsin; bırak, tavana uçsun ve odada kalsın (en çok 10). Balona dokununca patlar. Açılan şeritten şekil ve renk seçilir |
| Pıtır'la Hareket | Müzikle 8 hareket (zıplama, dans, el sallama, eğilme, çömelme, uzanma, dönme, sallanma arasından), çocuk karşısında eşlik eder; telefona dokunmak gerekmez. Ebeveyn ayarında "oturarak" seçeneği var |
| Hatıra albümü | Sol üstteki defter: yapılan içecekler ve çiçekler. Boş yuva ya da sayaç yok |
| Hafif ihtiyaçlar | Oturum içinde bir kez: açlıkta mutfak oku/tepsi parlar, uzun uyanıklıkta esner ve ay parlar. Kapalıyken hiçbir şey azalmaz |
| Ebeveyn kapısı | Sağ üstteki dişliye 3 sn basılı tut → yazıyla verilen çarpımın sonucunu gir (3 yanlışta 30 sn kapanır) → müzik, efekt, mikrofon, az hareket, günlük süre sınırı, ilerlemeyi sıfırla |
| Günlük süre sınırı | Dolunca Pıtır yatak odasına döner, esner ve uyur. Kapatıp açmak sıfırlamaz (`user://sure.cfg`); gece yarısı ya da ebeveyn süreyi uzatınca uyandırılabilir |

## Klasörler
```
sahneler/   ana.tscn, pitir.tscn
scriptler/  pitir.gd (karakter), ritim_oyunu.gd, mutfak.gd, banyo.gd, bahce.gd, esyalar.gd (odalar arası eşya), bag.gd (meyve bağı ve sepet), album.gd, gardrop.gd,
            balonlar.gd, balon_secim.gd, hareket_oyunu.gd, pasta.gd, kardan_adam.gd, ayna.gd, uzay.gd, ucurtma.gd, meyve_suyu.gd, dalis.gd, disko.gd, ates_bocegi.gd, yikama.gd, pizza.gd, kesif.gd, dis_fircalama.gd, bul.gd (Bul bakalım), esle.gd (Eşini bul), resim.gd (Resim yap), golge.gd (Gölgesini bul), yaz.gd (harf ve rakam yazma), dusun.gd (akıl soruları), duygu.gd (İyi gel: derde çare), oyun_tabani.gd (yeni oyunların ortak tabanı), yakala.gd, eksik.gd, terazi.gd, seksek.gd, balik.gd (Balık tut), yapboz.gd, labirent.gd, tren.gd (İlk ses treni), boya.gd (Sayıyla boya), ayikla.gd, karistir.gd (Renk karıştır), havai.gd (Havai fişek), oyun_parki.gd (oyun seçme ekranı), yatak.gd, kuvet_suyu.gd, su.gd + su.gdshader (deniz, dere), fiskiye.gd, soyle.gd (söyle, Pıtır tekrar etsin), ruya.gd (uyurken günün kelimeleri), dukkan.gd (yıldızla alışveriş), sus.gd (alınan oda süsleri), ogret.gd (Pıtır'a öğret: evet, hayır), paylas.gd (eşit paylaştırma), muzik.gd (ksilofon), gun.gd (gün ışığı, günün sürprizi), agac.gd (elma ağacı), canlilik.gd (oda havası, dokunma parıltısı, konfeti), atolye.gd, orman.gd, plaj.gd, yol.gd (kodla kurulan odalar), sovale.gd (canlanan resim), civciv.gd (gün gün büyüyen yuva), karahindiba.gd (üfleme), egim.gd (eğme ve sallama), arkadas.gd (ikinci dili söyleyen papağan), gok.gd (gece, gündüz, yağmur), giyin.gd (havaya göre giyinme), rutin.gd (gün düzeni), dusunce_balonu.gd (ikisinin ortak balonu), bakim.gd (yem, su, tüy), kelime_resmi.gd (kelimelerin resimleri), ebeveyn_kapisi.gd, ana.gd,
            oyun_durumu.gd + ayarlar.gd + ses_yoneticisi.gd + kelimeler.gd (autoload)
gorseller/  karakter/, odalar/, efektler/, ikonlar/, kozmetik/, yiyecek/, mutfak/, banyo/, bahce/, balon/, dis/
ses/        muzik/, efekt/, LISANS.md
araclar/    hizala.py, sapka_dene.py, ses_uret.py, efekt_ciz.py, mutfak_ciz.py,
            banyo_bahce_ciz.py, kozmetik_ciz.py, dis_ciz.py, paket_isle.py, paket2_isle.py, kelime_uret.py, muzik_uret.py, gok_uret.py, mevsim_uret.py, tasit_sesi_uret.py (korna ve düdükler, kodla), ses_denetle.py (kelime seslerini Whisper ile dinler)  (Godot dışı, Python 3)
belgeler/   GDD.md, TASARIM_ONERILERI_V1.md, PITIR_TASARIM_ONERILERI_V2.md, PITIR_TASARIM_ONERILERI_V3.md, URETIM_LISTESI.md
```

## Odalar arası eşya eklemek
Eşyalar `OyunDurumu.veri["esyalar"]` içinde tek listede durur: `{"tur", "renk", "oda", "yer"}`, `oda = -1` Pıtır'ın elinde demektir. Durabilecekleri yerler `esyalar.gd` → `YERLER`. Yeni tür için `_yap()` içine çizimini ekle.

## Araçlar
- `python3 araclar/paket_isle.py <paket>/gorseller gorseller` – Codex'ten gelen ham görsel paketini oyunun boyut, hiza ve katmanlarına çevirir. Karakter kareleri, küvet, saksı, rüzgâr gülü ve bardak burada işlenir; ham dosyaları elle kopyalamak yerine bunu kullan. `paket2_isle.py` aynı işi ikinci (21'lik) paket için yapar.
- `python3 araclar/hizala.py yeni_kare.png --cikis gorseller/karakter` – Codex'ten gelen yeni karakter karesini ayak tabanına göre hizalar (şeffaf arka plan gerekir). Gerekenler: `pip install pillow opencv-python numpy`
- `python araclar/maske_uret.py gorseller/karakter` – karakter karelerinin dokunma maskelerini üretir (`gorseller/karakter/maske/`, 128x128). Yeni kare ekleyince ya da kareyi değiştirince yeniden çalıştır; maskesi olmayan karede dokunuş karenin tamamında sayılır.
- `python3 araclar/yatak_ciz.py gorseller` – yorgan, ayak ucu ve fıskiyeyi çizer (cairocffi).
- `python3 araclar/su_maske_uret.py gorseller` – orman, plaj ve yol resimlerindeki suyun maskesini üretir (opencv); bu resimler değişirse yeniden çalıştır.
- `python3 araclar/pasta_ciz.py gorseller` – pastanın gövde, krema, mum ve alevini çizer (`gorseller/pasta/`; krema ve mum beyazdır, oyunda renklenir). Gerekenler: `pip install cairocffi`
- `python3 araclar/oyun_ciz.py gorseller` – roket, gezegen, uzaylı, uçurtma, kurdele, blender, denizaltı, mercan, disko topu, pizza ve fırını çizer (`gorseller/pizza/`, `gorseller/uzay/`, `gorseller/ucurtma/`, `gorseller/dalis/`, `gorseller/mutfak/blender_*`, `gorseller/duygu/disko_topu.png`). `pasta_ciz.py` ile aynı gereksinim
- `python araclar/sekil_uret.py` – atölyedeki beş şeklin görsellerini çizer (`gorseller/atolye/`).
- `python3 araclar/muzik_uret.py ses/muzik` – oyunun üç müziğini üretir: ana tema, aynı ezgiden ninni ve hareket oyunu sürümü (ffmpeg, numpy, scipy). Ezgi ve akorlar dosyada düz yazıyla durur, değiştirip yeniden çalıştırılabilir. `muzik_oyun` 124 vuruşta kalmalı.
- `python3 araclar/ses_uret.py ses` – prototip efektleri yeniden üretir; ElevenLabs efektlerini koyduktan sonra çalıştırma, üstüne yazar.
- `python3 araclar/efekt_ciz.py gorseller` – parçacık, ikon ve kozmetik dokularını yeniden çizer (cairocffi).

## ElevenLabs sesleri
Metinler ve promptlar `belgeler/URETIM_LISTESI.md` → "ElevenLabs üretim listesi". İndirdikten sonra proje klasöründe:
```
python3 araclar/kelime_uret.py bol en kelimeler.mp3     # tek kaydı 20 kelimeye böler → ses/kelime/en/
python3 araclar/kelime_uret.py efekt indirilenler/      # kırpar, yüksekliği dengeler → ses/efekt/
python3 araclar/kelime_uret.py pitir tepkiler/         # Pıtır'ın kelimesiz tepkileri → ses/pitir/ (dosya yoksa eski sesler çalar)
```
26 efektin kırpma, yükseklik ve perde ayarları `kelime_uret.py` → `EFEKT_AYAR` tablosundadır; bir efekti yenileyince önce oradaki `kes` değerini yeni kayda göre düzelt. Yeni kelime: `scriptler/kelimeler.gd` → `KELIMELER`. API anahtarını repoya koyma.

## Ayarlar (Pitir düğümü → Inspector)
- Ses taklidi tepki vermiyorsa `esik_db` düşür (-40). Ortam gürültüsü otomatik öğrenilir; `gurultu_payi_db` konuşmanın gürültünün ne kadar üstünde olması gerektiğini belirler.
- `tizlik` 1.5–1.8 arası en komiği.
- Dokunma bölgeleri 1024x1024 görsel pikseli cinsinden.

## Yeni oda eklemek
Oda betiği `ARACLAR`, `arac_tut`, `arac_dokun`, `arac_birak`, `girildi`, `cikildi` sunar (örnek: `banyo.gd`). Odayı `ana.tscn`'de bir öncekinin 1080 piksel sağına koy, `ana.gd` içindeki `odalar`, `arka_planlar` ve `tepsiler`'e ekle; oklar ve tepsi kendiliğinden çalışır.

Uyarı: `araclar/*_ciz.py` betikleri yer tutucuları yeniden çizer. Gerçek görselleri koyduktan sonra çalıştırırsan onların üstüne yazar.

## Görsel ve ses üretimi
Üretilecek her görsel ve ses, hazır promptu, boyutu ve önceliğiyle `belgeler/URETIM_LISTESI.md` içinde. Önce P0 satırlarından başla.

## Ekran oranı ve dokular
- Sahne 1080x1920 olarak ortada durur (`stretch/aspect = expand`). Daha uzun ekranda üst ve alt boşluğu odanın kendi kenar satırı doldurur, daha geniş ekranda yanlar perdeyle kapanır (`ana.gd` → `_yerlesim`, `_bantlari_kur`). Arayüz katmanları aynı miktarda kaydırılır; arayüz noktasını odaya çevirirken `_ui_dunya` kullan.
- Karakter kareleri, oda görselleri ve `dis/agiz.png` VRAM sıkıştırmalı içe aktarılır (`compress/mode=2`, yüksek kalite): bellekte dörtte bir yer tutar. Yeni kare ya da oda eklerken `.import` dosyasında aynı ayarı ver.
- `gorseller/_bekleyen/` henüz oyunda kullanılmayan görselleri tutar (yoğurt, tabak, pasta). İçindeki `.gdignore` yüzünden pakete girmez; kullanılacağı zaman asıl klasörüne taşı.
- Kelime dili ebeveyn seçmediyse cihazdan gelir: cihaz Türkçe ve `ses/kelime/tr/` doluysa Türkçe, yoksa İngilizce (`ayarlar.gd` → `cihaz_dili`).

## Oda yerleşimi
Oda görseli değişirse etkileşim noktaları da taşınmalı (hepsi odanın 1080x1920 koordinatında):
- Pıtır'ın ayakları: `pitir.gd` → `ZEMIN_Y` (1610)
- Mutfak: kase (165, 868) `ana.tscn`, raf `mutfak.gd` → `RAF_YERLERI`; pencere ve raftaki saksı yerleri `esyalar.gd` → `YERLER`
- Banyo: Pıtır'ın küvetteki yeri `banyo.gd` → `KUVET`; ön kenar `banyo/kuvet_on.png` oda görselinden kesilir
- Bahçe: `bahce.gd` → saksı yerleri, `GUL_YERI`, `CIM`

Prompt satırları `belgeler/URETIM_LISTESI.md` içinde.

## Yeni karakter karesi eklemek
Kareyi `hizala.py` ile hizalayıp doğru adla `gorseller/karakter/` içine koy. Şu adlar kendiliğinden kullanılır: `kasima`, `burun_kapatma`, `sevinc`, `ritim_vurus`, `sasirma`, `yemek_bos`, `icme`, `esneme`, `oksanma`, `merak_yana`, `alkis`.
Şapka, gözlük ve boyun aksesuarının yeni pozda görünmesi için `pitir.gd` içindeki `KOZMETIK_YERI` tablosuna o pozun noktalarını ekle (önizleme: `araclar/sapka_dene.py`); eklenmezse o pozda gizlenirler.

## Kayıt
`user://kayit.json`: ziyaret sayısı, açılan kozmetikler, üretimler, etkinlik sayaçları. Ses, konuşma, kimlik ya da zaman damgalı geçmiş tutulmaz. Uygulama kapalıyken hiçbir şey azalmaz.
Her kayıt önce `kayit.gecici.json` dosyasına yazılıp doğrulanır, bir önceki `kayit.yedek.json` olarak kalır. Bozulan kayıt `kayit.bozuk.json` adıyla kenara alınır ve yedekten devam edilir.

## Android
- Export → Android → Permissions → yalnızca **Record Audio**. İnternet iznini kapat.
- Ses kaydı yalnızca bellekte tutulur, hiçbir yere gönderilmez.

## Repo oluşturma (PC'de)
```
git init
git add .
git commit -m "Pıtır prototipi"
git branch -M main
git remote add origin <repo-adresi>
git push -u origin main
```
Sesler ve görseller küçük olduğu için Git LFS şimdilik gerekmiyor.

## Sınama

`godot --headless --path . --script araclar/sina.gd` oyunların temel akışını başsız koşar ve `GECTI` ya da `KALDI` yazar (menü, Bul bakalım, Eşini bul, Gölgesini bul, Düşün, önce–sonra, Pıtır'a öğret, Paylaş, Yakala, Hangisi eksik, Terazi, Seksek, Balık tut, Yapboz, Labirent, İlk ses treni, Sayıyla boya, Ayıkla, Renk karıştır, Havai fişek, yatak, su, fıskiye, İyi gel, Söyle, rüya, akıllı tekrar, dükkân, Bugün kartı, müzik, Resim yap, Yaz sırası, günün sürprizi, ağaç, şövale, yuva, kum izleri, üfleme, eğme ve sallama, papağan). Proje dosyaları Godot 4.6 ile kaydedilmiştir; 4.4'te "kart ekrana sığıyor" denetimi kalır. Mikrofon ve ivmeölçer değerleri sınamada elle verilir; gerçek üfleme ve eğme yalnız telefonda denenir. Görüntü, ses kalitesi ve gerçek dokunma sınanmaz. Kayıt dosyası sınamadan önceki haline döndürülür.

## Paket boyutu

APK yaklaşık 64 MB (23.12 ölçümü; aynı gün 115 MB idi): oyun motoru 26 MB, ilk altı oda resmi 14 MB, sesler 7,5 MB, kalan 250 görsel 12 MB.

- Görseller kayıplı WebP olarak içe alınır (`.import` içinde `compress/mode=1`, `lossy_quality=0.92`). Yeni görsel eklerken aynı ayarı ver; Godot'nun varsayılanı kayıpsızdır ve üç kat yer tutar.
- İlk altı oda resmi ve diş oyununun ağız resmi ekran kartı biçiminde kaldı (`compress/mode=2`, ASTC): hepsi aynı anda yüklü durduğu için bellekte dörtte bir yer kaplamaları, pakette tuttukları 14 MB'tan değerlidir.
- Karakter pozları (39 adet, 1024x1024) WebP'ye çevrildi: paket 41 MB küçüldü, karşılığında doku belleği yaklaşık 70 MB arttı (masaüstü ölçümü: gezintide 169 MB → 241 MB). `pitir.gd` → `kare()` isteğe bağlı pozlardan yalnız son 8'ini bellekte tutar. Az bellekli telefonda sorun çıkarsa `gorseller/karakter/*.png.import` içinde `compress/mode=2` yapıp yeniden içe almak eski duruma döndürür.
