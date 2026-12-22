"""Yer tutucu mutfak arka planı (1080x1920), yatak odasıyla aynı düz renk + kahve kontur stilinde.
Codex'le gerçek mutfak üretilince gorseller/odalar/mutfak.png aynı adla değiştirilir.
Yerleşim kuralları (oyun kodu bunlara göre konumlanır):
  - Pıtır'ın ayakları x=540, y=1610 (halının ortası)
  - Tezgâh solda, üst yüzeyi y=1180; kase x=175 civarında durur
  - Raf sağ duvarda, üst yüzeyi y=780; x=740..1050 arası 3 bardak yeri
Kullanım: python3 mutfak_ciz.py gorseller/odalar/mutfak.png
"""
import math
import sys

import cairocffi as cairo

W, H = 1080, 1920
K = (79 / 255, 27 / 255, 4 / 255)


def renk(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def boya(c, dolgu, kal=6):
    c.set_source_rgb(*dolgu)
    c.fill_preserve()
    c.set_source_rgb(*K)
    c.set_line_width(kal)
    c.stroke()


def yuvarlak_dikdortgen(c, x, y, w, h, r):
    c.new_sub_path()
    c.arc(x + w - r, y + r, r, -math.pi / 2, 0)
    c.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    c.arc(x + r, y + h - r, r, math.pi / 2, math.pi)
    c.arc(x + r, y + r, r, math.pi, 3 * math.pi / 2)
    c.close_path()


def ciz(yol):
    s = cairo.ImageSurface(cairo.FORMAT_RGB24, W, H)
    c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_ROUND)
    c.set_line_cap(cairo.LINE_CAP_ROUND)

    # duvar (sıcak şeftali) ve hafif ışık hüzmesi
    c.rectangle(0, 0, W, 1240)
    c.set_source_rgb(*renk("#fbd3b3"))
    c.fill()
    c.move_to(420, 150)
    c.line_to(660, 150)
    c.line_to(900, 1240)
    c.line_to(180, 1240)
    c.close_path()
    c.set_source_rgba(1, 1, 0.9, 0.18)
    c.fill()

    # zemin tahtaları
    c.rectangle(0, 1240, W, H - 1240)
    c.set_source_rgb(*renk("#eab88a"))
    c.fill()
    for i, y in enumerate(range(1240, H, 110)):
        c.move_to(0, y)
        c.line_to(W, y)
        for x in range((i % 2) * 180, W, 360):
            c.move_to(x, y)
            c.line_to(x, min(y + 110, H))
    c.set_source_rgba(*K, 0.25)
    c.set_line_width(3)
    c.stroke()
    # süpürgelik
    c.rectangle(0, 1222, W, 26)
    boya(c, renk("#e39a6d"), 5)

    # pencere
    yuvarlak_dikdortgen(c, 400, 260, 300, 340, 20)
    boya(c, renk("#a9dcf5"), 8)
    c.move_to(550, 260)
    c.line_to(550, 600)
    c.move_to(400, 430)
    c.line_to(700, 430)
    c.set_source_rgb(*K)
    c.set_line_width(8)
    c.stroke()
    c.arc(640, 330, 34, 0, 2 * math.pi)
    c.set_source_rgb(*renk("#ffd54a"))
    c.fill()
    for x, y, r in ((470, 560, 46), (530, 580, 40), (640, 570, 50)):
        c.arc(x, y, r, math.pi, 2 * math.pi)
        c.set_source_rgb(*renk("#8fd07a"))
        c.fill()
    # perdeler
    for x0, yon in ((372, 1), (728, -1)):
        c.move_to(x0, 240)
        c.curve_to(x0 + 60 * yon, 360, x0 + 20 * yon, 520, x0 + 70 * yon, 640)
        c.line_to(x0 - 20 * yon, 640)
        c.curve_to(x0 - 40 * yon, 500, x0 - 10 * yon, 380, x0 - 30 * yon, 240)
        c.close_path()
        boya(c, renk("#f7a8a8"), 6)
    c.rectangle(340, 228, 420, 20)
    boya(c, renk("#d98b5a"), 6)

    # sarkan lamba
    c.move_to(540, 0)
    c.line_to(540, 90)
    c.set_source_rgb(*K)
    c.set_line_width(6)
    c.stroke()
    c.move_to(470, 150)
    c.curve_to(470, 90, 610, 90, 610, 150)
    c.close_path()
    boya(c, renk("#ffcf6a"))

    # tezgâh arkası fayanslar (sol)
    c.rectangle(0, 880, 430, 300)
    c.set_source_rgb(*renk("#fff2e4"))
    c.fill()
    for y in range(880, 1180, 60):
        c.move_to(0, y)
        c.line_to(430, y)
    for x in range(60, 430, 60):
        c.move_to(x, 880)
        c.line_to(x, 1180)
    c.set_source_rgba(*K, 0.18)
    c.set_line_width(3)
    c.stroke()

    # üst dolap (sol)
    yuvarlak_dikdortgen(c, 20, 560, 380, 260, 18)
    boya(c, renk("#f4b183"))
    for x in (30, 214):
        yuvarlak_dikdortgen(c, x, 576, 166, 228, 12)
        boya(c, renk("#f8c49c"), 5)
        c.arc(x + (140 if x == 30 else 26), 700, 9, 0, 2 * math.pi)
        boya(c, renk("#ffd54a"), 4)

    # tezgâh ve alt dolaplar
    c.rectangle(-10, 1180, 450, 40)
    boya(c, renk("#c9895a"))
    c.rectangle(0, 1220, 420, 300)
    boya(c, renk("#f4b183"))
    for x in (16, 220):
        yuvarlak_dikdortgen(c, x, 1240, 186, 260, 12)
        boya(c, renk("#f8c49c"), 5)
        c.rectangle(x + 70, 1262, 46, 12)
        boya(c, renk("#ffd54a"), 4)

    # raf (sağ duvar) – bardaklar oyunda üstüne konur
    c.rectangle(720, 780, 360, 28)
    boya(c, renk("#c9895a"))
    for x in (760, 1040):
        c.move_to(x, 808)
        c.line_to(x, 860)
        c.line_to(x - 30, 808)
        c.set_source_rgb(*K)
        c.set_line_width(6)
        c.stroke()

    # duvar saati yerine güler yüzlü tabak
    c.arc(900, 420, 90, 0, 2 * math.pi)
    boya(c, renk("#ffffff"))
    c.arc(900, 420, 66, 0, 2 * math.pi)
    c.set_source_rgba(*renk("#9fd3f0"), 0.6)
    c.fill()
    c.arc(900, 430, 34, 0.2, math.pi - 0.2)
    c.set_source_rgb(*K)
    c.set_line_width(6)
    c.stroke()
    for dx in (-22, 22):
        c.arc(900 + dx, 404, 7, 0, 2 * math.pi)
        c.fill()

    # sağda saksı bitkisi (zeminde)
    c.move_to(900, 1180)
    c.line_to(1040, 1180)
    c.line_to(1020, 1330)
    c.line_to(920, 1330)
    c.close_path()
    boya(c, renk("#f7d0c2"))
    for a in (-0.9, -0.4, 0.1, 0.6, 1.1):
        c.save()
        c.translate(970, 1180)
        c.rotate(a)
        c.move_to(0, 0)
        c.curve_to(-40, -80, -10, -170, 0, -190)
        c.curve_to(10, -170, 40, -80, 0, 0)
        c.restore()
        boya(c, renk("#7cc46a"), 5)

    # halı (yatak odasıyla aynı yer: ayaklar y=1610)
    c.save()
    c.translate(540, 1640)
    c.scale(1.0, 0.36)
    c.arc(0, 0, 470, 0, 2 * math.pi)
    c.restore()
    boya(c, renk("#f6b3a3"), 7)
    c.save()
    c.translate(540, 1640)
    c.scale(1.0, 0.36)
    c.arc(0, 0, 400, 0, 2 * math.pi)
    c.restore()
    c.set_source_rgb(*renk("#fde1d3"))
    c.fill()

    s.write_to_png(yol)
    print("mutfak çizildi:", yol)


if __name__ == "__main__":
    ciz(sys.argv[1] if len(sys.argv) > 1 else "mutfak.png")
