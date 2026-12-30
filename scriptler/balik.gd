extends "res://scriptler/oyun_tabani.gd"
## "Balık tut": denizde üstünde rakam yazan balıklar yüzer. Pıtır bir sayı söyler ve balonunda o kadar
## yıldız gösterir; çocuk o rakamı taşıyan balığa dokunur. Doğru balık kovaya atlar. Yanlış balık
## kaçar. Sayıyı duymak, miktarı görmek ve rakamı tanımak aynı anda çalışır. Beş balık bir settir;
## setler ilerledikçe balıklar çoğalır, hızlanır ve sayılar ona kadar çıkar.

const SERIT_UST := 470.0
const SERIT_ALT := 1420.0
const BALIK := Vector2(300, 220)

var baliklar: Array = []               # [{dugum, hiz, y, faz}]
var hedef := 0
var balon: Panel
var kova: TextureRect
var yanildi := false
var saat := 0.0


func _init() -> void:
	etkinlik = "balik"
	set_turu = 5
	zemin_rengi = Color(0.45, 0.76, 0.93)
	pitir_boy = 280.0
	pitir_yeri = Vector2(190, 40)


func _dugme_ikonu() -> void:
	var b := _resim("plaj/balik", 96.0)
	b.position = Vector2(14, 14)
	dugme.add_child(b)


func _kuruldu() -> void:
	var gok := ColorRect.new()                   # deniz üstü: açık gökyüzü
	gok.color = Color(0.82, 0.94, 1.0)
	gok.position = Vector2(-TASMA.x, -TASMA.y)
	gok.size = Vector2(SAHNE.x + TASMA.x * 2.0, TASMA.y + 380.0)
	gok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(gok)
	kok.move_child(gok, 1)
	_dalgalar(kok.get_child(0), [Vector2(80, 420), Vector2(480, 440), Vector2(820, 410), Vector2(180, 760), Vector2(700, 900),
			Vector2(90, 1180), Vector2(560, 1330), Vector2(250, 1560)].map(func(v): return v + TASMA))
	balon = _panel(Vector2(500, 60), Vector2(420, 250), Color.WHITE, 60)
	kok.add_child(balon)
	kova = _resim("plaj/kova", 230.0)
	kova.position = Vector2(820, 1450)
	kova.pivot_offset = Vector2(115, 115)
	kova.z_index = 3
	kok.add_child(kova)


func adet() -> int:
	return 3 if biten_set() < 2 else 4 if biten_set() < 4 else 5


func ust_sinir() -> int:
	return 5 if biten_set() < 2 else 10


