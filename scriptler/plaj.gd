extends Node2D
## Plaj: denizden zıplayan balık, kıyıda yan yan yürüyen yengeç, kayaya konan martı, kumda deniz yıldızı,
## toplanan deniz kabukları ve kovayla yapılan kum kalesi.
## - Canlıya dokununca hoplar ve adı söylenir.
## - Kabuğa dokununca kovaya girer; kabuklar sayılır (bir, iki, üç...). Hepsi toplanınca yenileri kıyıya vurur.
## - Kovaya dokununca kumdan bir kule çıkar ve kuleler sayılır; beşinci kulede kale tamamdır,
##   kovaya bir daha dokununca kum düzlenir ve yeniden yapılır.
## - Boş kuma dokununca bir pati izi kalır. İzler kaydedilir: oyun kapanıp açılsa da kumdadır; en çok
##   IZ_SAYISI iz durur, yenisi gelince en eskisi silinir.
## - Deniz topu kumda durur: dokununca yuvarlanır, telefon eğilince eğildiği yana yuvarlanır (egim.gd).
##   Telefon sallanınca balık zıplar.
## Süre, hedef, ceza yoktur.

## Oda pikseli (1080x1920). Arka plana göre ayarlanır.
const DENIZ := Rect2(110, 660, 970, 240)            # balığın zıpladığı, dokununca "deniz" denen şerit
const KIYI_Y := 965.0                               # yengecin yürüdüğü çizgi (köpük hattı)
const YENGEC_X := Vector2(190, 700)
const MARTI_YERI := Vector2(985, 815)               # sağdaki büyük kayanın üstü
const YILDIZ_YERI := Vector2(930, 1150)
## Pıtır halının ortasında durur ve ortayı kapatır; kova ve kuleler halının önündeki kum şeridindedir.
const KOVA_YERI := Vector2(140, 1895)
const KULE_BAS := Vector2(320, 1895)
const KULE_ARA := 128.0
const KABUK_YERLERI := [Vector2(140, 1070), Vector2(240, 1190), Vector2(850, 1030), Vector2(985, 1320), Vector2(85, 1340)]
const KULE_SAYISI := 5
const DOKU := "res://gorseller/plaj/%s.png"
const KUM_UST := 1000.0                             # bunun altı kum
const HALI := [Vector2(540, 1525), Vector2(545, 300)]   # merkez, yarıçaplar: halıya iz basılmaz
const TOP_Y := 1700.0                               # topun yuvarlandığı çizgi (Pıtır'ın önü)
const TOP_X := Vector2(75, 1005)
const TOP_YARICAP := 62.0
const TOP_IVME := 1500.0
const IZ_SAYISI := 24
const IZ_RENGI := Color(0.72, 0.5, 0.26, 0.55)

const DENIZALTI_YERI := Vector2(400, 750)

var denizalti: Sprite2D
var ana
var pitir
var acik := false
var balik: Sprite2D
var balik_sayac := 2.0
var balik_havada := false
var yengec: Sprite2D
var yengec_yon := 1.0
var yengec_dur := 0.0
var marti: Sprite2D
var marti_var := false
var marti_sayac := 4.0
var yildiz: Sprite2D
var kova: Sprite2D
var kuleler: Array[Sprite2D] = []
var kabuklar: Array[Sprite2D] = []
var kabuk_sayi := 0
var dalga_bekliyor := false     # kale kutlaması sürerken kova dinlemez
var iz_kok: Node2D
var top: Sprite2D
var top_hiz := 0.0
var iz_dokusu: Texture2D


func _ready() -> void:
	iz_dokusu = _pati()
	iz_kok = Node2D.new()
	add_child(iz_kok)
	izleri_yukle()
	OyunDurumu.sifirlandi.connect(izleri_yukle)
	balik = _sprite("balik", Vector2(540, DENIZ.end.y), 0.34)
	balik.visible = false
	marti = _sprite("marti", MARTI_YERI, 0.4)
	marti.scale = Vector2.ZERO
	yildiz = _sprite("deniz_yildizi", YILDIZ_YERI, 0.34)
	yengec = _sprite("yengec", Vector2(YENGEC_X.x, KIYI_Y), 0.34)
	denizalti = Sprite2D.new()                 # "Dalış" oyununu açar
	denizalti.texture = load("res://gorseller/dalis/denizalti.png")
	denizalti.position = DENIZALTI_YERI
	denizalti.scale = Vector2.ONE * 0.42
	add_child(denizalti)
	kova = _sprite("kova", KOVA_YERI, 0.42)
	top = Sprite2D.new()
	top.texture = load("res://gorseller/bahce/top.png")
	top.position = Vector2(900, TOP_Y)
	top.scale = Vector2.ONE * (TOP_YARICAP * 2.0 / top.texture.get_width())
	top.z_index = 5
	add_child(top)


