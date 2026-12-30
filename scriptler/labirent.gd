extends "res://scriptler/oyun_tabani.gd"
## "Labirent": Pıtır labirentin bir köşesinde, aradığı şey (bir meyve, bir oyuncak) en uzak yerde durur.
## Çocuk parmağını yol boyunca sürükler ya da gideceği kareye dokunur; Pıtır duvara kadar o yöne yürür.
## Hedefe varınca Pıtır bulduğu şeyin adını söyler. Her seferinde yeni bir labirent kurulur (her yere tek
## yol vardır). Setler ilerledikçe büyür: 4×5 → 5×6 → 6×7. Yön bulma ve önden düşünme. Üç labirent bir set.

const UST := 380.0
const YONLER := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var sutun := 4
var satir := 5
var kare := 220.0
var kose := Vector2.ZERO
var gecit := {}                        # "x,y|x,y" → true: iki kare arasında duvar yok
var konum := Vector2i.ZERO
var hedef := Vector2i.ZERO
var hedef_ad := ""
var hedef_resmi: Control
var alan: Control


func _init() -> void:
	etkinlik = "labirent"
	set_turu = 3
	zemin_rengi = Color(0.86, 0.93, 0.8)
	zemin_odasi = "orman"
	pitir_boy = 200.0
	pitir_yeri = Vector2(440, 120)


func _dugme_ikonu() -> void:
	dugme.add_child(_panel(Vector2(26, 26), Vector2(72, 72), Color(1, 0.99, 0.95), 8, 5))
	dugme.add_child(_panel(Vector2(48, 26), Vector2(6, 44), CIZGI, 0, 0))
	dugme.add_child(_panel(Vector2(70, 54), Vector2(6, 44), CIZGI, 0, 0))
	dugme.add_child(_panel(Vector2(26, 70), Vector2(26, 6), CIZGI, 0, 0))


func _kuruldu() -> void:
	pitir_resmi.z_index = 2
	alan = Control.new()                         # parmak hangi karedeyse Pıtır oraya yürümeye çalışır
	alan.gui_input.connect(_parmak)
	kok.add_child(alan)


func izgara() -> Vector2i:
	return Vector2i(4, 5) if biten_set() < 2 else Vector2i(5, 6) if biten_set() < 4 else Vector2i(6, 7)


func _anahtar(a: Vector2i, b: Vector2i) -> String:
	if a.x > b.x or (a.x == b.x and a.y > b.y):
		return "%d,%d|%d,%d" % [b.x, b.y, a.x, a.y]
	return "%d,%d|%d,%d" % [a.x, a.y, b.x, b.y]


func acik(a: Vector2i, b: Vector2i) -> bool:
	return gecit.has(_anahtar(a, b))


func _icinde(h: Vector2i) -> bool:
	return h.x >= 0 and h.y >= 0 and h.x < sutun and h.y < satir


func kare_yeri(h: Vector2i) -> Vector2:
	return kose + Vector2(h.x, h.y) * kare


## Labirenti kurar: geri izlemeli gezinti (her kareye tek yol).
func _uret() -> void:
	gecit.clear()
	var gorulen := {Vector2i.ZERO: true}
	var yigin: Array[Vector2i] = [Vector2i.ZERO]
	while not yigin.is_empty():
		var h: Vector2i = yigin.back()
		var adaylar: Array = YONLER.map(func(y): return h + y).filter(func(k): return _icinde(k) and not gorulen.has(k))
		if adaylar.is_empty():
			yigin.pop_back()
			continue
		var k: Vector2i = adaylar.pick_random()
		gecit[_anahtar(h, k)] = true
		gorulen[k] = true
		yigin.append(k)


## Bir kareden öbürlerine uzaklık (adım sayısı) ve geliş yönü.
func _uzakliklar(bas: Vector2i) -> Dictionary:
	var u := {bas: 0}
	var kuyruk: Array[Vector2i] = [bas]
	while not kuyruk.is_empty():
		var h: Vector2i = kuyruk.pop_front()
		for y in YONLER:
			var k: Vector2i = h + y
			if _icinde(k) and acik(h, k) and not u.has(k):
				u[k] = u[h] + 1
				kuyruk.append(k)
	return u


