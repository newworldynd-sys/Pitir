> Canlı sürüm (durum sütunuyla): https://claude.ai/artifact/JdhtKGHpoqpKaQ5VnTZm18

# Pıtır – Görsel ve ses üretim listesi

Dec 21, 2026 · @mustafa kemal yenidünya

Oyunun bitmesi için gereken bütün görsel ve sesler, dosya adı, boyut, öncelik ve hazır promptlarıyla. P0 imza prototipi, P1 ilk sürüm, P2 sonrası içindir.

## Nasıl kullanılır

Her görsel promptu bir ortak baş + bir içerik satırından oluşur; ortak başı ve bir referans görseli (karakter sayfası ya da yatak odası) her istekte ekle, yoksa stil kayar. Dosya adları oyundaki adlardır; aynı adla koyunca oyun kendiliğinden kullanır.

| Tür | Boyut | Arka plan | Klasör |
| --- | --- | --- | --- |
| Karakter karesi | 1024x1024 | Şeffaf | `gorseller/karakter/` |
| Oda | 1080x1920 dikey | Dolu | `gorseller/odalar/` |
| Kozmetik | 512x512 (oyunda küçültülür) | Şeffaf | `gorseller/kozmetik/` |
| Eşya, yiyecek, ikon | 512x512 | Şeffaf | ilgili klasör |
| Mağaza | Tabloda yazılı | Dolu | `magaza/` (repo kökü) |

**Ortak baş A – karakter karesi** (karakter sayfasını ekle):

```
Use the attached Pitir character exactly (same colors, proportions, outline style). Full body, front view, centered, character fills about 80% of the canvas height, feet touching the same baseline. 1024x1024 PNG, fully transparent background, no shadow, no text.
```

**Ortak baş B – eşya, yiyecek, kozmetik, ikon** (yatak odasını stil referansı olarak ekle):

```
Single cute cartoon object for a children's mobile game, same style as the attached image: soft thick dark-brown outlines, flat pastel colors, one small white highlight, no gradients. Centered, fills about 80% of the canvas, 512x512 PNG, fully transparent background, no shadow, no text.
```

**Ortak baş C – oda** (yatak odasını ekle):

```
Cozy cartoon room background for a 2D mobile game, portrait 1080x1920, same style and palette as the attached bedroom: soft dark-brown outlines, flat pastel colors. A round pastel rug in the center bottom where a character will stand (character feet at about 84% of the image height). No characters, no text.
```

**Dosyaya koyma**

1. Karakter karesi: `python3 araclar/hizala.py yeni.png --cikis gorseller/karakter` ile hizala, sonra `pitir.tscn`’de ilgili alana bağla.
2. Eşya ve ikon: şeffaflığı kontrol et, adı tablodaki gibi koy; mevcut yer tutucunun üstüne yaz.
3. Oda: aynı adla değiştir; tezgâh, raf, küvet gibi etkileşim noktaları farklı yere düşerse sahnedeki konumları güncelle.
4. Bir kare tutarsız çıkarsa (renk, oran, kontur kalınlığı) yeniden üret; tek bir uyumsuz kare bütün oyunu ucuz gösterir.

## İkinci paket (21 görsel)

İlk 80 görselden sonra bu 21 görsel de geldi; hepsi oyunda. Şu an eksik görsel yok. Promptlar yeniden üretmek gerekirse diye duruyor: yeni pozlar Ortak baş A, kalanı aksi yazılmadıkça Ortak baş B ile.

| Dosya | İçerik | Ne için |
| --- | --- | --- |
| bahce/tohum.png | `A small seed packet with a pink flower on it, no text.` | Yer tutucunun yerine |
| ikonlar/hareket.png | `A cheerful simple child figure with both arms raised, exercising.` | Yer tutucunun yerine |
| ikonlar/kum\_saati.png | `A small hourglass with yellow sand and pink caps.` | Yer tutucunun yerine |
| ikonlar/kapat.png | `A big rounded soft-red X mark.` | Yer tutucunun yerine |
| balon/yuvarlak.png, kalp.png, yildiz.png | `A plain pure white balloon, front view, small knot at the bottom, no string, no shading.` Üç şekil: `round`, `heart`, `star` | Yer tutucunun yerine; katmanlara ayırmayı Claude yapar |
| dis/dis.png | `One simple pure white cartoon tooth, front view, rounded, root side at the top.` | Yer tutucunun yerine |
| dis/agiz.png (1080x1920, dolu) | Promptu Banyo ve bahçe eşyaları bölümünde | Yer tutucunun yerine |
| efektler/cimen\_cicegi.png | `A small simple daisy with pure white petals, yellow center and a short green stem.` | Yer tutucunun yerine |
| efektler/kopuk\_topak.png | `A small fluffy clump of white soap foam.` | İsteğe bağlı |
| efektler/damla.png | `A single light-blue water drop.` | İsteğe bağlı |
| efektler/camur.png | `A small brown mud splat, soft rounded edges.` | İsteğe bağlı |
| bahce/sepet.png | `An empty woven picnic basket seen slightly from above, wide open top.` | Meyve Bağı |
| karakter/yan\_bak.png | `Pose: standing in 3/4 view turned to the right, looking to the right, relaxed smile.` | Oda içi hareket |
| karakter/yan\_yuru\_1.png, yan\_yuru\_2.png | `Pose: walking to the right in 3/4 view, mid-step, left foot forward.` İkinci kare: `right foot forward` | Oda içi hareket |
| karakter/uzanma.png | `Pose: 3/4 view to the right, reaching up and forward with one arm.` | Eşyaya uzanma |
| karakter/tasima.png | `Pose: both arms held forward at chest height as if carrying something, hands empty, happy face.` | Eşya taşıma |
| karakter/oturma.png | `Pose: sitting on the floor facing the viewer, legs forward, relaxed smile.` | Birlikte oyun |
| karakter/saklanma.png | `Pose: covering both eyes with both paws, playful smile, peekaboo.` | Ce-e oyunu |

Sola bakan kareler gerekmez; oyun sağa bakanı aynalar.

## Karakter kareleri

Bu tablodaki karelerin hepsi hazır ve oyunda. Poz satırları, bir kareyi yeniden üretmek gerekirse Ortak baş A’nın sonuna eklenir.

