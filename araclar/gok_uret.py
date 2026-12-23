"""Odaların gökyüzü katmanlarını üretir: gece ve yağmur.

Oda resimlerinde gökyüzü (pencere camı ya da açık hava) boyanmıştır. Bu araç o bölgeyi resimden kendisi
bulur (mavi + bulut + güneş pikselleri; çerçeve, perde, çalı ve ağaç dışarıda kalır), aynı biçimde kesilmiş
iki katman yazar: gorseller/gok/<oda>_gece.png ve gorseller/gok/<oda>_yagmur.png. Katmanların oda içindeki
yeri ve güneşin yeri scriptler/gok.gd içindeki YER sabitine yazılacak biçimde ekrana basılır.

    python araclar/gok_uret.py            (proje klasöründe; gerekenler: pillow, numpy, scipy)
"""
import random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

# oda: gökyüzünün aranacağı kutu (sol, üst, sağ, alt)
ODALAR = {
    "yatak_odasi": (560, 380, 960, 800),
    "mutfak": (400, 370, 740, 720),
    "banyo": (680, 380, 980, 690),
    "atolye": (540, 360, 940, 810),
    "bahce": (0, 0, 1080, 760),
    "plaj": (0, 0, 1080, 652),
    "yol": (0, 0, 1080, 577),
}


