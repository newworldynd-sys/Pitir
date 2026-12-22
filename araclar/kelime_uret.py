"""Pıtır'ın kelime seslerini hazırlar: ElevenLabs ile üretir ya da indirilmiş kayıtları oyuna uygun hale getirir.
Kelime listesi scriptler/kelimeler.gd içinden okunur. Proje klasöründe çalıştır. Gerekenler: numpy, ffmpeg.

  python3 araclar/kelime_uret.py metin en
      ElevenLabs sitesine yapıştırılacak metni yazar (<break> etiketi Multilingual v2 ve Flash'ta çalışır, v3 ve v4'te çalışmaz).
  python3 araclar/kelime_uret.py bol en kayit.mp3
      O metinden çıkan tek kaydı sessizliklerden böler, sırayla adlandırır. Metni iki kez okutursan ikinci okunuşu da alır.
  python3 araclar/kelime_uret.py isle en klasor/
      Ayrı ayrı indirilmiş dosyaları işler (apple.mp3, ball.mp3 ... / elma.mp3, dis_fircasi.mp3 ...).
  python3 araclar/kelime_uret.py efekt klasor/
      ElevenLabs'ten indirilen efektleri (kikirdama.mp3, yaprak.mp3 ...) kırpıp dengeler ve ses/efekt/ içine koyar.
  python3 araclar/kelime_uret.py pitir klasor/
      Pıtır'ın kelimesiz tepkilerini (selam.mp3, selam_2.mp3, sevinc.mp3 ...) kırpar, dengeler, ses/pitir/ içine koyar.
  python3 araclar/kelime_uret.py harf tr kayit.mp3
      (kayıt yerine klasör de verilebilir: a.wav, b.wav ...)
      Harf adlarının tek kaydını böler, ses/harf/tr/ içine koyar (c2 = ç, g2 = ğ, i2 = ı, o2 = ö, s2 = ş, u2 = ü).
  ELEVENLABS_API_KEY=... python3 araclar/kelime_uret.py uret en VOICE_ID [model]
      Hepsini ElevenLabs API ile üretir. Anahtarı koda ya da repoya yazma.
  Sona --eksik eklenirse (metin, bol, isle, uret) yalnız sesi henüz olmayan kelimelerle çalışır:
      python3 araclar/kelime_uret.py metin en --eksik   ->   python3 araclar/kelime_uret.py bol en yeni.mp3 --eksik

Her ses: baştaki ve sondaki sessizlik kırpılır, ses yüksekliği eşitlenir, tek kanal ogg olarak ses/kelime/<dil>/ içine yazılır.
"""
import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request

import numpy as np

HZ = 44100
KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def liste(dil):
    gd = open(os.path.join(KOK, "scriptler/kelimeler.gd"), encoding="utf-8").read()
    return re.findall(r'^\t"\w+": \{.*?"%s": "([^"]+)"' % dil, gd, re.M)


def buyut(k, dil):
    """İlk harfi büyütür; Türkçede i -> İ, ı -> I (yoksa "iki" "Iki" olur ve yanlış okunur)."""
    if dil == "tr" and k[0] in "iı":
        return {"i": "İ", "ı": "I"}[k[0]] + k[1:]
    return k[0].upper() + k[1:]


def dosya_adi(k):
    return k.lower().replace(" ", "_").translate(str.maketrans("çğıöşüâîû", "cgiosuaiu"))


def oku(yol):
    ham = subprocess.run(["ffmpeg", "-v", "error", "-i", yol, "-ac", "1", "-ar", str(HZ), "-f", "f32le", "-"],
                         check=True, stdout=subprocess.PIPE).stdout
    return np.frombuffer(ham, np.float32).copy()


def zarf(x, ms=10):
    """10 ms'lik pencerelerde ses seviyesi (dB, en yüksek pencereye göre)."""
    n = HZ * ms // 1000
    p = np.pad(x, (0, -len(x) % n)).reshape(-1, n)
    r = np.sqrt((p ** 2).mean(1))
    return 20 * np.log10(np.maximum(r, 1e-7) / max(r.max(), 1e-7)), n


