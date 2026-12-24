extends CanvasLayer
## "Pıtır'a öğret": roller değişir. Ortada bir resim durur, Pıtır onun için bir şey söyler; kimi zaman yanılır.
## Çocuk "evet" (yeşil tik) ya da "hayır" (kırmızı çarpı) der.
## - ad: muza bakıp "elma" der.      - renk: kırmızı balona "mavi" der.
## - sayi: üç topa "beş" der; söylediği rakam balonunda da görünür.
## Pıtır yanılmışsa ve çocuk "hayır" dediyse ikinci adım gelir: çocuk doğrusunu gösterir.
##   ad ve renkte Pıtır'ın söylediği şeyin resmini (elma hangisi?), sayıda doğru rakamı seçer.
##   Sonra Pıtır doğrusunu söyler ve sevinir: çocuk ona öğretmiştir.
## Yanlış düğmede düğme sallanır, Pıtır sözünü yineler; ceza, süre, puan yoktur. Beş soru bir settir.

signal acildi
signal kapandi

const SAHNE := Vector2(1080, 1920)
const TASMA := Vector2(900, 900)
const ZEMIN := Color(0.99, 0.95, 0.85)
const CIZGI := Color(0.31, 0.11, 0.02)
const YAZI_TIPI := "res://yazitipi/harf.ttf"
const R := preload("res://scriptler/kelime_resmi.gd")
const SET_TURU := 5
const RESIM_YERI := Vector2(540, 800)      # sorulan resmin ortası
const DUGME_Y := 1180.0
const YESIL := Color(0.36, 0.76, 0.36)
const KIRMIZI := Color(0.93, 0.24, 0.22)

var dugme: Button
var kok: Control
var pitir_resmi: TextureRect
var balon: Panel                       # Pıtır'ın söylediği rakam (yalnız sayı sorusunda)
var balon_yazi: Label
var kutu: Control
var evet: Button
var hayir: Button
var yildizlar: Array[TextureRect] = []
var kartlar: Array[Button] = []        # ikinci adımın seçenekleri
var tur := "ad"
var gercek := ""                       # resimde duran şey
var soylenen := ""                     # Pıtır'ın söylediği (gerçekle aynıysa Pıtır haklıdır)
var hedef := ""                        # ikinci adımda dokunulacak kartın adı
var adim := 0                          # 0: evet/hayır, 1: doğrusunu göster
var tur_no := 0
var kilitli := true
var sira := 0
var zorla_yanlis := -1                 # sınama: 1 = Pıtır yanılsın, 0 = haklı olsun


func _ready() -> void:
	layer = 16
	dugme = Button.new()
	dugme.size = Vector2(124, 124)
	var st := _stil(Color(1, 0.96, 0.88, 0.95), 62, 6)
	for ad in ["normal", "hover", "pressed", "focus"]:
		dugme.add_theme_stylebox_override(ad, st)
	dugme.add_child(_isaret(true, Vector2(30, 62), 0.42))
	dugme.add_child(_isaret(false, Vector2(90, 62), 0.42))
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

	pitir_resmi = _resim("karakter/gosterme", 420.0)
	pitir_resmi.position = Vector2(140, 60)
	kok.add_child(pitir_resmi)
	balon = Panel.new()
	balon.size = Vector2(230, 230)
	balon.position = Vector2(560, 110)
	balon.pivot_offset = Vector2(0, 230)
	balon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	balon.add_theme_stylebox_override("panel", _stil(Color.WHITE, 115, 6))
	balon_yazi = _etiket("", 150)
	balon_yazi.size = balon.size
	balon.add_child(balon_yazi)
	kok.add_child(balon)

	kutu = Control.new()
	kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(kutu)
	evet = _karar_dugmesi(true)
	hayir = _karar_dugmesi(false)
	for i in SET_TURU:
		var y := _resim("efektler/yildiz", 96.0)
		y.position = Vector2(540 - SET_TURU * 60 + i * 120 + 12, 1590)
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
	kok.modulate.a = 0.0
	kok.create_tween().tween_property(kok, "modulate:a", 1.0, 0.2)
	dugme.visible = false
	sira += 1
	acildi.emit()
	tur_no = 0
	for y in yildizlar:
		y.modulate = Color(0.45, 0.3, 0.2, 0.22)
	_tur_basla()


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


func _biten_set() -> int:
	return int(OyunDurumu.veri.get("etkinlik", {}).get("ogret", 0))


