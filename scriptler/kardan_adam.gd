extends "res://scriptler/oyun_tabani.gd"
## "Kardan adam": çocuk kartopunu karda sağa sola sürükler, top yuvarlandıkça büyür; dolunca yerine zıplar.
## Üç top (büyük, orta, küçük) üst üste gelince gözleri açılır; tepsiden havuç burun, şapka ve atkı ya da papyon takılır.
## Aynı yere yeni şey takılırsa öncekinin yerini alır. Üçü de takılınca kardan adam dans eder. Üç kardan adam bir set.

const ZEMIN_Y := 1330.0
const TOP_YARICAP := [185.0, 140.0, 105.0]
const GOVDE_X := 540.0
const YOL := 2300.0                       # topun dolması için yuvarlanacağı yol (piksel)
const SAPKALAR := ["kis_beresi", "sihirbaz_sapkasi", "parti_kulahi", "korsan_sapkasi", "tac", "asci_sapkasi", "kasket"]
const TEPSI_Y := 1400.0

var gok: Control                         # kar ve kartopları burada çizilir
var adam: Control                        # üst üste gelen toplar ve giysiler; dans ederken birlikte sallanır
var top: Control
var no := 0
var birikim := 0.0
var donus := 0.0
var tutuyor := false
var takilan := {}                        # "burun", "bas", "boyun": Control
var tepsi: Array[Button] = []
var zaman := 0.0
var kar: Array = []


func _init() -> void:
	etkinlik = "kardan_adam"
	set_turu = 3
	zemin_rengi = Color(0.6, 0.83, 0.97)
	pitir_boy = 300.0
	pitir_yeri = Vector2(190, 40)


func _dugme_ikonu() -> void:
	dugme.add_child(_panel(Vector2(30, 56), Vector2(64, 56), Color.WHITE, 28, 5))
	dugme.add_child(_panel(Vector2(40, 22), Vector2(44, 42), Color.WHITE, 21, 5))
	for x in [50, 66]:
		dugme.add_child(_panel(Vector2(x, 36), Vector2(8, 8), CIZGI, 4, 0))
	var h := _resim("kozmetik/kis_beresi", 44.0)
	h.position = Vector2(40, -8)
	dugme.add_child(h)


func _kuruldu() -> void:
	for i in 46:
		kar.append([Vector2(randf_range(0, 1080), randf_range(-300, 2000)), randf_range(4.0, 11.0), randf() * TAU])
	_bulutlar(kok.get_child(0), [[TASMA + Vector2(700, 120), 240.0], [TASMA + Vector2(60, 400), 200.0]])
	gok = Control.new()
	gok.position = -TASMA
	gok.size = SAHNE + TASMA * 2.0
	gok.mouse_filter = Control.MOUSE_FILTER_STOP
	gok.gui_input.connect(_kar_girdi)
	gok.draw.connect(_manzara_ciz)
	kok.add_child(gok)
	kok.move_child(gok, 1)
	var on := Control.new()                   # yağan kar her şeyin önünde
	on.mouse_filter = Control.MOUSE_FILTER_IGNORE
	on.z_index = 4
	on.draw.connect(func():
		for k in kar:
			on.draw_circle(k[0], k[1], Color(1, 1, 1, 0.85)))
	kok.add_child(on)
	gok.set_meta("on", on)


func _manzara_ciz() -> void:
	gok.draw_set_transform(TASMA)
	for t in [[Vector2(140, 1500), 620.0, Color(0.86, 0.94, 1.0)], [Vector2(960, 1560), 640.0, Color(0.9, 0.96, 1.0)]]:
		gok.draw_circle(t[0], t[1], t[2])
	for x in [70.0, 235.0, 890.0, 1020.0]:       # karlı çamlar
		var y := 990.0 + absf(x - 540.0) * 0.08
		gok.draw_rect(Rect2(x - 12, y, 24, 60), Color(0.55, 0.36, 0.22))
		for i in 3:
			var g := 95.0 - i * 22.0
			var u := y - i * 62.0
			gok.draw_colored_polygon(PackedVector2Array([Vector2(x - g, u), Vector2(x + g, u), Vector2(x, u - 105)]), Color(0.27, 0.6, 0.45))
			gok.draw_colored_polygon(PackedVector2Array([Vector2(x - g * 0.42, u - 61), Vector2(x + g * 0.42, u - 61), Vector2(x, u - 105)]), Color.WHITE)
	gok.draw_rect(Rect2(-900, 1130, 2900, 2000), Color(0.97, 0.99, 1.0))
	gok.draw_rect(Rect2(-900, 1130, 2900, 10), Color(0.83, 0.91, 0.98))


