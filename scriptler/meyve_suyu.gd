extends "res://scriptler/oyun_tabani.gd"
## "Meyve suyu": çocuk üç meyve seçer (aynısı da olur), kapak kapanır, blendera dokununca karışır. Suyun rengi
## seçilen meyvelerin renginden çıkar; bardağa dolar ve Pıtır içer. Yanlış karışım yoktur. Üç bardak bir set.

const MEYVE := {
	"elma": Color(0.95, 0.35, 0.3), "armut": Color(0.78, 0.86, 0.35), "cilek": Color(1.0, 0.36, 0.48),
	"muz": Color(1.0, 0.86, 0.36), "havuc": Color(1.0, 0.56, 0.16),
}
const YER := Vector2(250, 470)             # 480x720 blenderın sol üstü
const DOLU_UST := 190.0                    # doluyken suyun üst kenarı (blender pikseli)
const DIP := 445.0
const BARDAK := Vector2(770, 800)
const KAC := 3

var asama := ""                           # "meyve", "hazir", "karisiyor", "icme"
var kap: Control
var sivi: Control
var kapak: TextureRect
var bardak_sivi: TextureRect
var agiz_sivi: TextureRect                 # içme karesindeki bardağın rengi
var secilen: Array[String] = []
var parcalar: Array[Control] = []
var kartlar: Array[Button] = []
var seviye := 0.0
var renk := Color.WHITE
var zaman := 0.0


func _init() -> void:
	etkinlik = "meyve_suyu"
	set_turu = 3
	zemin_rengi = Color(1.0, 0.96, 0.86)
	zemin_odasi = "mutfak"
	pitir_boy = 420.0
	pitir_yeri = Vector2(330, 40)


func _dugme_ikonu() -> void:
	var b := R.yap("meyve_suyu", 96.0)
	b.position = Vector2(8, 14)
	dugme.add_child(b)
	var c := _resim("yiyecek/cilek", 50.0)
	c.position = Vector2(68, 62)
	dugme.add_child(c)


func _kuruldu() -> void:
	agiz_sivi = _resim("karakter/icme_sivi", pitir_boy)
	agiz_sivi.visible = false
	pitir_resmi.add_child(agiz_sivi)


