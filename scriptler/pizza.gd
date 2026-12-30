extends "res://scriptler/oyun_tabani.gd"
## "Pizza": parmakla sos sürülür, tepsiden malzeme konur (konan her parça sayılır), fırında pişer, dilimlenir.
## Dilime dokununca Pıtır yer. Yanlış yoktur; istenen malzeme istenen kadar konur. Üç pizza bir set.
## Pizza ayrı bir SubViewport'ta çizilir: altı dilim aynı resmin parçalarıdır, malzeme de dilimle birlikte gider.

const BOY := 700.0
const ORTA := Vector2(540, 850)
const SOS_R := 262.0
const MALZEMELER := ["domates", "mantar", "biber", "zeytin", "peynir"]
const KAC := 8
const DILIM := 6
const YERLER := [Vector2(0, -170), Vector2(147, 85), Vector2(-147, 85), Vector2(0, 170), Vector2(147, -85), Vector2(-147, -85), Vector2(0, 0), Vector2(75, -20)]

var asama := ""                           # "sos", "malzeme", "firin", "ye"
var pv: SubViewport
var ic: Control                            # pizzanın çizildiği yer
var sos: Control
var sos_noktalari: Array = []
var kalan_sos: Array = []
var dilimler: Array[Polygon2D] = []
var tabak: Node2D
var firin: Control
var kartlar: Array[Button] = []
var konan := 0
var yenen := 0
var basili := false
var pisti := 0.0


func _init() -> void:
	etkinlik = "pizza"
	set_turu = 3
	zemin_rengi = Color(1.0, 0.95, 0.84)
	zemin_odasi = "mutfak"
	pitir_boy = 400.0
	pitir_yeri = Vector2(340, 60)


func _dugme_ikonu() -> void:
	var h := _resim("pizza/hamur", 100.0)
	h.position = Vector2(12, 12)
	dugme.add_child(h)
	dugme.add_child(_panel(Vector2(27, 27), Vector2(70, 70), Color(0.93, 0.33, 0.24), 35, 0))
	for p in [["domates", Vector2(30, 34)], ["biber", Vector2(62, 34)], ["mantar", Vector2(46, 62)]]:
		var m := _resim("pizza/" + p[0], 32.0)
		m.position = p[1]
		dugme.add_child(m)


func _kuruldu() -> void:
	var z := Control.new()
	z.position = -TASMA
	z.size = SAHNE + TASMA * 2.0
	z.mouse_filter = Control.MOUSE_FILTER_STOP
	z.gui_input.connect(_girdi)
	kok.add_child(z)
	kok.move_child(z, 1)
	pv = SubViewport.new()
	pv.size = Vector2i(int(BOY), int(BOY))
	pv.transparent_bg = true
	pv.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(pv)
	for a in 8:                                 # sosun sürüleceği yerler
		sos_noktalari.append(Vector2.from_angle(a * TAU / 8.0) * 190.0)
	for a in 5:
		sos_noktalari.append(Vector2.from_angle(a * TAU / 5.0) * 85.0)


