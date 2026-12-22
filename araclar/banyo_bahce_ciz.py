"""Banyo, bahçe ve albüm için yer tutucu görseller (cairocffi), oyunun düz renk + kahve kontur stilinde.
Codex'ten gerçekleri gelince aynı adla değiştirilir (belgeler/URETIM_LISTESI.md).
Kullanım: python3 banyo_bahce_ciz.py gorseller
Yerleşim: Pıtır'ın ayakları x=540, y=1610. Küvet iki parçadır: arka kenar arka planda,
ön yüz (kuvet_on.png) oyunda Pıtır'ın önünde durur; Pıtır küvetin içindeymiş gibi görünür.
"""
import math
import os
import sys

import cairocffi as cairo

KOK = sys.argv[1] if len(sys.argv) > 1 else "gorseller"
K = (79 / 255, 27 / 255, 4 / 255)
P2 = 2 * math.pi


def renk(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def yeni(w, h, saydam=True):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32 if saydam else cairo.FORMAT_RGB24, w, h)
    c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_ROUND)
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    return s, c


def kaydet(s, yol):
    yol = os.path.join(KOK, yol)
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    s.write_to_png(yol)


def boya(c, dolgu, kal=6):
    c.set_source_rgb(*(renk(dolgu) if isinstance(dolgu, str) else dolgu))
    c.fill_preserve()
    c.set_source_rgb(*K)
    c.set_line_width(kal)
    c.stroke()


def dolgu(c, r, a=1.0):
    c.set_source_rgba(*renk(r), a)
    c.fill()


def cizgi(c, kal=6, a=1.0):
    c.set_source_rgba(*K, a)
    c.set_line_width(kal)
    c.stroke()


def elips(c, x, y, rx, ry):
    c.save()
    c.translate(x, y)
    c.scale(rx, ry)
    c.new_sub_path()
    c.arc(0, 0, 1, 0, P2)
    c.restore()


def kutu(c, x, y, w, h, r):
    c.new_sub_path()
    c.arc(x + w - r, y + r, r, -math.pi / 2, 0)
    c.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    c.arc(x + r, y + h - r, r, math.pi / 2, math.pi)
    c.arc(x + r, y + r, r, math.pi, 1.5 * math.pi)
    c.close_path()


def parlak(c, x, y, r):
    c.arc(x, y, r, 0, P2)
    c.set_source_rgba(1, 1, 1, 0.85)
    c.fill()


# ---------------------------------------------------------------- odalar

