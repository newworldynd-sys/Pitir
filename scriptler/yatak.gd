extends Node2D
## Yatak: Pıtır uyuyunca yatağa yürür, atlar ve yorganın altına girer; kamera onu izler.
## Oda resminde yatağın yalnız sağ yarısı vardır. Resim sola doğru aynalanınca yatak tamamlanır;
## yorgan ve ayak ucu (araclar/yatak_ciz.py) Pıtır'ın önünde durur. Konumlar oda pikselidir, yatağın ortası x = 0.
## Uyurken tavanda renkli yıldızlar parlar: dokununca çınlar, Pıtır uyanmaz.
## Uyanıkken yatağa dokununca Pıtır yatmaya gider. Yürüyüş ve atlayış pitir.gd'dedir (_yataga_gec).

const SAHNE := Vector2(1080, 1920)
const PITIR_YERI := Vector2(0, 1275)       # Pıtır'ın yataktaki ayak noktası
const PITIR_OLCEK := 0.8
const KENAR_X := 330.0                     # atlamadan önce durduğu yer
const YATAK_ALANI := Rect2(0, 830, 300, 380)
const BANT := 900.0
const YILDIZLAR := [Vector2(-400, 330), Vector2(-265, 170), Vector2(-150, 390), Vector2(-30, 130), Vector2(140, 340),
	Vector2(265, 190), Vector2(400, 360), Vector2(-440, 640), Vector2(450, 620)]
const RENKLER := [Color(1.0, 0.6, 0.7), Color(1.0, 0.84, 0.4), Color(0.6, 0.95, 0.65), Color(0.55, 0.8, 1.0), Color(0.82, 0.65, 1.0)]

var ana
var pitir
var on: Node2D                             # Pıtır'ın önünde kalan parçalar
var yorgan: Sprite2D
var yildizlar: Array[Sprite2D] = []
var isikli := false
var zaman := 0.0
var kamera_tw: Tween


func _ready() -> void:
	var oda: Texture2D = ana.arka_planlar[0].texture
	var ayna := Sprite2D.new()
	ayna.texture = oda
	ayna.flip_h = true
	ayna.position = Vector2(-540, 960)
	add_child(ayna)
	for ust in [true, false]:                  # uzun ekranda üstte ve altta kalan şerit
		var b := Sprite2D.new()
		b.texture = oda
		b.flip_h = true
		b.region_enabled = true
		b.region_rect = Rect2(0, 1 if ust else oda.get_height() - 2, oda.get_width(), 1)
		b.scale.y = BANT
		b.position.y = (-1.0 if ust else 1.0) * (oda.get_height() + BANT) / 2.0
		ayna.add_child(b)
	on = Node2D.new()
	add_child(on)
	yorgan = Sprite2D.new()
	yorgan.texture = load("res://gorseller/yatak/yorgan.png")
	yorgan.offset = Vector2(0, -115)            # orijin alt kenarda: nefesle yukarı kabarır
	yorgan.position = Vector2(0, 1308)
	on.add_child(yorgan)
	var ayak := Sprite2D.new()
	ayak.texture = load("res://gorseller/yatak/ayak_ucu.png")
	ayak.position = Vector2(0, 1308)
	on.add_child(ayak)
	for i in YILDIZLAR.size():
		var s := Sprite2D.new()
		s.texture = load("res://gorseller/efektler/yildiz.png")
		s.position = YILDIZLAR[i]
		s.scale = Vector2.ZERO
		s.set_meta("renk", RENKLER[i % RENKLER.size()])
		s.set_meta("boy", (70.0 + 16.0 * (i % 3)) / s.texture.get_width())
		s.z_index = 6
		add_child(s)
		yildizlar.append(s)


## Pıtır yatağa atlarken yarı yolda çağrılır: yorgan ve ayak ucu önüne geçer (kalkarken arkasına).
func one_al(evet: bool) -> void:
	on.z_index = 3 if evet else 0


func kamerayi_getir(yataga: bool) -> void:
	if kamera_tw and kamera_tw.is_valid():
		kamera_tw.kill()
	if ana.oda != 0 or ana.gecis:
		return
	kamera_tw = ana.kamera.create_tween()
	kamera_tw.tween_property(ana.kamera, "position:x", 0.0 if yataga else 540.0, 0.9).set_trans(Tween.TRANS_SINE)


## Pıtır yorganın altında: yorgan hoplar, ışık sönünce yıldızlar sırayla yanar.
func yatti() -> void:
	isikli = true
	var tw := yorgan.create_tween()
	tw.tween_property(yorgan, "scale", Vector2(1.03, 0.86), 0.1)
	tw.tween_property(yorgan, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in yildizlar.size():
		var s := yildizlar[i]
		var ty := s.create_tween()
		ty.tween_interval(0.8 + 0.18 * i)
		ty.tween_property(s, "scale", Vector2.ONE * float(s.get_meta("boy")), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func kalkti() -> void:
	if not isikli:
		return
	isikli = false
	for s in yildizlar:
		s.create_tween().tween_property(s, "scale", Vector2.ZERO, 0.3)


func _process(delta: float) -> void:
	if not isikli:
		return
	zaman += delta
	yorgan.scale.y = lerpf(yorgan.scale.y, 1.0 + 0.035 * sin(zaman * 1.3), minf(1.0, delta * 4.0))
	for i in yildizlar.size():
		var parla := 1.35 + 0.35 * sin(zaman * (1.1 + 0.13 * i) + i * 1.7)
		var r: Color = yildizlar[i].get_meta("renk")
		# oda karartılırken yıldızlar parlak kalsın diye odanın tonu geri alınır
		var ton: Color = get_parent().modulate
		yildizlar[i].modulate = Color(r.r * parla / ton.r, r.g * parla / ton.g, r.b * parla / ton.b)
		yildizlar[i].rotation = 0.12 * sin(zaman * 0.7 + i)


## Yıldıza dokunuldu: çınlar, döner, çevresine küçük yıldızlar saçar.
func yildiza_dokun(i: int) -> void:
	var s := yildizlar[i]
	var boy: float = s.get_meta("boy")
	var p := SesYoneticisi.efekt("yildiz", 0.0, -8.0)
	if p:
		p.pitch_scale = pow(2.0, [0, 2, 4, 7, 9, 12, 14, 16, 19][i] / 12.0) * 0.8
	var tw := s.create_tween()
	tw.tween_property(s, "scale", Vector2.ONE * boy * 1.7, 0.12)
	tw.tween_property(s, "scale", Vector2.ONE * boy, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for k in 6:
		var m := Sprite2D.new()
		m.texture = s.texture
		m.modulate = s.modulate
		m.position = s.position
		m.scale = Vector2.ONE * boy * 0.35
		m.z_index = 6
		add_child(m)
		var tm := m.create_tween()
		tm.tween_property(m, "position", s.position + Vector2.from_angle(TAU * k / 6.0) * 110.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tm.parallel().tween_property(m, "scale", Vector2.ZERO, 0.6)
		tm.tween_callback(m.queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if ana.oda != 0 or ana.gecis or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p := to_local(get_canvas_transform().affine_inverse() * event.position)
	if isikli:
		for i in yildizlar.size():
			if yildizlar[i].position.distance_to(p) < 80.0:
				get_viewport().set_input_as_handled()
				yildiza_dokun(i)
				return
	elif pitir.durum == pitir.Durum.DINLIYOR and YATAK_ALANI.has_point(p) and not ana.gardrop.acik_mi():
		get_viewport().set_input_as_handled()
		Kelimeler.soyle("yatak", 0.2)
		pitir.etkilesim()
		pitir.uyu()
