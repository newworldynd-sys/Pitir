extends "res://scriptler/oyun_tabani.gd"
## "Doğum günü pastası": çocuk kremanın rengini seçer, pastayı süsler, Pıtır'ın gösterdiği sayı kadar mum diker.
## Işıklar söner; telefona üfleyince (ya da mumlara dokununca) mumlar söner ve kutlanır. Yanlış yoktur.
## Aşamalar: krema → süs → mum → ufle. Mikrofondan yalnız ses seviyesi okunur (karahindiba.gd ile aynı eşik).

const PASTA := Vector2(190, 640)          # 700x520 görselin sol üstü
const KREMALAR := ["pembe", "mavi", "sari", "mor"]
const SUSLER := ["cilek", "yildiz", "kalp", "cicek"]
const SUS_YERI := [Vector2(150, 175), Vector2(290, 205), Vector2(430, 205), Vector2(560, 172), Vector2(110, 345), Vector2(270, 385),
	Vector2(440, 385), Vector2(595, 345)]
const SUS_ADET := 6
const TEPSI_Y := 1290.0
const SUREKLI_SN := 0.18

var pitir                                  # ana.gd verir (mikrofon düzeyi)
var asama := ""
var pasta: Control
var krema: TextureRect
var gece: ColorRect
var balon: Panel
var susler := 0
var mum_hedef := 1
var mumlar: Array = []                     # {"mum", "alev"}; sönünce alev null
var tepsi: Array[Button] = []
var ses_sn := 0.0
var zaman := 0.0


func _init() -> void:
	etkinlik = "pasta"
	set_turu = 3
	zemin_rengi = Color(1.0, 0.93, 0.95)
	zemin_odasi = "mutfak"
	pitir_boy = 380.0
	pitir_yeri = Vector2(180, 60)


func _dugme_ikonu() -> void:
	var g := _resim("pasta/govde", 100.0)
	g.position = Vector2(12, 24)
	dugme.add_child(g)
	var k := _resim("pasta/krema", 100.0, R.RENK["pembe"])
	k.position = g.position
	dugme.add_child(k)
	var m := _resim("pasta/mum", 40.0, R.RENK["mavi"])
	m.position = Vector2(42, 14)
	dugme.add_child(m)
	var a := _resim("pasta/alev", 20.0)
	a.position = Vector2(52, 2)
	dugme.add_child(a)


func _kuruldu() -> void:
	gece = ColorRect.new()                    # mumlar yanınca oda kararır; pasta ve Pıtır önünde kalır
	gece.color = Color(0.1, 0.08, 0.28, 0.0)
	gece.position = -TASMA
	gece.size = SAHNE + TASMA * 2.0
	gece.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(gece)
	kok.move_child(gece, 1)


func mum_sayisi() -> int:
	return randi_range(2, 3) if biten_set() < 1 else randi_range(3, 5) if biten_set() < 3 else randi_range(4, 7)


func _tur_basla() -> void:
	_temizle()
	mumlar.clear()
	tepsi.clear()
	susler = 0
	ses_sn = 0.0
	_ufleme(false)
	gece.color.a = 0.0
	mum_hedef = mum_sayisi()
	pasta = Control.new()
	pasta.position = PASTA
	pasta.size = Vector2(700, 520)
	pasta.pivot_offset = Vector2(350, 480)
	pasta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kutu.add_child(pasta)
	pasta.add_child(_parca("govde", Vector2(700, 520)))
	krema = _parca("krema", Vector2(700, 520))
	krema.modulate.a = 0.0
	pasta.add_child(krema)
	_hopla(pasta)
	SesYoneticisi.efekt("pop", 0.1, -5.0)
	_poz("merak_yana")
	_asamaya_gec("krema")


func _parca(ad: String, boyut: Vector2) -> TextureRect:
	var r := _resim("pasta/" + ad, 10.0)
	r.size = boyut
	return r


