extends CanvasLayer
## "Gölgesini bul": üstte gölgeler, altta resimler durur; çocuk her resmi kendi gölgesine sürükler.
## Doğru gölgeye bırakılan resim yerine oturur ve adı söylenir. Yanlış gölgede ya da boşlukta resim
## yerine döner; ceza, süre, puan yoktur. Bitirilen tur arttıkça 3, 4 ve 6 parça. Yazı yoktur.

signal acildi
signal kapandi

const SAHNE := Vector2(1080, 1920)
const TASMA := Vector2(900, 900)
const ZEMIN := Color(0.9, 0.96, 0.86)
const CIZGI := Color(0.31, 0.11, 0.02)
const GOLGE := Color(0.2, 0.16, 0.24, 0.5)
const R := preload("res://scriptler/kelime_resmi.gd")
## [bitirilen tur eşiği, parça sayısı, sütun]
const SEVIYE := [[0, 3, 3], [2, 4, 2], [5, 6, 3]]
## Gölgesi birbirine çok benzeyenler aynı turda birlikte çıkmaz.
const BENZER := [["top", "daire"], ["elma", "top"], ["elma", "daire"], ["bardak", "kase"], ["kus", "baykus"], ["tavsan", "sincap"], ["agac", "brokoli"]]
const YAKALAMA := 170.0

var dugme: Button
var kok: Control
var pitir_resmi: TextureRect
var kutu: Control
var golgeler := {}               # ad -> Control
var parcalar: Array[Control] = []
var suruklenen: Control
var tutma := Vector2.ZERO
var oturan := 0
var kilitli := true
var sira := 0


func _ready() -> void:
	layer = 16
	dugme = Button.new()
	dugme.size = Vector2(124, 124)
	var st := _stil(Color(1, 0.96, 0.88, 0.95), 62, 6)
	for ad in ["normal", "hover", "pressed", "focus"]:
		dugme.add_theme_stylebox_override(ad, st)
	var g := _resim("banyo/ordek", 70.0)
	g.modulate = GOLGE
	g.position = Vector2(14, 20)
	dugme.add_child(g)
	var o := _resim("banyo/ordek", 70.0)
	o.position = Vector2(42, 38)
	dugme.add_child(o)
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

	pitir_resmi = _resim("karakter/merak_yana", 330.0)
	pitir_resmi.position = Vector2(375, 40)
	pitir_resmi.pivot_offset = Vector2(165, 320)
	kok.add_child(pitir_resmi)

	kutu = Control.new()
	kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(kutu)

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
	_tur_basla()


func kapat() -> void:
	if not kok.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	sira += 1
	kilitli = true
	suruklenen = null
	Kelimeler.sus()
	kok.visible = false
	dugme.visible = true
	OyunDurumu.kaydet()
	kapandi.emit()


func _seviye() -> Array:
	var biten := int(OyunDurumu.veri.get("etkinlik", {}).get("golge", 0))
	var s: Array = SEVIYE[0]
	for aday in SEVIYE:
		if biten >= aday[0]:
			s = aday
	return s


