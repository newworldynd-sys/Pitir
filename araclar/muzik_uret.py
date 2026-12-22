"""Pıtır'ın müziği: özgün beste, bütün sesler kodla üretilir (örnek ses ya da hazır döngü yok).
Kullanım: python3 araclar/muzik_uret.py ses/muzik        (numpy, scipy, ffmpeg)

Fikir: iki notalık "Pı-tır" çağrısı (sol-mi). Marimba sorar, çelik çubuklar bir oktav yukarıdan aynısını yanıtlar:
oyunun kendisi gibi, biri başlatır öbürü taklit eder. Üç parça da aynı ezgiden türer:
  muzik_ana    104 vuruş, hafif salıngan; marimba, ukulele, bas, shaker, orta bölümde ıslık   (A A' B A'')
  muzik_ninni  72 vuruş, 3/4; müzik kutusu ve yumuşak yastık sesler
  muzik_oyun   124 vuruş; pizzicato ve ksilofon, el çırpma  (hareket_oyunu.gd bu tempoya bağlı, değiştirme)
Döngü kusursuzdur: her sesin kuyruğu ve yankı, parçanın başına sarılarak yazılır.
"""
import os
import subprocess
import sys

import numpy as np
from scipy.signal import butter, lfilter, sosfilt

HZ = 44100
NOTA = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
rng = np.random.default_rng(7)


def midi(ad):
    return NOTA[ad[0]] + ("#" in ad) - ("b" in ad[1:]) + 12 * (int(ad[-1]) + 1)


