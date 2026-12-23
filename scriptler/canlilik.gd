extends Node2D
## Görsel canlılık: oyunun kuralına dokunmayan süsler tek yerde.
## - Odaların havası: ışıkta süzülen tozlar, banyoda yükselen köpükler, bahçede polen, ormanda ateş böcekleri.
##   Bahçenin havası mevsime göre değişir (cihazın takvimi): kışın kar, sonbaharda yaprak, ilkbahar ve yazın polen.
## - Dokunma parıltısı: parmağın değdiği yerden küçük yıldızlar saçılır, sürüklerken iz bırakır.
## - Konfeti: bir oyun bitince (Bul bakalım, Eşini bul, atölye) yukarıdan renkli kâğıtlar yağar.
## - Davet: oyun düğmeleri arada bir hafifçe sallanır.
## Hepsi CPUParticles2D'dir (GL Compatibility'de çalışır); sayılar telefona göre küçük tutuldu.

const SAHNE := Vector2(1080, 1920)
const RENKLER := [Color(1.0, 0.84, 0.2), Color(1.0, 0.56, 0.76), Color(0.25, 0.56, 0.96), Color(0.36, 0.76, 0.36),
	Color(0.93, 0.24, 0.22), Color(0.62, 0.4, 0.86), Color(1.0, 0.58, 0.14)]
## Oda sırası ana.gd'deki ODA_RESMI ile aynıdır.
const HAVA := ["toz", "toz", "kopuk", "polen", "toz", "ates_bocegi", "polen", "polen"]
const BAHCE := 3
const MEVSIM_HAVASI := {"kis": "kar", "ilkbahar": "polen", "yaz": "polen", "sonbahar": "yaprak"}
const IZ_ARALIGI := 70.0
const DAVET_SN := 11.0

var ana
var havalar: Array[CPUParticles2D] = []
var katman: CanvasLayer
var benek: Texture2D
var kagit: Texture2D
var son_iz := Vector2.ZERO
var basili := false
var davet := 0.0
var davet_sira := 0
var rakam_sayisi := 0             # sınama için: gösterilen rakamlar


func _ready() -> void:
	add_to_group("canlilik")
	z_index = 6
	benek = _benek()
	var im := Image.create(20, 12, false, Image.FORMAT_RGBA8)
	im.fill(Color.WHITE)
	kagit = ImageTexture.create_from_image(im)
	katman = CanvasLayer.new()
	katman.layer = 30
	add_child(katman)
	for i in HAVA.size():
		var p := _hava(MEVSIM_HAVASI[mevsim()] if i == BAHCE else HAVA[i])
		p.position = Vector2(SAHNE.x * i, 0) + p.position
		add_child(p)
		havalar.append(p)
	Kelimeler.sayildi.connect(_rakam)
	_oklari_canlandir.call_deferred()


func _process(delta: float) -> void:
	if ana == null:
		return
	for i in havalar.size():                    # yalnız görünen oda ve komşuları çalışsın
		var gor: bool = absi(i - ana.oda) <= 1
		if havalar[i].visible != gor:
			havalar[i].visible = gor
			havalar[i].emitting = gor
	davet += delta
	if davet >= DAVET_SN:
		davet = 0.0
		var b: Button = ana.oyunlar[davet_sira % ana.oyunlar.size()].dugme if ana.menu_acik else ana.menu_dugme
		davet_sira += 1
		if b.visible:
			b.pivot_offset = b.size / 2.0
			var tw := b.create_tween()
			for a in [-0.16, 0.14, -0.1, 0.06, 0.0]:
				tw.tween_property(b, "rotation", a, 0.11).set_trans(Tween.TRANS_SINE)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		basili = event.pressed
		if event.pressed:
			son_iz = event.position
			_sacil(event.position, 6, 340.0, 0.32)
	elif event is InputEventMouseMotion and basili and not (ana and ana.resim.acik_mi()) and event.position.distance_to(son_iz) > IZ_ARALIGI:
		son_iz = event.position
		_sacil(event.position, 2, 120.0, 0.2)


