"""Üretilen görsel paketini oyunun boyut, hiza ve katmanlarına çevirir.
Kullanım: python3 paket_isle.py <paketin gorseller klasoru> gorseller
Ham paket saklandığı sürece tekrar çalıştırılabilir; yeni bir kare gelince OLCEK/HIZA tablosuna bak.
"""
import os
import sys

import cv2
import numpy as np
from PIL import Image

G, C = sys.argv[1], sys.argv[2]


def ac(ad):
    return Image.open(os.path.join(G, ad + ".png")).convert("RGBA")


def yaz(im, ad):
    yol = os.path.join(C, ad + ".png")
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    if isinstance(im, np.ndarray):
        im = Image.fromarray(im.astype(np.uint8))
    im.save(yol)


def boyutla(im, wh):
    """Saydam kenarlarda renk sızmadan küçültür/büyütür."""
    a = np.array(im).astype(np.float32)
    a[..., :3] *= a[..., 3:] / 255
    y = cv2.INTER_AREA if wh[0] < im.width else cv2.INTER_CUBIC
    a = np.clip(cv2.resize(a, wh, interpolation=y), 0, 255)
    a[..., :3] = np.where(a[..., 3:] > 0, a[..., :3] * 255 / np.maximum(a[..., 3:], 1), 0)
    return Image.fromarray(np.clip(a, 0, 255).round().astype(np.uint8))


def temizle(a, en_az=300):
    n, l, st, _ = cv2.connectedComponentsWithStats((a[..., 3] > 0).astype(np.uint8), connectivity=8)
    tut = np.zeros(n, bool)
    tut[1:] = st[1:, cv2.CC_STAT_AREA] > en_az
    a[~tut[l]] = 0
    return a


# ------------------------------------------------------------ karakter: aynı baş boyu, aynı taban (y=986)
OLCEK = {"esneme": 1.06, "uykulu": 1.016, "sasirma": 1.18}     # kulağı düşük/dik pozlarda yükseklik yanıltır
KULAKTAN = {"sevinc", "yurume_1", "yurume_2"}                  # ayak yerine kulak ortasına hizalanır
for f in sorted(os.listdir(os.path.join(G, "karakter"))):
    ad = f[:-4]
    a = temizle(np.array(ac("karakter/" + ad)))
    m = a[..., 3] > 128
    ys, xs = np.nonzero(m)
    taban, ox = ys.max(), (xs.min() + xs.max()) / 2
    s = OLCEK.get(ad, 1.155)
    if ad in KULAKTAN:
        ust = m[:400]
        t = []
        for d, b in ((ust[:, :int(ox) - 40], 0), (ust[:, int(ox) + 40:], int(ox) + 40)):
            y, x = np.nonzero(d)
            t.append(x[y <= y.min() + 3].mean() + b)
        dx = 510 - s * sum(t) / 2
    else:
        dx = 349 - s * np.nonzero(m[taban - 45:taban + 1].any(0))[0].min()
    p = a.astype(np.float32)
    p[..., :3] *= p[..., 3:] / 255
    p = np.clip(cv2.warpAffine(p, np.float32([[s, 0, dx], [0, s, 986 - s * taban]]), (1024, 1024), flags=cv2.INTER_CUBIC), 0, 255)
    p[..., :3] = np.where(p[..., 3:] > 0, p[..., :3] * 255 / np.maximum(p[..., 3:], 1), 0)
    yaz(np.clip(p, 0, 255).round(), "karakter/" + ad)

# içme pozundaki içecek: oyunda karışımın rengine boyanacak beyaz katman
a = np.array(Image.open(os.path.join(C, "karakter/icme.png"))).astype(int)
r, g, b = a[..., 0], a[..., 1], a[..., 2]
sari = (r > 215) & (g > 165) & (g < 225) & (b < 150) & (b > 60) & (r - b > 90) & (g - b > 45)
sari[:600] = False
sari[:, :380] = False; sari[:, 640:] = False
n, l, st, _ = cv2.connectedComponentsWithStats(sari.astype(np.uint8), connectivity=4)
k = 1 + int(np.argmax(st[1:, cv2.CC_STAT_AREA]))
mk = cv2.dilate((l == k).astype(np.uint8) * 255, np.ones((5, 5), np.uint8))
mk = cv2.GaussianBlur(mk, (0, 0), 1)
print("içecek alanı", st[k])
yaz(np.dstack([np.full(mk.shape, 255)] * 3 + [mk]), "karakter/icme_sivi")

