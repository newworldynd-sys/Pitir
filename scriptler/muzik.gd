extends CanvasLayer
## "Müzik": sekiz çubuklu ksilofon. Çubuğa dokununca notası çalar, parmağı kaydırınca sırayla çalar;
## Pıtır her notada dans eder. Pıtır'a dokununca kısa bir ezgi çalar (çubuklar sırayla parlar), çocuk aynı
## sırayla çalarsa ezgi bir nota uzar (iki notadan beşe kadar). Tutmazsa Pıtır ezgiyi yeniden çalar; ceza yoktur.
## Nota sesleri kodla üretilir (ses dosyası yoktur).

signal acildi
signal kapandi

const SAHNE := Vector2(1080, 1920)
const TASMA := Vector2(900, 900)
const ZEMIN := Color(0.95, 0.9, 1.0)
const CIZGI := Color(0.31, 0.11, 0.02)
const HZ := [523.25, 587.33, 659.25, 698.46, 783.99, 880.0, 987.77, 1046.5]      # do re mi fa sol la si do
const RENK := [Color(0.93, 0.24, 0.22), Color(1.0, 0.58, 0.14), Color(1.0, 0.84, 0.2), Color(0.36, 0.76, 0.36),
	Color(0.2, 0.75, 0.78), Color(0.25, 0.56, 0.96), Color(0.62, 0.4, 0.86), Color(1.0, 0.56, 0.76)]
const ORNEK_HZ := 22050
const CUBUK_GEN := 112.0
const CUBUK_ARA := 12.0
const CUBUK_ORTA_Y := 1260.0
const EZGI_EN_AZ := 2
const EZGI_EN_COK := 5

var dugme: Button
var kok: Control
var pitir_resmi: TextureButton
var cubuklar: Array[Panel] = []
var sesler: Array[AudioStreamWAV] = []
var oynaticilar: Array[AudioStreamPlayer] = []
var siradaki_oynatici := 0
var basili := false
var son_cubuk := -1
var dans_karesi := 0
var dans_sayac := 0.0
var ezgi: Array[int] = []            # Pıtır'ın çaldığı; boşsa serbest çalma
var cevap := 0                       # çocuğun ezgide geldiği yer
var ezgi_boyu := EZGI_EN_AZ
var caliyor := false                 # Pıtır çalarken çubuklar dinlemez
var sira := 0


