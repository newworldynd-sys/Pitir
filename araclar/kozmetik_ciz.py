"""Kozmetik, balon ve yeni ikonların yer tutucuları (cairocffi).
Kozmetik yerleşim kuralı (512x512 tuval; Codex görselleri de buna uyar):
  şapka: alt kenar ortada, yüksekliğin %85'inde · gözlük: cam ortası tuval ortasında, genişlik ~%80
  boyun: üst kenar ortada, yüksekliğin %25'inde
Kullanım: python3 kozmetik_ciz.py gorseller      (gerçek görsellerin üstüne yazar!)
"""
import math
import os
import sys

import cairocffi as cairo

KOK = sys.argv[1] if len(sys.argv) > 1 else "gorseller"
K = (79 / 255, 27 / 255, 4 / 255)
P2 = 2 * math.pi


def rgb(h):
    return tuple(int(h[i:i + 2], 16) / 255 for i in (1, 3, 5))


def yeni(w=512, h=512):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_ROUND)
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    return s, c


def kaydet(s, yol):
    yol = os.path.join(KOK, yol + ".png")
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    s.write_to_png(yol)


def boya(c, r, kal=12):
    c.set_source_rgb(*rgb(r)); c.fill_preserve()
    c.set_source_rgb(*K); c.set_line_width(kal); c.stroke()


def cizgi(c, r, kal, dis=12):
    c.set_source_rgb(*K); c.set_line_width(kal + 2 * dis); c.stroke_preserve()
    c.set_source_rgb(*rgb(r)); c.set_line_width(kal); c.stroke()


def daire(c, x, y, r):
    c.new_sub_path(); c.arc(x, y, r, 0, P2)


def elips(c, x, y, a, b):
    c.save(); c.translate(x, y); c.scale(a, b); c.new_sub_path(); c.arc(0, 0, 1, 0, P2); c.restore()


def kutu(c, x, y, w, h, r):
    c.new_sub_path()
    c.arc(x + w - r, y + r, r, -math.pi / 2, 0); c.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    c.arc(x + r, y + h - r, r, math.pi / 2, math.pi); c.arc(x + r, y + r, r, math.pi, 1.5 * math.pi)
    c.close_path()


def yildiz(c, x, y, r, ic=0.5, don=0):
    for i in range(10):
        q = r if i % 2 == 0 else r * ic
        a = -math.pi / 2 + i * math.pi / 5 + don
        (c.move_to if i == 0 else c.line_to)(x + q * math.cos(a), y + q * math.sin(a))
    c.close_path()


def kalp(c, x, y, o):
    c.move_to(x, y + 52 * o)
    c.curve_to(x - 70 * o, y + 5 * o, x - 56 * o, y - 50 * o, x - 26 * o, y - 50 * o)
    c.curve_to(x - 8 * o, y - 50 * o, x, y - 36 * o, x, y - 26 * o)
    c.curve_to(x, y - 36 * o, x + 8 * o, y - 50 * o, x + 26 * o, y - 50 * o)
    c.curve_to(x + 56 * o, y - 50 * o, x + 70 * o, y + 5 * o, x, y + 52 * o)
    c.close_path()


def parlak(c, x, y, r):
    daire(c, x, y, r); c.set_source_rgba(1, 1, 1, 0.8); c.fill()


# ------------------------------------------------------------ şapkalar (alt kenar y=435)

def kasket():
    s, c = yeni()
    c.move_to(70, 366); c.curve_to(70, 220, 180, 168, 256, 168); c.curve_to(332, 168, 442, 220, 442, 366); c.close_path()
    boya(c, "#e64040")
    c.move_to(256, 176); c.line_to(256, 350); c.set_source_rgba(*K, 0.4); c.set_line_width(6); c.stroke()
    daire(c, 256, 168, 15); boya(c, "#e64040", 8)
    yildiz(c, 256, 285, 42); boya(c, "#ffd140", 7)
    c.move_to(52, 366); c.curve_to(120, 340, 392, 340, 460, 366)
    c.curve_to(468, 408, 400, 429, 256, 429); c.curve_to(112, 429, 44, 408, 52, 366); c.close_path()
    boya(c, "#c72e33")
    parlak(c, 158, 226, 14)
    kaydet(s, "kozmetik/kasket")


