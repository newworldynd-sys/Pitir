extends "res://scriptler/oyun_tabani.gd"
## "Uzay yolculuğu": Pıtır rokette uçar, roket parmağı izler. Yıldızlar toplandıkça sayılır; yeterince yıldız
## toplanınca bir gezegene inilir, uzaylı el sallar ve gezegenin rengi söylenir. Üçüncü durak hep Ay'dır.
## Kaçan yıldızın yerine yenisi gelir; göktaşına çarpmak yalnız roketi sallar.

const ROKET := Vector2(270, 390)
const YAKALA := 150.0
const GEZEGEN := Vector2(540, 1290)       # iniş anında gezegenin ortası
const GEZEGEN_BOY := 820.0
const ALT_Y := 1330.0

var asama := ""                           # "ucus", "varis"
var roket: Control
var yuz: TextureRect
var ates: TextureRect
var gezegen: Control
var hedef := Vector2(540, 1200)
var istenen := 4
var toplanan := 0
var duraklar: Array = []
var cisimler: Array = []                  # {"n": Control, "tur": "yildiz"/"tas", "hiz", "carpti"}
var sonraki := 0.0
var zaman := 0.0
var hiz := 1.0                            # arka plandaki yıldızların akışı
var gok: Control
var noktalar: Array = []


func _init() -> void:
	etkinlik = "uzay"
	set_turu = 3
	zemin_rengi = Color(0.13, 0.11, 0.34)


func _dugme_ikonu() -> void:
	dugme.add_child(_panel(Vector2(8, 8), Vector2(108, 108), Color(0.2, 0.17, 0.45), 54, 0))
	var r := _resim("uzay/roket", 100.0)
	var cam := _panel(Vector2(35, 26), Vector2(30, 30), Color(0.62, 0.84, 1.0), 15, 0)
	cam.show_behind_parent = true
	r.add_child(cam)
	r.pivot_offset = Vector2(50, 50)
	r.rotation = 0.5
	r.position = Vector2(12, 12)
	dugme.add_child(r)


func _kuruldu() -> void:
	pitir_resmi.visible = false              # Pıtır roketin penceresinde
	for i in 90:
		noktalar.append([Vector2(randf_range(-100, 1180), randf_range(-400, 2300)), randf_range(2.0, 6.0), randf() * TAU,
			[Color.WHITE, Color(1.0, 0.9, 0.6), Color(0.7, 0.85, 1.0), Color(1.0, 0.75, 0.9)][i % 4]])
	gok = Control.new()
	gok.position = -TASMA
	gok.size = SAHNE + TASMA * 2.0
	gok.mouse_filter = Control.MOUSE_FILTER_STOP
	gok.gui_input.connect(_girdi)
	gok.draw.connect(_gok_ciz)
	kok.add_child(gok)
	kok.move_child(gok, 1)


func _gok_ciz() -> void:
	gok.draw_set_transform(TASMA)
	for b in [[Vector2(180, 420), 420.0, Color(0.45, 0.25, 0.7, 0.10)], [Vector2(920, 1050), 520.0, Color(0.2, 0.5, 0.85, 0.10)], [Vector2(240, 1700), 460.0, Color(0.9, 0.35, 0.6, 0.08)]]:
		for k in 3:
			gok.draw_circle(b[0], b[1] * (1.0 - k * 0.25), b[2])
	for n in noktalar:
		gok.draw_circle(n[0], n[1], Color(n[3], 0.55 + 0.4 * sin(zaman * 2.0 + n[2])))


func _tur_basla() -> void:
	_temizle()
	cisimler.clear()
	toplanan = 0
	sonraki = 0.0
	hiz = 1.0
	gezegen = null
	istenen = 4 if biten_set() < 1 else 5 if biten_set() < 3 else randi_range(6, 8)
	if tur_no == 0:
		duraklar = R.RENK.keys()
		duraklar.shuffle()
		duraklar = duraklar.slice(0, 2) + ["ay"]
	roket = Control.new()
	roket.size = ROKET
	roket.pivot_offset = ROKET / 2.0
	roket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	roket.z_index = 2
	ates = _parca("ates", Vector2(74, 120), Vector2(98, 356))
	ates.pivot_offset = Vector2(37, 0)
	roket.add_child(ates)
	roket.add_child(_panel(Vector2(70, 92), Vector2(130, 138), Color(0.62, 0.84, 1.0), 60, 0))
	yuz = _resim("karakter/normal", 10.0)
	yuz.position = Vector2(68, 96)
	yuz.size = Vector2(134, 132)
	roket.add_child(yuz)
	_poz("sevinc")
	roket.add_child(_parca("roket", ROKET, Vector2.ZERO))
	kutu.add_child(roket)
	hedef = Vector2(540, 1200)
	roket.position = Vector2(540, 2300) - ROKET / 2.0
	SesYoneticisi.efekt("vuu", 0.1, -4.0)
	asama = "ucus"
	kilitli = false


func _parca(ad: String, boyut: Vector2, yer: Vector2) -> TextureRect:
	var r := _resim("uzay/" + ad, 10.0)
	r.size = boyut
	r.position = yer
	return r


## Yalnız yüz görünür: karenin baş kısmı pencereye sığdırılır.
func _poz(ad: String) -> void:
	if not is_instance_valid(yuz):
		return
	var a := AtlasTexture.new()
	a.atlas = load("res://gorseller/karakter/%s.png" % ad)
	a.region = Rect2(230, 150, 560, 552)
	yuz.texture = a


