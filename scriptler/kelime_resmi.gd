extends RefCounted
## Kelimelerin resimleri: "Bul bakalım" kartları ve albümdeki kelime çıkartmaları buradan çizilir.
## Resmi olmayan kelime (burun, ağaç...) için var_mi() false döner; o kelime resimli yerlerde kullanılmaz.

const NESNE := {
	"elma": "ikonlar/elma", "armut": "yiyecek/armut", "cilek": "yiyecek/cilek", "muz": "yiyecek/muz",
	"havuc": "yiyecek/havuc", "sut": "yiyecek/sut", "brokoli": "yiyecek/brokoli", "top": "bahce/top",
	"cicek": "bahce/cicek", "kelebek": "bahce/kelebek_1", "sepet": "bahce/sepet", "sabun": "banyo/sabun",
	"ordek": "banyo/ordek", "havlu": "banyo/havlu", "dis_fircasi": "banyo/dis_fircasi",
	"davul": "ikonlar/davul", "ay": "ikonlar/ay", "kalp": "efektler/kalp", "yildiz": "efektler/yildiz",
	"kase": "mutfak/kase", "kasik": "mutfak/kasik", "bardak": "mutfak/bardak",
	"gozluk": "kozmetik/gozluk_yuvarlak", "atki": "kozmetik/atki", "papyon": "kozmetik/papyon",
	"tac": "kozmetik/tac", "sapka": "kozmetik/kasket",
	"daire": "atolye/daire", "kare": "atolye/kare", "ucgen": "atolye/ucgen", "yaprak": "efektler/yaprak",
	"tavsan": "orman/tavsan", "sincap": "orman/sincap", "kus": "orman/kus", "kirpi": "orman/kirpi",
	"baykus": "orman/baykus", "kurbaga": "orman/kurbaga", "agac": "agac/agac_5",
	"balik": "plaj/balik", "yengec": "plaj/yengec", "deniz_yildizi": "plaj/deniz_yildizi", "kabuk": "plaj/kabuk",
	"araba": "yol/araba", "otobus": "yol/otobus", "tren": "yol/tren", "ucak": "yol/ucak", "gemi": "yol/gemi",
	"salyangoz": "zit/salyangoz", "tuy": "civciv/tuy",
	"kova": "plaj/kova", "kum_kalesi": "plaj/kale", "marti": "plaj/marti", "hediye": "efektler/hediye",
}
## Yalnız albümde: tek başına sorulunca karışır ama duyulduğu yerin hatırası olarak yeterlidir.
const ALBUM_EK := {
	"yumurta": "civciv/yumurta", "civciv": "civciv/civciv", "tavuk": "civciv/tavuk",
	"karahindiba": "bahce/karahindiba", "papagan": "arkadas/papagan",
	"tohum": "bahce/tohum", "kopuk": "efektler/kopuk", "ruzgar": "bahce/ruzgar_gulu", "su": "efektler/damla",
	"can": "kozmetik/can_tasma", "oda_atolye": "ikonlar/oda_atolye", "oda_orman": "ikonlar/oda_orman", "oda_plaj": "ikonlar/oda_plaj", "oda_yol": "ikonlar/oda_yol",
	"sicak": "zit/sicak", "soguk": "zit/soguk", "acik": "zit/kapi_acik", "kapali": "zit/kapi_kapali",
	"ac": "civciv/civciv_ac", "tok": "civciv/civciv_tok",
	"hizli": "orman/tavsan", "yavas": "zit/salyangoz", "bos": "mutfak/bardak",
	"gunduz": "zit/gunduz", "gece": "zit/gece", "yagmur": "zit/yagmur",
	"mutlu": "karakter/sevinc", "uzgun": "karakter/uzgun", "saskin": "karakter/sasirma", "uykulu": "karakter/uykulu",
	"kizgin": "karakter/kizgin", "korkmus": "karakter/korkmus",
	"isik": "duygu/lamba", "yatak": "duygu/yatak",
	"oda_yatak": "ikonlar/oda_yatak", "oda_mutfak": "ikonlar/oda_mutfak", "oda_banyo": "ikonlar/oda_banyo",
	"oda_bahce": "ikonlar/oda_bahce",
}
const RENK := {
	"kirmizi": Color(0.93, 0.24, 0.22), "mavi": Color(0.25, 0.56, 0.96), "sari": Color(1.0, 0.84, 0.2),
	"yesil": Color(0.36, 0.76, 0.36), "mor": Color(0.62, 0.4, 0.86), "turuncu": Color(1.0, 0.58, 0.14),
	"pembe": Color(1.0, 0.56, 0.76),
}
const SAYI := ["bir", "iki", "uc", "dort", "bes"]
## Duygular: Pıtır'ın yüzleri (resimleri ALBUM_EK'te). "Bul bakalım"ın duygu turunda sorulur.
## Zıt anlamlı çiftler: "Düşün"ün zıt sorusunda iki resim yan yana durur, Pıtır birini söyler.
const ZIT := [["sicak", "soguk"], ["dolu", "bos"], ["acik", "kapali"], ["hizli", "yavas"], ["gunduz", "gece"],
	["ac", "tok"]]
