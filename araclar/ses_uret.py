"""Pıtır prototip sesleri – prosedürel sentez.
Kullanım:  python3 ses_uret.py <cikis_klasoru>
Üretir: efekt/*.ogg  (müzik artık muzik_uret.py ile üretilir; buradaki muzik_* işlevleri eski prototiptir)
Son sürümde bu dosyalar aynı adlarla kaliteli kayıtlarla değiştirilebilir.
"""
import os
import subprocess
import sys
import tempfile
import wave

import numpy as np
from scipy.signal import butter, lfilter

SR = 44100
rng = np.random.default_rng(7)


# ---------------- temel yardımcılar ----------------

def t_ekseni(sure):
    return np.arange(int(sure * SR)) / SR


def hz(nota):
    """'C4', 'F#5', 'Bb3' -> frekans"""
    adlar = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
    ad = nota[0]
    i = 1
    yari = 0
    while nota[i] in "#b":
        yari += 1 if nota[i] == "#" else -1
        i += 1
    okt = int(nota[i:])
    midi = 12 * (okt + 1) + adlar[ad] + yari
    return 440.0 * 2 ** ((midi - 69) / 12)


def zarf(n, atak=0.005, bozunma=0.3):
    t = np.arange(n) / SR
    a = np.clip(t / max(atak, 1e-4), 0, 1)
    return a * np.exp(-t / bozunma)


def filtre(x, kesim, tur="low", derece=2):
    b, a = butter(derece, np.array(kesim) / (SR / 2), btype=tur)
    return lfilter(b, a, x)


def gurultu(n):
    return rng.uniform(-1, 1, n)


def _comb(x, d, g):
    y = x.copy()
    for i in range(d, len(x), d):
        j = min(i + d, len(x))
        y[i:j] += g * y[i - d:j - d]
    return y


def _allpass(x, d, g):
    xd = np.concatenate([np.zeros(d), x[:-d]])
    v = -g * x + xd           # ileri kısım
    y = v.copy()
    for i in range(d, len(x), d):
        j = min(i + d, len(x))
        y[i:j] += g * y[i - d:j - d]
    return y


def yanki(x, oran=0.25, oda=0.5):
    """Basit Schroeder yankısı (4 comb + 2 allpass), blok blok vektörel."""
    g = 0.6 + 0.3 * oda
    out = sum(_comb(x, d, g * k) for d, k in ((1557, 1.0), (1617, 0.98), (1491, 0.96), (1422, 0.95))) / 4
    for d in (225, 556):
        out = _allpass(out, d, 0.5)
    out = filtre(out, 5000, "low")
    return x * (1 - oran) + out * oran


def normalle(x, tepe=0.85):
    m = np.max(np.abs(x)) + 1e-9
    return x / m * tepe


def ekle(buf, ses, bas):
    i = int(bas * SR)
    if i >= len(buf):
        return
    son = min(len(buf), i + len(ses))
    buf[i:son] += ses[: son - i]