def banyo():
    s, c = yeni(1080, 1920, False)
    c.rectangle(0, 0, 1080, 1300)
    dolgu(c, "#cdebf2")
    # alt duvar fayansları
    c.rectangle(0, 700, 1080, 600)
    dolgu(c, "#e8f7fa")
    for y in range(700, 1300, 100):
        c.move_to(0, y); c.line_to(1080, y)
    for x in range(0, 1081, 108):
        c.move_to(x, 700); c.line_to(x, 1300)
    cizgi(c, 3, 0.16)
    c.rectangle(-10, 684, 1100, 24)
    boya(c, "#f7a8a8", 5)
    # zemin
    c.rectangle(0, 1300, 1080, 620)
    dolgu(c, "#f3d9c4")
    for y in range(1300, 1920, 124):
        c.move_to(0, y); c.line_to(1080, y)
    for x in range(-60, 1140, 180):
        c.move_to(x, 1300); c.line_to(x + (x - 540) * 0.5, 1920)
    cizgi(c, 3, 0.2)
    c.rectangle(-10, 1286, 1100, 24)
    boya(c, "#e39a6d", 5)
    # pencere (yuvarlak)
    c.arc(540, 380, 150, 0, P2)
    boya(c, "#a9dcf5", 14)
    c.move_to(540, 230); c.line_to(540, 530)
    c.move_to(390, 380); c.line_to(690, 380)
    cizgi(c, 8)
    for x, y, r in ((470, 330, 26), (500, 318, 32), (534, 332, 24)):
        c.arc(x, y, r, 0, P2)
        dolgu(c, "#ffffff")
    # ayna ve lavabo (sol)
    kutu(c, 60, 740, 230, 280, 100)
    boya(c, "#ffcf9a", 7)
    kutu(c, 82, 762, 186, 236, 84)
    boya(c, "#dff4fb", 5)
    c.move_to(120, 880); c.line_to(170, 800)
    c.set_source_rgba(1, 1, 1, 0.9); c.set_line_width(10); c.stroke()
    c.rectangle(140, 1170, 70, 150)
    boya(c, "#ffffff")
    c.move_to(50, 1110)
    c.curve_to(60, 1200, 290, 1200, 300, 1110)
    c.close_path()
    boya(c, "#ffffff", 7)
    c.move_to(175, 1110); c.line_to(175, 1070); c.line_to(210, 1070)
    c.set_source_rgb(*K); c.set_line_width(18); c.stroke_preserve()
    c.set_source_rgb(*renk("#c9d3da")); c.set_line_width(9); c.stroke()
    # havlu askısı (sağ)
    c.move_to(800, 800); c.line_to(1010, 800)
    cizgi(c, 12)
    c.rectangle(830, 800, 150, 200)
    boya(c, "#b9ead2")
    c.rectangle(830, 950, 150, 20)
    dolgu(c, "#ffffff", 0.8)
    # paspas + küvetin arka kenarı (ön yüz ayrı)
    elips(c, 540, 1700, 500, 120)
    boya(c, "#f6b3a3", 7)
    elips(c, 540, 1440, 400, 62)
    boya(c, "#ffffff", 8)
    elips(c, 540, 1446, 360, 46)
    boya(c, "#a9dcf5", 5)
    kaydet(s, "odalar/banyo.png")


def bahce():
    s, c = yeni(1080, 1920, False)
    c.rectangle(0, 0, 1080, 1920)
    dolgu(c, "#bfe8fa")
    c.arc(900, 220, 86, 0, P2)
    boya(c, "#ffd95a", 7)
    for x, y, o in ((220, 260, 1.0), (640, 420, 0.8), (930, 560, 0.6)):
        for dx, dy, r in ((-70, 10, 46), (-20, -18, 60), (44, 0, 52), (0, 26, 44)):
            c.arc(x + dx * o, y + dy * o, r * o, 0, P2)
            dolgu(c, "#ffffff")
    # uzak tepeler
    elips(c, 260, 1230, 480, 230); dolgu(c, "#b4e09a")
    elips(c, 900, 1250, 460, 210); dolgu(c, "#a3d78a")
    # çit
    for x in range(-20, 1100, 90):
        c.move_to(x, 1210); c.line_to(x, 1040); c.line_to(x + 28, 1010); c.line_to(x + 56, 1040); c.line_to(x + 56, 1210)
        c.close_path()
        boya(c, "#fff3e2", 5)
    c.rectangle(-10, 1090, 1100, 26)
    boya(c, "#fff3e2", 5)
    # çim
    c.move_to(0, 1190)
    c.curve_to(300, 1150, 760, 1220, 1080, 1180)
    c.line_to(1080, 1920); c.line_to(0, 1920); c.close_path()
    boya(c, "#93d077", 6)
    elips(c, 540, 1650, 470, 170); dolgu(c, "#a9dd8d")
    # ağaç ve salıncak (sol)
    c.move_to(60, 1300); c.curve_to(90, 1100, 80, 900, 60, 700); c.line_to(150, 700)
    c.curve_to(150, 900, 160, 1100, 190, 1300); c.close_path()
    boya(c, "#b97f54", 7)
    c.move_to(120, 760); c.curve_to(200, 700, 280, 700, 350, 720)
    c.set_source_rgb(*K); c.set_line_width(34); c.stroke_preserve()
    c.set_source_rgb(*renk("#b97f54")); c.set_line_width(22); c.stroke()
    for kal, r_ek, d in ((None, 6, None), ("#6fbf5b", 0, 1)):
        for x, y, r in ((30, 640, 120), (150, 560, 140), (280, 640, 110), (120, 700, 110)):
            c.new_sub_path(); c.arc(x, y, r + r_ek, 0, P2)
        if kal is None:
            c.set_source_rgb(*K); c.fill()
        else:
            dolgu(c, kal)
    for x, y in ((80, 580), (200, 520), (250, 650)):
        c.arc(x, y, 16, 0, P2); boya(c, "#f0564a", 4)
    c.move_to(260, 725); c.line_to(262, 1080)
    c.move_to(340, 725); c.line_to(338, 1080)
    cizgi(c, 6)
    kutu(c, 240, 1070, 120, 26, 8)
    boya(c, "#e39a6d", 5)
    # çimen tutamları ve küçük çiçekler
    for x, y in ((420, 1290), (760, 1270), (900, 1400), (330, 1420), (680, 1390), (60, 1480), (1010, 1290)):
        for d in (-10, 0, 10):
            c.move_to(x + d, y); c.line_to(x + d * 1.8, y - 24)
        c.set_source_rgb(*renk("#5fa84a")); c.set_line_width(5); c.stroke()
    for x, y, r in ((480, 1330, "#ff9fb2"), (820, 1330, "#fff27a"), (390, 1360, "#ffffff"), (720, 1300, "#ff9fb2")):
        for a in range(5):
            c.arc(x + 11 * math.cos(a * P2 / 5), y + 11 * math.sin(a * P2 / 5), 8, 0, P2)
            dolgu(c, r)
        c.arc(x, y, 6, 0, P2); dolgu(c, "#ffb52e")
    kaydet(s, "odalar/bahce.png")