| Dosya | Poz satırı (Ortak baş A’dan sonra) | Öncelik | Durum | Oyunda |
| --- | --- | --- | --- | --- |
| normal … uyku (7 kare) | – | – | Hazır | Kullanılıyor |
| dans\_1.png, dans\_2.png | `Pose: dancing, both arms swung up to one side, hips to the other, one foot slightly lifted, happy open mouth.` (iki kare, kollar karşı yönlerde) | P1 | Hazır (Codex) | Hareket oyununda "dans" |
| el\_sallama\_1.png, el\_sallama\_2.png | `Pose: standing, one paw raised at head height waving, palm open, smiling.` (ikinci karede pati dışa eğik) | P1 | Hazır (Codex) | Açılış karşılaması, hareket oyununda "el salla" |
| ziplama.png | `Pose: jumping in the air, both arms up, legs tucked and apart, tail up, very happy.` | P1 | Hazır (Codex) | Hareket oyununda zıplamanın havadaki karesi |
| goz\_kapali.png | `Pose: same as standing relaxed, both eyes gently closed as curved lines, soft smile. Only the eyes differ.` | P1 | Hazır | Göz kırpma, okşama (şimdilik koddan üretildi) |
| kasima.png | `Pose: scratching its nose with one paw, eyes squinting, funny face.` | P0 | Hazır | `kasima_tex`, burun tepkisine kendiliğinden katılır |
| burun\_kapatma.png | `Pose: covering its nose with both paws, eyes wide and playful, giggling.` | P0 | Hazır | `burun_kapatma_tex`, kendiliğinden katılır |
| ritim\_vurus.png | `Pose: drumming, one paw raised high and the other paw down as if hitting a small drum, mouth open happily.` | P0 | Hazır | Ritimde Pıtır’ın vuruşu (kod bağlanacak) |
| sevinc.png | `Pose: jumping with both arms raised high, huge open smile, eyes happy arcs.` | P0 | Hazır | Ortak ritim, tarif, karşılama |
| oksanma.png | `Pose: being petted, eyes closed in bliss, soft smile, head slightly tilted, pink blush on cheeks.` | P0 | Hazır | Okşama |
| yemek\_bos.png | `Pose: chewing happily with cheeks puffed full, paws on belly, eyes happy arcs, nothing in hands.` | P0 | Hazır | Elma dışındaki yiyecekler |
| esneme.png | `Pose: big sleepy yawn, mouth wide open, eyes squeezed, one paw near mouth, ears slightly drooping.` | P0 | Hazır | Uykululuk ipucu, süre sınırı |
| icme.png | `Pose: holding a cup with both paws and sipping from a straw, eyes closed happily.` | P1 | Hazır | Tarif içeceğinin tadı |
| brokoli\_yuz.png | `Pose: holding a small broccoli, comically puzzled face, one eye squinting, tongue slightly out. Playful, not disgusted.` | P1 | Hazır | Brokoli (nötr) |
| banyo.png | `Pose: covered in white soap foam bubbles on head and body, happy closed-eye smile.` | P1 | Hazır | Banyo |
| alkis.png | `Pose: clapping paws together in front of the chest, mouth open cheerfully.` | P1 | Hazır | Alkışlı ritim (mikrofon kararından sonra) |
| sasirma.png | `Pose: surprised, eyes very wide, mouth a small round O, ears straight up.` | P1 | Hazır | Şaşkınlık (şimdilik dinliyor karesi) |
| merak\_yana.png | `Pose: leaning slightly to the right, looking curiously at something on the floor to the right, one paw raised.` | P1 | Hazır | Yere düşen şapkaya bakma, eşya inceleme |
| uykulu.png | `Pose: sleepy, eyes half closed, ears drooping a little, small smile.` | P1 | Hazır | Akşam, uyku öncesi |
| yurume\_1.png, yurume\_2.png | `Pose: side-stepping to the right, mid-step, one foot lifted.` (ikinci kare diğer ayak) | P1 | Hazır | Oda geçişi |
| sulama.png | `Pose: holding a small watering can tilted forward, happy face.` | P1 | Hazır | Bahçede saksı sulama |
| gosterme.png | `Pose: holding up a small toy proudly with both paws toward the viewer, big smile.` | P1 | Hazır | Oyuncak ve üretim gösterme |

Kasima’dan itibaren tablodaki kareler doğru adla `gorseller/karakter/` klasörüne konunca oyun onları kendiliğinden kullanır; banyo, uykulu, yurume, sulama, gosterme ve brokoli\_yuz ise geldiklerinde koda bağlanacak. Şapka, gözlük ve boyun aksesuarının yeni pozda görünmesi için `pitir.gd` içindeki `KOZMETIK_YERI` tablosuna o pozun noktaları eklenir (önizleme: `araclar/sapka_dene.py`); eklenene kadar o pozda gizlenirler.

## Odalar

Her oda Ortak baş C + aşağıdaki içerik satırıyla üretilir. Etkileşim noktaları (tezgâh, raf, küvet, saksı yeri) belirtilen yerde boş bırakılır; eşyalar oyunda ayrı katman olarak konur ki hareket edebilsin.

| Dosya | İçerik satırı (Ortak baş C’den sonra) | Öncelik | Durum | Etkileşim noktaları |
| --- | --- | --- | --- | --- |
| yatak\_odasi.png | – | – | Hazır | Halı ortası |
| mutfak.png | `A kitchen: counter on the LEFT with its top at about 60% of the image height and an empty spot for a bowl, upper cabinets above it, window top center, a small empty wall shelf on the RIGHT at about 40% height, wooden floor. No bowl, no cups, no food.` | P0 | Hazır | Tezgâh üstü y≈1180, kase x≈175; raf üstü y≈780, x 740-1050 |
| banyo.png | `A bathroom: pastel tiles, a sink with a mirror on the LEFT, a towel hook on the RIGHT, a round window top center. In the center bottom, only the BACK rim and the water surface of a bathtub (an ellipse at about 75% of the image height); the front of the tub is a separate image. No soap, no duck, no foam.` | P1 | Hazır | Küvet suyu x=540, y≈1440; ön yüz ayrı dosya: banyo/kuvet\_on.png |
| bahce.png | `A sunny garden: green grass, blue sky with soft clouds, a small tree on the LEFT with an empty swing, a low white wooden fence, empty grass in the lower 35% of the image. No flower pots, no pinwheel, no butterflies.` | P1 | Hazır | Saksı tabanları y=1655, x=230, 860 ve 1000; rüzgâr gülü x=950, y=1060 |
| atelye.png | `A cozy craft workshop corner: a low wooden table on the LEFT with an empty top, paint jars on a shelf, paper garlands, a corkboard with blank paper.` | P2 | Hazır | Masa üstü solda |
| orman.png | `A friendly bright forest clearing: tall soft trees, mushrooms, a small stream on the RIGHT, leaves on the ground, sunbeams. Not dark, not scary.` | P2 | Hazır | Dere sağda |

Gece için ayrı görsel gerekmez: oyun odaları renk filtresiyle karartır.

## Kozmetikler

Kozmetikler karakterin üzerine ayrı katman olarak giydirilir; bu yüzden her biri **önden görünüşte, tek başına** çizilir ve aynı yerleşim kuralına uyar. Ortak baş B’ye aşağıdaki yerleşim satırı ve içerik eklenir. Açılma yolu GDD’deki ekonomiye göredir: para birimi yok.

**Yerleşim satırları**