## Sayarken söylenen sayının rakamı son dokunulan yerin üstünde belirir, yükselip solar.
func _rakam(n: int) -> Label:
	var e := Label.new()
	e.text = str(n)
	e.add_theme_font_size_override("font_size", 210)
	if ResourceLoader.exists("res://yazitipi/harf.ttf"):
		var f := FontVariation.new()
		f.base_font = load("res://yazitipi/harf.ttf")
		f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 700}
		e.add_theme_font_override("font", f)
	e.add_theme_color_override("font_color", RENKLER[n % RENKLER.size()])
	e.add_theme_color_override("font_outline_color", Color(0.31, 0.11, 0.02))
	e.add_theme_constant_override("outline_size", 22)
	e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	e.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	e.size = Vector2(360, 280)
	e.pivot_offset = e.size / 2.0
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g: Vector2 = get_viewport().get_visible_rect().size
	var yer := Vector2(clampf(son_iz.x, 190.0, maxf(190.0, g.x - 190.0)), maxf(son_iz.y - 230.0, 190.0))
	e.position = yer - e.size / 2.0
	e.scale = Vector2.ONE * 0.3
	katman.add_child(e)
	rakam_sayisi += 1
	var tw := e.create_tween()
	tw.tween_property(e, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.55)
	tw.tween_property(e, "position:y", e.position.y - 120.0, 0.5).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(e, "modulate:a", 0.0, 0.5)
	tw.tween_callback(e.queue_free)
	return e


## Oda okları hafifçe nefes alır: "buradan başka yere gidilir".
func _oklari_canlandir() -> void:
	if ana == null:
		return
	for ok in [ana.sag_ok, ana.sol_ok]:
		ok.pivot_offset = ok.size / 2.0
		var tw: Tween = ok.create_tween().set_loops()
		tw.tween_property(ok, "scale", Vector2(1.1, 1.1), 0.7).set_trans(Tween.TRANS_SINE)
		tw.tween_property(ok, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE)


## Telefon eğilince (egim.gd) görünen odanın havası o yana sürüklenir.
func havayi_it(oda: int, itme: float) -> void:
	if oda >= 0 and oda < havalar.size():
		havalar[oda].gravity.x = itme


## Ekran koordinatında küçük yıldız patlaması.
func _sacil(yer: Vector2, adet: int, hiz: float, boyut: float) -> void:
	var p := CPUParticles2D.new()
	p.texture = load("res://gorseller/efektler/yildiz.png")
	p.position = yer
	p.amount = adet
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 0.55
	p.spread = 180.0
	p.initial_velocity_min = hiz * 0.45
	p.initial_velocity_max = hiz
	p.gravity = Vector2(0, 620)
	p.angle_min = -40.0
	p.angle_max = 40.0
	p.angular_velocity_min = -220.0
	p.angular_velocity_max = 220.0
	p.scale_amount_min = boyut * 0.6
	p.scale_amount_max = boyut
	p.color_ramp = _solma(1.0, 0.55)
	p.color_initial_ramp = _renk_secimi([Color.WHITE, Color(1.0, 0.95, 0.6), Color(1.0, 0.75, 0.85), Color(0.75, 0.9, 1.0)])
	katman.add_child(p)
	p.emitting = true
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)


## Kutlama: ekranın üstünden renkli kâğıtlar yağar.
func konfeti() -> void:
	var g: Vector2 = get_viewport().get_visible_rect().size
	var p := CPUParticles2D.new()
	p.texture = kagit
	p.position = Vector2(g.x / 2.0, -40.0)
	p.amount = 70
	p.one_shot = true
	p.explosiveness = 0.75
	p.lifetime = 3.2
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(g.x / 2.0, 20.0)
	p.direction = Vector2(0, 1)
	p.spread = 35.0
	p.initial_velocity_min = 180.0
	p.initial_velocity_max = 620.0
	p.gravity = Vector2(0, 420)
	p.angle_min = 0.0
	p.angle_max = 360.0
	p.angular_velocity_min = -360.0
	p.angular_velocity_max = 360.0
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.7
	p.color_initial_ramp = _renk_secimi(RENKLER)
	p.color_ramp = _solma(1.0, 0.85)
	katman.add_child(p)
	p.emitting = true
	get_tree().create_timer(4.5).timeout.connect(p.queue_free)


## Kuzey yarımküre mevsimi; ay verilmezse cihazın takvimi.
static func mevsim(ay: int = 0) -> String:
	if ay <= 0:
		ay = int(Time.get_date_dict_from_system()["month"])
	if ay == 12 or ay <= 2:
		return "kis"
	if ay <= 5:
		return "ilkbahar"
	if ay <= 8:
		return "yaz"
	return "sonbahar"