# ------------------------------------------------------------ odalar
for ad in ("mutfak", "banyo", "bahce", "atelye", "orman"):
    ac("odalar/" + ad).convert("RGB").save(os.path.join(C, "odalar", ad + ".png"))
# küvetin ön yüzü: arka planla aynı yere konur, Pıtır arada durur
b = np.array(ac("odalar/banyo"))
x = np.arange(1080)
ust = 936 + 30 * np.sqrt(np.clip(1 - ((x - 754) / 274.0) ** 2, 0, 1))
yy = np.arange(1920)[:, None]
mk = ((yy > ust[None]) & (yy < 1172)).astype(np.uint8) * 255
gov = np.zeros((1920, 1080), np.uint8)
cv2.fillPoly(gov, [np.array([[440, 930], [1068, 930], [1062, 975], [1034, 1080], [1000, 1140], [960, 1172], [540, 1172], [500, 1140], [468, 1080], [448, 975]])], 255)
b[..., 3] = cv2.GaussianBlur(cv2.min(mk, gov), (0, 0), 0.8)
yaz(b[900:1200, 420:1080], "banyo/kuvet_on")               # sol üst köşesi oda pikseli (420, 900)

# ------------------------------------------------------------ mutfak eşyaları
o = 300 / 432
for ad in ("kase", "kase_arka"):
    yaz(boyutla(ac("mutfak/" + ad).crop((40, 90, 472, 422)), (300, round(332 * o))), "mutfak/" + ad)
yaz(boyutla(ac("mutfak/kasik").crop((176, 40, 336, 472)), (80, 216)), "mutfak/kasik")
bar = np.array(ac("mutfak/bardak")).astype(np.float32)
r, g, bb = bar[..., 0], bar[..., 1], bar[..., 2]
cam = (bb > 190) & (bb - r > 25) & (g - r > 5)                # mavi cam yüzeyi saydamlaşsın, içecek görünsün
cam = cv2.GaussianBlur(cam.astype(np.float32), (0, 0), 1.0)
bar[..., 3] *= 1 - 0.78 * cam
yaz(boyutla(Image.fromarray(bar.astype(np.uint8)).crop((56, 20, 456, 480)), (256, 294)), "mutfak/bardak")
yaz(boyutla(ac("mutfak/bardak_sivi").crop((56, 20, 456, 480)), (256, 294)), "mutfak/bardak_sivi")
for ad in ("tabak", "pasta"):
    yaz(boyutla(ac("mutfak/" + ad), (256, 256)), "mutfak/" + ad)

# ------------------------------------------------------------ bahçe: saksı ve bitki ayrı katman
S = (110, 270 - 24, 402, 484)                                 # saksı kesiti
sk = np.array(ac("bahce/saksi_boyali")).astype(np.float32)
toprak = (sk[..., 0] < 175) & (sk[..., 0] - sk[..., 2] > 12)
tm = np.zeros(toprak.shape, np.uint8)
cv2.ellipse(tm, (256, 302), (109, 24), 0, 0, 360, 255, -1)     # yalnız ağzın içi
tm = cv2.GaussianBlur(cv2.min(tm, (toprak * 255).astype(np.uint8)), (0, 0), 0.8)
dolgu = sk.copy()
gri = dolgu[..., :3].max(2) / 250.0
for i in range(3):
    dolgu[..., i] = np.where(gri > 0.55, 255 * np.clip(gri, 0, 1), dolgu[..., i])
