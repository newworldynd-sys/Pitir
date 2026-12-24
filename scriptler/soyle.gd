extends CanvasLayer
## "Söyle": Pıtır'ın ses taklidi burada telaffuz alıştırmasına dönüşür.
## Bir resim belirir, Pıtır adını söyler ve kulağını uzatır. Çocuk söyler; Pıtır çocuğun sesini
## kendi ince sesiyle tekrar eder, ardından kelimeyi bir kez daha doğru söyler.
## Konuşma tanıma yoktur: ne söylendiği yargılanmaz, yanlış diye bir şey olmaz. Çocuk susarsa
## Pıtır kelimeyi bir kez daha söyler; yine ses gelmezse sıradaki kelimeye geçilir (yıldız yanmaz).
## Beş kelime bir settir. Mikrofon kapalıysa (ebeveyn ayarı ya da izin yok) oyun menüde görünmez.
## Ses yalnız o an çalınır; kaydedilmez, saklanmaz.

signal acildi
signal kapandi

const SAHNE := Vector2(1080, 1920)
const TASMA := Vector2(900, 900)
const ZEMIN := Color(0.93, 0.9, 0.99)
const CIZGI := Color(0.31, 0.11, 0.02)
const R := preload("res://scriptler/kelime_resmi.gd")
const SET_TURU := 5
const RESIM_YERI := Vector2(540, 1130)
const RESIM_BOY := 400.0

var pitir                              # ana.gd verir: mikrofon ve kayıt onun düzeneğidir
var dugme: Button
var kok: Control
var pitir_resmi: TextureRect
var halka: Panel                       # dinlerken sesle büyüyen halka
var kutu: Control
var oynatici: AudioStreamPlayer
var yildizlar: Array[TextureRect] = []
var kelime := ""
var asama := ""                        # "soyluyor", "dinliyor", "tekrar"
var deneme := 0
var konustu := false
var t := 0.0
var bas := 0.0
var son := 0.0
var tur_no := 0
var konusulan := 0                     # bu sette çocuğun söylediği kelime sayısı
var sira := 0
var dinleme_sn := 5.0                  # ses beklenen süre
var sessizlik_sn := 0.7                # konuşmanın bittiği sayılan sessizlik
var en_uzun_sn := 3.0
var son_kelimeler: Array[String] = []


func _ready() -> void:
	layer = 16
	dugme = Button.new()
	dugme.size = Vector2(124, 124)
	var st := _stil(Color(1, 0.96, 0.88, 0.95), 62, 6)
	for ad in ["normal", "hover", "pressed", "focus"]:
		dugme.add_theme_stylebox_override(ad, st)
	for i in 3:                                   # ses dalgası: üç yay
		var d := Panel.new()
		var boy := 30.0 + i * 28.0
		d.size = Vector2(boy, boy)
		d.position = Vector2(62, 62) - d.size / 2.0
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ds := StyleBoxFlat.new()
		ds.bg_color = Color(0, 0, 0, 0)
		ds.border_color = Color(0.62, 0.4, 0.86, 1.0 - i * 0.25)
		ds.set_border_width_all(7)
		ds.set_corner_radius_all(int(boy / 2.0))
		d.add_theme_stylebox_override("panel", ds)
		dugme.add_child(d)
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
	kok.add_child(zemin)

	pitir_resmi = _resim("karakter/normal", 700.0)
	pitir_resmi.position = Vector2(190, 150)
	pitir_resmi.pivot_offset = Vector2(350, 560)
	kok.add_child(pitir_resmi)
	halka = Panel.new()
	halka.size = Vector2(RESIM_BOY + 110.0, RESIM_BOY + 110.0)
	halka.position = RESIM_YERI - halka.size / 2.0
	halka.pivot_offset = halka.size / 2.0
	halka.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hs := StyleBoxFlat.new()
	hs.bg_color = Color(0.62, 0.4, 0.86, 0.18)
	hs.border_color = Color(0.62, 0.4, 0.86, 0.9)
	hs.set_border_width_all(10)
	hs.set_corner_radius_all(int(halka.size.x / 2.0))
	halka.add_theme_stylebox_override("panel", hs)
	halka.visible = false
	kok.add_child(halka)
	kutu = Control.new()
	kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(kutu)
	for i in SET_TURU:
		var y := _resim("efektler/yildiz", 96.0)
		y.position = Vector2(540 - SET_TURU * 60 + i * 120 + 12, 1590)
		y.pivot_offset = Vector2(48, 48)
		kok.add_child(y)
		yildizlar.append(y)
	oynatici = AudioStreamPlayer.new()
	oynatici.bus = "Pitir"
	add_child(oynatici)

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


## Mikrofon yoksa oyun menüde görünmez.
func gizli_mi() -> bool:
	return pitir == null or not pitir.mikrofon_acik


func ac() -> void:
	if kok.visible or pitir == null:
		return
	SesYoneticisi.efekt("tik", 0.05)
	Kelimeler.sus()
	SesYoneticisi.pitir_sus()
	kok.visible = true
	kok.modulate.a = 0.0
	kok.create_tween().tween_property(kok, "modulate:a", 1.0, 0.2)
	dugme.visible = false
	sira += 1
	acildi.emit()
	tur_no = 0
	konusulan = 0
	for y in yildizlar:
		y.modulate = Color(0.45, 0.3, 0.2, 0.22)
	_tur_basla()


func kapat() -> void:
	if not kok.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	sira += 1
	_dinlemeyi_bitir()
	asama = ""
	oynatici.stop()
	Kelimeler.sus()
	kok.visible = false
	dugme.visible = true
	OyunDurumu.kaydet()
	kapandi.emit()