func _tur_basla() -> void:
	_temizle()
	tepsi.clear()
	takilan.clear()
	no = 0
	tutuyor = false
	adam = Control.new()
	adam.position = Vector2(GOVDE_X, ZEMIN_Y)     # orijin tabanda
	adam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kutu.add_child(adam)
	_poz("merak_yana")
	_yeni_top()
	Kelimeler.hemen("kar")
	kilitli = false


func yaricap() -> float:
	return lerpf(38.0, TOP_YARICAP[no], birikim)


func _top_dugumu() -> Control:
	var t := Control.new()
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.set_meta("r", 38.0)
	t.set_meta("donus", 0.0)
	t.draw.connect(func():
		var r: float = t.get_meta("r")
		t.draw_circle(Vector2.ZERO, r + 4.0, CIZGI)
		t.draw_circle(Vector2.ZERO, r - 4.0, Color(0.84, 0.91, 0.98))
		t.draw_circle(Vector2(-r * 0.08, -r * 0.1), r * 0.86, Color.WHITE)
		for i in 5:                               # yuvarlanırken dönen kar izleri
			var y := Vector2.from_angle(float(t.get_meta("donus")) + i * TAU / 5.0) * r * 0.55
			t.draw_circle(y, r * 0.07, Color(0.82, 0.9, 0.98)))
	return t


