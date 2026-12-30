"""Oda resimlerindeki suyun maskesi: scriptler/su.gdshader bu maskeye göre suyu dalgalandırır.
R = dalgalanan su (kıyıya doğru yumuşar), G = şelale (aşağı akar), B = kıyı köpüğü (gelip gider).
Oda resmi değişirse yeniden çalıştır; ALAN dikdörtgenleri su.gd -> SULAR ile aynı olmalı.
Kullanım: python3 araclar/su_maske_uret.py gorseller
"""
import os
import sys

import cv2
import numpy as np

KOK = sys.argv[1] if len(sys.argv) > 1 else "gorseller"
ALAN = {"orman": (640, 630, 440, 370), "plaj": (0, 650, 1080, 330), "yol": (0, 560, 1080, 240)}


def maske(oda, x, y, w, h):
    im = cv2.imread(os.path.join(KOK, "odalar", oda + ".png"))[y:y + h, x:x + w]
    hsv = cv2.cvtColor(im, cv2.COLOR_BGR2HSV)
    su = cv2.inRange(hsv, (84, 60, 120), (112, 255, 255))
    su = cv2.morphologyEx(su, cv2.MORPH_CLOSE, np.ones((19, 19), np.uint8))     # çizilmiş dalgalar da su
    n, et, ist, _ = cv2.connectedComponentsWithStats(su)
    for i in range(1, n):
        if ist[i, cv2.CC_STAT_AREA] < 6000:
            su[et == i] = 0
    ic = cv2.GaussianBlur(cv2.erode(su, np.ones((13, 13), np.uint8)), (0, 0), 5)
    g = np.zeros_like(su)
    b = np.zeros_like(su)
    if oda == "orman":                          # şelale: 812–965 x 645–765 arasındaki su
        kut = np.zeros_like(su); kut[645 - y:768 - y, 812 - x:965 - x] = 255
        g = cv2.GaussianBlur(cv2.erode(cv2.bitwise_and(su, kut), np.ones((7, 7), np.uint8)), (0, 0), 3)
        ic = cv2.min(ic, 255 - cv2.GaussianBlur(kut, (0, 0), 6))
    if oda == "plaj":                           # kıyı: köpük çizgisinin iki yanı, kayalarla çalı arasında
        serit = np.zeros((h, w), np.float32)
        serit[865 - y:955 - y, 300:700] = 255
        b = cv2.GaussianBlur(serit, (0, 0), 16).astype(np.uint8)
    os.makedirs(os.path.join(KOK, "su"), exist_ok=True)
    cikis = cv2.resize(cv2.merge([b, g, ic]), (w // 2, h // 2), interpolation=cv2.INTER_AREA)
    cv2.imwrite(os.path.join(KOK, "su", oda + ".png"), cikis)
    print(oda, int((ic > 40).sum()), int((g > 40).sum()))


for oda, a in ALAN.items():
    maske(oda, *a)
