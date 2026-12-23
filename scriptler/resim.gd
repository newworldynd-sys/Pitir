extends CanvasLayer
## "Resim yap": parmakla boyama tuvali. Renk balonuna dokununca renk seçilir ve adı söylenir;
## damgaya (yıldız, kalp, çiçek, kelebek) dokununca damga seçilir ve adı söylenir, tuvale her dokunuş bir damga basar.
## Sabun tuvali temizler. Doğru ya da yanlış yoktur. Tuval kapanınca resmin küçük bir kopyası cihazda saklanır
## (user://cizim.png, yalnız son resim) ve yatak odasındaki şövalede durur (sovale.gd).

signal acildi
signal kapandi
signal resim_saklandi

const SAHNE := Vector2(1080, 1920)
const TASMA := Vector2(900, 900)
const ZEMIN := Color(0.99, 0.9, 0.84)
const CIZGI := Color(0.31, 0.11, 0.02)
const TUVAL := Rect2(50, 300, 980, 1130)
const R := preload("res://scriptler/kelime_resmi.gd")
const RENK_SIRASI := ["kirmizi", "turuncu", "sari", "yesil", "mavi", "mor", "pembe"]
const DAMGALAR := ["yildiz", "kalp", "cicek", "kelebek"]
## Boyama sayfaları (gorseller/boyama, araclar/boyama_uret.py üretir); "" boş kâğıttır. Ad aynı zamanda kelimedir.
const SAYFALAR := ["", "ordek", "kelebek", "elma", "tavsan", "baykus", "kus", "kurbaga", "sincap", "agac", "hediye"]
const SAYFA_BOYU := 900.0
const KALEM := 26.0
const BUYUTME := {"cicek": 1.7}       # görselinde boşluk payı büyük olanlar
const NOKTA_ARASI := 7.0
const EN_COK := 420                  # tuvaldeki çizgi + damga sayısı; aşılınca en eskiler silinir
const CIZIM_YOLU := "user://cizim.png"
const KUCULTME := 0.4                # saklanan kopyanın tuvale oranı

var dugme: Button
var kok: Control
var pitir_resmi: TextureRect
var cizim: Control
var secenekler := {}                 # ad -> düğme
var secili := "kirmizi"
var cizgi: Line2D
var ciziyor := false
var sayildi := false
var degisti := false                 # son saklamadan beri tuvale bir şey eklendi
var sayfa := 0
var sayfa_resmi: TextureRect
var sayfa_onizleme: TextureRect