def davulcu():
    s, c = yeni()
    c.move_to(256, 120); c.curve_to(210, 90, 220, 30, 262, 16); c.curve_to(306, 40, 298, 92, 256, 120); boya(c, "#ffffff")
    c.move_to(128, 128); c.line_to(384, 128); c.line_to(366, 380); c.line_to(146, 380); c.close_path(); boya(c, "#e64040")
    kutu(c, 116, 110, 280, 40, 16); boya(c, "#ffd140")
    c.move_to(150, 190); c.line_to(256, 270); c.line_to(362, 190); cizgi(c, "#ffd140", 12, 7)
    daire(c, 256, 276, 26); boya(c, "#ffd140", 8)
    c.move_to(110, 372); c.curve_to(170, 352, 342, 352, 402, 372); c.curve_to(400, 416, 340, 429, 256, 429)
    c.curve_to(172, 429, 112, 416, 110, 372); c.close_path(); boya(c, "#4a3f5c")
    kaydet(s, "kozmetik/davulcu_sapkasi")


def asci():
    s, c = yeni()
    for kal in (12, 0):
        for x, y, r in ((150, 210, 78), (256, 160, 98), (362, 210, 78), (256, 250, 90)):
            daire(c, x, y, r + kal)
        c.set_source_rgb(*(K if kal else (1, 1, 1))); c.fill()
    c.rectangle(134, 270, 244, 100); c.set_source_rgb(1, 1, 1); c.fill()
    kutu(c, 122, 320, 268, 109, 20); boya(c, "#ffffff")
    for x in (190, 256, 322):
        c.move_to(x, 344); c.line_to(x, 404)
    c.set_source_rgba(*K, 0.25); c.set_line_width(8); c.stroke()
    kaydet(s, "kozmetik/asci_sapkasi")


def cicek_taci():
    s, c = yeni()
    c.move_to(76, 370); c.curve_to(150, 420, 362, 420, 436, 370); cizgi(c, "#6fbf5b", 26)
    for x, y, r, o in ((86, 352, "#ffe07a", .8), (164, 384, "#ff9fb2", 1), (256, 388, "#ffffff", 1.12), (348, 384, "#ff9fb2", 1), (426, 352, "#ffe07a", .8)):
        for i in range(5):
            a = i * P2 / 5 - math.pi / 2
            daire(c, x + 24 * o * math.cos(a), y + 24 * o * math.sin(a) - 4, 19 * o); boya(c, r, 7)
        daire(c, x, y - 4, 14 * o); boya(c, "#ffb52e", 6)
    kaydet(s, "kozmetik/cicek_taci")


def tac():
    s, c = yeni()
    c.move_to(104, 429); c.line_to(84, 232); c.line_to(174, 316); c.line_to(256, 196); c.line_to(338, 316); c.line_to(428, 232)
    c.line_to(408, 429); c.close_path(); boya(c, "#ffd140")
    for x, y, r in ((84, 226, "#ff8fab"), (256, 188, "#8fc4f5"), (428, 226, "#ff8fab")):
        daire(c, x, y, 22); boya(c, r, 9)
    for x, r in ((168, "#8fd9b6"), (256, "#ff8fab"), (344, "#8fd9b6")):
        daire(c, x, 380, 20); boya(c, r, 8)
    kaydet(s, "kozmetik/tac")


