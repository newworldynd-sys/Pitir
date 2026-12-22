"""Parçacık, ikon ve kozmetik dokuları (cairocffi).
Kullanım: python3 efekt_ciz.py gorseller  -> gorseller/efektler, gorseller/ikonlar, gorseller/kozmetik
"""
import math
import os
import sys

import cairocffi as cairo

KOK = sys.argv[1] if len(sys.argv) > 1 else "gorseller"
KLASOR = {"elma": "ikonlar", "ay": "ikonlar", "davul": "ikonlar", "ok": "ikonlar", "disli": "ikonlar",
          "muz": "yiyecek", "havuc": "yiyecek", "sut": "yiyecek", "brokoli": "yiyecek", "kase": "mutfak",
          "kase_arka": "mutfak", "bardak": "mutfak", "bardak_sivi": "mutfak", "kasik": "mutfak"}


class _Yol:
    """f"{CIKIS}/ad.png" yazımını doğru alt klasöre yönlendirir."""
    def __format__(self, spec):
        return KOK


CIKIS = _Yol()


def _hedef(ad):
    alt = KLASOR.get(ad, "efektler")
    os.makedirs(os.path.join(KOK, alt), exist_ok=True)
    return os.path.join(KOK, alt, ad + ".png")
KONTUR = (79 / 255, 27 / 255, 4 / 255)
S = 128


def yuzey():
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, S, S)
    c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_ROUND)
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    return s, c


def boya(c, renk, kalinlik=6):
    c.set_source_rgb(*renk)
    c.fill_preserve()
    c.set_source_rgb(*KONTUR)
    c.set_line_width(kalinlik)
    c.stroke()


def parlak(c, x, y, r):
    c.arc(x, y, r, 0, 2 * math.pi)
    c.set_source_rgba(1, 1, 1, 0.85)
    c.fill()


def kalp():
    s, c = yuzey()
    c.move_to(64, 108)
    c.curve_to(18, 78, 10, 46, 30, 30)
    c.curve_to(46, 18, 60, 28, 64, 42)
    c.curve_to(68, 28, 82, 18, 98, 30)
    c.curve_to(118, 46, 110, 78, 64, 108)
    c.close_path()
    boya(c, (1.0, 0.45, 0.55))
    parlak(c, 40, 44, 7)
    s.write_to_png(_hedef("kalp"))


def yildiz():
    s, c = yuzey()
    for i in range(10):
        r = 50 if i % 2 == 0 else 22
        a = -math.pi / 2 + i * math.pi / 5
        (c.move_to if i == 0 else c.line_to)(64 + r * math.cos(a), 66 + r * math.sin(a))
    c.close_path()
    boya(c, (1.0, 0.82, 0.25))
    parlak(c, 54, 52, 5)
    s.write_to_png(_hedef("yildiz"))


def zzz():
    s, c = yuzey()
    # kalın "Z" şekli
    p = [(28, 28), (100, 28), (100, 46), (56, 88), (100, 88), (100, 104), (28, 104), (28, 86), (72, 44), (28, 44)]
    c.move_to(*p[0])
    for q in p[1:]:
        c.line_to(*q)
    c.close_path()
    boya(c, (0.75, 0.82, 1.0), 6)
    s.write_to_png(_hedef("zzz"))


def kirinti():
    s, c = yuzey()
    c.move_to(40, 50)
    c.line_to(80, 38)
    c.line_to(94, 76)
    c.line_to(62, 92)
    c.line_to(34, 78)
    c.close_path()
    boya(c, (0.98, 0.93, 0.72), 6)
    s.write_to_png(_hedef("kirinti"))


def kopuk():
    s, c = yuzey()
    c.arc(64, 64, 44, 0, 2 * math.pi)
    c.set_source_rgba(0.85, 0.95, 1.0, 0.55)
    c.fill_preserve()
    c.set_source_rgba(0.45, 0.7, 0.9, 0.9)
    c.set_line_width(5)
    c.stroke()
    c.arc(48, 46, 9, 0, 2 * math.pi)
    c.set_source_rgba(1, 1, 1, 0.95)
    c.fill()
    s.write_to_png(_hedef("kopuk"))


