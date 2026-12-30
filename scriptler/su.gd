extends Node2D
## Odalardaki suyu canlandırır: orman deresi ve şelalesi, plajın ve yolun denizi (su.gdshader).
## Maskeler araclar/su_maske_uret.py ile oda resimlerinden üretilir; alanlar oradaki ALAN ile aynıdır.
## Şelalenin dibinde ayrıca sıçrayan damlalar vardır. Denize ya da dereye dokununca halka yayılır.

const SULAR := {5: ["orman", Rect2(640, 630, 440, 370)], 6: ["plaj", Rect2(0, 650, 1080, 330)], 7: ["yol", Rect2(0, 560, 1080, 240)]}
const SAHNE := Vector2(1080, 1920)
const SELALE_DIBI := Vector2(845, 785)

var ana
var yuzeyler := {}                      # oda sırası: Sprite2D
var damlalar: CPUParticles2D
var _maskeler := {}                    # oda sırası: Image


func _ready() -> void:
	for i in SULAR:
		var yol := "res://gorseller/su/%s.png" % SULAR[i][0]
		if i >= ana.arka_planlar.size() or not ResourceLoader.exists(yol):
			continue
		var arka: Sprite2D = ana.arka_planlar[i]
		var alan: Rect2 = SULAR[i][1]
		var s := Sprite2D.new()
		s.texture = load(yol)
		s.centered = false
		s.scale = alan.size / s.texture.get_size()
		s.position = alan.position - (SAHNE / 2.0 if arka.centered else Vector2.ZERO)
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://scriptler/su.gdshader")
		mat.set_shader_parameter("oda", arka.texture)
		mat.set_shader_parameter("alan", Vector4(alan.position.x, alan.position.y, alan.size.x, alan.size.y))
		s.material = mat
		arka.add_child(s)
		arka.move_child(s, 0)
		yuzeyler[i] = s
	if yuzeyler.has(5):
		damlalar = CPUParticles2D.new()
		damlalar.texture = load("res://gorseller/efektler/kopuk.png")
		damlalar.amount = 14
		damlalar.lifetime = 0.8
		damlalar.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		damlalar.emission_rect_extents = Vector2(48, 6)
		damlalar.direction = Vector2.UP
		damlalar.spread = 50.0
		damlalar.initial_velocity_min = 60.0
		damlalar.initial_velocity_max = 130.0
		damlalar.gravity = Vector2(0, 260)
		var o: float = 22.0 / damlalar.texture.get_width()
		damlalar.scale_amount_min = o * 0.5
		damlalar.scale_amount_max = o * 1.3
		damlalar.position = SELALE_DIBI - (SAHNE / 2.0 if ana.arka_planlar[5].centered else Vector2.ZERO)
		ana.arka_planlar[5].add_child(damlalar)
		ana.arka_planlar[5].move_child(damlalar, 1)


func _process(_delta: float) -> void:
	for i in yuzeyler:                     # görünmeyen odada gölgelendirici çalışmasın
		yuzeyler[i].visible = absi(i - ana.oda) <= 1
	if damlalar:
		damlalar.emitting = absi(5 - ana.oda) <= 1


## Suya dokunuş oyunların dokunuşlarını kesmez; yalnız görüntü ekler.
func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
			or not yuzeyler.has(ana.oda) or ana.gecis or ana._oyun_acik() or ana.menu_acik:
		return
	var p: Vector2 = get_canvas_transform().affine_inverse() * event.position - Vector2(SAHNE.x * ana.oda, 0)
	if suda_mi(ana.oda, p):
		halka(ana.oda, p)


## p (oda pikseli) suyun üstünde mi: maskeden okunur.
func suda_mi(oda: int, p: Vector2) -> bool:
	var alan: Rect2 = SULAR[oda][1]
	if not alan.has_point(p):
		return false
	var m: Image = _maske(oda)
	var ip := Vector2i(((p - alan.position) / alan.size * Vector2(m.get_size())).clamp(Vector2.ZERO, Vector2(m.get_size()) - Vector2.ONE))
	return m.get_pixelv(ip).r > 0.3


func _maske(oda: int) -> Image:
	if not _maskeler.has(oda):
		var im: Image = yuzeyler[oda].texture.get_image()
		if im.is_compressed():
			im.decompress()
		_maskeler[oda] = im
	return _maskeler[oda]


func halka(oda: int, p: Vector2) -> void:
	SesYoneticisi.efekt("su", 0.25, -8.0)
	for i in 3:
		var l := Line2D.new()
		l.width = 7.0
		l.closed = true
		l.default_color = Color(1, 1, 1, 0.75)
		for a in 28:
			l.add_point(Vector2(cos(TAU * a / 28.0), sin(TAU * a / 28.0) * 0.38) * 20.0)
		l.position = p + Vector2(SAHNE.x * oda, 0)
		l.z_index = 1
		l.scale = Vector2.ZERO
		add_child(l)
		var tw := l.create_tween()
		tw.tween_interval(0.14 * i)
		tw.tween_property(l, "scale", Vector2.ONE * 5.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(l, "width", 1.0, 0.9)
		tw.parallel().tween_property(l, "modulate:a", 0.0, 0.9)
		tw.tween_callback(l.queue_free)
