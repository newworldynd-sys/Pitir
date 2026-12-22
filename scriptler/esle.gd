extends CanvasLayer
## "Eşini bul": kapalı kartlar ikişer ikişer açılır; aynı resimler bulununca açık kalır.
## Açılan her kartın adı söylenir (kelime burada da resimle eşleşir). Ceza, süre, puan yoktur:
## eşleşmeyen kartlar biraz bekleyip kapanır. Oyun başında kartlar kısa bir an açık gösterilir.
## Bitirilen oyun sayısı arttıkça kart sayısı artar: 2 çift, 3 çift, 4 çift, 6 çift. Yazı yoktur.

signal acildi
signal kapandi

const SAHNE := Vector2(1080, 1920)
const TASMA := Vector2(900, 900)
const ZEMIN := Color(0.84, 0.93, 0.99)
const CIZGI := Color(0.31, 0.11, 0.02)
const ARKA := Color(1.0, 0.66, 0.3)
const ON := Color(1, 0.99, 0.95)
const R := preload("res://scriptler/kelime_resmi.gd")
## [bitirilen oyun eşiği, çift sayısı, sütun]
const SEVIYE := [[0, 2, 2], [1, 3, 3], [3, 4, 4], [6, 6, 3]]
const IZGARA_ORTA_Y := 1210.0

var dugme: Button
var kok: Control
var pitir_resmi: TextureRect
var kart_kutusu: Control
var kartlar: Array[Button] = []
var acik: Array[Button] = []         # bu denemede açılan (henüz eşleşmemiş) kartlar
var bulunan := 0
var cift := 0
var kilitli := true
var sira := 0                        # açılıp kapanınca bekleyen işler iptal olsun


func _ready() -> void:
	layer = 16
	dugme = Button.new()
	dugme.position = Vector2(24, 296)
	dugme.size = Vector2(124, 124)
	var st := _stil(Color(1, 0.96, 0.88, 0.95), 62, 6)
	for ad in ["normal", "hover", "pressed", "focus"]:
		dugme.add_theme_stylebox_override(ad, st)
	for x in [20.0, 64.0]:                       # yan yana iki küçük kart: aynı resim
		var p := Panel.new()
		p.position = Vector2(x, 34)
		p.size = Vector2(42, 56)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_theme_stylebox_override("panel", _stil(ON, 9, 3, false))
		var r := _resim("efektler/kalp", 32.0)
		r.position = Vector2(5, 12)
		p.add_child(r)
		dugme.add_child(p)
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

	pitir_resmi = _resim("karakter/merak_yana", 420.0)
	pitir_resmi.position = Vector2(330, 120)
	pitir_resmi.pivot_offset = Vector2(210, 400)
	kok.add_child(pitir_resmi)

	kart_kutusu = Control.new()
	kart_kutusu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(kart_kutusu)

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
	_oyun_basla()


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


func _seviye() -> Array:
	var biten := int(OyunDurumu.veri.get("etkinlik", {}).get("esle", 0))
	var s: Array = SEVIYE[0]
	for aday in SEVIYE:
		if biten >= aday[0]:
			s = aday
	return s


## Çiftlerin kelimeleri: çoğu nesne; ilerledikçe araya bir renk ve bir sayı girer.
func _kelimeler(adet: int) -> Array:
	var hazir := func(a): return R.var_mi(a) and Kelimeler.sesi_var(a)
	var nesne: Array = R.NESNE.keys().filter(hazir)
	nesne.shuffle()
	var secilen: Array = []
	if adet >= 3:
		var renk: Array = R.RENK.keys().filter(hazir)
		if not renk.is_empty():
			secilen.append(renk.pick_random())
	if adet >= 4:
		var sayi: Array = R.SAYI.filter(hazir)
		if not sayi.is_empty():
			secilen.append(sayi.pick_random())
	for a in nesne:
		if secilen.size() >= adet:
			break
		secilen.append(a)
	return secilen


