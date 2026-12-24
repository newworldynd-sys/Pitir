extends Node2D
## Karahindiba: bahçede durur. Dokununca öne gelir ve büyür ("üfleme anı"); çocuk telefona üfleyince
## tohumları uçar, rüzgâr gülü döner. Mikrofon kapalıysa ya da izin yoksa büyümüş karahindibaya bir daha
## dokunmak da aynı şeyi yapar. Üflenmezse birkaç saniye sonra yerine döner. Tohumları bir süre sonra yeniden çıkar.
## Mikrofondan yalnız ses seviyesi okunur (pitir.gd'nin taklit için kullandığı aynı akış); üfleme anında
## Pıtır taklit etmez ve hiçbir ses kaydedilmez.

const YER := Vector2(1010, 1135)           # oda pikseli: sapın dibi
const BOY := 190.0
const ON_YER := Vector2(540, 1010)         # üfleme anında durduğu yer
const ON_BOY := 700.0
const BEKLEME_SN := 7.0
const ESIK_DB := -24.0                     # üfleme mikrofonu doldurur; konuşma çoğu zaman bunun altındadır
const ZEMIN_PAYI_DB := 16.0
const SUREKLI_SN := 0.18
const YENIDEN_SN := 25.0
const DOKU := "res://gorseller/bahce/%s.png"
const SAP_KAYMA := -46.0                   # tohumsuz görselde sap karenin ortasından bu kadar sağda çizilmiş

var ana
var pitir
var bahce
var govde: Sprite2D
var dolu := true              # tohumları üstünde
var onde := false
var kalan := 0.0
var ses_sn := 0.0
var yeniden := 0.0
var tw: Tween


func _ready() -> void:
	govde = Sprite2D.new()
	govde.position = YER
	govde.offset = Vector2(0, -256)
	govde.scale = Vector2.ONE * (BOY / 512.0)
	add_child(govde)
	_ciz()


func _ciz() -> void:
	var ad := "karahindiba" if dolu else "karahindiba_sap"
	govde.texture = load(DOKU % ad) if ResourceLoader.exists(DOKU % ad) else null
	govde.offset = Vector2(0.0 if dolu else SAP_KAYMA, -256)      # iki görselde sap aynı yerde dursun


func cikildi() -> void:
	if onde:
		_geri_don()


func _process(delta: float) -> void:
	if not dolu and not onde:
		yeniden -= delta
		if yeniden <= 0.0:
			dolu = true
			_ciz()
			var o := govde.scale.x
			govde.scale = Vector2.ONE * o * 0.7
			govde.create_tween().tween_property(govde, "scale", Vector2.ONE * o, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if not onde:
		return
	kalan -= delta
	if dolu and pitir and pitir.mikrofon_acik:
		var esik := ufleme_esigi(pitir.zemin_db, Ayarlar.ufleme)
		esik = maxf(esik, pitir.yanki_esik)        # oyunun kendi sesi üfleme sayılmasın
		ses_sn = ses_sn + delta if pitir.mik_db > esik else 0.0
		if ses_sn >= SUREKLI_SN:
			uflendi()
			return
	if kalan <= 0.0:
		_geri_don()


## Üfleme sayılacak ses seviyesi; ebeveyn ayarı (0 kolay, 1 orta, 2 zor) eşiği 6 dB kaydırır.
static func ufleme_esigi(zemin_db: float, zorluk: int) -> float:
	var kayma := (zorluk - 1) * 6.0
	return maxf(ESIK_DB + kayma, zemin_db + ZEMIN_PAYI_DB + kayma)


func _unhandled_input(event: InputEvent) -> void:
	if ana == null or ana.gecis or ana.odalar[ana.oda] != get_parent():
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p: Vector2 = get_parent().to_local(get_canvas_transform().affine_inverse() * event.position)
	var boy := ON_BOY if onde else BOY
	if p.distance_to(govde.position + Vector2(0, -boy * 0.6)) > maxf(boy * 0.45, 110.0):
		return
	get_viewport().set_input_as_handled()
	dokun()


func dokun() -> void:
	if onde:
		if dolu:
			uflendi()
		return
	if not dolu:
		var t := govde.create_tween()
		for r in [0.1, -0.1, 0.05, 0.0]:
			t.tween_property(govde, "rotation", r, 0.07)
		return
	one_gel()


## Üfleme anı başlar: karahindiba öne gelir, Pıtır taklidi bırakıp bakar.
func one_gel() -> void:
	onde = true
	kalan = BEKLEME_SN
	ses_sn = 0.0
	z_index = 8
	SesYoneticisi.efekt("pop", 0.1, -4.0)
	Kelimeler.soyle("karahindiba", 0.2)
	if pitir:
		pitir.etkilesim()
		pitir.ufleme = true
		pitir.mik_db = -80.0
	_git(ON_YER, ON_BOY)


func _git(yer: Vector2, boy: float) -> void:
	if tw:
		tw.kill()
	tw = govde.create_tween().set_parallel()
	tw.tween_property(govde, "position", yer, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(govde, "scale", Vector2.ONE * (boy / 512.0), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func uflendi() -> void:
	if not dolu:
		return
	dolu = false
	yeniden = YENIDEN_SN
	ses_sn = 0.0
	kalan = 1.6
	_ciz()
	OyunDurumu.etkinlik_say("ufle")
	SesYoneticisi.efekt_ya("ruzgar", "pop", 0.1, -2.0)
	if bahce:
		bahce.gul_hiz = 18.0
	_tohumlar(govde.position + Vector2(0, -ON_BOY * 0.72))
	var t := govde.create_tween()
	for r in [-0.12, 0.08, -0.04, 0.0]:
		t.tween_property(govde, "rotation", r, 0.1)
	if pitir:
		pitir.sevin("ufle")


func _tohumlar(yer: Vector2) -> void:
	var p := CPUParticles2D.new()
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.7), Color(1, 1, 1, 0)])
	var doku := GradientTexture2D.new()
	doku.gradient = g
	doku.fill = GradientTexture2D.FILL_RADIAL
	doku.fill_from = Vector2(0.5, 0.5)
	doku.fill_to = Vector2(1.0, 0.5)
	doku.width = 48
	doku.height = 48
	p.texture = doku
	p.position = yer
	p.z_index = 9
	p.amount = 46
	p.one_shot = true
	p.explosiveness = 0.9
	p.lifetime = 3.4
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 110.0
	p.direction = Vector2(0.5, -1)
	p.spread = 55.0
	p.initial_velocity_min = 120.0
	p.initial_velocity_max = 420.0
	p.gravity = Vector2(40, -30)
	p.damping_min = 40.0
	p.damping_max = 90.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.1
	var solma := Gradient.new()
	solma.offsets = PackedFloat32Array([0.0, 0.7, 1.0])
	solma.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.9), Color(1, 1, 1, 0)])
	p.color_ramp = solma
	add_child(p)
	p.emitting = true
	get_tree().create_timer(4.5).timeout.connect(p.queue_free)


func _geri_don() -> void:
	onde = false
	z_index = 0
	if pitir:
		pitir.ufleme = false
	_git(YER, BOY)