# ---------------------------------------------------------------- banyo eşyaları

def kuvet_on():
    s, c = yeni(880, 330)
    c.move_to(40, 40)
    c.curve_to(60, 230, 130, 290, 240, 290)
    c.line_to(640, 290)
    c.curve_to(750, 290, 820, 230, 840, 40)
    c.curve_to(700, 108, 180, 108, 40, 40)
    c.close_path()
    boya(c, "#ffffff", 8)
    for x in (210, 670):
        elips(c, x, 304, 34, 18); boya(c, "#ffcf6a", 6)
    c.move_to(110, 130); c.curve_to(130, 210, 180, 245, 240, 250)
    c.set_source_rgba(*renk("#cdebf2"), 1); c.set_line_width(16); c.stroke()
    kaydet(s, "banyo/kuvet_on.png")


def sabun():
    s, c = yeni(256, 256)
    kutu(c, 40, 92, 176, 104, 44); boya(c, "#ffb3c7", 9)
    kutu(c, 74, 118, 108, 48, 22); c.set_source_rgba(1, 1, 1, 0.5); c.fill()
    for x, y, r in ((70, 66, 22), (112, 48, 15), (186, 62, 26)):
        c.arc(x, y, r, 0, P2); c.set_source_rgba(0.9, 0.97, 1, 0.95); c.fill_preserve()
        c.set_source_rgb(*renk("#7fb8dc")); c.set_line_width(5); c.stroke()
    kaydet(s, "banyo/sabun.png")


def dus():
    s, c = yeni(256, 256)
    c.move_to(226, 40); c.curve_to(190, 30, 150, 50, 128, 96)
    c.set_source_rgb(*K); c.set_line_width(34); c.stroke_preserve()
    c.set_source_rgb(*renk("#c9d3da")); c.set_line_width(18); c.stroke()
    c.move_to(50, 150); c.curve_to(56, 96, 190, 84, 200, 140); c.close_path()
    boya(c, "#c9d3da", 9)
    for i, x in enumerate((74, 112, 150, 184)):
        c.move_to(x, 170 + (i % 2) * 14); c.line_to(x - 6, 206 + (i % 2) * 14)
    c.set_source_rgb(*renk("#5bb4e6")); c.set_line_width(12); c.stroke()
    kaydet(s, "banyo/dus.png")


def havlu():
    s, c = yeni(256, 256)
    for i, r in enumerate(("#8fd9b6", "#b9ead2", "#8fd9b6")):
        kutu(c, 40, 156 - i * 42, 176, 48, 22); boya(c, r, 8)
    kutu(c, 60, 84, 136, 10, 5); dolgu(c, "#ffffff", 0.9)
    kaydet(s, "banyo/havlu.png")