func _oyun_basla() -> void:
	var benim := sira
	kilitli = true
	for k in kartlar:
		k.queue_free()
	kartlar.clear()
	acik.clear()
	bulunan = 0
	var s := _seviye()
	var adlar := _kelimeler(s[1])
	cift = adlar.size()
	var deste: Array = adlar + adlar
	deste.shuffle()
	var sutun: int = s[2]
	var satir := int(ceil(deste.size() / float(sutun)))
	var ara := 24.0
	var gen := minf((SAHNE.x - 80.0 - (sutun - 1) * ara) / sutun, 400.0)
	gen = minf(gen, ((1300.0 - (satir - 1) * ara) / satir) / 1.08)      # dört satır da ekrana sığsın
	var boy := gen * 1.08
	var sol := (SAHNE.x - sutun * gen - (sutun - 1) * ara) / 2.0
	var ust := IZGARA_ORTA_Y - (satir * boy + (satir - 1) * ara) / 2.0
	for i in deste.size():
		var k := _kart(deste[i], Vector2(gen, boy))
		k.position = Vector2(sol + (i % sutun) * (gen + ara), ust + (i / sutun) * (boy + ara))
		k.scale = Vector2.ZERO
		kart_kutusu.add_child(k)
		kartlar.append(k)
		var tw := k.create_tween()
		tw.tween_interval(0.05 * i)
		tw.tween_property(k, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_poz("merak_yana")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	# kısa bir bakış: kartlar açık başlar, sonra kapanır
	await get_tree().create_timer(1.2 + 0.25 * cift).timeout
	if benim != sira:
		return
	for k in kartlar:
		_cevir(k, false)
	await get_tree().create_timer(0.4).timeout
	if benim != sira:
		return
	kilitli = false


func _kart(ad: String, boyut: Vector2) -> Button:
	var k := Button.new()
	k.size = boyut
	k.pivot_offset = boyut / 2.0
	k.set_meta("ad", ad)
	k.set_meta("acik", true)
	k.set_meta("bulundu", false)
	for a in ["normal", "hover", "pressed", "focus", "disabled"]:
		k.add_theme_stylebox_override(a, _stil(ON, 36, 6))
	var ic := boyut.x - 56.0
	var on := R.yap(ad, ic)
	on.name = "On"
	on.position = (boyut - Vector2(ic, ic)) / 2.0
	k.add_child(on)
	var arka := _resim("efektler/yildiz", boyut.x * 0.45)
	arka.name = "Arka"
	arka.position = (boyut - arka.size) / 2.0
	arka.modulate = Color(1, 1, 1, 0.55)
	arka.visible = false
	k.add_child(arka)
	k.pressed.connect(_dokunuldu.bind(k))
	return k


## Kartı çevirir: yatayda daralır, yüzü değişir, yeniden açılır.
func _cevir(k: Button, ac_mi: bool) -> void:
	k.set_meta("acik", ac_mi)
	var tw := k.create_tween()
	tw.tween_property(k, "scale:x", 0.0, 0.11)
	tw.tween_callback(func():
		k.get_node("On").visible = ac_mi
		k.get_node("Arka").visible = not ac_mi
		var st := _stil(ON if ac_mi else ARKA, 36, 6)
		for a in ["normal", "hover", "pressed", "focus", "disabled"]:
			k.add_theme_stylebox_override(a, st))
	tw.tween_property(k, "scale:x", 1.0, 0.13)


func _dokunuldu(k: Button) -> void:
	if kilitli or k.get_meta("acik") or acik.size() >= 2:
		return
	var benim := sira
	_cevir(k, true)
	acik.append(k)
	SesYoneticisi.efekt("tik", 0.1, -4.0)
	var sn: float = Kelimeler.hemen(k.get_meta("ad"))
	if acik.size() < 2:
		return
	kilitli = true
	var a := acik[0]
	var b := acik[1]
	if a.get_meta("ad") == b.get_meta("ad"):
		await get_tree().create_timer(0.3).timeout
		if benim != sira:
			return
		SesYoneticisi.efekt("ding", 0.05)
		_poz("sevinc")
		_zipla()
		for d in [a, b]:
			d.set_meta("bulundu", true)
			d.z_index = 1
			var tw: Tween = d.create_tween()
			tw.tween_property(d, "scale", Vector2(1.12, 1.12), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(d, "scale", Vector2.ONE, 0.2)
			tw.tween_callback(func(): d.z_index = 0)
		acik.clear()
		bulunan += 1
		await get_tree().create_timer(maxf(sn, 0.4) + 0.1).timeout
		if benim != sira:
			return
		if bulunan >= cift:
			await _kutla()
			if benim != sira:
				return
			_oyun_basla()
			return
		_poz("merak_yana")
	else:
		await get_tree().create_timer(maxf(sn, 0.5) + 0.45).timeout     # ikisine de bakacak kadar
		if benim != sira:
			return
		_poz("yan_bak")
		for d in [a, b]:
			_cevir(d, false)
		acik.clear()
		await get_tree().create_timer(0.28).timeout
		if benim != sira:
			return
	kilitli = false


func _kutla() -> void:
	OyunDurumu.etkinlik_say("esle")
	get_tree().call_group("canlilik", "konfeti")
	_poz("alkis")
	SesYoneticisi.efekt("yildiz", 0.0, -4.0)
	SesYoneticisi.pitir_sesi("sevinc", 0.0)
	for i in kartlar.size():
		var k := kartlar[i]
		var y := k.position.y
		var tw := k.create_tween()
		tw.tween_interval(0.05 * i)
		tw.tween_property(k, "position:y", y - 40.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(k, "position:y", y, 0.28).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	for i in 3:
		_zipla()
		await get_tree().create_timer(0.55).timeout
	await get_tree().create_timer(0.4).timeout


func _poz(ad: String) -> void:
	pitir_resmi.texture = load("res://gorseller/karakter/%s.png" % ad)


func _zipla() -> void:
	var tw := pitir_resmi.create_tween()
	tw.tween_property(pitir_resmi, "position:y", 85.0, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(pitir_resmi, "position:y", 120.0, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _resim(ad: String, boyut: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = load("res://gorseller/%s.png" % ad)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.size = Vector2(boyut, boyut)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _stil(renk: Color, kose: int, kenar: int, golge := true) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = renk
	st.border_color = CIZGI
	st.set_border_width_all(kenar)
	st.set_corner_radius_all(kose)
	if golge:
		st.shadow_color = Color(0, 0, 0, 0.14)
		st.shadow_size = 6
	return st
