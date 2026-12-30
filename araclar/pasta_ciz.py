"""Doğum günü pastasının parçaları (cairocffi): gövde, krema ve mum beyazdır, oyunda renklendirilir.
Kullanım: python3 araclar/pasta_ciz.py gorseller
"""
import math
import os
import sys

import cairocffi as cairo

KOK = sys.argv[1] if len(sys.argv) > 1 else "gorseller"
K = (79 / 255, 27 / 255, 4 / 255)


def rgb(h):
    return tuple(int(h[i:i + 2], 16) / 255 for i in (1, 3, 5))


def yeni(w, h):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_ROUND); c.set_line_cap(cairo.LINE_CAP_ROUND)
    return s, c


def boya(c, r, kal=9):
    c.set_source_rgb(*rgb(r)); c.fill_preserve()
    c.set_source_rgb(*K); c.set_line_width(kal); c.stroke()


def kaydet(s, ad):
    os.makedirs(os.path.join(KOK, "pasta"), exist_ok=True)
    s.write_to_png(os.path.join(KOK, "pasta", ad + ".png"))


def elips(c, x, y, a, b):
    c.save(); c.translate(x, y); c.scale(a, b); c.new_sub_path(); c.arc(0, 0, 1, 0, 2 * math.pi); c.restore()


# 700x520 tuval: üst yüz elipsi (350, 130) 300x92, taban y = 440
s, c = yeni(700, 520)
elips(c, 350, 452, 340, 58); boya(c, "#FFFFFF")                      # tabak
elips(c, 350, 444, 300, 42); c.set_source_rgb(*rgb("#CFE6FA")); c.fill()
c.move_to(50, 130); c.line_to(50, 370); c.curve_to(50, 480, 650, 480, 650, 370); c.line_to(650, 130); c.close_path(); boya(c, "#FBDD94")
c.save(); c.move_to(54, 130); c.line_to(54, 370); c.curve_to(54, 476, 646, 476, 646, 370); c.line_to(646, 130); c.close_path(); c.clip()
c.set_source_rgb(*rgb("#F4C46E")); c.set_line_width(16)
c.move_to(40, 300); c.curve_to(60, 400, 640, 400, 660, 300); c.stroke()
c.set_source_rgb(*rgb("#B9713A"))
for i in range(16):
    x = 84 + i * 36
    c.save(); c.translate(x, 330 + 66 * (1 - ((x - 350) / 300) ** 2) + (i % 3) * 14); c.rotate(i); elips(c, 0, 0, 7, 4); c.restore(); c.fill()
c.restore()
elips(c, 350, 130, 300, 84); boya(c, "#FFE9B0")                       # kekin üstü
kaydet(s, "govde")

s, c = yeni(700, 520)                                                  # krema: üst yüz ve akan kenar
c.move_to(50, 130)
c.curve_to(60, 10, 640, 10, 650, 130)
x, n = 650.0, 8
uz = [86, 60, 104, 70, 112, 62, 96, 74]
for i in range(n):
    g = 600 / n
    y0 = 130 + 84 * math.sqrt(max(0, 1 - ((x - 350) / 300) ** 2)); y1 = 130 + 84 * math.sqrt(max(0, 1 - ((x - g - 350) / 300) ** 2))
    d = uz[i]
    c.curve_to(x, max(y0, y1) + d * 1.25, x - g, max(y0, y1) + d * 1.25, x - g, y1 + 22 if i < n - 1 else 130)
    x -= g
c.close_path(); boya(c, "#FFFFFF")
elips(c, 350, 128, 268, 72); c.set_source_rgba(1, 1, 1, 0.0); c.fill()
c.set_source_rgba(0, 0, 0, 0.07); c.set_line_width(10); elips(c, 350, 132, 280, 84); c.stroke()
kaydet(s, "krema")

s, c = yeni(80, 180)                                                   # mum
c.new_path(); c.rectangle(22, 46, 36, 124); boya(c, "#FFFFFF", 7)
c.set_source_rgba(0, 0, 0, 0.13); c.set_line_width(9)
for i in range(4):
    c.move_to(27, 76 + i * 28); c.line_to(53, 62 + i * 28)
c.stroke()
c.set_source_rgb(*K); c.set_line_width(6); c.move_to(40, 46); c.line_to(40, 28); c.stroke()
kaydet(s, "mum")

s, c = yeni(80, 110)                                                   # alev
c.move_to(40, 6); c.curve_to(48, 36, 74, 50, 70, 76); c.curve_to(66, 108, 14, 108, 10, 76); c.curve_to(8, 54, 34, 40, 40, 6); c.close_path(); boya(c, "#FF9A2E", 6)
c.move_to(40, 46); c.curve_to(44, 62, 56, 68, 54, 82); c.curve_to(50, 98, 30, 98, 26, 82); c.curve_to(24, 70, 38, 62, 40, 46); c.close_path()
c.set_source_rgb(*rgb("#FFE36B")); c.fill()
kaydet(s, "alev")