def bulut():
    s, c = yuzey()
    for x, y, r in ((44, 70, 26), (70, 56, 30), (92, 74, 22), (66, 82, 24)):
        c.new_sub_path()
        c.arc(x, y, r, 0, 2 * math.pi)
    c.set_source_rgb(*KONTUR)
    c.set_line_width(10)
    c.stroke_preserve()
    c.set_source_rgb(0.97, 0.97, 0.97)
    c.fill()
    s.write_to_png(_hedef("bulut"))


def unlem():
    s, c = yuzey()
    c.move_to(54, 16)
    c.line_to(74, 16)
    c.line_to(70, 80)
    c.line_to(58, 80)
    c.close_path()
    boya(c, (1.0, 0.82, 0.25))
    c.arc(64, 102, 11, 0, 2 * math.pi)
    boya(c, (1.0, 0.82, 0.25))
    s.write_to_png(_hedef("unlem"))


def elma():
    s, c = yuzey()
    c.move_to(64, 40)
    c.curve_to(40, 26, 14, 40, 18, 72)
    c.curve_to(22, 104, 48, 118, 64, 106)
    c.curve_to(80, 118, 106, 104, 110, 72)
    c.curve_to(114, 40, 88, 26, 64, 40)
    c.close_path()
    boya(c, (0.93, 0.27, 0.22))
    parlak(c, 40, 62, 8)
    c.move_to(64, 40)
    c.curve_to(62, 30, 64, 20, 70, 14)
    c.set_source_rgb(*KONTUR)
    c.set_line_width(6)
    c.stroke()
    c.move_to(70, 30)
    c.curve_to(80, 14, 98, 14, 104, 20)
    c.curve_to(96, 32, 80, 34, 70, 30)
    c.close_path()
    boya(c, (0.4, 0.75, 0.3), 5)
    s.write_to_png(_hedef("elma"))


def ay():
    """Hilal: büyük dairenin, küçük dairenin dışında kalan kısmı."""
    s, c = yuzey()
    x1, y1, r1 = 62, 66, 46
    x2, y2, r2 = 86, 46, 36
    d = math.hypot(x2 - x1, y2 - y1)
    a = (r1 * r1 - r2 * r2 + d * d) / (2 * d)
    h = math.sqrt(r1 * r1 - a * a)
    ux, uy = (x2 - x1) / d, (y2 - y1) / d
    px, py = x1 + a * ux, y1 + a * uy
    k1 = (px + h * uy, py - h * ux)
    k2 = (px - h * uy, py + h * ux)
    aci = lambda cx, cy, q: math.atan2(q[1] - cy, q[0] - cx)
    c.arc(x1, y1, r1, aci(x1, y1, k2), aci(x1, y1, k1))
    c.arc_negative(x2, y2, r2, aci(x2, y2, k1), aci(x2, y2, k2))
    c.close_path()
    boya(c, (1.0, 0.86, 0.4))
    parlak(c, 34, 74, 6)
    s.write_to_png(_hedef("ay"))


def nota():
    s, c = yuzey()
    c.move_to(70, 22)
    c.line_to(70, 88)
    c.set_source_rgb(*KONTUR)
    c.set_line_width(8)
    c.stroke()
    c.move_to(70, 22)
    c.curve_to(86, 26, 100, 36, 98, 56)
    c.curve_to(94, 44, 82, 40, 70, 40)
    c.close_path()
    boya(c, (0.55, 0.6, 1.0), 5)
    c.save()
    c.translate(54, 92)
    c.rotate(-0.4)
    c.scale(1.0, 0.75)
    c.arc(0, 0, 20, 0, 2 * math.pi)
    c.restore()
    boya(c, (0.55, 0.6, 1.0), 6)
    s.write_to_png(_hedef("nota"))