func _yeni_top() -> void:
	birikim = 0.0
	top = _top_dugumu()
	top.position = Vector2(860, ZEMIN_Y + 40.0 - 38.0)
	kutu.add_child(top)
	top.scale = Vector2.ZERO
	top.create_tween().tween_property(top, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _kar_girdi(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		tutuyor = event.pressed
		if event.pressed:
			yuvarla(clampf(event.position.x - TASMA.x - (top.position.x if top else 0.0), -160.0, 160.0))
	elif event is InputEventMouseMotion and tutuyor:
		yuvarla(event.relative.x)


## Topu dx kadar yuvarlar (sınama da çağırır); dolunca yerine zıplar. Yalnız dokunmak da biraz yuvarlar.
func yuvarla(dx: float) -> void:
	if kilitli or top == null:
		return
	birikim = minf(1.0, birikim + absf(dx) / YOL)
	var r := yaricap()
	top.position.x = clampf(top.position.x + dx, 120.0, 960.0)
	top.position.y = ZEMIN_Y + 40.0 - r
	top.set_meta("r", r)
	top.set_meta("donus", float(top.get_meta("donus")) + dx / r)
	top.queue_redraw()
	if int(birikim * 8.0) != int((birikim - absf(dx) / YOL) * 8.0):
		SesYoneticisi.efekt("adim", 0.3, -6.0)
	if birikim >= 1.0:
		_yerlestir()


func _yerlestir() -> void:
	kilitli = true
	var benim := sira
	var t := top
	top = null
	kutu.remove_child(t)
	adam.add_child(t)
	t.position = t.position - adam.position
	var y := -TOP_YARICAP[0]
	for i in no:
		y -= TOP_YARICAP[i] * 0.78 + TOP_YARICAP[i + 1] * 0.78
	var tw := t.create_tween()
	tw.tween_property(t, "position", Vector2(0, y - 160.0), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(t, "position", Vector2(0, y), 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("pop", 0.1 + 0.1 * no, -3.0)
	_poz("sevinc")
	var sn: float = Kelimeler.hemen(Kelimeler.SAYILAR[no])
	no += 1
	await get_tree().create_timer(maxf(sn, 0.7)).timeout
	if benim != sira:
		return
	_poz("merak_yana")
	if no < 3:
		_yeni_top()
	else:
		_yuzunu_ac(y)
		_tepsi_kur()
	kilitli = false


func bas_y() -> float:
	return -TOP_YARICAP[0] - 0.78 * (TOP_YARICAP[0] + 2.0 * TOP_YARICAP[1] + TOP_YARICAP[2])


func _yuzunu_ac(y: float) -> void:
	for x in [-36.0, 36.0]:                       # kömür gözler
		adam.add_child(_panel(Vector2(x - 11, y - 36), Vector2(22, 26), CIZGI, 11, 0))
	for i in 5:                                   # gülen ağız
		var a := PI * (0.25 + 0.125 * i)
		adam.add_child(_panel(Vector2(cos(a) * 52.0 - 5, y + sin(a) * 52.0 - 5), Vector2(11, 11), CIZGI, 5, 0))
	for i in 3:                                   # düğmeler
		var r: Color = [R.RENK["kirmizi"], R.RENK["sari"], R.RENK["mavi"]][i]
		adam.add_child(_panel(Vector2(-15, -TOP_YARICAP[0] * 1.98 + i * 62.0), Vector2(30, 30), r, 15, 4))
	SesYoneticisi.efekt("ding", 0.1)


func _tepsi_kur() -> void:
	var s: Array = SAPKALAR.duplicate()
	s.shuffle()
	var l := [["burun", "yiyecek/havuc"], ["bas", "kozmetik/" + s[0]], ["bas", "kozmetik/" + s[1]], ["bas", "kozmetik/" + s[2]],
		["boyun", "kozmetik/atki"], ["boyun", "kozmetik/papyon"]]
	for i in l.size():
		var k := _kart(_resim(l[i][1], 126.0), l[i][1], Vector2(166, 166), func(b): tak(b.get_meta("yuva"), b.get_meta("ad")))
		k.set_meta("yuva", l[i][0])
		k.position = Vector2(22 + i * 174, TEPSI_Y + 70.0)
		k.scale = Vector2.ZERO
		var tw := k.create_tween()
		tw.tween_interval(0.06 * i)
		tw.tween_property(k, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tepsi.append(k)


## Yüze takılınca havucun yalnız turuncu ucu görünür.
func _burun() -> Control:
	var b := Control.new()
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.draw.connect(func():
		var n := PackedVector2Array([Vector2(-10, -17), Vector2(84, 10), Vector2(-6, 19), Vector2(-17, 2)])
		b.draw_colored_polygon(n, Color(1.0, 0.56, 0.16))
		n.append(n[0])
		b.draw_polyline(n, CIZGI, 6.0, true)
		b.draw_line(Vector2(16, -6), Vector2(20, 4), CIZGI, 4.0, true)
		b.draw_line(Vector2(40, 12), Vector2(43, 4), CIZGI, 4.0, true))
	return b


func tak(yuva: String, ad: String) -> void:
	if kilitli or no < 3:
		return
	if takilan.has(yuva):
		takilan[yuva].queue_free()
	var boy: float = {"burun": 86.0, "bas": 270.0, "boyun": 250.0}[yuva]
	var r: Control = _burun() if yuva == "burun" else _resim(ad, boy)
	r.pivot_offset = Vector2(boy, boy) / 2.0
	var y := bas_y()
	match yuva:
		"burun":
			r.pivot_offset = Vector2.ZERO
			r.position = Vector2(0, y + 6)
		"bas": r.position = Vector2(-boy / 2.0, y - TOP_YARICAP[2] * 0.62 - boy * 0.85)       # şapkanın altı karenin %85'inde
		"boyun": r.position = Vector2(-boy / 2.0, y + TOP_YARICAP[2] * 0.72 - boy * (0.25 if ad.ends_with("atki") else 0.45))
	r.scale = Vector2(1.6, 1.6)
	r.create_tween().tween_property(r, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	adam.add_child(r)
	takilan[yuva] = r
	SesYoneticisi.efekt("pop", 0.2, -4.0)
	var sn: float = Kelimeler.hemen({"burun": "havuc", "bas": "tac" if ad.ends_with("tac") else "sapka", "boyun": "atki" if ad.ends_with("atki") else "papyon"}[yuva])
	if takilan.size() < 3:
		return
	kilitli = true
	for k in tepsi:
		k.disabled = true
		k.create_tween().tween_property(k, "modulate:a", 0.0, 0.3)
	var tw := adam.create_tween()
	for i in 6:
		tw.tween_property(adam, "rotation", 0.1 if i % 2 == 0 else -0.1, 0.24).set_trans(Tween.TRANS_SINE)
	tw.tween_property(adam, "rotation", 0.0, 0.2)
	SesYoneticisi.efekt("ding", 0.2)
	get_tree().call_group("canlilik", "konfeti")
	_tur_bitti(maxf(sn, 0.5) + 1.7)


func _process(delta: float) -> void:
	if not kok.visible:
		return
	zaman += delta
	for k in kar:
		k[0] += Vector2(sin(zaman + k[2]) * 22.0, 60.0 + k[1] * 9.0) * delta
		if k[0].y > 2300.0:
			k[0].y = -300.0
	gok.get_meta("on").queue_redraw()


func _kapandi() -> void:
	tutuyor = false
	top = null
	_temizle()
	tepsi.clear()
	takilan.clear()