func _tur_basla() -> void:
	for c in kutu.get_children():
		c.queue_free()
	var havuz: Array = R.NESNE.keys().filter(func(a): return R.var_mi(a) and Kelimeler.sesi_var(a) and not son_kelimeler.has(a))
	var zor: String = OyunDurumu.zor_sec(havuz)       # zorlandığı kelime varsa onu daha sık söyletir
	kelime = zor if zor != "" else havuz.pick_random()
	son_kelimeler.append(kelime)
	if son_kelimeler.size() > 8:
		son_kelimeler.pop_front()
	var r := R.yap(kelime, RESIM_BOY)
	r.position = RESIM_YERI - Vector2(RESIM_BOY, RESIM_BOY) / 2.0
	r.pivot_offset = Vector2(RESIM_BOY, RESIM_BOY) / 2.0
	r.scale = Vector2.ZERO
	r.create_tween().tween_property(r, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	kutu.add_child(r)
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	deneme = 0
	_soyle_ve_dinle()


## Pıtır kelimeyi söyler, sonra kulağını uzatıp dinler.
func _soyle_ve_dinle() -> void:
	var benim := sira
	asama = "soyluyor"
	deneme += 1
	halka.visible = false
	_poz("konusuyor")
	await get_tree().create_timer(0.5).timeout
	if benim != sira:
		return
	await get_tree().create_timer(Kelimeler.hemen(kelime) + 0.25).timeout
	if benim != sira:
		return
	_poz("dinliyor")
	pitir.ufleme = true                           # Pıtır'ın kendi taklidi durur, seviye mik_db'ye yazılır
	pitir.kayit.set_recording_active(false)
	pitir.kayit.set_recording_active(true)
	konustu = false
	t = 0.0
	halka.visible = true
	halka.scale = Vector2.ONE
	asama = "dinliyor"


func _process(delta: float) -> void:
	if asama != "dinliyor":
		return
	t += delta
	var esik: float = maxf(maxf(pitir.esik_db, pitir.zemin_db + pitir.gurultu_payi_db), pitir.yanki_esik)
	var yuksek: bool = pitir.mik_db > esik
	halka.scale = halka.scale.lerp(Vector2.ONE * (1.18 if yuksek else 1.0 + 0.04 * sin(t * 5.0)), 0.3)
	if yuksek:
		if not konustu:
			konustu = true
			bas = t
		son = t
	if konustu and (t - son > sessizlik_sn or t - bas > en_uzun_sn):
		_duydu()
	elif not konustu and t > dinleme_sn:
		_duymadi()


func _dinlemeyi_bitir() -> void:
	if pitir == null:
		return
	if asama == "dinliyor":
		pitir.kayit.set_recording_active(false)
	pitir.ufleme = false
	halka.visible = false


## Çocuk bir şey söyledi: Pıtır onun sesini tekrar eder, sonra kelimeyi doğru söyler.
func _duydu() -> void:
	var benim := sira
	pitir.kayit.set_recording_active(false)
	var wav: AudioStreamWAV = pitir.kayit.get_recording()
	_dinlemeyi_bitir()
	asama = "tekrar"
	konusulan += 1
	_poz("konusuyor")
	if wav != null:
		pitir._kirp(wav, bas - 0.2, son + 0.25)
		oynatici.stream = wav
		oynatici.pitch_scale = pitir.tizlik
		oynatici.play()
		await get_tree().create_timer(minf(wav.get_length() / pitir.tizlik, 3.0) + 0.3).timeout
		if benim != sira:
			return
	await get_tree().create_timer(Kelimeler.hemen(kelime) + 0.2).timeout
	if benim != sira:
		return
	_poz("sevinc")
	SesYoneticisi.efekt("ding", 0.05)
	var tz := pitir_resmi.create_tween()
	tz.tween_property(pitir_resmi, "scale", Vector2(1.06, 0.95), 0.1)
	tz.tween_property(pitir_resmi, "scale", Vector2.ONE, 0.2)
	var y := yildizlar[tur_no]
	var ty := y.create_tween()
	ty.tween_property(y, "modulate", Color.WHITE, 0.15)
	ty.parallel().tween_property(y, "scale", Vector2(1.5, 1.5), 0.15)
	ty.tween_property(y, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	OyunDurumu.zor_bildi(kelime)
	await get_tree().create_timer(0.9).timeout
	if benim != sira:
		return
	_sonraki()


## Ses gelmedi: bir kez daha söyler; yine gelmezse sıradaki kelimeye geçer.
func _duymadi() -> void:
	_dinlemeyi_bitir()
	asama = ""
	if deneme < 2:
		_soyle_ve_dinle()
	else:
		_sonraki()


func _sonraki() -> void:
	var benim := sira
	tur_no += 1
	if tur_no < SET_TURU:
		_tur_basla()
		return
	asama = ""
	if konusulan > 0:
		OyunDurumu.etkinlik_say("soyle")
		get_tree().call_group("canlilik", "konfeti")
		_poz("alkis")
		SesYoneticisi.efekt("yildiz", 0.0, -4.0)
	await get_tree().create_timer(2.2).timeout
	if benim != sira:
		return
	tur_no = 0
	konusulan = 0
	for s in yildizlar:
		s.modulate = Color(0.45, 0.3, 0.2, 0.22)
	_tur_basla()


func _poz(ad: String) -> void:
	pitir_resmi.texture = load("res://gorseller/karakter/%s.png" % ad)


func _resim(ad: String, boyut: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = load("res://gorseller/%s.png" % ad)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.size = Vector2(boyut, boyut)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _stil(renk: Color, kose: int, kenar: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = renk
	st.border_color = CIZGI
	st.set_border_width_all(kenar)
	st.set_corner_radius_all(kose)
	st.shadow_color = Color(0, 0, 0, 0.14)
	st.shadow_size = 6
	return st
