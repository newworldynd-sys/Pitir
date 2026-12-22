"""Bir kozmetiği karakter pozlarının üstünde önizler; pitir.gd'deki KOZMETIK_YERI ve KOZMETIK tablolarını ayarlamak için.
Kullanım:
  python3 sapka_dene.py sapka gorseller/kozmetik/kasket.png '{"normal":[506,262,0],"dinliyor":[470,272,-0.28]}' 0.68 onizleme.png
İlk değer yuvadır: sapka | gozluk | boyun. Konumlar 1024'lük görsel pikseli: [x, y, dönüş_radyan].
"""
import json
import sys

from PIL import Image

yuva, yol, yerler, olcek, cikis = sys.argv[1], sys.argv[2], json.loads(sys.argv[3]), float(sys.argv[4]), sys.argv[5]
CAPA = {"sapka": 0.85, "gozluk": 0.5, "boyun": 0.25}[yuva]
kareler = []
for poz, (x, y, don) in yerler.items():
    taban = Image.open(f"gorseller/karakter/{poz}.png").convert("RGBA")
    k = Image.open(yol).convert("RGBA").resize((int(512 * olcek),) * 2)
    tuval = Image.new("RGBA", taban.size)
    tuval.paste(k, (int(x - k.width / 2), int(y - k.height * CAPA)))
    taban.alpha_composite(tuval.rotate(-don * 57.2958, resample=Image.BICUBIC, center=(x, y)))
    kareler.append(taban.crop((150, 0, 874, 860)).resize((290, 344)))
s = Image.new("RGBA", (290 * len(kareler), 344), (200, 230, 255, 255))
for i, k in enumerate(kareler):
    s.alpha_composite(k, (i * 290, 0))
s.save(cikis)
