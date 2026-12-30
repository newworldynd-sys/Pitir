extends "res://scriptler/oyun_tabani.gd"
## "Havai fişek": gece göğünde çocuk nereye dokunursa oraya bir fişek çıkar ve renkli bir şekil olarak açılır
## (daire, yıldız, kalp, çiçek). Doğru ya da yanlış yoktur; en küçükler için neden–sonuç oyunudur.
## Her dördüncü fişekte rengin adı söylenir ve bir yıldız yanar. Beş yıldızda büyük gösteri olur: gök kendiliğinden dolar.

const FISEK_TURU := 4
const PARCA := 40
const OMUR := 1.7
const CIKIS := 0.42
const EN_COK := 14                       # aynı anda açık patlama
const SEKILLER := ["daire", "yildiz", "kalp", "cicek"]
const NOTALAR := [0, 2, 4, 7, 9, 12, 14, 16]

var gok: Control
var fisekler: Array = []                 # {"bas", "yer", "t", "renk", "renk2", "sekil", "boy", "acildi"}
var yildiz_yeri: Array = []
var sayi := 0                            # bu turda atılan
var zaman := 0.0
var gosteri := 0.0                       # kalan kendiliğinden gösteri süresi
var gosteri_sayac := 0.0
var son_renk := ""


func _init() -> void:
	etkinlik = "havai"
	set_turu = 5
	zemin_rengi = Color(0.1, 0.11, 0.29)
	pitir_boy = 330.0
	pitir_yeri = Vector2(375, 1330)


func _dugme_ikonu() -> void:
	var gece := _panel(Vector2(10, 10), Vector2(104, 104), Color(0.13, 0.14, 0.36), 52, 0)
	dugme.add_child(gece)
	for i in 10:
		var c: Color = R.RENK.values()[i % R.RENK.size()]
		var y := Vector2(62, 62) + Vector2.from_angle(TAU * i / 10.0) * (36.0 if i % 2 == 0 else 24.0)
		dugme.add_child(_panel(y - Vector2(7, 7), Vector2(14, 14), c, 7, 0))
	dugme.add_child(_panel(Vector2(54, 54), Vector2(16, 16), Color.WHITE, 8, 0))


func _kuruldu() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for i in 60:
		yildiz_yeri.append([Vector2(r.randf_range(-200, 1280), r.randf_range(-500, 1350)), r.randf_range(2.0, 5.0), r.randf() * TAU])
	gok = Control.new()
	gok.position = -TASMA
	gok.size = SAHNE + TASMA * 2.0
	gok.mouse_filter = Control.MOUSE_FILTER_STOP
	gok.draw.connect(_ciz)
	gok.gui_input.connect(_gok_girdi)
	kok.add_child(gok)
	kok.move_child(gok, 1)


func _tur_basla() -> void:
	sayi = 0
	kilitli = false
	_poz("merak_yana")


func _gok_girdi(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		at(event.position - TASMA)


## Fişek atar (sınama da çağırır). Set arasında da atılabilir: ekran hiç cevapsız kalmaz, yalnız sayılmaz.
func at(yer: Vector2, sayilsin: bool = true) -> void:
	if fisekler.size() >= EN_COK:
		return
	yer.y = clampf(yer.y, -300.0, 1250.0)
	var renkler: Array = R.RENK.keys().filter(func(a): return a != son_renk)
	son_renk = renkler.pick_random()
	fisekler.append({"bas": Vector2(lerpf(540.0, yer.x, 0.6), 1560.0), "yer": yer, "t": 0.0, "renk": R.RENK[son_renk],
		"renk2": R.RENK.values().pick_random(), "sekil": SEKILLER.pick_random(), "boy": randf_range(190.0, 270.0), "acildi": false})
	SesYoneticisi.efekt_ya("vuu", "pop", 0.2, -12.0)
	if not sayilsin or kilitli:
		return
	sayi += 1
	if sayi >= FISEK_TURU:
		var son := tur_no == set_turu - 1
		if son:
			gosteri = 4.0
		_tur_bitti(maxf(Kelimeler.hemen(son_renk), 0.6) + (4.0 if son else 0.3))


func _process(delta: float) -> void:
	if not kok.visible:
		return
	zaman += delta
	if gosteri > 0.0:
		gosteri -= delta
		gosteri_sayac -= delta
		if gosteri_sayac <= 0.0:
			gosteri_sayac = 0.24
			at(Vector2(randf_range(130, 950), randf_range(200, 1100)), false)
	for f in fisekler:
		f["t"] += delta
		if not f["acildi"] and f["t"] >= CIKIS:
			f["acildi"] = true
			SesYoneticisi.efekt("pop", 0.25, -5.0)
			var p := SesYoneticisi.efekt("yildiz", 0.0, -14.0)
			if p:
				p.pitch_scale = pow(2.0, NOTALAR.pick_random() / 12.0) * 0.8
			if not kilitli:
				_poz("sevinc" if randf() < 0.6 else "sasirma")
	fisekler = fisekler.filter(func(f): return f["t"] < CIKIS + OMUR)
	gok.queue_redraw()


## Şeklin i. parçasının yönü ve uzaklığı (1 = tam boy).
static func sekil_noktasi(sekil: String, oran: float) -> Vector2:
	var a := TAU * oran
	match sekil:
		"yildiz":
			var k := oran * 10.0
			var i := int(k)
			var p1 := Vector2.from_angle(TAU * i / 10.0 - PI / 2.0) * (1.0 if i % 2 == 0 else 0.45)
			var p2 := Vector2.from_angle(TAU * (i + 1) / 10.0 - PI / 2.0) * (1.0 if i % 2 == 1 else 0.45)
			return p1.lerp(p2, k - i)
		"kalp":
			return Vector2(16.0 * pow(sin(a), 3.0), -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))) / 17.0
		"cicek":
			return Vector2.from_angle(a) * (0.68 + 0.32 * cos(6.0 * a))
	return Vector2.from_angle(a)


