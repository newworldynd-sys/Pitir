extends Node2D
## Orman: saklanan hayvanlar, düşen yapraklar, dere ve mantarlar.
## Hayvanlar sırayla saklandıkları yerden çıkar; dokununca hoplar, sesi duyulur ve adı söylenir.
## Düşen yaprağa dokununca yakalanır ve yapraklar sayılır (bir, iki, üç...). Kaçan hayvan ya da
## yere düşen yaprak ceza değildir; süre, hedef, sayaç yoktur.

## [ad, çıktığı yer (oda pikseli), ölçek]
const HAYVANLAR := [
	["tavsan", Vector2(250, 1010), 0.5], ["sincap", Vector2(190, 560), 0.42], ["kus", Vector2(610, 330), 0.36],
	["kirpi", Vector2(930, 1340), 0.42], ["baykus", Vector2(930, 470), 0.42], ["kurbaga", Vector2(800, 960), 0.4],
]
const DERE := Rect2(640, 780, 440, 250)
const MANTARLAR := [Vector2(150, 850), Vector2(950, 1060), Vector2(915, 1130)]
const EN_COK_GORUNEN := 2
## Salyangoz çayırda çok yavaş gidip gelir (zıt anlamlar: tavşan hızlı, salyangoz yavaş).
const SALYANGOZ_YOLU := [Vector2(130, 1800), Vector2(400, 1830)]
const SALYANGOZ_BOY := 150.0
const SALYANGOZ_SN := 26.0                 # yolun bir ucundan öbürüne
const KALMA_SN := 7.0
const YAPRAK_ARA := Vector2(2.2, 4.5)

var ana
var pitir
var acik := false
var bocekler                # güneşe dokununca akşam ve ateş böcekleri
var agac                     # gün gün büyüyen elma ağacı (agac.gd)
var hayvanlar := []          # {"ad", "dugum": Sprite2D, "disarida": bool, "kalan": float}
var yapraklar: Array[Sprite2D] = []
var cikis_sayac := 1.5
var yaprak_sayac := 2.0
var yaprak_sayi := 0
var yaprak_an := -100.0
var salyangoz: Sprite2D
var salyangoz_t := 0.0
var salyangoz_yon := 1.0
var salyangoz_durdu := 0.0
var salyangoz_soz := 0
var tavsan_soz := 0


func _ready() -> void:
	for h in HAYVANLAR:
		var s := Sprite2D.new()
		var yol := "res://gorseller/orman/%s.png" % h[0]
		if ResourceLoader.exists(yol):
			s.texture = load(yol)
		s.position = h[1]
		s.offset = Vector2(0, -200)            # orijin ayakta: yerden büyüyerek çıkar
		s.scale = Vector2.ZERO
		s.set_meta("olcek", h[2])
		add_child(s)
		hayvanlar.append({"ad": h[0], "dugum": s, "disarida": false, "kalan": 0.0})
	if ResourceLoader.exists("res://gorseller/zit/salyangoz.png"):
		salyangoz = Sprite2D.new()
		salyangoz.texture = load("res://gorseller/zit/salyangoz.png")
		salyangoz.scale = Vector2.ONE * (SALYANGOZ_BOY / 512.0)
		salyangoz.offset = Vector2(0, -200)
		salyangoz.position = SALYANGOZ_YOLU[0]
		add_child(salyangoz)
	agac = preload("res://scriptler/agac.gd").new()
	agac.ana = ana
	agac.pitir = pitir
	add_child(agac)
	bocekler = preload("res://scriptler/ates_bocegi.gd").new()
	bocekler.ana = ana
	bocekler.pitir = pitir
	add_child(bocekler)


func girildi() -> void:
	acik = true
	agac.girildi()
	cikis_sayac = 1.2
	yaprak_sayac = 2.5


## Telefon sallandı (egim.gd): ağaç sallanır, elması varsa düşer; bir yaprak da iner.
func sallandi() -> void:
	agac.dokun()
	yaprak_sayac = 0.0