func _sprite(ad: String, yer: Vector2, olcek: float) -> Sprite2D:
	var s := Sprite2D.new()
	if ResourceLoader.exists(DOKU % ad):
		s.texture = load(DOKU % ad)
	s.position = yer
	s.offset = Vector2(0, -256)              # orijin tabanda
	s.scale = Vector2.ONE * olcek
	s.set_meta("olcek", olcek)
	s.set_meta("ad", ad)
	add_child(s)
	return s


func girildi() -> void:
	acik = true
	balik_sayac = 1.5
	marti_sayac = 3.0
	if kabuklar.is_empty():
		_kabuklari_getir()


func cikildi() -> void:
	acik = false


## Telefon eğildi (egim.gd): top eğildiği yana hızlanır.
func egildi(egim: float, delta: float) -> void:
	if absf(egim) > 0.12:
		top_hiz += egim * TOP_IVME * delta


func sallandi() -> void:
	if not balik_havada:
		balik_sayac = randf_range(3.0, 5.5)
		_balik_ziplasin()


func _topu_yurut(delta: float) -> void:
	if absf(top_hiz) < 4.0:
		top_hiz = 0.0
		return
	top.position.x += top_hiz * delta
	top.rotation += top_hiz * delta / TOP_YARICAP
	top_hiz = lerpf(top_hiz, 0.0, minf(1.0, delta * 1.1))      # kum yavaşlatır
	if top.position.x < TOP_X.x or top.position.x > TOP_X.y:   # kenardan seker
		top.position.x = clampf(top.position.x, TOP_X.x, TOP_X.y)
		if absf(top_hiz) > 140.0:
			SesYoneticisi.efekt_ya("boing", "pop", 0.2, -10.0)
		top_hiz = -top_hiz * 0.45


func _process(delta: float) -> void:
	if not acik:
		return
	var an := Time.get_ticks_msec() / 1000.0
	denizalti.position.y = DENIZALTI_YERI.y + sin(an * 1.6) * 9.0
	denizalti.rotation = sin(an * 1.1) * 0.05
	_topu_yurut(delta)
	# yengeç kıyı boyunca yan yan yürür, arada durur
	if yengec_dur > 0.0:
		yengec_dur -= delta
	else:
		yengec.position.x += yengec_yon * 70.0 * delta
		yengec.rotation = sin(Time.get_ticks_msec() / 90.0) * 0.07
		if yengec.position.x > YENGEC_X.y:
			yengec_yon = -1.0
		elif yengec.position.x < YENGEC_X.x:
			yengec_yon = 1.0
		elif randf() < delta * 0.25:             # arada durur, belki yön değiştirir
			yengec_dur = randf_range(0.6, 1.8)
			yengec.rotation = 0.0
			if randf() < 0.4:
				yengec_yon = -yengec_yon
	balik_sayac -= delta
	if balik_sayac <= 0.0 and not balik_havada:
		balik_sayac = randf_range(3.0, 5.5)
		_balik_ziplasin()
	marti_sayac -= delta
	if marti_sayac <= 0.0:
		marti_sayac = randf_range(9.0, 14.0)
		if marti_var:
			_marti_gitsin()
		else:
			_marti_gelsin()


func _balik_ziplasin() -> void:
	balik_havada = true
	var x := randf_range(140.0, 800.0)
	var yon := 1.0 if randf() < 0.5 else -1.0
	var o: float = balik.get_meta("olcek")
	balik.flip_h = yon < 0.0
	balik.visible = true
	var taban := DENIZ.position.y + DENIZ.size.y * 0.75
	var zipla := func(t: float):
		balik.position = Vector2(x + yon * 230.0 * t, taban - sin(t * PI) * 300.0)
		balik.rotation = yon * lerpf(-0.9, 0.9, t)
		balik.scale = Vector2.ONE * o * minf(1.0, sin(t * PI) * 4.0)
	var tw := balik.create_tween()
	tw.tween_callback(SesYoneticisi.efekt_ya.bind("su", "pop", 0.2, -10.0))
	tw.tween_method(zipla, 0.0, 1.0, 1.25)
	tw.tween_callback(func():
		balik.visible = false
		balik_havada = false)


