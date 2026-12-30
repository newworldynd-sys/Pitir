extends Node2D
## Bahçe fıskiyesi: dokununca renkli sular fışkırır ve arkasında gökkuşağı belirir. Pıtır sevinip zıplar.
## Su akarken yeniden dokununca süre uzar ve su yükselir. Kendiliğinden kapanır. Konumlar bahçe pikselidir.

const YER := Vector2(545, 912)             # tabanı
const BOY := 120.0
const SURE := 7.0
const RENKLER := [Color(0.96, 0.3, 0.32), Color(1.0, 0.6, 0.2), Color(1.0, 0.86, 0.26), Color(0.42, 0.82, 0.42),
	Color(0.3, 0.68, 0.98), Color(0.42, 0.45, 0.92), Color(0.75, 0.48, 0.95)]
const YARICAP := 430.0

var ana
var pitir
var bas: Sprite2D
var kalan := 0.0
var guc := 0.0
var yukseklik := 1.0
var gokkusagi := 0.0
var zaman := 0.0
var ses := 0.0


func _ready() -> void:
	bas = Sprite2D.new()
	bas.texture = load("res://gorseller/bahce/fiskiye.png")
	bas.offset = Vector2(0, -90)
	bas.position = YER
	bas.scale = Vector2.ONE * BOY / 220.0
	add_child(bas)


func dokun() -> void:
	yukseklik = 1.0 if kalan <= 0.0 else minf(1.45, yukseklik + 0.15)
	if kalan <= 0.0:
		OyunDurumu.etkinlik_say("fiskiye")
		if pitir.durum == pitir.Durum.DINLIYOR or pitir.durum == pitir.Durum.TEPKI:
			pitir.sevin("fiskiye")
	else:
		pitir.ilgilen()
	kalan = SURE
	SesYoneticisi.efekt("boing", 0.15, -8.0)
	Kelimeler.soyle("su", 0.8)
	var tw := bas.create_tween()
	var o := BOY / 220.0
	tw.tween_property(bas, "scale", Vector2(o * 1.2, o * 0.75), 0.09)
	tw.tween_property(bas, "scale", Vector2.ONE * o, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	if kalan <= 0.0 and guc <= 0.0 and gokkusagi <= 0.0:
		return
	zaman += delta
	if ana.oda != 3 or ana.gecis or ana._oyun_acik():
		kalan = 0.0
	kalan = maxf(0.0, kalan - delta)
	guc = move_toward(guc, 1.0 if kalan > 0.0 else 0.0, delta * 1.5)
	gokkusagi = move_toward(gokkusagi, 1.0 if kalan > 0.0 else 0.0, delta * (0.8 if kalan > 0.0 else 0.5))
	ses -= delta
	if kalan > 0.6 and ses <= 0.0:
		ses = 0.9
		SesYoneticisi.efekt("dus", 0.05, -12.0)
	bas.rotation = 0.06 * sin(zaman * 14.0) * guc
	queue_redraw()


func _draw() -> void:
	var agiz := YER + Vector2(0, -BOY * 0.9)
	if gokkusagi > 0.0:                        # soldan sağa açılan yay
		for i in RENKLER.size():
			draw_arc(YER, YARICAP - i * 25.0, PI, PI + PI * gokkusagi, 64, Color(RENKLER[i], 0.62 * gokkusagi), 26.0, true)
	if guc <= 0.0:
		return
	for i in RENKLER.size():                   # yedi fışkırma: her biri kendi renginde damla dizisi
		var vx := (i - 3) * 88.0 + sin(zaman * 1.4 + i) * 16.0
		var vy := (-760.0 + absf(i - 3) * 45.0) * sqrt(yukseklik)
		for k in 15:
			var t := fmod(k / 15.0 + zaman * 0.85, 1.0) * 1.3
			if t > 1.3 * guc and kalan <= 0.0:
				continue
			var p := agiz + Vector2(vx * t, vy * t + 610.0 * t * t)
			var r := 10.0 * (1.0 - t * 0.35) * guc
			draw_circle(p, r, RENKLER[i])
			draw_circle(p - Vector2(r, r) * 0.3, r * 0.35, Color(1, 1, 1, 0.8))


func _unhandled_input(event: InputEvent) -> void:
	if ana.oda != 3 or ana.gecis or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p := to_local(get_canvas_transform().affine_inverse() * event.position)
	if p.distance_to(YER + Vector2(0, -BOY * 0.5)) < 85.0:
		get_viewport().set_input_as_handled()
		dokun()