def frek(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def t_(sure):
    return np.arange(int(HZ * sure)) / HZ


def suz(x, tur, kes, d=2):
    return sosfilt(butter(d, np.array(kes) / (HZ / 2), tur, output="sos"), x)


# --------------------------------------------------------------------- çalgılar (tek nota, -1..1)
def cubuk(f, modlar, sure, tok):
    """Vurmalı çubuk: her titreşim modu (oran, genlik, sönüm) ayrı söner; başta tokmak sesi."""
    t = t_(sure)
    x = sum(g * np.sin(2 * np.pi * f * o * t + 0.3 * i) * np.exp(-t / s)
            for i, (o, g, s) in enumerate(modlar) if f * o < 16000)
    n = int(HZ * 0.02)
    v = rng.normal(0, 1, n) * np.exp(-np.arange(n) / (HZ * 0.003))
    x[:n] += tok * suz(v, "bandpass", [600, 3500])
    x[:40] *= np.linspace(0, 1, 40)
    return x


def marimba(m, d):
    k = (440 / frek(m)) ** 0.5
    return cubuk(frek(m), [(1, 1, .42 * k), (3.93, .22, .11 * k), (9.2, .05, .04)], 1.6, .35) * .9


def ksilofon(m, d):
    return cubuk(frek(m), [(1, 1, .2), (3, .35, .1), (6.1, .12, .05)], .8, .5) * .8


def celik(m, d):
    return cubuk(frek(m), [(1, 1, .9), (2.76, .28, .4), (5.4, .1, .16)], 2.6, .08) * .55


def kutu(m, d):
    return cubuk(frek(m), [(1, 1, 1.1), (2.0, .18, .7), (4.1, .12, .3), (6.8, .05, .12)], 3.2, .12) * .6


def tel(m, d, parlak=.5, sonum=.994):
    """Çekilen tel (Karplus-Strong): gürültü dolu gecikme hattı, her turda biraz yumuşar."""
    T = HZ / frek(m) - .5
    N = int(T)
    u = T - N
    n = int(HZ * 1.3)
    x = np.zeros(n)
    v = rng.uniform(-1, 1, N)
    x[:N] = lfilter([parlak], [1, parlak - 1], v)
    x[:N] -= x[:N].mean()
    h = sonum * np.convolve([.5, .5], [1 - u, u])
    a = np.zeros(N + 3)
    a[0] = 1
    a[N:N + 3] = -h
    y = lfilter([1], a, x)
    y = suz(y, "highpass", 120)
    return y / (np.abs(y).max() + 1e-9) * np.exp(-t_(1.3) / .45)


def pizz(m, d):
    y = tel(m, d, .35, .985)
    return y * np.exp(-t_(1.3) / .16)


def bas(m, d):
    t = t_(min(d, 1.4) + .12)
    f = frek(m)
    x = np.sin(2 * np.pi * f * t) + .7 * np.sin(4 * np.pi * f * t) * np.exp(-t / .35) + .35 * np.sin(6 * np.pi * f * t) * np.exp(-t / .18)
    z = np.minimum(1, t / .008) * np.exp(-t / .75)
    s = int(HZ * .1)
    z[-s:] *= np.linspace(1, 0, s)
    return x * z * .62          # üst doğuşkanlar güçlü: telefon hoparlöründe de duyulsun


def islik(m, d):
    t = t_(d + .1)
    vib = 1 + .0045 * np.sin(2 * np.pi * 5.2 * t) * np.clip((t - .18) / .3, 0, 1)
    kay = 2 ** (-.6 / 12 * np.exp(-t / .03))                    # notaya hafifçe alttan girer
    faz = 2 * np.pi * np.cumsum(frek(m) * vib * kay) / HZ
    nefes = suz(rng.normal(0, 1, len(t)), "bandpass", [frek(m) * .8, frek(m) * 1.25]) * .10
    z = np.minimum(1, t / .05) * np.minimum(1, (t[-1] - t) / .1)
    return (np.sin(faz) + .06 * np.sin(2 * faz) + nefes) * z * .55


def yastik(m, d):
    t = t_(d + .8)
    x = sum(np.sin(2 * np.pi * frek(m) * (1 + c) * t + p) * (1 + .15 * np.sin(2 * np.pi * .3 * t + p))
            for c, p in ((-.0022, 0), (0, 1.3), (.0026, 2.1)))
    x = x + .25 * np.sin(4 * np.pi * frek(m) * t)
    return x / 3 * np.minimum(1, t / .6) * np.minimum(1, (t[-1] - t) / .8)


def shaker(vurgu):
    t = t_(.09)
    return suz(rng.normal(0, 1, len(t)), "highpass", 5500) * np.minimum(1, t / (.004 if vurgu else .018)) * np.exp(-t / (.03 if vurgu else .02))


def tahta():
    t = t_(.12)
    return (np.sin(2 * np.pi * 1150 * t) + .5 * np.sin(2 * np.pi * 1720 * t)) * np.exp(-t / .016)


def cirpma():
    t = t_(.22)
    z = sum(np.where(t >= g, np.exp(-(t - g) / s), 0) for g, s in ((0, .006), (.011, .006), (.023, .05)))
    return suz(rng.normal(0, 1, len(t)), "bandpass", [900, 4200]) * z


def davulcuk():
    t = t_(.3)
    return np.sin(2 * np.pi * (62 * t + 1.9 * (1 - np.exp(-t / .03)))) * np.exp(-t / .1)


# --------------------------------------------------------------------- parça
class Parca:
    """Vuruş ızgarasına yazar; kayıt döngüseldir (sonu aşan ses başa sarılır)."""

    def __init__(self, tempo, olcu, vurus=4, salinim=0.0):
        self.v = 60 / tempo
        self.vurus = vurus
        self.olcu = olcu
        self.sal = salinim
        self.n = int(round(olcu * vurus * self.v * HZ))
        self.kuru = np.zeros((2, self.n))
        self.yanki = np.zeros((2, self.n))

    def an(self, b):
        k = b % 1
        if abs(k - .5) < 1e-6:                       # sekizlikler hafif gecikir: seken yürüyüş
            b += self.sal
        return b * self.v

    def koy(self, x, b, g=1.0, pan=0.0, oda=.2, oynama=.005):
        i = int((self.an(b) + rng.uniform(-oynama, oynama)) * HZ) % self.n
        g *= rng.uniform(.92, 1.04)
        idx = (i + np.arange(len(x))) % self.n
        for c, k in ((0, np.cos((pan + 1) * np.pi / 4)), (1, np.sin((pan + 1) * np.pi / 4))):
            np.add.at(self.kuru[c], idx, x * g * k)
            np.add.at(self.yanki[c], idx, x * g * k * oda)

    def ezgi(self, metin, calgi, olcu, g=1.0, pan=0.0, oda=.25, kaydir=0, tut=.95):
        b = (olcu) * self.vurus
        for satir in metin.strip().split("|"):
            top = 0.0
            for s in satir.split():
                ad, d = s.split(":")
                d = float(d)
                if ad != "-":
                    vur = 1.08 if top % 2 == 0 else .92
                    self.koy(calgi(midi(ad) + kaydir, d * self.v * tut), b + top, g * vur, pan, oda)
                top += d
            assert abs(top - self.vurus) < 1e-6, "ölçü tutmuyor: %r = %s" % (satir, top)
            b += self.vurus

    def bitir(self, yol, lufs, oda_sn=1.3):
        # küçük, sıcak bir oda: seyrekten sıklaşan yansımalar; döngüsel katlama
        L = min(int(HZ * oda_sn), self.n)
        ir = np.zeros((2, self.n))
        for c in (0, 1):
            h = rng.normal(0, 1, L) * np.exp(-np.arange(L) / (HZ * oda_sn / 6.9 * 1.6))
            h[:int(HZ * .012)] = 0
            h = suz(suz(h, "lowpass", 4200), "highpass", 250)
            ir[c, :L] = h / np.sqrt((h ** 2).sum())
        y = np.stack([np.fft.irfft(np.fft.rfft(self.yanki[c]) * np.fft.rfft(ir[c]), self.n) for c in (0, 1)])
        x = self.kuru + y
        # döngüsel süzme: iki tur süz, ikincisini al (başta süzgeç geçişi duyulmasın)
        x = np.stack([suz(np.r_[k, k], "highpass", 38)[self.n:] for k in x])
        for _ in range(3):
            x *= 10 ** ((lufs - olc(x)) / 20)
            x = np.where(np.abs(x) > .7, np.sign(x) * (.7 + .22 * np.tanh((np.abs(x) - .7) / .22)), x)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(HZ), "-ac", "2", "-i", "-",
                        "-c:a", "libvorbis", "-q:a", "5", yol], input=x.T.astype(np.float32).tobytes(), check=True)
        print("%s  %.2f sn  %.1f LUFS  tepe %.2f" % (yol, self.n / HZ, olc(x), np.abs(x).max()))


