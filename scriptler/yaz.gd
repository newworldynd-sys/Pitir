extends CanvasLayer
## "Yaz": ekranda büyük, soluk bir rakam ya da harf durur; çocuk parmağıyla üstünden geçer.
## Şeklin büyük kısmı boyanınca harf renklenir ve adı söylenir: rakamda o kadar yıldız belirir,
## harfte o harfle başlayan bir kelimenin resmi gösterilir. Sıra: 1–5, sonra alfabe (Kelimeler.harf_dili).
## Doğru yön, süre, yanlış yoktur; taşan çizgi sorun değildir. Kalınan yer kayıtta tutulur.

signal acildi
signal kapandi

const SAHNE := Vector2(1080, 1920)
const TASMA := Vector2(900, 900)
const ZEMIN := Color(1.0, 0.95, 0.82)
const CIZGI := Color(0.31, 0.11, 0.02)
const SOLUK := Color(0.31, 0.11, 0.02, 0.16)
const YAZI_TIPI := "res://yazitipi/harf.ttf"
const R := preload("res://scriptler/kelime_resmi.gd")
const RAKAMLAR := ["1", "2", "3", "4", "5"]
const ALAN := Rect2(90, 420, 900, 990)         # harfin durduğu kutu
const OLCEK := 3                               # maske bu kadar küçük çizilir (hız)
const IZGARA := 4                              # maskede kaç pikselde bir denetim noktası
const KALEM := 78.0
const DEGME := 50.0                            # parmağın bir noktayı boyamış sayıldığı uzaklık
const YETER := 0.86                            # bu oranda nokta boyanınca harf tamamdır
const RENKLER := [Color(0.93, 0.24, 0.22), Color(1.0, 0.58, 0.14), Color(0.36, 0.76, 0.36), Color(0.25, 0.56, 0.96),
	Color(0.62, 0.4, 0.86), Color(1.0, 0.56, 0.76)]

var dugme: Button
var kok: Control
var pitir_resmi: TextureRect
var harf: Label
var cizim: Control
var ekler: Control                   # yıldızlar, örnek resim
var maske_vp: SubViewport
var maske_harf: Label
var noktalar: PackedVector2Array = []
var boyandi: PackedByteArray = []
var boyanan := 0
var cizgi: Line2D
var ciziyor := false
var hedef := ""
var renk := Color.WHITE
var kilitli := true
var sira := 0


func _ready() -> void:
	layer = 16
	dugme = Button.new()
	dugme.size = Vector2(124, 124)
	var st := _stil(Color(1, 0.96, 0.88, 0.95), 62, 6)
	for ad in ["normal", "hover", "pressed", "focus"]:
		dugme.add_theme_stylebox_override(ad, st)
	var ikon := _etiket("A1", 58)
	ikon.size = dugme.size
	dugme.add_child(ikon)
	dugme.pressed.connect(ac)
	add_child(dugme)

	maske_vp = SubViewport.new()                 # harfin şeklini okumak için görünmez küçük tuval
	maske_vp.size = Vector2i(ALAN.size / OLCEK)
	maske_vp.transparent_bg = true
	maske_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(maske_vp)
	maske_harf = _etiket("", int(780.0 / OLCEK))
	maske_harf.size = Vector2(maske_vp.size)
	maske_harf.add_theme_color_override("font_color", Color.WHITE)
	maske_vp.add_child(maske_harf)

	kok = Control.new()
	kok.size = SAHNE
	kok.visible = false
	add_child(kok)
	var zemin := ColorRect.new()
	zemin.color = ZEMIN
	zemin.position = -TASMA
	zemin.size = SAHNE + TASMA * 2.0
	zemin.mouse_filter = Control.MOUSE_FILTER_STOP
	zemin.gui_input.connect(_girdi)
	kok.add_child(zemin)

	pitir_resmi = TextureRect.new()
	pitir_resmi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pitir_resmi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pitir_resmi.size = Vector2(300, 300)
	pitir_resmi.position = Vector2(390, 60)
	pitir_resmi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(pitir_resmi)

	harf = _etiket("", 780)
	harf.position = ALAN.position
	harf.size = ALAN.size
	harf.pivot_offset = ALAN.size / 2.0
	kok.add_child(harf)
	cizim = Control.new()
	cizim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(cizim)
	ekler = Control.new()
	ekler.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(ekler)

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
	_basla()


func kapat() -> void:
	if not kok.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	sira += 1
	kilitli = true
	ciziyor = false
	Kelimeler.sus()
	kok.visible = false
	dugme.visible = true
	OyunDurumu.kaydet()
	kapandi.emit()


## Sıradaki rakam ya da harf: önce 1–5, sonra alfabe; biten sayısına göre döner.
func siradaki() -> String:
	var dizi: Array = RAKAMLAR + Kelimeler.harfler()
	return dizi[int(OyunDurumu.veri.get("etkinlik", {}).get("yaz", 0)) % dizi.size()]


func _buyuk(h: String) -> String:
	if Kelimeler.harf_dili() == "tr":        # noktalı İ yalnız Türkçe alfabede
		return {"i": "İ", "ı": "I"}.get(h, h.to_upper())
	return h.to_upper()


