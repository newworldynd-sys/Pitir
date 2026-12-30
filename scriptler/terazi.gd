extends "res://scriptler/oyun_tabani.gd"
## "Terazi": sol kefede birkaç meyve, sağ kefede daha azı durur; terazi ağır yana eğiktir.
## Çocuk alttaki rakamlardan "kaç tane daha" gerektiğini seçer; o kadar meyve sağ kefeye konur.
## Kefeler eşitlenirse terazi düzelir ("eşit"), sayı söylenir. Az ya da çok gelirse terazi öbür yana
## eğik kalır, eklenenler geri alınır ve kart solar. Toplamaya giriş: 3 ile kaç 5 eder?
## Her kefenin üstünde içindeki meyve sayısı yazar. Beş soru bir settir; setler ilerledikçe sayılar büyür.

const MIL := Vector2(540, 600)         # terazinin döndüğü nokta
const KOL := 330.0                     # kolun yarı boyu
const ASKI := 190.0                    # kefenin koldan sarkma boyu
const MEYVE := 84.0
const SECENEK_Y := 1330.0
const MEYVELER := ["elma", "armut", "cilek", "muz", "havuc"]

var kol: Control
var kefeler: Array[Control] = []       # sol, sağ
var ipler: Array[Line2D] = []
var etiketler: Array[Label] = []
var sayilar := [0, 0]
var meyve := "elma"
var cevap := 0
var kartlar: Array[Button] = []
var eklenenler: Array = []
var yanildi := false


func _init() -> void:
	etkinlik = "terazi"
	set_turu = 5
	zemin_rengi = Color(0.9, 0.96, 0.9)
	zemin_odasi = "mutfak"


func _dugme_ikonu() -> void:
	dugme.add_child(_panel(Vector2(58, 34), Vector2(8, 62), CIZGI, 3, 0))
	var k := _panel(Vector2(18, 40), Vector2(88, 8), CIZGI, 3, 0)
	k.pivot_offset = Vector2(44, 4)
	k.rotation = -0.22
	dugme.add_child(k)
	dugme.add_child(_panel(Vector2(8, 66), Vector2(36, 12), Color(1.0, 0.84, 0.2), 6, 3))
	dugme.add_child(_panel(Vector2(80, 46), Vector2(36, 12), Color(1.0, 0.84, 0.2), 6, 3))


func _kuruldu() -> void:
	kok.add_child(_panel(MIL + Vector2(-16, 0), Vector2(32, 560), Color(0.8, 0.56, 0.34), 12))      # direk
	kok.add_child(_panel(MIL + Vector2(-190, 540), Vector2(380, 46), Color(0.8, 0.56, 0.34), 20))   # taban
	for i in 2:
		var ip := Line2D.new()
		ip.width = 7.0
		ip.default_color = CIZGI
		kok.add_child(ip)
		ipler.append(ip)
	kol = Control.new()
	kol.position = MIL
	kol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kol.add_child(_panel(Vector2(-KOL - 20.0, -13), Vector2(KOL * 2.0 + 40.0, 26), Color(0.93, 0.7, 0.42), 13))
	kok.add_child(kol)
	kok.add_child(_panel(MIL - Vector2(24, 24), Vector2(48, 48), Color(1.0, 0.84, 0.2), 24))        # mil
	for i in 2:
		var kefe := Control.new()
		kefe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kefe.add_child(_panel(Vector2(-160, 0), Vector2(320, 44), Color(1.0, 0.84, 0.2), 22))
		kok.add_child(kefe)
		kefeler.append(kefe)
		var e := _etiket("", 110)
		e.size = Vector2(160, 130)
		kok.add_child(e)
		etiketler.append(e)
	_yerlestir()


## Kefeler kolun uçlarından sarkar; her karede kolun dönüşüne göre yerleşir.
func _yerlestir() -> void:
	for i in 2:
		var uc: Vector2 = MIL + Vector2(-KOL if i == 0 else KOL, 0).rotated(kol.rotation)
		kefeler[i].position = uc + Vector2(0, ASKI)
		ipler[i].points = PackedVector2Array([kefeler[i].position + Vector2(-150, 6), uc, kefeler[i].position + Vector2(150, 6)])
		etiketler[i].position = Vector2(uc.x - 80.0, kefeler[i].position.y + 60.0)


func _process(_delta: float) -> void:
	if kok.visible:
		_yerlestir()


func ust_sinir() -> int:
	return 5 if biten_set() < 2 else 7 if biten_set() < 4 else 9


