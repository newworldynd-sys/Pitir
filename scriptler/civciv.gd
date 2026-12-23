extends Node2D
## Bahçedeki yuva: yumurta gün gün değişir. Oyun her yeni takvim gününde açıldığında bir aşama ilerler
## (yumurta, çatlak yumurta, civciv, tavuk); dört günde tamamlanır, geri dönmez, hiçbir şey kaybolmaz.
## Tavuk olduktan sonra her yeni gün yuvada bir yumurta durur; dokununca tavuğun yanına bir civciv çıkar
## (en çok CIVCIV_SAYISI). Dokununca hoplar, sesi duyulur ve adı söylenir. Süre, hedef, ceza yoktur.

const TABAN := Vector2(285, 1005)          # oda pikseli: yuvanın dibi (salıncağın altı)
const BOY := [200.0, 200.0, 210.0, 250.0]  # aşamanın odadaki boyu
const GORSEL := ["yumurta", "yumurta_catlak", "civciv", "tavuk"]
const KELIME := ["yumurta", "yumurta", "civciv", "tavuk"]
const SON := 4
const CIVCIV_SAYISI := 3
const DOKU := "res://gorseller/civciv/%s.png"

var ana
var pitir
var govde: Sprite2D
var yuva: Sprite2D               # tavuk aşamasında: günün yumurtası
var yavrular: Array[Sprite2D] = []
var asama := 1
var yavru := 0                   # tavuğun yanındaki civcivler
var yumurta := false             # bugünün yumurtası yuvada
var buyudu := false
var sayiyor := false


func _ready() -> void:
	yuva = _sprite(TABAN + Vector2(-150, 30), 150.0)
	govde = _sprite(TABAN, BOY[0])
	gunu_isle()
	OyunDurumu.sifirlandi.connect(func(): gunu_isle())