func _hava(tur: String) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = benek
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.position = Vector2(540, 760)
	p.emission_rect_extents = Vector2(500, 620)
	p.gravity = Vector2.ZERO
	p.direction = Vector2(0.3, -1)
	p.spread = 40.0
	match tur:
		"toz":                       # lamba ve pencere ışığında süzülen tozlar
			p.amount = 12
			p.lifetime = 9.0
			p.initial_velocity_min = 8.0
			p.initial_velocity_max = 22.0
			p.scale_amount_min = 0.16
			p.scale_amount_max = 0.36
			p.color = Color(1.0, 0.97, 0.82)
			p.color_ramp = _nabiz(0.7)
		"polen":
			p.amount = 14
			p.lifetime = 10.0
			p.direction = Vector2(1, -0.25)
			p.spread = 30.0
			p.initial_velocity_min = 14.0
			p.initial_velocity_max = 40.0
			p.scale_amount_min = 0.1
			p.scale_amount_max = 0.22
			p.color = Color(1.0, 1.0, 0.85)
			p.color_ramp = _nabiz(0.7)
		"kar":                       # yukarıdan yavaşça süzülen kar taneleri
			p.amount = 34
			p.lifetime = 12.0
			p.position = Vector2(540, -30)
			p.emission_rect_extents = Vector2(560, 10)
			p.direction = Vector2(0.15, 1)
			p.spread = 14.0
			p.initial_velocity_min = 80.0
			p.initial_velocity_max = 150.0
			p.scale_amount_min = 0.22
			p.scale_amount_max = 0.5
			p.color = Color(1, 1, 1, 0.95)
			p.color_ramp = _solma(1.0, 0.8)
		"yaprak":                    # sonbahar: dönerek düşen sarı-turuncu yapraklar
			p.texture = load("res://gorseller/efektler/yaprak.png")
			p.amount = 7
			p.lifetime = 11.0
			p.position = Vector2(540, -40)
			p.emission_rect_extents = Vector2(540, 10)
			p.direction = Vector2(0.3, 1)
			p.spread = 20.0
			p.initial_velocity_min = 90.0
			p.initial_velocity_max = 150.0
			p.angle_min = 0.0
			p.angle_max = 360.0
			p.angular_velocity_min = -90.0
			p.angular_velocity_max = 90.0
			p.scale_amount_min = 0.14
			p.scale_amount_max = 0.24
			p.color_initial_ramp = _renk_secimi([Color(1.0, 0.72, 0.2), Color(0.95, 0.5, 0.15), Color(0.9, 0.8, 0.3)])
			p.color_ramp = _solma(1.0, 0.8)
		"kopuk":                     # küvetten yükselen köpükler
			p.texture = load("res://gorseller/efektler/kopuk.png")
			p.amount = 6
			p.lifetime = 11.0
			p.position = Vector2(540, 1500)
			p.emission_rect_extents = Vector2(460, 120)
			p.direction = Vector2(0, -1)
			p.spread = 12.0
			p.initial_velocity_min = 55.0
			p.initial_velocity_max = 110.0
			p.scale_amount_min = 0.18
			p.scale_amount_max = 0.42
			p.color_ramp = _nabiz(0.6)
		"ates_bocegi":
			p.amount = 11
			p.lifetime = 6.0
			p.spread = 180.0
			p.initial_velocity_min = 10.0
			p.initial_velocity_max = 34.0
			p.scale_amount_min = 0.45
			p.scale_amount_max = 0.8
			p.color = Color(1.0, 1.0, 0.35)
			var g := Gradient.new()          # yanıp sönme
			g.offsets = PackedFloat32Array([0.0, 0.15, 0.35, 0.55, 0.75, 1.0])
			g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.25), Color(1, 1, 1, 0.9),
				Color(1, 1, 1, 0.2), Color(1, 1, 1, 0)])
			p.color_ramp = g
	p.preprocess = p.lifetime
	return p


## Belirir, kalır, söner.
func _nabiz(tepe: float) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, tepe), Color(1, 1, 1, tepe), Color(1, 1, 1, 0)])
	return g


func _solma(bas: float, nereden: float) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, nereden, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, bas), Color(1, 1, 1, bas), Color(1, 1, 1, 0)])
	return g


## Parçacık başına rastgele bir renk: keskin basamaklı geçiş.
func _renk_secimi(renkler: Array) -> Gradient:
	var g := Gradient.new()
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	var o := PackedFloat32Array()
	var c := PackedColorArray()
	for i in renkler.size():
		o.append(float(i) / renkler.size())
		c.append(renkler[i])
	g.offsets = o
	g.colors = c
	return g


func _benek() -> Texture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 64
	t.height = 64
	return t