## Kefeye bir meyve koyar; kefenin içinde üçerli sıralar halinde dizilir.
func _koy(i: int) -> Control:
	var n: int = sayilar[i]
	var m := R.yap(meyve, MEYVE)
	m.position = Vector2(-138.0 + (n % 3) * 96.0, -MEYVE + 6.0 - (n / 3) * (MEYVE - 12.0))
	m.pivot_offset = Vector2(MEYVE, MEYVE) / 2.0
	m.scale = Vector2.ZERO
	m.create_tween().tween_property(m, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	kefeler[i].add_child(m)
	sayilar[i] = n + 1
	etiketler[i].text = str(sayilar[i])
	return m


func _dengele(sure: float = 0.6) -> void:
	var hedef := clampf((sayilar[1] - sayilar[0]) * 0.075, -0.3, 0.3)
	kol.create_tween().tween_property(kol, "rotation", hedef, sure).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	yanildi = false
	_temizle()
	kartlar.clear()
	eklenenler.clear()
	for i in 2:
		for c in kefeler[i].get_children().slice(1):
			c.queue_free()
		sayilar[i] = 0
	meyve = MEYVELER.filter(func(a): return R.var_mi(a)).pick_random()
	var sol := randi_range(2, ust_sinir())
	cevap = randi_range(1, mini(sol - 1, 5))
	var zor: String = OyunDurumu.zor_sec(Kelimeler.SAYILAR.slice(0, mini(sol - 1, 5)))
	if zor != "":
		cevap = Kelimeler.SAYILAR.find(zor) + 1
	for n in sol:
		_koy(0)
	for n in sol - cevap:
		_koy(1)
	etiketler[1].text = str(sayilar[1])
	_dengele(0.8)
	var secenekler: Array = [cevap]
	var diger: Array = [1, 2, 3, 4, 5]
	diger.shuffle()
	for d in diger:
		if secenekler.size() < (2 if biten_set() < 1 else 3) and not secenekler.has(d):
			secenekler.append(d)
	secenekler.sort()
	var gen := 260.0
	var ara := 50.0
	var x0 := (SAHNE.x - secenekler.size() * gen - (secenekler.size() - 1) * ara) / 2.0
	for i in secenekler.size():
		var e := _etiket(str(secenekler[i]), 170)
		e.size = Vector2(200, 200)
		var k := _kart(e, str(secenekler[i]), Vector2(gen, gen), _secildi)
		k.position = Vector2(x0 + i * (gen + ara), SECENEK_Y)
		k.scale = Vector2.ZERO
		var tw := k.create_tween()
		tw.tween_interval(0.5 + 0.07 * i)
		tw.tween_property(k, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		kartlar.append(k)
	_poz("merak_yana")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(1.1).timeout
	if benim != sira:
		return
	kilitli = false


func _secildi(k: Button) -> void:
	if kilitli or k.disabled:
		return
	var benim := sira
	kilitli = true
	var n := int(k.get_meta("ad"))
	eklenenler.clear()
	for i in n:                                   # seçilen kadar meyve sağ kefeye konur
		eklenenler.append(_koy(1))
		SesYoneticisi.efekt("pop", 0.1 + 0.06 * i, -5.0)
		await get_tree().create_timer(0.22).timeout
		if benim != sira:
			return
	_dengele()
	await get_tree().create_timer(0.8).timeout
	if benim != sira:
		return
	if sayilar[1] == sayilar[0]:
		if not yanildi:
			OyunDurumu.zor_bildi(Kelimeler.SAYILAR[cevap - 1])
		SesYoneticisi.efekt("ding", 0.05)
		for d in kartlar:
			if d != k:
				d.create_tween().tween_property(d, "modulate:a", 0.0, 0.25)
		var sn: float = Kelimeler.hemen("esit")
		await get_tree().create_timer(sn + 0.15).timeout
		if benim != sira:
			return
		_tur_bitti(maxf(Kelimeler.hemen(Kelimeler.SAYILAR[cevap - 1]), 0.4) + 0.8)
		return
	if not yanildi:                               # eşit olmadı: eklenenler geri alınır
		OyunDurumu.zor_isaretle(Kelimeler.SAYILAR[cevap - 1])
	yanildi = true
	_salla(k)
	await get_tree().create_timer(0.7).timeout
	if benim != sira:
		return
	for m in eklenenler:
		m.queue_free()
	sayilar[1] -= eklenenler.size()
	etiketler[1].text = str(sayilar[1])
	eklenenler.clear()
	_dengele()
	_poz("merak_yana")
	kilitli = false
