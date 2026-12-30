extends "res://scriptler/oyun_tabani.gd"
## "Oto yıkama": çamurlu taşıt gelir. Çocuk sırayla sabunla köpürtür, duşla durular, havluyla kurular; elindeki araç
## parmağı izler. Bir iş bitince sıradaki araç kendiliğinden gelir. Taşıt tertemiz olunca korna çalıp gider.
## Üç taşıt (araba, otobüs, tren) bir set. Lekelerin yeri resmin dolu yerlerinden seçilir.

const TASITLAR := ["araba", "otobus", "tren"]
const BOY := 900.0
const YER := Vector2(90, 560)              # taşıt karesinin sol üstü
const ARACLAR := ["sabun", "dus", "havlu"]
const LEKE := 9
const DEG := 135.0
const ARAC_YERI := Vector2(540, 1510)

var tasit: TextureRect
var arac: TextureRect
var asama := 0                             # ARACLAR sırası
var lekeler: Array = []                    # {"n": Control, "p": Vector2 (kutu)}; o aşamada kalanlar
var noktalar: Array = []
var basili := false
var ses_sn := 0.0
var maskeler := {}


func _init() -> void:
	etkinlik = "yikama"
	set_turu = 3
	zemin_rengi = Color(0.72, 0.9, 0.98)
	pitir_boy = 400.0
	pitir_yeri = Vector2(340, 90)


func _dugme_ikonu() -> void:
	var a := _resim("yol/araba", 92.0)
	a.position = Vector2(14, 24)
	dugme.add_child(a)
	for p in [[Vector2(8, 22), 50.0], [Vector2(62, 12), 56.0]]:
		var k := _resim("efektler/kopuk_topak", p[1])
		k.position = p[0]
		dugme.add_child(k)


func _kuruldu() -> void:
	var z := Control.new()                    # fayans duvar ve ıslak zemin
	z.position = -TASMA
	z.size = SAHNE + TASMA * 2.0
	z.mouse_filter = Control.MOUSE_FILTER_STOP
	z.gui_input.connect(_girdi)
	z.draw.connect(func():
		z.draw_set_transform(TASMA)
		for y in 17:
			for x in 20:
				if (x + y) % 2 == 0:
					z.draw_rect(Rect2(-860 + x * 140, -900 + y * 140, 140, 140), Color(0.8, 0.94, 1.0))
		z.draw_rect(Rect2(-900, 1310, 2900, 1700), Color(0.62, 0.7, 0.78))
		z.draw_rect(Rect2(-900, 1310, 2900, 14), CIZGI)
		for i in 7:
			z.draw_rect(Rect2(-60 + i * 180, 1400, 110, 16), Color(0.55, 0.62, 0.7)))
	kok.add_child(z)
	kok.move_child(z, 1)


