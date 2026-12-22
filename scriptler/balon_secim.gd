extends PanelContainer
## Balon seçimi: balon düğmesine dokununca tepsinin üstünde kısa süre görünen şerit. Üç şekil, altı renk.
## Seçmek zorunlu değildir; seçilmezse balonlar sırayla değişir. Bir süre dokunulmazsa kendiliğinden kapanır.

signal secildi

const GORUNME_SN := 6.0
const HUCRE := 98.0

var balonlar
var kalan := 0.0
var sekil_dugme: Array[Button] = []
var renk_dugme: Array[Button] = []


func kur(b) -> void:
	balonlar = b
	var st := StyleBoxFlat.new()
	st.bg_color = Color(1, 0.93, 0.84, 0.97)
	st.border_color = Color(0.31, 0.11, 0.02)
	st.set_border_width_all(6)
	st.set_corner_radius_all(62)
	st.set_content_margin_all(12)
	add_theme_stylebox_override("panel", st)
	var sira := HBoxContainer.new()
	sira.add_theme_constant_override("separation", 8)
	add_child(sira)
	for i in balonlar.SEKILLER.size():
		var d := Button.new()
		d.icon = load("res://gorseller/balon/%s_cizgi.png" % balonlar.SEKILLER[i])
		d.expand_icon = true
		d.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		d.pressed.connect(_sec.bind(i, -1))
		sekil_dugme.append(d)
		sira.add_child(d)
	for i in balonlar.RENKLER.size():
		var d := Button.new()
		d.pressed.connect(_sec.bind(-1, i))
		renk_dugme.append(d)
		sira.add_child(d)
	for d in sekil_dugme + renk_dugme:
		d.custom_minimum_size = Vector2(HUCRE, HUCRE)
	reset_size()
	position = Vector2((1080.0 - get_combined_minimum_size().x) / 2.0, 1572)
	visible = false


func goster() -> void:
	kalan = GORUNME_SN
	_ciz()
	visible = true


func _sec(sekil: int, renk: int) -> void:
	kalan = GORUNME_SN
	SesYoneticisi.efekt("pop", 0.15)
	if renk != balonlar.renk:
		Kelimeler.soyle(balonlar.RENK_ADI[renk])
	elif sekil != balonlar.sekil:
		Kelimeler.soyle(balonlar.SEKIL_ADI[sekil])
	balonlar.sec(sekil, renk)
	_ciz()
	secildi.emit()


func _ciz() -> void:
	for i in sekil_dugme.size():
		_stil(sekil_dugme[i], Color(1, 0.99, 0.96), i == balonlar.sekil)
	for i in renk_dugme.size():
		_stil(renk_dugme[i], balonlar.RENKLER[i], i == balonlar.renk)


## Seçili olan yalnızca renkle değil, kalın çerçeveyle de belli olur.
func _stil(d: Button, zemin: Color, secili: bool) -> void:
	var st := StyleBoxFlat.new()
	st.bg_color = zemin
	st.border_color = Color(0.31, 0.11, 0.02) if secili else Color(0.31, 0.11, 0.02, 0.35)
	st.set_border_width_all(11 if secili else 4)
	st.set_corner_radius_all(49)
	st.set_content_margin_all(14)
	for ad in ["normal", "hover", "pressed", "focus"]:
		d.add_theme_stylebox_override(ad, st)


func _process(delta: float) -> void:
	if visible:
		if balonlar.sisen == null:
			kalan -= delta
		if kalan <= 0.0:
			visible = false