func hiz() -> float:
	return 110.0 + 22.0 * mini(biten_set(), 6)


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	yanildi = false
	_temizle()
	baliklar.clear()
	var sayilar: Array = range(1, ust_sinir() + 1)
	sayilar.shuffle()
	sayilar = sayilar.slice(0, adet())
	hedef = sayilar[0]
	var zor: String = OyunDurumu.zor_sec(sayilar.map(func(s): return Kelimeler.SAYILAR[s - 1]))
	if zor != "":
		hedef = Kelimeler.SAYILAR.find(zor) + 1
	sayilar.shuffle()
	for c in balon.get_children():
		c.queue_free()
	for i in hedef:                               # balonda sayı kadar yıldız (beşerli sıralar)
		var y := _resim("efektler/yildiz", 72.0)
		var satirda := mini(hedef, 5) if i < 5 else hedef - 5
		y.position = Vector2(210.0 - satirda * 38.0 + (i % 5) * 76.0, (89.0 if hedef <= 5 else 48.0) + (i / 5) * 82.0)
		balon.add_child(y)
	balon.pivot_offset = balon.size / 2.0
	balon.scale = Vector2.ZERO
	balon.create_tween().tween_property(balon, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var n := sayilar.size()
	for i in n:
		var k := Button.new()
		k.flat = true
		k.size = BALIK
		k.pivot_offset = BALIK / 2.0
		k.focus_mode = Control.FOCUS_NONE
		for a in ["normal", "hover", "pressed", "focus", "disabled"]:
			k.add_theme_stylebox_override(a, StyleBoxEmpty.new())
		var yon := 1.0 if i % 2 == 0 else -1.0
		var govde := _resim("plaj/balik", 220.0)
		govde.position = Vector2(40, 0)
		govde.flip_h = yon > 0.0
		k.add_child(govde)
		var rozet := _panel(Vector2(95, 55), Vector2(110, 110), Color.WHITE, 55, 5)
		var e := _etiket(str(sayilar[i]), 78)
		e.size = Vector2(110, 110)
		rozet.add_child(e)
		k.add_child(rozet)
		k.set_meta("ad", str(sayilar[i]))
		k.pressed.connect(_secildi.bind(k))
		var y := SERIT_UST + (SERIT_ALT - SERIT_UST - BALIK.y) * (i / float(maxi(n - 1, 1)))
		k.position = Vector2(randf_range(60.0, SAHNE.x - BALIK.x - 60.0), y)
		k.modulate.a = 0.0
		k.create_tween().tween_property(k, "modulate:a", 1.0, 0.3)
		kutu.add_child(k)
		baliklar.append({"dugum": k, "hiz": yon * hiz() * randf_range(0.85, 1.2), "y": y, "faz": randf() * TAU})
	_poz("gosterme")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(0.5).timeout
	if benim != sira:
		return
	await get_tree().create_timer(Kelimeler.hemen(Kelimeler.SAYILAR[hedef - 1]) + 0.1).timeout
	if benim != sira:
		return
	_poz("merak_yana")
	kilitli = false


func _process(delta: float) -> void:
	if not kok.visible:
		return
	saat += delta
	for b in baliklar:
		var k: Button = b["dugum"]
		if not is_instance_valid(k) or k.has_meta("tutuldu"):
			continue
		k.position.x += b["hiz"] * delta
		if b["hiz"] > 0.0 and k.position.x > SAHNE.x + 20.0:      # ekrandan çıkan öbür yandan girer
			k.position.x = -BALIK.x - 20.0
		elif b["hiz"] < 0.0 and k.position.x < -BALIK.x - 20.0:
			k.position.x = SAHNE.x + 20.0
		k.position.y = b["y"] + sin(saat * 2.0 + b["faz"]) * 18.0


func balik(sayi: int) -> Button:
	for b in baliklar:
		if int(b["dugum"].get_meta("ad")) == sayi:
			return b["dugum"]
	return null


func _secildi(k: Button) -> void:
	if kilitli or k.disabled:
		return
	var n := int(k.get_meta("ad"))
	if n != hedef:                                # yanlış balık: hızla kaçar
		if not yanildi:
			OyunDurumu.zor_isaretle(Kelimeler.SAYILAR[hedef - 1])
		yanildi = true
		k.disabled = true
		SesYoneticisi.efekt("boing", 0.1, -6.0)
		_poz("yan_bak")
		for b in baliklar:
			if b["dugum"] == k:
				b["hiz"] *= 3.0
		k.create_tween().tween_property(k, "modulate:a", 0.0, 0.5)
		return
	kilitli = true
	k.set_meta("tutuldu", true)
	if not yanildi:
		OyunDurumu.zor_bildi(Kelimeler.SAYILAR[hedef - 1])
	SesYoneticisi.efekt("ding", 0.05)
	var tw := k.create_tween()                    # kovaya atlar
	tw.tween_property(k, "position", Vector2(kova.position.x - 40.0, k.position.y - 260.0), 0.25).set_ease(Tween.EASE_OUT)
	tw.tween_property(k, "position", kova.position + Vector2(-35.0, 0.0), 0.3).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(k, "scale", Vector2(0.35, 0.35), 0.3)
	tw.tween_callback(k.hide)
	var tk := kova.create_tween()
	tk.tween_interval(0.55)
	tk.tween_property(kova, "scale", Vector2(1.15, 0.88), 0.08)
	tk.tween_property(kova, "scale", Vector2.ONE, 0.15)
	for b in baliklar:
		if b["dugum"] != k:
			b["dugum"].create_tween().tween_property(b["dugum"], "modulate:a", 0.0, 0.4)
	_tur_bitti(maxf(Kelimeler.hemen(Kelimeler.SAYILAR[hedef - 1]), 0.5) + 0.8)


func _kapandi() -> void:
	_temizle()
	baliklar.clear()