yaz(boyutla(Image.fromarray(dolgu.clip(0, 255).astype(np.uint8)).crop(S), (256, round((S[3] - S[1]) * 256 / 292))), "bahce/saksi_dolgu")
cz = sk.copy(); cz[..., 3] = np.minimum(cz[..., 3], tm)
yaz(boyutla(Image.fromarray(cz.astype(np.uint8)).crop(S), (256, round((S[3] - S[1]) * 256 / 292))), "bahce/saksi_cizgi")
for ad in ("filiz_1", "filiz_2", "cicek"):
    p = np.array(ac("bahce/" + ad)).astype(int)
    bos = np.array(ac("bahce/saksi_bos")).astype(int)
    fark = np.abs(p[..., :3] - bos[..., :3]).max(2)
    m = (p[..., 3] > 40) & ((bos[..., 3] < 40) | (fark > 38))
    m[322:] = False                                           # toprağın altı saksıya ait
    m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8))
    n, l, st, _ = cv2.connectedComponentsWithStats(m, connectivity=8)
    m = (l == 1 + int(np.argmax(st[1:, cv2.CC_STAT_AREA]))).astype(np.uint8) * 255
    p[..., 3] = np.minimum(p[..., 3], cv2.GaussianBlur(m, (0, 0), 0.7))
    yaz(boyutla(Image.fromarray(p.astype(np.uint8)).crop((110, 120, 402, 340)), (256, round(220 * 256 / 292))), "bahce/" + ad)
t = np.zeros((193, 256, 4), np.uint8)
for x in (100, 128, 156):
    cv2.ellipse(t, (x, 160 + (x == 128) * 6), (9, 6), 0, 0, 360, (79, 27, 4, 255), -1, cv2.LINE_AA)
    cv2.ellipse(t, (x, 160 + (x == 128) * 6), (6, 4), 0, 0, 360, (250, 226, 170, 255), -1, cv2.LINE_AA)
yaz(t, "bahce/ekili")
# rüzgâr gülü: sapı sil, göbeği ortala
g = np.array(ac("bahce/ruzgar_gulu"))
hsv = g.astype(int)
gx, gy = 90 + 162, 40 + 162
sap = np.zeros(g.shape[:2], np.uint8)
sap[gy + 62:, gx - 17:gx + 19] = 1
yesil_mavi = (hsv[..., 1] > hsv[..., 0] + 12) | (hsv[..., 2] > hsv[..., 0] + 12)
g[(sap == 1) & ~cv2.dilate(yesil_mavi.astype(np.uint8), np.ones((9, 9), np.uint8)).astype(bool)] = 0
g[gy + 150:, :gx + 60] = 0
R = 222
gen = np.zeros((2 * R, 2 * R, 4), np.uint8)
y0, x0 = max(0, gy - R), max(0, gx - R)
par = temizle(g)[y0:gy + R, x0:gx + R]
gen[R - (gy - y0):R - (gy - y0) + par.shape[0], R - (gx - x0):R - (gx - x0) + par.shape[1]] = par
yaz(boyutla(Image.fromarray(gen), (256, 256)), "bahce/ruzgar_gulu")
for ad in ("kelebek_1", "kelebek_2", "sulama_kabi", "top"):
    yaz(boyutla(ac("bahce/" + ad), (256, 256)), "bahce/" + ad)

# ------------------------------------------------------------ banyo, yiyecek, ikon, kozmetik
for ad in ("sabun", "dus", "havlu", "ordek", "dis_fircasi"):
    yaz(boyutla(ac("banyo/" + ad), (256, 256)), "banyo/" + ad)
yaz(ac("banyo/dis_fircasi").transpose(Image.FLIP_LEFT_RIGHT), "dis/firca")      # baş sol üstte
for k in ("yiyecek", "ikonlar"):
    for f in os.listdir(os.path.join(G, k)):
        yaz(boyutla(ac(k + "/" + f[:-4]), (256, 256)), k + "/" + f[:-4])
for f in os.listdir(os.path.join(G, "kozmetik")):
    yaz(ac("kozmetik/" + f[:-4]), "kozmetik/" + f[:-4])
print("paket işlendi")