- Şapkalar: `Front view, as if worn on a round head. The bottom edge of the hat is horizontal, centered, at 85% of the canvas height.`
- Gözlükler: `Front view, the center of the lenses exactly at the center of the canvas, total width about 80% of the canvas.`
- Boyun: `Front view, the top edge (where it touches the neck) centered at 25% of the canvas height.`

| Dosya | İçerik | Grup | Açılma | Durum |
| --- | --- | --- | --- | --- |
| kasket.png | `A red baseball cap with a small yellow star, brim facing the viewer.` | Şapka | Başta serbest | Hazır |
| papyon.png | `A small blue bow tie with white polka dots.` | Boyun | Başta serbest | Hazır |
| davulcu\_sapkasi.png | `A tall marching-band drummer hat, red and gold, with a small feather.` | Şapka | Ritim oyununu bir kez oynamak | Hazır |
| asci\_sapkasi.png | `A white puffy chef hat.` | Şapka | Mutfakta ilk tarif | Hazır |
| cicek\_taci.png | `A crown made of small pink, yellow and white flowers with green leaves.` | Şapka | Bahçede ilk çiçek | Hazır |
| tac.png | `A small golden crown with three rounded points and colorful gems.` | Şapka | İlk hatıra albümü sayfası | Hazır |
| kurbaga\_sapka.png | `A green knitted beanie shaped like a frog with two big cartoon eyes on top.` | Şapka | Banyoda ördekle oynamak | Hazır |
| kis\_beresi.png | `A cozy striped winter beanie with a big pom-pom, pastel blue and white.` | Şapka | Pıtır’la Hareket’i bir kez tamamlamak | Hazır |
| gozluk\_yuvarlak.png | `Round cartoon glasses with thin brown frames.` | Gözlük | Başta serbest | Hazır |
| gozluk\_yildiz.png | `Star-shaped party glasses, pink frames.` | Gözlük | Sevinç dansı (ortak ritim) | Hazır |
| atki.png | `A short cozy red knitted scarf, ends hanging to the left.` | Boyun | Uykudan uyanma | Hazır |
| can\_tasma.png | `A soft pastel ribbon collar with a small golden bell.` | Boyun | Okşama | Hazır |

On iki kozmetik de gerçek görselleriyle oyunda. Codex sürümleri 512x512 ve yukarıdaki yerleşim kuralına uygunsa aynı adla doğrudan yerine geçer.

## Yiyecek ve mutfak eşyaları

Yiyecek ve mutfak eşyaları hazır. Yoğurt, tabak ve pasta henüz oyunda kullanılmıyor, sonraki içerik için bekliyor. Hepsi Ortak baş B ile üretilir.

| Dosya | İçerik | Öncelik | Durum |
| --- | --- | --- | --- |
| ikonlar/elma.png | `A shiny red apple with a short brown stem and one green leaf.` | P0 | Hazır |
| yiyecek/muz.png | `A single ripe yellow banana, gently curved, plump.` | P0 | Hazır |
| yiyecek/havuc.png | `A bright orange carrot with three green leafy tops.` | P0 | Hazır |
| yiyecek/sut.png | `A small milk carton, white with a blue band, peaked top.` | P0 | Hazır |
| yiyecek/brokoli.png | `A small bright green broccoli floret with a light green stem.` | P0 | Hazır |
| yiyecek/cilek.png | `A plump red strawberry with green leaves on top and tiny yellow seeds.` | P1 | Hazır |
| yiyecek/armut.png | `A pale green pear with a small brown stem and leaf.` | P1 | Hazır |
| yiyecek/yogurt.png | `A small white yogurt cup with a pastel pink lid.` | P1 | Hazır |
| mutfak/kase.png + kase\_arka.png | `A large light-blue mixing bowl seen slightly from above, wide open top.` Sonra iki parçaya bölünür: arka kenar (üst elips) ve ön gövde. | P1 | Hazır |
| mutfak/bardak.png + bardak\_sivi.png | `A tall clear glass with a pink straw, empty, front view.` Sıvı maskesi koddan çizilir (beyaz, oyunda boyanır). | P1 | Hazır |
| mutfak/kasik.png | `A long wooden spoon, vertical, bowl at the top.` | P1 | Hazır |
| mutfak/tabak.png | `A round white plate with a thin pastel blue rim, seen slightly from above.` | P1 | Hazır |
| mutfak/pasta.png | `A small round birthday-style cake with pink frosting and sprinkles, no candles, no text.` | P2 | Hazır |

Kase iki parçalıdır çünkü malzemeler arka kenarın önünde, ön gövdenin arkasında görünmelidir; Codex tek parça verirse bölme işini bir görüntü düzenleyicide ya da birlikte yaparız.

## Banyo ve bahçe eşyaları

Banyo ve bahçe eşyaları gerçek görselleriyle oyunda. Hepsi P1’dir ve boyutu yazılmayanlar Ortak baş B ile üretilir, sonra 256x256’ya küçültülür.

| Dosya | İçerik | Oda | Durum |
| --- | --- | --- | --- |
| banyo/kuvet\_on.png (880x330) | `The front side of a white cartoon bathtub, front view, curved top edge that dips in the middle, two small golden feet. Only the front panel, nothing behind it.` | Banyo | Hazır |
| banyo/sabun.png | `A pastel pink bar of soap with a few bubbles.` | Banyo | Hazır |
| banyo/dus.png | `A round shower head on a short curved pipe, water coming straight down.` | Banyo | Hazır |
| banyo/havlu.png | `A fluffy folded mint-green towel with a stripe.` | Banyo | Hazır |
| banyo/ordek.png | `A classic yellow rubber duck with an orange beak, side view facing left.` | Banyo | Hazır |
| banyo/dis\_fircasi.png | `A small kids' toothbrush, light blue handle, white bristles with a dab of toothpaste.` | Banyo | Hazır |
| bahce/saksi\_dolgu.png + saksi\_cizgi.png | `An empty flower pot, front view, plain white so it can be tinted in game.` Sonra iki katmana ayrılır: beyaz dolgu ve kahverengi kontur. | Bahçe | Hazır |
| bahce/ekili.png, filiz\_1.png, filiz\_2.png, cicek.png (256x320) | `Only the plant, no pot, growing from a small mound of dark soil at the bottom center.` Sırayla: `three seeds on the soil` · `a tiny sprout with two leaves` · `a leafy stem with one closed bud` · `a leafy stem with one big open pink flower` | Bahçe | Hazır |
| bahce/sulama\_kabi.png, tohum.png | `A small light-blue watering can, spout to the right.` · `A small seed packet with a pink flower on it, no text.` | Bahçe | Hazır |
| bahce/kelebek\_1.png, kelebek\_2.png | `A cute butterfly with pastel pink and yellow wings, wings open.` · `The same butterfly, wings almost closed.` | Bahçe | Hazır |
| bahce/ruzgar\_gulu.png + ruzgar\_cubuk.png (32x320) | `Only the four pastel petals of a paper pinwheel, front view, center exactly at the canvas center.` · `A thin vertical wooden stick.` | Bahçe | Hazır |
| efektler/camur.png, damla.png, kopuk\_topak.png, cimen\_sap.png, cimen\_tac.png (128x128) | Çamur lekesi, su damlası, köpük topağı, çimen çiçeğinin sapı ve boyanabilir beyaz tacı; değiştirmek isteğe bağlı | İkisi | Hazır |
| bahce/top.png | `A small bouncy ball with pastel stripes.` | Bahçe | Hazır |