def kaydet(x, yol, stereo_genislik=0.0):
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    x = np.tanh(x * 1.1) / np.tanh(1.1)  # yumuşak doyum
    if stereo_genislik > 0:
        d = int(0.012 * SR)
        r = np.concatenate([np.zeros(d), x[:-d]])
        sol = x * (1 - stereo_genislik) + r * stereo_genislik
        sag = x
        veri = np.stack([sol, sag], 1)
    else:
        veri = np.stack([x, x], 1)
    pcm = (np.clip(veri, -1, 1) * 32000).astype(np.int16)
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as f:
        gecici = f.name
    with wave.open(gecici, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", gecici, "-c:a", "libvorbis", "-q:a", "5", yol], check=True)
    os.remove(gecici)
    print("  ", os.path.basename(yol), f"{len(x) / SR:.1f} sn")


# ---------------- enstrümanlar ----------------

def marimba(f, sure=0.6, hiz=1.0):
    t = t_ekseni(sure)
    x = (np.sin(2 * np.pi * f * t) * zarf(len(t), 0.002, 0.35 * hiz)
         + 0.35 * np.sin(2 * np.pi * f * 3.93 * t) * zarf(len(t), 0.001, 0.06)
         + 0.12 * np.sin(2 * np.pi * f * 9.2 * t) * zarf(len(t), 0.001, 0.02))
    return x


def glock(f, sure=1.5):
    t = t_ekseni(sure)
    return (np.sin(2 * np.pi * f * t) * zarf(len(t), 0.001, 0.6)
            + 0.4 * np.sin(2 * np.pi * f * 2.76 * t) * zarf(len(t), 0.001, 0.25)
            + 0.15 * np.sin(2 * np.pi * f * 5.4 * t) * zarf(len(t), 0.001, 0.1))


def muzik_kutusu(f, sure=2.0):
    t = t_ekseni(sure)
    x = (np.sin(2 * np.pi * f * t) * zarf(len(t), 0.001, 0.9)
         + 0.25 * np.sin(2 * np.pi * f * 2.0 * t) * zarf(len(t), 0.001, 0.4)
         + 0.12 * np.sin(2 * np.pi * f * 4.2 * t) * zarf(len(t), 0.001, 0.12))
    return x


def bas(f, sure=0.5):
    t = t_ekseni(sure)
    x = np.sin(2 * np.pi * f * t) + 0.2 * np.sin(2 * np.pi * 2 * f * t)
    return x * zarf(len(t), 0.01, 0.25)


def pizz(f, sure=0.3):
    t = t_ekseni(sure)
    x = np.sin(2 * np.pi * f * t) + 0.3 * np.sin(2 * np.pi * 2 * f * t) + 0.1 * np.sin(2 * np.pi * 3 * f * t)
    return x * zarf(len(t), 0.002, 0.08)


def shaker(sure=0.08):
    n = int(sure * SR)
    return filtre(gurultu(n), [5000, 12000], "band") * zarf(n, 0.01, 0.025)


# ---------------- müzik ----------------

AKOR = {
    "C": ["C4", "E4", "G4"], "Am": ["A3", "C4", "E4"], "F": ["F3", "A3", "C4"], "G": ["G3", "B3", "D4"],
    "Dm": ["D4", "F4", "A4"], "Bb": ["Bb3", "D4", "F4"], "Em": ["E3", "G3", "B3"], "D": ["D4", "F#4", "A4"],
}
KOK = {"C": "C2", "Am": "A1", "F": "F2", "G": "G2", "Dm": "D2", "Bb": "Bb1", "Em": "E2", "D": "D2"}


def dongu_kapat(buf, uzunluk):
    """Döngünün sonundan taşan kuyruğu başa ekleyip kusursuz döngü yapar."""
    ana = buf[:uzunluk].copy()
    kuyruk = buf[uzunluk:]
    ana[: len(kuyruk)] += kuyruk
    return ana


def muzik_ana():
    bpm = 100
    vurus = 60 / bpm
    olcu = 4 * vurus
    akorlar = ["C", "Am", "F", "G"] * 4
    # 8'lik notalar, "-" = sus. Her satır bir ölçü (8 adım)
    melodi = [
        "E5 - G5 - A5 G5 E5 -", "C5 - E5 - D5 - C5 -", "A4 - C5 - D5 C5 A4 -", "G4 - A4 B4 D5 - - -",
        "E5 - G5 - A5 G5 E5 -", "C5 - E5 - G5 - E5 -", "F5 - E5 D5 C5 - A4 -", "B4 - C5 D5 G4 - - -",
        "G5 - - E5 G5 - A5 -", "E5 - C5 - E5 - D5 -", "C5 - A4 - C5 D5 E5 -", "D5 - - B4 G4 - - -",
        "E5 - G5 - A5 G5 E5 -", "C5 - E5 - D5 - C5 -", "F5 - A5 - G5 - E5 -", "D5 - B4 - C5 - - -",
    ]
    uzunluk = int(len(akorlar) * olcu * SR)
    buf = np.zeros(uzunluk + 3 * SR)
    for i, ak in enumerate(akorlar):
        t0 = i * olcu
        # bas: 1. ve 3. vuruş
        ekle(buf, bas(hz(KOK[ak]), 0.7) * 0.5, t0)
        ekle(buf, bas(hz(KOK[ak]) * 1.5, 0.5) * 0.3, t0 + 2 * vurus)
        # marimba akor arpejleri (8'likler, alçak ses)
        notalar = AKOR[ak]
        desen = [0, 1, 2, 1, 0, 1, 2, 1]
        for k, d in enumerate(desen):
            ekle(buf, marimba(hz(notalar[d]), 0.5) * 0.16, t0 + k * vurus / 2)
        # melodi
        for k, n in enumerate(melodi[i].split()):
            if n != "-":
                ekle(buf, marimba(hz(n), 0.8, 1.3) * 0.42, t0 + k * vurus / 2)
                if i >= 8 and k % 2 == 0:
                    ekle(buf, glock(hz(n) * 2, 1.2) * 0.07, t0 + k * vurus / 2)
        # shaker: 8'likler, vurgu ara notada
        for k in range(8):
            ekle(buf, shaker() * (0.05 if k % 2 == 0 else 0.09), t0 + k * vurus / 2)
    buf = yanki(buf, 0.22, 0.4)
    return normalle(dongu_kapat(buf, uzunluk), 0.6)


def muzik_ninni():
    bpm = 66
    vurus = 60 / bpm
    olcu = 3 * vurus  # 3/4
    akorlar = ["F", "Dm", "Bb", "C", "F", "Dm", "Bb", "C"]
    kok_oktav = {"F": "F3", "Dm": "D3", "Bb": "Bb2", "C": "C3"}
    melodi = [  # her ölçü 3 dörtlük
        "C6 A5 F5", "D6 - A5", "D6 C6 Bb5", "G5 - -",
        "C6 A5 F5", "D6 F6 E6", "D6 C6 Bb5", "A5 G5 C6",
    ]
    uzunluk = int(len(akorlar) * olcu * SR)
    buf = np.zeros(uzunluk + 4 * SR)
    for i, ak in enumerate(akorlar):
        t0 = i * olcu
        ekle(buf, muzik_kutusu(hz(kok_oktav[ak]), 3.0) * 0.28, t0)
        nts = AKOR[ak]
        for k, d in enumerate([0, 1, 2, 1, 2, 1]):
            f = hz(nts[d]) * 2
            ekle(buf, muzik_kutusu(f, 2.0) * 0.12, t0 + k * vurus / 2)
        for k, n in enumerate(melodi[i].split()):
            if n != "-":
                ekle(buf, muzik_kutusu(hz(n), 2.5) * 0.35, t0 + k * vurus)
    buf = yanki(buf, 0.35, 0.8)
    return normalle(dongu_kapat(buf, uzunluk), 0.45)


def muzik_oyun():
    bpm = 124
    vurus = 60 / bpm
    olcu = 4 * vurus
    akorlar = ["G", "Em", "C", "D"] * 2
    melodi = [
        "D5 B4 D5 G5 - G5 F#5 E5", "E5 - B4 - E5 G5 - E5", "C5 E5 G5 - E5 C5 E5 -", "D5 - F#5 - A5 - F#5 -",
        "D5 B4 D5 G5 - B5 A5 G5", "E5 G5 B5 - G5 E5 - -", "C6 - B5 A5 G5 - E5 -", "F#5 - D5 - G5 - - -",
    ]
    uzunluk = int(len(akorlar) * olcu * SR)
    buf = np.zeros(uzunluk + 2 * SR)
    for i, ak in enumerate(akorlar):
        t0 = i * olcu
        for v in range(4):
            ekle(buf, bas(hz(KOK[ak]) * (1 if v % 2 == 0 else 2), 0.3) * 0.4, t0 + v * vurus)
            ekle(buf, shaker(0.05) * 0.12, t0 + v * vurus + vurus / 2)
        nts = AKOR[ak]
        for v in range(4):
            for f in nts:
                ekle(buf, pizz(hz(f), 0.2) * 0.08, t0 + v * vurus + vurus / 2)
        for k, n in enumerate(melodi[i].split()):
            if n != "-":
                ekle(buf, pizz(hz(n), 0.6) * 0.35 + glock(hz(n), 0.6) * 0.06, t0 + k * vurus / 2)
    buf = yanki(buf, 0.15, 0.3)
    return normalle(dongu_kapat(buf, uzunluk), 0.6)


# ---------------- efektler ----------------

def sweep(f0, f1, sure, egri=1.0):
    t = t_ekseni(sure)
    oran = (t / sure) ** egri
    f = f0 + (f1 - f0) * oran
    faz = 2 * np.pi * np.cumsum(f) / SR
    return np.sin(faz), t


def ef_boing():
    t = t_ekseni(0.45)
    f = 140 + 520 * (1 - np.exp(-t / 0.08)) + 40 * np.sin(2 * np.pi * 18 * t) * np.exp(-t / 0.2)
    faz = 2 * np.pi * np.cumsum(f) / SR
    x = (np.sin(faz) + 0.3 * np.sin(2 * faz)) * zarf(len(t), 0.003, 0.15)
    return normalle(x, 0.8)


def hece(f, sure, nefes=0.25):
    """Tiz 'hi' hecesi: perde yükselip düşen ton + nefes."""
    t = t_ekseni(sure)
    egri = np.sin(np.pi * t / sure)
    fr = f * (1 + 0.12 * egri) * (1 + 0.02 * np.sin(2 * np.pi * 28 * t))
    faz = 2 * np.pi * np.cumsum(fr) / SR
    ton = np.sin(faz) + 0.5 * np.sin(2 * faz) + 0.25 * np.sin(3 * faz)
    ton = filtre(ton, [700, 4500], "band")
    nfs = filtre(gurultu(len(t)), [2000, 7000], "band") * np.exp(-t / 0.02) * nefes
    env = np.clip(t / 0.008, 0, 1) * np.clip((sure - t) / 0.03, 0, 1)
    return (ton * 2.5 + nfs) * env


def ef_kikirdama():
    buf = np.zeros(int(1.1 * SR))
    tt = 0.0
    for i, f in enumerate([980, 1080, 1020, 1150, 1060, 960]):
        s = 0.075 + rng.uniform(0, 0.02)
        ekle(buf, hece(f, s) * (1 - i * 0.08), tt)
        tt += s + 0.055 + rng.uniform(0, 0.02)
    return normalle(yanki(buf, 0.04, 0.2), 0.75)


def ef_hapsu():
    buf = np.zeros(int(1.3 * SR))
    # nefes çekme "ha-ha"
    for k, (b, s) in enumerate(((0.0, 0.22), (0.3, 0.3))):
        t = t_ekseni(s)
        n = filtre(gurultu(len(t)), [800 + 500 * k, 2500 + 800 * k], "band")
        ekle(buf, n * np.sin(np.pi * t / s) * (0.35 + 0.2 * k), b)
        ton, _ = sweep(420 + 80 * k, 560 + 100 * k, s)
        ekle(buf, ton * np.sin(np.pi * t / s) * 0.12, b)
    # "şu!"
    t = t_ekseni(0.45)
    sh = filtre(gurultu(len(t)), [2500, 8000], "band") * zarf(len(t), 0.004, 0.11)
    ton, _ = sweep(700, 380, 0.25, 0.6)
    ton = np.concatenate([ton, np.zeros(len(t) - len(ton))]) * zarf(len(t), 0.004, 0.08)
    ekle(buf, sh * 1.4 + ton * 0.5, 0.72)
    return normalle(yanki(buf, 0.1), 0.85)


def ef_pop():
    s, t = sweep(950, 260, 0.06, 0.5)
    x = s * zarf(len(t), 0.001, 0.025)
    x = np.concatenate([x, np.zeros(int(0.05 * SR))])
    return normalle(x, 0.8)


def ef_citir():
    buf = np.zeros(int(1.6 * SR))
    for k in range(4):
        b = 0.05 + k * 0.36
        for _ in range(45):
            n = int(rng.uniform(0.002, 0.006) * SR)
            g = filtre(gurultu(n), 2500, "high") * zarf(n, 0.0005, 0.0015)
            ekle(buf, g * rng.uniform(0.3, 1.0), b + rng.uniform(0, 0.12))
        t = t_ekseni(0.12)
        ekle(buf, np.sin(2 * np.pi * 160 * t) * zarf(len(t), 0.002, 0.03) * 0.3, b)
    return normalle(buf, 0.7)


def ef_horlama():
    sure = 3.2
    buf = np.zeros(int(sure * SR))
    t = t_ekseni(1.3)
    n = filtre(gurultu(len(t)), [80, 600], "band")
    am = 0.5 + 0.5 * np.sin(2 * np.pi * 32 * t)
    ekle(buf, n * am * np.sin(np.pi * t / 1.3) ** 1.5 * 1.6, 0.05)
    t2 = t_ekseni(1.0)
    ws, _ = sweep(820, 640, 1.0)
    nf = filtre(gurultu(len(t2)), [1200, 3000], "band") * 0.2
    ekle(buf, (ws * 0.12 + nf) * np.sin(np.pi * t2 / 1.0) ** 2, 1.6)
    return normalle(buf, 0.5)


def ef_ding():
    f = hz("E6")
    t = t_ekseni(1.4)
    x = (np.sin(2 * np.pi * f * t) * zarf(len(t), 0.001, 0.5)
         + 0.5 * np.sin(2 * np.pi * f * 2.0 * t) * zarf(len(t), 0.001, 0.25)
         + 0.3 * np.sin(2 * np.pi * f * 2.76 * t) * zarf(len(t), 0.001, 0.15))
    return normalle(yanki(x, 0.2), 0.7)


def ef_yildiz():
    buf = np.zeros(int(1.4 * SR))
    for k, n in enumerate(["C6", "E6", "G6", "C7"]):
        ekle(buf, glock(hz(n), 1.0) * 0.5, k * 0.07)
    for _ in range(14):
        f = rng.uniform(3000, 6000)
        t = t_ekseni(0.08)
        ekle(buf, np.sin(2 * np.pi * f * t) * zarf(len(t), 0.001, 0.02) * 0.12, 0.3 + rng.uniform(0, 0.6))
    return normalle(yanki(buf, 0.25), 0.75)


def ef_tik():
    t = t_ekseni(0.06)
    x = np.sin(2 * np.pi * 1700 * t) * zarf(len(t), 0.0005, 0.008)
    x += filtre(gurultu(len(t)), 3000, "high") * zarf(len(t), 0.0002, 0.003) * 0.4
    return normalle(x, 0.6)


def ef_kopuk():
    buf = np.zeros(int(1.3 * SR))
    for _ in range(22):
        f0 = rng.uniform(600, 2200)
        s, t = sweep(f0, f0 * 1.6, 0.03)
        ekle(buf, s * zarf(len(t), 0.001, 0.01) * rng.uniform(0.3, 1), rng.uniform(0, 1.15))
    return normalle(yanki(buf, 0.2), 0.6)


def ef_isik():
    buf = np.zeros(int(0.2 * SR))
    for b, f in ((0.0, 2200), (0.035, 1500)):
        t = t_ekseni(0.03)
        ekle(buf, np.sin(2 * np.pi * f * t) * zarf(len(t), 0.0003, 0.005), b)
    return normalle(buf, 0.55)


def ef_mirlama():
    t = t_ekseni(1.6)
    n = filtre(gurultu(len(t)), [60, 400], "band")
    am = 0.55 + 0.45 * np.sin(2 * np.pi * 24 * t)
    yavas = np.sin(np.pi * t / 1.6) ** 1.2 * (0.8 + 0.2 * np.sin(2 * np.pi * 1.3 * t))
    return normalle(n * am * yavas, 0.5)


def davul_sesi(f0, parlaklik=0.3):
    """Yumuşak bongo: perdesi düşen gövde + kısa tokmak tıkı."""
    t = t_ekseni(0.45)
    f = f0 * (1 + 0.6 * np.exp(-t / 0.015))
    faz = 2 * np.pi * np.cumsum(f) / SR
    govde = (np.sin(faz) + 0.25 * np.sin(1.6 * faz)) * zarf(len(t), 0.001, 0.12)
    tik = filtre(gurultu(len(t)), [1500, 6000], "band") * zarf(len(t), 0.0005, 0.006) * parlaklik
    return normalle(govde + tik, 0.8)


def ef_davul_cocuk():
    return davul_sesi(190, 0.35)


def ef_davul_pitir():
    return davul_sesi(285, 0.45)


def ef_su():
    """Neşeli su şıpırtısı."""
    buf = np.zeros(int(0.8 * SR))
    n = filtre(gurultu(len(buf)), [500, 3500], "band") * zarf(len(buf), 0.01, 0.13)
    buf += n * 0.9
    for _ in range(9):
        f0 = rng.uniform(400, 1100)
        x, t = sweep(f0, f0 * 1.8, 0.05)
        ekle(buf, x * zarf(len(t), 0.002, 0.02) * rng.uniform(0.2, 0.6), rng.uniform(0.08, 0.6))
    return normalle(buf, 0.65)


def ef_dus():
    """Bir saniyelik yumuşak duş; art arda çalınır."""
    t = t_ekseni(1.1)
    n = filtre(gurultu(len(t)), [1200, 6500], "band")
    kenar = np.clip(t / 0.12, 0, 1) * np.clip((1.1 - t) / 0.15, 0, 1)
    return normalle(n * kenar, 0.32)


def ef_vik():
    """Lastik ördek."""
    buf = np.zeros(int(0.42 * SR))
    for b, f0, f1, d in ((0.0, 900, 1500, 0.12), (0.17, 1350, 800, 0.16)):
        x, t = sweep(f0, f1, d)
        ses = np.sign(x) * 0.25 + x
        ekle(buf, filtre(ses, [500, 5000], "band") * np.sin(np.pi * t / d) ** 0.6, b)
    return normalle(buf, 0.6)


def ef_sulama():
    t = t_ekseni(1.0)
    buf = filtre(gurultu(len(t)), [900, 4000], "band") * np.sin(np.pi * t) ** 0.5 * 0.35
    for _ in range(16):
        f0 = rng.uniform(700, 1700)
        x, tt = sweep(f0, f0 * 1.5, 0.03)
        ekle(buf, x * zarf(len(tt), 0.001, 0.012) * 0.4, rng.uniform(0.05, 0.9))
    return normalle(buf, 0.45)


def ef_ruzgar():
    t = t_ekseni(1.2)
    n = filtre(gurultu(len(t)), [300, 1400], "band") * np.sin(np.pi * t / 1.2) ** 1.5
    return normalle(n * (0.7 + 0.3 * np.sin(2 * np.pi * 9 * t)), 0.4)


def ef_fircalama():
    """Ritmik iki fırça darbesi."""
    buf = np.zeros(int(0.5 * SR))
    for b, f in ((0.0, 2600), (0.25, 3300)):
        t = t_ekseni(0.2)
        ekle(buf, filtre(gurultu(len(t)), [f * 0.6, f * 1.8], "band") * np.sin(np.pi * t / 0.2) ** 1.4, b)
    return normalle(buf, 0.35)


if __name__ == "__main__":
    cikis = sys.argv[1] if len(sys.argv) > 1 else "ses"
    print("Efektler:")
    for ad, fn in [("boing", ef_boing), ("kikirdama", ef_kikirdama), ("hapsu", ef_hapsu), ("pop", ef_pop),
                   ("citir", ef_citir), ("horlama", ef_horlama), ("ding", ef_ding), ("yildiz", ef_yildiz),
                   ("tik", ef_tik), ("kopuk", ef_kopuk), ("isik", ef_isik), ("mirlama", ef_mirlama),
                   ("davul_cocuk", ef_davul_cocuk), ("davul_pitir", ef_davul_pitir),
                   ("su", ef_su), ("dus", ef_dus), ("vik", ef_vik), ("sulama", ef_sulama), ("ruzgar", ef_ruzgar), ("fircalama", ef_fircalama)]:
        kaydet(fn(), os.path.join(cikis, "efekt", ad + ".ogg"))
