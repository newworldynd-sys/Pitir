#!/usr/bin/env python3
"""Karakter karelerinin dokunma maskelerini üretir.

Her gorseller/karakter/<ad>.png için gorseller/karakter/maske/<ad>.png (128x128, gri) yazar:
beyaz = Pıtır'ın gövdesi, siyah = boşluk. Oyun dokunuşun Pıtır'a gelip gelmediğini bu küçük
resimden okur; her dokunuşta 1024x1024 dokuyu geri okumaz (pitir.gd -> _maske).

Yeni bir karakter karesi eklenince ya da kare değişince yeniden çalıştır:
    python araclar/maske_uret.py gorseller/karakter
Gereken: pip install pillow
"""
import sys
from pathlib import Path

from PIL import Image

BOY = 128


def main() -> None:
    klasor = Path(sys.argv[1] if len(sys.argv) > 1 else "gorseller/karakter")
    cikis = klasor / "maske"
    cikis.mkdir(exist_ok=True)
    adet = 0
    for yol in sorted(klasor.glob("*.png")):
        resim = Image.open(yol)
        if resim.mode != "RGBA" or resim.size[0] < 512:
            continue                      # katman dosyaları (icme_sivi) kare değildir
        alfa = resim.getchannel("A").resize((BOY, BOY), Image.BILINEAR)
        alfa.save(cikis / yol.name, optimize=True)
        adet += 1
    print(f"{adet} maske yazıldı: {cikis}")


if __name__ == "__main__":
    main()