def davul():
    s, c = yuzey()
    # gövde
    c.move_to(22, 50)
    c.line_to(22, 92)
    c.curve_to(22, 112, 106, 112, 106, 92)
    c.line_to(106, 50)
    c.close_path()
    boya(c, (0.95, 0.45, 0.35))
    # zigzag ip
    c.move_to(24, 62)
    for i, x in enumerate(range(34, 106, 12)):
        c.line_to(x, 92 if i % 2 == 0 else 62)
    c.set_source_rgb(1, 0.95, 0.85)
    c.set_line_width(5)
    c.stroke()
    # üst deri
    c.save()
    c.translate(64, 50)
    c.scale(1.0, 0.32)
    c.arc(0, 0, 42, 0, 2 * math.pi)
    c.restore()
    boya(c, (1.0, 0.95, 0.85))
    # baget
    c.move_to(84, 14)
    c.line_to(60, 44)
    c.set_source_rgb(*KONTUR)
    c.set_line_width(7)
    c.stroke()
    c.arc(88, 11, 7, 0, 2 * math.pi)
    boya(c, (1.0, 0.82, 0.25), 4)
    s.write_to_png(_hedef("davul"))


def yuzey_b(w, h):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_ROUND)
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    return s, c


def muz():
    s, c = yuzey()
    c.move_to(22, 40)
    c.curve_to(30, 92, 76, 116, 112, 86)
    c.curve_to(96, 92, 58, 86, 40, 34)
    c.close_path()
    boya(c, (1.0, 0.86, 0.3))
    c.move_to(22, 40)
    c.line_to(20, 26)
    c.set_source_rgb(*KONTUR)
    c.set_line_width(8)
    c.stroke()
    s.write_to_png(_hedef("muz"))


def havuc():
    s, c = yuzey()
    c.move_to(46, 36)
    c.curve_to(52, 30, 84, 30, 90, 38)
    c.curve_to(88, 66, 74, 98, 66, 118)
    c.curve_to(58, 98, 46, 66, 46, 36)
    c.close_path()
    boya(c, (1.0, 0.55, 0.2))
    for x0, x1 in ((58, 46), (68, 68), (78, 90)):
        c.move_to(x0, 34)
        c.curve_to(x0, 22, x1, 14, x1, 8)
        c.set_source_rgb(*KONTUR)
        c.set_line_width(12)
        c.stroke_preserve()
        c.set_source_rgb(0.4, 0.75, 0.3)
        c.set_line_width(6)
        c.stroke()
    for y in (52, 70, 88):
        c.move_to(54 + (y - 52) * 0.12, y)
        c.line_to(64, y + 2)
        c.set_source_rgba(*KONTUR, 0.6)
        c.set_line_width(3)
        c.stroke()
    s.write_to_png(_hedef("havuc"))


def sut():
    s, c = yuzey()
    c.move_to(36, 44)
    c.line_to(52, 22)
    c.line_to(76, 22)
    c.line_to(92, 44)
    c.line_to(92, 116)
    c.line_to(36, 116)
    c.close_path()
    boya(c, (0.97, 0.97, 1.0))
    c.rectangle(36, 60, 56, 32)
    boya(c, (0.45, 0.65, 0.95), 5)
    parlak(c, 50, 104, 4)
    s.write_to_png(_hedef("sut"))


def brokoli():
    s, c = yuzey()
    c.move_to(54, 70)
    c.line_to(50, 116)
    c.line_to(78, 116)
    c.line_to(74, 70)
    c.close_path()
    boya(c, (0.6, 0.82, 0.45))
    for x, y, r in ((40, 56, 22), (64, 40, 26), (88, 56, 22), (64, 66, 20)):
        c.new_sub_path()
        c.arc(x, y, r, 0, 2 * math.pi)
    c.set_source_rgb(*KONTUR)
    c.set_line_width(10)
    c.stroke_preserve()
    c.set_source_rgb(0.3, 0.68, 0.3)
    c.fill()
    for x, y in ((54, 36), (76, 50), (40, 60)):
        c.arc(x, y, 4, 0, 2 * math.pi)
        c.set_source_rgba(0.2, 0.5, 0.2, 0.8)
        c.fill()
    s.write_to_png(_hedef("brokoli"))


