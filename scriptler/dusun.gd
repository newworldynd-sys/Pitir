extends CanvasLayer
## "Düşün": üç tür akıl sorusu, sırayla. Beş soru bir settir.
## - farkli: dört karttan üçü aynıdır; çocuk farklı olana dokunur.
## - oruntu: bir sıra yinelenir (elma, muz, elma, muz, elma, ?); çocuk boşluğa geleni seçer.
## - sirala: aynı nesnenin üç (sonra dört) boyu karışık durur; çocuk küçükten büyüğe sırayla dokunur, her biri basamağına uçar.
##   Üç setten sonra kimi zaman rakamlar sıralanır (2, 3, 4): her dokunuşta sayı söylenir.
##   Tek sayılı setlerde sıralama bir önce–sonra hikâyesidir (tohum, filiz, çiçek; yumurta, çatlak yumurta, civciv):
##   çocuk olanları sırasıyla dizer, bitince resimler sırayla hoplar.
## - kac: ekranda bir ile beş arası nesne durur; çocuk doğru rakama dokunur. Üç setten sonra (sesleri hazırsa) ona kadar.
## - boyut: aynı nesnenin üç boyu durur; Pıtır "büyük" ya da "küçük" der (sesleri hazırsa setin son sorusu).
## - zit: zıt anlamlı iki resim durur (sıcak–soğuk, dolu–boş, açık–kapalı, hızlı–yavaş, gündüz–gece); Pıtır birini söyler.
##   Setin son sorusu boyut ile zıt arasında dönüşür; sesleri hazır olmayan çift sorulmaz.
## Doğru cevabın adı (ya da sayısı) söylenir. Yanlışta kart sallanıp solar; ceza, süre, puan yoktur.
## Bitirilen set arttıkça örüntüler uzar (AB, sonra AAB/ABB, sonra ABC) ve seçenek sayısı artar; dört setten sonra örüntünün boşluğu ortada da olabilir.

signal acildi
signal kapandi

const SAHNE := Vector2(1080, 1920)
const TASMA := Vector2(900, 900)
const ZEMIN := Color(0.88, 0.95, 0.98)
const CIZGI := Color(0.31, 0.11, 0.02)
const YAZI_TIPI := "res://yazitipi/harf.ttf"
const R := preload("res://scriptler/kelime_resmi.gd")
const SET_TURU := 5
const SIRA := ["farkli", "oruntu", "kac", "sirala", "farkli"]
const ORUNTULER := [[[0, 1]], [[0, 1], [0, 0, 1], [0, 1, 1]], [[0, 0, 1], [0, 1, 1], [0, 1, 2]]]
## Önce–sonra hikâyeleri: [resim, söylenecek kelime ("" = sessiz)] üçlüleri, olduğu sırayla.
const HIKAYELER := [
	[["bahce/tohum", "tohum"], ["bahce/filiz_1", ""], ["bahce/cicek", "cicek"]],
	[["civciv/yumurta", "yumurta"], ["civciv/yumurta_catlak", ""], ["civciv/civciv", "civciv"]],
	[["civciv/yumurta", "yumurta"], ["civciv/civciv", "civciv"], ["civciv/tavuk", "tavuk"]],
	[["agac/agac_1", ""], ["agac/agac_3", ""], ["agac/agac_5", "agac"]],
]
const ORUNTU_BOYU := 6                 # son yuva soru işaretidir
const SORU_Y := 690.0                  # soru alanının ortası
const SECENEK_Y := 1130.0

var dugme: Button
var kok: Control
var pitir_resmi: TextureRect
var kutu: Control
var yildizlar: Array[TextureRect] = []
var kartlar: Array[Button] = []
var tur := "farkli"
var cevap := ""                        # doğru kartın adı
var soylenecek := ""                   # doğru bilinince söylenen kelime
var yuva: Control                      # örüntüdeki boş yer
var basamaklar: Array[Control] = []    # sıralamanın yuvaları, küçükten büyüğe
var sira_sozleri: Array = []           # sıralamada her dokunuşta söylenen kelime ("" = sessiz)
var sira_adim := 0
var yanildi := false                   # bu soruda yanlış karta dokunuldu (akıllı tekrar)
var hikaye := false                    # sıralama sorusu bir önce–sonra hikâyesi mi
var tur_no := 0
var kilitli := true
var sira := 0