func _tur_basla() -> void:
	_temizle()
	secilen.clear()
	parcalar.clear()
	kartlar.clear()
	seviye = 0.0
	agiz_sivi.visible = false
	kap = Control.new()
	kap.position = YER
	kap.size = Vector2(480, 720)
	kap.pivot_offset = Vector2(240, 700)
	kap.mouse_filter = Control.MOUSE_FILTER_STOP
	kap.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: blendera_dokun())
	kutu.add_child(kap)
	kap.add_child(_parca("mutfak/blender_arka", kap.size))
	sivi = Control.new()
	sivi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sivi.draw.connect(_sivi_ciz)
	kap.add_child(sivi)
	kap.add_child(_parca("mutfak/blender_on", kap.size))
	kapak = _parca("mutfak/blender_kapak", Vector2(480, 110))
	kapak.position = Vector2(0, -260)
	kapak.modulate.a = 0.0
	kap.add_child(kapak)
	var b := Control.new()
	b.position = BARDAK
	b.size = Vector2(300, 300)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kutu.add_child(b)
	bardak_sivi = _parca("mutfak/bardak_sivi", b.size)
	bardak_sivi.pivot_offset = Vector2(150, 272)
	bardak_sivi.scale.y = 0.0
	b.add_child(bardak_sivi)
	b.add_child(_parca("mutfak/bardak", b.size))
	var i := 0
	for ad in MEYVE:
		var k := _kart(R.yap(ad, 150.0), ad, Vector2(196, 196), func(d): meyve_at(d.get_meta("ad")))
		k.position = Vector2(24 + i * 209, 1330)
		k.scale = Vector2.ZERO
		var tw := k.create_tween()
		tw.tween_interval(0.06 * i)
		tw.tween_property(k, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		kartlar.append(k)
		i += 1
	_poz("merak_yana")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	asama = "meyve"
	kilitli = false


func _parca(ad: String, boyut: Vector2) -> TextureRect:
	var r := _resim(ad, 10.0)
	r.size = boyut
	return r


func meyve_at(ad: String) -> void:
	if kilitli or asama != "meyve":
		return
	var i := secilen.size()
	secilen.append(ad)
	var m := R.yap(ad, 150.0)
	m.pivot_offset = Vector2(75, 75)
	m.position = Vector2(24 + MEYVE.keys().find(ad) * 209 + 23, 1350) - YER
	kap.add_child(m)
	kap.move_child(m, 1)                        # camın arkasında
	parcalar.append(m)
	var tw := m.create_tween()
	tw.tween_property(m, "position", Vector2(165, -170), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(m, "position", [Vector2(118, 300), Vector2(212, 296), Vector2(160, 180)][i], 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(m, "rotation", randf_range(-0.6, 0.6), 0.35)
	SesYoneticisi.efekt("meyve_dus", 0.1, -3.0)
	var sn: float = Kelimeler.hemen(ad)
	if secilen.size() < KAC:
		return
	kilitli = true
	for k in kartlar:
		k.disabled = true
		k.create_tween().tween_property(k, "modulate:a", 0.0, 0.3)
	var benim := sira
	await get_tree().create_timer(maxf(sn, 0.7)).timeout
	if benim != sira:
		return
	var tk := kapak.create_tween()
	tk.tween_property(kapak, "modulate:a", 1.0, 0.1)
	tk.tween_property(kapak, "position:y", -34.0, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("tik", 0.0)
	_poz("gosterme")
	asama = "hazir"
	var th := kap.create_tween().set_loops(12)       # "bana dokun"; dokununca durur
	th.tween_property(kap, "scale", Vector2(1.03, 0.97), 0.35).set_trans(Tween.TRANS_SINE)
	th.tween_property(kap, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_SINE)
	kap.set_meta("cagri", th)
	kilitli = false


static func karisim(adlar: Array) -> Color:
	var t := Color(0, 0, 0)
	for a in adlar:
		t += MEYVE[a]
	t /= float(adlar.size())
	t.a = 1.0
	return t.lightened(0.08)


func blendera_dokun() -> void:
	if kilitli:
		return
	if asama != "hazir":
		var t := kap.create_tween()
		for r in [0.03, -0.03, 0.0]:
			t.tween_property(kap, "rotation", r, 0.07)
		SesYoneticisi.efekt("tik", 0.1, -6.0)
		return
	kilitli = true
	asama = "karisiyor"
	(kap.get_meta("cagri") as Tween).kill()
	kap.scale = Vector2.ONE
	renk = karisim(secilen)
	var benim := sira
	SesYoneticisi.efekt("karistirma", 0.0, -2.0)
	_poz("sasirma")
	for m in parcalar:
		var tm := m.create_tween().set_parallel()
		tm.tween_property(m, "rotation", m.rotation + TAU * 3.0, 1.6)
		tm.tween_property(m, "position", Vector2(165, 290), 1.4)
		tm.tween_property(m, "scale", Vector2.ZERO, 1.6).set_ease(Tween.EASE_IN)
	create_tween().tween_property(self, "seviye", 1.0, 1.7)
	await get_tree().create_timer(2.3).timeout
	if benim != sira:
		return
	asama = "icme"
	SesYoneticisi.efekt("sulama", 0.05, -4.0)
	bardak_sivi.modulate = renk
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "seviye", 0.0, 1.2)
	tw.tween_property(bardak_sivi, "scale:y", 1.0, 1.2)
	var sn: float = Kelimeler.hemen("meyve_suyu")
	await get_tree().create_timer(maxf(sn, 1.3) + 0.2).timeout
	if benim != sira:
		return
	bardak_sivi.create_tween().tween_property(bardak_sivi, "scale:y", 0.0, 1.3)
	_poz("icme")
	agiz_sivi.modulate = renk
	agiz_sivi.visible = true
	SesYoneticisi.pitir_sesi("lezzet", 0.0)
	await get_tree().create_timer(1.6).timeout
	if benim != sira:
		return
	agiz_sivi.visible = false
	get_tree().call_group("canlilik", "konfeti")
	_tur_bitti(1.4)


func _process(delta: float) -> void:
	if not kok.visible or not is_instance_valid(kap):
		return
	zaman += delta
	if asama == "karisiyor":
		kap.rotation = sin(zaman * 55.0) * 0.016
	elif asama == "icme":
		kap.rotation = 0.0
	sivi.queue_redraw()


## Kabın içi aşağı doğru daralır (oyun_ciz.py'deki KAP ile aynı kenarlar).
func _sivi_ciz() -> void:
	if seviye <= 0.02:
		return
	var ust := lerpf(DIP, DOLU_UST, seviye)
	var calkanti := 14.0 if asama == "karisiyor" else 4.0
	var n := PackedVector2Array()
	var sol := 78.0 + (ust - 60.0) / 390.0 * 50.0
	for i in 13:
		n.append(Vector2(lerpf(sol, 480.0 - sol, i / 12.0), ust + sin(i * 0.9 + zaman * 14.0) * calkanti * seviye))
	n.append(Vector2(352, 450))
	n.append(Vector2(128, 450))
	sivi.draw_colored_polygon(n, renk)
	for i in 9:                                 # kabarcıklar
		var f := fmod(zaman * 0.9 + i * 0.13, 1.0)
		sivi.draw_circle(Vector2(165 + (i * 53) % 160, lerpf(430.0, ust + 20.0, f)), 5.0 + i % 4 * 2.0, Color(1, 1, 1, 0.4 * seviye))


func _kapandi() -> void:
	asama = ""
	agiz_sivi.visible = false
	_temizle()
	parcalar.clear()
	kartlar.clear()