Diş Fırçala oyununun yakın görünümü de gerçek görselleriyle oyunda:

- **dis/agiz.png (1080x1920, dolu):** karakter sayfasını ekle. `Extreme close-up of the attached character's muzzle: pink nose at the top, cream fur, wide open happy mouth filling the middle of the image, pink gums along the top and bottom edges, tongue. NO teeth at all. No text.`
- **dis/dis.png (128x176):** `One simple white cartoon tooth, front view, rounded, root side at the top.` Oyunda boyandığı için düz beyaz olmalı.
- **dis/firca.png (512x512):** `A light-blue toothbrush placed diagonally, bristle head at the TOP LEFT, handle to the bottom right, mint toothpaste on the bristles.`
- **ikonlar/kum\_saati.png:** `A small hourglass with yellow sand and pink caps.`

## Arayüz ikonları ve efekt parçacıkları

Arayüz ikonları yuvarlak krem düğmelerin içine oturur; bu yüzden kendi çerçevesi olmadan, tek nesne olarak çizilir (Ortak baş B). Okuma bilmeyen çocuk anlamalı: her ikon tek bir somut nesne olmalı, soyut sembol olmamalı.

| Dosya | İçerik | Durum |
| --- | --- | --- |
| ikonlar/davul.png | `A small red drum with a cream drumhead and one drumstick.` | Hazır |
| ikonlar/ay.png | `A smiling yellow crescent moon with a tiny star.` | Hazır |
| ikonlar/ok.png | `A big rounded cream arrow pointing right.` | Hazır |
| ikonlar/disli.png | `A simple grey gear.` (ebeveyn düğmesi; bilerek sönük) | Hazır |
| ikonlar/oda\_yatak.png, oda\_mutfak.png, oda\_banyo.png, oda\_bahce.png | `A tiny bed with a pillow` · `A tiny cooking pot` · `A tiny bathtub with bubbles` · `A tiny tree with a flower` | Hazır |
| ikonlar/gardrop.png | `A small cute wardrobe with two doors slightly open showing a hat.` | Hazır |
| ikonlar/album.png | `A small photo album with a heart on the cover.` | Hazır |
| ikonlar/boya.png | `A small paint palette with five pastel paint dots and a brush.` (saksı boyama) | Hazır |
| efektler/\*.png | Kalp, yıldız, Zzz, kırıntı, köpük, bulut, ünlem, nota – koddan çizildi, stile uyuyor; Codex sürümü isteğe bağlı (256x256) | Yer tutucu |

Şu iki kalem de hazır:

- **ikonlar/hareket.png:** `A cheerful simple child figure with both arms raised, exercising.`
- **balon/yuvarlak, kalp, yildiz (256x320):** `A plain white balloon, front view, small knot at the bottom, no string.` Üç şekil: `round`, `heart`, `star`. Her biri `_dolgu` (beyaz, oyunda boyanır) ve `_cizgi` (kontur) olarak iki katmana ayrılır.

## Uygulama ikonu ve mağaza görselleri

Mağaza görselleri yayın aşamasında gerekir (P2) ama uygulama ikonu test cihazında bile göründüğü için erken yapılabilir. Boyutlar Google Play’in bilinen gereksinimleridir; yayın öncesi güncel kurallarla tekrar kontrol edilmeli.

| Dosya | İçerik | Boyut | Durum |
| --- | --- | --- | --- |
| magaza/ikon.png | `App icon: Pitir's happy face close-up (from the attached character sheet), centered on a soft peach background, rounded square, no text.` | 512x512 | Hazır |
| magaza/one\_cikan.png | `Store banner: Pitir drumming happily in the cozy bedroom from the attached images, wide composition, space on the left for a title added later, no text.` | 1024x500 | Hazır |
| magaza/ekran\_\*.png | Oyundan ekran görüntüleri (ritim, mutfak tarifi, okşama, uyku); Codex değil, oyunun kendisinden alınır | 1080x1920 | Gerekli |
| magaza/acilis.png | `Splash screen: Pitir waving on a soft peach background, centered, lots of empty space, no text.` | 1080x1920 | Hazır |

Mağaza metinleri ve görsellerde “eğitici”, “gelişimi destekler” gibi kanıtsız iddia kullanılmaz (GDD kapsam dışı).

## Sesler, müzik ve seslendirme

Müzik `araclar/muzik_uret.py` ile kodla yazıldı, kelimeler ve efektler ElevenLabs ile üretildi. Pıtır’ın kelimesiz tepkileri de ElevenLabs ile üretildi (`ses/pitir/`). Müzik `ses/muzik/`, efektler `ses/efekt/` altına aynı adla OGG olarak konur; her kaynak ve ticari kullanım izni `ses/LISANS.md`’ye yazılır.

## ElevenLabs üretim listesi

58 kelimenin hepsi iki dilde oyunda (Bella sesi, 58 İngilizce + 58 Türkçe). Pıtır'ın 10 kelimesiz tepkisi de oyunda (birer okunuş; ikinci okunuşlar `_2` adıyla eklenebilir). 26 efektin hepsi de oyunda. Ücretli planda üret: ücretsiz planın çıktısı ticari oyunda kullanılamaz.

**1. Kelimeler (Text to Speech)**

Model Multilingual v2, ana dili İngilizce olan sıcak ve sakin bir ses, Stability 0.60, Speed 0.90. Metni bir seferde yapıştır, tek mp3 indir; bölme ve adlandırmayı Claude ya da `araclar/kelime_uret.py bol en kayit.mp3` yapar. `break` etiketi v3 ve v4 modellerinde çalışmaz. Metni iki kez arka arkaya yapıştırırsan her kelimenin iki okunuşu olur ve oyun sırayla kullanır.

```
Apple. <break time="1.5s" /> Pear. <break time="1.5s" /> Strawberry. <break time="1.5s" /> Banana. <break time="1.5s" /> Carrot. <break time="1.5s" /> Milk. <break time="1.5s" /> Broccoli. <break time="1.5s" /> Ball. <break time="1.5s" /> Flower. <break time="1.5s" /> Butterfly. <break time="1.5s" /> Tree. <break time="1.5s" /> Basket. <break time="1.5s" /> Soap. <break time="1.5s" /> Duck. <break time="1.5s" /> Towel. <break time="1.5s" /> Toothbrush. <break time="1.5s" /> Hat. <break time="1.5s" /> Balloon. <break time="1.5s" /> Drum. <break time="1.5s" /> Moon.
```

