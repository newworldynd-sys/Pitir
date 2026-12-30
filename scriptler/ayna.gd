extends Node2D
## Banyo aynası: dokununca Pıtır aynada görünür ve komik yüzler yapar; her dokunuşta sıradaki yüz gelir.
## Duygu yüzlerinde adı söylenir (kızgın, şaşkın, mutlu, uykulu), öbürleri yalnız güldürür. Bir süre dokunulmazsa ayna boşalır.
## Konumlar banyo pikselidir.

const CAM := Rect2(110, 476, 234, 248)     # musluğun üstünde kalan cam; üstü kemerli
const YUZLER := [["brokoli_yuz", ""], ["sasirma", "saskin"], ["burun_kapatma", ""], ["kizgin", "kizgin"], ["gidiklanma", ""],
	["uykulu", "uykulu"], ["sevinc", "mutlu"], ["hapsirma", ""]]
const KALMA_SN := 5.0

var pitir
var cam: Polygon2D
var yuz: Sprite2D
var no := -1
var kalan := 0.0


func _ready() -> void:
	cam = Polygon2D.new()
	var n := PackedVector2Array()
	var r := CAM.size.x / 2.0
	for i in 25:                               # kemer
		n.append(CAM.position + Vector2(r, r) + Vector2.from_angle(PI + PI * i / 24.0) * r)
	n.append(CAM.end)
	n.append(Vector2(CAM.position.x, CAM.end.y))
	cam.polygon = n
	cam.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	add_child(cam)
	yuz = Sprite2D.new()
	yuz.flip_h = true
	yuz.position = Vector2(CAM.get_center().x, CAM.position.y + 206.0)
	yuz.scale = Vector2.ZERO
	cam.add_child(yuz)


func dokun(p: Vector2) -> bool:
	if not CAM.has_point(p):
		return false
	no = (no + 1) % YUZLER.size()
	kalan = KALMA_SN
	var kare: Texture2D = pitir.kare(YUZLER[no][0], pitir.normal_tex)
	yuz.texture = kare
	yuz.scale = Vector2(0.3, 0.42)
	var tw := yuz.create_tween()
	tw.tween_property(yuz, "scale", Vector2.ONE * 0.36, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	for a in [0.12, -0.12, 0.0]:
		tw.tween_property(yuz, "rotation", a, 0.16).set_trans(Tween.TRANS_SINE)
	pitir.etkinlik_pozu(kare, 1.8)
	SesYoneticisi.efekt("boing", 0.25, -7.0)
	if YUZLER[no][1] != "":
		Kelimeler.soyle(YUZLER[no][1], 0.4)
	elif not SesYoneticisi.pitir_sesi("ihh"):
		SesYoneticisi.efekt("kikirdama", 0.1)
	if no == YUZLER.size() - 1:
		OyunDurumu.etkinlik_say("ayna")
	return true


func kapat() -> void:
	kalan = 0.0
	yuz.create_tween().tween_property(yuz, "scale", Vector2.ZERO, 0.25)


func _process(delta: float) -> void:
	if kalan > 0.0:
		kalan -= delta
		if kalan <= 0.0:
			kapat()