func _hopla(k: Control, boy: float = 1.0) -> void:
	k.scale = Vector2(1.08, 0.9) * boy
	k.create_tween().tween_property(k, "scale", Vector2.ONE * boy, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _asamaya_gec(ad: String) -> void:
	asama = ad
	for k in tepsi:
		k.queue_free()
	tepsi.clear()
	if balon:
		balon.queue_free()
		balon = null
	match ad:
		"krema": _tepsi_kur(KREMALAR, _krema_sec)
		"sus": _tepsi_kur(SUSLER, _sus_koy)
		"mum":
			balon = _panel(Vector2(600, 100), Vector2(230, 230), Color.WHITE, 115)
			var e := _etiket(str(mum_hedef), 150)
			e.size = balon.size
			balon.add_child(e)
			balon.pivot_offset = balon.size / 2.0
			kutu.add_child(balon)
			_hopla(balon)
			Kelimeler.hemen(Kelimeler.SAYILAR[mum_hedef - 1])
			var m := _parca("mum", Vector2(120, 210))
			var k := _kart(m, "mum", Vector2(280, 260), func(_k): mum_dik())
			k.position = Vector2(400, TEPSI_Y)
			tepsi.append(k)
			_hopla(k)
	kilitli = false


func _tepsi_kur(adlar: Array, basildi: Callable) -> void:
	for i in adlar.size():
		var k := _kart(R.yap(adlar[i], 160.0), adlar[i], Vector2(220, 220), func(b): basildi.call(b.get_meta("ad")))
		k.position = Vector2(65 + i * 243, TEPSI_Y)
		k.scale = Vector2.ZERO
		var tw := k.create_tween()
		tw.tween_interval(0.07 * i)
		tw.tween_property(k, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tepsi.append(k)


## Bekler; bu arada oyun kapandıysa ya da tur değiştiyse false döner.
func _bekle(sn: float) -> bool:
	var benim := sira
	await get_tree().create_timer(sn).timeout
	return benim == sira


func _krema_sec(renk: String) -> void:
	if kilitli or asama != "krema":
		return
	kilitli = true
	krema.modulate = Color(R.RENK[renk], 0.0)
	krema.pivot_offset = Vector2(350, 60)
	krema.scale = Vector2(1.0, 0.3)               # tepeden aşağı akar
	var tw := krema.create_tween().set_parallel()
	tw.tween_property(krema, "modulate:a", 1.0, 0.2)
	tw.tween_property(krema, "scale", Vector2.ONE, 0.8).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("kopuk", 0.1, -2.0)
	_poz("sevinc")
	if await _bekle(maxf(Kelimeler.hemen(renk), 1.0)):
		_poz("merak_yana")
		_asamaya_gec("sus")


func _sus_koy(ad: String) -> void:
	if kilitli or asama != "sus":
		return
	var i := susler
	susler += 1
	var r := R.yap(ad, 110.0)
	var hedef: Vector2 = SUS_YERI[[1, 2, 0, 3, 5, 6][i]] - Vector2(55, 55)
	r.pivot_offset = Vector2(55, 55)
	r.position = Vector2(65 + SUSLER.find(ad) * 243 + 55, TEPSI_Y + 55) - PASTA
	pasta.add_child(r)
	var tw := r.create_tween()
	tw.tween_property(r, "position", hedef, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(r, "rotation", randf_range(-0.3, 0.3), 0.3)
	tw.tween_callback(_hopla.bind(pasta))
	SesYoneticisi.efekt("pop", 0.1 + 0.05 * i, -4.0)
	var sn: float = Kelimeler.hemen(ad)
	if susler >= SUS_ADET:
		kilitli = true
		if await _bekle(maxf(sn, 0.6) + 0.2):
			_asamaya_gec("mum")


## Bir mum diker ve sayar; istenen sayıya gelince ışık söner, mumlar yanar.
func mum_dik() -> void:
	if kilitli or asama != "mum":
		return
	var n := mumlar.size()
	var ara := minf(90.0, 480.0 / mum_hedef)
	var x := 350.0 + (n - (mum_hedef - 1) / 2.0) * ara
	var m := _parca("mum", Vector2(80, 180))
	m.modulate = R.RENK.values()[n % R.RENK.size()].lightened(0.2)
	m.position = Vector2(x - 40, -330)
	pasta.add_child(m)
	m.create_tween().tween_property(m, "position:y", -60.0 + 12.0 * absf(n - (mum_hedef - 1) / 2.0) / mum_hedef, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	mumlar.append({"mum": m, "alev": null})
	SesYoneticisi.efekt("pop", 0.1 + 0.05 * n, -4.0)
	var sn: float = Kelimeler.hemen(Kelimeler.SAYILAR[n])
	if mumlar.size() < mum_hedef:
		return
	kilitli = true
	if await _bekle(maxf(sn, 0.6) + 0.2):
		_mumlari_yak()


func _mumlari_yak() -> void:
	_asamaya_gec("ufle")
	SesYoneticisi.efekt("isik", 0.0)
	gece.create_tween().tween_property(gece, "color:a", 0.72, 0.6)
	_poz("sasirma")
	for i in mumlar.size():
		var a := _parca("alev", Vector2(60, 82))
		a.mouse_filter = Control.MOUSE_FILTER_STOP
		a.position = Vector2(10, -48)
		a.pivot_offset = Vector2(30, 78)
		a.self_modulate = Color.WHITE / mumlar[i]["mum"].modulate      # mumun rengi aleve geçmesin
		a.scale = Vector2.ZERO
		a.create_tween().tween_property(a, "scale", Vector2.ONE, 0.3).set_delay(0.12 * i)
		a.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: sondur(i))
		mumlar[i]["mum"].add_child(a)
		mumlar[i]["alev"] = a
	_ufleme(true)


func _ufleme(acik: bool) -> void:
	if pitir:
		pitir.ufleme = acik
		pitir.mik_db = -80.0


func _process(delta: float) -> void:
	if not kok.visible or asama != "ufle":
		return
	zaman += delta
	for i in mumlar.size():
		if mumlar[i]["alev"]:
			mumlar[i]["alev"].rotation = 0.13 * sin(zaman * 7.0 + i * 1.9)
	if pitir and pitir.mikrofon_acik:
		var esik := maxf(preload("res://scriptler/karahindiba.gd").ufleme_esigi(pitir.zemin_db, Ayarlar.ufleme), pitir.yanki_esik)
		ses_sn = ses_sn + delta if pitir.mik_db > esik else 0.0
		if ses_sn >= SUREKLI_SN:
			uflendi()


## Üfleme: bütün mumlar arka arkaya söner.
func uflendi() -> void:
	SesYoneticisi.efekt_ya("ruzgar", "pop", 0.1, -4.0)
	for i in mumlar.size():
		sondur(i)


func sondur(i: int) -> void:
	if asama != "ufle" or mumlar[i]["alev"] == null:
		return
	var a: Control = mumlar[i]["alev"]
	mumlar[i]["alev"] = null
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := a.create_tween()
	tw.tween_property(a, "scale", Vector2(0.3, 0.1), 0.12)
	tw.tween_callback(a.queue_free)
	SesYoneticisi.efekt("pop", 0.3, -8.0)
	var d := _resim("efektler/bulut", 50.0, Color(1, 1, 1, 0.7))      # duman
	d.position = Vector2(15, -40)
	mumlar[i]["mum"].add_child(d)
	var td := d.create_tween().set_parallel()
	td.tween_property(d, "position:y", -170.0, 1.0)
	td.tween_property(d, "modulate:a", 0.0, 1.0)
	if mumlar.any(func(m): return m["alev"] != null):
		return
	asama = "bitti"
	_ufleme(false)
	gece.create_tween().tween_property(gece, "color:a", 0.0, 0.5)
	get_tree().call_group("canlilik", "konfeti")
	SesYoneticisi.efekt("yildiz", 0.0, -4.0)
	SesYoneticisi.pitir_sesi("sevinc", 0.0)
	_hopla(pasta)
	_tur_bitti(2.2)


func _kapandi() -> void:
	asama = ""
	_ufleme(false)
	gece.color.a = 0.0
	_temizle()
	balon = null
	mumlar.clear()
	tepsi.clear()