**Yeni 38 İngilizce kelime** (renkler, şekiller, beden, oda adları, sayılar...). Aynı ses (Bella) ve aynı ayarlarla üret, yoksa eski 20 kelimeyle ton tutmaz. İndirince: `python araclar/kelime_uret.py bol en yeni_en.mp3 --eksik`

```
Red. <break time="1.5s" /> Blue. <break time="1.5s" /> Yellow. <break time="1.5s" /> Green. <break time="1.5s" /> Purple. <break time="1.5s" /> Orange. <break time="1.5s" /> Pink. <break time="1.5s" /> Heart. <break time="1.5s" /> Star. <break time="1.5s" /> Circle. <break time="1.5s" /> Nose. <break time="1.5s" /> Tummy. <break time="1.5s" /> Head. <break time="1.5s" /> Tooth. <break time="1.5s" /> Water. <break time="1.5s" /> Bubble. <break time="1.5s" /> Seed. <break time="1.5s" /> Pot. <break time="1.5s" /> Wind. <break time="1.5s" /> Bowl. <break time="1.5s" /> Spoon. <break time="1.5s" /> Glass. <break time="1.5s" /> Juice. <break time="1.5s" /> Glasses. <break time="1.5s" /> Scarf. <break time="1.5s" /> Bow tie. <break time="1.5s" /> Crown. <break time="1.5s" /> Frog. <break time="1.5s" /> Bell. <break time="1.5s" /> Bedroom. <break time="1.5s" /> Kitchen. <break time="1.5s" /> Bathroom. <break time="1.5s" /> Garden. <break time="1.5s" /> One. <break time="1.5s" /> Two. <break time="1.5s" /> Three. <break time="1.5s" /> Four. <break time="1.5s" /> Five.
```

**Türkçe 58 kelime** (hepsi). Ana dili Türkçe, sıcak ve sakin bir ses; İngilizce sesle aynı kişi gibi duyulması gerekmez ama yaş ve sıcaklık yakın olsun. Model Multilingual v2, Stability 0.60, Speed 0.90. İndirince: `python araclar/kelime_uret.py bol tr kelimeler_tr.mp3`

```
Elma. <break time="1.5s" /> Armut. <break time="1.5s" /> Çilek. <break time="1.5s" /> Muz. <break time="1.5s" /> Havuç. <break time="1.5s" /> Süt. <break time="1.5s" /> Brokoli. <break time="1.5s" /> Top. <break time="1.5s" /> Çiçek. <break time="1.5s" /> Kelebek. <break time="1.5s" /> Ağaç. <break time="1.5s" /> Sepet. <break time="1.5s" /> Sabun. <break time="1.5s" /> Ördek. <break time="1.5s" /> Havlu. <break time="1.5s" /> Diş fırçası. <break time="1.5s" /> Şapka. <break time="1.5s" /> Balon. <break time="1.5s" /> Davul. <break time="1.5s" /> Ay. <break time="1.5s" /> Kırmızı. <break time="1.5s" /> Mavi. <break time="1.5s" /> Sarı. <break time="1.5s" /> Yeşil. <break time="1.5s" /> Mor. <break time="1.5s" /> Turuncu. <break time="1.5s" /> Pembe. <break time="1.5s" /> Kalp. <break time="1.5s" /> Yıldız. <break time="1.5s" /> Daire. <break time="1.5s" /> Burun. <break time="1.5s" /> Göbek. <break time="1.5s" /> Baş. <break time="1.5s" /> Diş. <break time="1.5s" /> Su. <break time="1.5s" /> Köpük. <break time="1.5s" /> Tohum. <break time="1.5s" /> Saksı. <break time="1.5s" /> Rüzgâr. <break time="1.5s" /> Kase. <break time="1.5s" /> Kaşık. <break time="1.5s" /> Bardak. <break time="1.5s" /> Meyve suyu. <break time="1.5s" /> Gözlük. <break time="1.5s" /> Atkı. <break time="1.5s" /> Papyon. <break time="1.5s" /> Taç. <break time="1.5s" /> Kurbağa. <break time="1.5s" /> Çan. <break time="1.5s" /> Yatak odası. <break time="1.5s" /> Mutfak. <break time="1.5s" /> Banyo. <break time="1.5s" /> Bahçe. <break time="1.5s" /> Bir. <break time="1.5s" /> İki. <break time="1.5s" /> Üç. <break time="1.5s" /> Dört. <break time="1.5s" /> Beş.
```

Tek heceli kelimeler ("Su.", "Bir.", "Mor.", "Baş.") bazen yutuk ya da soru tonunda çıkar; `bol` sonrası hepsini bir kez dinle, bozuk olanı tek başına yeniden üretip `isle` ile koy. Kayıt kelime sayısı kadar parçaya bölünemezse araç durur: iki sözcüklü olanlar ("Bow tie", "Meyve suyu", "Diş fırçası", "Yatak odası") ortadan bölünmüşse boşluk ayarını artırmak yerine o kelimeleri ayrı üret.

Oyunda dil seçeneği "Türkçe + İngilizce" iken Pıtır önce Türkçe, sonra İngilizce söyler; Türkçe sesler gelene kadar yalnız İngilizce duyulur. Sayıların (bir–beş) sesi üretilir ama oyunda henüz bir yere bağlı değil (sayarak oynama).

**Atölye ve orman kelimeleri (11 yeni)** — 22.12'de iki dilde üretildi ve oyunda (toplam 69 kelime). Aşağıdaki metin yeniden üretmek gerekirse diye duruyor. Kelimelerle aynı ses (Bella). Tek harfli listelerde işe yarayan yöntem burada da geçerli: v4 modelinde kelimelerin arasına `[short pause]` yaz, tek mp3 indir. Sonra `python araclar/kelime_uret.py bol en yeni_en.mp3 --eksik` ve `python araclar/kelime_uret.py bol tr yeni_tr.mp3 --eksik`. Sesler gelene kadar bu kelimeler sessiz geçer ve "Bul bakalım"da sorulmaz.

```
Workshop. [short pause] Forest. [short pause] Square. [short pause] Triangle. [short pause] Rabbit. [short pause] Squirrel. [short pause] Bird. [short pause] Hedgehog. [short pause] Owl. [short pause] Leaf. [short pause] Mushroom.
```

```
Atölye. [short pause] Orman. [short pause] Kare. [short pause] Üçgen. [short pause] Tavşan. [short pause] Sincap. [short pause] Kuş. [short pause] Kirpi. [short pause] Baykuş. [short pause] Yaprak. [short pause] Mantar.
```

**Plaj kelimeleri (10 yeni)** — 22.12'de iki dilde üretildi ve oyunda (toplam 79 kelime). Aşağıdaki metin yeniden üretmek gerekirse diye duruyor. Yöntem aynı: Bella, v4, kelimelerin arasında `[short pause]`, tek mp3. Sonra `python araclar/kelime_uret.py bol en plaj_en.mp3 --eksik` ve `python araclar/kelime_uret.py bol tr plaj_tr.mp3 --eksik`.

