extends "res://scriptler/oyun_tabani.gd"
## "İlk ses treni": lokomotifin üstünde bir harf yazar, Pıtır o harfi söyler. Altta üç (sonra dört) resim
## durur; adı o harfle başlayan resim vagona biner. Doğru resim binince Pıtır adını söyler ve tren
## düdüğünü çalıp yola çıkar. Yanlış resim sallanır ve solar. Harfler, harflerin öğretildiği dildedir
## (kelimeler.gd, harf_dili). Sesi hazır harf yoksa oyun menüde görünmez. Beş vagon bir settir.

const RAY_Y := 1010.0
const KART := 270.0

var tren: Control
var harf_yazisi: Label
var harf := ""
var cevap := ""
var kartlar: Array[Button] = []
var yanildi := false


func _init() -> void:
	etkinlik = "ses_treni"
	set_turu = 5
	zemin_rengi = Color(0.84, 0.94, 1.0)
	pitir_boy = 260.0
	pitir_yeri = Vector2(410, 60)


func _dugme_ikonu() -> void:
	dugme.add_child(_panel(Vector2(22, 44), Vector2(80, 42), Color(0.93, 0.24, 0.22), 10, 4))
	dugme.add_child(_panel(Vector2(70, 26), Vector2(26, 26), Color(0.93, 0.24, 0.22), 6, 4))
	dugme.add_child(_panel(Vector2(30, 80), Vector2(24, 24), Color(1.0, 0.84, 0.2), 12, 4))
	dugme.add_child(_panel(Vector2(70, 80), Vector2(24, 24), Color(1.0, 0.84, 0.2), 12, 4))


func gizli_mi() -> bool:
	return harf_havuzu().is_empty()


## Bir harfle başlayan, resmi ve sesi hazır kelimeler.
func baslayanlar(h: String) -> Array:
	return Kelimeler.harfle_baslayanlar(h).filter(func(a): return R.NESNE.has(a) and R.var_mi(a) and Kelimeler.sesi_var(a))


func harf_havuzu() -> Array:
	return Kelimeler.harfler().filter(func(h): return not baslayanlar(h).is_empty())


func _kuruldu() -> void:
	var cim := ColorRect.new()
	cim.color = Color(0.56, 0.82, 0.46)
	cim.position = Vector2(-TASMA.x, RAY_Y + 20.0)
	cim.size = Vector2(SAHNE.x + TASMA.x * 2.0, 2000)
	cim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(cim)
	kok.move_child(cim, 1)
	_bulutlar(kok.get_child(0), [[TASMA + Vector2(60, 230), 260.0], [TASMA + Vector2(760, 260), 230.0]])
	var ray := _panel(Vector2(-TASMA.x, RAY_Y), Vector2(SAHNE.x + TASMA.x * 2.0, 22), Color(0.5, 0.36, 0.26), 0, 0)
	kok.add_child(ray)
	kok.move_child(ray, 2)
	tren = Control.new()
	tren.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(tren)
	var kirmizi := Color(0.93, 0.24, 0.22)
	tren.add_child(_panel(Vector2(590, RAY_Y - 330), Vector2(330, 270), kirmizi, 26))            # lokomotif gövdesi
	tren.add_child(_panel(Vector2(900, RAY_Y - 190), Vector2(110, 130), kirmizi, 20))            # burun
	tren.add_child(_panel(Vector2(930, RAY_Y - 300), Vector2(50, 120), Color(0.3, 0.3, 0.34), 10)) # baca
	var cam := _panel(Vector2(625, RAY_Y - 300), Vector2(260, 190), Color(1, 0.99, 0.95), 20)
	tren.add_child(cam)
	harf_yazisi = _etiket("", 130)
	harf_yazisi.size = Vector2(260, 190)
	cam.add_child(harf_yazisi)
	tren.add_child(_panel(Vector2(120, RAY_Y - 230), Vector2(400, 170), Color(0.25, 0.56, 0.96), 22))   # vagon
	tren.add_child(_panel(Vector2(505, RAY_Y - 110), Vector2(100, 16), CIZGI, 6, 0))             # bağlantı
	for x in [180.0, 400.0, 640.0, 850.0]:
		tren.add_child(_panel(Vector2(x, RAY_Y - 80), Vector2(84, 84), Color(1.0, 0.84, 0.2), 42))


func adet() -> int:
	return 3 if biten_set() < 2 else 4


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	yanildi = false
	_temizle()
	kartlar.clear()
	var havuz := harf_havuzu()
	if havuz.is_empty():
		kapat()
		return
	harf = havuz.pick_random()
	cevap = baslayanlar(harf).pick_random()
	var dil: String = Kelimeler.harf_dili()
	var digerleri: Array = R.NESNE.keys().filter(func(a): return R.var_mi(a) and Kelimeler.sesi_var(a) \
			and Kelimeler.KELIMELER.has(a) and not Kelimeler.KELIMELER[a][dil].begins_with(harf))
	digerleri.shuffle()
	var secenekler: Array = [cevap] + digerleri.slice(0, adet() - 1)
	secenekler.shuffle()
	harf_yazisi.text = "%s %s" % [harf.to_upper(), harf]
	tren.position = Vector2(-1100, 0)                       # tren soldan gelir
	tren.create_tween().tween_property(tren, "position:x", 0.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var n := secenekler.size()
	var ara := (SAHNE.x - n * KART) / (n + 1.0)
	var olcek := minf(1.0, (SAHNE.x - 40.0) / (n * KART + (n - 1) * 20.0))
	for i in n:
		var k := _kart(R.yap(secenekler[i], KART - 60.0), secenekler[i], Vector2(KART, KART), _secildi)
		k.position = Vector2(ara + i * (KART + ara), 1250.0) if ara >= 16.0 else Vector2(20.0 + i * (KART * olcek + 20.0) - KART * (1.0 - olcek) / 2.0, 1250.0)
		k.scale = Vector2.ZERO
		var tw := k.create_tween()
		tw.tween_interval(0.6 + 0.07 * i)
		tw.tween_property(k, "scale", Vector2(olcek, olcek) if ara < 16.0 else Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		kartlar.append(k)
	_poz("gosterme")
	await get_tree().create_timer(0.8).timeout
	if benim != sira:
		return
	await get_tree().create_timer(Kelimeler.harf_soyle(harf) + 0.1).timeout
	if benim != sira:
		return
	_poz("merak_yana")
	kilitli = false


func _secildi(k: Button) -> void:
	if kilitli or k.disabled:
		return
	var ad: String = k.get_meta("ad")
	if ad != cevap:
		yanildi = true
		_salla(k)
		Kelimeler.harf_soyle(harf)
		return
	var benim := sira
	kilitli = true
	SesYoneticisi.efekt("pop", 0.15, -4.0)
	for d in kartlar:
		if d != k:
			d.create_tween().tween_property(d, "modulate:a", 0.0, 0.25)
	var tw := k.create_tween()                    # resim vagona biner
	tw.tween_property(k, "position", Vector2(320.0 - KART / 2.0, RAY_Y - 330.0 - KART / 2.0 + 60.0), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(k, "scale", Vector2(0.72, 0.72), 0.35)
	var sn: float = Kelimeler.hemen(cevap)
	await get_tree().create_timer(maxf(sn, 0.5) + 0.3).timeout
	if benim != sira:
		return
	SesYoneticisi.efekt("ding", 0.05)
	tren.create_tween().tween_property(tren, "position:x", 1300.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	k.create_tween().tween_property(k, "position:x", k.position.x + 1300.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tur_bitti(1.1)


func _kapandi() -> void:
	_temizle()
	kartlar.clear()
