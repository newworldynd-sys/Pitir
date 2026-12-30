extends Node2D
## Ateş böcekleri: ormandaki güneşe dokununca akşam olur, yedi böcek uçuşur. Dokunulan böcek kendi renginde yanar,
## bir nota çalar ve yananlar sayılır. Hepsi yanınca bir kalp çizip dönerler, sonra gün geri gelir.
## Dokunulmazsa akşam kendiliğinden biter. Konumlar orman pikselidir.

const GUNES := Vector2(735, 285)
const GUNES_YARICAP := 110.0
const ALAN := Rect2(120, 430, 840, 900)
const SURE := 40.0
const DOKUN := 105.0
const NOTA := [0, 2, 4, 5, 7, 9, 11]
const RENKLER := [Color(1.0, 0.4, 0.4), Color(1.0, 0.65, 0.25), Color(1.0, 0.9, 0.35), Color(0.5, 0.95, 0.5), Color(0.4, 0.8, 1.0), Color(0.75, 0.55, 1.0), Color(1.0, 0.6, 0.85)]

var ana
var pitir
var karanlik: Node2D
var on: Node2D                             # böcekler her şeyin önünde
var acik := false
var guc := 0.0
var kalan := 0.0
var zaman := 0.0
var bocekler: Array = []                   # {"p", "faz", "yandi", "parla"}
var yanan := 0
var kalp := 0.0                            # 0: serbest uçuş, 1: kalp biçimi


func _ready() -> void:
	karanlik = Node2D.new()
	karanlik.draw.connect(_karanlik_ciz)
	add_child(karanlik)
	on = Node2D.new()
	on.z_index = 7
	on.draw.connect(_bocek_ciz)
	add_child(on)


func basla() -> void:
	if acik:
		return
	acik = true
	kalan = SURE
	yanan = 0
	kalp = 0.0
	bocekler.clear()
	for i in RENKLER.size():
		bocekler.append({"p": Vector2(randf_range(ALAN.position.x, ALAN.end.x), randf_range(ALAN.position.y, ALAN.end.y)), "faz": i * 1.7, "yandi": false, "parla": 0.0})
	SesYoneticisi.efekt("ruzgar", 0.0, -10.0)
	Kelimeler.soyle("gece", 0.5)
	if pitir.durum == pitir.Durum.DINLIYOR:
		pitir.ilgilen()


func bitir() -> void:
	acik = false


## i. böceğin serbest uçuşta gitmek istediği yer.
func _gezinti(i: int) -> Vector2:
	var f: float = bocekler[i]["faz"]
	var o := ALAN.get_center()
	return o + Vector2(sin(zaman * 0.37 + f * 2.1) * 0.5 + sin(zaman * 0.21 + f) * 0.45, cos(zaman * 0.31 + f * 1.3) * 0.5 + sin(zaman * 0.17 + f * 3.0) * 0.45) * ALAN.size / 2.0


func _kalp_yeri(i: int) -> Vector2:
	var t := TAU * i / bocekler.size() + zaman * 0.9
	return Vector2(540, 620) + Vector2(16.0 * pow(sin(t), 3.0), -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))) * 17.0


func _process(delta: float) -> void:
	if not acik and guc <= 0.0:
		return
	zaman += delta
	if acik and (ana.oda != 5 or ana.gecis):
		bitir()
	kalan -= delta
	if kalan <= 0.0:
		acik = false
	guc = move_toward(guc, 1.0 if acik else 0.0, delta * 0.9)
	kalp = move_toward(kalp, 1.0 if yanan == bocekler.size() else 0.0, delta * 0.8)
	for i in bocekler.size():
		var b: Dictionary = bocekler[i]
		b["p"] = b["p"].lerp(_gezinti(i).lerp(_kalp_yeri(i), kalp), 1.0 - exp(-2.5 * delta))
		b["parla"] = move_toward(b["parla"], 0.0, delta * 1.5)
	karanlik.queue_redraw()
	on.queue_redraw()


