extends CanvasLayer
## "İyi gel": Pıtır'ın bir derdi vardır; çocuk ona iyi gelecek şeyi seçer.
## - üzgün → sarıl (kalp)        - korkmuş → ışık (lamba; karanlık ekran aydınlanır)
## - kızgın → nefes (rüzgâr gülü; Pıtır'la birlikte iki derin nefes)
## - uykulu → yatak              - üşümüş (soğuk) → atkı
## Pıtır yalnız duygunun adını söyler; doğru seçimde çarenin adı, ardından "mutlu" gelir.
## Yanlışta kart sallanıp solar; ceza, süre, puan yoktur. Dört dert bir settir.
## Resmi (pozu ya da çare kartı) henüz üretilmemiş dert sorulmaz.

signal acildi
signal kapandi

const SAHNE := Vector2(1080, 1920)
const TASMA := Vector2(900, 900)
const ZEMIN := Color(0.88, 0.95, 0.98)
const CIZGI := Color(0.31, 0.11, 0.02)
const SET_TURU := 4
const PITIR_BOY := 840.0
const PITIR_YERI := Vector2(120, 200)
const SECENEK_Y := 1160.0
const DERTLER := [
	{"duygu": "uzgun", "poz": "uzgun", "care": "saril", "resim": "efektler/kalp", "zemin": Color(0.74, 0.82, 0.93)},
	{"duygu": "korkmus", "poz": "korkmus", "care": "isik", "resim": "duygu/lamba", "zemin": Color(0.13, 0.15, 0.3)},
	{"duygu": "kizgin", "poz": "kizgin", "care": "nefes", "resim": "bahce/ruzgar_gulu", "zemin": Color(0.98, 0.8, 0.74)},
	{"duygu": "uykulu", "poz": "uykulu", "care": "yatak", "resim": "duygu/yatak", "zemin": Color(0.8, 0.78, 0.93)},
	{"duygu": "soguk", "poz": "usumus", "care": "atki", "resim": "kozmetik/atki", "zemin": Color(0.8, 0.93, 0.98)},
]
## Hiçbir derde iyi gelmeyen çeldiriciler.
const CELDIRICI := ["bahce/top", "ikonlar/davul", "plaj/kova", "banyo/sabun"]

var dugme: Button
var kok: Control
var zemin: ColorRect
var pitir_resmi: TextureRect
var halka: Panel                       # birlikte nefes alınan halka
var kutu: Control
var yildizlar: Array[TextureRect] = []
var kartlar: Array[Button] = []
var dert: Dictionary = {}
var tur_no := 0
var kilitli := true
var sira := 0
var _titreme: Tween


func _ready() -> void:
	layer = 16
	dugme = Button.new()
	dugme.size = Vector2(124, 124)
	var st := _stil(Color(1, 0.96, 0.88, 0.95), 62, 6)
	for ad in ["normal", "hover", "pressed", "focus"]:
		dugme.add_theme_stylebox_override(ad, st)
	var ikon := _resim("duygu/ikon" if _var("duygu/ikon") else "efektler/kalp", 92.0)
	ikon.position = Vector2(16, 16)
	dugme.add_child(ikon)
	dugme.pressed.connect(ac)
	add_child(dugme)

	kok = Control.new()
	kok.size = SAHNE
	kok.visible = false
	add_child(kok)
	zemin = ColorRect.new()
	zemin.color = ZEMIN
	zemin.position = -TASMA
	zemin.size = SAHNE + TASMA * 2.0
	zemin.mouse_filter = Control.MOUSE_FILTER_STOP
	kok.add_child(zemin)

	halka = Panel.new()
	halka.size = Vector2(760, 760)
	halka.position = PITIR_YERI + Vector2(PITIR_BOY, PITIR_BOY) / 2.0 - halka.size / 2.0
	halka.pivot_offset = halka.size / 2.0
	halka.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hs := StyleBoxFlat.new()
	hs.bg_color = Color(0.5, 0.8, 1.0, 0.3)
	hs.border_color = Color(0.3, 0.62, 0.95, 0.9)
	hs.set_border_width_all(10)
	hs.set_corner_radius_all(380)
	halka.add_theme_stylebox_override("panel", hs)
	halka.visible = false
	kok.add_child(halka)

	pitir_resmi = _resim("karakter/normal", PITIR_BOY)
	pitir_resmi.position = PITIR_YERI
	pitir_resmi.pivot_offset = Vector2(PITIR_BOY / 2.0, PITIR_BOY * 0.8)
	kok.add_child(pitir_resmi)
	kutu = Control.new()
	kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(kutu)
	for i in SET_TURU:
		var y := _resim("efektler/yildiz", 96.0)
		y.position = Vector2(540 - SET_TURU * 60 + i * 120 + 12, 1590)
		y.pivot_offset = Vector2(48, 48)
		kok.add_child(y)
		yildizlar.append(y)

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
	if kok.visible or hazir_dertler().is_empty():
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
	dert = {}
	for y in yildizlar:
		y.modulate = Color(0.45, 0.3, 0.2, 0.22)
	_tur_basla()


