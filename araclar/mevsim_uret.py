"""Bahçenin mevsim resimlerini üretir: kış, sonbahar, ilkbahar (yaz = özgün resim).

gorseller/odalar/bahce.png yeniden boyanır; çizgiler, yerleşim ve gökyüzü pikseli pikseline aynı kalır, bu yüzden
oyundaki nesnelerin yerleri ve gök katmanları (gok_uret.py) değişmez.
- kış: yeşiller kar beyazına döner (çimen, ağaç, çalılar).
- sonbahar: ağacın ve çalıların yaprakları sarı-turuncu olur, çimen biraz sararır, yere yapraklar düşer.
- ilkbahar: ağaç ve çalılar pembe-beyaz çiçek açar, yeşiller tazelenir.

    python araclar/mevsim_uret.py            (proje klasöründe; gerekenler: pillow, numpy, scipy)
"""
import random
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

KAYNAK = "gorseller/odalar/bahce.png"
ZEMIN_Y = 1140            # bunun altı ahşap zemin ve halı: dokunulmaz
CIM_Y = 860               # bunun altı çimen, üstü ağaç ve çalılar


def yukle():
    im = Image.open(KAYNAK).convert("RGB")
    hsv = np.asarray(im.convert("HSV")).astype(float)
    h, s, v = hsv[..., 0], hsv[..., 1], hsv[..., 2]
    yesil = (h > 38) & (h < 118) & (s > 45)
    yesil[ZEMIN_Y:, :] = False
    return im, hsv, yesil


def kaydet(hsv, ad):
    im = Image.fromarray(np.clip(hsv, 0, 255).astype(np.uint8), "HSV").convert("RGB")
    im.save("gorseller/odalar/bahce_%s.png" % ad)
    return im


def gurultu(boyut, olcek, tohum):
    rnd = np.random.default_rng(tohum)
    kucuk = rnd.random((boyut[0] // olcek + 2, boyut[1] // olcek + 2))
    return ndimage.zoom(kucuk, olcek, order=1)[:boyut[0], :boyut[1]]


def kis():
    im, hsv, yesil = yukle()
    h, s, v = hsv[..., 0].copy(), hsv[..., 1].copy(), hsv[..., 2].copy()
    h[yesil] = 150.0                                   # hafif mavi gölge
    s[yesil] = s[yesil] * 0.11
    v[yesil] = 255.0 - (255.0 - v[yesil]) * 0.42       # koyu çizgiler gri-mavi kalır, dolgular beyazlar
    kaydet(np.stack([h, s, v], axis=-1), "kis")


def sonbahar():
    im, hsv, yesil = yukle()
    h, s, v = hsv[..., 0].copy(), hsv[..., 1].copy(), hsv[..., 2].copy()
    ust = yesil.copy()
    ust[CIM_Y:, :] = False
    alt = yesil & ~ust
    g = gurultu(h.shape, 90, 7)
    h[ust] = 14.0 + g[ust] * 20.0                      # turuncudan sarıya öbekler
    s[ust] = s[ust] * 0.92
    v[ust] = np.minimum(255.0, v[ust] * 1.22 + 12.0)   # kahverengiye kaçmasın: açık, sıcak tonlar
    h[alt] = h[alt] - 6.0                              # çimen biraz sararır
    out = kaydet(np.stack([h, s, v], axis=-1), "sonbahar")
    c = ImageDraw.Draw(out)                            # çimende dökülmüş yapraklar
    rnd = random.Random(3)
    for i in range(26):
        x, y = rnd.randrange(30, 1050), rnd.randrange(900, 1120)
        if not alt[y, x]:
            continue
        r = rnd.randint(9, 14)
        renk = rnd.choice([(244, 170, 60), (232, 120, 52), (250, 205, 90)])
        c.ellipse([x - r - 3, y - r * 0.55 - 3, x + r + 3, y + r * 0.55 + 3], fill=(120, 70, 30))
        c.ellipse([x - r, y - r * 0.55, x + r, y + r * 0.55], fill=renk)
    out.save("gorseller/odalar/bahce_sonbahar.png")


def ilkbahar():
    im, hsv, yesil = yukle()
    h, s, v = hsv[..., 0].copy(), hsv[..., 1].copy(), hsv[..., 2].copy()
    s[yesil] = np.minimum(255.0, s[yesil] * 1.06)
    v[yesil] = np.minimum(255.0, v[yesil] * 1.04)
    out = kaydet(np.stack([h, s, v], axis=-1), "ilkbahar")
    c = ImageDraw.Draw(out)
    acik = yesil & (v > 170)
    acik[CIM_Y:, :] = False
    acik = ndimage.binary_erosion(acik, iterations=16)  # çizgilerden ve kenarlardan uzak yerler
    ys, xs = np.nonzero(acik)
    rnd = random.Random(5)
    konan = []
    for i in rnd.sample(range(len(xs)), min(len(xs), 4000)):
        x, y = int(xs[i]), int(ys[i])
        if all((x - a) ** 2 + (y - b) ** 2 > 62 ** 2 for a, b in konan):
            konan.append((x, y))
        if len(konan) >= 46:
            break
    for x, y in konan:                                 # beş yapraklı küçük çiçekler
        r = rnd.randint(9, 12)
        renk = rnd.choice([(255, 190, 210), (255, 244, 236), (255, 168, 196)])
        for k in range(5):
            a = k * 2 * np.pi / 5 - np.pi / 2
            px, py = x + np.cos(a) * r, y + np.sin(a) * r
            c.ellipse([px - r - 2, py - r - 2, px + r + 2, py + r + 2], fill=(150, 90, 80))
        for k in range(5):
            a = k * 2 * np.pi / 5 - np.pi / 2
            px, py = x + np.cos(a) * r, y + np.sin(a) * r
            c.ellipse([px - r, py - r, px + r, py + r], fill=renk)
        c.ellipse([x - r * 0.6, y - r * 0.6, x + r * 0.6, y + r * 0.6], fill=(255, 214, 90))
    out.save("gorseller/odalar/bahce_ilkbahar.png")


if __name__ == "__main__":
    kis()
    sonbahar()
    ilkbahar()
    print("bahce_kis.png, bahce_sonbahar.png, bahce_ilkbahar.png yazıldı")
