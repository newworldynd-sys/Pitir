"""Atölyedeki şekil yerleştirme oyununun şekillerini çizer: gorseller/atolye/<ad>.png (256x256, şeffaf).
Oyunun diğer görselleriyle aynı dil: kalın koyu kahverengi kontur, düz pastel dolgu, küçük beyaz parlama.

  python araclar/sekil_uret.py
"""
import math
import os

from PIL import Image, ImageDraw

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
B = 256
K = 4                       # kenar yumuşatma için büyütme
CIZGI = (79, 28, 5, 255)
KALIN = 11
SEKILLER = {"daire": (240, 96, 92), "kare": (104, 160, 240), "ucgen": (255, 210, 84), "yildiz": (170, 128, 226), "kalp": (255, 140, 180)}


def noktalar(ad):
    m, r = B / 2, B * 0.40
    if ad == "kare":
        return [(m - r * .86, m - r * .86), (m + r * .86, m - r * .86), (m + r * .86, m + r * .86), (m - r * .86, m + r * .86)]
    if ad == "ucgen":
        return [(m, m - r), (m + r, m + r * .78), (m - r, m + r * .78)]
    if ad == "yildiz":
        return [(m + (r if i % 2 == 0 else r * .48) * math.sin(i * math.pi / 5), m + 6 - (r if i % 2 == 0 else r * .48) * math.cos(i * math.pi / 5)) for i in range(10)]
    if ad == "kalp":
        p = []
        for i in range(120):
            t = i / 120 * 2 * math.pi
            x = 16 * math.sin(t) ** 3
            y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
            p.append((m + x * r / 17, m - 6 - y * r / 17))
        return p
    return [(m + r * math.cos(i / 90 * 2 * math.pi), m + r * math.sin(i / 90 * 2 * math.pi)) for i in range(90)]


def ciz(ad, renk):
    im = Image.new("RGBA", (B * K, B * K), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    p = [(x * K, y * K) for x, y in noktalar(ad)]
    d.polygon(p, fill=renk + (255,))
    d.line(p + [p[0], p[1]], fill=CIZGI, width=KALIN * K, joint="curve")
    for x, y in p:                                   # köşeler yuvarlak kapansın
        d.ellipse([x - KALIN * K / 2, y - KALIN * K / 2, x + KALIN * K / 2, y + KALIN * K / 2], fill=CIZGI)
    parlama = {"ucgen": (0.47, 0.36), "yildiz": (0.44, 0.36)}.get(ad, (0.36, 0.33))
    x, y = parlama[0] * B * K, parlama[1] * B * K
    d.ellipse([x - 11 * K, y - 7 * K, x + 11 * K, y + 7 * K], fill=(255, 255, 255, 235))
    return im.resize((B, B), Image.LANCZOS)


if __name__ == "__main__":
    klasor = os.path.join(KOK, "gorseller", "atolye")
    os.makedirs(klasor, exist_ok=True)
    for ad, renk in SEKILLER.items():
        ciz(ad, renk).save(os.path.join(klasor, ad + ".png"))
        print(ad)
