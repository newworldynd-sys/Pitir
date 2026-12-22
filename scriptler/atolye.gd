extends Node2D
## Atölye: şekil tahtası ve boya kavanozları.
## Tepsideki şekil (daire, kare, üçgen, yıldız, kalp) tahtadaki kendi boşluğuna sürüklenir; oturunca adı söylenir.
## Yanlış boşluk ceza değildir: boşluk sallanır, şekil tepsiye döner. Beşi de yerleşince Pıtır sevinir ve
## tahta yeni bir sırayla boşalır. Raftaki kavanoza dokununca rengi söylenir.
## Araç arayüzü: arac_tut / arac_dokun / arac_birak (ana.gd çağırır).

const ARACLAR := {
	"daire": "res://gorseller/atolye/daire.png", "kare": "res://gorseller/atolye/kare.png",
	"ucgen": "res://gorseller/atolye/ucgen.png", "yildiz": "res://gorseller/atolye/yildiz.png",
	"kalp": "res://gorseller/atolye/kalp.png",
}
const TAHTA := Rect2(70, 585, 940, 300)
const BOSLUK_OLCEK := 0.66
const YAKIN := 135.0
## Raftaki kavanozlar (oda pikseli) ve renkleri, soldan sağa
const KAVANOZLAR := [
	[Vector2(133, 487), "pembe", Color(1.0, 0.56, 0.76)], [Vector2(199, 487), "sari", Color(1.0, 0.84, 0.2)],
	[Vector2(268, 487), "yesil", Color(0.36, 0.76, 0.36)], [Vector2(338, 487), "mavi", Color(0.25, 0.56, 0.96)],
	[Vector2(407, 487), "mor", Color(0.62, 0.4, 0.86)],
]

var ana
var pitir
var acik := false
var bosluklar := []          # {"ad", "golge": Sprite2D, "dolu": Sprite2D, "var": bool}
var sira := 0


func _ready() -> void:
	var tahta := Panel.new()
	tahta.position = TAHTA.position
	tahta.size = TAHTA.size
	tahta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.93, 0.74, 0.5)
	st.border_color = Color(0.31, 0.11, 0.02)
	st.set_border_width_all(8)
	st.set_corner_radius_all(40)
	st.shadow_color = Color(0, 0, 0, 0.16)
	st.shadow_size = 8
	tahta.add_theme_stylebox_override("panel", st)
	add_child(tahta)
	for i in ARACLAR.size():
		var golge := Sprite2D.new()
		golge.modulate = Color(0.22, 0.1, 0.03, 0.3)
		golge.scale = Vector2.ONE * BOSLUK_OLCEK
		add_child(golge)
		var dolu := Sprite2D.new()
		dolu.scale = Vector2.ONE * BOSLUK_OLCEK
		add_child(dolu)
		var yer := TAHTA.position + Vector2(TAHTA.size.x / ARACLAR.size() * (i + 0.5), TAHTA.size.y / 2.0)
		golge.position = yer
		dolu.position = yer
		bosluklar.append({"ad": "", "golge": golge, "dolu": dolu, "var": false})
	_diz()


func girildi() -> void:
	acik = true


func cikildi() -> void:
	acik = false


## Tahtayı boşaltır ve şekilleri yeni bir sırayla dizer.
func _diz() -> void:
	var adlar: Array = ARACLAR.keys()
	adlar.shuffle()
	for i in bosluklar.size():
		var b: Dictionary = bosluklar[i]
		b["ad"] = adlar[i]
		b["var"] = false
		b["golge"].texture = load(ARACLAR[adlar[i]])
		b["dolu"].texture = load(ARACLAR[adlar[i]])
		b["dolu"].visible = false


func _yakin_bosluk(yerel: Vector2) -> int:
	var en := -1
	var en_uzak := YAKIN
	for i in bosluklar.size():
		var u: float = yerel.distance_to(bosluklar[i]["golge"].position)
		if u < en_uzak:
			en_uzak = u
			en = i
	return en


func arac_tut(_ad: String, _dunya: Vector2, _delta: float, _mesafe: float) -> void:
	pass


## Tepsideki şekle kısa dokunuş: adı söylenir.
func arac_dokun(ad: String) -> void:
	Kelimeler.hemen(ad)
	pitir.ilgilen()


func arac_birak(ad: String, dunya: Vector2) -> bool:
	var i := _yakin_bosluk(to_local(dunya))
	if i < 0:
		return false
	var b: Dictionary = bosluklar[i]
	if b["ad"] != ad or b["var"]:
		SesYoneticisi.efekt("boing", 0.1, -6.0)
		var g: Sprite2D = b["golge"] if not b["var"] else b["dolu"]
		var x := g.position.x
		var tw := g.create_tween()
		for n in 3:
			tw.tween_property(g, "position:x", x + 14.0, 0.05)
			tw.tween_property(g, "position:x", x - 14.0, 0.05)
		tw.tween_property(g, "position:x", x, 0.05)
		return false
	b["var"] = true
	var d: Sprite2D = b["dolu"]
	d.visible = true
	d.scale = Vector2.ONE * BOSLUK_OLCEK * 1.35
	d.create_tween().tween_property(d, "scale", Vector2.ONE * BOSLUK_OLCEK, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("ding", 0.08, -3.0)
	Kelimeler.hemen(ad)
	if bosluklar.all(func(k): return k["var"]):
		_bitti()
	else:
		pitir.ilgilen()
	return true


func _bitti() -> void:
	sira += 1
	var benim := sira
	OyunDurumu.etkinlik_say("sekil")
	await get_tree().create_timer(1.6).timeout        # son şeklin adı söylensin
	if benim != sira:
		return
	pitir.sevin("sekil")
	get_tree().call_group("canlilik", "konfeti")
	for b in bosluklar:
		var d: Sprite2D = b["dolu"]
		var tw := d.create_tween()
		tw.tween_property(d, "position:y", d.position.y - 60.0, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(d, "position:y", d.position.y, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(2.2).timeout
	if benim == sira:
		_diz()


## Raftaki boya kavanozu: rengi söylenir, bir damla sıçrar.
func _unhandled_input(event: InputEvent) -> void:
	if not acik or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p := to_local(get_canvas_transform().affine_inverse() * event.position)
	for k in KAVANOZLAR:
		if p.distance_to(k[0]) < 48.0:
			get_viewport().set_input_as_handled()
			SesYoneticisi.efekt("pop", 0.2, -4.0)
			Kelimeler.soyle(k[1], 0.1)
			for n in 3:
				var s := Sprite2D.new()
				s.texture = load("res://gorseller/efektler/damla.png")
				s.modulate = k[2]
				s.scale = Vector2.ONE * 0.45
				s.position = k[0] + Vector2(0, -30)
				add_child(s)
				var hedef: Vector2 = k[0] + Vector2(randf_range(-70, 70), randf_range(-150, -80))
				var tw := s.create_tween()
				tw.tween_property(s, "position", hedef, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				tw.tween_property(s, "position:y", hedef.y + 190.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
				tw.parallel().tween_property(s, "modulate:a", 0.0, 0.45)
				tw.tween_callback(s.queue_free)
			return