## Pıtır'ın bulunduğu yerden hedefe giden yol (sınama kullanır).
func yol() -> Array:
	var u := _uzakliklar(hedef)
	var l := []
	var h := konum
	while h != hedef:
		for y in YONLER:
			var k: Vector2i = h + y
			if _icinde(k) and acik(h, k) and u.get(k, 9999) < u[h]:
				h = k
				break
		l.append(h)
	return l


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	_temizle()
	var g := izgara()
	sutun = g.x
	satir = g.y
	kare = minf(220.0, minf(960.0 / sutun, 1250.0 / satir))
	kose = Vector2((SAHNE.x - sutun * kare) / 2.0, UST)
	alan.position = kose
	alan.size = Vector2(sutun, satir) * kare
	_uret()
	konum = Vector2i(0, satir - 1)
	var u := _uzakliklar(konum)
	hedef = konum
	for h in u:
		if u[h] > u[hedef]:
			hedef = h
	kutu.add_child(_panel(kose - Vector2(8, 8), Vector2(sutun, satir) * kare + Vector2(16, 16), Color(1, 0.99, 0.95), 16, 0))
	var kalin := 14.0
	for x in sutun:
		for y in satir:
			var h := Vector2i(x, y)
			if x + 1 < sutun and not acik(h, h + Vector2i(1, 0)):
				_duvar(kare_yeri(h) + Vector2(kare - kalin / 2.0, -kalin / 2.0), Vector2(kalin, kare + kalin))
			if y + 1 < satir and not acik(h, h + Vector2i(0, 1)):
				_duvar(kare_yeri(h) + Vector2(-kalin / 2.0, kare - kalin / 2.0), Vector2(kare + kalin, kalin))
	_duvar(kose - Vector2(kalin, kalin), Vector2(sutun * kare + kalin * 2.0, kalin))
	_duvar(kose + Vector2(-kalin, satir * kare), Vector2(sutun * kare + kalin * 2.0, kalin))
	_duvar(kose - Vector2(kalin, 0), Vector2(kalin, satir * kare))
	_duvar(kose + Vector2(sutun * kare, 0), Vector2(kalin, satir * kare))
	hedef_ad = _nesneler(1)[0]
	hedef_resmi = R.yap(hedef_ad, kare * 0.72)
	hedef_resmi.position = kare_yeri(hedef) + Vector2(kare, kare) * 0.14
	hedef_resmi.pivot_offset = Vector2(kare, kare) * 0.36
	kutu.add_child(hedef_resmi)
	var nabiz := hedef_resmi.create_tween().set_loops()
	nabiz.tween_property(hedef_resmi, "scale", Vector2(1.12, 1.12), 0.5)
	nabiz.tween_property(hedef_resmi, "scale", Vector2.ONE, 0.5)
	pitir_resmi.size = Vector2(kare, kare) * 0.9
	pitir_resmi.position = _pitir_yeri(konum)
	_poz("merak_yana")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(0.6).timeout
	if benim != sira:
		return
	kilitli = false


func _duvar(yer: Vector2, boyut: Vector2) -> void:
	var d := _panel(yer, boyut, CIZGI, 6, 0)
	kutu.add_child(d)


func _pitir_yeri(h: Vector2i) -> Vector2:
	return kare_yeri(h) + Vector2(kare, kare) * 0.05


func _parmak(event: InputEvent) -> void:
	var basildi: bool = event is InputEventMouseButton and event.pressed
	if basildi or (event is InputEventMouseMotion and event.button_mask != 0):
		var h := Vector2i(int(event.position.x / kare), int(event.position.y / kare))
		if _icinde(h) and not git(h) and basildi and h != konum:
			SesYoneticisi.efekt("boing", 0.1, -8.0)


## Pıtır dokunulan kareye doğru, duvara kadar düz yürür. Yürüyebildiyse true döner.
func git(h: Vector2i) -> bool:
	if kilitli or h == konum or (h.x != konum.x and h.y != konum.y):
		return false
	var yon := Vector2i(signi(h.x - konum.x), signi(h.y - konum.y))
	var adim := 0
	while konum != h and acik(konum, konum + yon):
		konum += yon
		adim += 1
	if adim == 0:
		return false
	_poz("yurume_1" if (konum.x + konum.y) % 2 == 0 else "yurume_2")
	pitir_resmi.create_tween().tween_property(pitir_resmi, "position", _pitir_yeri(konum), 0.1 * adim)
	SesYoneticisi.efekt("tik", 0.15, -10.0)
	if konum == hedef:
		_vardi()
	return true


func _vardi() -> void:
	var benim := sira
	kilitli = true
	await get_tree().create_timer(0.3).timeout
	if benim != sira:
		return
	SesYoneticisi.efekt("ding", 0.05)
	var tw := hedef_resmi.create_tween()
	tw.tween_property(hedef_resmi, "scale", Vector2(1.5, 1.5), 0.15)
	tw.tween_property(hedef_resmi, "scale", Vector2.ZERO, 0.25)
	_tur_bitti(maxf(Kelimeler.hemen(hedef_ad), 0.5) + 0.9)


func _kapandi() -> void:
	_temizle()
	pitir_resmi.size = Vector2(pitir_boy, pitir_boy)
	pitir_resmi.position = pitir_yeri
