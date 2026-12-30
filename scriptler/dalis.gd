extends "res://scriptler/oyun_tabani.gd"
## "Dalış": Pıtır denizaltıyla suyun altında gezer; denizaltı parmağa gider, deniz sağa sola kayar.
## Pıtır balonunda bir deniz canlısı gösterir ve adını söyler, çocuk onu arar. Başka canlıya değince o da adını
## söyletip hoplar. Aranan ekranda değilse bir süre sonra ok yön gösterir. Plajdaki denizaltıdan ve parktan açılır.

const GENISLIK := 3240.0
const DENIZALTI := Vector2(368, 256)
const DEG := 215.0
const KUM_Y := 1530.0
const CANLILAR := ["balik", "yengec", "deniz_yildizi", "kabuk"]
const IPUCU_SN := 5.0

var gok: Control                           # su, ışık, kum ve bitkiler (paralaks)
var dunya: Control                         # canlılar ve denizaltı; kamera bunu kaydırır
var denizalti: Control
var yuz: TextureRect
var balon: Panel
var ok: TextureRect
var canlilar := {}                         # ad: {"n": Control, "p": Vector2, "bekle": float}
var sirasi: Array = []
var aranan := ""
var yer := Vector2(540, 900)
var hedef := Vector2(540, 900)             # ekran konumu
var kamera := 0.0
var basili := false
var gecen := 0.0
var zaman := 0.0
var suru: Array = []                       # arkadan geçen küçük balıklar
var kabarcik: Array = []


func _init() -> void:
	etkinlik = "dalis"
	set_turu = 4
	zemin_rengi = Color(0.16, 0.6, 0.82)


func _dugme_ikonu() -> void:
	dugme.add_child(_panel(Vector2(8, 8), Vector2(108, 108), Color(0.4, 0.78, 0.95), 54, 0))
	var cam := _panel(Vector2(38, 46), Vector2(30, 30), Color(0.75, 0.93, 1.0), 15, 0)
	dugme.add_child(cam)
	var r := _resim("dalis/denizalti", 98.0)
	r.position = Vector2(13, 15)
	dugme.add_child(r)


func _kuruldu() -> void:
	pitir_resmi.visible = false               # Pıtır denizaltının penceresinde
	for i in 9:
		suru.append([Vector2(randf() * GENISLIK, randf_range(420, 1250)), randf_range(50, 110) * (1.0 if i % 2 == 0 else -1.0), randf_range(60, 100)])
	for i in 26:
		kabarcik.append([Vector2(randf_range(0, 1080), randf_range(-100, 2000)), randf_range(6, 18), randf() * TAU])
	gok = Control.new()
	gok.position = -TASMA
	gok.size = SAHNE + TASMA * 2.0
	gok.mouse_filter = Control.MOUSE_FILTER_STOP
	gok.gui_input.connect(_girdi)
	gok.draw.connect(_deniz_ciz)
	kok.add_child(gok)
	kok.move_child(gok, 1)
	balon = _panel(Vector2(435, 40), Vector2(210, 210), Color.WHITE, 105)
	balon.pivot_offset = Vector2(105, 105)
	kok.add_child(balon)
	ok = _resim("ikonlar/ok", 130.0)
	ok.pivot_offset = Vector2(65, 65)
	kok.add_child(ok)