func _basla() -> void:
	var benim := sira
	kilitli = true
	ciziyor = false
	for c in cizim.get_children() + ekler.get_children():
		c.queue_free()
	hedef = siradaki()
	renk = RENKLER[randi() % RENKLER.size()]
	harf.text = _buyuk(hedef)
	harf.add_theme_color_override("font_color", SOLUK)
	harf.scale = Vector2.ZERO
	harf.create_tween().tween_property(harf, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_poz("gosterme")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await _maskeyi_oku(harf.text)
	if benim != sira:
		return
	_soyle()
	kilitli = false


## Harfi küçük görünmez tuvale çizer ve dolu pikselleri denetim noktası olarak toplar.
func _maskeyi_oku(metin: String) -> void:
	maske_harf.text = metin
	maske_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var im := maske_vp.get_texture().get_image()
	noktalar = PackedVector2Array()
	if im != null and not im.is_empty():
		for y in range(IZGARA / 2, im.get_height(), IZGARA):
			for x in range(IZGARA / 2, im.get_width(), IZGARA):
				if im.get_pixel(x, y).a > 0.5:
					noktalar.append(ALAN.position + Vector2(x, y) * OLCEK)
	boyandi = PackedByteArray()
	boyandi.resize(noktalar.size())
	boyanan = 0


func _soyle() -> float:
	if RAKAMLAR.has(hedef):
		return Kelimeler.hemen(Kelimeler.SAYILAR[int(hedef) - 1])
	return Kelimeler.harf_soyle(hedef)


func _girdi(event: InputEvent) -> void:
	if kilitli:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		ciziyor = event.pressed
		if event.pressed:
			var yer: Vector2 = event.position - TASMA
			cizgi = Line2D.new()
			cizgi.width = KALEM
			cizgi.default_color = renk
			cizgi.begin_cap_mode = Line2D.LINE_CAP_ROUND
			cizgi.end_cap_mode = Line2D.LINE_CAP_ROUND
			cizgi.joint_mode = Line2D.LINE_JOINT_ROUND
			cizgi.add_point(yer)
			cizgi.add_point(yer + Vector2(0.5, 0.5))
			cizim.add_child(cizgi)
			boya(yer)
	elif event is InputEventMouseMotion and ciziyor and cizgi != null:
		var yer: Vector2 = event.position - TASMA
		if cizgi.get_point_position(cizgi.get_point_count() - 1).distance_to(yer) >= 8.0:
			cizgi.add_point(yer)
			boya(yer)


## Parmağın değdiği yerdeki denetim noktalarını boyanmış sayar; yeterince boyanınca harf tamamlanır.
func boya(yer: Vector2) -> void:
	for i in noktalar.size():
		if boyandi[i] == 0 and noktalar[i].distance_squared_to(yer) < DEGME * DEGME:
			boyandi[i] = 1
			boyanan += 1
	if not kilitli and noktalar.size() > 0 and float(boyanan) / noktalar.size() >= YETER:
		_tamam()


func _tamam() -> void:
	var benim := sira
	kilitli = true
	ciziyor = false
	OyunDurumu.etkinlik_say("yaz")
	SesYoneticisi.efekt("ding", 0.05)
	_poz("sevinc")
	harf.add_theme_color_override("font_color", renk)          # harf kendi biçimiyle renklenir, karalama silinir
	for c in cizim.get_children():
		var tw := c.create_tween()
		tw.tween_property(c, "modulate:a", 0.0, 0.3)
		tw.tween_callback(c.queue_free)
	var th := harf.create_tween()
	th.tween_property(harf, "scale", Vector2(1.12, 1.12), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	th.tween_property(harf, "scale", Vector2.ONE, 0.25)
	await get_tree().create_timer(0.45).timeout
	if benim != sira:
		return
	var sn := _soyle()
	await get_tree().create_timer(maxf(sn, 0.4) + 0.2).timeout
	if benim != sira:
		return
	var ek := 0.6
	if RAKAMLAR.has(hedef):
		_yildizlar(int(hedef))
		ek = 0.5 + 0.25 * int(hedef)
	else:
		ek = await _ornek()
		if benim != sira:
			return
	get_tree().call_group("canlilik", "konfeti")
	await get_tree().create_timer(ek + 0.9).timeout
	if benim != sira:
		return
	_basla()


func _yildizlar(n: int) -> void:
	for i in n:
		var y := _resim("efektler/yildiz", 130.0)
		y.position = Vector2(540 - n * 75.0 + i * 150.0 + 10.0, 1500)
		y.pivot_offset = Vector2(65, 65)
		y.scale = Vector2.ZERO
		ekler.add_child(y)
		var tw := y.create_tween()
		tw.tween_interval(0.22 * i)
		tw.tween_callback(SesYoneticisi.efekt.bind("pop", 0.15, -6.0))
		tw.tween_property(y, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Harfle başlayan, resmi olan bir kelime gösterilir ve söylenir; beklenecek süreyi döndürür.
func _ornek() -> float:
	var adaylar: Array = Kelimeler.harfle_baslayanlar(hedef).filter(func(a): return R.NESNE.has(a) and R.var_mi(a))
	if adaylar.is_empty():
		return 0.3
	var ad: String = adaylar.pick_random()
	var r := R.yap(ad, 300.0)
	r.position = Vector2(390, 1450)
	r.pivot_offset = Vector2(150, 150)
	r.scale = Vector2.ZERO
	ekler.add_child(r)
	r.create_tween().tween_property(r, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(0.3).timeout
	return maxf(Kelimeler.hemen(ad), 0.4)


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


func _stil(renk_: Color, kose: int, kenar: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = renk_
	st.border_color = CIZGI
	st.set_border_width_all(kenar)
	st.set_corner_radius_all(kose)
	st.shadow_color = Color(0, 0, 0, 0.14)
	st.shadow_size = 6
	return st
