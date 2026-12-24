extends CanvasLayer
## "Paylaş": iki ya da üç arkadaş gelir, ortada bir avuç meyve durur. Çocuk tabağa dokundukça
## yığından bir meyve o tabağa uçar; her tabağın üstünde kaç meyve olduğu rakamla yazar.
## Yığın bitince herkesin payı eşitse arkadaşlar sevinir ve pay sayısı söylenir.
## Eşit değilse az alan üzülür (gözyaşı), fazlalar yığına geri döner; çocuk yeniden dener.
## Ceza, süre, puan yoktur. Dört paylaştırma bir settir; setler ilerledikçe arkadaş ve meyve artar.

signal acildi
signal kapandi

const SAHNE := Vector2(1080, 1920)
const TASMA := Vector2(900, 900)
const ZEMIN := Color(0.9, 0.97, 0.88)
const CIZGI := Color(0.31, 0.11, 0.02)
const YAZI_TIPI := "res://yazitipi/harf.ttf"
const R := preload("res://scriptler/kelime_resmi.gd")
const SET_TURU := 4
const ARKADASLAR := ["tavsan", "sincap", "kirpi", "kus", "kurbaga"]
const MEYVELER := ["elma", "cilek", "armut", "muz", "havuc"]
const ARKADAS_Y := 420.0
const TABAK_Y := 720.0
const TABAK := Vector2(300, 250)
const YIGIN := Vector2(540, 1300)          # yığının ortası
const MEYVE_BOY := 120.0

var dugme: Button
var kok: Control
var pitir_resmi: TextureRect
var kutu: Control
var yildizlar: Array[TextureRect] = []
var tabaklar: Array[Button] = []
var arkadas_resimleri: Array[Control] = []
var sayilar: Array[Label] = []
var paylar: Array = []                 # her tabaktaki meyveler (Control)
var yigin: Array = []                  # yığında bekleyen meyveler
var yuvalar: Array = []                # yığındaki yerler (meyve geri dönerken)
var pay := 1                           # herkese düşmesi gereken
var tur_no := 0
var kilitli := true
var sira := 0


