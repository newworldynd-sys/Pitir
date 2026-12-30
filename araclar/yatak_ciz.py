"""Yatağın Pıtır'ın önünde kalan parçaları (yorgan, ayak ucu) ve bahçe fıskiyesi (cairocffi).
Yatağın arkası oda resminin aynalanmış halidir (scriptler/yatak.gd); bu parçalar onun üstüne oturur.
Kullanım: python3 araclar/yatak_ciz.py gorseller
"""
import math
import os
import sys

import cairocffi as cairo

KOK = sys.argv[1] if len(sys.argv) > 1 else "gorseller"
K = (107 / 255, 50 / 255, 20 / 255)
P2 = 2 * math.pi


def rgb(h):
    return tuple(int(h[i:i + 2], 16) / 255 for i in (1, 3, 5))


def yeni(w, h):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_ROUND)
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    return s, c


def kaydet(s, yol):
    yol = os.path.join(KOK, yol + ".png")
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    s.write_to_png(yol)


def boya(c, r, kal=7):
    c.set_source_rgb(*rgb(r)); c.fill_preserve()
    c.set_source_rgb(*K); c.set_line_width(kal); c.stroke()


def kutu(c, x, y, w, h, r):
    c.new_sub_path()
    c.arc(x + w - r, y + r, r, -math.pi / 2, 0); c.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    c.arc(x + r, y + h - r, r, math.pi / 2, math.pi); c.arc(x + r, y + r, r, math.pi, 1.5 * math.pi)
    c.close_path()


def daire(c, x, y, r):
    c.new_sub_path(); c.arc(x, y, r, 0, P2)


def yildiz(c, x, y, r):
    for i in range(10):
        q = r if i % 2 == 0 else r * 0.55
        a = -math.pi / 2 + i * math.pi / 5
        (c.move_to if i == 0 else c.line_to)(x + q * math.cos(a), y + q * math.sin(a))
    c.close_path()


def yorgan():
    s, c = yeni(620, 230)                      # üst kenarı Pıtır'ın çenesinin altına gelir
    def bicim():
        c.move_to(36, 60); c.curve_to(150, 8, 470, 8, 584, 60)
        c.curve_to(604, 110, 612, 170, 612, 226); c.line_to(8, 226)
        c.curve_to(8, 170, 16, 110, 36, 60); c.close_path()
    bicim(); boya(c, "#FB9C9E")
    c.save(); bicim(); c.clip()
    c.set_source_rgb(*rgb("#FDC3BC"))
    for i, (x, y) in enumerate([(90, 130), (200, 118), (310, 126), (420, 118), (530, 130), (145, 192), (255, 186), (365, 186), (475, 192)]):
        daire(c, x, y, 17); c.fill()
    c.restore()
    c.move_to(30, 78); c.curve_to(150, 18, 470, 18, 590, 78)      # katlanmış çarşaf
    c.line_to(584, 44); c.curve_to(470, -8, 150, -8, 36, 44); c.close_path(); boya(c, "#FFF3E2")
    kaydet(s, "yatak/yorgan")


def ayak_ucu():
    s, c = yeni(760, 320)
    c.move_to(60, 110); c.curve_to(200, 30, 560, 30, 700, 110)
    c.line_to(700, 270); c.line_to(60, 270); c.close_path(); boya(c, "#F2A450")
    c.move_to(104, 132); c.curve_to(230, 72, 530, 72, 656, 132)
    c.line_to(656, 236); c.line_to(104, 236); c.close_path(); boya(c, "#F9BC6C", 5)
    yildiz(c, 380, 165, 54); boya(c, "#FFDC62", 6)
    for x in (240, 520):
        daire(c, x, 172, 16); boya(c, "#FFDC62", 5)
    for x in (52, 708):
        kutu(c, x - 28, 66, 56, 246, 14); boya(c, "#EC9A48")
        c.set_source_rgba(1, 1, 1, 0.25); kutu(c, x - 16, 96, 11, 190, 5); c.fill()
        daire(c, x, 46, 41); boya(c, "#F9B356")
        c.set_source_rgba(1, 1, 1, 0.55); daire(c, x - 13, 32, 10); c.fill()
    kaydet(s, "yatak/ayak_ucu")


def fiskiye():
    s, c = yeni(200, 220)
    c.set_source_rgba(0.2, 0.4, 0.1, 0.25); c.save(); c.translate(100, 200); c.scale(84, 14); daire(c, 0, 0, 1); c.restore(); c.fill()
    c.move_to(52, 196); c.curve_to(56, 150, 80, 138, 80, 110); c.line_to(120, 110)
    c.curve_to(120, 138, 144, 150, 148, 196); c.close_path(); boya(c, "#4F9BF0", 8)
    kutu(c, 44, 178, 112, 24, 12); boya(c, "#FFD24A", 8)
    daire(c, 100, 78, 42); boya(c, "#F2555A", 8)
    for i, r in enumerate(["#FFD24A", "#6CCB6A", "#FFFFFF"]):
        daire(c, 76 + i * 24, 80 - (6 if i == 1 else 0), 7); boya(c, r, 4)
    kutu(c, 84, 22, 32, 24, 8); boya(c, "#FFD24A", 7)
    kaydet(s, "bahce/fiskiye")


yorgan(); ayak_ucu(); fiskiye()
