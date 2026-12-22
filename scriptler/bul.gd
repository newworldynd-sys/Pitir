extends CanvasLayer
## "Bul bakalım": Pıtır bir kelime söyler, çocuk kartlardan doğrusuna dokunur.
## Yanlışın cezası yoktur: kart sallanıp solar, Pıtır kelimeyi yineler; kalan kart zaten doğrudur.
## Üç tür tur vardır: nesne (elma, ördek...), renk (aynı balon, başka renkler), sayı (kaç yıldız).
## Beş tur bir settir; set bitince Pıtır alkışlar ve yeni set başlar. Yazı yoktur.

signal acildi
signal kapandi

const SAHNE := Vector2(1080, 1920)
const TASMA := Vector2(900, 900)
const ZEMIN := Color(1.0, 0.91, 0.8)
const CIZGI := Color(0.31, 0.11, 0.02)
const SET_TURU := 5
const KART_Y := 1010.0
const NESNE := {
	"elma": "ikonlar/elma", "armut": "yiyecek/armut", "cilek": "yiyecek/cilek", "muz": "yiyecek/muz",
	"havuc": "yiyecek/havuc", "sut": "yiyecek/sut", "brokoli": "yiyecek/brokoli", "top": "bahce/top",
	"cicek": "bahce/cicek", "kelebek": "bahce/kelebek_1", "sepet": "bahce/sepet", "sabun": "banyo/sabun",
	"ordek": "banyo/ordek", "havlu": "banyo/havlu", "dis_fircasi": "banyo/dis_fircasi",
	"davul": "ikonlar/davul", "ay": "ikonlar/ay", "kalp": "efektler/kalp", "yildiz": "efektler/yildiz",
	"kase": "mutfak/kase", "kasik": "mutfak/kasik", "bardak": "mutfak/bardak",
	"gozluk": "kozmetik/gozluk_yuvarlak", "atki": "kozmetik/atki", "papyon": "kozmetik/papyon",
	"tac": "kozmetik/tac", "sapka": "kozmetik/kasket",
}
const RENK := {
	"kirmizi": Color(0.93, 0.24, 0.22), "mavi": Color(0.25, 0.56, 0.96), "sari": Color(1.0, 0.84, 0.2),
	"yesil": Color(0.36, 0.76, 0.36), "mor": Color(0.62, 0.4, 0.86), "turuncu": Color(1.0, 0.58, 0.14),
	"pembe": Color(1.0, 0.56, 0.76),
}
## Yan yana konunca küçük çocuğun karıştıracağı renk çiftleri: aynı turda birlikte çıkmaz.
const YAKIN_RENK := [["kirmizi", "turuncu"], ["kirmizi", "pembe"], ["mor", "mavi"], ["mor", "pembe"], ["sari", "turuncu"]]
const SAYI := ["bir", "iki", "uc", "dort", "bes"]
const YILDIZ_YERI := [
	[Vector2(0, 0)],
	[Vector2(-58, 0), Vector2(58, 0)],
	[Vector2(0, -62), Vector2(-62, 48), Vector2(62, 48)],
	[Vector2(-58, -58), Vector2(58, -58), Vector2(-58, 58), Vector2(58, 58)],
	[Vector2(-66, -66), Vector2(66, -66), Vector2(0, 0), Vector2(-66, 66), Vector2(66, 66)],
]

var dugme: Button
var kok: Control
var pitir_resmi: TextureButton
var kart_kutusu: Control
var yildizlar: Array[TextureRect] = []
var kartlar: Array[Button] = []
var hedef := ""
var tur_no := 0
var yanlis := 0
var kilitli := true
var sira := 0                # açılıp kapanınca bekleyen işler iptal olsun
var son_hedefler: Array[String] = []


func _ready() -> void:
	layer = 16
	dugme = Button.new()
	dugme.position = Vector2(24, 158)
	dugme.size = Vector2(124, 124)
	var st := _stil(Color(1, 0.96, 0.88, 0.95), 62, 6)
	for ad in ["normal", "hover", "pressed", "focus"]:
		dugme.add_theme_stylebox_override(ad, st)
	for o in [["ikonlar/elma", Vector2(10, 46), 58.0], ["banyo/ordek", Vector2(58, 48), 58.0], ["efektler/yildiz", Vector2(36, 6), 50.0]]:
		var r := _resim(o[0], o[2])
		r.position = o[1]
		dugme.add_child(r)
	dugme.pressed.connect(ac)
	add_child(dugme)

	kok = Control.new()
	kok.size = SAHNE
	kok.visible = false
	add_child(kok)
	var zemin := ColorRect.new()
	zemin.color = ZEMIN
	zemin.position = -TASMA
	zemin.size = SAHNE + TASMA * 2.0
	zemin.mouse_filter = Control.MOUSE_FILTER_STOP
	kok.add_child(zemin)

	pitir_resmi = TextureButton.new()       # dokununca kelimeyi yineler
	pitir_resmi.ignore_texture_size = true
	pitir_resmi.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	pitir_resmi.position = Vector2(240, 190)
	pitir_resmi.size = Vector2(600, 600)
	pitir_resmi.pivot_offset = Vector2(300, 560)
	pitir_resmi.pressed.connect(_yinele)
	kok.add_child(pitir_resmi)

	kart_kutusu = Control.new()
	kart_kutusu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(kart_kutusu)

	for i in SET_TURU:
		var y := _resim("efektler/yildiz", 96.0)
		y.position = Vector2(540 - SET_TURU * 60 + i * 120 + 12, 1560)
		y.pivot_offset = Vector2(48, 48)
		kok.add_child(y)
		yildizlar.append(y)

	var kapat_dugme := TextureButton.new()
	kapat_dugme.texture_normal = load("res://gorseller/ikonlar/kapat.png")
	kapat_dugme.ignore_texture_size = true
	kapat_dugme.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	kapat_dugme.position = Vector2(24, 24)
	kapat_dugme.size = Vector2(130, 130)
	kapat_dugme.pressed.connect(kapat)
	kok.add_child(kapat_dugme)