func _ready() -> void:
	layer = 16
	dugme = Button.new()
	dugme.size = Vector2(124, 124)
	var st := _stil(Color(1, 0.96, 0.88, 0.95), 62, 6)
	for ad in ["normal", "hover", "pressed", "focus"]:
		dugme.add_theme_stylebox_override(ad, st)
	for i in 2:                                # iki eş elma
		var e := _resim("ikonlar/elma", 56.0)
		e.position = Vector2(8 + i * 52, 34)
		dugme.add_child(e)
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

	pitir_resmi = _resim("karakter/merak_yana", 260.0)
	pitir_resmi.position = Vector2(410, 20)
	kok.add_child(pitir_resmi)
	kutu = Control.new()
	kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(kutu)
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
	return int(OyunDurumu.veri.get("etkinlik", {}).get("paylas", 0))


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	for c in kutu.get_children():
		c.queue_free()
	tabaklar.clear()
	arkadas_resimleri.clear()
	sayilar.clear()
	paylar.clear()
	yigin.clear()
	yuvalar.clear()
	var kisi := 2 if _biten_set() < 2 else 3
	pay = randi_range(1, 2) if _biten_set() < 1 else randi_range(2, 3)
	var dostlar: Array = ARKADASLAR.filter(func(a): return R.var_mi(a))
	dostlar.shuffle()
	var meyve: String = MEYVELER.filter(func(a): return R.var_mi(a)).pick_random()
	var ara := 30.0
	var sol := (SAHNE.x - kisi * TABAK.x - (kisi - 1) * ara) / 2.0
	for i in kisi:
		var x := sol + i * (TABAK.x + ara)
		var a := R.yap(dostlar[i], 250.0)
		a.position = Vector2(x + (TABAK.x - 250.0) / 2.0, ARKADAS_Y - 125.0)
		a.pivot_offset = Vector2(125, 230)
		kutu.add_child(a)
		arkadas_resimleri.append(a)
		var t := Button.new()
		t.size = TABAK
		t.position = Vector2(x, TABAK_Y - TABAK.y / 2.0 + 60.0)
		t.pivot_offset = TABAK / 2.0
		var st := _stil(Color(1, 0.99, 0.95), 60, 7)
		for ad in ["normal", "hover", "pressed", "focus", "disabled"]:
			t.add_theme_stylebox_override(ad, st)
		t.pressed.connect(ver.bind(i))
		t.mouse_filter = Control.MOUSE_FILTER_STOP
		kutu.add_child(t)
		tabaklar.append(t)
		var s := _etiket("0", 90)
		s.size = Vector2(110, 110)
		s.position = Vector2(x + TABAK.x - 100.0, t.position.y - 60.0)
		s.pivot_offset = Vector2(55, 55)
		var sp := Panel.new()                         # rakamın beyaz yuvarlağı
		sp.size = s.size
		sp.position = s.position
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sp.add_theme_stylebox_override("panel", _stil(Color.WHITE, 55, 5))
		kutu.add_child(sp)
		kutu.add_child(s)
		sayilar.append(s)
		paylar.append([])
	var toplam := kisi * pay
	var sutun := mini(toplam, 5)
	for i in toplam:
		var yer := YIGIN + Vector2((i % sutun - (sutun - 1) / 2.0) * (MEYVE_BOY + 14.0), (i / sutun) * (MEYVE_BOY + 10.0) - 60.0) \
			- Vector2(MEYVE_BOY, MEYVE_BOY) / 2.0
		var m := R.yap(meyve, MEYVE_BOY)
		m.position = yer
		m.pivot_offset = Vector2(MEYVE_BOY, MEYVE_BOY) / 2.0
		m.scale = Vector2.ZERO
		var tw := m.create_tween()
		tw.tween_interval(0.3 + 0.05 * i)
		tw.tween_property(m, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		kutu.add_child(m)
		yigin.append(m)
		yuvalar.append(yer)
	_poz("merak_yana")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(0.7).timeout
	if benim != sira:
		return
	Kelimeler.hemen("paylas")
	kilitli = false


## Yığından bir meyveyi i. tabağa verir.
func ver(i: int) -> void:
	if kilitli or yigin.is_empty():
		return
	var m: Control = yigin.pop_back()
	var n: int = paylar[i].size()
	paylar[i].append(m)
	var t := tabaklar[i]
	var yer := t.position + Vector2(30.0 + (n % 2) * 122.0, 12.0 + (n / 2) * 74.0)
	if n >= 4:
		yer = t.position + Vector2(90.0, 60.0)
	m.z_index = 2
	m.create_tween().tween_property(m, "position", yer, 0.25).set_trans(Tween.TRANS_SINE)
	SesYoneticisi.efekt("pop", 0.1 + 0.06 * n, -4.0)
	_sayi_yaz(i)
	if yigin.is_empty():
		_denetle()


func _sayi_yaz(i: int) -> void:
	var s := sayilar[i]
	s.text = str(paylar[i].size())
	var tw := s.create_tween()
	tw.tween_property(s, "scale", Vector2(1.3, 1.3), 0.1)
	tw.tween_property(s, "scale", Vector2.ONE, 0.15)


func esit_mi() -> bool:
	return paylar.all(func(p): return p.size() == pay)


func _denetle() -> void:
	var benim := sira
	kilitli = true
	await get_tree().create_timer(0.45).timeout
	if benim != sira:
		return
	if esit_mi():
		_dogru()
		return
	# Az alan üzülür, fazlalar yığına döner.
	SesYoneticisi.efekt("boing", 0.1, -6.0)
	_poz("yan_bak")
	var yaslar: Array = []
	for i in paylar.size():
		if paylar[i].size() < pay:
			var a := arkadas_resimleri[i]
			a.create_tween().tween_property(a, "rotation", -0.12, 0.2)
			a.modulate = Color(0.78, 0.84, 1.0)
			var d := _resim("efektler/damla", 70.0)
			d.position = a.position + Vector2(165, 60)
			kutu.add_child(d)
			yaslar.append(d)
			d.create_tween().tween_property(d, "position:y", d.position.y + 60.0, 1.0)
	Kelimeler.hemen("uzgun")
	await get_tree().create_timer(1.3).timeout
	if benim != sira:
		return
	for d in yaslar:
		d.queue_free()
	for i in paylar.size():
		arkadas_resimleri[i].modulate = Color.WHITE
		arkadas_resimleri[i].create_tween().tween_property(arkadas_resimleri[i], "rotation", 0.0, 0.2)
		while paylar[i].size() > pay:
			var m: Control = paylar[i].pop_back()
			m.create_tween().tween_property(m, "position", yuvalar[yigin.size()], 0.3).set_trans(Tween.TRANS_SINE)
			yigin.append(m)
		_sayi_yaz(i)
	await get_tree().create_timer(0.4).timeout
	if benim != sira:
		return
	_poz("merak_yana")
	kilitli = false


func _dogru() -> void:
	var benim := sira
	SesYoneticisi.efekt("ding", 0.05)
	_poz("sevinc")
	for i in arkadas_resimleri.size():
		var a := arkadas_resimleri[i]
		var y := a.position.y
		var tw := a.create_tween()
		tw.tween_interval(0.12 * i)
		tw.tween_property(a, "position:y", y - 50.0, 0.15).set_ease(Tween.EASE_OUT)
		tw.tween_property(a, "position:y", y, 0.2).set_ease(Tween.EASE_IN)
	var sn: float = Kelimeler.hemen(Kelimeler.SAYILAR[pay - 1])
	var yz := yildizlar[tur_no]
	var ty := yz.create_tween()
	ty.tween_property(yz, "modulate", Color.WHITE, 0.15)
	ty.parallel().tween_property(yz, "scale", Vector2(1.5, 1.5), 0.15)
	ty.tween_property(yz, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(maxf(sn, 0.4) + 0.3).timeout
	if benim != sira:
		return
	await get_tree().create_timer(Kelimeler.hemen("mutlu") + 0.6).timeout
	if benim != sira:
		return
	tur_no += 1
	if tur_no < SET_TURU:
		_tur_basla()
		return
	OyunDurumu.etkinlik_say("paylas")
	get_tree().call_group("canlilik", "konfeti")
	_poz("alkis")
	SesYoneticisi.efekt("yildiz", 0.0, -4.0)
	SesYoneticisi.pitir_sesi("sevinc", 0.0)
	await get_tree().create_timer(2.2).timeout
	if benim != sira:
		return
	tur_no = 0
	for s in yildizlar:
		s.modulate = Color(0.45, 0.3, 0.2, 0.22)
	_tur_basla()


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