```
Beach. [short pause] Sea. [short pause] Fish. [short pause] Crab. [short pause] Starfish. [short pause] Shell. [short pause] Bucket. [short pause] Sandcastle. [short pause] Seagull. [short pause] Gift.
```

```
Plaj. [short pause] Deniz. [short pause] Balık. [short pause] Yengeç. [short pause] Deniz yıldızı. [short pause] Deniz kabuğu. [short pause] Kova. [short pause] Kum kalesi. [short pause] Martı. [short pause] Hediye.
```

**Duygu, boyut ve bahçe kelimeleri (13 yeni)** — 23.12'de iki dilde üretildi ve oyunda (toplam 92 kelime). Aşağıdaki metin yeniden üretmek gerekirse diye duruyor. Sıra önemlidir: `--eksik` kelimeleri bu sırayla eşler. Yöntem aynı (Bella, v4, `[short pause]`, dil başına tek mp3), sonra `python araclar/kelime_uret.py bol en yeni_en.mp3 --eksik` ve `python araclar/kelime_uret.py bol tr yeni_tr.mp3 --eksik`.

```
Happy. [short pause] Sad. [short pause] Surprised. [short pause] Sleepy. [short pause] Angry. [short pause] Big. [short pause] Small. [short pause] Egg. [short pause] Chick. [short pause] Hen. [short pause] Dandelion. [short pause] Parrot. [short pause] Picture.
```

```
Mutlu. [short pause] Üzgün. [short pause] Şaşkın. [short pause] Uykulu. [short pause] Kızgın. [short pause] Büyük. [short pause] Küçük. [short pause] Yumurta. [short pause] Civciv. [short pause] Tavuk. [short pause] Karahindiba. [short pause] Papağan. [short pause] Resim.
```

**Zıt anlam ve gökyüzü kelimeleri (14 yeni)** — 23.12'de iki dilde üretildi ve oyunda (toplam 106 kelime). Aşağıdaki metin yeniden üretmek gerekirse diye duruyor. Sıra önemlidir. Yöntem aynı (Bella, v4, `[short pause]`, dil başına tek mp3), sonra `python araclar/kelime_uret.py bol en yeni_en.mp3 --eksik` ve `python araclar/kelime_uret.py bol tr yeni_tr.mp3 --eksik`.

```
Hot. [short pause] Cold. [short pause] Full. [short pause] Empty. [short pause] Open. [short pause] Closed. [short pause] Fast. [short pause] Slow. [short pause] Day. [short pause] Night. [short pause] Sun. [short pause] Cloud. [short pause] Rain. [short pause] Snail.
```

```
Sıcak. [short pause] Soğuk. [short pause] Dolu. [short pause] Boş. [short pause] Açık. [short pause] Kapalı. [short pause] Hızlı. [short pause] Yavaş. [short pause] Gündüz. [short pause] Gece. [short pause] Güneş. [short pause] Bulut. [short pause] Yağmur. [short pause] Salyangoz.
```

**Sayı, giyinme ve bakım kelimeleri (10 yeni)** — 23.12'de iki dilde üretildi ve oyunda (toplam 116 kelime); sıra Whisper ile doğrulandı. Aşağıdaki metin yeniden üretmek gerekirse diye duruyor. İngilizcede "tok" ile "dolu" aynı kelimedir (full), o yüzden İngilizce liste bir kısa. Sıra önemlidir. Yöntem aynı (Bella, v4, `[short pause]`, dil başına tek mp3), sonra `python araclar/kelime_uret.py bol en yeni_en.mp3 --eksik` ve `python araclar/kelime_uret.py bol tr yeni_tr.mp3 --eksik`.

```
Six. [short pause] Seven. [short pause] Eight. [short pause] Nine. [short pause] Ten. [short pause] Beanie. [short pause] Snow. [short pause] Hungry. [short pause] Feather.
```

```
Altı. [short pause] Yedi. [short pause] Sekiz. [short pause] Dokuz. [short pause] On. [short pause] Bere. [short pause] Kar. [short pause] Aç. [short pause] Tok. [short pause] Tüy.
```

**Yeniden üretilen Türkçe kelimeler (8)** — 23.12'de yeniden üretildi ve oyunda. Tarama (`araclar/ses_denetle.py`) bu sekiz kaydı tek tek dinleyince Türkçe duymamıştı; yeni kayıt bütün olarak doğru okunuyor, tek tek kliplerde Whisper yine İngilizce yazıma kayıyor (mor → more, taç → touch). Kısa ve İngilizceye benzeyen kelimelerde aracın hükmü güvenilir değil: bu sekizi kulakla dinle. Metin yeniden üretmek gerekirse diye duruyor.

```
Ağaç. [short pause] Mor. [short pause] Kase. [short pause] Atkı. [short pause] Taç. [short pause] Kare. [short pause] Plaj. [short pause] Papağan.
```

**Gün düzeni kelimeleri (3 yeni)** — 23.12'de iki dilde üretildi ve oyunda (toplam 119 kelime); Whisper ile doğrulandı. Yöntem aynı (Bella, v4, `[short pause]`, dil başına tek mp3), sonra `python araclar/kelime_uret.py bol en yeni_en.mp3 --eksik` ve `python araclar/kelime_uret.py bol tr yeni_tr.mp3 --eksik`. Bölünen kayıtları `python araclar/ses_denetle.py` ile dinlet.

```
Morning. [short pause] Noon. [short pause] Evening.
```

```
Sabah. [short pause] Öğle. [short pause] Akşam.
```

**Taşıt kelimeleri (8 yeni)** — 23.12'de iki dilde üretildi ve oyunda (toplam 127 kelime); Whisper ile doğrulandı. Aşağıdaki metin yeniden üretmek gerekirse diye duruyor. Sıra önemlidir. Yöntem aynı (Bella, v4, `[short pause]`, dil başına tek mp3), sonra `python araclar/kelime_uret.py bol en yeni_en.mp3 --eksik` ve `python araclar/kelime_uret.py bol tr yeni_tr.mp3 --eksik`.

```
Road. [short pause] Car. [short pause] Bus. [short pause] Train. [short pause] Plane. [short pause] Ship. [short pause] Stop. [short pause] Go.
```

```
Yol. [short pause] Araba. [short pause] Otobüs. [short pause] Tren. [short pause] Uçak. [short pause] Gemi. [short pause] Dur. [short pause] Geç.
```

**İyi gel kelimeleri (5 yeni)** — 23.12'de iki dilde üretildi ve oyunda (toplam 132 kelime); Whisper ile doğrulandı. Metin yeniden üretmek gerekirse diye duruyor (duygu adlarından üzgün, kızgın, uykulu, soğuk ve "mutlu" zaten var). Sıra önemlidir. Yöntem aynı (Bella, v4, `[short pause]`, dil başına tek mp3), sonra `python araclar/kelime_uret.py bol en yeni_en.mp3 --eksik` ve `python araclar/kelime_uret.py bol tr yeni_tr.mp3 --eksik`.

