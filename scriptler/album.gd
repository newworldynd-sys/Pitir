extends CanvasLayer
## Hatıra albümü: yalnızca birlikte yapılanları gösterir (en yeni başta).
## Kilitli boş yuva, yüzde, nadirlik ya da sayaç yoktur (GDD D03). Yazı yoktur.

signal acildi
signal kapandi

var dugme: TextureButton
var perde: ColorRect
var izgara: GridContainer
var bos_resim: TextureRect


func _ready() -> void:
	layer = 15
	dugme = _resim_dugme("res://gorseller/ikonlar/album.png", Vector2(28, 26), 110)
	dugme.pressed.connect(ac)
	add_child(dugme)
	perde = ColorRect.new()
	perde.color = Color(0.99, 0.9, 0.82)
	perde.size = Vector2(1080, 1920)
	add_child(perde)
	var kaydir := ScrollContainer.new()
	kaydir.position = Vector2(60, 200)
	kaydir.size = Vector2(960, 1660)
	kaydir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	perde.add_child(kaydir)
	izgara = GridContainer.new()
	izgara.columns = 3
	izgara.add_theme_constant_override("h_separation", 30)
	izgara.add_theme_constant_override("v_separation", 30)
	kaydir.add_child(izgara)
	bos_resim = TextureRect.new()      # henüz bir şey yoksa Pıtır bekler; "eksik" hissi verilmez
	bos_resim.texture = load("res://gorseller/karakter/dinliyor.png")
	bos_resim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE   # boyuttan önce: yoksa 1024'e büyür
	bos_resim.position = Vector2(190, 500)
	bos_resim.size = Vector2(700, 700)
	bos_resim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	perde.add_child(bos_resim)
	var kapat_dugme := _resim_dugme("res://gorseller/ikonlar/kapat.png", Vector2(24, 24), 130)   # sağ üst ebeveyn dişlisinin yeri
	kapat_dugme.pressed.connect(kapat)
	perde.add_child(kapat_dugme)
	perde.visible = false


func acik_mi() -> bool:
	return perde.visible


func ac() -> void:
	SesYoneticisi.efekt("tik", 0.05)
	for c in izgara.get_children():
		c.queue_free()
	var liste: Array = OyunDurumu.veri.get("uretimler", []).duplicate()
	liste.reverse()
	for u in liste.slice(0, 90):
		if typeof(u) == TYPE_DICTIONARY:
			izgara.add_child(_kart(u))
	bos_resim.visible = liste.is_empty()
	perde.visible = true
	dugme.visible = false
	acildi.emit()
	if not liste.is_empty():
		OyunDurumu.kozmetik_ac("tac")


func kapat() -> void:
	SesYoneticisi.efekt("tik", 0.05)
	perde.visible = false
	dugme.visible = true
	kapandi.emit()


func _kart(u: Dictionary) -> Control:
	var p := Button.new()
	p.custom_minimum_size = Vector2(296, 330)
	p.mouse_filter = Control.MOUSE_FILTER_PASS       # kaydırma kartın üstünden de çalışsın
	var st := StyleBoxFlat.new()
	st.bg_color = Color(1, 0.98, 0.94)
	st.border_color = Color(0.31, 0.11, 0.02)
	st.set_border_width_all(6)
	st.set_corner_radius_all(34)
	for ad in ["normal", "hover", "pressed", "focus"]:
		p.add_theme_stylebox_override(ad, st)
	var kok := Node2D.new()
	kok.position = Vector2(148, 165)
	p.add_child(kok)
	match u.get("tur", ""):
		"icecek":
			var r: Array = u.get("renk", [1, 1, 1])
			_resim(kok, "mutfak/bardak_sivi", Vector2.ZERO, 0.8, Color(r[0], r[1], r[2]))
			_resim(kok, "mutfak/bardak", Vector2.ZERO, 0.8)
		"cicek":
			var renkler: Array = load("res://scriptler/bahce.gd").RENKLER
			var renk: Color = renkler[posmod(int(u.get("renk", 0)), renkler.size())]
			_resim(kok, "bahce/saksi_dolgu", Vector2(0, 43), 0.75, renk)
			_resim(kok, "bahce/saksi_cizgi", Vector2(0, 43), 0.75)
			_resim(kok, "bahce/cicek", Vector2(0, -45), 0.75)
	p.pressed.connect(func():
		SesYoneticisi.efekt("ding", 0.1, -5.0)
		var tw := kok.create_tween()
		tw.tween_property(kok, "scale", Vector2(1.15, 1.15), 0.1)
		tw.tween_property(kok, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	return p


func _resim(kok: Node2D, ad: String, yer: Vector2, olcek: float, renk: Color = Color.WHITE) -> void:
	var s := Sprite2D.new()
	s.texture = load("res://gorseller/%s.png" % ad)
	s.position = yer
	s.scale = Vector2.ONE * olcek
	s.modulate = renk
	kok.add_child(s)


func _resim_dugme(yol: String, yer: Vector2, boyut: float) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = load(yol)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.position = yer
	b.size = Vector2(boyut, boyut)
	return b
