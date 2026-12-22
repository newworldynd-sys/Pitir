"""İkinci görsel paketini (yan pozlar, balonlar, diş, efektler, son ikonlar) oyunun boyut ve katmanlarına çevirir.
Kullanım: python3 paket2_isle.py <paket klasoru> gorseller
"""
import os
import sys

import cv2
import numpy as np
from PIL import Image

G, C = sys.argv[1], sys.argv[2]


def ac(ad):
    return np.array(Image.open(os.path.join(G, ad + ".png")).convert("RGBA"))


def yaz(a, ad):
    yol = os.path.join(C, ad + ".png")
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    Image.fromarray(np.clip(a, 0, 255).round().astype(np.uint8)).save(yol)


def donustur(a, s, dx, dy, wh):
    """Ölçekle ve kaydır; saydam kenarda renk sızdırmaz."""
    p = a.astype(np.float32)
    p[..., :3] *= p[..., 3:] / 255
    if s < 1:                                   # küçültmede kenar tırtığını önle
        p = cv2.GaussianBlur(p, (0, 0), 0.35 / s)
    p = np.clip(cv2.warpAffine(p, np.float32([[s, 0, dx], [0, s, dy]]), wh, flags=cv2.INTER_CUBIC if s > 1 else cv2.INTER_LINEAR), 0, 255)
    p[..., :3] = np.where(p[..., 3:] > 0, p[..., :3] * 255 / np.maximum(p[..., 3:], 1), 0)
    return p


def kutu(a):
    y, x = np.nonzero(a[..., 3] > 20)
    return x.min(), y.min(), x.max() + 1, y.max() + 1


def sigdir(a, hedef, wh):
    """Çizimi hedef kutuya (x0, y0, x1, y1) orantılı sığdırır: yatayda ortalı, altı hizalı."""
    k = kutu(a)
    s = min((hedef[2] - hedef[0]) / (k[2] - k[0]), (hedef[3] - hedef[1]) / (k[3] - k[1]))
    return donustur(a, s, (hedef[0] + hedef[2]) / 2 - s * (k[0] + k[2]) / 2, hedef[3] - s * k[3], wh)


# ------------------------------------------------------------ karakter: aynı baş boyu, taban y=986
KAREKTER = {"yan_bak": 1.155, "yan_yuru_1": 1.155, "yan_yuru_2": 1.155, "uzanma": 1.155,
            "tasima": 1.155, "saklanma": 1.155, "oturma": 1.2}
for ad, s in KAREKTER.items():
    a = ac(ad)
    n, l, st, _ = cv2.connectedComponentsWithStats((a[..., 3] > 0).astype(np.uint8), connectivity=8)
    a[l != 1 + int(np.argmax(st[1:, cv2.CC_STAT_AREA]))] = 0
    if ad in ("tasima", "saklanma", "uzanma"):   # bu üç kare biraz sarı çıkmış: turuncuyu öbür karelere eşitle
        r_, g_, b_ = (a[..., i].astype(np.float32) for i in range(3))
        a[..., 2] = np.clip(b_ + 19 * np.clip((g_ - b_ - 31) / 50, 0, 1) * (r_ > 190), 0, 255).astype(np.uint8)
    m = a[..., 3] > 128
    ys, xs = np.nonzero(m)
    taban = ys.max()
    if ad in ("tasima", "saklanma", "oturma"):   # önden: iki kulağın ortası
        ox = int((xs.min() + xs.max()) / 2)
        t = []
        for d, b in ((m[:400, :ox - 40], 0), (m[:400, ox + 40:], ox + 40)):
            y, x = np.nonzero(d)
            t.append(x[y <= y.min() + 3].mean() + b)
        dx = 510 - s * sum(t) / 2
    else:                                        # yandan: başın ortası
        bas = np.nonzero(m[300:480].any(0))[0]
        dx = 512 - s * (bas.min() + bas.max()) / 2
    yaz(donustur(a, s, dx, 986 - s * taban, (1024, 1024)), "karakter/" + ad)

# ------------------------------------------------------------ balon: boyanan dolgu + kontur
for ad in ("yuvarlak", "kalp", "yildiz"):
    b = sigdir(ac("balon/" + ad), (20, 8, 236, 268), (256, 320))
    koyu = np.clip((235 - b[..., :3].mean(2)) / 170, 0, 1)
    dolgu = b.copy(); dolgu[..., :3] = 255
    cizgi = b.copy(); cizgi[..., :3] = (79, 40, 20); cizgi[..., 3] = b[..., 3] * koyu
    isik = np.zeros((320, 256), np.uint8)
    y0 = kutu(b)[1]
    cv2.ellipse(isik, (88 if ad != "yildiz" else 104, y0 + (62 if ad != "yildiz" else 92)), (13, 25), 28, 0, 360, 190, -1, cv2.LINE_AA)
    yer = isik > 0
    cizgi[yer, :3] = 255
    cizgi[..., 3] = np.maximum(cizgi[..., 3], isik)
    yaz(dolgu, "balon/%s_dolgu" % ad)
    yaz(cizgi, "balon/%s_cizgi" % ad)