func _tur_basla() -> void:
	_temizle()
	kartlar.clear()
	dilimler.clear()
	for c in pv.get_children():
		c.queue_free()
	pv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	konan = 0
	yenen = 0
	pisti = 0.0
	kalan_sos = sos_noktalari.duplicate()
	ic = Control.new()
	ic.size = Vector2(BOY, BOY)
	pv.add_child(ic)
	ic.add_child(_resim("pizza/hamur", BOY))
	sos = Control.new()
	sos.position = Vector2(BOY, BOY) / 2.0
	sos.draw.connect(_sos_ciz)
	ic.add_child(sos)
	kutu.add_child(_panel(ORTA + Vector2(-385, 250), Vector2(770, 120), Color(0.83, 0.6, 0.38), 40, 9))   # tahta
	tabak = Node2D.new()
	tabak.position = ORTA
	kutu.add_child(tabak)
	for i in DILIM:
		var d := Polygon2D.new()
		var n := PackedVector2Array([Vector2.ZERO])
		var uv := PackedVector2Array([Vector2(BOY, BOY) / 2.0])
		for k in 9:
			var v := Vector2.from_angle(TAU * (i + k / 8.0) / DILIM - PI / 2.0) * (BOY / 2.0 - 2.0)
			n.append(v)
			uv.append(v + Vector2(BOY, BOY) / 2.0)
		d.polygon = n
		d.uv = uv
		d.texture = pv.get_texture()
		tabak.add_child(d)
		dilimler.append(d)
	tabak.scale = Vector2.ZERO
	tabak.create_tween().tween_property(tabak, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("pop", 0.1, -5.0)
	Kelimeler.hemen("kirmizi")
	_poz("merak_yana")
	asama = "sos"
	kilitli = false


func _sos_ciz() -> void:
	var r := Color(0.93, 0.33, 0.24)
	if kalan_sos.is_empty():
		sos.draw_circle(Vector2.ZERO, SOS_R, r.darkened(0.12))
		sos.draw_circle(Vector2.ZERO, SOS_R - 9.0, r)
	else:
		for p in sos_noktalari:
			if not kalan_sos.has(p):
				sos.draw_circle(p, 92.0, r)
	if pisti > 0.0:                              # eriyen peynir
		for i in 11:
			var p := Vector2.from_angle(i * 2.4) * (60.0 + 17.0 * i)
			sos.draw_circle(p, (34.0 + 9.0 * (i % 3)) * pisti, Color(1.0, 0.86, 0.45, 0.9))


func _girdi(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		basili = event.pressed
		if event.pressed and asama == "ye":
			dilim_ye(_dilim_no(event.position - TASMA))
	if basili and event is InputEventMouse:
		sos_sur(event.position - TASMA)


func sos_sur(p: Vector2) -> void:
	if kilitli or asama != "sos":
		return
	var once := kalan_sos.size()
	kalan_sos = kalan_sos.filter(func(n): return (p - ORTA).distance_to(n) > 82.0)
	if kalan_sos.size() == once:
		return
	SesYoneticisi.efekt("kopuk", 0.2, -10.0)
	sos.queue_redraw()
	if kalan_sos.is_empty():
		asama = "malzeme"
		SesYoneticisi.efekt("ding", 0.0, -4.0)
		_poz("gosterme")
		_tepsi_kur()


func _tepsi_kur() -> void:
	for i in MALZEMELER.size():
		var k := _kart(_resim("pizza/" + MALZEMELER[i], 150.0), MALZEMELER[i], Vector2(196, 196), func(b): koy(b.get_meta("ad")))
		k.position = Vector2(24 + i * 209, 1360)
		k.scale = Vector2.ZERO
		var tw := k.create_tween()
		tw.tween_interval(0.06 * i)
		tw.tween_property(k, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		kartlar.append(k)


func koy(ad: String) -> void:
	if kilitli or asama != "malzeme":
		return
	var yer: Vector2 = YERLER[konan] + Vector2(randf_range(-16, 16), randf_range(-16, 16))
	if konan == 6:
		yer = Vector2(-30, 20)
	konan += 1
	var m := _resim("pizza/" + ad, 122.0)
	m.pivot_offset = Vector2(61, 61)
	m.position = Vector2(BOY, BOY) / 2.0 + yer - Vector2(61, 61)
	m.rotation = randf_range(-0.6, 0.6)
	m.scale = Vector2(1.7, 1.7)
	ic.add_child(m)
	m.create_tween().tween_property(m, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("pop", 0.05 * konan, -5.0)
	var sn: float = Kelimeler.hemen(Kelimeler.SAYILAR[konan - 1])
	if konan >= KAC:
		kilitli = true
		_pisir(maxf(sn, 0.6))


func _pisir(sn: float) -> void:
	var benim := sira
	for k in kartlar:
		k.disabled = true
		k.create_tween().tween_property(k, "modulate:a", 0.0, 0.3)
	await get_tree().create_timer(sn).timeout
	if benim != sira:
		return
	asama = "firin"
	_poz("sasirma")
	firin = Control.new()                       # soldan gelir, pizza camın arkasında kalır
	firin.position = Vector2(-1100, 480)
	firin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kutu.add_child(firin)
	kutu.move_child(firin, tabak.get_index())
	var ic_isik := _panel(Vector2(120, 260), Vector2(660, 420), Color(0.35, 0.16, 0.1), 40, 0)
	firin.add_child(ic_isik)
	var on := _resim("pizza/firin", 10.0)
	on.size = Vector2(900, 820)
	on.position = firin.position
	kutu.add_child(on)
	var gel := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	gel.tween_property(firin, "position:x", 90.0, 0.6)
	gel.tween_property(on, "position:x", 90.0, 0.6)
	gel.tween_property(tabak, "scale", Vector2(0.8, 0.46), 0.6)
	gel.tween_property(tabak, "position", Vector2(540, 965), 0.6)
	SesYoneticisi.efekt("vuu", 0.0, -6.0)
	await get_tree().create_timer(0.75).timeout
	if benim != sira:
		return
	Kelimeler.hemen("sicak")
	var st: StyleBoxFlat = ic_isik.get_theme_stylebox("panel")
	var pis := create_tween().set_parallel()
	pis.tween_property(st, "bg_color", Color(1.0, 0.56, 0.2), 0.8)
	pis.tween_method(func(t: float):
		pisti = t
		sos.queue_redraw(), 0.0, 1.0, 2.0)
	pis.tween_property(ic, "modulate", Color(1.0, 0.93, 0.82), 2.0)
	for i in 3:
		get_tree().create_timer(0.5 + i * 0.6).timeout.connect(func(): if benim == sira: SesYoneticisi.efekt("tik", 0.0, -8.0))
	await get_tree().create_timer(2.5).timeout
	if benim != sira:
		return
	SesYoneticisi.efekt("ding", 0.0)
	_poz("sevinc")
	var git := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	git.tween_property(firin, "position:x", 1200.0, 0.6)
	git.tween_property(on, "position:x", 1200.0, 0.6)
	git.tween_property(tabak, "scale", Vector2.ONE, 0.5).set_delay(0.3)
	git.tween_property(tabak, "position", ORTA, 0.5).set_delay(0.3)
	await get_tree().create_timer(1.0).timeout
	if benim != sira:
		return
	for i in DILIM:                             # dilimler birbirinden ayrılır
		var yon := Vector2.from_angle(TAU * (i + 0.5) / DILIM - PI / 2.0)
		dilimler[i].create_tween().tween_property(dilimler[i], "position", yon * 20.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("citir", 0.0, -4.0)
	pv.render_target_update_mode = SubViewport.UPDATE_ONCE
	asama = "ye"
	kilitli = false


func _dilim_no(p: Vector2) -> int:
	var v := p - ORTA
	if v.length() > BOY / 2.0 + 40.0:
		return -1
	return int(fposmod(v.angle() + PI / 2.0, TAU) / TAU * DILIM) % DILIM


func dilim_ye(i: int) -> void:
	if kilitli or asama != "ye" or i < 0 or dilimler[i] == null:
		return
	var d := dilimler[i]
	dilimler[i] = null
	yenen += 1
	var agiz := pitir_yeri + Vector2(pitir_boy * 0.5, pitir_boy * 0.47) - ORTA
	tabak.move_child(d, -1)
	var tw := d.create_tween().set_parallel()
	tw.tween_property(d, "position", agiz, 0.4).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(d, "scale", Vector2(0.25, 0.25), 0.4)
	tw.chain().tween_callback(func():
		d.queue_free()
		_poz("yemek_bos")
		SesYoneticisi.efekt("citir", 0.15, -2.0))
	if yenen < DILIM:
		return
	kilitli = true
	var benim := sira
	await get_tree().create_timer(1.1).timeout
	if benim != sira:
		return
	SesYoneticisi.pitir_sesi("lezzet", 0.0)
	get_tree().call_group("canlilik", "konfeti")
	_tur_bitti(1.6)


func _kapandi() -> void:
	asama = ""
	basili = false
	pv.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_temizle()
	dilimler.clear()
	kartlar.clear()