```
EN: scared [short pause] hug [short pause] light [short pause] breathe [short pause] bed
TR: korkmuş [short pause] sarıl [short pause] ışık [short pause] nefes [short pause] yatak
```

**Öğret ve paylaş kelimeleri (3 yeni)** — 24.12'de iki dilde üretildi ve oyunda (toplam 135 kelime); Whisper ile doğrulandı. Metin yeniden üretmek gerekirse diye duruyor. Sıra önemlidir. Yöntem aynı (Bella, v4, `[short pause]`); iki dil tek mp3'te de gelebilir, ortadan bölünür.

```
EN: yes [short pause] no [short pause] share
TR: evet [short pause] hayır [short pause] paylaş
```

**Eksik ve terazi kelimeleri (2 yeni) — ÜRETİLECEK.** Gelene kadar oyun bu iki kelimede sessiz geçer. Yöntem aynı (Bella, v4, `[short pause]`); iki dil tek mp3'te gelebilir.

```
EN: missing [short pause] equal
TR: eksik [short pause] eşit
```

**Baykuş ötüşü (`vuu.ogg`)** — 24.12'de kodla üretildi (`python araclar/tasit_sesi_uret.py`); kulakla dinlenmedi.

**Taşıt sesleri (5)** — 23.12'de kodla üretildi (`python araclar/tasit_sesi_uret.py`) ve oyunda; kulakla dinlenmedi. Aşağıdaki promptlar ElevenLabs'te daha iyisini üretmek istenirse diye duruyor: aynı dosya adıyla `ses/efekt/` içine konması yeter. Her promptun sonuna `, clean, no background noise, no music, no speech` ekle. Dosya adıyla kaydet (tasit_araba.mp3 ...), sonra `python araclar/kelime_uret.py efekt klasor/`; yeni adlar için `EFEKT_AYAR` tablosuna satır eklenir.

| Dosya | Prompt | Süre |
| --- | --- | --- |
| tasit\_araba | `Cute toy car horn, two short friendly beeps` | 0,8 sn |
| tasit\_otobus | `Friendly cartoon bus horn, one soft low honk` | 0,9 sn |
| tasit\_tren | `Cartoon steam train whistle, choo choo, cheerful` | 1,2 sn |
| tasit\_ucak | `Soft cartoon airplane whoosh passing by` | 1,0 sn |
| tasit\_gemi | `Cartoon ship horn, one short deep toot` | 1,0 sn |

**Hayvan sesleri (Sound Effects, 6 yeni)** — 22.12'de üretildi ve oyunda. Her promptun sonuna `, clean, no background noise, no music, no speech` ekle. Dosya adıyla kaydet, sonra `python araclar/kelime_uret.py efekt klasor/`. Ses yokken hayvana dokununca "pop" çalar.

| Dosya | Prompt | Süre |
| --- | --- | --- |
| hayvan\_kus | `Small songbird chirping twice, cute and bright` | 1 sn |
| hayvan\_baykus | `Friendly owl hooting twice, soft, not scary` | 1.3 sn |
| hayvan\_kurbaga | `Cute frog ribbit, twice` | 1 sn |
| hayvan\_sincap | `Squirrel chattering, short and playful` | 1 sn |
| hayvan\_kirpi | `Tiny hedgehog snuffling and sniffing, cute` | 1 sn |
| hayvan\_tavsan | `Cartoon rabbit sniffing with two soft foot thumps` | 1 sn |

