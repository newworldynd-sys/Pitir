extends CanvasLayer
## Gardrop: odada, Pıtır'ın önünde açılan alt panel. Dokun = giy, tekrar dokun = çıkar.
## Yalnızca açılmış kozmetikler görünür; kilit, soru işareti, sayı ya da fiyat yoktur (GDD D03).
## Kozmetikler oynayarak (hediye) ya da dükkândan yıldızla alınarak açılır; fiyat yalnız dükkânda görünür.
## Yeni bir kozmetik açılınca kısa bir hediye animasyonu da buradan oynar.

signal acildi
signal kapandi

@export var pitir_yolu: NodePath
const YUVA_SIRASI := ["sapka", "gozluk", "boyun"]
const SUTUN := 6
const HUCRE := 158.0
const ARA := 14

var pitir
var panel: PanelContainer
var izgara: GridContainer
var kapat_dugme: TextureButton
var hediye_kuyrugu: Array[String] = []
var hediye_oynuyor := false


## Giyilince söylenen kelime (kelimeler.gd anahtarı). Listede olmayan şapkalar "şapka" olarak söylenir.
const KELIME := {
	"gozluk_yuvarlak": "gozluk", "gozluk_yildiz": "gozluk", "atki": "atki", "papyon": "papyon",
	"tac": "tac", "kis_beresi": "bere", "kurbaga_sapka": "kurbaga", "can_tasma": "can",
	"gozluk_gunes": "gozluk", "gozluk_kalp": "gozluk",
}


func _ready() -> void:
	layer = 18
	pitir = get_node(pitir_yolu)
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _stil(Color(1, 0.93, 0.84, 0.97), 44, 18))
	add_child(panel)
	izgara = GridContainer.new()
	izgara.columns = SUTUN
	izgara.add_theme_constant_override("h_separation", ARA)
	izgara.add_theme_constant_override("v_separation", ARA)
	panel.add_child(izgara)
	kapat_dugme = TextureButton.new()
	kapat_dugme.texture_normal = load("res://gorseller/ikonlar/kapat.png")
	kapat_dugme.ignore_texture_size = true
	kapat_dugme.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	kapat_dugme.size = Vector2(130, 130)
	kapat_dugme.pressed.connect(kapat)
	add_child(kapat_dugme)
	panel.visible = false
	kapat_dugme.visible = false
	OyunDurumu.kozmetik_acildi.connect(_hediye)


func acik_mi() -> bool:
	return panel.visible


func ac() -> void:
	SesYoneticisi.efekt("tik", 0.05)
	_doldur()
	panel.visible = true
	kapat_dugme.visible = true
	acildi.emit()


func kapat() -> void:
	if not panel.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	panel.visible = false
	kapat_dugme.visible = false
	kapandi.emit()


func _doldur() -> void:
	for c in izgara.get_children():
		izgara.remove_child(c)
		c.queue_free()
	var acik: Array = OyunDurumu.veri["kozmetik_acik"]
	var adet := 0
	for yuva in YUVA_SIRASI:
		for ad in pitir.KOZMETIK:
			if pitir.KOZMETIK[ad][0] == yuva and ad in acik:
				izgara.add_child(_hucre(ad, yuva))
				adet += 1
	var sutun := mini(adet, SUTUN)
	var satir := ceili(adet / float(SUTUN))
	var boy := Vector2(sutun * HUCRE + (sutun - 1) * ARA + 48, satir * HUCRE + (satir - 1) * ARA + 48)
	panel.size = boy
	panel.position = Vector2((1080 - boy.x) / 2, 1896 - boy.y)
	kapat_dugme.position = Vector2(930, panel.position.y - 142)


func _hucre(ad: String, yuva: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(HUCRE, HUCRE)
	var giyili := OyunDurumu.giyilen(yuva) == ad
	var st := _stil(Color(0.78, 0.94, 0.76) if giyili else Color(1, 0.99, 0.96), 32, 6)
	st.set_border_width_all(9 if giyili else 5)     # giyili: hem renk hem kalın çerçeve
	for d in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(d, st)
	b.icon = load("res://gorseller/kozmetik/%s.png" % ad)
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.pressed.connect(_dokunuldu.bind(ad, yuva))
	return b


func _dokunuldu(ad: String, yuva: String) -> void:
	var cikar := OyunDurumu.giyilen(yuva) == ad
	OyunDurumu.giy(yuva, "" if cikar else ad)
	SesYoneticisi.efekt("pop", 0.12)
	if not cikar and KELIME.has(ad):
		Kelimeler.soyle(KELIME[ad])      # şapkalarda bu yoksa pitir.gd "şapka" der
	pitir.kozmetik_degisti(yuva, not cikar)
	_doldur()


func _stil(renk: Color, kose: int, ic: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = renk
	st.border_color = Color(0.31, 0.11, 0.02)
	st.set_border_width_all(6)
	st.set_corner_radius_all(kose)
	st.set_content_margin_all(ic + 6)
	return st


# --------------------------------------------------------------------- hediye

func _hediye(ad: String) -> void:
	hediye_kuyrugu.append(ad)
	if not hediye_oynuyor:
		_hediye_oynat()


func _hediye_oynat() -> void:
	hediye_oynuyor = true
	while not hediye_kuyrugu.is_empty():
		var ad: String = hediye_kuyrugu.pop_front()
		await get_tree().create_timer(0.9).timeout      # önce etkinliğin kendi sevinci
		var kok := Node2D.new()
		kok.position = Vector2(540, 560)
		kok.scale = Vector2.ZERO
		add_child(kok)
		for i in 8:
			var y := Sprite2D.new()
			y.texture = load("res://gorseller/efektler/yildiz.png")
			y.position = Vector2.from_angle(TAU * i / 8.0) * 230.0
			y.scale = Vector2.ONE * (0.55 if i % 2 == 0 else 0.35)
			kok.add_child(y)
		var s := Sprite2D.new()
		s.texture = load("res://gorseller/kozmetik/%s.png" % ad)
		s.scale = Vector2.ONE * 0.75 * 512.0 / s.texture.get_width()
		kok.add_child(s)
		SesYoneticisi.efekt("yildiz", 0.0, -2.0)
		var tw := kok.create_tween()
		tw.tween_property(kok, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_interval(1.0)
		# Pıtır'a doğru süzülüp kaybolur: "artık onun"
		var hedef: Vector2 = pitir.get_viewport().get_canvas_transform() * pitir.agiz_global() - offset
		tw.tween_property(kok, "position", hedef, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(kok, "scale", Vector2(0.1, 0.1), 0.5)
		await tw.finished
		kok.queue_free()
		if panel.visible:
			_doldur()
	hediye_oynuyor = false