func kapat() -> void:
	if not kok.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	sira += 1
	kilitli = true
	Kelimeler.sus()
	_titremeyi_durdur()
	kok.visible = false
	dugme.visible = true
	OyunDurumu.kaydet()
	kapandi.emit()


## Pozu ve çare kartı hazır dertler.
func hazir_dertler() -> Array:
	return DERTLER.filter(func(d): return _var("karakter/" + d["poz"]) and _var(d["resim"]))


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	for c in kutu.get_children():
		c.queue_free()
	kartlar.clear()
	halka.visible = false
	var havuz := hazir_dertler().filter(func(d): return d != dert)
	if havuz.is_empty():
		havuz = hazir_dertler()
	dert = havuz.pick_random()
	_titremeyi_durdur()
	_poz(dert["poz"])
	pitir_resmi.scale = Vector2.ONE
	pitir_resmi.rotation = 0.0
	zemin.create_tween().tween_property(zemin, "color", dert["zemin"], 0.4)
	if dert["poz"] in ["korkmus", "usumus"]:          # titrer
		_titreme = pitir_resmi.create_tween().set_loops()
		_titreme.tween_property(pitir_resmi, "rotation", 0.018, 0.05)
		_titreme.tween_property(pitir_resmi, "rotation", -0.018, 0.05)

	var adet := 2 if _biten_set() < 1 else 3
	var secenekler: Array = [dert["resim"]]
	var diger: Array = hazir_dertler().filter(func(d): return d != dert).map(func(d): return d["resim"])
	diger.shuffle()
	var cel: Array = CELDIRICI.filter(func(c): return _var(c))
	cel.shuffle()
	for r in (cel if _biten_set() < 1 else diger + cel):   # ilk sette çeldirici ilgisiz bir oyuncaktır
		if secenekler.size() < adet:
			secenekler.append(r)
	secenekler.shuffle()
	var gen := 300.0
	var ara := 40.0
	var sol := (SAHNE.x - secenekler.size() * gen - (secenekler.size() - 1) * ara) / 2.0
	for i in secenekler.size():
		var k := _kart(secenekler[i], Vector2(gen, gen))
		k.position = Vector2(sol + i * (gen + ara), SECENEK_Y)
		k.scale = Vector2.ZERO
		var tw := k.create_tween()
		tw.tween_interval(0.5 + 0.07 * i)
		tw.tween_property(k, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(0.5).timeout
	if benim != sira:
		return
	await get_tree().create_timer(Kelimeler.hemen(dert["duygu"]) + 0.3).timeout
	if benim != sira:
		return
	kilitli = false


func _biten_set() -> int:
	return int(OyunDurumu.veri.get("etkinlik", {}).get("duygu", 0))


func _kart(resim: String, boyut: Vector2) -> Button:
	var k := Button.new()
	k.size = boyut
	k.pivot_offset = boyut / 2.0
	var st := _stil(Color(1, 0.99, 0.95), 42, 7)
	for a in ["normal", "hover", "pressed", "focus", "disabled"]:
		k.add_theme_stylebox_override(a, st)
	var r := _resim(resim, boyut.x - 80.0)
	r.position = Vector2(40, 40)
	k.add_child(r)
	k.set_meta("ad", resim)
	k.pressed.connect(_secildi.bind(k))
	kutu.add_child(k)
	kartlar.append(k)
	return k


func _secildi(k: Button) -> void:
	if kilitli or k.disabled:
		return
	if k.get_meta("ad") == dert["resim"]:
		_dogru(k)
		return
	k.disabled = true
	OyunDurumu.zor_isaretle(dert["duygu"])
	SesYoneticisi.efekt("boing", 0.1, -6.0)
	var x := k.position.x
	var tw := k.create_tween()
	for i in 3:
		tw.tween_property(k, "position:x", x + 16.0, 0.05)
		tw.tween_property(k, "position:x", x - 16.0, 0.05)
	tw.tween_property(k, "position:x", x, 0.05)
	tw.parallel().tween_property(k, "modulate", Color(1, 1, 1, 0.35), 0.3)
	Kelimeler.hemen(dert["duygu"])


func _dogru(k: Button) -> void:
	var benim := sira
	kilitli = true
	SesYoneticisi.efekt("ding", 0.05)
	for d in kartlar:
		if d != k:
			d.create_tween().tween_property(d, "modulate:a", 0.0, 0.25)
	k.z_index = 1
	var hedef := PITIR_YERI + Vector2(PITIR_BOY, PITIR_BOY) / 2.0 - k.size / 2.0 + Vector2(0, 80)
	var tk := k.create_tween()
	tk.tween_property(k, "position", hedef, 0.35).set_trans(Tween.TRANS_SINE)
	tk.tween_property(k, "scale", Vector2(1.25, 1.25), 0.2)
	tk.tween_property(k, "modulate:a", 0.0, 0.3)
	await get_tree().create_timer(0.45).timeout
	if benim != sira:
		return
	_titremeyi_durdur()
	var care: String = dert["care"]
	Kelimeler.hemen(care)
	match care:
		"isik":
			zemin.create_tween().tween_property(zemin, "color", Color(1.0, 0.93, 0.68), 0.6)
		"nefes":
			_poz("goz_kapali")
			halka.visible = true
			halka.scale = Vector2(0.55, 0.55)
			var th := halka.create_tween()
			var tp := pitir_resmi.create_tween()
			for i in 2:
				th.tween_property(halka, "scale", Vector2.ONE, 1.1).set_trans(Tween.TRANS_SINE)
				th.tween_property(halka, "scale", Vector2(0.55, 0.55), 1.1).set_trans(Tween.TRANS_SINE)
				tp.tween_property(pitir_resmi, "scale", Vector2(1.06, 1.08), 1.1).set_trans(Tween.TRANS_SINE)
				tp.tween_property(pitir_resmi, "scale", Vector2.ONE, 1.1).set_trans(Tween.TRANS_SINE)
			zemin.create_tween().tween_property(zemin, "color", ZEMIN, 4.0)
			await get_tree().create_timer(4.5).timeout
			if benim != sira:
				return
			halka.visible = false
		"yatak":
			_poz("uyku")
		"saril":
			_poz("oksanma")
	if care not in ["isik", "nefes"]:
		zemin.create_tween().tween_property(zemin, "color", ZEMIN, 0.6)
	await get_tree().create_timer(1.3).timeout
	if benim != sira:
		return
	if care != "yatak":                               # uyuyan Pıtır uyanmaz; öbürlerinde yüzü güler
		_poz("sevinc")
		var tz := pitir_resmi.create_tween()
		tz.tween_property(pitir_resmi, "position:y", PITIR_YERI.y - 40.0, 0.15).set_ease(Tween.EASE_OUT)
		tz.tween_property(pitir_resmi, "position:y", PITIR_YERI.y, 0.2).set_ease(Tween.EASE_IN)
		SesYoneticisi.pitir_sesi("sevinc", 0.0)
		await get_tree().create_timer(Kelimeler.hemen("mutlu") + 0.2).timeout
		if benim != sira:
			return
	var y := yildizlar[tur_no]
	var ty := y.create_tween()
	ty.tween_property(y, "modulate", Color.WHITE, 0.15)
	ty.parallel().tween_property(y, "scale", Vector2(1.5, 1.5), 0.15)
	ty.tween_property(y, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("yildiz", 0.0, -8.0)
	await get_tree().create_timer(0.9).timeout
	if benim != sira:
		return
	tur_no += 1
	if tur_no < SET_TURU:
		_tur_basla()
		return
	OyunDurumu.etkinlik_say("duygu")
	get_tree().call_group("canlilik", "konfeti")
	_poz("alkis")
	await get_tree().create_timer(2.2).timeout
	if benim != sira:
		return
	tur_no = 0
	for s in yildizlar:
		s.modulate = Color(0.45, 0.3, 0.2, 0.22)
	_tur_basla()


func _titremeyi_durdur() -> void:
	if _titreme and _titreme.is_valid():
		_titreme.kill()
	pitir_resmi.rotation = 0.0


func _poz(ad: String) -> void:
	if _var("karakter/" + ad):
		pitir_resmi.texture = load("res://gorseller/karakter/%s.png" % ad)


func _var(yol: String) -> bool:
	return ResourceLoader.exists("res://gorseller/%s.png" % yol)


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
