extends "res://scriptler/oyun_tabani.gd"
## "Hangisi eksik": rafta üç (sonra dört, beş) nesne durur. Perde iner, nesnelerden biri kaybolur,
## perde kalkar: yerinde soru işaretli boş bir yuva vardır. Çocuk alttaki kartlardan gideni seçer;
## doğru kart yuvasına uçar ve adı söylenir. Görsel hafıza oyunudur ("Eşini bul" yer hafızasıdır,
## bu ise "ne vardı" hafızası). Yanlışta kart solar; ceza, süre yoktur. Beş soru bir settir.

const RAF_Y := 760.0                   # nesnelerin ortası
const SECENEK_Y := 1220.0
const BAKMA_SN := 2.6

var perde: Panel
var nesneler: Array = []               # raftaki adlar
var eksik := ""
var yuva: Panel
var kartlar: Array[Button] = []
var yanildi := false


func _init() -> void:
	etkinlik = "eksik"
	set_turu = 5
	zemin_rengi = Color(1.0, 0.93, 0.86)
	zemin_odasi = "yatak_odasi"


func _dugme_ikonu() -> void:
	for i in 3:
		var p := _panel(Vector2(12 + i * 35, 44), Vector2(30, 36), Color(1, 1, 1) if i != 1 else Color(1, 1, 1, 0.0), 8, 4)
		dugme.add_child(p)
	var s := _etiket("?", 34)
	s.position = Vector2(47, 40)
	s.size = Vector2(30, 40)
	dugme.add_child(s)


func _kuruldu() -> void:
	kok.add_child(_panel(Vector2(40, RAF_Y + 170.0), Vector2(1000, 40), Color(0.8, 0.56, 0.34), 16))     # raf tahtası
	perde = _panel(Vector2(20, -1500), Vector2(1040, 620), Color(0.93, 0.33, 0.36), 40, 8)
	perde.z_index = 3
	for i in 6:                                   # perdenin kıvrımları
		var c := ColorRect.new()
		c.color = Color(0.82, 0.24, 0.28)
		c.position = Vector2(120 + i * 160, 20)
		c.size = Vector2(14, 580)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		perde.add_child(c)
	kok.add_child(perde)


func adet() -> int:
	return 3 if biten_set() < 1 else 4 if biten_set() < 3 else 5


func _yerler(n: int) -> Array:
	var boy := 300.0 if n == 3 else 240.0 if n == 4 else 195.0
	var ara := (SAHNE.x - n * boy) / (n + 1)
	var l: Array = []
	for i in n:
		l.append([Vector2(ara + i * (boy + ara), RAF_Y - boy / 2.0 + (300.0 - boy) / 2.0), boy])
	return l


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	yanildi = false
	_temizle()
	kartlar.clear()
	perde.position.y = -1500.0
	var n := adet()
	var secenek_sayisi := 2 if biten_set() < 2 else 3
	var hepsi := _nesneler(n + secenek_sayisi - 1)
	nesneler = hepsi.slice(0, n)
	var zor: String = OyunDurumu.zor_sec(nesneler)
	eksik = zor if zor != "" else nesneler.pick_random()
	var yerler := _yerler(n)
	var dugumler := {}
	for i in n:
		var r := R.yap(nesneler[i], yerler[i][1])
		r.position = yerler[i][0]
		r.pivot_offset = Vector2.ONE * yerler[i][1] / 2.0
		r.scale = Vector2.ZERO
		var tw := r.create_tween()
		tw.tween_interval(0.08 * i)
		tw.tween_property(r, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		kutu.add_child(r)
		dugumler[nesneler[i]] = r
	_poz("merak_yana")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(BAKMA_SN + 0.25 * n).timeout
	if benim != sira:
		return
	_poz("goz_kapali")                            # perde iner
	SesYoneticisi.efekt("tik", 0.2, -4.0)
	var tp := perde.create_tween()
	tp.tween_property(perde, "position:y", RAF_Y - 420.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(0.7).timeout
	if benim != sira:
		return
	var i_eksik := nesneler.find(eksik)
	dugumler[eksik].queue_free()
	var boy: float = yerler[i_eksik][1]
	yuva = _panel(yerler[i_eksik][0] + Vector2(10, 10), Vector2(boy - 20.0, boy - 20.0), Color(1, 1, 1, 0.7), 30)
	var s := _etiket("?", int(boy * 0.5))
	s.size = yuva.size
	yuva.add_child(s)
	kutu.add_child(yuva)
	var secenekler: Array = [eksik] + hepsi.slice(n)
	secenekler.shuffle()
	var gen := 300.0
	var ara := 40.0
	var sol := (SAHNE.x - secenekler.size() * gen - (secenekler.size() - 1) * ara) / 2.0
	for i in secenekler.size():
		var k := _kart(R.yap(secenekler[i], 230.0), secenekler[i], Vector2(gen, gen), _secildi)
		k.position = Vector2(sol + i * (gen + ara), SECENEK_Y)
		k.scale = Vector2.ZERO
		var tw := k.create_tween()
		tw.tween_interval(0.6 + 0.07 * i)
		tw.tween_property(k, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		kartlar.append(k)
	var tp2 := perde.create_tween()               # perde kalkar
	tp2.tween_property(perde, "position:y", -1500.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await get_tree().create_timer(0.9).timeout
	if benim != sira:
		return
	_poz("sasirma")
	Kelimeler.hemen("eksik")
	kilitli = false


func _secildi(k: Button) -> void:
	if kilitli or k.disabled:
		return
	if k.get_meta("ad") != eksik:
		if not yanildi:
			OyunDurumu.zor_isaretle(eksik)
		yanildi = true
		_salla(k)
		return
	kilitli = true
	if not yanildi:
		OyunDurumu.zor_bildi(eksik)
	SesYoneticisi.efekt("ding", 0.05)
	k.z_index = 2
	var olcek := yuva.size.x / k.size.x
	var tw := k.create_tween()
	tw.tween_property(k, "position", yuva.position + (yuva.size - k.size) / 2.0, 0.3).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(k, "scale", Vector2(olcek, olcek), 0.3)
	tw.parallel().tween_property(k, "self_modulate:a", 0.0, 0.3)
	yuva.create_tween().tween_property(yuva, "modulate:a", 0.0, 0.2)
	for d in kartlar:
		if d != k:
			d.create_tween().tween_property(d, "modulate:a", 0.0, 0.25)
	_tur_bitti(maxf(Kelimeler.hemen(eksik), 0.5) + 0.9)