func yak(i: int) -> void:
	var b: Dictionary = bocekler[i]
	b["parla"] = 1.0
	var p := SesYoneticisi.efekt("yildiz", 0.0, -8.0)
	if p:
		p.pitch_scale = pow(2.0, NOTA[i] / 12.0) * 0.9
	if b["yandi"]:
		return
	b["yandi"] = true
	yanan += 1
	kalan = maxf(kalan, 15.0)
	Kelimeler.hemen(Kelimeler.SAYILAR[yanan - 1])
	if yanan == bocekler.size():
		kalan = 9.0
		OyunDurumu.etkinlik_say("ates_bocegi")
		get_tree().call_group("canlilik", "konfeti")
		if pitir.durum == pitir.Durum.DINLIYOR or pitir.durum == pitir.Durum.TEPKI:
			pitir.sevin("ates_bocegi")


func _karanlik_ciz() -> void:
	if guc <= 0.0:
		return
	karanlik.draw_rect(Rect2(0, -900, 1080, 3720), Color(0.05, 0.07, 0.27, 0.66 * guc))
	karanlik.draw_circle(GUNES, 74.0, Color(1.0, 0.95, 0.75, guc))              # güneşin yerinde ay
	karanlik.draw_circle(GUNES + Vector2(-20, -14), 13.0, Color(0.88, 0.82, 0.6, guc))
	karanlik.draw_circle(GUNES + Vector2(24, 18), 18.0, Color(0.88, 0.82, 0.6, guc))
	for i in bocekler.size():                    # yere düşen ışık
		if bocekler[i]["yandi"]:
			for k in 4:
				karanlik.draw_circle(bocekler[i]["p"], 190.0 - k * 42.0, Color(RENKLER[i], 0.07 * guc))


func _bocek_ciz() -> void:
	for i in bocekler.size():
		var b: Dictionary = bocekler[i]
		var p: Vector2 = b["p"]
		var yandi: bool = b["yandi"]
		var r: Color = RENKLER[i] if yandi else Color(0.85, 0.85, 0.7)
		var nabiz := 0.85 + 0.15 * sin(zaman * 2.0 + b["faz"])
		var boy: float = (1.0 + 0.5 * b["parla"]) * nabiz
		if yandi:
			for k in 3:
				on.draw_circle(p, (74.0 - k * 16.0) * boy, Color(r, 0.16 * guc))
		var kanat := sin(zaman * 26.0 + i) * 0.35
		for y in [-1.0, 1.0]:
			on.draw_set_transform(p + Vector2(y * 14.0, -20.0), y * (0.7 + kanat), Vector2(0.55, 1.0))
			on.draw_circle(Vector2(0, -12), 23.0, Color(0.9, 0.97, 1.0, 0.65 * guc))
		on.draw_set_transform(Vector2.ZERO)
		on.draw_circle(p + Vector2(0, -20), 20.0, Color(0.31, 0.11, 0.02, guc))        # baş
		on.draw_circle(p + Vector2(0, 12), 31.0, Color(0.31, 0.11, 0.02, guc))
		on.draw_circle(p + Vector2(0, 12), 25.0, Color(r, guc))                        # ışıyan gövde
		on.draw_circle(p + Vector2(-8, 4), 7.0, Color(1, 1, 1, 0.8 * guc))
		for y in [-1.0, 1.0]:
			on.draw_circle(p + Vector2(y * 7.0, -22), 5.5, Color(1, 1, 1, guc))
			on.draw_circle(p + Vector2(y * 7.0 + 1.0, -21), 2.6, Color(0.1, 0.05, 0.0, guc))


func _yer(event: InputEvent) -> Vector2:
	return to_local(get_canvas_transform().affine_inverse() * event.position)


## Böcekler Pıtır'ın da önünde uçar: dokunuşu ondan önce alır.
func _input(event: InputEvent) -> void:
	if not acik or guc < 0.5 or pitir.dinleme_engeli or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p := _yer(event)
	var en := -1
	for i in bocekler.size():
		if p.distance_to(bocekler[i]["p"]) < DOKUN and (en < 0 or p.distance_to(bocekler[i]["p"]) < p.distance_to(bocekler[en]["p"])):
			en = i
	if en >= 0:
		get_viewport().set_input_as_handled()
		yak(en)


func _unhandled_input(event: InputEvent) -> void:
	if ana.oda != 5 or ana.gecis or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if _yer(event).distance_to(GUNES) < GUNES_YARICAP and pitir.durum != pitir.Durum.UYKU:
		get_viewport().set_input_as_handled()
		if acik:
			bitir()
		else:
			basla()
