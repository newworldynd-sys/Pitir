extends CanvasLayer
## Diş Fırçala: Pıtır'ın ağzı yakından. Parmak neredeyse fırça oradadır; sürükle ya da dişe dokun.
## Kum saati düğmesi eşlik modunu açar: Pıtır'ın fırçası iki dakika boyunca dişleri kendisi dolaşır,
## çocuk aynı sırada kendi dişini fırçalar. İlerlemeyi parlayan dişler gösterir; sayı, puan, uyarı yoktur.
## Çarpıyla her an çıkılır, yarım bırakmanın hiçbir sonucu olmaz.

@export var pitir_yolu: NodePath
## Dişlerin diş etine değdiği nokta ve dönüşü (agiz.png pikseli); sağ yarı, sol yarı aynalanır.
const UST_DISLER := [[72, 950, -0.1], [214, 926, -0.17], [352, 912, -0.05]]
const ALT_DISLER := [[62, 1488, -0.05], [184, 1455, -0.33], [298, 1386, -0.62]]
const DIS_BOY := 50.0
const KIR_RENK := Color(1.0, 0.9, 0.58)
const SURTME := 420.0              # bir dişi parlatan toplam sürtme (piksel)
const ESLIK_SURE := 120.0
const ESLIK_SIRA := [0, 1, 2, 3, 4, 5, 11, 10, 9, 8, 7, 6]
const FIRCA_UCU := Vector2(0.29, 0.29)

var pitir
var kok: Control
var firca: Sprite2D
var kopuk_kok: Node2D
var eslik_dugme: TextureButton
var disler: Array[Dictionary] = []   # {"dugum", "merkez", "kir", "leke"}
var basili := false
var son := Vector2.ZERO
var eslik := -1.0                    # >= 0: eşlik modunda geçen süre
var ses_sayac := 0.0
var kopuk_sayac := 0.0
var bitiyor := false


func _ready() -> void:
	layer = 16
	pitir = get_node(pitir_yolu)
	kok = Control.new()
	kok.size = Vector2(1080, 1920)
	kok.mouse_filter = Control.MOUSE_FILTER_STOP
	kok.gui_input.connect(_girdi)
	add_child(kok)
	var arka := TextureRect.new()
	arka.texture = load("res://gorseller/dis/agiz.png")
	arka.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arka.size = kok.size
	arka.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(arka)
	for i in 12:
		var ust := i < 6
		var k := i % 6
		var yan := 1.0 if k > 2 else -1.0
		var y: Array = (UST_DISLER if ust else ALT_DISLER)[k - 3 if k > 2 else 2 - k]
		var d := Sprite2D.new()
		d.texture = load("res://gorseller/dis/dis.png")
		d.flip_v = not ust
		d.rotation = y[2] * yan
		d.position = Vector2(540 + y[0] * yan, y[1]) + Vector2(0, DIS_BOY if ust else -DIS_BOY).rotated(d.rotation)
		kok.add_child(d)
		disler.append({"dugum": d, "merkez": d.position, "kir": 1.0, "leke": null})
	kopuk_kok = Node2D.new()
	kok.add_child(kopuk_kok)
	firca = Sprite2D.new()
	firca.texture = load("res://gorseller/dis/firca.png")
	firca.centered = false
	firca.offset = -firca.texture.get_size() * FIRCA_UCU
	kok.add_child(firca)
	var kapat_dugme := _resim_dugme("res://gorseller/ikonlar/kapat.png", Vector2(24, 24), 130)
	kapat_dugme.pressed.connect(kapat)
	kok.add_child(kapat_dugme)
	eslik_dugme = _resim_dugme("res://gorseller/ikonlar/kum_saati.png", Vector2(60, 1700), 170)
	eslik_dugme.pressed.connect(_eslik_basla)
	kok.add_child(eslik_dugme)
	kok.visible = false


func acik_mi() -> bool:
	return kok.visible


func ac() -> void:
	if kok.visible or not pitir.oyun_basla():
		return
	bitiyor = false
	basili = false
	eslik = -1.0
	eslik_dugme.visible = true
	firca.position = Vector2(700, 1560)
	for c in kopuk_kok.get_children():
		c.queue_free()
	_kirlet()
	kok.visible = true
	Kelimeler.soyle("dis_fircasi")


func kapat() -> void:
	if not kok.visible:
		return
	kok.visible = false
	basili = false
	if eslik >= 0.0 and pitir.durum != pitir.Durum.UYKU:
		SesYoneticisi.muzik("muzik_ana", 0.8)
	eslik = -1.0
	pitir.oyun_bitir()


func _kirlet() -> void:
	var lekeli := range(12)
	lekeli.shuffle()
	for i in 12:
		var d: Dictionary = disler[i]
		d["kir"] = 1.0
		d["dugum"].modulate = KIR_RENK
		if d["leke"]:
			d["leke"].queue_free()
			d["leke"] = null
		if lekeli.find(i) < 6:
			var l := Sprite2D.new()
			l.texture = load("res://gorseller/efektler/camur.png")
			l.modulate = Color(0.75, 1.15, 0.6)
			l.scale = Vector2.ONE * randf_range(0.38, 0.52)
			l.rotation = randf() * TAU
			l.position = Vector2(randf_range(-18, 18), randf_range(-30, 40))
			d["dugum"].add_child(l)
			d["leke"] = l


# --------------------------------------------------------------------- fırçalama