def ordek():
    s, c = yeni(256, 256)
    c.move_to(44, 150); c.curve_to(40, 220, 200, 226, 220, 150)
    c.curve_to(228, 120, 214, 112, 196, 134); c.curve_to(170, 146, 146, 140, 138, 128); c.close_path()
    boya(c, "#ffd54a", 9)
    c.arc(100, 96, 50, 0, P2); boya(c, "#ffd54a", 9)
    c.move_to(140, 160); c.curve_to(150, 190, 184, 186, 190, 156)
    cizgi(c, 6, 0.7)
    c.move_to(56, 96); c.line_to(18, 110); c.line_to(58, 122); c.close_path()
    boya(c, "#ff9a3d", 7)
    c.arc(88, 84, 9, 0, P2); c.set_source_rgb(*K); c.fill()
    parlak(c, 116, 70, 8)
    kaydet(s, "banyo/ordek.png")


# ---------------------------------------------------------------- bahçe eşyaları

def _saksi_yolu(c):
    c.move_to(46, 84); c.line_to(210, 84); c.line_to(186, 236); c.line_to(70, 236); c.close_path()
    kutu(c, 30, 48, 196, 44, 12)


def saksi():
    s, c = yeni(256, 256)       # dolgu (beyaz; oyunda boyanır)
    _saksi_yolu(c); c.set_source_rgb(1, 1, 1); c.fill()
    kaydet(s, "bahce/saksi_dolgu.png")
    s, c = yeni(256, 256)       # kontur + parıltı
    c.move_to(46, 90); c.line_to(210, 90); c.line_to(186, 236); c.line_to(70, 236); c.close_path()
    cizgi(c, 9)
    kutu(c, 30, 48, 196, 44, 12); cizgi(c, 9)
    c.move_to(76, 112); c.line_to(88, 200)
    c.set_source_rgba(1, 1, 1, 0.6); c.set_line_width(9); c.stroke()
    kaydet(s, "bahce/saksi_cizgi.png")


def _toprak(c):
    elips(c, 128, 300, 84, 16); boya(c, "#8a5a3a", 6)


def _yaprak(c, x, y, a, b=1.0, r="#6fbf5b"):
    c.save(); c.translate(x, y); c.rotate(a); c.scale(b, b)
    c.move_to(0, 0); c.curve_to(24, -30, 24, -66, 0, -84); c.curve_to(-24, -66, -24, -30, 0, 0)
    c.restore(); boya(c, r, 6)


def _sap(c, y0, y1):
    c.move_to(128, y0); c.line_to(128, y1)
    c.set_source_rgb(*K); c.set_line_width(16); c.stroke_preserve()
    c.set_source_rgb(*renk("#6fbf5b")); c.set_line_width(8); c.stroke()


def bitkiler():
    """256x320; alt orta (128, 300) saksının ağzına oturur."""
    s, c = yeni(256, 320); _toprak(c)
    for x in (100, 130, 158):
        elips(c, x, 296, 7, 5); dolgu(c, "#f3d9a4")
    kaydet(s, "bahce/ekili.png")
    s, c = yeni(256, 320); _toprak(c); _sap(c, 298, 236)
    _yaprak(c, 128, 240, -0.9, 0.62); _yaprak(c, 128, 240, 0.9, 0.62)
    kaydet(s, "bahce/filiz_1.png")
    s, c = yeni(256, 320); _toprak(c); _sap(c, 298, 160)
    for y, b in ((262, 0.8), (218, 0.7)):
        _yaprak(c, 128, y, -1.1, b); _yaprak(c, 128, y, 1.1, b)
    elips(c, 128, 138, 24, 32); boya(c, "#ff9fb2", 7)
    _yaprak(c, 128, 172, -0.5, 0.4); _yaprak(c, 128, 172, 0.5, 0.4)
    kaydet(s, "bahce/filiz_2.png")
    s, c = yeni(256, 320); _toprak(c); _sap(c, 298, 120)
    for y, b in ((264, 0.85), (214, 0.75)):
        _yaprak(c, 128, y, -1.1, b); _yaprak(c, 128, y, 1.1, b)
    for i in range(6):
        a = i * P2 / 6
        elips(c, 128 + 44 * math.cos(a), 92 + 44 * math.sin(a), 32, 32); boya(c, "#ff8fab", 7)
    c.arc(128, 92, 28, 0, P2); boya(c, "#ffd54a", 7)
    parlak(c, 120, 84, 6)
    kaydet(s, "bahce/cicek.png")