func _sprite(yer: Vector2, boy: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.position = yer
	s.offset = Vector2(0, -256)
	s.scale = Vector2.ONE * (boy / 512.0)
	s.set_meta("olcek", boy / 512.0)
	add_child(s)
	return s


## Kayıttaki günü bugünle karşılaştırır; yeni günse bir aşama ilerler, tavuksa yuvaya yumurta gelir.
func gunu_isle(bugun: String = "") -> void:
	if bugun == "":
		bugun = Time.get_date_string_from_system()
	var k: Dictionary = OyunDurumu.veri.get("civciv", {})
	if k.is_empty():
		k = {"asama": 1, "gun": bugun, "yavru": 0, "yumurta": false}
	elif str(k.get("gun", "")) != bugun:
		k["gun"] = bugun
		if int(k["asama"]) < SON:
			k["asama"] = int(k["asama"]) + 1
			buyudu = true
		else:
			k["yumurta"] = int(k.get("yavru", 0)) < CIVCIV_SAYISI
	asama = clampi(int(k.get("asama", 1)), 1, SON)
	yavru = clampi(int(k.get("yavru", 0)), 0, CIVCIV_SAYISI)
	yumurta = bool(k.get("yumurta", false)) and asama >= SON
	OyunDurumu.veri["civciv"] = k
	OyunDurumu.kaydet()
	_ciz()


func _doku(ad: String) -> Texture2D:
	return load(DOKU % ad) if ResourceLoader.exists(DOKU % ad) else null


func _ciz() -> void:
	govde.texture = _doku(GORSEL[asama - 1])
	var o: float = BOY[asama - 1] / 512.0
	govde.scale = Vector2.ONE * o
	govde.set_meta("olcek", o)
	yuva.texture = _doku("yumurta")
	yuva.visible = yumurta
	while yavrular.size() > yavru:
		yavrular.pop_back().queue_free()
	while yavrular.size() < yavru:
		var s := _sprite(TABAN + Vector2(-70.0 - 62.0 * yavrular.size(), 55.0 + 12.0 * (yavrular.size() % 2)), 95.0)
		s.texture = _doku("civciv")
		s.region_enabled = false
		yavrular.append(s)


func girildi() -> void:
	gunu_isle()
	if not buyudu:
		return
	buyudu = false
	var o: float = govde.get_meta("olcek")
	govde.scale = Vector2.ONE * o * 0.6
	var tw := govde.create_tween()
	tw.tween_interval(0.9)
	tw.tween_callback(func():
		SesYoneticisi.efekt("yildiz", 0.0, -4.0)
		SesYoneticisi.efekt_ya("vik", "pop", 0.2, -4.0)
		Kelimeler.soyle(KELIME[asama - 1]))
	tw.tween_property(govde, "scale", Vector2.ONE * o, 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _yakin(s: Sprite2D, p: Vector2) -> bool:
	var boy: float = 512.0 * s.get_meta("olcek")
	return s.visible and p.distance_to(s.position + Vector2(0, -boy * 0.42)) < boy * 0.5


func _unhandled_input(event: InputEvent) -> void:
	if ana == null or ana.gecis or ana.odalar[ana.oda] != get_parent():
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p: Vector2 = get_parent().to_local(get_canvas_transform().affine_inverse() * event.position)
	if yumurta and _yakin(yuva, p):
		get_viewport().set_input_as_handled()
		yumurtaya_dokun()
		return
	for s in yavrular:
		if _yakin(s, p):
			get_viewport().set_input_as_handled()
			_hopla(s)
			SesYoneticisi.efekt_ya("vik", "pop", 0.25, -5.0)
			Kelimeler.soyle("civciv", 0.2)
			return
	if _yakin(govde, p):
		get_viewport().set_input_as_handled()
		dokun()


func dokun() -> void:
	if asama <= 2:                              # yumurta sallanır
		var tw := govde.create_tween()
		for r in [0.12, -0.12, 0.08, -0.05, 0.0]:
			tw.tween_property(govde, "rotation", r, 0.07)
		SesYoneticisi.efekt("tik", 0.2, -2.0)
		if asama == 2:
			SesYoneticisi.efekt_ya("vik", "pop", 0.25, -8.0)
	elif asama >= SON and yavru >= 2 and not sayiyor:
		civcivleri_say()                         # tavuk yavrularını sayar: bir, iki, üç
		return
	else:
		_hopla(govde)
		SesYoneticisi.efekt_ya("vik", "pop", 0.25 if asama == 3 else 0.05, -4.0)
	Kelimeler.soyle(KELIME[asama - 1], 0.25)
	if pitir and pitir.durum == pitir.Durum.DINLIYOR:
		pitir.ilgilen()


## Civcivler sırayla hoplar, her biri sayılır.
func civcivleri_say() -> void:
	sayiyor = true
	_hopla(govde)
	SesYoneticisi.efekt_ya("vik", "pop", 0.05, -4.0)
	for i in yavrular.size():
		await get_tree().create_timer(0.75 if i > 0 else 0.5).timeout
		if not is_inside_tree() or i >= yavrular.size():
			break
		_hopla(yavrular[i])
		SesYoneticisi.efekt_ya("vik", "pop", 0.25, -7.0)
		Kelimeler.say(i + 1)
	sayiyor = false


## Günün yumurtası: çatlar, içinden çıkan civciv tavuğun yanına gider.
func yumurtaya_dokun() -> void:
	if not yumurta:
		return
	yumurta = false
	yavru = mini(yavru + 1, CIVCIV_SAYISI)
	var k: Dictionary = OyunDurumu.veri.get("civciv", {})
	k["yumurta"] = false
	k["yavru"] = yavru
	OyunDurumu.veri["civciv"] = k
	OyunDurumu.etkinlik_say("civciv")
	OyunDurumu.kaydet()
	var tw := yuva.create_tween()
	for r in [0.14, -0.14, 0.1, -0.1, 0.0]:
		tw.tween_property(yuva, "rotation", r, 0.07)
	tw.tween_callback(func():
		yuva.texture = _doku("yumurta_catlak")
		SesYoneticisi.efekt("pop", 0.1, -3.0))
	tw.tween_interval(0.5)
	tw.tween_callback(func():
		SesYoneticisi.efekt_ya("vik", "pop", 0.25, -3.0)
		_ciz()
		_hopla(yavrular.back())
		Kelimeler.soyle("civciv", 0.2)
		if pitir:
			pitir.sevin("civciv"))


func _hopla(s: Sprite2D) -> void:
	var o: float = s.get_meta("olcek")
	var y := s.position.y
	var tw := s.create_tween()
	tw.tween_property(s, "position:y", y - 46.0, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(s, "scale", Vector2(o * 0.92, o * 1.1), 0.14)
	tw.tween_property(s, "position:y", y, 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(s, "scale", Vector2.ONE * o, 0.2)