const DUYGU := ["mutlu", "uzgun", "saskin", "uykulu", "kizgin", "korkmus"]
const YILDIZ_YERI := [
	[Vector2(0, 0)],
	[Vector2(-58, 0), Vector2(58, 0)],
	[Vector2(0, -62), Vector2(-62, 48), Vector2(62, 48)],
	[Vector2(-58, -58), Vector2(58, -58), Vector2(-58, 58), Vector2(58, 58)],
	[Vector2(-66, -66), Vector2(66, -66), Vector2(0, 0), Vector2(-66, 66), Vector2(66, 66)],
]
## Katmanlı çizilenler: [[doku, renk], ...]
const KATMANLI := {
	"balon": [["balon/yuvarlak_dolgu", Color(1.0, 0.56, 0.76)], ["balon/yuvarlak_cizgi", Color.WHITE]],
	"saksi": [["bahce/saksi_dolgu", Color(1.0, 0.58, 0.14)], ["bahce/saksi_cizgi", Color.WHITE]],
	"meyve_suyu": [["mutfak/bardak_sivi", Color(1.0, 0.58, 0.14)], ["mutfak/bardak", Color.WHITE]],
	"dolu": [["mutfak/bardak_sivi", Color(0.25, 0.56, 0.96)], ["mutfak/bardak", Color.WHITE]],
}


static func var_mi(anahtar: String) -> bool:
	for sozluk in [NESNE, ALBUM_EK]:           # görseli henüz üretilmemiş olabilir
		if sozluk.has(anahtar):
			return ResourceLoader.exists("res://gorseller/%s.png" % sozluk[anahtar])
	return NESNE.has(anahtar) or ALBUM_EK.has(anahtar) or RENK.has(anahtar) or SAYI.has(anahtar) or KATMANLI.has(anahtar)


## boyut x boyut bir alan içine kelimenin resmini çizer (sol üst köşesi 0,0).
static func yap(anahtar: String, boyut: float) -> Control:
	var kok := Control.new()
	kok.size = Vector2(boyut, boyut)
	kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if RENK.has(anahtar):
		kok.add_child(_resim("balon/yuvarlak_dolgu", boyut, RENK[anahtar]))
		kok.add_child(_resim("balon/yuvarlak_cizgi", boyut))
	elif SAYI.has(anahtar):
		var n := SAYI.find(anahtar)
		var parca := boyut * 0.43
		for yer in YILDIZ_YERI[n]:
			var r := _resim("efektler/yildiz", parca)
			r.position = Vector2(boyut, boyut) / 2.0 + yer * (boyut / 240.0) - Vector2(parca, parca) / 2.0
			kok.add_child(r)
	elif KATMANLI.has(anahtar):
		for k in KATMANLI[anahtar]:
			kok.add_child(_resim(k[0], boyut, k[1]))
	else:
		kok.add_child(_resim(NESNE.get(anahtar, ALBUM_EK.get(anahtar, "efektler/yildiz")), boyut))
	return kok


static func _resim(ad: String, boyut: float, renk: Color = Color.WHITE) -> TextureRect:
	var r := TextureRect.new()
	r.texture = load("res://gorseller/%s.png" % ad)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.size = Vector2(boyut, boyut)
	r.modulate = renk
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r
