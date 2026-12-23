extends Node2D
## Şövale: yatak odasında, halının sağında durur. "Resim yap"ta çizilen son resim burada asılı kalır
## (oyun kapanıp açılsa da). Resme dokununca canlanır: kâğıttan çıkar, gözleri açılır, odada zıplayarak
## dolaşır ve yerine döner. Henüz resim yoksa kâğıt boştur; dokununca "Resim yap" açılır.
## Doğru ya da yanlış yoktur; resim yalnız cihazda saklanır.

const R := preload("res://scriptler/resim.gd")
const TABAN := Vector2(955, 1702)             # oda pikseli: ayakların yere bastığı yer
const KAGIT := Vector2(180, 208)              # tuvalle aynı oran
const KAGIT_ORTA := Vector2(955, 1572)           # sağ okun altı, alt düğmelerin üstü
const TAHTA := Color(0.82, 0.55, 0.3)
const CIZGI := Color(0.31, 0.11, 0.02)
const GEZI_X := [250.0, 820.0]                # canlanan resmin dolaştığı aralık (halının önü)
const GEZI_Y := 1800.0

var ana
var pitir
var resim_dugumu: Sprite2D
var canli: Node2D
var doku: ImageTexture
var goz_yeri := Vector2.ZERO                  # resmin dolu alanının üst ortası (doku pikseli, merkezden)
var geziyor := false


func _ready() -> void:
	z_index = 3
	for x in [-70.0, 70.0]:                   # ön ayaklar
		_cubuk(TABAN + Vector2(x * 1.25, 0), KAGIT_ORTA + Vector2(x * 0.75, -KAGIT.y / 2.0 - 26.0), 16.0)
	_cubuk(KAGIT_ORTA + Vector2(-112, KAGIT.y / 2.0 + 10.0), KAGIT_ORTA + Vector2(112, KAGIT.y / 2.0 + 10.0), 16.0)
	var kagit := Panel.new()
	kagit.position = KAGIT_ORTA - KAGIT / 2.0
	kagit.size = KAGIT
	var st := StyleBoxFlat.new()
	st.bg_color = Color(1, 1, 0.98)
	st.border_color = CIZGI
	st.set_border_width_all(6)
	st.set_corner_radius_all(12)
	kagit.add_theme_stylebox_override("panel", st)
	kagit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kagit)
	resim_dugumu = Sprite2D.new()
	resim_dugumu.position = KAGIT_ORTA
	add_child(resim_dugumu)
	yukle()
	if ana and ana.resim:
		ana.resim.resim_saklandi.connect(_yeni_resim)
	OyunDurumu.sifirlandi.connect(_sifirlandi)


func _cubuk(a: Vector2, b: Vector2, kalinlik: float) -> void:
	for c in [[CIZGI, kalinlik + 10.0], [TAHTA, kalinlik]]:
		var l := Line2D.new()
		l.points = PackedVector2Array([a, b])
		l.width = c[1]
		l.default_color = c[0]
		l.begin_cap_mode = Line2D.LINE_CAP_ROUND
		l.end_cap_mode = Line2D.LINE_CAP_ROUND
		add_child(l)


func resim_var() -> bool:
	return doku != null


## Saklanan resmi okur; yoksa kâğıtta boya ikonu durur ("buraya resim yapılır").
func yukle() -> void:
	doku = null
	if FileAccess.file_exists(R.CIZIM_YOLU):
		var im := Image.load_from_file(R.CIZIM_YOLU)
		if im != null and not im.is_empty() and not im.is_invisible():
			doku = ImageTexture.create_from_image(im)
			var dolu: Rect2i = im.get_used_rect()
			goz_yeri = Vector2(dolu.position.x + dolu.size.x / 2.0, dolu.position.y + dolu.size.y * 0.3) - Vector2(im.get_size()) / 2.0
	if doku:
		resim_dugumu.texture = doku
		resim_dugumu.modulate = Color.WHITE
		resim_dugumu.scale = Vector2.ONE * ((KAGIT.x - 16.0) / doku.get_width())
	else:
		resim_dugumu.texture = load("res://gorseller/ikonlar/boya.png")
		resim_dugumu.modulate = Color(1, 1, 1, 0.45)
		resim_dugumu.scale = Vector2.ONE * (120.0 / resim_dugumu.texture.get_width())