**Harfler (Bul bakalım'ın harf turu)**. Harf **adları** okunur. Kelimelerle aynı ses (Bella) ve aynı ayarlar. Tek mp3 indir, sonra `python araclar/kelime_uret.py harf tr harf_tr.mp3` (İngilizce için `harf en harf_en.mp3`). Sesler gelene kadar harf turu oyunda hiç çıkmaz. Harfler İngilizce öğretilir (Türkçe telefonda da): önce İngilizce 26 harfi üret. Türkçe harfler yalnız ebeveyn dili "Türkçe" seçtiyse kullanılır, sonraya kalabilir.

Durum (22.12): Türkçe 29 ve İngilizce 26 harfin hepsi oyunda. Tek harfli listede `break` etiketi güvenilir çıkmadı (v4 okumadı, v2 harf atladı); işe yarayan yol v4 modelinde harflerin arasına `[short pause]` yazmak oldu: tek kayıt, 26 temiz parça.

İngilizce 26 harf:

```
A. <break time="1.5s" /> B. <break time="1.5s" /> C. <break time="1.5s" /> D. <break time="1.5s" /> E. <break time="1.5s" /> F. <break time="1.5s" /> G. <break time="1.5s" /> H. <break time="1.5s" /> I. <break time="1.5s" /> J. <break time="1.5s" /> K. <break time="1.5s" /> L. <break time="1.5s" /> M. <break time="1.5s" /> N. <break time="1.5s" /> O. <break time="1.5s" /> P. <break time="1.5s" /> Q. <break time="1.5s" /> R. <break time="1.5s" /> S. <break time="1.5s" /> T. <break time="1.5s" /> U. <break time="1.5s" /> V. <break time="1.5s" /> W. <break time="1.5s" /> X. <break time="1.5s" /> Y. <break time="1.5s" /> Z.
```

Türkçe 29 harf:

```
A. <break time="1.5s" /> Be. <break time="1.5s" /> Ce. <break time="1.5s" /> Çe. <break time="1.5s" /> De. <break time="1.5s" /> E. <break time="1.5s" /> Fe. <break time="1.5s" /> Ge. <break time="1.5s" /> Yumuşak ge. <break time="1.5s" /> He. <break time="1.5s" /> I. <break time="1.5s" /> İ. <break time="1.5s" /> Je. <break time="1.5s" /> Ke. <break time="1.5s" /> Le. <break time="1.5s" /> Me. <break time="1.5s" /> Ne. <break time="1.5s" /> O. <break time="1.5s" /> Ö. <break time="1.5s" /> Pe. <break time="1.5s" /> Re. <break time="1.5s" /> Se. <break time="1.5s" /> Şe. <break time="1.5s" /> Te. <break time="1.5s" /> U. <break time="1.5s" /> Ü. <break time="1.5s" /> Ve. <break time="1.5s" /> Ye. <break time="1.5s" /> Ze.
```

Tek sesli harfler ("A.", "I.", "O.") yutuk ya da başka harf gibi çıkabilir; böldükten sonra hepsini dinle. "Yumuşak ge" ortadan bölünürse o harfi ayrı üret.

**2. Efektler (Sound Effects)**

Her promptun sonuna `, clean, no background noise, no music, no speech` ekle. İndirdiğin dosyayı tablodaki adla kaydet (kikirdama.mp3 gibi).

| Dosya | Prompt | Süre | Öncelik |
| --- | --- | --- | --- |
| kikirdama | `Cute tiny cartoon creature giggling, high pitched, warm and joyful` | 1 sn | P0 |
| hapsu | `Tiny cartoon creature sneeze, short inhale then a cute achoo` | 1.3 sn | P0 |
| horlama | `Gentle cartoon snoring of a small sleeping creature, soft and slow` | 3 sn, loop | P0 |
| mirlama | `Soft cozy cat-like purring of a small creature` | 1.6 sn | P0 |
| boing | `Cartoon springy boing, light and playful` | 0.5 sn | P1 |
| pop | `Single soft bubble pop` | 0.5 sn | P1 |
| citir | `Crunchy apple bite and chewing, cartoon, three bites` | 1.6 sn | P1 |
| ding | `Single soft warm bell ding` | 1.4 sn | P1 |
| yildiz | `Magical sparkle chime, gentle and rising` | 1.4 sn | P1 |
| tik | `Very soft wooden button click` | 0.5 sn | P1 |
| isik | `Soft light switch click` | 0.5 sn | P1 |
| kopuk | `Soap bubbles gently popping` | 1.3 sn | P1 |
| vik | `Rubber duck squeak, single, cute` | 0.5 sn | P1 |
| davul\_cocuk | `Single soft low bongo hit` | 0.5 sn | P1 |
| davul\_pitir | `Single soft high bongo hit` | 0.5 sn | P1 |
| su | `Playful water splash in a bathtub` | 0.8 sn | P1 |
| dus | `Gentle shower water running` | 1.1 sn, loop | P1 |
| fircalama | `Kids toothbrush brushing teeth, short rhythmic strokes` | 0.5 sn | P1 |
| sulama | `Small watering can pouring water on soil` | 1 sn | P1 |
| ruzgar | `Light breeze with a soft paper pinwheel whirr` | 1.2 sn | P1 |
| yaprak | `Tree branches shaken, leaves rustling` | 1.2 sn | Yeni |
| meyve\_dus | `Small apple falling softly onto grass, light thud` | 0.5 sn | Yeni |
| kelebek | `Tiny magical butterfly wing flutter` | 1 sn | Yeni |
| karistirma | `Wooden spoon stirring in a bowl` | 1.4 sn | Yeni |
| kurulama | `Soft towel rubbing fur` | 0.9 sn | Yeni |
| adim | `Tiny soft footsteps on a wooden floor, three quick steps` | 0.8 sn | Yeni |

Davul seslerinin başında boşluk olmamalı, yoksa ritim oyunu geç hissedilir; araç bunu kırpar. Müzik üretmek gerekmez: ana tema, ninni ve hareket oyunu müziği özgün beste olarak kodla yazıldı (araclar/muzik\_uret.py), dinlenip onaylanması bekleniyor.

**3. Pıtır'ın kelimesiz tepkileri (Text to Speech)**

Model Eleven v3 ya da v4, kelimelerle aynı ses (Bella), ayar Creative ya da Natural. Her satırı ayrı üret, beğendiğin iki okunuşu `selam.mp3` ve `selam_2.mp3` gibi kaydet. Hepsi aynı sesten çıkmalı, yoksa Pıtır her tepkide başka biri gibi duyulur. Kod hazır: dosyalar `python3 araclar/kelime_uret.py pitir klasor/` ile konunca kendiliğinden çalar.

| Dosya | Metin | En uzun | Nerede çalar |
| --- | --- | --- | --- |
| selam | `[excited] Hiii!` | 0,8 sn | Açılış, uyanma |
| sevinc | `[excited] Yaaay!` | 1,1 sn | Bir iş birlikte bitince, davulda |
| saskin | `[gasps] Ooh!` | 0,7 sn | Şaşırınca |
| merak | `[curious] Hmmm?` | 0,7 sn | Kaseye bakınca, bir şey gösterince |
| lezzet | `[happy] Mmmm!` | 0,8 sn | Yiyip içince |
| ihh | `[playfully grossed out] Bleh!` | 0,9 sn | Brokolide |
| ce | `[giggling] Ta-daaa!` | 0,9 sn | Ce-e oyununda |
| hoop | `[excited] Wheeee!` | 0,9 sn | Küvete atlayınca |
| esneme | `[yawns] Aaahhh...` | 1,3 sn | Uykusu gelince |
| ohh | `[sighs contentedly] Aaahh...` | 0,9 sn | Okşanınca, çiçek koklayınca |

| Dosya | Prompt (Suno, ElevenLabs SFX vb.) | Öncelik | Durum |
| --- | --- | --- | --- |
| muzik\_ana.ogg | `Instrumental children's game background loop, cheerful marimba and glockenspiel melody, soft ukulele chords, light shaker, 100 BPM, C major, gentle and warm, no vocals, seamless loop, 60 seconds` | P1 | Hazır |
| muzik\_ninni.ogg | `Instrumental music box lullaby, slow 66 BPM, F major, soft and dreamy, gentle bell tones, no vocals, seamless loop, 45 seconds` | P1 | Hazır |
| muzik\_oyun.ogg | `Playful pizzicato strings and xylophone loop for a kids' mini game, 124 BPM, G major, no vocals, seamless loop, 30 seconds` | P1 | Hazır |
| kikirdama, hapsu, horlama, mirlama | `cute small cartoon creature giggle, high pitched, short` · `tiny cartoon sneeze, inhale then cute achoo` · `gentle cartoon snoring of a small creature, loopable` · `soft cat-like purring, cozy, 2 seconds` | P0 | Hazır |
| boing, pop, citir, ding, yildiz, tik, kopuk, isik, davul\_cocuk, davul\_pitir | `cartoon springy boing` · `soft bubble pop` · `crunchy apple bite, cartoon` · `single soft bell ding` · `magical sparkle chime, rising` · `soft wooden UI click` · `soap bubbles popping` · `soft light switch` · `soft low bongo hit` · `soft high bongo hit` | P1 | Hazır |
| su, dus, fircalama, kurulama | `water splash in a bathtub, playful` · `gentle shower running, loopable` · `soft towel rubbing` · `kids toothbrush brushing, rhythmic` | P1 (banyo) | Hazır |
| sulama, ruzgar, kelebek, yaprak | `watering can pouring on soil` · `tiny magical flutter` · `leaves rustling softly` · `light breeze with a pinwheel whirr` | P1 (bahçe) | Hazır |
| adim, karistirma | `tiny soft footsteps on wood, 4 steps` · `wooden spoon tapping a bowl` · `stirring batter in a bowl` | P1 | Hazır |
| Pıtır’ın sesi | Anlamsız sevimli sesler seti (“hii!”, “hmm?”, “yaay!”, “ııh”): gerçek bir kişiden kaydedilip tizleştirilir ya da üretilir; kelime içermediği için dil kararlarından bağımsızdır | P1 | Gerekli |

Anlamlı Türkçe seslendirme (oda adları, renkler, ebeveyn dışı ipuçları) D07 kararı verilince eklenir.