func _ciz() -> void:
	gok.draw_set_transform(TASMA)
	for y in yildiz_yeri:
		gok.draw_circle(y[0], y[1], Color(1, 1, 0.85, 0.45 + 0.4 * sin(zaman * 1.5 + y[2])))
	gok.draw_circle(Vector2(900, 330), 74.0, Color(1.0, 0.95, 0.72))        # hilal
	gok.draw_circle(Vector2(868, 308), 66.0, zemin_rengi)
	for t in [[Vector2(120, 2120), 640.0, Color(0.13, 0.2, 0.36)], [Vector2(980, 2160), 680.0, Color(0.15, 0.24, 0.4)], [Vector2(540, 2330), 740.0, Color(0.18, 0.31, 0.43)]]:
		gok.draw_circle(t[0], t[1], t[2])                                       # tepeler
	gok.draw_rect(Rect2(-900, 1960, 2900, 900), Color(0.18, 0.31, 0.43))
	for f in fisekler:
		if not f["acildi"]:
			var o: float = 1.0 - pow(1.0 - f["t"] / CIKIS, 2.0)
			for k in 7:
				var p: Vector2 = f["bas"].lerp(f["yer"], maxf(0.0, o - k * 0.035))
				gok.draw_circle(p, 10.0 - k, Color(1.0, 0.92, 0.6, 1.0 - k * 0.13))
			continue
		var t: float = (f["t"] - CIKIS) / OMUR
		var acilim := 1.0 - pow(1.0 - minf(1.0, t * 1.9), 3.0)
		var sol := 1.0 - smoothstep(0.55, 1.0, t)
		var dus := Vector2(0, 90.0 * t * t)
		for k in 6:                               # yumuşak ışıma
			gok.draw_circle(f["yer"], f["boy"] * (0.3 + acilim) * (1.0 - k * 0.15), Color(f["renk"], 0.045 * sol))
		for i in PARCA:
			var yon := sekil_noktasi(f["sekil"], i / float(PARCA))
			var r := (15.0 * (1.0 - t * 0.6)) * (0.75 + 0.35 * sin(zaman * 18.0 + i * 2.0))
			var p: Vector2 = f["yer"] + yon * f["boy"] * acilim + dus
			gok.draw_line(f["yer"] + yon * f["boy"] * acilim * 0.72 + dus * 0.7, p, Color(f["renk"], 0.45 * sol), 7.0)
			gok.draw_circle(p, r, Color(f["renk"].lightened(0.15), sol))
			if i % 2 == 0:
				gok.draw_circle(f["yer"] + yon * f["boy"] * acilim * 0.5 + dus, r * 0.8, Color(f["renk2"].lightened(0.2), sol))
		gok.draw_circle(f["yer"], 34.0 * (1.0 - minf(1.0, t * 3.0)), Color.WHITE)


func _kapandi() -> void:
	fisekler.clear()
	gosteri = 0.0