func _ready() -> void:
	layer = 16
	dugme = Button.new()
	dugme.position = Vector2(24, 434)
	dugme.size = Vector2(124, 124)
	var st := _stil(Color(1, 0.96, 0.88, 0.95), 62, 6)
	for ad in ["normal", "hover", "pressed", "focus"]:
		dugme.add_theme_stylebox_override(ad, st)
	var ikon := _resim("ikonlar/boya", 92.0)
	ikon.position = Vector2(16, 16)
	dugme.add_child(ikon)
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

	pitir_resmi = _resim("karakter/merak_yana", 290.0)
	pitir_resmi.position = Vector2(395, 20)
	pitir_resmi.pivot_offset = Vector2(145, 280)
	kok.add_child(pitir_resmi)

	var kagit := Panel.new()
	kagit.position = TUVAL.position
	kagit.size = TUVAL.size
	kagit.add_theme_stylebox_override("panel", _stil(Color(1, 1, 0.98), 30, 0))
	kagit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(kagit)
	cizim = Control.new()
	cizim.position = TUVAL.position
	cizim.size = TUVAL.size
	cizim.clip_contents = true
	cizim.gui_input.connect(_tuval_girdi)
	kok.add_child(cizim)
	sayfa_resmi = TextureRect.new()          # boyama sayfasının çizgileri boyanın üstünde durur
	sayfa_resmi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sayfa_resmi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sayfa_resmi.size = Vector2(SAYFA_BOYU, SAYFA_BOYU)
	sayfa_resmi.position = TUVAL.position + (TUVAL.size - sayfa_resmi.size) / 2.0
	sayfa_resmi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(sayfa_resmi)
	var cerceve := Panel.new()               # köşelerden taşan çizgiyi örter
	cerceve.position = TUVAL.position - Vector2(8, 8)
	cerceve.size = TUVAL.size + Vector2(16, 16)
	var cs := _stil(Color(0, 0, 0, 0), 38, 10)
	cs.shadow_size = 0
	cerceve.add_theme_stylebox_override("panel", cs)
	cerceve.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(cerceve)

	var gen := 132.0
	for i in RENK_SIRASI.size():
		var ad: String = RENK_SIRASI[i]
		_secenek(ad, R.yap(ad, gen), Vector2(540 - RENK_SIRASI.size() * gen / 2.0 + i * gen, 1470), gen)
	gen = 150.0
	for i in DAMGALAR.size():
		var ad: String = DAMGALAR[i]
		_secenek(ad, R.yap(ad, (gen - 26.0) * BUYUTME.get(ad, 1.0)), Vector2(36 + i * (gen + 12.0), 1670), gen)
	var kagit_dugme := Panel.new()           # sıradaki boyama sayfasını gösteren küçük kâğıt
	kagit_dugme.size = Vector2(126, 150)
	var ks := _stil(Color(1, 1, 0.98), 14, 5)
	kagit_dugme.add_theme_stylebox_override("panel", ks)
	kagit_dugme.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sayfa_onizleme = _resim("efektler/yildiz", 110.0)
	sayfa_onizleme.position = Vector2(8, 20)
	kagit_dugme.add_child(sayfa_onizleme)
	var sayfa_dugme := _dugme(kagit_dugme, Vector2(700, 1670), gen)
	sayfa_dugme.pressed.connect(_sayfa_cevir)
	_sayfayi_goster()
	var sabun := _dugme(_resim("banyo/sabun", 140.0), Vector2(880, 1670), gen)
	sabun.pressed.connect(_temizle)
	_sec("kirmizi", false)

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
	kok.visible = true
	kok.modulate.a = 0.0
	kok.create_tween().tween_property(kok, "modulate:a", 1.0, 0.2)
	dugme.visible = false
	sayildi = false
	acildi.emit()


func kapat() -> void:
	if not kok.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	ciziyor = false
	Kelimeler.sus()
	_resmi_sakla()
	kok.visible = false
	dugme.visible = true
	OyunDurumu.kaydet()
	kapandi.emit()


## Tuvaldeki resmi şeffaf zeminli küçük bir görsele çizer ve saklar. Boş tuval eski resmin üstüne yazmaz.
func _resmi_sakla() -> void:
	if not degisti or cizim.get_child_count() == 0 or DisplayServer.get_name() == "headless":
		return
	degisti = false
	var vp := SubViewport.new()
	vp.size = Vector2i(TUVAL.size * KUCULTME)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var kopya := Node2D.new()
	kopya.scale = Vector2.ONE * KUCULTME
	vp.add_child(kopya)
	for c in cizim.get_children():
		var k := c.duplicate()
		if k is Control:
			k.scale = Vector2.ONE            # basılırken büyüyen damga tam boyuyla çıksın
		kopya.add_child(k)
	if sayfa_resmi.texture:
		var cizgi_kopya: TextureRect = sayfa_resmi.duplicate()
		cizgi_kopya.position = sayfa_resmi.position - TUVAL.position
		cizgi_kopya.modulate.a = 1.0
		kopya.add_child(cizgi_kopya)
	add_child(vp)
	await RenderingServer.frame_post_draw
	var im: Image = vp.get_texture().get_image()
	vp.queue_free()
	if im == null or im.is_invisible():
		return
	im.save_png(CIZIM_YOLU)
	resim_saklandi.emit()


func _secenek(ad: String, icerik: Control, yer: Vector2, boyut: float) -> void:
	var b := _dugme(icerik, yer, boyut)
	b.pressed.connect(_sec.bind(ad, true))
	secenekler[ad] = b


func _dugme(icerik: Control, yer: Vector2, boyut: float) -> Button:
	var b := Button.new()
	b.position = yer
	b.size = Vector2(boyut, boyut)
	b.pivot_offset = b.size / 2.0
	for a in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(a, StyleBoxEmpty.new())
	icerik.position = (b.size - icerik.size) / 2.0
	b.add_child(icerik)
	kok.add_child(b)
	return b