func _girdi(event: InputEvent) -> void:
	var basili: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if basili or (event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		yonel(event.position - TASMA)


## Roketin gideceği yer (kok konumu); parmak roketi örtmesin diye roket biraz üstünde durur.
func yonel(p: Vector2) -> void:
	hedef = Vector2(clampf(p.x, 130.0, 950.0), clampf(p.y - 130.0, 500.0, ALT_Y))


func _process(delta: float) -> void:
	if not kok.visible:
		return
	zaman += delta
	for n in noktalar:
		n[0].y += (40.0 + n[1] * 45.0) * hiz * delta
		if n[0].y > 2350.0:
			n[0].y -= 2750.0
	gok.queue_redraw()
	if not is_instance_valid(roket):
		return
	ates.scale = Vector2(1.0, 0.85 + 0.25 * sin(zaman * 30.0)) * (1.0 if hiz > 0.3 else 0.0)
	if asama != "ucus":
		return
	var once := roket.position
	roket.position = roket.position.lerp(hedef - ROKET / 2.0, 1.0 - exp(-7.0 * delta))
	roket.rotation = lerpf(roket.rotation, clampf((roket.position.x - once.x) / maxf(delta, 0.001) * 0.0006, -0.4, 0.4), 0.15)
	sonraki -= delta
	if sonraki <= 0.0:
		sonraki = 0.75
		_cisim("tas" if randf() < 0.18 and toplanan > 0 else "yildiz")
	var orta := roket.position + ROKET / 2.0
	for c in cisimler.duplicate():
		c["n"].position.y += c["hiz"] * delta
		c["n"].rotation += delta * (0.8 if c["tur"] == "tas" else 0.4)
		if c["n"].position.y > 2300.0:
			c["n"].queue_free()
			cisimler.erase(c)
		elif not c["carpti"] and orta.distance_to(c["n"].position + c["n"].size / 2.0) < YAKALA:
			if c["tur"] == "tas":
				_carp(c)
			else:
				topla(c)
				if asama != "ucus":
					return


func _cisim(tur: String) -> Dictionary:
	var n: Control
	if tur == "yildiz":
		n = _resim("efektler/yildiz", 130.0)
	else:
		n = _resim("uzay/gezegen", 120.0, Color(0.72, 0.6, 0.55))
	n.pivot_offset = n.size / 2.0
	n.position = Vector2(randf_range(80, 1000) - n.size.x / 2.0, -350.0)
	kutu.add_child(n)
	var c := {"n": n, "tur": tur, "hiz": randf_range(430.0, 560.0), "carpti": false}
	cisimler.append(c)
	return c


func _carp(c: Dictionary) -> void:
	c["carpti"] = true
	SesYoneticisi.efekt("boing", 0.2, -4.0)
	_poz("sasirma")
	var tw := roket.create_tween()
	for a in [0.35, -0.35, 0.2, 0.0]:
		tw.tween_property(roket, "rotation", a, 0.09)
	tw.tween_callback(_poz.bind("sevinc"))
	var yon := 1.0 if c["n"].position.x > roket.position.x else -1.0
	c["n"].create_tween().tween_property(c["n"], "position:x", c["n"].position.x + yon * 700.0, 0.8)


func topla(c: Dictionary) -> void:
	if asama != "ucus":
		return
	cisimler.erase(c)
	toplanan += 1
	var n: Control = c["n"]
	var tw := n.create_tween()
	tw.tween_property(n, "scale", Vector2(1.7, 1.7), 0.12)
	tw.tween_property(n, "scale", Vector2.ZERO, 0.2)
	tw.tween_callback(n.queue_free)
	SesYoneticisi.efekt("ding", 0.05 * toplanan, -5.0)
	var sn: float = Kelimeler.hemen(Kelimeler.SAYILAR[toplanan - 1])
	if toplanan >= istenen:
		_varis(sn)


func _varis(sn: float) -> void:
	asama = "varis"
	kilitli = true
	var benim := sira
	for c in cisimler:
		var n: Control = c["n"]
		n.create_tween().tween_property(n, "modulate:a", 0.0, 0.3)
	var ad: String = duraklar[tur_no]
	gezegen = _resim("uzay/gezegen", GEZEGEN_BOY, Color(1.0, 0.96, 0.82) if ad == "ay" else R.RENK[ad].lightened(0.12))
	gezegen.position = Vector2(GEZEGEN.x - GEZEGEN_BOY / 2.0, 2400.0)
	kutu.add_child(gezegen)
	kutu.move_child(gezegen, 0)
	var tepe := GEZEGEN.y - GEZEGEN_BOY * 0.48
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(gezegen, "position:y", GEZEGEN.y - GEZEGEN_BOY / 2.0, 1.5)
	tw.tween_property(roket, "position", Vector2(400, tepe - 320.0) - Vector2(ROKET.x / 2.0, 130.0), 0.9)
	tw.tween_property(roket, "rotation", 0.0, 0.4)
	tw.tween_property(self, "hiz", 0.12, 1.4)
	tw.chain().tween_property(roket, "position:y", tepe - ROKET.y + 40.0, 0.5).set_ease(Tween.EASE_IN)
	await get_tree().create_timer(maxf(sn, 2.1)).timeout
	if benim != sira:
		return
	SesYoneticisi.efekt("pop", 0.0, -2.0)
	var u := _parca("uzayli", Vector2(208, 256), Vector2(585, tepe - 190.0))
	u.pivot_offset = Vector2(104, 250)
	u.scale = Vector2.ZERO
	kutu.add_child(u)
	var tu := u.create_tween()
	tu.tween_property(u, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	for i in 8:
		tu.tween_property(u, "rotation", 0.13 if i % 2 == 0 else -0.13, 0.22).set_trans(Tween.TRANS_SINE)
	get_tree().call_group("canlilik", "konfeti")
	_tur_bitti(maxf(Kelimeler.hemen(ad), 1.0) + 1.6)


func _kapandi() -> void:
	asama = ""
	_temizle()
	cisimler.clear()
	gezegen = null