def bere(ad, r1, r2):
    s, c = yeni()
    c.move_to(88, 370); c.curve_to(80, 190, 180, 140, 256, 140); c.curve_to(332, 140, 432, 190, 424, 370); c.close_path(); boya(c, r1)
    if ad == "kurbaga_sapka":
        for x in (164, 348):
            daire(c, x, 158, 56); boya(c, r1)
            daire(c, x, 154, 32); boya(c, "#ffffff", 7)
            daire(c, x, 158, 15); c.set_source_rgb(*K); c.fill()
        c.move_to(196, 280); c.curve_to(226, 316, 286, 316, 316, 280); c.set_source_rgb(*K); c.set_line_width(10); c.stroke()
        for x in (150, 362):
            elips(c, x, 284, 24, 15); c.set_source_rgb(*rgb("#ff9fb2")); c.fill()
    else:
        for x in (180, 256, 332):
            c.move_to(x, 168); c.line_to(x + (x - 256) * .3, 350)
        c.set_source_rgb(1, 1, 1); c.set_line_width(22); c.stroke()
        daire(c, 256, 118, 56); boya(c, "#ffffff")
    kutu(c, 66, 346, 380, 83, 36); boya(c, r2)
    for x in range(110, 420, 44):
        c.move_to(x, 366); c.line_to(x, 410)
    c.set_source_rgba(*K, 0.25); c.set_line_width(8); c.stroke()
    kaydet(s, "kozmetik/" + ad)


# ------------------------------------------------------------ gözlükler (merkez 256,256)

def gozluk_yuvarlak():
    s, c = yeni()
    for x in (139, 373):
        daire(c, x, 256, 86); c.set_source_rgba(1, 1, 1, 0.12); c.fill_preserve(); cizgi(c, "#c9895a", 12, 5)
    c.move_to(226, 246); c.curve_to(240, 228, 272, 228, 286, 246); cizgi(c, "#c9895a", 12, 5)
    kaydet(s, "kozmetik/gozluk_yuvarlak")


def gozluk_yildiz():
    s, c = yeni()
    c.move_to(220, 246); c.curve_to(240, 230, 272, 230, 292, 246); cizgi(c, "#ff6fa3", 14, 6)
    for x in (139, 373):
        yildiz(c, x, 262, 122, 0.66); c.set_source_rgba(1, 0.6, 0.8, 0.28); c.fill_preserve(); cizgi(c, "#ff6fa3", 16, 6)
    kaydet(s, "kozmetik/gozluk_yildiz")


# ------------------------------------------------------------ boyun (üst kenar y=128)

def papyon():
    s, c = yeni()
    for y in (-1, 1):
        c.move_to(256, 200); c.curve_to(256 + 60 * y, 150, 256 + 150 * y, 120, 256 + 190 * y, 136)
        c.curve_to(256 + 206 * y, 180, 256 + 206 * y, 230, 256 + 190 * y, 268); c.curve_to(256 + 150 * y, 284, 256 + 60 * y, 252, 256, 200)
        c.close_path(); boya(c, "#5fa8ec", 16)
        for a, b in ((90, 180), (150, 172), (120, 226), (164, 232)):
            daire(c, 256 + a * y, b, 13); c.set_source_rgb(1, 1, 1); c.fill()
    kutu(c, 220, 158, 72, 86, 24); boya(c, "#3f86cc", 16)
    kaydet(s, "kozmetik/papyon")


def atki():
    s, c = yeni()
    kutu(c, 128, 196, 84, 210, 22); boya(c, "#e64040", 14)
    for x in (148, 170, 192):
        c.move_to(x, 404); c.line_to(x, 430)
    c.set_source_rgb(*K); c.set_line_width(9); c.stroke()
    for y in (320, 356):
        c.move_to(136, y); c.line_to(204, y)
    c.set_source_rgb(1, 1, 1); c.set_line_width(14); c.stroke()
    c.move_to(56, 140); c.curve_to(150, 196, 362, 196, 456, 140); c.curve_to(470, 180, 460, 214, 440, 226)
    c.curve_to(350, 270, 162, 270, 72, 226); c.curve_to(52, 214, 42, 180, 56, 140); c.close_path(); boya(c, "#e64040", 14)
    kaydet(s, "kozmetik/atki")


def can():
    s, c = yeni()
    c.move_to(72, 146); c.curve_to(150, 206, 362, 206, 440, 146); cizgi(c, "#c9a4f0", 34, 13)
    c.move_to(196, 300); c.curve_to(196, 200, 316, 200, 316, 300); c.line_to(334, 322); c.line_to(178, 322); c.close_path(); boya(c, "#ffd140", 14)
    daire(c, 256, 338, 18); boya(c, "#c98a2e", 9)
    parlak(c, 226, 256, 12)
    kaydet(s, "kozmetik/can_tasma")