func _ready() -> void:
	layer = 16
	dugme = Button.new()
	dugme.size = Vector2(124, 124)
	var st := _stil(Color(1, 0.96, 0.88, 0.95), 62, 6)
	for ad in ["normal", "hover", "pressed", "focus"]:
		dugme.add_theme_stylebox_override(ad, st)
	for i in 3:                               # küçük örüntü: kırmızı, mavi, kırmızı
		var b := _resim_renkli("balon/yuvarlak_dolgu", 44.0, R.RENK["kirmizi" if i != 1 else "mavi"])
		b.position = Vector2(8 + i * 33, 40)
		dugme.add_child(b)
	dugme.pressed.connect(ac)
	add_child(dugme)

	kok = Control.new()
	kok.size = SAHNE
	kok.visible = false
	add_child(kok)
	var zemin := ColorRect.new()
	zemin.color = ZEMIN
	zemin.position = -TASMA
	zemin.size = SAHNE + TASMA * 2.0
	zemin.mouse_filter = Control.MOUSE_FILTER_STOP
	kok.add_child(zemin)

	pitir_resmi = _resim("karakter/merak_yana", 320.0)
	pitir_resmi.position = Vector2(380, 50)
	kok.add_child(pitir_resmi)
	kutu = Control.new()
	kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(kutu)
	for i in SET_TURU:
		var y := _resim("efektler/yildiz", 96.0)
		y.position = Vector2(540 - SET_TURU * 60 + i * 120 + 12, 1590)
		y.pivot_offset = Vector2(48, 48)
		kok.add_child(y)
		yildizlar.append(y)

	var kapat_dugme := TextureButton.new()
	kapat_dugme.texture_normal = load("res://gorseller/ikonlar/kapat.png")
	kapat_dugme.ignore_texture_size = true
	kapat_dugme.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	kapat_dugme.position = Vector2(24, 24)
	kapat_dugme.size = Vector2(130, 130)
	kapat_dugme.pressed.connect(kapat)
	kok.add_child(kapat_dugme)


func acik_mi() -> bool:
	return kok.visible


func ac() -> void:
	if kok.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	Kelimeler.sus()
	SesYoneticisi.pitir_sus()
	kok.visible = true
	kok.modulate.a = 0.0
	kok.create_tween().tween_property(kok, "modulate:a", 1.0, 0.2)
	dugme.visible = false
	sira += 1
	acildi.emit()
	tur_no = 0
	for y in yildizlar:
		y.modulate = Color(0.45, 0.3, 0.2, 0.22)
	_tur_basla()


func kapat() -> void:
	if not kok.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	sira += 1
	kilitli = true
	Kelimeler.sus()
	kok.visible = false
	dugme.visible = true
	OyunDurumu.kaydet()
	kapandi.emit()


func _biten_set() -> int:
	return int(OyunDurumu.veri.get("etkinlik", {}).get("dusun", 0))