def olc(x):
    """ITU-R BS.1770'e yakın ses yüksekliği."""
    from scipy.signal import bilinear
    s = lfilter([1.53512485958697, -2.69169618940638, 1.19839281085285], [1, -1.69065929318241, .73248077421585], x)
    s = lfilter([1, -2, 1], [1, -1.99004745483398, .99007225036621], s)
    n = int(HZ * .4)
    m = (s[:, :s.shape[1] // n * n].reshape(2, -1, n) ** 2).mean(2).sum(0)
    l = -.691 + 10 * np.log10(m + 1e-12)
    m = m[l > -70]
    return -.691 + 10 * np.log10(m[-.691 + 10 * np.log10(m) > -.691 + 10 * np.log10(m.mean()) - 10].mean())


# --------------------------------------------------------------------- ezgi ve armoni
SORU = """G4:.5 E5:1.5 -:2 | A4:.5 E5:1 D5:.5 C5:1 -:1 | A4:.5 C5:.5 F5:1 E5:.5 D5:.5 C5:1 | D5:1 B4:.5 G4:1 -:1.5 |
G4:.5 E5:1.5 -:2 | A4:.5 E5:.5 A5:1 G5:.5 E5:.5 D5:1 | F5:.5 E5:.5 D5:.5 C5:.5 D5:.5 E5:.5 D5:.5 B4:.5 | C5:2 -:2"""
YANIT = """-:2 G5:.5 E6:1.5 | -:3 E6:.5 C6:.5 | -:4 | -:2.5 D6:.5 B5:1 |
-:2 G5:.5 E6:1.5 | -:4 | -:4 | -:2 G5:.5 C6:.5 E6:1"""
ESLIK = """E4:.5 G4:1.5 -:2 | C4:.5 C5:1 B4:.5 A4:1 -:1 | F4:.5 A4:.5 A4:1 G4:.5 F4:.5 A4:1 | B4:1 G4:.5 D4:1 -:1.5 |
E4:.5 G4:1.5 -:2 | C4:.5 C5:.5 E5:1 E5:.5 C5:.5 A4:1 | A4:.5 G4:.5 F4:.5 E4:.5 B4:.5 C5:.5 B4:.5 G4:.5 | E4:2 -:2"""
ORTA = """A5:1.5 C6:.5 A5:1 F5:1 | G5:3 E5:1 | F5:1.5 A5:.5 F5:1 D5:1 | E5:3 G5:1 |
A5:1.5 C6:.5 D6:1 C6:1 | B5:1 G5:2 E5:1 | F5:1 E5:1 D5:1 F5:1 | D5:2.5 -:1.5"""
A_AKOR = ["C", "Am", "F", "G", "C", "Am", "F G", "C"]
B_AKOR = ["F", "C", "Dm", "C", "F", "Em", "Dm G", "G"]
UKE = {"C": "G4 C4 E4 C5", "Am": "A4 C4 E4 A4", "F": "A4 C4 F4 A4", "G": "G4 D4 G4 B4", "Dm": "A4 D4 F4 A4", "Em": "G4 E4 G4 B4"}
KOK = {"C": ("C2", "G2"), "Am": ("A1", "E2"), "F": ("F1", "C2"), "G": ("G1", "D2"), "Dm": ("D2", "A1"), "Em": ("E2", "B1")}


def akor_an(satir, b, vurus=4):
    a = satir.split()
    return a[int(b // (vurus / len(a)))]


def muzik_ana(yol):
    p = Parca(104, 32, salinim=.09)
    akor = A_AKOR + A_AKOR + B_AKOR + A_AKOR
    for bol, (g_soru, g_yanit) in {0: (1, 1), 8: (1, .9), 24: (1, 1)}.items():
        p.ezgi(SORU, marimba, bol, .62 * g_soru, -.12)
        p.ezgi(YANIT, celik, bol, .30 * g_yanit, .35, .4)
    p.ezgi(ESLIK, marimba, 8, .26, -.35)
    p.ezgi(ESLIK, marimba, 24, .30, -.35)
    p.ezgi(ORTA, islik, 16, .40, .08, .45)
    # orta bölümde marimba akorları kırarak ışıltı verir
    for o in range(16, 24):
        for k in range(8):
            if k in (0, 3, 6, 7) or o % 2:
                n = [midi(x) for x in UKE[akor_an(akor[o], k / 2)].split()]
                p.koy(marimba(sorted(n)[[0, 2, 3, 1, 2, 3, 1, 2][k]] , 1), o * 4 + k / 2, .15, .3 - .6 * (k % 2), .3)
    for o, sat in enumerate(akor):
        for b, yon, g in ((0, 1, 1), (1, 1, .7), (1.5, -1, .6), (2.5, -1, .75), (3, 1, .7), (3.5, -1, .55)):
            if o < 2 and b not in (0, 2.5):                      # başta seyrek: çağrı duyulsun
                continue
            n = [midi(x) for x in UKE[akor_an(sat, b)].split()]
            for i, m in enumerate(n[::yon]):
                p.koy(tel(m, 1), o * 4 + b + i * .02, .27 * g, -.4 + .05 * i, .12, .002)
        for b in (0, 2):
            k, bes = KOK[akor_an(sat, b)]
            iki = len(sat.split()) == 2
            p.koy(bas(midi(k if b == 0 or iki else bes) + 12, 1.4 * p.v), o * 4 + b, .42, 0, .04)
        if o % 4 == 3:
            p.koy(bas(midi(KOK[akor_an(sat, 3)][1]) + 12, .5 * p.v), o * 4 + 3.5, .32, 0, .04)
        if o >= 2:
            for k in range(8):
                p.koy(shaker(k % 2 == 0), o * 4 + k / 2, .13 if k in (2, 6) else .07, .5, .1)
        if o >= 8:
            for b in ((1, 3) if o < 16 or o >= 24 else (3,)):
                p.koy(tahta(), o * 4 + b, .11, -.55, .35)
        if o >= 24 or 14 <= o < 16:
            p.koy(davulcuk(), o * 4, .30, 0, .03)
            p.koy(davulcuk(), o * 4 + 2.5, .20, 0, .03)
    for o in range(16, 32):
        for x in set(UKE[akor[o].split()[0]].split()[1:]):
            p.koy(yastik(midi(x), 4 * p.v if len(akor[o].split()) == 1 else 2 * p.v), o * 4, .045 if o < 24 else .03, rng.uniform(-.5, .5), .5)
    for k, x in enumerate("G5 B5 D6 G6".split()):                # bölüm geçişinde küçük parıltı
        p.koy(celik(midi(x), 1), 23 * 4 + 2 + k / 2, .16, .1 * k, .5)
    p.bitir(yol, -16.0)


def muzik_ninni(yol):
    p = Parca(72, 32, vurus=3)
    ust = """G4:1 E5:2 | D5:1 C5:2 | A4:1 C5:1 F5:1 | E5:3 | G4:1 E5:2 | A5:1 G5:1 E5:1 | F5:1 D5:1 B4:1 | C5:3 |
    A5:2 F5:1 | G5:2 E5:1 | F5:2 D5:1 | E5:1 D5:2 | A5:1 C6:1 A5:1 | G5:3 | F5:1 D5:1 B4:1 | C5:3"""
    akor = "C Am F C C Am G C F C Dm G F C G C".split() * 2
    p.ezgi(ust, kutu, 0, .5, 0, .5, 5)
    p.ezgi(ust, kutu, 16, .46, 0, .55, 5)
    for o in (0, 4, 16, 20):                                      # çağrının uzak yankısı
        p.koy(kutu(midi("G5") + 5, 1), o * 3 + 1.5, .11, .5, .9)
        p.koy(kutu(midi("E6") + 5, 1), o * 3 + 2, .11, .5, .9)
    for o, a in enumerate(akor):
        n = sorted(midi(x) for x in UKE[a].split())
        p.koy(bas(midi(KOK[a][0]) + 17 - (12 if midi(KOK[a][0]) > 38 else 0), 1.6), o * 3, .34, 0, .15)
        for k, i in enumerate((0, 1, 2)):
            if o >= 16 or k != 1:
                p.koy(tel(n[i] + 5, 1, .25), o * 3 + k, .27, -.3 + .3 * k, .35)
        for m in set(n[:3]):
            p.koy(yastik(m + 5, 3 * p.v), o * 3, .075, rng.uniform(-.6, .6), .6)
    p.ezgi(ORTA_NINNI, islik, 24, .13, .2, .8, 5)
    p.bitir(yol, -19.0, 2.0)


ORTA_NINNI = """F5:3 | E5:3 | D5:3 | B4:3 | F5:3 | E5:3 | D5:3 | E5:3"""


def muzik_oyun(yol):
    p = Parca(124, 32)
    akor = (A_AKOR + A_AKOR + B_AKOR + A_AKOR)
    k7 = -5                                                        # sol majör
    for bol in (0, 8, 24):
        p.ezgi(SORU, ksilofon, bol, .55, -.1, .18, k7 + 12)
        p.ezgi(YANIT, celik, bol, .22, .35, .3, k7)
    p.ezgi(ESLIK, pizz, 8, .34, -.4, .2, k7 + 12)
    p.ezgi(ESLIK, pizz, 24, .34, -.4, .2, k7 + 12)
    p.ezgi(ORTA, islik, 16, .34, .05, .3, k7)
    for o, sat in enumerate(akor):
        for k in range(8):
            a = akor_an(sat, k / 2)
            n = sorted(midi(x) + k7 for x in UKE[a].split())
            if k % 2:                                              # arada pizzicato akor
                for m in n[1:]:
                    p.koy(pizz(m + 12, 1), o * 4 + k / 2, .27, .3, .15, .003)
            elif k in (0, 4):
                r = midi(KOK[a][0 if k == 0 or " " in sat else 1]) + k7 + 12
                p.koy(bas(r if r >= 31 else r + 12, .8 * p.v), o * 4 + k / 2, .36, 0, .03, .003)
            p.koy(shaker(k % 2 == 0), o * 4 + k / 2, .12, .5, .08, .003)
        for b in range(4):
            if b % 2 == 0:
                p.koy(davulcuk(), o * 4 + b, .28, 0, .02, .001)
            elif o >= 4:
                p.koy(cirpma(), o * 4 + b, .30, -.15, .25, .002)
        if o % 8 == 7:
            for k in range(4):
                p.koy(tahta(), o * 4 + 3 + k / 4, .07 + .015 * k, -.5 + .3 * k, .3, .001)
    p.bitir(yol, -15.5, .9)


if __name__ == "__main__":
    cikis = sys.argv[1] if len(sys.argv) > 1 else "ses/muzik"
    os.makedirs(cikis, exist_ok=True)
    muzik_ana(os.path.join(cikis, "muzik_ana.ogg"))
    muzik_ninni(os.path.join(cikis, "muzik_ninni.ogg"))
    muzik_oyun(os.path.join(cikis, "muzik_oyun.ogg"))