def yaz(x, dil, ad, klasor="ses/kelime", seviye_db=-17, dongu=0):
    db, n = zarf(x)
    dolu = np.nonzero(db > -42)[0]
    if len(dolu) == 0:
        raise SystemExit("%s: kayıt sessiz" % ad)
    x = x[max(0, dolu[0] * n - (int(HZ * 0.03) if klasor == "ses/kelime" else 0)):(dolu[-1] + 1) * n + int(HZ * 0.10)]
    db, n = zarf(x)
    p = np.pad(x, (0, -len(x) % n)).reshape(-1, n)
    seviye = np.sqrt((p[db > -20] ** 2).mean())
    x = x * (10 ** (seviye_db / 20) / seviye)
    x = np.where(np.abs(x) > 0.6, np.sign(x) * (0.6 + 0.24 * np.tanh((np.abs(x) - 0.6) / 0.24)), x)   # yumuşak sınır
    f = int(HZ * 0.012)
    g = f if klasor == "ses/kelime" else int(HZ * 0.001)      # efekt vuruşu gecikmesin, yumuşamasın
    x[:g] *= np.linspace(0, 1, g)
    x[-f:] *= np.linspace(1, 0, f)
    if dongu:
        x = np.pad(x, (0, max(0, int(dongu * HZ) - len(x))))[:int(dongu * HZ)]
    yol = os.path.join(KOK, klasor, dil, ad + ".ogg")
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(HZ), "-ac", "1", "-i", "-",
                    "-c:a", "libvorbis", "-q:a", "5", yol], input=x.astype(np.float32).tobytes(), check=True)
    print("  %-14s %.2f sn" % (ad, len(x) / HZ))


def bol(x, adet):
    """Kaydı kelimelere böler: sessizlik eşiğini, parça sayısı tutana kadar dener."""
    db, n = zarf(x)
    for hedef in (adet, adet * 2, adet * 3):
        for esik in (-40, -45, -35, -50):
            ses = np.nonzero(db > esik)[0]
            if len(ses) == 0:
                continue
            bosluk = np.diff(ses)
            for ara in range(150, 14, -5):              # 1,5 sn'den 0,15 sn'ye
                kes = np.nonzero(bosluk > ara)[0]
                if len(kes) + 1 == hedef:
                    bas = np.r_[ses[0], ses[kes + 1]]
                    son = np.r_[ses[kes], ses[-1]]
                    return [x[max(0, b - 5) * n:(s + 13) * n] for b, s in zip(bas, son)]
    return None


def uret(metin, ses_kimligi, model, dil):
    govde = {"text": metin, "model_id": model, "voice_settings": {"stability": 0.6, "similarity_boost": 0.75, "speed": 0.9}}
    if "v2_5" in model or "v3" in model:
        govde["language_code"] = dil
    istek = urllib.request.Request(
        "https://api.elevenlabs.io/v1/text-to-speech/%s?output_format=mp3_44100_128" % ses_kimligi,
        data=json.dumps(govde).encode(), headers={"xi-api-key": os.environ["ELEVENLABS_API_KEY"], "Content-Type": "application/json"})
    try:
        return urllib.request.urlopen(istek, timeout=60).read()
    except urllib.error.HTTPError as h:
        raise SystemExit("ElevenLabs hatası %s: %s" % (h.code, h.read().decode("utf-8", "replace")[:400]))


# Oyundaki yerine göre efekt düzeltmeleri. db: hedef yükseklik (hepsi birbirine göre dengeli) · kes: kayıttan alınacak
# bölüm (sn) · yumusak: baş/son geçişi · hp: alt frekans süzgeci (Hz) · hiz: çalma hızı, perdeyi de değiştirir ·
# don: döngü uzunluğu · yinele: (kaç sn sonra, hız, genlik) ikinci kopya
EFEKT_AYAR = {
    "kikirdama": {"db": -16, "kes": (0.0, 1.34), "yumusak": .03},              # tepki 1,5 sn sürüyor
    "hapsu": {"db": -18},
    "mirlama": {"db": -20, "kes": (1.18, 2.76), "yumusak": .12},               # okşarken 1,5 sn'de bir yinelenir
    "horlama": {"db": -21, "don": 3.2},                                        # uyku nefesiyle aynı uzunlukta döner
    "adim": {"db": -20, "kes": (0.08, 0.30)},                                  # tek adım; kod her adımda çalar
    "yaprak": {"db": -19}, "meyve_dus": {"db": -16}, "kelebek": {"db": -23}, "karistirma": {"db": -18},
    "kurulama": {"db": -24, "kes": (0.2, 1.2), "yumusak": .08},                # 0,9 sn'de bir
    "boing": {"db": -17, "kes": (0.0, 0.85), "yumusak": .002},
    "pop": {"db": -17, "kes": (0.3, 0.46)},
    "citir": {"db": -18, "kes": (0.38, 1.12), "yinele": (0.72, 0.93, 0.6)},    # yeme pozu 1,6 sn: iki lokma
    "ding": {"db": -21}, "yildiz": {"db": -21},
    "tik": {"db": -22, "kes": (0.905, 0.99), "hp": 200},
    "isik": {"db": -21, "kes": (0.79, 0.93), "hp": 150},
    "kopuk": {"db": -19, "kes": (0.48, 1.5), "hp": 150},
    "vik": {"db": -18},
    # ritim oyununda sırayı ayırt ettiren iki davul: çocuğunki kalın, Pıtır'ınki belirgin ince
    "davul_cocuk": {"db": -14, "hiz": 0.84}, "davul_pitir": {"db": -14, "hiz": 1.45},
    "su": {"db": -19, "kes": (0.0, 1.1), "yumusak": .001},
    "dus": {"db": -23, "kes": (0.25, 1.4), "yumusak": .13, "hp": 300},         # 0,9 sn'de bir
    "fircalama": {"db": -23, "kes": (0.55, 1.13), "yumusak": .04, "hp": 200},  # 0,5 sn'de bir
    "sulama": {"db": -23, "kes": (0.15, 1.3), "yumusak": .12, "hp": 150},      # 0,9 sn'de bir
    "ruzgar": {"db": -23, "kes": (0.15, 1.5), "yumusak": .1, "hp": 150},
    # orman hayvanları: baştaki sessizlik atılır, dokunuşla aynı anda duyulsun
    "hayvan_kus": {"db": -19, "kes": (0.24, 1.46), "yumusak": .01}, "hayvan_baykus": {"db": -19, "kes": (0.24, 1.6), "yumusak": .01},
    "hayvan_kurbaga": {"db": -18, "kes": (0.15, 0.56), "yumusak": .005}, "hayvan_sincap": {"db": -19, "kes": (0.44, 1.16), "yumusak": .01},
    "hayvan_kirpi": {"db": -19, "kes": (0.17, 1.42), "yumusak": .01}, "hayvan_tavsan": {"db": -19, "kes": (0.28, 1.42), "yumusak": .01},
}