## Resmi ve sesi hazır nesnelerden karışık bir liste.
func _nesneler(adet: int) -> Array:
	var havuz: Array = R.NESNE.keys().filter(func(a): return R.var_mi(a) and Kelimeler.sesi_var(a))
	havuz.shuffle()
	return havuz.slice(0, adet)


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	for c in kutu.get_children():
		c.queue_free()
	kartlar.clear()
	yuva = null
	basamaklar.clear()
	yanildi = false
	tur = SIRA[tur_no % SIRA.size()]
	if tur_no == SET_TURU - 1:         # son soru: sesleri hazırsa büyük–küçük ya da bir zıt çift, setten sete dönüşümlü
		var boyut_hazir: bool = Kelimeler.sesi_var("buyuk") and Kelimeler.sesi_var("kucuk")
		var zit_hazir := not hazir_zitlar().is_empty()
		if zit_hazir and (_biten_set() % 2 == 1 or not boyut_hazir):
			tur = "zit"
		elif boyut_hazir:
			tur = "boyut"
	match tur:
		"boyut": _boyut_kur()
		"zit": _zit_kur()
		"farkli": _farkli_kur()
		"oruntu": _oruntu_kur()
		"sirala": _sirala_kur()
		"kac": _kac_kur()
	for i in kartlar.size():
		var k := kartlar[i]
		k.scale = Vector2.ZERO
		var tw := k.create_tween()
		tw.tween_interval(0.07 * i)
		tw.tween_property(k, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_poz("merak_yana")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(0.55).timeout
	if benim != sira:
		return
	if tur in ["boyut", "zit"]:        # bu soruda ne arandığını Pıtır söyler
		await get_tree().create_timer(Kelimeler.hemen(soylenecek) + 0.1).timeout
		if benim != sira:
			return
	kilitli = false


## Aynı nesnenin üç boyu; Pıtır "büyük" ya da "küçük" der.
func _boyut_kur() -> void:
	var ad: String = _nesneler(1)[0]
	cevap = ["buyuk", "kucuk"].pick_random()
	soylenecek = cevap
	var boylar := [["kucuk", 110.0], ["orta", 180.0], ["buyuk", 260.0]]
	boylar.shuffle()
	_secenekleri_diz(boylar.map(func(b): return [R.yap(ad, b[1]), b[0]]), 310.0)
	for k in kartlar:
		k.position.y = SORU_Y - 60.0


## Resmi ve iki sesi de hazır zıt çiftler.
func hazir_zitlar() -> Array:
	return R.ZIT.filter(func(c): return c.all(func(a): return R.var_mi(a) and Kelimeler.sesi_var(a)))


## Zıt anlamlı iki resim; Pıtır birini söyler.
func _zit_kur() -> void:
	var cift: Array = hazir_zitlar().pick_random().duplicate()
	cevap = cift.pick_random()
	soylenecek = cevap
	cift.shuffle()
	_secenekleri_diz(cift.map(func(a): return [R.yap(a, 320.0), a]), 400.0)
	for k in kartlar:
		k.position.y = SORU_Y + 40.0


func _farkli_kur() -> void:
	var n := _nesneler(2)
	cevap = n[1]
	soylenecek = n[1]
	var deste := [n[0], n[0], n[0], n[1]]
	deste.shuffle()
	var gen := 340.0
	var ara := 40.0
	var sol := (SAHNE.x - 2 * gen - ara) / 2.0
	for i in 4:
		var k := _kart(R.yap(deste[i], gen - 70.0), deste[i], Vector2(gen, gen))
		k.position = Vector2(sol + (i % 2) * (gen + ara), 480.0 + (i / 2) * (gen + ara))


func _oruntu_kur() -> void:
	var duzey := clampi(_biten_set() / 2, 0, ORUNTULER.size() - 1)
	var kalip: Array = ORUNTULER[duzey].pick_random()
	# ilk setlerde renkli balonlar, sonra nesneler
	var ogeler: Array = R.RENK.keys() if _biten_set() < 1 or randf() < 0.4 else _nesneler(4)
	if ogeler.size() == R.RENK.size():
		ogeler = ["kirmizi", "mavi", "sari", "yesil"]
		ogeler.shuffle()
	var boyut := 150.0
	var ara := 12.0
	var sol := (SAHNE.x - ORUNTU_BOYU * boyut - (ORUNTU_BOYU - 1) * ara) / 2.0
	var bos := ORUNTU_BOYU - 1                       # dört setten sonra boşluk ortada da olabilir
	if _biten_set() >= 4 and randf() < 0.5:
		bos = randi_range(kalip.size(), ORUNTU_BOYU - 2)
	for i in ORUNTU_BOYU:
		var yer := Vector2(sol + i * (boyut + ara), SORU_Y - boyut / 2.0)
		if i != bos:
			var r := R.yap(ogeler[kalip[i % kalip.size()]], boyut)
			r.position = yer
			kutu.add_child(r)
		else:
			var p := Panel.new()
			p.position = yer
			p.size = Vector2(boyut, boyut)
			p.pivot_offset = p.size / 2.0
			p.mouse_filter = Control.MOUSE_FILTER_IGNORE
			p.add_theme_stylebox_override("panel", _stil(Color(1, 1, 1, 0.7), 30, 6))
			var s := _etiket("?", 96)
			s.size = p.size
			p.add_child(s)
			kutu.add_child(p)
			yuva = p
			var tw := p.create_tween().set_loops()
			tw.tween_property(p, "scale", Vector2(1.08, 1.08), 0.5).set_trans(Tween.TRANS_SINE)
			tw.tween_property(p, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_SINE)
	cevap = ogeler[kalip[bos % kalip.size()]]
	soylenecek = cevap
	var adet := 2 if _biten_set() < 2 else 3
	var secenekler: Array = []
	for i in ogeler.size():                       # önce kalıpta geçenler, sonra çeldirici
		if i <= kalip.max() or secenekler.size() < adet:
			secenekler.append(ogeler[i])
	secenekler.shuffle()
	_secenekleri_diz(secenekler.map(func(a): return [R.yap(a, 230.0), a]), 300.0)


## Küçükten büyüğe sıralama: üstte yükselen basamaklar, altta karışık kartlar.
func _sirala_kur() -> void:
	hikaye = _biten_set() % 2 == 1 and not hazir_hikayeler().is_empty()
	if hikaye:
		_hikaye_kur()
		return
	var adet := 3 if _biten_set() < 2 else 4
	var rakam := _biten_set() >= 3 and randf() < 0.4
	var ad: String = _nesneler(1)[0]
	var ilk := randi_range(1, kac_ust_siniri() - adet + 1)
	var gen := 300.0 if adet == 3 else 232.0
	var ara := 34.0 if adet == 3 else 22.0
	var sol := (SAHNE.x - adet * gen - (adet - 1) * ara) / 2.0
	var taban := SORU_Y + 150.0
	sira_sozleri.clear()
	sira_adim = 0
	var liste: Array = []
	for i in adet:
		var ic: float = (gen - 70.0) * (1.0 if rakam else lerpf(0.5, 1.0, float(i) / (adet - 1)))   # karttaki resmin boyu
		var boy: float = gen if rakam else ic + 44.0
		var p := Panel.new()
		p.size = Vector2(boy, boy)
		p.position = Vector2(sol + i * (gen + ara) + (gen - boy) / 2.0, taban - boy)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_theme_stylebox_override("panel", _stil(Color(1, 1, 1, 0.6), int(boy * 0.14), 6))
		kutu.add_child(p)
		basamaklar.append(p)
		if rakam:
			for yer in kac_yerleri(ilk + i):              # yuvada o kadar nokta: sayı ile rakam eşleşir
				var n := _resim_renkli("balon/yuvarlak_dolgu", 26.0, Color(0.31, 0.11, 0.02, 0.3))
				n.position = p.size / 2.0 + yer * 0.42 - Vector2(13, 13)
				p.add_child(n)
			var e := _etiket(str(ilk + i), 150)
			e.size = Vector2(gen - 50.0, gen - 50.0)
			liste.append([e, "s%d" % i])
			sira_sozleri.append(Kelimeler.SAYILAR[ilk + i - 1])
		else:
			liste.append([R.yap(ad, ic), "s%d" % i])
			sira_sozleri.append("kucuk" if i == 0 else "buyuk" if i == adet - 1 else "")
	var karisik := liste.duplicate()
	while karisik == liste:                           # zaten sıralı gelmesin
		karisik.shuffle()
	_secenekleri_diz(karisik, gen)
	for i in kartlar.size():
		kartlar[i].position.x = sol + i * (gen + ara)
	cevap = "s0"
	soylenecek = sira_sozleri[adet - 1]


## Bütün resimleri hazır hikâyeler.
func hazir_hikayeler() -> Array:
	return HIKAYELER.filter(func(h): return h.all(func(a): return ResourceLoader.exists("res://gorseller/%s.png" % a[0])))


## Önce–sonra: üç eş yuva (içlerinde bir, iki, üç nokta), altta karışık üç resim.
func _hikaye_kur() -> void:
	var h: Array = hazir_hikayeler().pick_random()
	var gen := 300.0
	var ara := 34.0
	var sol := (SAHNE.x - 3 * gen - 2 * ara) / 2.0
	sira_sozleri.clear()
	sira_adim = 0
	var liste: Array = []
	for i in 3:
		var p := Panel.new()
		p.size = Vector2(gen, gen)
		p.position = Vector2(sol + i * (gen + ara), SORU_Y + 150.0 - gen)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_theme_stylebox_override("panel", _stil(Color(1, 1, 1, 0.6), 42, 6))
		for yer in kac_yerleri(i + 1):
			var n := _resim_renkli("balon/yuvarlak_dolgu", 30.0, Color(0.31, 0.11, 0.02, 0.3))
			n.position = p.size / 2.0 + yer * 0.42 - Vector2(15, 15)
			p.add_child(n)
		kutu.add_child(p)
		basamaklar.append(p)
		liste.append([_resim(h[i][0], gen - 70.0), "s%d" % i])
		sira_sozleri.append(h[i][1])
	var karisik := liste.duplicate()
	while karisik == liste:
		karisik.shuffle()
	_secenekleri_diz(karisik, gen)
	for i in kartlar.size():
		kartlar[i].position.x = sol + i * (gen + ara)
	cevap = "s0"
	soylenecek = sira_sozleri[2]


## Sıradaki kart basamağına uçar; sonuncusu soruyu bitirir.
func _sirala_adim(k: Button) -> void:
	var p := basamaklar[sira_adim]
	k.disabled = true
	k.z_index = 1
	var tw := k.create_tween()
	tw.tween_property(k, "position", p.position + (p.size - k.size) / 2.0, 0.28).set_trans(Tween.TRANS_SINE)
	if p.size.x < k.size.x - 1.0:                    # boy sıralaması: kartın çerçevesi erir, resim basamağa oturur
		tw.parallel().tween_property(k, "self_modulate:a", 0.0, 0.28)
	else:
		tw.parallel().tween_property(k, "scale", Vector2.ONE * (p.size.x - 16.0) / k.size.x, 0.28)
	sira_adim += 1
	if sira_adim >= basamaklar.size():
		_dogru(k)
		return
	SesYoneticisi.efekt("pop", 0.1 + 0.08 * sira_adim, -4.0)
	if sira_sozleri[sira_adim - 1] != "":
		Kelimeler.hemen(sira_sozleri[sira_adim - 1])
	cevap = "s%d" % sira_adim


func _kac_kur() -> void:
	var ust := kac_ust_siniri()
	var n := randi_range(1, 5) if ust <= 5 or randf() < 0.4 else randi_range(6, ust)
	var zor: String = OyunDurumu.zor_sec(Kelimeler.SAYILAR.slice(0, ust))
	if zor != "":                                   # zorlanılan sayı daha sık sorulur
		n = Kelimeler.SAYILAR.find(zor) + 1
	var ad: String = _nesneler(1)[0]
	cevap = str(n)
	soylenecek = Kelimeler.SAYILAR[n - 1]
	var boyut := 190.0 if n <= 5 else 150.0
	for yer in kac_yerleri(n):
		var r := R.yap(ad, boyut)
		r.position = Vector2(540, SORU_Y) + yer - Vector2(boyut, boyut) / 2.0
		kutu.add_child(r)
	var rakamlar: Array = [n]
	var adet := 2 if _biten_set() < 2 else 3
	var diger: Array = [1, 2, 3, 4, 5] if n <= 5 else range(maxi(1, n - 3), mini(ust, n + 3) + 1)
	diger.shuffle()
	for d in diger:
		if rakamlar.size() < adet and not rakamlar.has(d):
			rakamlar.append(d)
	rakamlar.shuffle()
	_secenekleri_diz(rakamlar.map(func(d):
		var e := _etiket(str(d), 190)
		e.size = Vector2(230, 230)
		return [e, str(d)]), 300.0)


## "Kaç tane" sorusunun üst sınırı: ilk üç sette 5; sonra, altıdan ona sesler hazırsa 10.
func kac_ust_siniri() -> int:
	if _biten_set() < 3 or not ["alti", "yedi", "sekiz", "dokuz", "on"].all(func(a): return Kelimeler.sesi_var(a)):
		return 5
	return 10


## n nesnenin soru alanındaki yerleri (ortaya göre). Beşe kadar zar düzeni, sonrası iki sıra.
func kac_yerleri(n: int) -> Array:
	if n <= 5:
		return R.YILDIZ_YERI[n - 1].map(func(y): return y * 1.75)
	var l: Array = []
	var ustte := ceili(n / 2.0)
	for i in n:
		var sira_no := 0 if i < ustte else 1
		var adet := ustte if sira_no == 0 else n - ustte
		var k := i if sira_no == 0 else i - ustte
		l.append(Vector2((k - (adet - 1) / 2.0) * 170.0, -90.0 + sira_no * 180.0))
	return l


## [[içerik, ad], ...] kartlarını alt sıraya dizer.
func _secenekleri_diz(liste: Array, gen: float) -> void:
	var ara := 40.0
	var sol := (SAHNE.x - liste.size() * gen - (liste.size() - 1) * ara) / 2.0
	for i in liste.size():
		var k := _kart(liste[i][0], liste[i][1], Vector2(gen, gen))
		k.position = Vector2(sol + i * (gen + ara), SECENEK_Y)


func _kart(icerik: Control, ad: String, boyut: Vector2) -> Button:
	var k := Button.new()
	k.size = boyut
	k.pivot_offset = boyut / 2.0
	var st := _stil(Color(1, 0.99, 0.95), 42, 7)
	for a in ["normal", "hover", "pressed", "focus", "disabled"]:
		k.add_theme_stylebox_override(a, st)
	icerik.position = (boyut - icerik.size) / 2.0
	k.add_child(icerik)
	k.set_meta("ad", ad)
	k.pressed.connect(_secildi.bind(k))
	kutu.add_child(k)
	kartlar.append(k)
	return k


func _secildi(k: Button) -> void:
	if kilitli or k.disabled:
		return
	if k.get_meta("ad") == cevap:
		if not yanildi and tur != "sirala":
			OyunDurumu.zor_bildi(soylenecek)
		if tur == "sirala":
			_sirala_adim(k)
		else:
			_dogru(k)
	else:
		if not yanildi and tur != "sirala":
			OyunDurumu.zor_isaretle(soylenecek)       # sonra daha sık sorulur
		yanildi = true
		SesYoneticisi.efekt("boing", 0.1, -6.0)
		_poz("yan_bak")
		var x := k.position.x
		var tw := k.create_tween()
		for i in 3:
			tw.tween_property(k, "position:x", x + 16.0, 0.05)
			tw.tween_property(k, "position:x", x - 16.0, 0.05)
		tw.tween_property(k, "position:x", x, 0.05)
		if tur == "sirala":                            # sırası gelince yine gerekecek: solmaz
			return
		k.disabled = true
		tw.parallel().tween_property(k, "modulate", Color(1, 1, 1, 0.35), 0.3)
		if tur in ["boyut", "zit"]:
			Kelimeler.hemen(soylenecek)


func _dogru(k: Button) -> void:
	var benim := sira
	kilitli = true
	SesYoneticisi.efekt("ding", 0.05)
	_poz("sevinc")
	k.z_index = 1
	if tur == "oruntu" and yuva != null:              # kart örüntüdeki boşluğa uçar
		var olcek := yuva.size.x / k.size.x
		var tw := k.create_tween()
		tw.tween_property(k, "position", yuva.position + (yuva.size - k.size) / 2.0, 0.3).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(k, "scale", Vector2(olcek, olcek), 0.3)
		yuva.create_tween().tween_property(yuva, "modulate:a", 0.0, 0.2)
	elif tur != "sirala":
		var tw := k.create_tween()
		tw.tween_property(k, "scale", Vector2(1.15, 1.15), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(k, "scale", Vector2.ONE, 0.2)
	if tur == "sirala" and hikaye:                    # hikâye baştan sona bir kez canlanır
		for i in basamaklar.size():
			var kk: Button = kartlar.filter(func(c): return c.get_meta("ad") == "s%d" % i)[0]
			var p := basamaklar[i]
			var y0: float = p.position.y + (p.size.y - kk.size.y) / 2.0
			var th := kk.create_tween()
			th.tween_interval(0.4 + 0.25 * i)
			th.tween_property(kk, "position:y", y0 - 46.0, 0.14).set_ease(Tween.EASE_OUT)
			th.tween_property(kk, "position:y", y0, 0.18).set_ease(Tween.EASE_IN)
	for d in kartlar:
		if d != k and tur not in ["farkli", "sirala"]:
			d.create_tween().tween_property(d, "modulate:a", 0.0, 0.25)
	var y := yildizlar[tur_no]
	var ty := y.create_tween()
	ty.tween_property(y, "modulate", Color.WHITE, 0.15)
	ty.parallel().tween_property(y, "scale", Vector2(1.5, 1.5), 0.15)
	ty.tween_property(y, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(0.4).timeout
	if benim != sira:
		return
	var sn: float = Kelimeler.hemen(soylenecek)
	await get_tree().create_timer(maxf(sn, 0.4) + 0.5).timeout
	if benim != sira:
		return
	tur_no += 1
	if tur_no < SET_TURU:
		_tur_basla()
		return
	OyunDurumu.etkinlik_say("dusun")
	get_tree().call_group("canlilik", "konfeti")
	_poz("alkis")
	SesYoneticisi.efekt("yildiz", 0.0, -4.0)
	SesYoneticisi.pitir_sesi("sevinc", 0.0)
	await get_tree().create_timer(2.2).timeout
	if benim != sira:
		return
	tur_no = 0
	for s in yildizlar:
		s.modulate = Color(0.45, 0.3, 0.2, 0.22)
	_tur_basla()


func _poz(ad: String) -> void:
	pitir_resmi.texture = load("res://gorseller/karakter/%s.png" % ad)


func _etiket(metin: String, boyut: int) -> Label:
	var y := Label.new()
	y.text = metin
	y.add_theme_font_size_override("font_size", boyut)
	if ResourceLoader.exists(YAZI_TIPI):
		var f := FontVariation.new()
		f.base_font = load(YAZI_TIPI)
		f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 700}
		y.add_theme_font_override("font", f)
	y.add_theme_color_override("font_color", CIZGI)
	y.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	y.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	y.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return y


func _resim(ad: String, boyut: float) -> TextureRect:
	return _resim_renkli(ad, boyut, Color.WHITE)


func _resim_renkli(ad: String, boyut: float, renk: Color) -> TextureRect:
	var r := TextureRect.new()
	r.texture = load("res://gorseller/%s.png" % ad)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.size = Vector2(boyut, boyut)
	r.modulate = renk
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _stil(renk: Color, kose: int, kenar: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = renk
	st.border_color = CIZGI
	st.set_border_width_all(kenar)
	st.set_corner_radius_all(kose)
	st.shadow_color = Color(0, 0, 0, 0.14)
	st.shadow_size = 6
	return st