func _nesneler(adet: int) -> Array:
	var havuz: Array = R.NESNE.keys().filter(func(a): return R.var_mi(a) and Kelimeler.sesi_var(a))
	havuz.shuffle()
	return havuz.slice(0, adet)


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	adim = 0
	for c in kutu.get_children():
		c.queue_free()
	kartlar.clear()
	balon.visible = false
	for d in [evet, hayir]:
		d.visible = true
		d.modulate = Color.WHITE
		d.scale = Vector2.ONE
	tur = ["ad", "sayi", "renk", "ad", "sayi"][tur_no % 5]
	var yanlis := randf() < 0.6
	if zorla_yanlis >= 0:
		yanlis = zorla_yanlis == 1
	match tur:
		"sayi":
			var n := randi_range(1, 5)
			var m := n
			while yanlis and m == n:
				m = clampi(n + [-2, -1, 1, 2].pick_random(), 1, 5)
			gercek = str(n)
			soylenen = str(m)
			var ad: String = _nesneler(1)[0]
			for yer in R.YILDIZ_YERI[n - 1]:
				var r := R.yap(ad, 170.0)
				r.position = RESIM_YERI + yer * 1.6 - Vector2(85, 85)
				kutu.add_child(r)
			balon_yazi.text = soylenen
			balon.visible = true
			balon.scale = Vector2.ZERO
			var tb := balon.create_tween()
			tb.tween_interval(0.5)
			tb.tween_property(balon, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		"renk":
			var renkler: Array = R.RENK.keys().filter(func(a): return Kelimeler.sesi_var(a))
			renkler.shuffle()
			gercek = renkler[0]
			soylenen = renkler[1] if yanlis else gercek
			_buyuk_resim(gercek)
		_:
			var n := _nesneler(2)
			gercek = n[0]
			soylenen = n[1] if yanlis else gercek
			_buyuk_resim(gercek)
	_poz("gosterme")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(0.6).timeout
	if benim != sira:
		return
	_poz("konusuyor")
	await get_tree().create_timer(_soyle(soylenen) + 0.15).timeout
	if benim != sira:
		return
	_poz("merak_yana")
	kilitli = false


func _buyuk_resim(ad: String) -> void:
	var r := R.yap(ad, 380.0)
	r.position = RESIM_YERI - Vector2(190, 190)
	r.pivot_offset = Vector2(190, 190)
	r.scale = Vector2.ZERO
	r.create_tween().tween_property(r, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	kutu.add_child(r)


## Kelimeyi ya da sayıyı söyler; süresini döndürür.
func _soyle(ad: String) -> float:
	return Kelimeler.hemen(Kelimeler.SAYILAR[int(ad) - 1] if ad.is_valid_int() else ad)


func hakli_mi() -> bool:
	return gercek == soylenen


func karar(evet_mi: bool) -> void:
	if kilitli or adim != 0:
		return
	var d := evet if evet_mi else hayir
	if evet_mi != hakli_mi():                         # yanlış düğme: sallanır, Pıtır yineler
		OyunDurumu.zor_isaretle(Kelimeler.SAYILAR[int(gercek) - 1] if gercek.is_valid_int() else gercek)
		SesYoneticisi.efekt("boing", 0.1, -6.0)
		var x := d.position.x
		var tw := d.create_tween()
		for i in 3:
			tw.tween_property(d, "position:x", x + 16.0, 0.05)
			tw.tween_property(d, "position:x", x - 16.0, 0.05)
		tw.tween_property(d, "position:x", x, 0.05)
		_soyle(soylenen)
		return
	var benim := sira
	kilitli = true
	SesYoneticisi.efekt("ding", 0.05)
	var td := d.create_tween()
	td.tween_property(d, "scale", Vector2(1.2, 1.2), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	td.tween_property(d, "scale", Vector2.ONE, 0.18)
	(hayir if evet_mi else evet).create_tween().tween_property(hayir if evet_mi else evet, "modulate:a", 0.0, 0.2)
	await get_tree().create_timer(Kelimeler.hemen("evet" if evet_mi else "hayir") + 0.35).timeout
	if benim != sira:
		return
	if evet_mi:
		_bitir()
		return
	# Pıtır yanılmıştı: çocuk doğrusunu gösterir
	_poz("sasirma")
	adim = 1
	evet.visible = false
	hayir.visible = false
	balon.visible = false
	var secenekler := [gercek, soylenen]
	secenekler.shuffle()
	hedef = gercek if tur == "sayi" else soylenen
	var gen := 320.0
	var sol := (SAHNE.x - 2 * gen - 60.0) / 2.0
	for i in 2:
		var ad: String = secenekler[i]
		var icerik: Control
		if tur == "sayi":
			icerik = _etiket(ad, 200)
			icerik.size = Vector2(240, 240)
		else:
			icerik = R.yap(ad, 240.0)
		var k := _kart(icerik, ad, Vector2(gen, gen))
		k.position = Vector2(sol + i * (gen + 60.0), DUGME_Y - 40.0)
		k.scale = Vector2.ZERO
		k.create_tween().tween_property(k, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if tur != "sayi":                                 # "elma hangisi?"
		await get_tree().create_timer(_soyle(soylenen) + 0.1).timeout
		if benim != sira:
			return
	kilitli = false


func _secildi(k: Button) -> void:
	if kilitli or adim != 1 or k.disabled:
		return
	if k.get_meta("ad") != hedef:
		k.disabled = true
		SesYoneticisi.efekt("boing", 0.1, -6.0)
		var x := k.position.x
		var tw := k.create_tween()
		for i in 3:
			tw.tween_property(k, "position:x", x + 16.0, 0.05)
			tw.tween_property(k, "position:x", x - 16.0, 0.05)
		tw.tween_property(k, "position:x", x, 0.05)
		tw.parallel().tween_property(k, "modulate", Color(1, 1, 1, 0.35), 0.3)
		return
	var benim := sira
	kilitli = true
	SesYoneticisi.efekt("ding", 0.05)
	var tk := k.create_tween()
	tk.tween_property(k, "scale", Vector2(1.15, 1.15), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tk.tween_property(k, "scale", Vector2.ONE, 0.2)
	await get_tree().create_timer(0.5).timeout
	if benim != sira:
		return
	_poz("konusuyor")                                 # Pıtır öğrendi: doğrusunu söyler
	await get_tree().create_timer(_soyle(gercek) + 0.2).timeout
	if benim != sira:
		return
	_bitir()


func _bitir() -> void:
	var benim := sira
	_poz("sevinc")
	SesYoneticisi.pitir_sesi("sevinc", 0.0)
	var y := yildizlar[tur_no]
	var ty := y.create_tween()
	ty.tween_property(y, "modulate", Color.WHITE, 0.15)
	ty.parallel().tween_property(y, "scale", Vector2(1.5, 1.5), 0.15)
	ty.tween_property(y, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(1.0).timeout
	if benim != sira:
		return
	tur_no += 1
	if tur_no < SET_TURU:
		_tur_basla()
		return
	OyunDurumu.etkinlik_say("ogret")
	get_tree().call_group("canlilik", "konfeti")
	_poz("alkis")
	SesYoneticisi.efekt("yildiz", 0.0, -4.0)
	await get_tree().create_timer(2.2).timeout
	if benim != sira:
		return
	tur_no = 0
	for s in yildizlar:
		s.modulate = Color(0.45, 0.3, 0.2, 0.22)
	_tur_basla()


func _karar_dugmesi(evet_mi: bool) -> Button:
	var b := Button.new()
	b.size = Vector2(300, 300)
	b.pivot_offset = b.size / 2.0
	b.position = Vector2(540 - 340 if evet_mi else 540 + 40, DUGME_Y)
	var st := _stil(Color(0.9, 1.0, 0.88) if evet_mi else Color(1.0, 0.9, 0.88), 150, 8)
	for a in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(a, st)
	b.add_child(_isaret(evet_mi, Vector2(150, 150), 1.0))
	b.pressed.connect(karar.bind(evet_mi))
	kok.add_child(b)
	return b


## Tik ya da çarpı çizgisi (yazı tipine bağlı kalmadan).
func _isaret(tik: bool, orta: Vector2, olcek: float) -> Node2D:
	var kap := Node2D.new()
	kap.position = orta
	kap.scale = Vector2(olcek, olcek)
	var yollar: Array = [[Vector2(-70, 5), Vector2(-22, 55), Vector2(72, -55)]] if tik \
		else [[Vector2(-58, -58), Vector2(58, 58)], [Vector2(58, -58), Vector2(-58, 58)]]
	for kalinlik_renk in [[44.0, CIZGI], [28.0, YESIL if tik else KIRMIZI]]:
		for y in yollar:
			var l := Line2D.new()
			l.points = PackedVector2Array(y)
			l.width = kalinlik_renk[0]
			l.default_color = kalinlik_renk[1]
			l.joint_mode = Line2D.LINE_JOINT_ROUND
			l.begin_cap_mode = Line2D.LINE_CAP_ROUND
			l.end_cap_mode = Line2D.LINE_CAP_ROUND
			kap.add_child(l)
	return kap


func _kart(icerik: Control, ad: String, boyut: Vector2) -> Button:
	var k := Button.new()
	k.size = boyut
	k.pivot_offset = boyut / 2.0
	var st := _stil(Color(1, 0.99, 0.95), 42, 7)
	for a in ["normal", "hover", "pressed", "focus", "disabled"]:
		k.add_theme_stylebox_override(a, st)
	icerik.position = (boyut - icerik.size) / 2.0
	k.add_child(icerik)
	k.set_meta("ad", ad)
	k.pressed.connect(_secildi.bind(k))
	kutu.add_child(k)
	kartlar.append(k)
	return k


func _poz(ad: String) -> void:
	pitir_resmi.texture = load("res://gorseller/karakter/%s.png" % ad)


func _etiket(metin: String, boyut: int) -> Label:
	var y := Label.new()
	y.text = metin
	y.add_theme_font_size_override("font_size", boyut)
	if ResourceLoader.exists(YAZI_TIPI):
		var f := FontVariation.new()
		f.base_font = load(YAZI_TIPI)
		f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 700}
		y.add_theme_font_override("font", f)
	y.add_theme_color_override("font_color", CIZGI)
	y.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	y.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	y.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return y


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
