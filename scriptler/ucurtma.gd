extends "res://scriptler/oyun_tabani.gd"
## "Uçurtma": uçurtma parmağı izler, ipi Pıtır'ın elindedir. Rüzgârla renkli kurdeleler gelir; Pıtır'ın balonunda
## gösterdiği renkten üç kurdele yakalanınca yıldız yanar. Yakalananlar kuyruğa eklenir, kuyruk set boyunca uzar.
## Başka renge değince kurdelenin adı söylenir ve yoluna gider; ceza yoktur.

const BOY := Vector2(255, 345)
const UC := Vector2(0, 200)               # uçurtmanın ortasından alt ucuna
const ISTENEN := 3
const ARA := 72.0
const EL := Vector2(300, 1490)
const RENKLER := ["kirmizi", "mavi", "sari", "yesil", "mor", "pembe"]
const UCURTMA := preload("res://gorseller/ucurtma/ucurtma.png")
const KURDELE := preload("res://gorseller/ucurtma/kurdele.png")

var gok: Control
var balon: Panel
var istenen_renk := ""
var renkler: Array = []
var yakalanan := 0
var yer := Vector2(620, 900)
var hedef := Vector2(620, 800)
var egim := 0.0
var kuyruk: Array = []                    # {"p": Vector2, "renk": String}
var kurdeleler: Array = []                # {"p", "renk", "hiz", "faz", "degdi"}
var sonraki := 0.0
var zaman := 0.0
var takla := 0.0


func _init() -> void:
	etkinlik = "ucurtma"
	set_turu = 3
	zemin_rengi = Color(0.58, 0.84, 0.98)
	pitir_boy = 400.0
	pitir_yeri = Vector2(40, 1270)


func _dugme_ikonu() -> void:
	dugme.add_child(_panel(Vector2(8, 8), Vector2(108, 108), Color(0.68, 0.89, 1.0), 54, 0))
	var u := _resim("ucurtma/ucurtma", 90.0)
	u.pivot_offset = Vector2(45, 45)
	u.rotation = 0.3
	u.position = Vector2(20, 14)
	dugme.add_child(u)


func _kuruldu() -> void:
	_bulutlar(kok.get_child(0), [[TASMA + Vector2(60, 260), 260.0], [TASMA + Vector2(720, 520), 220.0], [TASMA + Vector2(180, 860), 190.0]])
	gok = Control.new()
	gok.position = -TASMA
	gok.size = SAHNE + TASMA * 2.0
	gok.mouse_filter = Control.MOUSE_FILTER_STOP
	gok.gui_input.connect(_girdi)
	gok.draw.connect(_ciz)
	kok.add_child(gok)
	kok.move_child(gok, 1)
	balon = _panel(Vector2(760, 40), Vector2(210, 210), Color.WHITE, 105)
	balon.pivot_offset = Vector2(105, 105)
	kok.add_child(balon)