def sulama():
    s, c = yeni(256, 256)
    c.arc(92, 118, 54, math.pi * 0.75, math.pi * 1.9)
    c.set_source_rgb(*K); c.set_line_width(26); c.stroke_preserve()
    c.set_source_rgb(*renk("#7fc4ee")); c.set_line_width(12); c.stroke()
    c.move_to(150, 190); c.line_to(214, 104); c.line_to(232, 118); c.line_to(166, 214); c.close_path()
    boya(c, "#7fc4ee", 8)
    elips(c, 224, 104, 24, 14); boya(c, "#a9dcf5", 7)
    c.move_to(52, 112); c.line_to(162, 112); c.line_to(172, 224); c.line_to(44, 224); c.close_path()
    boya(c, "#7fc4ee", 9)
    parlak(c, 74, 140, 9)
    kaydet(s, "bahce/sulama_kabi.png")


def tohum():
    s, c = yeni(256, 256)
    kutu(c, 62, 34, 132, 190, 14); boya(c, "#fff3e2", 9)
    c.rectangle(62, 60, 132, 22); boya(c, "#93d077", 6)
    for i in range(6):
        a = i * P2 / 6
        c.arc(128 + 22 * math.cos(a), 146 + 22 * math.sin(a), 15, 0, P2); boya(c, "#ff8fab", 5)
    c.arc(128, 146, 14, 0, P2); boya(c, "#ffd54a", 5)
    kaydet(s, "bahce/tohum.png")


def kelebek():
    for no, en in ((1, 1.0), (2, 0.45)):
        s, c = yeni(256, 256)
        for yon in (-1, 1):
            c.save(); c.translate(128, 128); c.scale(yon * en, 1)
            elips(c, 52, -36, 48, 46); c.restore(); boya(c, "#ff9fcf", 8)
            c.save(); c.translate(128, 128); c.scale(yon * en, 1)
            elips(c, 42, 44, 34, 34); c.restore(); boya(c, "#ffe07a", 8)
        elips(c, 128, 130, 11, 50); boya(c, "#7a4a2c", 5)
        for yon in (-1, 1):
            c.move_to(128, 84); c.curve_to(128 + 8 * yon, 60, 128 + 20 * yon, 52, 128 + 28 * yon, 50)
        cizgi(c, 6)
        kaydet(s, f"bahce/kelebek_{no}.png")


def ruzgar_gulu():
    s, c = yeni(256, 256)
    for i, r in enumerate(("#ff8f8f", "#ffd54a", "#8fd9b6", "#8fc4f5")):
        c.save(); c.translate(128, 128); c.rotate(i * math.pi / 2)
        c.move_to(0, 0); c.line_to(0, -108); c.curve_to(60, -100, 74, -50, 0, 0)
        c.restore(); boya(c, r, 8)
    c.arc(128, 128, 14, 0, P2); boya(c, "#ffffff", 6)
    kaydet(s, "bahce/ruzgar_gulu.png")
    s, c = yeni(32, 320)
    kutu(c, 8, 4, 16, 312, 7); boya(c, "#d9a06d", 5)
    kaydet(s, "bahce/ruzgar_cubuk.png")


# ---------------------------------------------------------------- ikon ve efekt