func _yeni_resim() -> void:
	yukle()
	resim_dugumu.scale *= 0.2
	var hedef := Vector2.ONE * ((KAGIT.x - 16.0) / doku.get_width()) if doku else resim_dugumu.scale * 5.0
	resim_dugumu.create_tween().tween_property(resim_dugumu, "scale", hedef, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _sifirlandi() -> void:
	if FileAccess.file_exists(R.CIZIM_YOLU):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(R.CIZIM_YOLU))
	yukle()


func _unhandled_input(event: InputEvent) -> void:
	if ana == null or ana.oda != 0 or ana.gecis or geziyor:
		return
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	var p: Vector2 = get_canvas_transform().affine_inverse() * event.position
	if not Rect2(KAGIT_ORTA - KAGIT / 2.0, KAGIT).grow(24.0).has_point(p):
		return
	get_viewport().set_input_as_handled()
	dokun()


func dokun() -> void:
	if geziyor:
		return
	SesYoneticisi.efekt("pop", 0.1, -4.0)
	if doku == null:
		if ana and ana.resim:
			ana.resim.ac()
		return
	canlan()


## Resim kâğıttan çıkar, gözleri açılır, zıplaya zıplaya halının önünde bir tur atar ve geri döner.
func canlan() -> void:
	if geziyor or doku == null:
		return
	geziyor = true
	OyunDurumu.etkinlik_say("cizim_canlandi")
	if pitir and pitir.durum == pitir.Durum.DINLIYOR:
		pitir.ilgilen()
	canli = Node2D.new()
	canli.position = KAGIT_ORTA
	canli.z_index = 6
	var s := Sprite2D.new()
	s.texture = doku
	canli.add_child(s)
	var gozler := Node2D.new()
	gozler.position = goz_yeri
	gozler.scale = Vector2.ZERO
	gozler.draw.connect(_gozleri_ciz.bind(gozler))
	canli.add_child(gozler)
	var kucuk := resim_dugumu.scale
	canli.scale = kucuk
	add_child(canli)
	resim_dugumu.modulate.a = 0.18              # kâğıtta soluk izi kalır
	var buyuk := Vector2.ONE * 0.7
	var bas := Vector2(GEZI_X[1], GEZI_Y - doku.get_height() * 0.35)
	var tw := canli.create_tween()
	tw.tween_property(canli, "position", bas, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(canli, "scale", buyuk, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(gozler, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(SesYoneticisi.efekt_ya.bind("kikirdama", "pop", 0.1, -6.0))
	tw.tween_method(_gez.bind(bas, GEZI_X[0]), 0.0, 1.0, 2.0)          # sola
	tw.tween_callback(func(): s.flip_h = true)
	tw.tween_method(_gez.bind(Vector2(GEZI_X[0], bas.y), GEZI_X[1]), 0.0, 1.0, 2.0)   # geri
	tw.tween_callback(func(): s.flip_h = false)
	tw.tween_property(gozler, "scale", Vector2.ZERO, 0.15)
	tw.tween_property(canli, "position", KAGIT_ORTA, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(canli, "scale", kucuk, 0.4)
	tw.tween_callback(func():
		canli.queue_free()
		canli = null
		resim_dugumu.modulate.a = 1.0
		geziyor = false
		if pitir:
			pitir.sevin("cizim"))


func _gez(t: float, bas: Vector2, hedef_x: float) -> void:
	if canli == null:
		return
	var zip := absf(sin(t * PI * 4.0))
	canli.position = Vector2(lerpf(bas.x, hedef_x, t), bas.y - zip * 90.0)
	canli.rotation = sin(t * PI * 8.0) * 0.08
	if zip < 0.08 and not canli.has_meta("yerde"):
		canli.set_meta("yerde", true)
		SesYoneticisi.efekt_ya("boing", "pop", 0.2, -12.0)
	elif zip > 0.3:
		canli.remove_meta("yerde")


func _gozleri_ciz(g: Node2D) -> void:
	for x in [-34.0, 34.0]:
		g.draw_circle(Vector2(x, 0), 27.0, CIZGI)
		g.draw_circle(Vector2(x, 0), 22.0, Color.WHITE)
		g.draw_circle(Vector2(x + 4.0, 3.0), 11.0, Color(0.12, 0.08, 0.06))
		g.draw_circle(Vector2(x + 8.0, -2.0), 4.0, Color.WHITE)
