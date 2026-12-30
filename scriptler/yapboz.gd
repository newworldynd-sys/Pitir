extends "res://scriptler/oyun_tabani.gd"
## "Yapboz": bir resim parçalara ayrılır; tahtada resmin silik hali durur, parçalar altta karışıktır.
## Çocuk parçayı sürükler; doğru yerine yaklaşınca parça oturur. Yanlış yere bırakılan parça alta geri
## döner. Resim tamamlanınca Pıtır adını söyler. İlk set 2×2 (dört parça), sonra 2×3 ve 3×3 olur.
## Üç resim bir settir.

const TAHTA_GEN := 660.0
const TAHTA_UST := 400.0
const TEPSI_UST := 1190.0
const TEPSI_OLCEK := Vector2(0.7, 0.7)   # parçalar tepside küçük durur, tutulunca büyür

var ad := ""
var sutun := 2
var satir := 2
var hucre := Vector2.ZERO
var tahta_yeri := Vector2.ZERO
var parcalar: Array[Panel] = []
var oturan := 0
var tutulan: Panel
var tahta: Panel


func _init() -> void:
	etkinlik = "yapboz"
	set_turu = 3
	zemin_rengi = Color(0.97, 0.92, 0.84)
	zemin_odasi = "atolye"
	pitir_boy = 280.0
	pitir_yeri = Vector2(400, 60)


func _dugme_ikonu() -> void:
	var renkler := [Color(0.93, 0.24, 0.22), Color(1.0, 0.84, 0.2), Color(0.25, 0.56, 0.96), Color(0.36, 0.76, 0.36)]
	var yerler := [Vector2(26, 26), Vector2(64, 26), Vector2(26, 64), Vector2(72, 72)]
	for i in 4:
		var p := _panel(yerler[i], Vector2(36, 36), renkler[i], 4, 4)
		if i == 3:
			p.rotation = 0.3
		dugme.add_child(p)


func izgara() -> Vector2i:
	return Vector2i(2, 2) if biten_set() < 1 else Vector2i(2, 3) if biten_set() < 3 else Vector2i(3, 3)