def ikonlar():
    s, c = yeni(256, 256)       # palet
    c.move_to(128, 40); c.curve_to(226, 40, 238, 130, 214, 160); c.curve_to(190, 180, 160, 150, 150, 186)
    c.curve_to(150, 226, 110, 220, 80, 206); c.curve_to(8, 168, 26, 40, 128, 40); c.close_path()
    boya(c, "#f1c79a", 9)
    for x, y, r in ((84, 92, "#ff8f8f"), (128, 74, "#ffd54a"), (174, 88, "#8fd9b6"), (190, 130, "#8fc4f5"), (72, 142, "#c9a4f0")):
        c.arc(x, y, 17, 0, P2); boya(c, r, 5)
    kaydet(s, "ikonlar/boya.png")
    s, c = yeni(256, 256)       # albüm
    kutu(c, 44, 34, 172, 190, 18); boya(c, "#c98fe0", 9)
    c.rectangle(44, 34, 28, 190); boya(c, "#a970c4", 7)
    c.move_to(144, 168); c.curve_to(92, 132, 96, 92, 122, 92); c.curve_to(136, 92, 144, 104, 144, 112)
    c.curve_to(144, 104, 152, 92, 166, 92); c.curve_to(192, 92, 196, 132, 144, 168); c.close_path()
    boya(c, "#ff8fab", 7)
    kaydet(s, "ikonlar/album.png")
    s, c = yeni(256, 256)       # kapat
    for a, b in (((70, 70), (186, 186)), ((186, 70), (70, 186))):
        c.move_to(*a); c.line_to(*b)
    c.set_source_rgb(*K); c.set_line_width(48); c.stroke_preserve()
    c.set_source_rgb(*renk("#ff8f8f")); c.set_line_width(30); c.stroke()
    kaydet(s, "ikonlar/kapat.png")
    s, c = yeni(128, 128)       # çamur lekesi (konturu yumuşak: karakterin üstünde durur)
    for x, y, r in ((56, 62, 32), (84, 56, 22), (74, 84, 22), (38, 82, 14), (100, 82, 9)):
        c.new_sub_path(); c.arc(x, y, r, 0, P2)
    c.set_source_rgb(*renk("#7a4a2c")); c.fill()
    c.arc(50, 52, 8, 0, P2); c.set_source_rgba(1, 1, 1, 0.25); c.fill()
    kaydet(s, "efektler/camur.png")
    s, c = yeni(128, 128)       # çimen çiçeği: sap ve boyanabilir taç ayrı
    c.move_to(64, 122); c.curve_to(70, 100, 60, 80, 64, 56)
    c.set_source_rgb(*K); c.set_line_width(12); c.stroke_preserve()
    c.set_source_rgb(*renk("#5fa84a")); c.set_line_width(6); c.stroke()
    kaydet(s, "efektler/cimen_sap.png")
    s, c = yeni(128, 128)
    for i in range(5):
        a = i * P2 / 5 - 0.3
        c.arc(64 + 20 * math.cos(a), 42 + 20 * math.sin(a), 16, 0, P2); boya(c, "#ffffff", 5)
    c.arc(64, 42, 12, 0, P2); boya(c, "#fff0b0", 5)
    kaydet(s, "efektler/cimen_tac.png")
    s, c = yeni(128, 128)       # su damlası
    c.move_to(64, 16); c.curve_to(76, 48, 98, 64, 98, 82); c.curve_to(98, 124, 30, 124, 30, 82)
    c.curve_to(30, 64, 52, 48, 64, 16); c.close_path()
    c.set_source_rgb(*renk("#7fcaf2")); c.fill_preserve()
    c.set_source_rgb(*renk("#3f8fc4")); c.set_line_width(6); c.stroke()
    parlak(c, 52, 84, 8)
    kaydet(s, "efektler/damla.png")
    s, c = yeni(128, 128)       # beyaz köpük topağı
    for x, y, r in ((46, 72, 28), (78, 58, 32), (88, 86, 24), (58, 92, 22)):
        c.new_sub_path(); c.arc(x, y, r, 0, P2)
    c.set_source_rgb(*renk("#8fc3df")); c.set_line_width(10); c.stroke_preserve()
    c.set_source_rgb(1, 1, 1); c.fill()
    kaydet(s, "efektler/kopuk_topak.png")


for f in (banyo, bahce, kuvet_on, sabun, dus, havlu, ordek, saksi, bitkiler, sulama, tohum, kelebek, ruzgar_gulu, ikonlar):
    f()
print("banyo ve bahçe görselleri yazıldı:", KOK)