func _ready() -> void:
	layer = 16
	dugme = Button.new()
	dugme.size = Vector2(124, 124)
	var st := _stil(Color(1, 0.96, 0.88, 0.95), 62, 6)
	for ad in ["normal", "hover", "pressed", "focus"]:
		dugme.add_theme_stylebox_override(ad, st)
	for i in 4:                              # küçük ksilofon
		var c := Panel.new()
		c.position = Vector2(24 + i * 20, 34 + i * 6)
		c.size = Vector2(16, 60 - i * 12)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var cs := _stil(RENK[i * 2], 5, 2)
		cs.shadow_size = 0
		c.add_theme_stylebox_override("panel", cs)
		dugme.add_child(c)
	dugme.pressed.connect(ac)
	add_child(dugme)

	kok = Control.new()
	kok.size = SAHNE
	kok.visible = false
	add_child(kok)
	var zemin := ColorRect.new()
	zemin.color = ZEMIN
	zemin.position = -TASMA
	zemin.size = SAHNE + TASMA * 2.0
	zemin.mouse_filter = Control.MOUSE_FILTER_STOP
	zemin.gui_input.connect(_girdi)
	kok.add_child(zemin)

	pitir_resmi = TextureButton.new()        # dokununca ezgi çalar
	pitir_resmi.ignore_texture_size = true
	pitir_resmi.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	pitir_resmi.position = Vector2(290, 170)
	pitir_resmi.size = Vector2(500, 500)
	pitir_resmi.pivot_offset = Vector2(250, 470)
	pitir_resmi.pressed.connect(_ezgi_baslat)
	kok.add_child(pitir_resmi)
	_poz("normal")

	var sol := (SAHNE.x - HZ.size() * CUBUK_GEN - (HZ.size() - 1) * CUBUK_ARA) / 2.0
	for i in HZ.size():
		var boy := 820.0 - i * 46.0
		var c := Panel.new()
		c.position = Vector2(sol + i * (CUBUK_GEN + CUBUK_ARA), CUBUK_ORTA_Y - boy / 2.0)
		c.size = Vector2(CUBUK_GEN, boy)
		c.pivot_offset = c.size / 2.0
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_theme_stylebox_override("panel", _stil(RENK[i], 28, 6))
		for y in [70.0, boy - 70.0]:           # çivi
			var n := Panel.new()
			n.size = Vector2(22, 22)
			n.position = Vector2(CUBUK_GEN / 2.0 - 11.0, y - 11.0)
			n.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var ns := _stil(Color(1, 1, 1, 0.75), 11, 3)
			ns.shadow_size = 0
			n.add_theme_stylebox_override("panel", ns)
			c.add_child(n)
		kok.add_child(c)
		cubuklar.append(c)
		sesler.append(_nota(HZ[i]))
	for i in 6:
		var o := AudioStreamPlayer.new()
		o.bus = "Efekt"
		add_child(o)
		oynaticilar.append(o)

	var kapat_dugme := TextureButton.new()
	kapat_dugme.texture_normal = load("res://gorseller/ikonlar/kapat.png")
	kapat_dugme.ignore_texture_size = true
	kapat_dugme.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	kapat_dugme.position = Vector2(24, 24)
	kapat_dugme.size = Vector2(130, 130)
	kapat_dugme.pressed.connect(kapat)
	kok.add_child(kapat_dugme)


func acik_mi() -> bool:
	return kok.visible


func ac() -> void:
	if kok.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	Kelimeler.sus()
	SesYoneticisi.pitir_sus()
	SesYoneticisi.muzigi_kis(true)
	kok.visible = true
	kok.modulate.a = 0.0
	kok.create_tween().tween_property(kok, "modulate:a", 1.0, 0.2)
	dugme.visible = false
	sira += 1
	ezgi.clear()
	caliyor = false
	ezgi_boyu = EZGI_EN_AZ
	_poz("normal")
	acildi.emit()


func kapat() -> void:
	if not kok.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	sira += 1
	basili = false
	SesYoneticisi.muzigi_kis(false)
	kok.visible = false
	dugme.visible = true
	OyunDurumu.kaydet()
	kapandi.emit()


func _process(delta: float) -> void:
	if not kok.visible or dans_sayac <= 0.0:
		return
	dans_sayac -= delta
	if dans_sayac <= 0.0 and not caliyor:
		_poz("merak_yana" if not ezgi.is_empty() else "normal")