func yuva_yeri(i: int) -> Vector2:
	return tahta_yeri + Vector2((i % sutun) * hucre.x, (i / sutun) * hucre.y)


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	_temizle()
	parcalar.clear()
	oturan = 0
	tutulan = null
	ad = _nesneler(1)[0]
	var doku: Texture2D = load("res://gorseller/%s.png" % R.NESNE[ad])
	var g := izgara()
	sutun = g.x
	satir = g.y
	var boyut := Vector2(TAHTA_GEN, TAHTA_GEN)    # resim kareye sığdırılır, parçalar kareyi böler
	hucre = Vector2(boyut.x / sutun, boyut.y / satir)
	tahta_yeri = Vector2((SAHNE.x - boyut.x) / 2.0, TAHTA_UST)
	tahta = _panel(tahta_yeri - Vector2(10, 10), boyut + Vector2(20, 20), Color(1, 1, 1, 0.7), 18)
	kutu.add_child(tahta)
	var silik := TextureRect.new()                # tahtadaki silik resim: neyin nereye gideceğini gösterir
	silik.texture = doku
	silik.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	silik.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	silik.position = Vector2(10, 10)
	silik.size = boyut
	silik.modulate = Color(1, 1, 1, 0.22)
	silik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tahta.add_child(silik)
	for c in range(1, sutun):
		tahta.add_child(_cizgi(Vector2(10 + c * hucre.x - 2, 10), Vector2(4, boyut.y)))
	for r in range(1, satir):
		tahta.add_child(_cizgi(Vector2(10, 10 + r * hucre.y - 2), Vector2(boyut.x, 4)))
	var kenar := maxi(doku.get_width(), doku.get_height())
	var n := sutun * satir
	var yerler: Array = []
	for i in n:
		yerler.append(i)
	yerler.shuffle()
	var tepsi_sutun := 5 if n > 6 else 3 if n > 4 else 4
	var ara := 200.0 if n > 6 else 260.0
	for i in n:
		var p := _panel(Vector2.ZERO, hucre, Color(1, 0.99, 0.95), 10, 5)
		p.mouse_filter = Control.MOUSE_FILTER_STOP
		p.clip_contents = true
		p.pivot_offset = hucre / 2.0
		var at := AtlasTexture.new()
		at.atlas = doku
		# kare tuvaldeki hücrenin dokudaki karşılığı (doku kare değilse kenarlar boş kalır)
		var ofs := Vector2((kenar - doku.get_width()) / 2.0, (kenar - doku.get_height()) / 2.0)
		var bolge := Rect2(Vector2((i % sutun) * kenar / float(sutun), (i / sutun) * kenar / float(satir)) - ofs,
				Vector2(kenar / float(sutun), kenar / float(satir)))
		var tam := Rect2(Vector2.ZERO, doku.get_size())
		var kesik := bolge.intersection(tam)
		var r := TextureRect.new()
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_SCALE
		if kesik.size.x > 1.0 and kesik.size.y > 1.0:
			at.region = kesik
			r.texture = at
			var olcek := hucre.x / bolge.size.x
			r.position = (kesik.position - bolge.position) * olcek
			r.size = kesik.size * olcek
		p.add_child(r)
		p.set_meta("yuva", i)
		p.set_meta("oturdu", false)
		var s: int = yerler[i]
		var ev := Vector2(540.0 - tepsi_sutun * ara / 2.0 + (s % tepsi_sutun) * ara + randf_range(-12.0, 12.0) + (ara - hucre.x) / 2.0,
				TEPSI_UST + (s / tepsi_sutun) * (hucre.y * 0.7 + 30.0) - hucre.y * 0.15 + randf_range(-10.0, 10.0))
		p.set_meta("ev", ev)
		p.position = yuva_yeri(i)
		p.gui_input.connect(_parca_girdi.bind(p))
		kutu.add_child(p)
		parcalar.append(p)
		var tw := p.create_tween()                # önce bütün görünür, sonra parçalar tepsiye dağılır
		tw.tween_interval(0.8 + 0.05 * i)
		tw.tween_property(p, "position", ev, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(p, "scale", TEPSI_OLCEK, 0.35)
	_poz("merak_yana")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(1.3 + 0.05 * n).timeout
	if benim != sira:
		return
	kilitli = false


func _cizgi(yer: Vector2, boyut: Vector2) -> ColorRect:
	var c := ColorRect.new()
	c.color = Color(CIZGI, 0.25)
	c.position = yer
	c.size = boyut
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


func _parca_girdi(event: InputEvent, p: Panel) -> void:
	if kilitli or p.get_meta("oturdu"):
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			tutulan = p
			kutu.move_child(p, -1)
			p.scale = Vector2(1.06, 1.06)
			SesYoneticisi.efekt("tik", 0.1, -8.0)
		elif tutulan == p:
			tutulan = null
			birak(p)
	elif event is InputEventMouseMotion and tutulan == p:
		p.position += event.relative


## Parça bırakıldı (sınama da çağırır): yuvasına yakınsa oturur, tahtanın başka yerindeyse tepsiye döner.
func birak(p: Panel) -> void:
	var hedef := yuva_yeri(p.get_meta("yuva"))
	if p.position.distance_to(hedef) < hucre.x * 0.42:
		p.set_meta("oturdu", true)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kutu.move_child(p, 1)                         # tahtanın hemen üstü: tutulan parçalar üstte kalsın
		p.scale = Vector2.ONE
		p.create_tween().tween_property(p, "position", hedef, 0.1)
		oturan += 1
		SesYoneticisi.efekt("pop", 0.1 + 0.05 * oturan, -4.0)
		if oturan >= parcalar.size():
			_tamamlandi()
		return
	var orta := p.position + hucre / 2.0
	if Rect2(tahta_yeri, Vector2(TAHTA_GEN, TAHTA_GEN)).has_point(orta):
		SesYoneticisi.efekt("boing", 0.1, -6.0)
		_poz("yan_bak")
		p.create_tween().tween_property(p, "position", p.get_meta("ev"), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		p.create_tween().tween_property(p, "scale", TEPSI_OLCEK, 0.3)
	else:
		p.scale = TEPSI_OLCEK if p.position.y > TAHTA_UST + TAHTA_GEN else Vector2.ONE


func _tamamlandi() -> void:
	var benim := sira
	kilitli = true
	SesYoneticisi.efekt("ding", 0.1)
	await get_tree().create_timer(0.25).timeout
	if benim != sira:
		return
	for p in parcalar:                            # parça çerçeveleri erir: resim bütün görünür
		p.create_tween().tween_property(p, "self_modulate:a", 0.0, 0.3)
	_tur_bitti(maxf(Kelimeler.hemen(ad), 0.5) + 1.0)


func _kapandi() -> void:
	tutulan = null
	_temizle()
	parcalar.clear()