# ------------------------------------------------------------ balon (256x320; düğüm 128,262)

def balonlar():
    def yuvarlak(c):
        elips(c, 128, 130, 98, 116)
    def kalpli(c):
        kalp(c, 128, 138, 1.95)
    def yildizli(c):
        yildiz(c, 128, 140, 124, 0.62)
    for ad, f in (("yuvarlak", yuvarlak), ("kalp", kalpli), ("yildiz", yildizli)):
        s, c = yeni(256, 320); f(c)
        c.set_source_rgb(1, 1, 1); c.fill_preserve(); c.set_line_width(14); c.stroke()
        c.move_to(128, 238); c.line_to(110, 264); c.line_to(146, 264); c.close_path(); c.fill()
        kaydet(s, f"balon/{ad}_dolgu")
        s, c = yeni(256, 320); f(c)
        c.set_source_rgb(*K); c.set_line_width(9); c.stroke()
        c.move_to(128, 240); c.line_to(110, 264); c.line_to(146, 264); c.close_path(); c.stroke()
        elips(c, 92, 92, 13, 20); c.set_source_rgba(1, 1, 1, 0.8); c.fill()
        kaydet(s, f"balon/{ad}_cizgi")


def ikonlar():
    s, c = yeni(256, 256)           # gardrop
    kutu(c, 44, 22, 168, 200, 16); boya(c, "#c9895a", 9)
    c.rectangle(62, 40, 132, 164); boya(c, "#7a4a2c", 6)
    c.move_to(70, 62); c.line_to(186, 62); c.set_source_rgb(*rgb("#ffd140")); c.set_line_width(7); c.stroke()
    c.move_to(100, 122); c.curve_to(100, 74, 156, 74, 156, 122); c.close_path(); boya(c, "#e64040", 6)
    kutu(c, 88, 116, 80, 18, 8); boya(c, "#c72e33", 6)
    for a, b in ((44, 14), (212, 242)):
        c.move_to(a, 26); c.line_to(b, 40); c.line_to(b, 222); c.line_to(a, 216); c.close_path(); boya(c, "#f1b27e", 8)
    for x in (66, 176):
        kutu(c, x, 222, 20, 18, 5); boya(c, "#c9895a", 6)
    kaydet(s, "ikonlar/gardrop")
    s, c = yeni(256, 256)           # hareket: kolları havada neşeli çocuk figürü
    for p in (((128, 128), (64, 58)), ((128, 128), (192, 58)), ((128, 172), (86, 230)), ((128, 172), (176, 222))):
        c.move_to(*p[0]); c.line_to(*p[1])
    cizgi(c, "#8fc4f5", 22, 8)
    kutu(c, 98, 106, 60, 82, 26); boya(c, "#ff8fab", 8)
    daire(c, 128, 70, 38); boya(c, "#ffd9b8", 8)
    for x in (115, 141):
        daire(c, x, 66, 5); c.set_source_rgb(*K); c.fill()
    c.arc(128, 74, 14, 0.2, math.pi - 0.2); c.set_source_rgb(*K); c.set_line_width(6); c.stroke()
    for x, y, a in ((24, 104, .5), (232, 104, -.5)):
        c.move_to(x, y); c.line_to(x + 18 * a, y + 34)
    c.set_source_rgb(*rgb("#ffb52e")); c.set_line_width(9); c.stroke()
    kaydet(s, "ikonlar/hareket")


kasket(); davulcu(); asci(); cicek_taci(); tac()
bere("kurbaga_sapka", "#7ac96a", "#5fae52"); bere("kis_beresi", "#8fc4f5", "#ffffff")
gozluk_yuvarlak(); gozluk_yildiz(); papyon(); atki(); can(); balonlar(); ikonlar()
print("kozmetik, balon ve ikonlar yazıldı:", KOK)