func _girdi(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		basili = event.pressed
		son_cubuk = -1
		if event.pressed:
			_dokun(_cubuk(event.position - TASMA))
	elif event is InputEventMouseMotion and basili:
		_dokun(_cubuk(event.position - TASMA))


## Sahne koordinatındaki noktanın altındaki çubuk; yoksa -1. (Zemin TASMA kadar kaydırılmıştır.)
func _cubuk(yer: Vector2) -> int:
	for i in cubuklar.size():
		if Rect2(cubuklar[i].position, cubuklar[i].size).grow(CUBUK_ARA / 2.0).has_point(yer):
			return i
	return -1


func _dokun(i: int) -> void:
	if i < 0 or i == son_cubuk or caliyor:
		son_cubuk = i
		return
	son_cubuk = i
	cal(i)
	_dans()
	if ezgi.is_empty():
		return
	if i == ezgi[cevap]:
		cevap += 1
		if cevap >= ezgi.size():
			_ezgi_tuttu()
	else:
		_ezgi_tutmadi()


## Notayı çalar, çubuğu parlatır.
func cal(i: int) -> void:
	var o := oynaticilar[siradaki_oynatici]
	siradaki_oynatici = (siradaki_oynatici + 1) % oynaticilar.size()
	o.stream = sesler[i]
	o.play()
	var c := cubuklar[i]
	var tw := c.create_tween()
	tw.tween_property(c, "scale", Vector2(1.08, 0.97), 0.05)
	tw.parallel().tween_property(c, "modulate", Color(1.5, 1.5, 1.5), 0.05)
	tw.tween_property(c, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(c, "modulate", Color.WHITE, 0.25)


func _dans() -> void:
	dans_karesi = 1 - dans_karesi
	_poz("dans_%d" % (dans_karesi + 1))
	dans_sayac = 0.9
	var tw := pitir_resmi.create_tween()
	tw.tween_property(pitir_resmi, "scale", Vector2(1.05, 0.95), 0.07)
	tw.tween_property(pitir_resmi, "scale", Vector2.ONE, 0.16)


func _ezgi_baslat() -> void:
	if caliyor:
		return
	SesYoneticisi.efekt("tik", 0.05)
	ezgi.clear()
	var onceki := -1
	for n in ezgi_boyu:
		var i := randi() % HZ.size()
		while i == onceki:
			i = randi() % HZ.size()
		ezgi.append(i)
		onceki = i
	_ezgiyi_cal()


func _ezgiyi_cal() -> void:
	var benim := sira
	caliyor = true
	cevap = 0
	_poz("gosterme")
	await get_tree().create_timer(0.5).timeout
	for i in ezgi:
		if benim != sira:
			return
		cal(i)
		await get_tree().create_timer(0.6).timeout
	if benim != sira:
		return
	_poz("merak_yana")
	caliyor = false


func _ezgi_tuttu() -> void:
	var benim := sira
	caliyor = true
	OyunDurumu.etkinlik_say("ezgi")
	await get_tree().create_timer(0.4).timeout
	if benim != sira:
		return
	_poz("alkis")
	SesYoneticisi.efekt("yildiz", 0.0, -4.0)
	get_tree().call_group("canlilik", "konfeti")
	ezgi.clear()
	ezgi_boyu = mini(ezgi_boyu + 1, EZGI_EN_COK)
	await get_tree().create_timer(1.6).timeout
	if benim != sira:
		return
	_poz("normal")
	caliyor = false


func _ezgi_tutmadi() -> void:
	var benim := sira
	caliyor = true
	_poz("yan_bak")
	await get_tree().create_timer(0.7).timeout
	if benim != sira:
		return
	_ezgiyi_cal()


func _poz(ad: String) -> void:
	pitir_resmi.texture_normal = load("res://gorseller/karakter/%s.png" % ad)


## Ksilofon benzeri nota: sinüs + bir üst ton, hızlı sönüm.
func _nota(hz: float) -> AudioStreamWAV:
	var sure := 0.9
	var n := int(ORNEK_HZ * sure)
	var veri := PackedByteArray()
	veri.resize(n * 2)
	for k in n:
		var t := float(k) / ORNEK_HZ
		var zarf := exp(-t * 5.5) * minf(t / 0.004, 1.0)
		var v := (sin(TAU * hz * t) + 0.35 * sin(TAU * hz * 3.0 * t) * exp(-t * 14.0)) * zarf * 0.6
		veri.encode_s16(k * 2, int(clampf(v, -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = ORNEK_HZ
	w.stereo = false
	w.data = veri
	return w


func _stil(renk: Color, kose: int, kenar: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = renk
	st.border_color = CIZGI
	st.set_border_width_all(kenar)
	st.set_corner_radius_all(kose)
	st.shadow_color = Color(0, 0, 0, 0.14)
	st.shadow_size = 6
	return st