func _tur_basla() -> void:
	if tur_no == 0:
		_dunyayi_kur()
	aranan = sirasi[tur_no]
	gecen = 0.0
	for c in balon.get_children():
		c.queue_free()
	var r := R.yap(aranan, 150.0)
	r.position = Vector2(30, 30)
	balon.add_child(r)
	balon.scale = Vector2.ZERO
	balon.create_tween().tween_property(balon, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_poz("normal")
	Kelimeler.hemen(aranan)
	kilitli = false


func _dunyayi_kur() -> void:
	_temizle()
	canlilar.clear()
	yer = Vector2(540, 800)
	hedef = yer
	kamera = 0.0
	dunya = Control.new()
	dunya.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kutu.add_child(dunya)
	var x := [950.0, 1550.0, 2200.0, 2900.0]
	x.shuffle()
	for i in CANLILAR.size():
		var ad: String = CANLILAR[i]
		var n := R.yap(ad, 230.0)
		n.pivot_offset = Vector2(115, 200)
		dunya.add_child(n)
		canlilar[ad] = {"n": n, "p": Vector2(x[i], randf_range(700, 1050) if ad == "balik" else KUM_Y - 95.0), "bekle": 0.0}
	sirasi = CANLILAR.duplicate()
	while true:                                # uzaktan yakına hep aynı sırayla bulunmasın
		sirasi.shuffle()
		if canlilar[sirasi[0]]["p"].x > 1000.0:
			break
	denizalti = Control.new()
	denizalti.size = DENIZALTI
	denizalti.pivot_offset = DENIZALTI / 2.0
	denizalti.mouse_filter = Control.MOUSE_FILTER_IGNORE
	denizalti.add_child(_panel(Vector2(114, 80), Vector2(116, 116), Color(0.75, 0.93, 1.0), 58, 0))
	yuz = _resim("karakter/normal", 114.0)
	yuz.position = Vector2(115, 84)
	denizalti.add_child(yuz)
	var g := _resim("dalis/denizalti", 10.0)
	g.size = DENIZALTI
	denizalti.add_child(g)
	dunya.add_child(denizalti)
	SesYoneticisi.efekt("su", 0.0, -3.0)


## Yalnız yüz görünür.
func _poz(ad: String) -> void:
	if not is_instance_valid(yuz):
		return
	var a := AtlasTexture.new()
	a.atlas = load("res://gorseller/karakter/%s.png" % ad)
	a.region = Rect2(230, 150, 560, 552)
	yuz.texture = a


func _girdi(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		basili = event.pressed
	if basili and event is InputEventMouse:
		yonel(event.position - TASMA)


## p: ekrandaki yer. Basılı tutulduğu sürece kamera kaysa da denizaltı parmağa gider.
func yonel(p: Vector2) -> void:
	hedef = Vector2(p.x + kamera, clampf(p.y, 420.0, 1400.0))


func _process(delta: float) -> void:
	if not kok.visible or not is_instance_valid(denizalti):
		return
	zaman += delta
	var once := yer
	if basili:
		hedef.x += clampf((yer.x - kamera - 540.0), -300.0, 300.0) * delta * 1.5     # kamera kayarken parmak da ilerler
	hedef.x = clampf(hedef.x, 200.0, GENISLIK - 200.0)
	yer = yer.move_toward(yer.lerp(hedef, 1.0 - exp(-3.5 * delta)), 900.0 * delta)
	kamera = lerpf(kamera, clampf(yer.x - 540.0, 0.0, GENISLIK - 1080.0), 1.0 - exp(-4.0 * delta))
	dunya.position.x = -kamera
	var vx := (yer.x - once.x) / maxf(delta, 0.001)
	if absf(vx) > 40.0:
		denizalti.scale.x = move_toward(denizalti.scale.x, signf(vx), delta * 7.0)
	denizalti.position = yer - DENIZALTI / 2.0 + Vector2(0, sin(zaman * 1.8) * 12.0)
	denizalti.rotation = lerpf(denizalti.rotation, clampf((yer.y - once.y) / maxf(delta, 0.001) * 0.0004, -0.25, 0.25) * signf(denizalti.scale.x), 0.1)
	for ad in canlilar:
		var c: Dictionary = canlilar[ad]
		var p: Vector2 = c["p"] + (Vector2(sin(zaman * 0.7) * 120.0, sin(zaman * 1.3) * 40.0) if ad == "balik" else Vector2(sin(zaman * 0.8) * 50.0, 0) if ad == "yengec" else Vector2.ZERO)
		c["n"].position = p - Vector2(115, 115)
		c["bekle"] = maxf(0.0, c["bekle"] - delta)
		if not kilitli and c["bekle"] <= 0.0 and p.distance_to(yer) < DEG:
			deg(ad)
	gecen += delta
	var ekran: float = canlilar[aranan]["p"].x - kamera
	var goster := not kilitli and gecen > IPUCU_SN and (ekran < 0.0 or ekran > 1080.0)
	ok.visible = goster
	ok.flip_h = ekran < 0.0
	ok.position = Vector2(920.0 if ekran > 0.0 else 30.0, 880.0) + Vector2(sin(zaman * 5.0) * 14.0, 0)
	for s in suru:
		s[0].x = fposmod(s[0].x + s[1] * delta, GENISLIK)
	for k in kabarcik:
		k[0].y -= (50.0 + k[1] * 6.0) * delta
		if k[0].y < -300.0:
			k[0] = Vector2(randf_range(0, 1080), 2100.0)
	gok.queue_redraw()


func deg(ad: String) -> void:
	var c: Dictionary = canlilar[ad]
	c["bekle"] = 3.5
	var n: Control = c["n"]
	var tw := n.create_tween()
	tw.tween_property(n, "scale", Vector2(1.25, 0.8), 0.1)
	tw.tween_property(n, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	var sn: float = Kelimeler.hemen(ad)
	if ad != aranan:
		SesYoneticisi.efekt("boing", 0.2, -8.0)
		return
	SesYoneticisi.efekt("ding", 0.1, -3.0)
	for i in 5:
		var k := _resim("efektler/kalp", 60.0)
		k.position = c["p"] + Vector2(randf_range(-110, 50), -90)
		dunya.add_child(k)
		var tk := k.create_tween().set_parallel()
		tk.tween_property(k, "position:y", k.position.y - randf_range(160, 260), 1.1)
		tk.tween_property(k, "modulate:a", 0.0, 1.1)
		tk.chain().tween_callback(k.queue_free)
	_tur_bitti(maxf(sn, 1.0) + 0.7)


func _deniz_ciz() -> void:
	gok.draw_set_transform(TASMA)
	var ust := Color(0.42, 0.85, 0.95)
	var alt := Color(0.08, 0.36, 0.66)
	gok.draw_polygon(PackedVector2Array([Vector2(-900, -900), Vector2(1980, -900), Vector2(1980, 2820), Vector2(-900, 2820)]), PackedColorArray([ust, ust, alt, alt]))
	for i in 5:                                # yukarıdan inen ışık
		var x := 60.0 + i * 260.0 + sin(zaman * 0.4 + i) * 40.0 - kamera * 0.05
		gok.draw_polygon(PackedVector2Array([Vector2(x, -900), Vector2(x + 90, -900), Vector2(x - 120, 1500), Vector2(x - 330, 1500)]),
			PackedColorArray([Color(1, 1, 1, 0.2), Color(1, 1, 1, 0.2), Color(1, 1, 1, 0), Color(1, 1, 1, 0)]))
	for i in 9:                                # uzaktaki kayalar
		gok.draw_circle(Vector2(i * 290.0 - kamera * 0.35, 1640), 190.0 + 50.0 * (i % 3), Color(0.12, 0.44, 0.7))
	var balik: Texture2D = preload("res://gorseller/plaj/balik.png")
	for s in suru:
		var p := Vector2(fposmod(s[0].x - kamera * 0.6, GENISLIK) - 200.0, s[0].y + sin(zaman * 1.5 + s[2]) * 20.0)
		gok.draw_set_transform(TASMA + p, 0.0, Vector2(signf(s[1]), 1.0))
		gok.draw_texture_rect(balik, Rect2(-s[2] / 2.0, -s[2] / 2.0, s[2], s[2]), false, Color(1, 1, 1, 0.6))
	gok.draw_set_transform(TASMA)
	var kum := PackedVector2Array()
	for i in 41:
		var x := -900.0 + i * 72.0
		kum.append(Vector2(x, KUM_Y + sin((x + kamera) * 0.006) * 26.0))
	kum.append(Vector2(1980, 2820))
	kum.append(Vector2(-900, 2820))
	gok.draw_colored_polygon(kum, Color(0.98, 0.87, 0.62))
	for i in 22:
		var x := i * 157.0 + 40.0 - kamera
		if x > -950.0 and x < 2000.0:
			gok.draw_circle(Vector2(x, 1640 + (i * 97) % 330), 9.0, Color(0.9, 0.76, 0.5))
	var mercan: Texture2D = preload("res://gorseller/dalis/mercan.png")
	for i in 12:
		var x := 120.0 + i * 285.0 - kamera
		if x < -950.0 or x > 2000.0:
			continue
		if i % 2 == 0:
			var b := 220.0 + 50.0 * (i % 3)
			gok.draw_texture_rect(mercan, Rect2(x - b / 2.0, KUM_Y + 30.0 - b, b, b * 1.067), false, [Color(1.0, 0.5, 0.6), Color(1.0, 0.66, 0.3), Color(0.8, 0.55, 0.95)][(i / 2) % 3])
		else:
			for k in 3:                          # salınan yosun
				var h := 230.0 + 70.0 * ((i + k) % 3)
				var n := PackedVector2Array()
				for j in 13:
					n.append(Vector2(x + (k - 1) * 38.0 + sin(zaman * 1.3 + j * 0.45 + i + k) * 3.0 * j, KUM_Y + 25.0 - h * j / 12.0))
				gok.draw_polyline(n, CIZGI, 30.0, true)
				gok.draw_polyline(n, Color(0.35, 0.75, 0.42) if k % 2 == 0 else Color(0.5, 0.84, 0.4), 19.0, true)
	for k in kabarcik:
		var p: Vector2 = k[0] + Vector2(sin(zaman * 1.6 + k[2]) * 14.0, 0)
		gok.draw_circle(p, k[1], Color(1, 1, 1, 0.22))
		gok.draw_arc(p, k[1], 0, TAU, 20, Color(1, 1, 1, 0.6), 2.5, true)


func _kapandi() -> void:
	basili = false
	_temizle()
	canlilar.clear()
	ok.visible = false