# ------------------------------------------------------------ diş: kökü diş etinin içinde kalsın diye taç kısmı
d = ac("dis/dis")
d[:190] = 0
x0, y0, x1, y1 = kutu(d)
d = cv2.resize(d[y0:y1, x0:x1], (120, 112), interpolation=cv2.INTER_AREA)
t = np.zeros((128, 128, 4), np.uint8)
t[4:116, 4:124] = d
yaz(t, "dis/dis")
Image.open(os.path.join(G, "dis/agiz.png")).convert("RGB").save(os.path.join(C, "dis/agiz.png"))

# ------------------------------------------------------------ efektler
yaz(sigdir(ac("efektler/camur"), (4, 4, 124, 124), (128, 128)), "efektler/camur")
yaz(sigdir(ac("efektler/damla"), (14, 4, 114, 124), (128, 128)), "efektler/damla")
k = ac("efektler/kopuk_topak").astype(np.float32)          # köpüğün konturu açık mavi: yığılınca kararmasın
t = np.clip((225 - k[..., :3].mean(2)) / 160, 0, 1)[..., None]
k[..., :3] = k[..., :3].max(2, keepdims=True) * 0 + 255 * (1 - t) + np.float32([176, 205, 232]) * t
yaz(sigdir(k, (4, 6, 124, 122), (128, 128)), "efektler/kopuk_topak")
c = ac("efektler/cimen_cicegi").astype(np.float32)
hsv = cv2.cvtColor(c[..., :3].astype(np.uint8), cv2.COLOR_RGB2HSV)
sari = ((hsv[..., 0] > 15) & (hsv[..., 0] < 32) & (hsv[..., 1] > 120) & (hsv[..., 2] > 180) & (c[..., 3] > 0)).astype(np.uint8)
n, l, st, _ = cv2.connectedComponentsWithStats(sari, connectivity=4)
y, x = np.nonzero(l == 1 + int(np.argmax(st[1:, cv2.CC_STAT_AREA])))
merkez = np.zeros(sari.shape, np.uint8)
cv2.circle(merkez, (int(round(x.mean())), int(round(y.mean()))), int(np.ptp(x) / 2 + 9), 255, -1, cv2.LINE_AA)
# taç: ortası boş, sap başlamadan biter
beyaz = ((c[..., :3].min(2) > 225) & (c[..., 3] > 200)).astype(np.uint8)
tac = cv2.dilate(beyaz, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (25, 25)))
tac = cv2.morphologyEx(tac, cv2.MORPH_CLOSE, np.ones((31, 31), np.uint8)) * 255
ta = c.copy(); ta[..., 3] = np.minimum(c[..., 3], np.minimum(cv2.GaussianBlur(tac, (0, 0), 1), 255 - merkez))
K = kutu(c); s = 120 / (K[3] - K[1])
yer = dict(s=s, dx=64 - s * (K[0] + K[2]) / 2, dy=126 - s * K[3], wh=(128, 128))
yaz(donustur(c, **yer), "efektler/cimen_sap")
yaz(donustur(ta, **yer), "efektler/cimen_tac")

for ad in ("bahce/tohum", "bahce/sepet", "ikonlar/hareket", "ikonlar/kum_saati", "ikonlar/kapat"):
    yaz(sigdir(ac(ad), (14, 14, 242, 242), (256, 256)), ad)
print("ikinci paket işlendi")

# ------------------------------------------------------------ meyve bağı: sepetin ön yüzü (meyveler arada durur) ve yaprak
a = ac("bahce/sepet")
k = kutu(a)
s = min(228 / (k[2] - k[0]), 228 / (k[3] - k[1]))
yer = dict(s=s, dx=128 - s * (k[0] + k[2]) / 2, dy=242 - s * k[3], wh=(256, 256))
yy, xx = np.mgrid[0:512, 0:512].astype(np.float32)
kenar = 192 + 48 * np.sqrt(np.clip(1 - ((xx - 257) / 147) ** 2, 0, 1))
on = a.copy()
on[..., 3] = np.minimum(on[..., 3], cv2.GaussianBlur(((yy > kenar) * 255).astype(np.uint8), (0, 0), 1))
yaz(donustur(on, **yer), "bahce/sepet_on")
y = np.zeros((512, 512, 4), np.uint8)
t = np.linspace(0, np.pi, 40)
ust = np.stack([60 + 392 * t / np.pi, 256 - 120 * np.sin(t)], 1)
alt = np.stack([60 + 392 * t / np.pi, 256 + 120 * np.sin(t)], 1)[::-1]
p = np.concatenate([ust, alt]).astype(np.int32)
cv2.fillPoly(y, [p], (126, 190, 60, 255), cv2.LINE_AA)
cv2.polylines(y, [p], True, (79, 40, 20, 255), 26, cv2.LINE_AA)
cv2.line(y, (110, 256), (390, 256), (92, 150, 44, 255), 14, cv2.LINE_AA)
yaz(donustur(y, 0.125, 0, 0, (64, 64)), "efektler/yaprak")