func _girdi(event: InputEvent) -> void:
	if bitiyor or eslik >= 0.0:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		basili = event.pressed
		son = event.position
		if basili:
			firca.position = event.position
			_firca_degdi(event.position, SURTME * 0.34)     # yalnızca dokunan küçükler: üç dokunuş yeter
	elif event is InputEventMouseMotion and basili:
		firca.position = event.position
		_firca_degdi(event.position, (event.position - son).length())
		son = event.position


func _firca_degdi(yer: Vector2, mesafe: float) -> void:
	for d in disler:
		var f: Vector2 = yer - d["merkez"]
		if absf(f.x) < 88.0 and absf(f.y) < 120.0:
			_surt(d, mesafe / SURTME)
			_firca_sesi()
			_kopurt(yer)


func _surt(d: Dictionary, miktar: float) -> void:
	if d["kir"] <= 0.0:
		return
	d["kir"] = maxf(0.0, d["kir"] - miktar)
	d["dugum"].modulate = Color.WHITE.lerp(KIR_RENK, d["kir"])
	if d["leke"]:
		d["leke"].modulate.a = d["kir"]
	if d["kir"] <= 0.0:
		_parla(d)
		if disler.all(func(x): return x["kir"] <= 0.0):
			_bitti()


func _parla(d: Dictionary) -> void:
	if d["leke"]:
		d["leke"].queue_free()
		d["leke"] = null
	var temiz := disler.filter(func(x): return x["kir"] <= 0.0).size()
	Kelimeler.soyle("dis", 0.4)
	var o := SesYoneticisi.efekt("ding", 0.0, -7.0)
	if o:
		o.pitch_scale = 0.8 + temiz * 0.05                 # her dişte biraz daha tiz: küçük bir ezgi
	var s := Sprite2D.new()
	s.texture = load("res://gorseller/efektler/yildiz.png")
	s.position = d["merkez"] + Vector2(28, -40)
	s.scale = Vector2.ZERO
	kok.add_child(s)
	var tw := s.create_tween()
	tw.tween_property(s, "scale", Vector2.ONE * 0.7, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(s, "rotation", 0.6, 0.5)
	tw.tween_property(s, "scale", Vector2.ZERO, 0.25)
	tw.tween_callback(s.queue_free)
	var z: Sprite2D = d["dugum"]
	var t2 := z.create_tween()
	t2.tween_property(z, "scale", Vector2(1.12, 1.12), 0.09)
	t2.tween_property(z, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _firca_sesi() -> void:
	if ses_sayac <= 0.0:
		ses_sayac = 0.5
		SesYoneticisi.efekt("fircalama", 0.08, -3.0)


func _kopurt(yer: Vector2) -> void:
	if kopuk_sayac > 0.0:
		return
	kopuk_sayac = 0.22 if Ayarlar.az_hareket else 0.09
	var s := Sprite2D.new()
	s.texture = load("res://gorseller/efektler/kopuk_topak.png")
	s.position = yer + Vector2(randf_range(-55, 55), randf_range(-45, 45))
	s.scale = Vector2.ONE * randf_range(0.3, 0.6)
	kopuk_kok.add_child(s)
	var tw := s.create_tween()
	tw.tween_interval(0.7)
	tw.tween_property(s, "position:y", s.position.y + 60, 0.6)
	tw.parallel().tween_property(s, "modulate:a", 0.0, 0.6)
	tw.tween_callback(s.queue_free)


# --------------------------------------------------------------------- eşlik modu (2 dakika)

func _eslik_basla() -> void:
	if bitiyor or eslik >= 0.0:
		return
	SesYoneticisi.efekt("tik", 0.05)
	SesYoneticisi.muzik("muzik_oyun", 0.6)
	_kirlet()
	basili = false
	eslik = 0.0
	eslik_dugme.visible = false


func _process(delta: float) -> void:
	if not kok.visible:
		return
	ses_sayac -= delta
	kopuk_sayac -= delta
	if pitir.durum != pitir.Durum.OYUN:       # arka plan, süre sınırı, oda değişimi
		kapat()
		return
	if eslik < 0.0 or bitiyor:
		return
	eslik += delta
	var dis_sure := ESLIK_SURE / 12.0
	var i := mini(int(eslik / dis_sure), 11)
	var d: Dictionary = disler[ESLIK_SIRA[i]]
	var genlik := 26.0 if Ayarlar.az_hareket else 42.0
	var hedef: Vector2 = d["merkez"] + Vector2(cos(eslik * 7.0) * genlik, sin(eslik * 7.0) * genlik)
	firca.position = firca.position.lerp(hedef, minf(1.0, delta * 9.0))
	_firca_sesi()
	_kopurt(firca.position)
	# dişin temizliği geçen süreyle birebir: 12 diş × 10 sn
	for j in i:
		_surt(disler[ESLIK_SIRA[j]], 1.0)
	_surt(d, delta / dis_sure)
	if eslik >= ESLIK_SURE:
		_surt(d, 1.0)


func _bitti() -> void:
	bitiyor = true
	basili = false
	OyunDurumu.etkinlik_say("dis")
	SesYoneticisi.efekt("yildiz", 0.0, -2.0)
	for i in 12:
		var z: Sprite2D = disler[i]["dugum"]
		var tw := z.create_tween()
		tw.tween_interval(0.25 + (i % 6) * 0.07)
		tw.tween_property(z, "scale", Vector2(1.14, 1.14), 0.1)
		tw.tween_property(z, "scale", Vector2.ONE, 0.2)
	await get_tree().create_timer(1.7).timeout
	if kok.visible and bitiyor:
		kapat()
		pitir.sevin("dis")


func _resim_dugme(yol: String, yer: Vector2, boyut: float) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = load(yol)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.position = yer
	b.size = Vector2(boyut, boyut)
	return b