func _sec(ad: String, sesli: bool) -> void:
	secili = ad
	for a in secenekler:
		var b: Button = secenekler[a]
		var hedef := Vector2(1.28, 1.28) if a == ad else Vector2(0.92, 0.92)
		b.z_index = 1 if a == ad else 0
		b.create_tween().tween_property(b, "scale", hedef, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if sesli:
		SesYoneticisi.efekt("pop", 0.1, -6.0)
		Kelimeler.hemen(ad)
		_zipla()


func _tuval_girdi(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if DAMGALAR.has(secili):
				_damga(event.position)
			else:
				_cizgi_basla(event.position)
		else:
			ciziyor = false
	elif event is InputEventMouseMotion and ciziyor and cizgi != null:
		if cizgi.get_point_position(cizgi.get_point_count() - 1).distance_to(event.position) >= NOKTA_ARASI:
			cizgi.add_point(event.position)


func _cizgi_basla(yer: Vector2) -> void:
	cizgi = Line2D.new()
	cizgi.width = KALEM
	cizgi.default_color = R.RENK[secili]
	cizgi.begin_cap_mode = Line2D.LINE_CAP_ROUND
	cizgi.end_cap_mode = Line2D.LINE_CAP_ROUND
	cizgi.joint_mode = Line2D.LINE_JOINT_ROUND
	cizgi.add_point(yer)
	cizgi.add_point(yer + Vector2(0.5, 0.5))          # tek dokunuş da nokta bıraksın
	cizim.add_child(cizgi)
	ciziyor = true
	_eklendi()


func _damga(yer: Vector2) -> void:
	var boyut: float = randf_range(130.0, 190.0) * BUYUTME.get(secili, 1.0)
	var d := R.yap(secili, boyut)
	d.position = yer - Vector2(boyut, boyut) / 2.0
	d.pivot_offset = Vector2(boyut, boyut) / 2.0
	d.rotation = randf_range(-0.35, 0.35)
	d.scale = Vector2.ZERO
	cizim.add_child(d)
	d.create_tween().tween_property(d, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("pop", 0.12, -5.0)
	_eklendi()


func _eklendi() -> void:
	degisti = true
	if not sayildi:
		sayildi = true
		OyunDurumu.etkinlik_say("resim")
	while cizim.get_child_count() > EN_COK:
		var eski := cizim.get_child(0)
		cizim.remove_child(eski)
		eski.queue_free()


## Sıradaki boyama sayfasına geçer: kâğıt değişir, eski boya silinir, sayfanın adı söylenir.
func _sayfa_cevir() -> void:
	sayfa = (sayfa + 1) % SAYFALAR.size()
	ciziyor = false
	cizgi = null
	for c in cizim.get_children():
		c.queue_free()
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	_sayfayi_goster()
	sayfa_resmi.modulate.a = 0.0
	sayfa_resmi.create_tween().tween_property(sayfa_resmi, "modulate:a", 1.0, 0.25)
	if SAYFALAR[sayfa] != "":
		Kelimeler.hemen(SAYFALAR[sayfa])
		_zipla()


func _sayfayi_goster() -> void:
	var ad: String = SAYFALAR[sayfa]
	sayfa_resmi.texture = load("res://gorseller/boyama/%s.png" % ad) if ad != "" else null
	var sonraki: String = SAYFALAR[(sayfa + 1) % SAYFALAR.size()]
	sayfa_onizleme.texture = load("res://gorseller/boyama/%s.png" % sonraki) if sonraki != "" else null


func _temizle() -> void:
	if cizim.get_child_count() == 0:
		return
	ciziyor = false
	cizgi = null
	SesYoneticisi.efekt("kopuk", 0.05)
	Kelimeler.hemen("sabun")
	for c in cizim.get_children():
		var tw := c.create_tween()
		tw.tween_property(c, "modulate:a", 0.0, 0.35)
		tw.tween_callback(c.queue_free)
	pitir_resmi.texture = load("res://gorseller/karakter/sevinc.png")
	_zipla()
	await get_tree().create_timer(1.2).timeout
	pitir_resmi.texture = load("res://gorseller/karakter/merak_yana.png")


func _zipla() -> void:
	var tw := pitir_resmi.create_tween()
	tw.tween_property(pitir_resmi, "position:y", -5.0, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(pitir_resmi, "position:y", 20.0, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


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