func _tur_basla() -> void:
	_temizle()
	lekeler.clear()
	basili = false
	kilitli = true
	var benim := sira
	var ad: String = TASITLAR[tur_no]
	tasit = _resim("yol/" + ad, BOY)
	tasit.pivot_offset = Vector2(BOY / 2.0, BOY * 0.8)
	tasit.position = Vector2(-1000, YER.y)
	kutu.add_child(tasit)
	noktalar = _nokta_sec(ad)
	for p in noktalar:
		var c := _resim("efektler/camur", randf_range(150, 200))
		c.position = p - c.size / 2.0
		c.pivot_offset = c.size / 2.0
		c.rotation = randf() * TAU
		tasit.add_child(c)
		lekeler.append({"n": c, "p": YER + p})
	arac = _resim("banyo/sabun", 210.0)
	arac.pivot_offset = Vector2(105, 105)
	arac.position = ARAC_YERI - Vector2(105, 105)
	arac.scale = Vector2.ZERO
	arac.z_index = 3
	kutu.add_child(arac)
	_poz("sasirma")
	SesYoneticisi.efekt_ya("tasit_" + ad, "pop", 0.05, -4.0)
	tasit.create_tween().tween_property(tasit, "position:x", YER.x, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(1.1).timeout
	if benim != sira:
		return
	Kelimeler.hemen(ad)
	_araci_getir(0)


## Birbirinden uzak, resmin dolu yerlerinde noktalar (taşıt karesinin pikseli).
func _nokta_sec(ad: String) -> Array:
	if not maskeler.has(ad):
		var im: Image = (load("res://gorseller/yol/%s.png" % ad) as Texture2D).get_image()
		if im.is_compressed():
			im.decompress()
		maskeler[ad] = im
	var m: Image = maskeler[ad]
	var l: Array = []
	var ara := 190.0
	while l.size() < LEKE:
		for d in 60:
			var p := Vector2(randf_range(0.1, 0.9), randf_range(0.1, 0.9)) * BOY
			var dolu := [Vector2.ZERO, Vector2(45, 0), Vector2(-45, 0), Vector2(0, 45), Vector2(0, -45)].all(func(o):
				return m.get_pixelv(Vector2i(((p + o) / BOY * Vector2(m.get_size())).clamp(Vector2.ZERO, Vector2(m.get_size()) - Vector2.ONE))).a > 0.8)
			if dolu and l.all(func(q): return q.distance_to(p) > ara):
				l.append(p)
				break
		ara *= 0.96
	return l


func _araci_getir(no: int) -> void:
	asama = no
	kilitli = false
	arac.texture = load("res://gorseller/banyo/%s.png" % ARACLAR[no])
	arac.position = ARAC_YERI - Vector2(105, 105)
	arac.scale = Vector2.ZERO
	arac.create_tween().tween_property(arac, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_poz(["gosterme", "merak_yana", "sevinc"][no])
	if no > 0:
		Kelimeler.hemen(["", "su", "havlu"][no])
	if no == 2:                                 # kurulanacak ıslak yerler
		for p in noktalar:
			var d := _resim("efektler/damla", 90.0)
			d.position = p - Vector2(45, 45)
			d.pivot_offset = Vector2(45, 45)
			tasit.add_child(d)
			lekeler.append({"n": d, "p": YER + p})


func _girdi(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		basili = event.pressed
	if basili and event is InputEventMouse:
		sur(event.position - TASMA)


## Araç p'ye (kutu konumu) götürüldü: altındaki lekeler işlenir.
func sur(p: Vector2) -> void:
	if kilitli:
		return
	arac.position = p - Vector2(105, 105)
	var su := asama == 1
	if su:                                      # duş yukarıda durur, su aşağı akar
		_damlat(p + Vector2(-30, 60))
	var an := Time.get_ticks_msec() / 1000.0
	if an > ses_sn:
		ses_sn = an + 0.45
		SesYoneticisi.efekt_ya(["kopuk", "dus", "kurulama"][asama], "pop", 0.15, -8.0)
	for l in lekeler.duplicate():
		if l["p"].distance_to(p + (Vector2(-20, 90) if su else Vector2.ZERO)) < DEG:
			lekeler.erase(l)
			_isle(l["n"])
	if lekeler.is_empty():
		_asama_bitti()


func _isle(n: Control) -> void:
	var tw := n.create_tween()
	if asama == 0:                              # çamur köpüğe döner
		tw.tween_property(n, "scale", Vector2.ZERO, 0.15)
		tw.tween_callback(func():
			(n as TextureRect).texture = load("res://gorseller/efektler/kopuk_topak.png")
			n.rotation = 0.0
			n.add_to_group("yikama_kopuk"))
		tw.tween_property(n, "scale", Vector2(1.25, 1.25), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	elif asama == 1:                            # köpük akıp gider
		tw.tween_property(n, "position:y", n.position.y + 150.0, 0.45).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(n, "modulate:a", 0.0, 0.45)
		tw.tween_callback(n.queue_free)
	else:                                       # damla kurur, yerinde ışıltı
		(n as TextureRect).texture = load("res://gorseller/efektler/yildiz.png")
		tw.tween_property(n, "scale", Vector2(1.3, 1.3), 0.15)
		tw.tween_property(n, "scale", Vector2.ZERO, 0.5)
		tw.tween_callback(n.queue_free)


func _damlat(p: Vector2) -> void:
	for i in 2:
		var d := _panel(p + Vector2(randf_range(-70, 60), randf_range(0, 40)), Vector2(12, 30), Color(0.55, 0.82, 1.0, 0.9), 6, 0)
		kutu.add_child(d)
		var tw := d.create_tween()
		tw.tween_property(d, "position:y", d.position.y + 300.0, 0.4).set_ease(Tween.EASE_IN)
		tw.tween_callback(d.queue_free)


func _asama_bitti() -> void:
	kilitli = true
	var benim := sira
	var tw := tasit.create_tween()
	tw.tween_property(tasit, "scale", Vector2(1.05, 0.93), 0.1)
	tw.tween_property(tasit, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	arac.create_tween().tween_property(arac, "scale", Vector2.ZERO, 0.2)
	SesYoneticisi.efekt("ding", 0.1 * asama, -3.0)
	await get_tree().create_timer(0.6).timeout
	if benim != sira:
		return
	if asama < 2:
		if asama == 0:                             # köpükler durulanacak lekelerdir
			for n in tasit.get_children():
				lekeler.append({"n": n, "p": YER + n.position + n.size / 2.0})
		_araci_getir(asama + 1)
		return
	SesYoneticisi.efekt_ya("tasit_" + TASITLAR[tur_no], "pop", 0.0, -2.0)
	get_tree().call_group("canlilik", "konfeti")
	var tc := tasit.create_tween()
	tc.tween_interval(0.7)
	tc.tween_property(tasit, "position:x", 1300.0, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	_tur_bitti(1.8)


func _kapandi() -> void:
	basili = false
	_temizle()
	lekeler.clear()