func acik_mi() -> bool:
	return kok.visible


func ac() -> void:
	if kok.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	Kelimeler.sus()
	SesYoneticisi.pitir_sus()
	kok.visible = true
	dugme.visible = false
	sira += 1
	acildi.emit()
	_set_basla()


func kapat() -> void:
	if not kok.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	sira += 1
	kilitli = true
	Kelimeler.sus()
	kok.visible = false
	dugme.visible = true
	OyunDurumu.kaydet()
	kapandi.emit()


## Kaç set bitirildi: zorluk buna göre artar (ilk set iki kartla ve yalnız nesnelerle).
func _biten_set() -> int:
	return int(OyunDurumu.veri.get("etkinlik", {}).get("bul", 0))


func _set_basla() -> void:
	tur_no = 0
	for y in yildizlar:
		y.modulate = Color(0.45, 0.3, 0.2, 0.22)
		y.scale = Vector2.ONE
	_tur_basla()


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	yanlis = 0
	for k in kartlar:
		k.queue_free()
	kartlar.clear()
	var setler := _biten_set()
	var adet := 2 if setler == 0 else 3
	var tur := "nesne"
	if setler >= 1 and tur_no in [1, 3]:
		tur = "renk"
	if setler >= 2 and tur_no == 4:
		tur = "sayi"
	var secenekler := _secenekler(tur, adet)
	hedef = secenekler[0]
	son_hedefler.append(hedef)
	if son_hedefler.size() > 8:
		son_hedefler.pop_front()
	secenekler.shuffle()
	var gen := 400.0 if adet == 2 else 310.0
	var ara := 60.0 if adet == 2 else 25.0
	var sol := (SAHNE.x - adet * gen - (adet - 1) * ara) / 2.0
	for i in adet:
		var k := _kart(tur, secenekler[i], gen)
		k.position = Vector2(sol + i * (gen + ara), KART_Y)
		k.scale = Vector2.ZERO
		kart_kutusu.add_child(k)
		kartlar.append(k)
		var tw := k.create_tween()
		tw.tween_interval(0.08 * i)
		tw.tween_property(k, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_poz("merak_yana")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(0.55).timeout
	if benim != sira:
		return
	await _soyle()
	if benim != sira:
		return
	kilitli = false


## İlk öğe hedeftir. Son sorulanlar bir süre yinelenmez.
func _secenekler(tur: String, adet: int) -> Array:
	var havuz: Array = (NESNE.keys() if tur == "nesne" else RENK.keys() if tur == "renk" else SAYI.duplicate())
	var adaylar: Array = havuz.filter(func(a): return not son_hedefler.has(a))
	if adaylar.is_empty():
		adaylar = havuz
	var secilen: Array = [adaylar.pick_random()]
	havuz.shuffle()
	for a in havuz:
		if secilen.size() >= adet:
			break
		if secilen.has(a):
			continue
		if tur == "renk" and secilen.any(func(s): return YAKIN_RENK.has([s, a]) or YAKIN_RENK.has([a, s])):
			continue
		secilen.append(a)
	return secilen


func _kart(tur: String, ad: String, gen: float) -> Button:
	var k := Button.new()
	k.size = Vector2(gen, gen + 50.0)
	k.pivot_offset = k.size / 2.0
	var st := _stil(Color(1, 0.99, 0.95), 46, 7)
	for a in ["normal", "hover", "pressed", "focus", "disabled"]:
		k.add_theme_stylebox_override(a, st)
	var orta := k.size / 2.0
	var ic := gen - 70.0
	match tur:
		"nesne":
			var r := _resim(NESNE[ad], ic)
			r.position = orta - Vector2(ic, ic) / 2.0
			k.add_child(r)
		"renk":
			for parca in ["dolgu", "cizgi"]:
				var r := _resim("balon/yuvarlak_" + parca, ic)
				r.position = orta - Vector2(ic, ic) / 2.0
				if parca == "dolgu":
					r.modulate = RENK[ad]
				k.add_child(r)
		"sayi":
			var n := SAYI.find(ad) + 1
			for yer in YILDIZ_YERI[n - 1]:
				var r := _resim("efektler/yildiz", 104.0)
				r.position = orta + yer * (gen / 310.0) - Vector2(52, 52)
				k.add_child(r)
	k.pressed.connect(_secildi.bind(k, ad))
	return k


func _secildi(k: Button, ad: String) -> void:
	if kilitli or k.disabled:
		return
	if ad == hedef:
		_dogru(k)
	else:
		_yanlis(k)


func _dogru(k: Button) -> void:
	var benim := sira
	kilitli = true
	SesYoneticisi.efekt("ding", 0.05)
	_poz("sevinc")
	_zipla()
	for d in kartlar:
		if d != k:
			d.create_tween().tween_property(d, "modulate:a", 0.0, 0.25)
	k.z_index = 1
	var tw := k.create_tween()
	tw.tween_property(k, "scale", Vector2(1.18, 1.18), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(k, "position:x", (SAHNE.x - k.size.x) / 2.0, 0.3).set_trans(Tween.TRANS_SINE)
	var y := yildizlar[tur_no]
	var ty := y.create_tween()
	ty.tween_property(y, "modulate", Color.WHITE, 0.15)
	ty.parallel().tween_property(y, "scale", Vector2(1.5, 1.5), 0.15)
	ty.tween_property(y, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(0.5).timeout
	if benim != sira:
		return
	await _soyle()          # doğru kartın adı bir kez daha: resim ile ses eşleşsin
	if benim != sira:
		return
	await get_tree().create_timer(0.35).timeout
	if benim != sira:
		return
	tur_no += 1
	if tur_no >= SET_TURU:
		await _kutla()
		if benim != sira:
			return
		_set_basla()
	else:
		_tur_basla()


func _yanlis(k: Button) -> void:
	var benim := sira
	yanlis += 1
	k.disabled = true
	SesYoneticisi.efekt("boing", 0.1, -6.0)
	_poz("yan_bak")
	var x := k.position.x
	var tw := k.create_tween()
	for i in 3:
		tw.tween_property(k, "position:x", x + 16.0, 0.05)
		tw.tween_property(k, "position:x", x - 16.0, 0.05)
	tw.tween_property(k, "position:x", x, 0.05)
	tw.parallel().tween_property(k, "modulate", Color(1, 1, 1, 0.35), 0.3)
	kilitli = true
	await get_tree().create_timer(0.6).timeout
	if benim != sira:
		return
	_poz("gosterme")
	await _soyle()
	if benim != sira:
		return
	kilitli = false


func _kutla() -> void:
	OyunDurumu.etkinlik_say("bul")
	_poz("alkis")
	SesYoneticisi.efekt("yildiz", 0.0, -4.0)
	SesYoneticisi.pitir_sesi("sevinc", 0.0)
	for i in yildizlar.size():
		var y := yildizlar[i]
		var tw := y.create_tween()
		tw.tween_interval(0.08 * i)
		tw.tween_property(y, "position:y", y.position.y - 70.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(y, "position:y", y.position.y, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	for i in 3:
		_zipla()
		await get_tree().create_timer(0.55).timeout
	await get_tree().create_timer(0.5).timeout


## Pıtır'a dokununca kelime yeniden söylenir.
func _yinele() -> void:
	if kilitli or hedef == "":
		return
	var benim := sira
	kilitli = true
	_zipla()
	await _soyle()
	if benim == sira:
		kilitli = false


## Hedef kelimeyi söyler ve söyleyiş bitene kadar bekler (ses yoksa kısa bir an).
func _soyle() -> void:
	var sn: float = Kelimeler.hemen(hedef)
	var tw := pitir_resmi.create_tween()
	tw.tween_property(pitir_resmi, "scale", Vector2(1.04, 0.97), 0.12)
	tw.tween_property(pitir_resmi, "scale", Vector2.ONE, 0.2)
	await get_tree().create_timer(maxf(sn, 0.3) + 0.1).timeout


func _poz(ad: String) -> void:
	pitir_resmi.texture_normal = load("res://gorseller/karakter/%s.png" % ad)


func _zipla() -> void:
	var tw := pitir_resmi.create_tween()
	tw.tween_property(pitir_resmi, "position:y", 150.0, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(pitir_resmi, "position:y", 190.0, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _resim(ad: String, boyut: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = load("res://gorseller/%s.png" % ad)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.size = Vector2(boyut, boyut)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _stil(renk: Color, kose: int, kenar: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = renk
	st.border_color = CIZGI
	st.set_border_width_all(kenar)
	st.set_corner_radius_all(kose)
	st.shadow_color = Color(0, 0, 0, 0.14)
	st.shadow_size = 6
	return st