def maske_bul(im: Image.Image, kutu):
    a = np.asarray(im.convert("RGB")).astype(int)[kutu[1]:kutu[3], kutu[0]:kutu[2]]
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    mavi = (b > r + 12) & (b >= g - 6)
    bulut = (r > 232) & (g > 225) & (b > 200)
    gunes = (r > 222) & (g > 180) & (b < 160) & (g < r + 5) & (g > r - 70)
    aday = mavi | bulut | gunes
    pay = 12                                             # kenardaki pikseller biçim işlemlerinde yenmesin
    mavi, aday, g, r, b = [np.pad(d, pay, mode="edge") for d in (mavi, aday, g, r, b)]
    etiket, n = ndimage.label(aday)
    maske = np.zeros_like(aday)
    for i in range(1, n + 1):
        parca = etiket == i
        if (parca & mavi).sum() >= 400:                  # yalnız maviye değen parçalar gökyüzüdür
            maske |= parca
    maske = ndimage.binary_closing(maske, iterations=4)  # güneşin ve bulutların yumuşak kenarları
    maske = ndimage.binary_fill_holes(maske)
    yesil = (g > r + 14) & (g > b + 14)
    maske &= ~ndimage.binary_dilation(yesil, iterations=2)
    maske = ndimage.binary_opening(maske, iterations=2)
    etiket, n = ndimage.label(maske)
    for i in range(1, n + 1):                            # kırıntıları at
        if (etiket == i).sum() < 300:
            maske[etiket == i] = False
    gunes_p = np.pad(gunes, pay, mode="edge") & ndimage.binary_dilation(maske, iterations=6)
    ahsap = (r > b + 60) & (g < 185)                     # güneşin ve ışınlarının soluk kenar çizgisi de örtülsün
    maske |= ndimage.binary_dilation(gunes_p, iterations=9) & ~ahsap & (r + g + b > 420)
    maske = ndimage.binary_dilation(maske, iterations=1)[pay:-pay, pay:-pay]
    gy, gx = np.nonzero(gunes & maske)
    gunes_yeri = (int(gx.mean()), int(gy.mean())) if len(gx) > 200 else (maske.shape[1] * 3 // 4, maske.shape[0] // 4)
    return maske, gunes_yeri


def gecis(boyut, ust, alt):
    w, h = boyut
    t = np.linspace(0, 1, h)[:, None, None]
    d = (np.array(ust)[None, None, :] * (1 - t) + np.array(alt)[None, None, :] * t).astype(np.uint8)
    return Image.fromarray(np.repeat(d, w, axis=1), "RGB")


def bulut_ciz(c: ImageDraw.ImageDraw, x, y, s, renk, cizgi):
    toplar = [(-0.9, 0.15, 0.55), (-0.35, -0.2, 0.7), (0.35, -0.1, 0.62), (0.9, 0.18, 0.5)]
    for kalin, r in ((6, cizgi), (0, renk)):
        for dx, dy, k in toplar:
            yr = k * s + kalin
            c.ellipse([x + dx * s - yr, y + dy * s - yr, x + dx * s + yr, y + dy * s + yr], fill=r)
        c.rounded_rectangle([x - 1.3 * s - kalin, y + 0.1 * s - kalin, x + 1.3 * s + kalin, y + 0.68 * s + kalin],
                            radius=0.28 * s, fill=r)


def gece(boyut, gunes_yeri, tohum):
    rnd = random.Random(tohum)
    w, h = boyut
    im = gecis(boyut, (24, 30, 82), (64, 74, 138))
    c = ImageDraw.Draw(im)
    ay_r = max(28, min(w, h) // 7)
    ax, ay = gunes_yeri
    for i in range(max(10, w * h // 9000)):
        x, y = rnd.randrange(w), rnd.randrange(int(h * 0.9))
        if (x - ax) ** 2 + (y - ay) ** 2 < (ay_r * 1.8) ** 2:
            continue
        s = rnd.choice([2, 3, 3, 4, 6])
        renk = (255, 246, 196)
        if s >= 4:                                       # dört köşeli yıldız
            c.polygon([(x, y - s * 2), (x + s * 0.6, y - s * 0.6), (x + s * 2, y), (x + s * 0.6, y + s * 0.6),
                       (x, y + s * 2), (x - s * 0.6, y + s * 0.6), (x - s * 2, y), (x - s * 0.6, y - s * 0.6)], fill=renk)
        else:
            c.ellipse([x - s, y - s, x + s, y + s], fill=renk)
    c.ellipse([ax - ay_r - 5, ay - ay_r - 5, ax + ay_r + 5, ay + ay_r + 5], fill=(92, 74, 60))
    c.ellipse([ax - ay_r, ay - ay_r, ax + ay_r, ay + ay_r], fill=(255, 226, 120))
    for dx, dy, k in ((-0.3, -0.25, 0.2), (0.3, 0.2, 0.26), (-0.15, 0.42, 0.13)):     # ayın benekleri
        c.ellipse([ax + dx * ay_r - k * ay_r, ay + dy * ay_r - k * ay_r, ax + dx * ay_r + k * ay_r, ay + dy * ay_r + k * ay_r],
                  fill=(244, 204, 96))
    return im


def yagmur(boyut, tohum, damla: bool):
    rnd = random.Random(tohum)
    w, h = boyut
    im = gecis(boyut, (150, 168, 192), (196, 208, 222))
    c = ImageDraw.Draw(im)
    if damla:                                            # pencerede damlalar resmin içindedir
        for i in range(w * h // 2600):
            x, y = rnd.randrange(w), rnd.randrange(h)
            c.line([x, y, x - 5, y + 22], fill=(110, 140, 190), width=4)
    s = max(34, w // 9)
    adet = max(2, w // (s * 3))
    for i in range(adet + 1):
        x = (i + 0.5) * w / (adet + 0.4) + rnd.randint(-s // 3, s // 3)
        bulut_ciz(c, x, s * (0.75 + 0.35 * (i % 2)) + (0 if damla else s * 0.5), s, (226, 230, 238), (96, 104, 124))
    return im


def main():
    print("const YER := {")
    for oda, kutu in ODALAR.items():
        im = Image.open(f"gorseller/odalar/{oda}.png")
        maske, gunes_yeri = maske_bul(im, kutu)
        ys, xs = np.nonzero(maske)
        x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
        maske = maske[y0:y1, x0:x1]
        boyut = (int(x1 - x0), int(y1 - y0))
        alfa = Image.fromarray((maske * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.8))
        g = (gunes_yeri[0] - int(x0), gunes_yeri[1] - int(y0))
        acik = oda in ("bahce", "plaj", "yol")
        for ad, resim in (("gece", gece(boyut, g, oda)), ("yagmur", yagmur(boyut, oda, not acik))):
            resim = resim.convert("RGBA")
            resim.putalpha(alfa)
            resim.save(f"gorseller/gok/{oda}_{ad}.png")
        print(f'\t"{oda}": [Vector2({kutu[0] + x0}, {kutu[1] + y0}), Vector2({boyut[0]}, {boyut[1]}), '
              f'Vector2({kutu[0] + gunes_yeri[0]}, {kutu[1] + gunes_yeri[1]})],')
    print("}")
    # "Düşün" ve albüm için kare resimler: gündüz (bahçenin boyalı göğünden), gece, yağmur
    kose = Image.new("L", (360, 360), 0)
    ImageDraw.Draw(kose).rounded_rectangle([0, 0, 359, 359], radius=70, fill=255)
    kareler = {
        "gunduz": Image.open("gorseller/odalar/bahce.png").convert("RGB").crop((700, 140, 1060, 500)),
        "gece": gece((360, 360), (220, 150), "kare"),
        "yagmur": yagmur((360, 360), "kare", True),
    }
    for ad, resim in kareler.items():
        resim = resim.convert("RGBA")
        resim.putalpha(kose)
        ImageDraw.Draw(resim).rounded_rectangle([3, 3, 356, 356], radius=68, outline=(92, 74, 60), width=7)
        resim.save(f"gorseller/zit/{ad}.png")


if __name__ == "__main__":
    main()
