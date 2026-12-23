"""Kelime seslerini Whisper ile dinler: dosyanın adı ile içindeki söz tutuyor mu?

Kelime listesi scriptler/kelimeler.gd içinden okunur; ses/kelime/<dil>/<kelime>.ogg dosyaları tek tek yazıya
dökülür ve beklenen kelimeyle karşılaştırılır. Tek kelimelik kısa kayıtlarda Whisper yanılabilir: "FARK"
satırı kesin hata değildir, kulakla dinlenecekler listesidir. Proje klasöründe çalıştır.

    python araclar/ses_denetle.py            (iki dil)
    python araclar/ses_denetle.py tr         (yalnız Türkçe)

Gereken: faster-whisper (pip install faster-whisper). Model ilk koşuda iner (medium, ~1,5 GB).
"""
import os
import re
import sys

SAYI = {"en": ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten"],
        "tr": ["sıfır", "bir", "iki", "üç", "dört", "beş", "altı", "yedi", "sekiz", "dokuz", "on"]}


def dosya_adi(k):
    return k.lower().replace(" ", "_").translate(str.maketrans("çğıöşüâîû", "cgiosuaiu"))


def sade(s, dil):
    s = s.strip().replace("İ", "i").replace("I", "ı" if dil == "tr" else "i").lower()
    s = re.sub(r"[^\wçğıöşüâîû ]", "", s).strip()
    if s.isdigit() and int(s) < len(SAYI[dil]):
        s = SAYI[dil][int(s)]
    return s.translate(str.maketrans("âîû", "aiu"))


def kelimeler():
    kaynak = open("scriptler/kelimeler.gd", encoding="utf-8").read()
    return re.findall(r'"(\w+)": \{"en": "([^"]+)", "tr": "([^"]+)"\}', kaynak)


def main():
    from faster_whisper import WhisperModel
    diller = sys.argv[1:] or ["tr", "en"]
    model = WhisperModel("medium", device="cpu", compute_type="int8")
    fark = 0
    toplam = 0
    for dil in diller:
        gorulen = set()
        for anahtar, en, tr in kelimeler():
            soz = en if dil == "en" else tr
            for ek in ("", "_2", "_3"):
                yol = "ses/kelime/%s/%s%s.ogg" % (dil, dosya_adi(soz), ek)
                if yol in gorulen or not os.path.exists(yol):
                    continue
                gorulen.add(yol)
                toplam += 1
                parcalar, _ = model.transcribe(yol, language=dil, beam_size=5, vad_filter=False,
                                               condition_on_previous_text=False)
                duyulan = " ".join(p.text for p in parcalar)
                tamam = sade(duyulan, dil) == sade(soz, dil)
                fark += not tamam
                print("%s  %s  %-22s beklenen: %-16s duyulan: %s" % ("tamam" if tamam else "FARK ", dil, os.path.basename(yol), soz, duyulan.strip()), flush=True)
    print("TOPLAM %d dosya, %d fark" % (toplam, fark))


if __name__ == "__main__":
    main()
