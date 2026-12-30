"""Uzay, uçurtma, meyve suyu, dalış ve dans partisi oyunlarının parçaları (cairocffi). Beyaz olanlar oyunda renklendirilir.
Kullanım: python3 araclar/oyun_ciz.py gorseller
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


def elips(c, x, y, a, b):
    c.save(); c.translate(x, y); c.scale(a, b); c.new_sub_path(); c.arc(0, 0, 1, 0, 2 * math.pi); c.restore()


def yuvarlak(c, x, y, w, h, r):
    c.new_sub_path()
    c.arc(x + w - r, y + r, r, -math.pi / 2, 0); c.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    c.arc(x + r, y + h - r, r, math.pi / 2, math.pi); c.arc(x + r, y + r, r, math.pi, 1.5 * math.pi); c.close_path()


def kaydet(s, ad):
    y = os.path.join(KOK, ad + ".png"); os.makedirs(os.path.dirname(y), exist_ok=True); s.write_to_png(y)


# --- uzay
s, c = yeni(360, 520)                                   # roket; pencere (180, 215) yarıçap 84: içi boş
for y in (-1, 1):
    c.move_to(180 + y * 100, 300); c.curve_to(180 + y * 175, 330, 180 + y * 172, 420, 180 + y * 160, 470); c.line_to(180 + y * 80, 430); c.close_path(); boya(c, "#4C9BF5")
yuvarlak(c, 130, 440, 100, 44, 14); boya(c, "#8C97A8")
govde = lambda: (c.move_to(180, 14), c.curve_to(290, 90, 320, 250, 268, 446), c.line_to(92, 446), c.curve_to(40, 250, 70, 90, 180, 14), c.close_path())
govde(); boya(c, "#FFF7EA")
c.save(); govde(); c.clip()
c.rectangle(0, 0, 360, 100); boya(c, "#F2564B")
c.rectangle(-20, 352, 400, 40); boya(c, "#FFC93C")
c.rectangle(236, 100, 100, 250); c.set_source_rgba(0, 0, 0, 0.06); c.fill()
c.restore(); govde(); c.set_source_rgb(*K); c.set_line_width(9); c.stroke()
elips(c, 180, 215, 98, 98); boya(c, "#FFC93C")
elips(c, 180, 215, 80, 80); c.set_operator(cairo.OPERATOR_CLEAR); c.fill(); c.set_operator(cairo.OPERATOR_OVER)
elips(c, 180, 215, 80, 80); c.set_source_rgb(*K); c.set_line_width(8); c.stroke()
kaydet(s, "uzay/roket")

s, c = yeni(120, 190)                                   # roket ateşi
c.move_to(14, 10); c.curve_to(-6, 90, 50, 130, 60, 182); c.curve_to(70, 130, 126, 90, 106, 10); c.close_path(); boya(c, "#FF9A2E", 7)
c.move_to(38, 12); c.curve_to(30, 60, 54, 90, 60, 122); c.curve_to(66, 90, 90, 60, 82, 12); c.close_path(); c.set_source_rgb(*rgb("#FFE36B")); c.fill()
kaydet(s, "uzay/ates")

s, c = yeni(700, 700)                                   # gezegen: beyaz, oyunda renklenir
elips(c, 350, 350, 335, 335); boya(c, "#FFFFFF", 12)
c.save(); elips(c, 350, 350, 329, 329); c.clip()
c.set_source_rgba(0, 0, 0, 0.10)
for x, y, a in ((160, 270, 62), (480, 180, 84), (560, 400, 48), (300, 470, 92), (330, 110, 34), (130, 480, 36), (500, 570, 58)):
    elips(c, x, y, a, a * 0.8)
c.fill()
c.set_source_rgba(0, 0, 0, 0.10); c.set_fill_rule(cairo.FILL_RULE_EVEN_ODD)
elips(c, 350, 350, 400, 400); elips(c, 300, 300, 350, 350); c.fill()
c.restore()
c.set_source_rgba(1, 1, 1, 0.8); c.set_line_width(24); c.arc(350, 350, 278, 3.5, 4.1); c.stroke()
kaydet(s, "uzay/gezegen")

s, c = yeni(260, 320)                                   # uzaylı: gövde beyaz değil, tek renk
for y in (-1, 1):
    c.move_to(130 + y * 34, 80); c.curve_to(130 + y * 40, 50, 130 + y * 60, 40, 130 + y * 66, 30); c.set_source_rgb(*K); c.set_line_width(9); c.stroke()
    elips(c, 130 + y * 68, 26, 17, 17); boya(c, "#FFC93C", 7)
    c.move_to(130 + y * 86, 200); c.curve_to(130 + y * 124, 190, 130 + y * 118, 150, 130 + y * 106, 140); c.set_source_rgb(*K); c.set_line_width(34); c.stroke_preserve(); c.set_source_rgb(*rgb("#8EDB6B")); c.set_line_width(18); c.stroke()
    elips(c, 130 + y * 40, 296, 32, 16); boya(c, "#6CBF4C", 8)
c.move_to(130, 62); c.curve_to(250, 62, 240, 290, 200, 292); c.line_to(60, 292); c.curve_to(20, 290, 10, 62, 130, 62); c.close_path(); boya(c, "#8EDB6B")
elips(c, 130, 232, 52, 44); c.set_source_rgb(*rgb("#CFF5B8")); c.fill()
for x in (78, 130, 182):
    r = 30 if x == 130 else 22
    yy = 122 if x == 130 else 134
    elips(c, x, yy, r, r); boya(c, "#FFFFFF", 6)
    elips(c, x + 2, yy + 3, r * 0.5, r * 0.5); c.set_source_rgb(*K); c.fill()
    elips(c, x + 6, yy - 3, r * 0.18, r * 0.18); c.set_source_rgb(1, 1, 1); c.fill()
c.move_to(98, 172); c.curve_to(110, 204, 150, 204, 162, 172); c.close_path(); boya(c, "#E4574F", 6)
kaydet(s, "uzay/uzayli")

# --- uçurtma: (170, 0) tepe, merkez (170, 200)
s, c = yeni(340, 460)
P = [(170, 14), (326, 180), (170, 446), (14, 180)]
for i, r in enumerate(("#F2564B", "#4C9BF5", "#FFC93C", "#6CC35A")):
    a, b = P[i], P[(i + 1) % 4]
    c.move_to(*a); c.line_to(*b); c.line_to(170, 180); c.close_path(); c.set_source_rgb(*rgb(r)); c.fill()
c.set_source_rgba(1, 1, 1, 0.25); c.move_to(*P[0]); c.line_to(*P[3]); c.line_to(90, 180); c.close_path(); c.fill()
c.set_source_rgb(*K); c.set_line_width(6); c.move_to(170, 14); c.line_to(170, 446); c.move_to(14, 180); c.line_to(326, 180); c.stroke()
c.set_line_width(11); c.move_to(*P[0]); [c.line_to(*p) for p in P[1:]]; c.close_path(); c.stroke()
for x in (130, 210):
    elips(c, x, 146, 11, 14); c.set_source_rgb(*K); c.fill()
c.set_line_width(9); c.arc(170, 206, 40, 0.35, math.pi - 0.35); c.stroke()
kaydet(s, "ucurtma/ucurtma")

s, c = yeni(150, 90)                                    # kurdele: beyaz, oyunda renklenir
for y in (-1, 1):
    c.move_to(75, 45); c.curve_to(75 + y * 30, 8, 75 + y * 66, 2, 75 + y * 66, 18); c.line_to(75 + y * 66, 72); c.curve_to(75 + y * 66, 88, 75 + y * 30, 82, 75, 45); c.close_path(); boya(c, "#FFFFFF", 7)
    c.set_source_rgba(0, 0, 0, 0.13); c.set_line_width(7); c.move_to(75 + y * 26, 45); c.line_to(75 + y * 48, 45); c.stroke()
yuvarlak(c, 58, 26, 34, 38, 12); boya(c, "#FFFFFF", 7)
kaydet(s, "ucurtma/kurdele")

# --- blender: 480x720; cam kabın içi (95..385, 60..440) yarı saydam, altı daralır
KAP = lambda: (c.move_to(78, 60), c.line_to(402, 60), c.line_to(352, 450), c.line_to(128, 450), c.close_path())
s, c = yeni(480, 720)
c.move_to(396, 120); c.curve_to(486, 120, 470, 330, 372, 330); c.set_source_rgb(*K); c.set_line_width(42); c.stroke_preserve(); c.set_source_rgb(*rgb("#CFE6FA")); c.set_line_width(24); c.stroke()
KAP(); c.set_source_rgba(0.86, 0.95, 1.0, 0.75); c.fill()
kaydet(s, "mutfak/blender_arka")
s, c = yeni(480, 720)
KAP(); c.set_source_rgb(*K); c.set_line_width(10); c.stroke()
c.set_source_rgba(1, 1, 1, 0.75); c.set_line_width(20); c.move_to(122, 110); c.line_to(148, 330); c.stroke()
c.set_source_rgba(*K, 0.45); c.set_line_width(7)
for i in range(4):
    c.move_to(330 - i * 9, 150 + i * 70); c.line_to(366 - i * 9, 150 + i * 70)
c.stroke()
c.move_to(112, 450); c.line_to(368, 450); c.line_to(420, 690); c.line_to(60, 690); c.close_path(); boya(c, "#FF8A80", 10)
yuvarlak(c, 100, 436, 280, 44, 18); boya(c, "#FFF7EA", 9)
yuvarlak(c, 48, 672, 384, 36, 18); boya(c, "#E4574F", 9)
elips(c, 240, 576, 58, 58); boya(c, "#FFC93C", 9)
c.move_to(222, 546); c.line_to(222, 606); c.line_to(272, 576); c.close_path(); c.set_source_rgb(*K); c.fill()
kaydet(s, "mutfak/blender_on")
s, c = yeni(480, 110)
yuvarlak(c, 190, 10, 100, 46, 18); boya(c, "#FFC93C")
yuvarlak(c, 62, 48, 356, 50, 22); boya(c, "#FF8A80", 10)
kaydet(s, "mutfak/blender_kapak")

# --- dalış: denizaltı (pencere (215, 175) yarıçap 72, içi boş), mercan ve yosun (beyaz)
s, c = yeni(460, 320)
c.move_to(170, 84); c.line_to(182, 34); c.line_to(258, 34); c.line_to(270, 84); c.close_path(); boya(c, "#FF9A2E")
c.move_to(222, 34); c.line_to(222, 12); c.line_to(262, 12); c.set_source_rgb(*K); c.set_line_width(24); c.stroke_preserve(); c.set_source_rgb(*rgb("#8C97A8")); c.set_line_width(9); c.stroke()
for y in (-1, 1):
    elips(c, 36, 180 + y * 38, 17, 38); boya(c, "#F2564B", 8)
yuvarlak(c, 34, 160, 50, 40, 12); boya(c, "#8C97A8", 8)
GOV = lambda: elips(c, 246, 180, 188, 112)
GOV(); boya(c, "#FFC93C", 10)
c.save(); GOV(); c.clip()
c.rectangle(0, 244, 460, 90); boya(c, "#FF9A2E", 8)
c.set_source_rgba(1, 1, 1, 0.5); c.set_line_width(16); c.arc(246, 190, 168, 3.75, 4.3); c.stroke()
c.restore(); GOV(); c.set_source_rgb(*K); c.set_line_width(10); c.stroke()
elips(c, 215, 172, 86, 86); boya(c, "#FFF7EA")
elips(c, 215, 172, 70, 70); c.set_operator(cairo.OPERATOR_CLEAR); c.fill(); c.set_operator(cairo.OPERATOR_OVER)
elips(c, 215, 172, 70, 70); c.set_source_rgb(*K); c.set_line_width(8); c.stroke()
elips(c, 358, 172, 32, 32); boya(c, "#9FDDF7", 8)
kaydet(s, "dalis/denizalti")

s, c = yeni(300, 320)
DAL = [((150, 310), (150, 220), (150, 150), (150, 60)), ((150, 240), (90, 230), (70, 180), (66, 120)), ((150, 200), (220, 190), (236, 150), (238, 90)), ((68, 170), (30, 160), (26, 130), (24, 100))]
for kal, r in ((62, K), (44, (1, 1, 1))):
    for a, b, d, e in DAL:
        c.move_to(*a); c.curve_to(*b, *d, *e)
    c.set_source_rgb(*r); c.set_line_width(kal); c.stroke()
c.set_source_rgba(0, 0, 0, 0.12)
for x, y in ((150, 90), (150, 160), (72, 150), (236, 120), (150, 270), (110, 226)):
    elips(c, x, y, 8, 8); c.fill()
kaydet(s, "dalis/mercan")

# --- disko topu
s, c = yeni(300, 300)
elips(c, 150, 150, 136, 136); c.set_source_rgb(*rgb("#D9E2F2")); c.fill()
c.save(); elips(c, 150, 150, 136, 136); c.clip()
import random
random.seed(4)
for j in range(9):
    y0, y1 = 14 + j * 30.3, 14 + (j + 1) * 30.3
    for i in range(12):
        def x(k, y):
            return 150 + math.sqrt(max(0, 136 ** 2 - (y - 150) ** 2)) * math.sin((k - 6) / 6 * math.pi / 2)
        c.move_to(x(i, y0), y0); c.line_to(x(i + 1, y0), y0); c.line_to(x(i + 1, y1), y1); c.line_to(x(i, y1), y1); c.close_path()
        c.set_source_rgb(*rgb(random.choice(["#FFFFFF", "#E7EDF9", "#C3D0E8", "#A9B9D8", "#FFD6E8", "#D3F0FF", "#FFF2BF"]))); c.fill_preserve()
        c.set_source_rgba(*K, 0.35); c.set_line_width(2.5); c.stroke()
c.restore()
elips(c, 150, 150, 136, 136); c.set_source_rgb(*K); c.set_line_width(10); c.stroke()
kaydet(s, "duygu/disko_topu")

# --- pizza: hamur, fırın ve malzemeler
s, c = yeni(700, 700)
elips(c, 350, 350, 335, 335); boya(c, "#EDB868", 12)
elips(c, 350, 350, 286, 286); c.set_source_rgb(*rgb("#FBE3AE")); c.fill()
c.set_source_rgba(1, 1, 1, 0.45); c.set_line_width(16); c.arc(350, 350, 310, 3.6, 4.4); c.stroke()
c.set_source_rgba(*rgb("#B9713A"), 0.4)
for i in range(14):
    a = i * 2 * math.pi / 14
    elips(c, 350 + 311 * math.cos(a), 350 + 311 * math.sin(a), 13, 8); c.fill()
kaydet(s, "pizza/hamur")

s, c = yeni(150, 150)
elips(c, 75, 75, 65, 65); boya(c, "#F2564B", 7)
elips(c, 75, 75, 50, 50); c.set_source_rgb(*rgb("#FF8A75")); c.fill()
for i in range(5):
    a = i * 2 * math.pi / 5
    c.save(); c.translate(75 + 27 * math.cos(a), 75 + 27 * math.sin(a)); c.rotate(a); elips(c, 0, 0, 14, 9); c.restore(); c.set_source_rgb(*rgb("#FFE0A3")); c.fill()
kaydet(s, "pizza/domates")

s, c = yeni(150, 150)
c.move_to(58, 82); c.line_to(60, 136); c.line_to(90, 136); c.line_to(92, 82); c.close_path(); boya(c, "#FFF1DC", 7)
c.move_to(12, 84); c.curve_to(10, 0, 140, 0, 138, 84); c.curve_to(110, 98, 40, 98, 12, 84); c.close_path(); boya(c, "#E8CBA4", 7)
c.set_source_rgba(1, 1, 1, 0.6); elips(c, 52, 44, 16, 9); c.fill()
kaydet(s, "pizza/mantar")

s, c = yeni(150, 150)
def biber(r):
    for i in range(41):
        a = i * 2 * math.pi / 40
        q = r * (1 + 0.13 * math.cos(4 * a)); (c.move_to if i == 0 else c.line_to)(75 + q * math.cos(a), 75 + q * math.sin(a))
    c.close_path()
c.set_fill_rule(cairo.FILL_RULE_EVEN_ODD); biber(57); c.new_sub_path(); biber(33); boya(c, "#63BE4F", 7)
kaydet(s, "pizza/biber")

s, c = yeni(150, 150)
c.set_fill_rule(cairo.FILL_RULE_EVEN_ODD); elips(c, 75, 75, 50, 50); elips(c, 75, 75, 20, 20); boya(c, "#5B4A78", 7)
c.set_source_rgba(1, 1, 1, 0.5); c.set_line_width(8); c.arc(75, 75, 36, 3.5, 4.6); c.stroke()
kaydet(s, "pizza/zeytin")

s, c = yeni(150, 150)
c.move_to(14, 104); c.line_to(100, 26); c.line_to(136, 96); c.line_to(120, 128); c.line_to(26, 128); c.close_path(); boya(c, "#FFD24D", 7)
c.set_source_rgb(*rgb("#F0B02E"))
for x, y, r in ((62, 104, 10), (96, 74, 12), (106, 110, 8)):
    elips(c, x, y, r, r); c.fill()
kaydet(s, "pizza/peynir")

s, c = yeni(900, 820)                                  # fırın; cam (130, 250)-(770, 650) içi boş
yuvarlak(c, 20, 20, 860, 770, 60); boya(c, "#FF8A80", 14)
yuvarlak(c, 60, 60, 780, 120, 34); boya(c, "#FFF7EA", 10)
for i, r in enumerate(("#F2564B", "#FFC93C", "#6CC35A", "#4C9BF5")):
    elips(c, 170 + i * 187, 120, 36, 36); boya(c, r, 9)
    c.set_source_rgb(1, 1, 1); c.set_line_width(8); c.move_to(170 + i * 187, 120); c.line_to(170 + i * 187, 96); c.stroke()
yuvarlak(c, 80, 205, 740, 520, 44); boya(c, "#E4574F", 12)
yuvarlak(c, 220, 220, 460, 26, 13); boya(c, "#FFF7EA", 7)
yuvarlak(c, 130, 270, 640, 400, 40); c.set_operator(cairo.OPERATOR_CLEAR); c.fill(); c.set_operator(cairo.OPERATOR_OVER)
yuvarlak(c, 130, 270, 640, 400, 40); c.set_source_rgb(*K); c.set_line_width(12); c.stroke()
c.set_source_rgba(1, 1, 1, 0.35); c.set_line_width(26); c.move_to(190, 420); c.line_to(300, 310); c.stroke(); c.set_line_width(12); c.move_to(200, 480); c.line_to(350, 330); c.stroke()
kaydet(s, "pizza/firin")
