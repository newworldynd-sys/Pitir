"""Boyama sayfaları: mevcut görsellerin koyu dış çizgisini ayırır, içini şeffaf bırakır.
Çıktı gorseller/boyama/<ad>.png (512x512). Oyunda çizgi katmanı çocuğun boyasının ÜSTÜNDE durur.
Kullanım: python araclar/boyama_uret.py"""
import os
from PIL import Image, ImageFilter

KOK = os.path.join(os.path.dirname(__file__), "..", "gorseller")
SAYFALAR = {
    "ordek": "banyo/ordek", "kelebek": "bahce/kelebek_1", "elma": "ikonlar/elma",
    "tavsan": "orman/tavsan", "baykus": "orman/baykus", "kus": "orman/kus",
    "kurbaga": "orman/kurbaga", "sincap": "orman/sincap", "agac": "agac/agac_5", "hediye": "efektler/hediye",
}
ESIK = 105          # bundan koyu pikseller çizgidir
CIZGI = (79, 28, 5)


def uret(ad, kaynak):
    im = Image.open(os.path.join(KOK, kaynak + ".png")).convert("RGBA")
    kutu = im.getbbox()
    im = im.crop(kutu)
    kenar = max(im.size)
    kare = Image.new("RGBA", (kenar, kenar), (0, 0, 0, 0))
    kare.paste(im, ((kenar - im.width) // 2, (kenar - im.height) // 2))
    kare = kare.resize((480, 480), Image.LANCZOS)
    r, g, b, a = kare.split()
    parlak = Image.merge("RGB", (r, g, b)).convert("L")
    maske = Image.eval(parlak, lambda v: 255 if v < ESIK else 0)
    maske = Image.composite(maske, Image.new("L", maske.size, 0), Image.eval(a, lambda v: 255 if v > 110 else 0))
    maske = maske.filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    cikti = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    cizgi = Image.new("RGBA", (480, 480), CIZGI + (255,))
    cizgi.putalpha(maske)
    cikti.paste(cizgi, (16, 16), cizgi)
    hedef = os.path.join(KOK, "boyama")
    os.makedirs(hedef, exist_ok=True)
    cikti.save(os.path.join(hedef, ad + ".png"))


if __name__ == "__main__":
    for ad, kaynak in SAYFALAR.items():
        uret(ad, kaynak)
        print("tamam:", ad)
