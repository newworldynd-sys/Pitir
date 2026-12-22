"""Diş Fırçala oyununun yer tutucuları (cairocffi): yakın ağız, diş, fırça, kum saati.
Diş yerleri dis_fircalama.gd ile aynıdır: üst sıra tepe y=760, alt sıra taban y=1290 (kenarlara doğru kavisli).
Kullanım: python3 dis_ciz.py gorseller      (gerçek görsellerin üstüne yazar!)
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


def yeni(w, h):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_ROUND); c.set_line_cap(cairo.LINE_CAP_ROUND)
    return s, c


def kaydet(s, yol):
    yol = os.path.join(KOK, yol + ".png")
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    s.write_to_png(yol)


def dol(c, r):
    c.set_source_rgb(*rgb(r)); c.fill()


def boya(c, r, kal):
    c.set_source_rgb(*rgb(r)); c.fill_preserve()
    c.set_source_rgb(*K); c.set_line_width(kal); c.stroke()


def elips(c, x, y, a, b):
    c.save(); c.translate(x, y); c.scale(a, b); c.new_sub_path(); c.arc(0, 0, 1, 0, P2); c.restore()


def agiz_yolu(c):
    c.move_to(110, 700)
    c.curve_to(250, 610, 430, 610, 540, 670); c.curve_to(650, 610, 830, 610, 970, 700)
    c.curve_to(1030, 1000, 900, 1420, 540, 1420); c.curve_to(180, 1420, 50, 1000, 110, 700); c.close_path()


def agiz():
    s, c = yeni(1080, 1920)
    c.rectangle(0, 0, 1080, 1920); dol(c, "#ff9f61")
    # krem ağız çevresi
    c.move_to(-60, 620); c.curve_to(180, 380, 420, 250, 540, 250); c.curve_to(660, 250, 900, 380, 1140, 620)
    c.line_to(1140, 1700); c.curve_to(900, 1860, 180, 1860, -60, 1700); c.close_path(); dol(c, "#fee0c8")
    c.move_to(-60, 1560); c.curve_to(240, 1770, 840, 1770, 1140, 1560); c.line_to(1140, 1700)
    c.curve_to(900, 1860, 180, 1860, -60, 1700); c.close_path(); dol(c, "#efc4a4")
    # burun
    c.move_to(420, 330); c.curve_to(450, 270, 630, 270, 660, 330); c.curve_to(670, 410, 590, 470, 540, 470)
    c.curve_to(490, 470, 410, 410, 420, 330); c.close_path(); boya(c, "#fb8f96", 16)
    elips(c, 496, 340, 34, 17); c.set_source_rgba(1, 1, 1, 0.75); c.fill()
    c.move_to(540, 474); c.line_to(540, 640); c.set_source_rgb(*K); c.set_line_width(16); c.stroke()
    # bıyıklar
    for x0, x1, y0, y1 in ((150, -10, 480, 440), (130, -10, 560, 560), (930, 1090, 480, 440), (950, 1090, 560, 560)):
        c.move_to(x0, y0); c.line_to(x1, y1)
    c.set_line_width(16); c.stroke()
    # ağız içi
    agiz_yolu(c); dol(c, "#8f2f33")
    c.save(); agiz_yolu(c); c.clip()
    elips(c, 540, 640, 520, 150); dol(c, "#f58a92")
    elips(c, 540, 1440, 470, 190); dol(c, "#f58a92")
    elips(c, 540, 1190, 250, 120); dol(c, "#ff9aa2")
    c.move_to(540, 1100); c.line_to(540, 1230); c.set_source_rgba(*K, 0.18); c.set_line_width(12); c.stroke()
    c.restore()
    agiz_yolu(c); c.set_source_rgb(*K); c.set_line_width(20); c.stroke()
    kaydet(s, "dis/agiz")


def dis():
    """128x176; kök kenarı üstte. Beyaz: oyunda sarıdan beyaza boyanır."""
    s, c = yeni(128, 176)
    c.move_to(14, 22); c.curve_to(30, 6, 98, 6, 114, 22); c.curve_to(124, 80, 120, 130, 104, 152)
    c.curve_to(88, 172, 40, 172, 24, 152); c.curve_to(8, 130, 4, 80, 14, 22); c.close_path()
    boya(c, "#ffffff", 9)
    c.move_to(34, 40); c.line_to(32, 92); c.set_source_rgba(0.8, 0.88, 0.95, 0.9); c.set_line_width(9); c.stroke()
    kaydet(s, "dis/dis")


def firca(ad, boy):
    """Başı sol üstte; kıl ortası tuvalin (%24, %27) noktasında."""
    s, c = yeni(boy, boy); c.scale(boy / 512, boy / 512)
    c.translate(256, 256); c.rotate(-math.pi / 4)
    c.move_to(0, -150); c.line_to(0, 262)
    c.set_source_rgb(*K); c.set_line_width(72); c.stroke_preserve()
    c.set_source_rgb(*rgb("#7fc4ee")); c.set_line_width(48); c.stroke()
    c.move_to(0, 90); c.line_to(0, 230); c.set_source_rgb(*rgb("#ffffff")); c.set_line_width(16); c.stroke()
    c.rectangle(-46, -262, 92, 142); boya(c, "#7fc4ee", 13)
    for i in range(3):
        for j in range(4):
            elips(c, -26 + 26 * i, -242 + 34 * j, 11, 15); c.set_source_rgb(1, 1, 1); c.fill()
    c.move_to(-20, -226); c.curve_to(26, -250, -26, -190, 20, -200); c.curve_to(30, -180, -16, -170, 10, -152)
    c.set_source_rgb(*rgb("#8fe0c0")); c.set_line_width(24); c.stroke()
    kaydet(s, ad)


def kum_saati():
    s, c = yeni(256, 256)
    c.move_to(76, 46); c.line_to(180, 46); c.curve_to(180, 96, 142, 112, 142, 128); c.curve_to(142, 144, 180, 160, 180, 210)
    c.line_to(76, 210); c.curve_to(76, 160, 114, 144, 114, 128); c.curve_to(114, 112, 76, 96, 76, 46); c.close_path(); boya(c, "#e4f5fc", 9)
    c.move_to(92, 78); c.line_to(164, 78); c.curve_to(156, 100, 134, 108, 128, 122); c.curve_to(122, 108, 100, 100, 92, 78); c.close_path(); dol(c, "#ffd140")
    c.move_to(128, 120); c.line_to(128, 180); c.set_source_rgb(*rgb("#ffd140")); c.set_line_width(7); c.stroke()
    c.move_to(86, 203); c.curve_to(96, 172, 160, 172, 170, 203); c.close_path(); dol(c, "#ffd140")
    for y in (34, 210):
        c.rectangle(58, y, 140, 18); boya(c, "#ff8fab", 8)
    kaydet(s, "ikonlar/kum_saati")


agiz(); dis(); firca("dis/firca", 512); firca("banyo/dis_fircasi", 256); kum_saati()
print("diş görselleri yazıldı:", KOK)
