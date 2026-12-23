extends Node2D
## Mutfak: birlikte tarif (GDD "Birlikte üretme").
## Çocuk kaseye malzeme bırakır (en çok 3). Üç olunca ya da kaseye dokununca Pıtır karıştırır;
## malzemelerin renkleri karışarak bir içecek olur, Pıtır tadına bakar, bardak rafa konur ve
## kalıcı olarak orada durur (OyunDurumu.uretimler). Yanlış tarif yoktur: her karışım bir içecektir.
##
## Düğümler: Arkaplan, KaseArka, Malzemeler, KaseOn, Kasik, Raf

signal tarif_bitti(renk: Color)

@export var pitir_yolu: NodePath

const RENK := {
	"elma": Color(0.93, 0.30, 0.25), "muz": Color(1.0, 0.88, 0.35), "havuc": Color(1.0, 0.58, 0.20),
	"sut": Color(0.98, 0.97, 0.94), "brokoli": Color(0.40, 0.75, 0.35),
	"armut": Color(0.80, 0.90, 0.45), "cilek": Color(0.98, 0.40, 0.50),
}
const DOKU := {
	"elma": "res://gorseller/ikonlar/elma.png", "muz": "res://gorseller/yiyecek/muz.png",
	"havuc": "res://gorseller/yiyecek/havuc.png", "sut": "res://gorseller/yiyecek/sut.png",
	"brokoli": "res://gorseller/yiyecek/brokoli.png",
	"armut": "res://gorseller/yiyecek/armut.png", "cilek": "res://gorseller/yiyecek/cilek.png",
}
const TEPSIDE := ["elma", "muz", "havuc", "sut", "brokoli"]      # Pıtır yalnızca bunlardan önerir
const RAF_YERLERI := [Vector2(868, 656), Vector2(950, 656), Vector2(1032, 656)]
const BARDAK_RAF_OLCEK := 0.7
const EN_COK_MALZEME := 3

@onready var kase_on: Sprite2D = $KaseOn
@onready var kase_arka: Sprite2D = $KaseArka
@onready var malzeme_kok: Node2D = $Malzemeler
@onready var kasik: Sprite2D = $Kasik
@onready var raf: Node2D = $Raf

var pitir
var malzemeler: Array[String] = []
var mesgul := false
var teklif_sayac := -1.0      # Pıtır'ın malzeme önermesine kalan süre
var teklif_no := 0
var teklif: Sprite2D          # Pıtır'ın elindeki malzeme


func _ready() -> void:
	pitir = get_node(pitir_yolu)
	kasik.visible = false
	kasik.flip_v = true            # kepçesi kasenin içinde
	_rafi_doldur()
	OyunDurumu.degisti.connect(_rafi_doldur)


# ---------------------------------------------------------------------
# Bırakma (ana sahnedeki sürükle-bırak buraya sorar)
# ---------------------------------------------------------------------

## Yiyecek dünya konumunda bırakıldı. Kaseye ya da Pıtır'a düştüyse işler ve true döner.
func birak(ad: String, dunya: Vector2) -> bool:
	var yerel := to_local(dunya)
	if _kasede_mi(yerel):
		if mesgul or malzemeler.size() >= EN_COK_MALZEME:
			return false
		_kaseye_ekle(ad, yerel)
		if malzemeler.size() == 1:
			teklif_no += 1
			teklif_sayac = 1.8 if teklif_no % 2 == 1 else -1.0   # her tarifte değil: tek başına yapmak da serbest
		return true
	if pitir.govdede_mi(dunya):
		pitir.ye(ad)
		return true
	return false


## Karşılıklı tarif: çocuk ilk malzemeyi koyup beklerse Pıtır da bir malzeme gösterir ve kaseye atar.
## Çocuk o sırada kaseyi doldurur ya da karıştırırsa Pıtır vazgeçip elindekini yer.
func _process(delta: float) -> void:
	if teklif_sayac <= 0.0:
		return
	teklif_sayac -= delta
	if teklif_sayac <= 0.0 and malzemeler.size() == 1 and not mesgul and not pitir.eli_dolu and _pitir_burada_mi() \
			and pitir.durum in [pitir.Durum.DINLIYOR, pitir.Durum.TEPKI]:
		_pitir_onersin()


