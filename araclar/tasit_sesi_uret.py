"""Taşıt sesleri (korna, düdük, vınlama) ve baykuş ötüşü. Bütün sesler kodla üretilir (örnek ses yok), müzik gibi.

    python araclar/tasit_sesi_uret.py            (proje klasöründe; gerekenler: numpy, scipy, ffmpeg)

ses/efekt/tasit_araba.ogg, tasit_otobus.ogg, tasit_tren.ogg, tasit_ucak.ogg, tasit_gemi.ogg ve vuu.ogg (baykuş) yazılır.
Oyuncak gibi yumuşak tutuldu: sert korna ya da gerçek motor sesi küçük çocuğu ürkütür.
"""
import subprocess

import numpy as np
from scipy.signal import butter, sosfilt

HZ = 44100
rng = np.random.default_rng(11)


def zarf(n, atak, birak):
    z = np.ones(n)
    a, b = int(atak * HZ), int(birak * HZ)
    z[:a] = np.linspace(0, 1, a) ** 0.7
    z[n - b:] *= np.linspace(1, 0, b) ** 1.5
    return z


def korna(frekanslar, sure, parlaklik=0.35, titreme=0.0):
    """Birkaç notanın birlikte çaldığı yumuşak korna: temel ses ve birkaç üst ses."""
    n = int(sure * HZ)
    t = np.arange(n) / HZ
    s = np.zeros(n)
    for f in frekanslar:
        f_t = f * (1 + titreme * np.sin(2 * np.pi * 5.5 * t))
        faz = 2 * np.pi * np.cumsum(f_t) / HZ
        s += np.sin(faz) + parlaklik * np.sin(2 * faz) + parlaklik * 0.5 * np.sin(3 * faz)
    return s / len(frekanslar) * zarf(n, 0.02, 0.09)


def sessizlik(sure):
    return np.zeros(int(sure * HZ))


def gurultu(sure, alt, ust):
    n = int(sure * HZ)
    sos = butter(2, [alt, ust], btype="band", fs=HZ, output="sos")
    return sosfilt(sos, rng.standard_normal(n))


def araba():
    # iki kısa, neşeli "bip bip"
    b = korna([523.25, 659.25], 0.16, 0.3)
    return np.concatenate([b, sessizlik(0.07), b])


def otobus():
    # tek, daha kalın ve uzun korna
    return korna([311.13, 392.0], 0.5, 0.45)


def tren():
    # iki notalı düdük: "çuu çuuu", altında hafif buhar
    kisa = korna([698.46, 880.0, 1046.5], 0.22, 0.2, 0.004)
    uzun = korna([698.46, 880.0, 1046.5], 0.5, 0.2, 0.004)
    s = np.concatenate([kisa, sessizlik(0.08), uzun])
    buhar = gurultu(len(s) / HZ, 1800, 7000)[:len(s)] * 0.05
    return s + buhar * (np.abs(s) > 0.01)


def ucak():
    # yaklaşıp uzaklaşan yumuşak vınlama: süzülmüş gürültü ve alçalan bir uğultu
    sure = 1.0
    n = int(sure * HZ)
    t = np.arange(n) / HZ
    g = gurultu(sure, 500, 2600)[:n]
    ses = np.sin(np.pi * t / sure) ** 1.6                       # yükselip alçalan seviye
    f = 240.0 - 70.0 * t / sure                                 # geçerken alçalan perde
    ugultu = np.sin(2 * np.pi * np.cumsum(f) / HZ) * 0.35
    return (g * 0.6 + ugultu) * ses


def gemi():
    # tek, kalın ve yuvarlak düdük
    return korna([146.83, 220.0], 0.75, 0.25, 0.002)


def baykus():
    # "hu ... hu-huu": üç yumuşak, hafif alçalan ötüş; üst sesi az, biraz nefesli
    def otus(sure, f0):
        n = int(sure * HZ)
        t = np.arange(n) / HZ
        f = f0 * (1.0 - 0.07 * t / sure) * (1 + 0.006 * np.sin(2 * np.pi * 6 * t))
        faz = 2 * np.pi * np.cumsum(f) / HZ
        s = np.sin(faz) + 0.12 * np.sin(2 * faz)
        return (s + 0.05 * gurultu(sure, 300, 900)[:n]) * zarf(n, 0.05, sure * 0.45)
    return np.concatenate([otus(0.22, 392.0), sessizlik(0.16), otus(0.16, 392.0), sessizlik(0.05), otus(0.5, 370.0)])


def yaz(ad, s, yol=None):
    s = s / np.max(np.abs(s)) * 0.36          # öteki efektlerle aynı tepe seviyesi; süren ses daha yüksek duyulur
    yol = yol or "ses/efekt/tasit_%s.ogg" % ad
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(HZ), "-ac", "1", "-i", "-",
                    "-c:a", "libvorbis", "-q:a", "4", yol], input=s.astype(np.float32).tobytes(), check=True)
    print("%-22s %.2f sn" % (yol, len(s) / HZ))


if __name__ == "__main__":
    for ad, fn in (("araba", araba), ("otobus", otobus), ("tren", tren), ("ucak", ucak), ("gemi", gemi)):
        yaz(ad, fn())
    yaz("baykus", baykus(), "ses/efekt/vuu.ogg")