func _tur_basla() -> void:
	if tur_no == 0:
		kuyruk.clear()
		renkler = RENKLER.duplicate()
		renkler.shuffle()
	yakalanan = 0
	sonraki = 0.0
	istenen_renk = renkler[tur_no]
	for c in balon.get_children():
		c.queue_free()
	var k := _resim("ucurtma/kurdele", 150.0, R.RENK[istenen_renk])
	k.position = Vector2(30, 30)
	balon.add_child(k)
	balon.scale = Vector2.ZERO
	balon.create_tween().tween_property(balon, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_poz("gosterme")
	SesYoneticisi.efekt("ruzgar", 0.1, -8.0)
	Kelimeler.hemen(istenen_renk)
	kilitli = false


func _girdi(event: InputEvent) -> void:
	var basili: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if basili or (event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		yonel(event.position - TASMA)


func yonel(p: Vector2) -> void:
	hedef = Vector2(clampf(p.x, 150.0, 930.0), clampf(p.y - 90.0, 330.0, 1150.0))


func _process(delta: float) -> void:
	if not kok.visible:
		return
	zaman += delta
	var once := yer
	yer = yer.lerp(hedef + Vector2(sin(zaman * 1.1) * 26.0, sin(zaman * 1.7) * 18.0), 1.0 - exp(-5.0 * delta))
	egim = lerpf(egim, clampf((yer.x - once.x) / maxf(delta, 0.001) * 0.0005, -0.5, 0.5) + 0.12 * sin(zaman * 1.4), 0.12)
	takla = move_toward(takla, 0.0, delta * 8.0)
	var onceki := yer + UC.rotated(egim + takla)
	for i in kuyruk.size():                   # kuyruk: her halka öncekini izler, rüzgâr sola iter
		var k: Dictionary = kuyruk[i]
		var p: Vector2 = k["p"] + Vector2(-150.0 + sin(zaman * 4.0 - i * 0.8) * 260.0, 420.0) * delta
		var d := p - onceki
		k["p"] = onceki + (d.normalized() if d.length() > 0.1 else Vector2.DOWN) * ARA
		onceki = k["p"]
	if not kilitli:
		sonraki -= delta
		if sonraki <= 0.0:
			sonraki = 1.0
			kurdele_yolla(istenen_renk if randf() < 0.55 else RENKLER.pick_random())
	for k in kurdeleler.duplicate():
		k["p"] += Vector2(-k["hiz"], sin(zaman * 2.2 + k["faz"]) * 70.0) * delta
		if k["p"].x < -200.0:
			kurdeleler.erase(k)
		elif not kilitli and not k["degdi"] and k["p"].distance_to(yer) < 165.0:
			deg(k)
	gok.queue_redraw()


func kurdele_yolla(renk: String) -> Dictionary:
	var k := {"p": Vector2(1230, randf_range(380, 1150)), "renk": renk, "hiz": randf_range(210.0, 300.0), "faz": randf() * TAU, "degdi": false}
	kurdeleler.append(k)
	return k


func deg(k: Dictionary) -> void:
	k["degdi"] = true
	if k["renk"] != istenen_renk:
		k["hiz"] = 620.0                         # rüzgâr alıp götürür
		SesYoneticisi.efekt("boing", 0.2, -8.0)
		Kelimeler.hemen(k["renk"])
		return
	kurdeleler.erase(k)
	kuyruk.append({"p": k["p"], "renk": k["renk"]})
	yakalanan += 1
	SesYoneticisi.efekt("pop", 0.1 * yakalanan, -3.0)
	var sn: float = Kelimeler.hemen(Kelimeler.SAYILAR[yakalanan - 1])
	if yakalanan >= ISTENEN:
		takla = TAU                              # sevinç taklası
		SesYoneticisi.efekt("vuu", 0.1, -5.0)
		get_tree().call_group("canlilik", "konfeti")
		_tur_bitti(maxf(sn, 1.0) + 0.6)


func _ciz() -> void:
	gok.draw_set_transform(TASMA)
	gok.draw_circle(Vector2(150, 420), 110.0, Color(1.0, 0.93, 0.6, 0.5))
	gok.draw_circle(Vector2(150, 420), 78.0, Color(1.0, 0.86, 0.35))
	for t in [[Vector2(950, 2450), 1000.0, Color(0.62, 0.86, 0.5)], [Vector2(300, 3400), 1850.0, Color(0.53, 0.8, 0.42)]]:
		gok.draw_circle(t[0], t[1], t[2])
	for i in 9:                                 # tepedeki çiçekler
		var c := Vector2(470 + i * 72, 1650 + 46 * (i % 3))
		for a in 5:
			gok.draw_circle(c + Vector2.from_angle(a * TAU / 5.0) * 11.0, 9.0, R.RENK[RENKLER[i % 6]].lightened(0.25))
		gok.draw_circle(c, 7.0, Color(1.0, 0.95, 0.6))
	var ip := PackedVector2Array()
	var orta := (EL + yer) / 2.0 + Vector2(60, 170)
	for i in 25:
		ip.append(EL.lerp(orta, i / 24.0).lerp(orta.lerp(yer, i / 24.0), i / 24.0))
	gok.draw_polyline(ip, Color(1, 1, 1, 0.95), 5.0, true)
	var aci := egim + takla
	var kn := PackedVector2Array([yer + UC.rotated(aci)])
	for k in kuyruk:
		kn.append(k["p"])
	if kn.size() > 1:
		gok.draw_polyline(kn, CIZGI, 6.0, true)
	for i in kuyruk.size():
		_kurdele(kuyruk[i]["p"], (kn[i + 1] - kn[i]).angle() - PI / 2.0, kuyruk[i]["renk"], 100.0)
	gok.draw_set_transform(TASMA + yer, aci)
	gok.draw_texture_rect(UCURTMA, Rect2(-BOY.x / 2.0, -BOY.y * 0.42, BOY.x, BOY.y), false)
	for k in kurdeleler:
		_kurdele(k["p"], 0.25 * sin(zaman * 3.0 + k["faz"]), k["renk"], 160.0)
	gok.draw_set_transform(Vector2.ZERO)


func _kurdele(p: Vector2, aci: float, renk: String, gen: float) -> void:
	gok.draw_set_transform(TASMA + p, aci)
	gok.draw_texture_rect(KURDELE, Rect2(-gen / 2.0, -gen * 0.3, gen, gen * 0.6), false, R.RENK[renk])
	gok.draw_set_transform(TASMA)


func _kapandi() -> void:
	kurdeleler.clear()
	kuyruk.clear()
	yakalanan = 0
