"""Karakter karelerini hizalar: ayaklar aynı tabana, aynı yatay merkeze; 1024x1024 şeffaf PNG.
Kullanım:  python3 hizala.py <girdi.png> [<girdi2.png> ...] --cikis <klasor>
Kaynak kare boyutu farketmez; karakterin ayak tabanı ve ayak merkezi referans alınır.
"""
import argparse
import os

import cv2
import numpy as np
from PIL import Image

HEDEF = 1024
TABAN_Y = 985      # ayak tabanı (1024'lük karede)
MERKEZ_X = 504     # ayakların yatay merkezi


def hizala(yol):
    im = np.array(Image.open(yol).convert("RGBA"))
    a = im[:, :, 3]
    if a.min() == 255:
        raise SystemExit(f"{yol}: şeffaf arka plan yok, önce arka planı kaldırın.")
    # küçük kopuk lekeleri temizle (efekt çizgileri kalsın)
    n, lab, st, _ = cv2.connectedComponentsWithStats((a > 0).astype(np.uint8), 8)
    tut = np.zeros(n, bool)
    tut[1:] = st[1:, cv2.CC_STAT_AREA] > 300
    im[~tut[lab]] = 0
    # ölçeği kaynak kareye göre 1024'e getir
    olcek = HEDEF / im.shape[0]
    im = cv2.resize(im, (round(im.shape[1] * olcek), HEDEF), interpolation=cv2.INTER_AREA)
    m = im[:, :, 3] > 128
    ys, _ = np.nonzero(m)
    taban = ys.max()
    ayak = np.nonzero(m[taban - 50: taban + 1].any(0))[0]
    cx = (ayak.min() + ayak.max()) / 2
    M = np.float32([[1, 0, MERKEZ_X - cx], [0, 1, TABAN_Y - taban]])
    return cv2.warpAffine(im, M, (HEDEF, HEDEF), flags=cv2.INTER_LINEAR, borderValue=(0, 0, 0, 0))


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("girdiler", nargs="+")
    ap.add_argument("--cikis", default="hizali")
    args = ap.parse_args()
    os.makedirs(args.cikis, exist_ok=True)
    for g in args.girdiler:
        hedef = os.path.join(args.cikis, os.path.basename(g))
        Image.fromarray(hizala(g)).save(hedef)
        print("hizalandı:", hedef)