def kase():
    """Kase ön yüzü (malzemelerin önünde çizilir) ve arka kenarı (arkada). 300x170."""
    s, c = yuzey_b(300, 170)
    c.save()
    c.translate(150, 40)
    c.scale(1.0, 0.25)
    c.arc(0, 0, 132, 0, 2 * math.pi)
    c.restore()
    boya(c, (0.85, 0.93, 1.0), 7)
    s.write_to_png(_hedef("kase_arka"))
    s, c = yuzey_b(300, 170)
    c.move_to(18, 40)
    c.curve_to(22, 120, 80, 160, 150, 160)
    c.curve_to(220, 160, 278, 120, 282, 40)
    c.curve_to(240, 68, 60, 68, 18, 40)
    c.close_path()
    boya(c, (0.55, 0.78, 0.98), 7)
    c.move_to(60, 100)
    c.curve_to(100, 118, 200, 118, 240, 100)
    c.set_source_rgba(1, 1, 1, 0.6)
    c.set_line_width(6)
    c.stroke()
    parlak(c, 70, 84, 7)
    s.write_to_png(_hedef("kase"))


def bardak():
    """Bardak çerçevesi ve sıvı maskesi (sıvı beyaz çizilir, oyunda renklendirilir). 128x160."""
    def govde(c):
        c.move_to(26, 24)
        c.line_to(102, 24)
        c.line_to(92, 148)
        c.line_to(36, 148)
        c.close_path()
    s, c = yuzey_b(128, 160)
    c.move_to(31, 62)
    c.line_to(97, 62)
    c.line_to(92, 148)
    c.line_to(36, 148)
    c.close_path()
    c.set_source_rgb(1, 1, 1)
    c.fill()
    s.write_to_png(_hedef("bardak_sivi"))
    s, c = yuzey_b(128, 160)
    govde(c)
    c.set_source_rgba(1, 1, 1, 0.25)
    c.fill_preserve()
    c.set_source_rgb(*KONTUR)
    c.set_line_width(6)
    c.stroke()
    c.move_to(40, 40)
    c.line_to(44, 130)
    c.set_source_rgba(1, 1, 1, 0.8)
    c.set_line_width(5)
    c.stroke()
    # pipet
    c.move_to(80, 70)
    c.line_to(96, 6)
    c.set_source_rgb(*KONTUR)
    c.set_line_width(11)
    c.stroke()
    c.move_to(80, 70)
    c.line_to(96, 6)
    c.set_source_rgb(1.0, 0.5, 0.6)
    c.set_line_width(5)
    c.stroke()
    s.write_to_png(_hedef("bardak"))


def kasik():
    s, c = yuzey_b(64, 200)
    c.move_to(32, 196)
    c.line_to(32, 70)
    c.set_source_rgb(*KONTUR)
    c.set_line_width(16)
    c.stroke()
    c.move_to(32, 196)
    c.line_to(32, 70)
    c.set_source_rgb(0.85, 0.6, 0.35)
    c.set_line_width(9)
    c.stroke()
    c.save()
    c.translate(32, 40)
    c.scale(0.7, 1.0)
    c.arc(0, 0, 32, 0, 2 * math.pi)
    c.restore()
    boya(c, (0.85, 0.6, 0.35), 6)
    s.write_to_png(_hedef("kasik"))


def ok():
    s, c = yuzey()
    c.move_to(40, 26)
    c.line_to(96, 64)
    c.line_to(40, 102)
    c.line_to(40, 80)
    c.line_to(16, 80)
    c.line_to(16, 48)
    c.line_to(40, 48)
    c.close_path()
    boya(c, (1.0, 0.95, 0.85), 7)
    s.write_to_png(_hedef("ok"))


def disli():
    s, c = yuzey()
    dis = 8
    for i in range(dis * 2):
        a0 = i * math.pi / dis
        r = 52 if i % 2 == 0 else 40
        for a in (a0 - 0.12, a0 + 0.12):
            (c.move_to if i == 0 and a == a0 - 0.12 else c.line_to)(64 + r * math.cos(a), 64 + r * math.sin(a))
    c.close_path()
    c.new_sub_path()
    c.arc_negative(64, 64, 16, 2 * math.pi, 0)
    boya(c, (0.75, 0.75, 0.8), 6)
    s.write_to_png(_hedef("disli"))


for f in (kalp, yildiz, zzz, kirinti, kopuk, bulut, unlem, elma, ay, nota, davul,
          muz, havuc, sut, brokoli, kase, bardak, kasik, ok, disli):
    f()
print("dokular yazıldı:", KOK)