func _marti_gelsin() -> void:
	marti_var = true
	var o: float = marti.get_meta("olcek")
	marti.position = MARTI_YERI + Vector2(260, -420)
	marti.scale = Vector2.ONE * o * 0.5
	var tw := marti.create_tween()
	tw.tween_property(marti, "position", MARTI_YERI, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(marti, "scale", Vector2.ONE * o, 0.9)


func _marti_gitsin() -> void:
	marti_var = false
	var tw := marti.create_tween()
	tw.tween_property(marti, "position", MARTI_YERI + Vector2(-320, -520), 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(marti, "scale", Vector2.ZERO, 1.0)


func _kabuklari_getir() -> void:
	kabuk_sayi = 0
	var yerler := KABUK_YERLERI.duplicate()
	yerler.shuffle()
	for i in 3:
		var s := _sprite("kabuk", yerler[i], 0.2)
		s.modulate = [Color.WHITE, Color(1.0, 0.85, 0.9), Color(0.88, 0.94, 1.0)][i]
		s.rotation = randf_range(-0.4, 0.4)
		s.scale = Vector2.ZERO
		s.create_tween().tween_property(s, "scale", Vector2.ONE * 0.2, 0.3).set_delay(0.15 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		kabuklar.append(s)


func _hopla(s: Sprite2D) -> void:
	var o: float = s.get_meta("olcek")
	var y := s.position.y
	var tw := s.create_tween()
	tw.tween_property(s, "position:y", y - 50.0, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(s, "scale", Vector2(o * 0.92, o * 1.1), 0.14)
	tw.tween_property(s, "position:y", y, 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(s, "scale", Vector2.ONE * o, 0.2)


func _canliya_dokun(s: Sprite2D) -> void:
	_hopla(s)
	SesYoneticisi.efekt("pop", 0.15, -4.0)
	Kelimeler.soyle(s.get_meta("ad"), 0.15)
	if pitir.durum == pitir.Durum.DINLIYOR or pitir.durum == pitir.Durum.TEPKI:
		pitir.ilgilen()


func _kabugu_topla(s: Sprite2D) -> void:
	kabuklar.erase(s)
	kabuk_sayi += 1
	SesYoneticisi.efekt("pop", 0.2, -3.0)
	if kabuk_sayi == 1:
		Kelimeler.soyle("kabuk", 0.1)
	else:
		Kelimeler.say(kabuk_sayi)
	var tw := s.create_tween()                  # kovaya uçar
	tw.tween_property(s, "position", KOVA_YERI + Vector2(0, -150), 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(s, "scale", Vector2.ONE * 0.1, 0.4)
	tw.tween_callback(func():
		s.queue_free()
		_hopla(kova))
	if kabuklar.is_empty():
		get_tree().create_timer(3.0).timeout.connect(func():
			if kabuklar.is_empty():
				_kabuklari_getir())


func _kule_yap() -> void:
	if dalga_bekliyor:
		return
	_hopla(kova)
	if kuleler.size() >= KULE_SAYISI:            # kale tamamken kovaya dokunmak kumu düzler: yeniden yapılır
		_kaleyi_duzle()
		return
	var n := kuleler.size()
	var s := _sprite("kale", KULE_BAS + Vector2(n * KULE_ARA, 0), 0.3)
	s.scale = Vector2(0.3, 0.0)
	s.create_tween().tween_property(s, "scale", Vector2.ONE * 0.3, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	kuleler.append(s)
	SesYoneticisi.efekt("pop", 0.1, -2.0)
	if n == 0:
		Kelimeler.soyle("kum_kalesi", 0.1)
	else:
		Kelimeler.say(n + 1)
	if kuleler.size() >= KULE_SAYISI:
		dalga_bekliyor = true
		OyunDurumu.etkinlik_say("kum_kalesi")
		var tw := create_tween()
		tw.tween_interval(1.4)
		tw.tween_callback(func():
			pitir.sevin("kale")
			get_tree().call_group("canlilik", "konfeti"))
		tw.tween_interval(1.2)
		tw.tween_callback(func(): dalga_bekliyor = false)


func _kaleyi_duzle() -> void:
	SesYoneticisi.efekt_ya("su", "pop", 0.1, -4.0)
	for i in kuleler.size():
		var k := kuleler[i]
		var tw := k.create_tween()
		tw.tween_interval(0.07 * i)
		tw.tween_property(k, "scale:y", 0.0, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw.tween_callback(k.queue_free)
	kuleler.clear()


func _yakin(s: Sprite2D, p: Vector2, yaricap: float) -> bool:
	return s.visible and p.distance_to(s.position + Vector2(0, -256.0 * s.get_meta("olcek"))) < yaricap


func _unhandled_input(event: InputEvent) -> void:
	if not acik or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p := to_local(get_canvas_transform().affine_inverse() * event.position)
	for s in kabuklar:
		if _yakin(s, p, 85.0):
			get_viewport().set_input_as_handled()
			_kabugu_topla(s)
			return
	if _yakin(kova, p, 120.0):
		get_viewport().set_input_as_handled()
		_kule_yap()
		return
	if p.distance_to(top.position) < TOP_YARICAP + 30.0:
		get_viewport().set_input_as_handled()
		top_hiz = (1.0 if p.x <= top.position.x else -1.0) * randf_range(520.0, 760.0)   # dokunulan yanın tersine
		SesYoneticisi.efekt_ya("boing", "pop", 0.15, -6.0)
		Kelimeler.soyle("top", 0.2)
		return
	var canlilar: Array[Sprite2D] = [yengec, yildiz]
	if marti_var:
		canlilar.append(marti)
	if balik_havada:
		canlilar.append(balik)
	for s in canlilar:
		if _yakin(s, p, 130.0):
			get_viewport().set_input_as_handled()
			_canliya_dokun(s)
			return
	for k in kuleler:
		if _yakin(k, p, 80.0):
			get_viewport().set_input_as_handled()
			_hopla(k)
			Kelimeler.soyle("kum_kalesi", 0.1)
			return
	if p.distance_to(denizalti.position) < 105.0 and pitir.durum != pitir.Durum.UYKU:
		get_viewport().set_input_as_handled()
		ana.dalis.ac()
		return
	if DENIZ.has_point(p):
		get_viewport().set_input_as_handled()
		SesYoneticisi.efekt_ya("su", "pop", 0.15, -4.0)
		Kelimeler.soyle("deniz", 0.2)
	elif kumda_mi(p):
		get_viewport().set_input_as_handled()
		iz_birak(p)


# --------------------------------------------------------------------- kumdaki izler

func kumda_mi(p: Vector2) -> bool:
	if p.y < KUM_UST or p.y > 1900.0 or p.x < 30.0 or p.x > 1050.0:
		return false
	var d: Vector2 = (p - HALI[0]) / HALI[1]
	return d.length() > 1.0


func iz_birak(p: Vector2) -> void:
	var izler: Array = OyunDurumu.veri.get("izler", [])
	var yon := randf_range(-0.5, 0.5)
	izler.append([roundf(p.x), roundf(p.y), snappedf(yon, 0.01)])
	while izler.size() > IZ_SAYISI:
		izler.pop_front()
		var eski := iz_kok.get_child(0)
		iz_kok.remove_child(eski)
		eski.queue_free()
	OyunDurumu.veri["izler"] = izler
	OyunDurumu.kaydet()
	var s := _iz(p, yon)
	s.scale = Vector2.ONE * 1.5
	s.create_tween().tween_property(s, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt_ya("adim", "pop", 0.2, -8.0)


func izleri_yukle() -> void:
	for c in iz_kok.get_children():
		c.queue_free()
	for i in OyunDurumu.veri.get("izler", []):
		if i is Array and i.size() >= 3:
			_iz(Vector2(float(i[0]), float(i[1])), float(i[2]))


func _iz(p: Vector2, yon: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = iz_dokusu
	s.position = p
	s.rotation = yon
	s.modulate = IZ_RENGI
	iz_kok.add_child(s)
	return s


## Pati izi: bir büyük yastık, üstünde üç parmak. Kodla çizilir.
func _pati() -> Texture2D:
	var b := 96
	var im := Image.create(b, b, false, Image.FORMAT_RGBA8)
	var daireler := [[Vector2(48, 62), Vector2(26, 21)], [Vector2(22, 30), Vector2(11, 14)],
		[Vector2(48, 20), Vector2(12, 15)], [Vector2(74, 30), Vector2(11, 14)]]
	for y in b:
		for x in b:
			for d in daireler:
				var u: Vector2 = (Vector2(x, y) - d[0]) / d[1]
				if u.length() <= 1.0:
					im.set_pixel(x, y, Color(1, 1, 1, clampf((1.0 - u.length()) * 6.0, 0.0, 1.0)))
					break
	return ImageTexture.create_from_image(im)