func cikildi() -> void:
	acik = false
	agac.cikildi()
	for h in hayvanlar:
		if h["disarida"]:
			_sakla(h)
	for y in yapraklar:
		y.queue_free()
	yapraklar.clear()


func _process(delta: float) -> void:
	if not acik:
		return
	_salyangozu_yurut(delta)
	cikis_sayac -= delta
	if cikis_sayac <= 0.0:
		cikis_sayac = randf_range(2.5, 4.5)
		var saklananlar: Array = hayvanlar.filter(func(h): return not h["disarida"] and h["dugum"].texture != null)
		if not saklananlar.is_empty() and hayvanlar.filter(func(h): return h["disarida"]).size() < EN_COK_GORUNEN:
			_cikar(saklananlar.pick_random())
	for h in hayvanlar:
		if h["disarida"]:
			h["kalan"] -= delta
			if h["kalan"] <= 0.0:
				_sakla(h)
	yaprak_sayac -= delta
	if yaprak_sayac <= 0.0:
		yaprak_sayac = randf_range(YAPRAK_ARA.x, YAPRAK_ARA.y)
		_yaprak_dusur()


func _cikar(h: Dictionary) -> void:
	h["disarida"] = true
	h["kalan"] = KALMA_SN
	var s: Sprite2D = h["dugum"]
	var o: float = s.get_meta("olcek")
	s.create_tween().tween_property(s, "scale", Vector2.ONE * o, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("yaprak", 0.2, -10.0)


func _sakla(h: Dictionary) -> void:
	h["disarida"] = false
	var s: Sprite2D = h["dugum"]
	s.create_tween().tween_property(s, "scale", Vector2.ZERO, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


func _salyangozu_yurut(delta: float) -> void:
	if salyangoz == null:
		return
	if salyangoz_durdu > 0.0:
		salyangoz_durdu -= delta
		return
	salyangoz_t += salyangoz_yon * delta / SALYANGOZ_SN
	if salyangoz_t >= 1.0 or salyangoz_t <= 0.0:
		salyangoz_t = clampf(salyangoz_t, 0.0, 1.0)
		salyangoz_yon = -salyangoz_yon
	salyangoz.flip_h = salyangoz_yon < 0.0           # resim sağa bakar
	salyangoz.position = SALYANGOZ_YOLU[0].lerp(SALYANGOZ_YOLU[1], salyangoz_t)


## Salyangoz kabuğuna büzülür, biraz durur; adı ve "yavaş" sırayla söylenir.
func salyangoza_dokun() -> void:
	salyangoz_durdu = 1.6
	var o := SALYANGOZ_BOY / 512.0
	var tw := salyangoz.create_tween()
	tw.tween_property(salyangoz, "scale", Vector2(o * 0.78, o * 0.9), 0.15).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(0.8)
	tw.tween_property(salyangoz, "scale", Vector2.ONE * o, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("pop", 0.15, -6.0)
	Kelimeler.soyle(["salyangoz", "yavas"][salyangoz_soz % 2], 0.2)
	salyangoz_soz += 1
	if pitir.durum == pitir.Durum.DINLIYOR or pitir.durum == pitir.Durum.TEPKI:
		pitir.ilgilen()


## Tavşan her ikinci dokunuşta hızla bir koşu atıp döner; "hızlı" söylenir.
func _tavsan_kossun(h: Dictionary) -> void:
	h["kalan"] = 4.0
	var s: Sprite2D = h["dugum"]
	var x := s.position.x
	var tw := s.create_tween()
	tw.tween_property(s, "position:x", x + 520.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func(): s.flip_h = not s.flip_h)
	tw.tween_property(s, "position:x", x, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func(): s.flip_h = not s.flip_h)
	SesYoneticisi.efekt_ya("vuu", "pop", 0.05, -4.0)
	Kelimeler.soyle("hizli", 0.3)
	if pitir.durum == pitir.Durum.DINLIYOR or pitir.durum == pitir.Durum.TEPKI:
		pitir.ilgilen()


func _hayvana_dokun(h: Dictionary) -> void:
	if h["ad"] == "tavsan":
		tavsan_soz += 1
		if tavsan_soz % 2 == 0 and Kelimeler.sesi_var("hizli"):
			_tavsan_kossun(h)
			return
	h["kalan"] = 3.5
	var s: Sprite2D = h["dugum"]
	var o: float = s.get_meta("olcek")
	var y := s.position.y
	var tw := s.create_tween()
	tw.tween_property(s, "position:y", y - 55.0, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(s, "scale", Vector2(o * 0.92, o * 1.1), 0.14)
	tw.tween_property(s, "position:y", y, 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(s, "scale", Vector2.ONE * o, 0.2)
	var ses := SesYoneticisi.efekt_ya("hayvan_" + h["ad"], "pop", 0.08)
	Kelimeler.soyle(h["ad"], ses.stream.get_length() + 0.2 if ses and ses.stream else 0.7)    # önce hayvanın sesi, sonra adı
	if pitir.durum == pitir.Durum.DINLIYOR or pitir.durum == pitir.Durum.TEPKI:
		pitir.ilgilen()


func _yaprak_dusur() -> void:
	if yapraklar.size() >= 4:
		return
	var s := Sprite2D.new()
	s.texture = load("res://gorseller/efektler/yaprak.png")
	s.scale = Vector2.ONE * 0.9
	s.modulate = [Color(1.0, 0.72, 0.25), Color(0.95, 0.5, 0.25), Color(0.75, 0.82, 0.3)].pick_random()
	var x := randf_range(140.0, 940.0)
	s.position = Vector2(x, 180.0)
	add_child(s)
	yapraklar.append(s)
	var sure := randf_range(5.0, 6.5)
	var dus := func(t: float):
		s.position = Vector2(x + sin(t * 9.0) * 70.0, lerpf(180.0, 1560.0, t))
		s.rotation = sin(t * 9.0) * 0.5
	var tw := s.create_tween()
	tw.tween_method(dus, 0.0, 1.0, sure)
	tw.tween_property(s, "modulate:a", 0.0, 0.6)
	tw.tween_callback(func():
		yapraklar.erase(s)
		s.queue_free())


func _yapragi_yakala(s: Sprite2D) -> void:
	yapraklar.erase(s)
	var an := Time.get_ticks_msec() / 1000.0          # art arda yakalananlar sayılır
	yaprak_sayi = yaprak_sayi + 1 if an - yaprak_an < 8.0 else 1
	yaprak_an = an
	SesYoneticisi.efekt("pop", 0.2, -3.0)
	if yaprak_sayi <= Kelimeler.SAYILAR.size():
		Kelimeler.say(yaprak_sayi)
	else:
		Kelimeler.soyle("yaprak", 0.1)
	var tw := create_tween()
	tw.tween_property(s, "scale", Vector2.ONE * 1.6, 0.12)
	tw.parallel().tween_property(s, "modulate:a", 0.0, 0.2)
	tw.tween_callback(s.queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if not acik or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p := to_local(get_canvas_transform().affine_inverse() * event.position)
	for s in yapraklar:
		if p.distance_to(s.position) < 95.0:
			get_viewport().set_input_as_handled()
			_yapragi_yakala(s)
			return
	for h in hayvanlar:
		var d: Sprite2D = h["dugum"]
		if h["disarida"] and p.distance_to(d.position + Vector2(0, -200.0 * d.get_meta("olcek"))) < 260.0 * d.get_meta("olcek"):
			get_viewport().set_input_as_handled()
			_hayvana_dokun(h)
			return
	if salyangoz and p.distance_to(salyangoz.position + Vector2(0, -60)) < 100.0:
		get_viewport().set_input_as_handled()
		salyangoza_dokun()
		return
	for m in MANTARLAR:
		if p.distance_to(m) < 75.0:
			get_viewport().set_input_as_handled()
			SesYoneticisi.efekt("boing", 0.2, -4.0)
			Kelimeler.soyle("mantar", 0.2)
			return
	if DERE.has_point(p):
		get_viewport().set_input_as_handled()
		SesYoneticisi.efekt("su", 0.15, -5.0)
		Kelimeler.soyle("su", 0.5)
