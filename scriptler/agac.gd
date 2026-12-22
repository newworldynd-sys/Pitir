extends Node2D
## Ormandaki elma ağacı: gün gün büyür. Oyun her yeni takvim gününde açıldığında bir aşama ilerler
## (filiz, fidan, genç ağaç, çiçekli ağaç, elmalı ağaç); beş günde tamamlanır ve hiç solmaz, küçülmez.
## Büyümüş ağaç her gün beş elma verir: dokundukça elmalar tek tek düşer ve sayılır (bir, iki... beş).
## Elmalar bitince ağaç çiçekli haline döner; ertesi gün yine elmalıdır. Oyun açılmayan günlerde bir şey kaybolmaz.

const TABAN := Vector2(890, 1890)          # oda pikseli: gövdenin dibi
const BOY := 400.0                         # 512 piksellik görselin odadaki boyu
const SON := 5
const GUNLUK_ELMA := 5
## Aşamanın görselde kapladığı alan (512'lik karede, sol üst köşeden): dokunma alanı buna göre
const ALAN := [Rect2(43, 248, 380, 264), Rect2(136, 153, 255, 359), Rect2(49, 68, 428, 444), Rect2(7, 0, 495, 512), Rect2(7, 0, 495, 512)]
const ELMA_YERI := [Vector2(-95, -330), Vector2(60, -345), Vector2(-10, -270), Vector2(-125, -235), Vector2(105, -245)]

var ana
var pitir
var govde: Sprite2D
var asama := 1
var elma := 0                 # bugün dalda kalan elma
var dusen := 0                # bu ziyarette düşen (sayma)
var buyudu := false           # son açılışta bir aşama ilerledi; odaya girilince gösterilir
var yerdekiler: Array[Sprite2D] = []


func _ready() -> void:
	govde = Sprite2D.new()
	govde.position = TABAN
	govde.offset = Vector2(0, -256)
	govde.scale = Vector2.ONE * (BOY / 512.0)
	add_child(govde)
	gunu_isle()


## Kayıttaki günü bugünle karşılaştırır; yeni günse ağaç bir aşama büyür ve elmalar yenilenir.
func gunu_isle(bugun: String = "") -> void:
	if bugun == "":
		bugun = Time.get_date_string_from_system()
	var k: Dictionary = OyunDurumu.veri.get("agac", {})
	if k.is_empty():
		k = {"asama": 1, "gun": bugun, "elma": 0}
	elif str(k.get("gun", "")) != bugun:
		if int(k["asama"]) < SON:
			k["asama"] = int(k["asama"]) + 1
			buyudu = true
		k["gun"] = bugun
		k["elma"] = GUNLUK_ELMA if int(k["asama"]) >= SON else 0
	asama = clampi(int(k.get("asama", 1)), 1, SON)
	elma = int(k.get("elma", 0))
	OyunDurumu.veri["agac"] = k
	OyunDurumu.kaydet()
	_ciz()


func _ciz() -> void:
	var n := asama
	if asama >= SON and elma <= 0:
		n = SON - 1                        # elması toplanmış ağaç çiçeklidir
	govde.texture = load("res://gorseller/agac/agac_%d.png" % n)


func girildi() -> void:
	gunu_isle()
	dusen = 0
	if not buyudu:
		return
	buyudu = false
	var olcek := govde.scale.x
	govde.scale = Vector2(olcek * 0.6, olcek * 0.6)
	var tw := govde.create_tween()
	tw.tween_interval(0.9)
	tw.tween_callback(func():
		SesYoneticisi.efekt("yildiz", 0.0, -4.0)
		Kelimeler.soyle("agac"))
	tw.tween_property(govde, "scale", Vector2(olcek, olcek), 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func cikildi() -> void:
	for e in yerdekiler:
		e.queue_free()
	yerdekiler.clear()


func _unhandled_input(event: InputEvent) -> void:
	if ana == null or ana.gecis or ana.odalar[ana.oda] != get_parent():
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p: Vector2 = get_parent().to_local(get_canvas_transform().affine_inverse() * event.position)
	var o := BOY / 512.0
	var a: Rect2 = ALAN[asama - 1]
	var alan := Rect2(TABAN + Vector2(a.position.x - 256.0, a.position.y - 512.0) * o, a.size * o)
	if not alan.has_point(p):
		return
	get_viewport().set_input_as_handled()
	dokun()


func dokun() -> void:
	var tw := govde.create_tween()
	for r in [0.05, -0.05, 0.03, 0.0]:
		tw.tween_property(govde, "rotation", r, 0.07)
	SesYoneticisi.efekt_ya("yaprak", "pop", 0.1, -4.0)
	if asama >= SON and elma > 0:
		_elma_dusur()
	else:
		Kelimeler.soyle("agac")


func _elma_dusur() -> void:
	var o := BOY / 512.0
	var yer: Vector2 = TABAN + ELMA_YERI[(GUNLUK_ELMA - elma) % ELMA_YERI.size()] * o / 0.78
	elma -= 1
	dusen += 1
	var k: Dictionary = OyunDurumu.veri.get("agac", {})
	k["elma"] = elma
	OyunDurumu.veri["agac"] = k
	OyunDurumu.kaydet()
	var e := Sprite2D.new()
	e.texture = load("res://gorseller/ikonlar/elma.png")
	e.scale = Vector2.ONE * (86.0 / e.texture.get_width())
	e.position = yer
	e.z_index = 1
	add_child(e)
	yerdekiler.append(e)
	var hedef := Vector2(TABAN.x - 250.0 + dusen * 62.0, TABAN.y - 30.0)
	var n := dusen
	var tw := e.create_tween()
	tw.tween_property(e, "position:y", hedef.y, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(e, "position:x", hedef.x, 0.45)
	tw.parallel().tween_property(e, "rotation", randf_range(-1.5, 1.5), 0.45)
	tw.tween_callback(func():
		SesYoneticisi.efekt_ya("meyve_dus", "pop", 0.1, -3.0)
		Kelimeler.say(n))
	tw.tween_property(e, "position:y", hedef.y - 34.0, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(e, "position:y", hedef.y, 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	if elma <= 0:
		tw.tween_interval(1.3)
		tw.tween_callback(func():
			_ciz()
			OyunDurumu.etkinlik_say("elma_hasadi")
			if pitir:
				pitir.sevin("elma"))