func _sec(adet: int) -> Array:
	var havuz: Array = R.NESNE.keys().filter(func(a): return R.var_mi(a) and Kelimeler.sesi_var(a))
	havuz.shuffle()
	var secilen: Array = []
	for a in havuz:
		if secilen.size() >= adet:
			break
		if secilen.any(func(s): return BENZER.has([s, a]) or BENZER.has([a, s])):
			continue
		secilen.append(a)
	return secilen


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	for c in kutu.get_children():
		c.queue_free()
	golgeler.clear()
	parcalar.clear()
	oturan = 0
	suruklenen = null
	var s := _seviye()
	var adlar := _sec(s[1])
	var sutun: int = s[2]
	var satir := int(ceil(adlar.size() / float(sutun)))
	var boyut := 250.0 if satir == 1 else 215.0
	var ara_x := (SAHNE.x - sutun * boyut) / (sutun + 1)
	# gölgeler üst yarıda, resimler alt yarıda; sıraları birbirinden bağımsız karışır
	var ust := 420.0
	for i in adlar.size():
		var ad: String = adlar[i]
		var g := R.yap(ad, boyut)
		g.modulate = GOLGE
		g.position = Vector2(ara_x + (i % sutun) * (boyut + ara_x), ust + (i / sutun) * (boyut + 30.0))
		g.pivot_offset = Vector2(boyut, boyut) / 2.0
		kutu.add_child(g)
		golgeler[ad] = g
	var karisik := adlar.duplicate()
	karisik.shuffle()
	var alt := ust + satir * (boyut + 30.0) + 110.0
	for i in karisik.size():
		var ad: String = karisik[i]
		var p := R.yap(ad, boyut)
		p.mouse_filter = Control.MOUSE_FILTER_STOP
		p.position = Vector2(ara_x + (i % sutun) * (boyut + ara_x), alt + (i / sutun) * (boyut + 30.0))
		p.pivot_offset = Vector2(boyut, boyut) / 2.0
		p.set_meta("ad", ad)
		p.set_meta("yuva", p.position)
		p.set_meta("oturdu", false)
		p.gui_input.connect(_parca_girdi.bind(p))
		p.scale = Vector2.ZERO
		kutu.add_child(p)
		parcalar.append(p)
		var tw := p.create_tween()
		tw.tween_interval(0.07 * i)
		tw.tween_property(p, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_poz("merak_yana")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(0.5).timeout
	if benim != sira:
		return
	kilitli = false


func _parca_girdi(event: InputEvent, p: Control) -> void:
	if kilitli or p.get_meta("oturdu"):
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and suruklenen == null:
			suruklenen = p
			tutma = event.position
			p.z_index = 5
			kutu.move_child(p, -1)
			p.create_tween().tween_property(p, "scale", Vector2(1.12, 1.12), 0.1)
			SesYoneticisi.efekt("tik", 0.1, -4.0)
		elif not event.pressed and suruklenen == p:
			suruklenen = null
			_birakildi(p)
	elif event is InputEventMouseMotion and suruklenen == p:
		p.position += event.position - tutma


func _birakildi(p: Control) -> void:
	p.z_index = 0
	var ad: String = p.get_meta("ad")
	var orta := p.position + p.size / 2.0
	var yakin := ""
	var en := YAKALAMA
	for g_ad in golgeler:
		var g: Control = golgeler[g_ad]
		var u := orta.distance_to(g.position + g.size / 2.0)
		if u < en:
			en = u
			yakin = g_ad
	if yakin == ad:
		_oturdu(p)
		return
	if yakin != "":                    # başka bir gölge: gölge "hayır" der gibi sallanır
		SesYoneticisi.efekt("boing", 0.1, -6.0)
		_poz("yan_bak")
		var g: Control = golgeler[yakin]
		var tw := g.create_tween()
		for a in [0.12, -0.12, 0.08, 0.0]:
			tw.tween_property(g, "rotation", a, 0.07)
	var don := p.create_tween()
	don.tween_property(p, "position", p.get_meta("yuva"), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	don.parallel().tween_property(p, "scale", Vector2.ONE, 0.15)


func _oturdu(p: Control) -> void:
	var benim := sira
	var ad: String = p.get_meta("ad")
	var g: Control = golgeler[ad]
	p.set_meta("oturdu", true)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	oturan += 1
	SesYoneticisi.efekt("ding", 0.05)
	_poz("sevinc")
	_zipla()
	var tw := p.create_tween()
	tw.tween_property(p, "position", g.position, 0.16).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(p, "scale", Vector2(1.18, 1.18), 0.16)
	tw.tween_property(p, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	g.create_tween().tween_property(g, "modulate:a", 0.0, 0.2)
	var sn: float = Kelimeler.hemen(ad)
	if oturan < parcalar.size():
		return
	kilitli = true
	await get_tree().create_timer(maxf(sn, 0.4) + 0.3).timeout
	if benim != sira:
		return
	OyunDurumu.etkinlik_say("golge")
	get_tree().call_group("canlilik", "konfeti")
	_poz("alkis")
	SesYoneticisi.efekt("yildiz", 0.0, -4.0)
	SesYoneticisi.pitir_sesi("sevinc", 0.0)
	for i in 3:
		_zipla()
		await get_tree().create_timer(0.55).timeout
		if benim != sira:
			return
	await get_tree().create_timer(0.5).timeout
	if benim != sira:
		return
	_tur_basla()


func _poz(ad: String) -> void:
	pitir_resmi.texture = load("res://gorseller/karakter/%s.png" % ad)


func _zipla() -> void:
	var tw := pitir_resmi.create_tween()
	tw.tween_property(pitir_resmi, "position:y", 10.0, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(pitir_resmi, "position:y", 40.0, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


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