func _pitir_onersin() -> void:
	var secenek: Array = TEPSIDE.filter(func(a): return a not in malzemeler)
	var ad: String = secenek.pick_random()
	teklif = Sprite2D.new()
	teklif.texture = load(DOKU[ad])
	var birim := 128.0 / teklif.texture.get_width()
	teklif.position = to_local(pitir.to_global(pitir._px(Vector2(512, 740))))
	teklif.scale = Vector2.ZERO
	teklif.z_index = 6
	add_child(teklif)
	teklif.create_tween().tween_property(teklif, "scale", Vector2.ONE * 1.15 * birim, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("pop", 0.15)
	pitir._tepki(pitir.kare("alkis", pitir.konusuyor_tex), 1.5, pitir._zipla, "malzeme_goster")
	await get_tree().create_timer(1.1).timeout
	if teklif == null:
		return
	var t := teklif
	teklif = null
	if not _pitir_burada_mi():
		t.queue_free()
	elif mesgul or malzemeler.is_empty() or malzemeler.size() >= EN_COK_MALZEME:
		t.queue_free()
		if not mesgul:
			pitir.ye(ad)
	else:
		var yer := t.position
		t.queue_free()
		_kaseye_ekle(ad, yer)


func _kasede_mi(yerel: Vector2) -> bool:
	return yerel.distance_to(kase_on.position + Vector2(0, -30)) < 175


func _kaseye_ekle(ad: String, yerel: Vector2) -> void:
	malzemeler.append(ad)
	Kelimeler.soyle(ad)
	OyunDurumu.etkinlik_say("malzeme")
	var s := Sprite2D.new()
	s.texture = load(DOKU[ad])
	s.position = yerel
	var birim := 128.0 / s.texture.get_width()
	s.scale = Vector2.ONE * 0.9 * birim
	malzeme_kok.add_child(s)
	var i := malzemeler.size() - 1
	var hedef := kase_on.position + Vector2(-66 + i * 66, -72 - (i % 2) * 14)
	var tw := s.create_tween().set_parallel()
	if yerel.distance_to(hedef) > 250.0:      # Pıtır uzaktan atar: kavisli
		tw.tween_method(func(t: float): s.position = yerel.lerp(hedef, t) - Vector2(0, sin(t * PI) * 220.0), 0.0, 1.0, 0.35)
	else:
		tw.tween_property(s, "position", hedef, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(s, "scale", Vector2.ONE * 0.75 * birim, 0.35)
	tw.tween_property(s, "rotation", randf_range(-0.5, 0.5), 0.35)
	tw.chain().tween_callback(func():
		SesYoneticisi.efekt("pop", 0.1, -3.0)
		_kase_sallan(0.04))
	pitir.ilgilen()
	if malzemeler.size() >= EN_COK_MALZEME:
		get_tree().create_timer(0.6).timeout.connect(karistir)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var dunya: Vector2 = get_canvas_transform().affine_inverse() * event.position
	if _kasede_mi(to_local(dunya)) and malzemeler.size() > 0 and not mesgul:
		get_viewport().set_input_as_handled()
		karistir()
	elif _kasede_mi(to_local(dunya)) and not mesgul:
		get_viewport().set_input_as_handled()
		_kase_sallan(0.04)
		SesYoneticisi.efekt("tik", 0.1, -6.0)
		Kelimeler.soyle("kase")
		pitir.ilgilen()


# ---------------------------------------------------------------------
# Karıştır → içecek → tat → raf
# ---------------------------------------------------------------------

func karistir() -> void:
	if mesgul or malzemeler.is_empty():
		return
	mesgul = true
	var renk := _karisim_rengi()
	pitir.karistirmayi_izle()
	SesYoneticisi.efekt_ya("karistirma", "kopuk", 0.05)
	Kelimeler.soyle("kasik", 0.5)
	# kaşık kasede döner, kase sallanır, kabarcıklar çıkar
	kasik.visible = true
	kasik.position = kase_on.position + Vector2(10, -120)
	kasik.rotation = -0.4
	var tw := create_tween()
	for i in 6:
		tw.tween_property(kasik, "rotation", 0.4 if i % 2 == 0 else -0.4, 0.22).set_trans(Tween.TRANS_SINE)
	_kase_sallan(0.06)
	for i in 6:
		_kabarcik(renk, i * 0.2)
	await tw.finished
	kasik.visible = false
	for c in malzeme_kok.get_children():
		var k := c.create_tween()
		k.tween_property(c, "scale", Vector2.ZERO, 0.25)
		k.tween_callback(c.queue_free)

	# içecek kasenin üstünde belirir
	var bardak := _bardak_yap(renk)
	bardak.position = kase_on.position + Vector2(0, -190)
	bardak.scale = Vector2.ZERO
	add_child(bardak)
	SesYoneticisi.efekt("ding", 0.0, -4.0)
	# aralık kısa: her tarifte ikisinden biri söylenir
	Kelimeler.soyle(["meyve_suyu", "bardak", "dolu"][_raftaki_icecek_sayisi() % 3], 0.3)
	var b := bardak.create_tween()
	b.tween_property(bardak, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await b.finished
	await get_tree().create_timer(0.3).timeout

	# Pıtır mutfaktaysa tadına bakar (değilse doğrudan rafa: kayıp yok)
	if _pitir_burada_mi() and pitir.durum != pitir.Durum.UYKU:
		var agiz: Vector2 = to_local(pitir.agiz_global())
		var g := bardak.create_tween()
		g.tween_property(bardak, "position", agiz + Vector2(0, 40), 0.5).set_trans(Tween.TRANS_SINE)
		await g.finished
		pitir.tat(renk)
		bardak.visible = pitir.kare("icme", null) == null      # içme karesinde bardak zaten elinde
		await get_tree().create_timer(1.3).timeout

	# rafa
	bardak.visible = true
	var kayitli := malzemeler.duplicate()
	OyunDurumu.uretim_ekle({"tur": "icecek", "renk": [renk.r, renk.g, renk.b], "malzeme": kayitli})
	var yer: Vector2 = RAF_YERLERI[mini(_raftaki_icecek_sayisi() - 1, RAF_YERLERI.size() - 1)]
	var r := bardak.create_tween().set_parallel()
	r.tween_property(bardak, "position", yer + Vector2(0, -80 * BARDAK_RAF_OLCEK), 0.6).set_trans(Tween.TRANS_SINE)
	r.tween_property(bardak, "scale", Vector2.ONE * BARDAK_RAF_OLCEK, 0.6)
	await r.finished
	bardak.queue_free()
	_rafi_doldur()
	malzemeler.clear()
	mesgul = false
	tarif_bitti.emit(renk)
	OyunDurumu.kozmetik_ac("asci_sapkasi")


func _karisim_rengi() -> Color:
	var r := 0.0
	var g := 0.0
	var b := 0.0
	for m in malzemeler:
		var c: Color = RENK.get(m, Color.WHITE)
		r += c.r
		g += c.g
		b += c.b
	var n := float(malzemeler.size())
	return Color(r / n, g / n, b / n)


func _bardak_yap(renk: Color) -> Node2D:
	var n := Node2D.new()
	var sivi := Sprite2D.new()
	sivi.texture = load("res://gorseller/mutfak/bardak_sivi.png")
	sivi.modulate = renk
	n.add_child(sivi)
	var cerceve := Sprite2D.new()
	cerceve.texture = load("res://gorseller/mutfak/bardak.png")
	n.add_child(cerceve)
	for x in [sivi, cerceve]:
		x.scale = Vector2.ONE * 128.0 / x.texture.get_width()
	return n


func _raftaki_icecek_sayisi() -> int:
	var n := 0
	for u in OyunDurumu.veri.get("uretimler", []):
		if typeof(u) == TYPE_DICTIONARY and u.get("tur", "") == "icecek":
			n += 1
	return mini(n, RAF_YERLERI.size())


## Raf, kayıttaki son 3 içeceği gösterir: yapılan iş bir sonraki oturumda aynı haliyle durur.
func _rafi_doldur() -> void:
	for c in raf.get_children():
		c.queue_free()
	var icecekler := []
	for u in OyunDurumu.veri.get("uretimler", []):
		if typeof(u) == TYPE_DICTIONARY and u.get("tur", "") == "icecek":
			icecekler.append(u)
	var son: Array = icecekler.slice(maxi(0, icecekler.size() - RAF_YERLERI.size()))
	for i in son.size():
		var rgb: Array = son[i].get("renk", [1, 1, 1])
		var b := _bardak_yap(Color(rgb[0], rgb[1], rgb[2]))
		b.scale = Vector2.ONE * BARDAK_RAF_OLCEK
		b.position = RAF_YERLERI[i] + Vector2(0, -80 * BARDAK_RAF_OLCEK)
		raf.add_child(b)


func _pitir_burada_mi() -> bool:
	var x: float = to_local(pitir.global_position).x
	return x > 0.0 and x < 1080.0


func _kase_sallan(g: float) -> void:
	var tw := create_tween()
	for n in [kase_on, kase_arka]:
		n.rotation = 0.0
	for i in 4:
		var a := g if i % 2 == 0 else -g
		tw.tween_property(kase_on, "rotation", a, 0.08)
		tw.parallel().tween_property(kase_arka, "rotation", a, 0.08)
	tw.tween_property(kase_on, "rotation", 0.0, 0.08)
	tw.parallel().tween_property(kase_arka, "rotation", 0.0, 0.08)


func _kabarcik(renk: Color, gecikme: float) -> void:
	var s := Sprite2D.new()
	s.texture = load("res://gorseller/efektler/kopuk.png")
	s.modulate = renk.lightened(0.3)
	s.position = kase_on.position + Vector2(randf_range(-90, 90), -60)
	s.scale = Vector2.ZERO
	s.z_index = 3
	add_child(s)
	var tw := s.create_tween().set_parallel()
	tw.tween_property(s, "scale", Vector2.ONE * randf_range(0.35, 0.6), 0.2).set_delay(gecikme)
	tw.tween_property(s, "position:y", s.position.y - randf_range(140, 220), 0.9).set_delay(gecikme).set_ease(Tween.EASE_OUT)
	tw.tween_property(s, "modulate:a", 0.0, 0.3).set_delay(gecikme + 0.6)
	tw.chain().tween_callback(s.queue_free)