def hizla(x, h):
    return np.interp(np.arange(0, len(x) - 1, h), np.arange(len(x)), x)


def efektler(klasor):
    from scipy.signal import butter, sosfiltfilt
    for f in sorted(os.listdir(klasor)):
        ad, uz = os.path.splitext(f)
        if uz.lower() not in (".mp3", ".wav", ".ogg", ".m4a"):
            continue
        a = EFEKT_AYAR.get(ad, {})
        x = oku(os.path.join(klasor, f))
        x = sosfiltfilt(butter(2, a.get("hp", 60) / (HZ / 2), "highpass", output="sos"), x)
        if "hiz" in a:
            x = hizla(x, a["hiz"])
        if "kes" in a:
            x = x[int(a["kes"][0] * HZ):int(a["kes"][1] * HZ)]
        g = int(a.get("yumusak", .001) * HZ)
        son = max(g, min(len(x) // 5, int(.06 * HZ)))
        x[:g] *= np.linspace(0, 1, g)
        x[-son:] *= np.linspace(1, 0, son)
        if "yinele" in a:
            ara, hiz, gen = a["yinele"]
            y = hizla(x, hiz) * gen
            b = int(ara * HZ)
            x = np.pad(x, (0, max(0, b + len(y) - len(x))))
            x[b:b + len(y)] += y
        yaz(x, "", ad, "ses/efekt", a.get("db", -20), a.get("don", 0))


# Pıtır'ın tepkileri: en uzun süre (sn), poz bitmeden ses bitsin diye. Perde hepsinde aynı olmalı ki tek karakter duyulsun.
PITIR_SURE = {"selam": 1.1, "sevinc": 1.25, "saskin": 1.25, "merak": 0.8, "lezzet": 1.25, "ihh": 1.1, "ce": 1.0,
              "hoop": 1.35, "esneme": 1.55, "ohh": 1.2}
PITIR_HIZ = 1.0


def pitir(klasor):
    gelen = set()
    for f in sorted(os.listdir(klasor)):
        ad, uz = os.path.splitext(f)
        tur = re.sub(r"_[23]$", "", ad)
        if uz.lower() not in (".mp3", ".wav", ".ogg", ".m4a") or tur not in PITIR_SURE:
            continue
        x = hizla(oku(os.path.join(klasor, f)), PITIR_HIZ)
        db, n = zarf(x)
        x = x[np.nonzero(db > -35)[0][0] * n:][:int((PITIR_SURE[tur] - .1) * HZ)]
        g = int(.08 * HZ)
        x[-g:] *= np.linspace(1, 0, g)
        yaz(x, "", ad, "ses/pitir", -18)
        gelen.add(tur)
    print("Eksik: " + (", ".join(a for a in PITIR_SURE if a not in gelen) or "yok"))


# Harfler: tek kayıt (harf adları sırayla, aralarında boşluk) harf sayısı kadar parçaya bölünür.
HARFLER = {"tr": "abcçdefgğhıijklmnoöprsştuüvyz", "en": "abcdefghijklmnopqrstuvwxyz"}
HARF_ADI = {"ç": "c2", "ğ": "g2", "ı": "i2", "ö": "o2", "ş": "s2", "ü": "u2"}


HARF_TAKMA = {"c_cengel": "c2", "g_yumusak": "g2", "i_noktasiz": "i2", "i_noktali": "i", "o_noktali": "o2",
              "s_cengel": "s2", "u_noktali": "u2"}


def harfler(dil, kayit):
    if os.path.isdir(kayit):          # ayrı ayrı kesilmiş dosyalar: a.wav, c2.wav ya da c_cengel.wav ...
        gelen = set()
        for f in sorted(os.listdir(kayit)):
            ad, uz = os.path.splitext(f)
            ad = HARF_TAKMA.get(ad.lower(), ad.lower())
            if uz.lower() in (".mp3", ".wav", ".ogg", ".m4a") and ad in [HARF_ADI.get(h, h) for h in HARFLER[dil]]:
                yaz(oku(os.path.join(kayit, f)), dil, ad, "ses/harf")
                gelen.add(ad)
        print("Eksik: " + (", ".join(h for h in HARFLER[dil] if HARF_ADI.get(h, h) not in gelen) or "yok"))
        return
    parca = bol(oku(kayit), len(HARFLER[dil]))
    if parca is None or len(parca) != len(HARFLER[dil]):
        raise SystemExit("Kayıt %d harfe bölünemedi. Aralara daha uzun boşluk koyup yeniden üret." % len(HARFLER[dil]))
    for h, p in zip(HARFLER[dil], parca):
        yaz(p, dil, HARF_ADI.get(h, h), "ses/harf")
    print("Bitti. Sırayla dinle: dosya adı ile harf tutuyor mu?")


def main():
    sys.stdout.reconfigure(encoding="utf-8")      # Windows konsolunda ş, ğ, ı yazılabilsin
    if len(sys.argv) == 3 and sys.argv[1] == "pitir":
        return pitir(sys.argv[2])
    if len(sys.argv) == 4 and sys.argv[1] == "harf" and sys.argv[2] in HARFLER:
        return harfler(sys.argv[2], sys.argv[3])
    if len(sys.argv) == 3 and sys.argv[1] == "efekt":
        return efektler(sys.argv[2])
    if len(sys.argv) < 3 or sys.argv[1] not in ("metin", "bol", "isle", "uret") or sys.argv[2] not in ("en", "tr"):
        raise SystemExit(__doc__)
    eksik_mi = "--eksik" in sys.argv
    if eksik_mi:
        sys.argv.remove("--eksik")
    is_, dil = sys.argv[1:3]
    kelimeler = liste(dil)
    if eksik_mi:      # yalnız sesi henüz olmayan kelimeler: yeni eklenenleri eskileri bozmadan üretmek için
        kelimeler = [k for k in kelimeler if not os.path.exists(os.path.join(KOK, "ses/kelime", dil, dosya_adi(k) + ".ogg"))]
        if not kelimeler:
            raise SystemExit("Eksik kelime yok.")
    if is_ == "metin":
        print("\n".join('%s.\n<break time="1.5s" />' % buyut(k, dil) for k in kelimeler))
    elif is_ == "bol":
        parca = bol(oku(sys.argv[3]), len(kelimeler))
        if parca is None:
            raise SystemExit("Kayıt %d kelimeye bölünemedi. Aralara daha uzun boşluk koy ya da kelimeleri ayrı indirip 'isle' kullan." % len(kelimeler))
        for i, p in enumerate(parca):
            tur = i // len(kelimeler)
            yaz(p, dil, dosya_adi(kelimeler[i % len(kelimeler)]) + ("_%d" % (tur + 1) if tur else ""))
        print("Bitti. Dosyaları sırayla dinleyip ad ile sesin tuttuğunu kontrol et.")
    elif is_ == "isle":
        eksik = []
        for k in kelimeler:
            bulundu = False
            for ek in ("", "_2", "_3"):
                for uz in ("mp3", "wav", "ogg", "m4a"):
                    y = os.path.join(sys.argv[3], "%s%s.%s" % (dosya_adi(k), ek, uz))
                    if os.path.exists(y):
                        yaz(oku(y), dil, dosya_adi(k) + ek)
                        bulundu = True
                        break
            if not bulundu:
                eksik.append(dosya_adi(k))
        print("Eksik: " + ", ".join(eksik) if eksik else "Hepsi tamam.")
    else:
        if not os.environ.get("ELEVENLABS_API_KEY"):
            raise SystemExit("Önce ELEVENLABS_API_KEY ortam değişkenini ayarla.")
        model = sys.argv[4] if len(sys.argv) > 4 else "eleven_multilingual_v2"
        import tempfile
        for k in kelimeler:
            with tempfile.NamedTemporaryFile(suffix=".mp3") as g:
                g.write(uret(buyut(k, dil) + ".", sys.argv[3], model, dil))
                g.flush()
                yaz(oku(g.name), dil, dosya_adi(k))
        print("Bitti. Hepsini bir kez dinle; beğenmediğini tek tek yeniden üret.")


main()
