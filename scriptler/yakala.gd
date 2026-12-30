extends "res://scriptler/oyun_tabani.gd"
## "Yakala": yukarıdan meyveler (sonra renkli balonlar) düşer; sepet parmakla ya da telefonu eğerek
## sağa sola gider. Pıtır bir şey söyler ("elma", "kırmızı") ve balonunda gösterir; yalnız o yakalanır.
## Doğru yakalanan sayılır ("bir, iki, ..."), rakamı balonun yanında yazar; beşincide tur biter.
## Yanlış düşen sepetten geri seker; kaçan bir şey kaybettirmez. Üç tur bir settir; setler ilerledikçe
## düşüş hızlanır. Hareketli bir oyundur ama aranan şey dinlemek ve ayırt etmektir.

const GEREKEN := 5
const SEPET_Y := 1470.0
const SEPET_BOY := 280.0
const MEYVE_BOY := 150.0
const MEYVELER := ["elma", "armut", "cilek", "muz", "havuc"]

var egim_dugumu                        # ana.gd verir (egim.gd): telefon eğilince sepet kayar
var sepet: Control
var sepet_x := 540.0
var hedef_x := 540.0
var hedef := ""
var havuz: Array = []                  # bu turda düşenler
var dusenler: Array = []               # [{dugum, ad, hiz, donus}]
var sayi := 0
var sayac: Label
var balon: Panel
var bekleme := 0.0
var alan: Control


func _init() -> void:
	etkinlik = "yakala"
	set_turu = 3
	zemin_rengi = Color(0.78, 0.92, 1.0)
	pitir_boy = 300.0
	pitir_yeri = Vector2(190, 30)


func _dugme_ikonu() -> void:
	var s := _resim("bahce/sepet", 86.0)
	s.position = Vector2(19, 32)
	dugme.add_child(s)
	var e := _resim("ikonlar/elma", 46.0)
	e.position = Vector2(39, 6)
	dugme.add_child(e)


func _kuruldu() -> void:
	var cim := ColorRect.new()                   # çimen şeridi
	cim.color = Color(0.56, 0.82, 0.46)
	cim.position = Vector2(-TASMA.x, SEPET_Y + 150.0)
	cim.size = Vector2(SAHNE.x + TASMA.x * 2.0, 1400)
	cim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(cim)
	kok.move_child(cim, 1)
	_bulutlar(kok.get_child(0), [[TASMA + Vector2(40, 330), 260.0], [TASMA + Vector2(720, 520), 220.0], [TASMA + Vector2(330, 760), 180.0]])
	balon = _panel(Vector2(520, 70), Vector2(230, 230), Color.WHITE, 115)
	kok.add_child(balon)
	sayac = _etiket("", 150)
	sayac.position = Vector2(770, 90)
	sayac.size = Vector2(190, 190)
	sayac.pivot_offset = Vector2(95, 95)
	kok.add_child(sayac)
	sepet = Control.new()
	sepet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sepet.z_index = 3
	var arka := _resim("bahce/sepet", SEPET_BOY)
	arka.position = Vector2(-SEPET_BOY / 2.0, -SEPET_BOY / 2.0)
	sepet.add_child(arka)
	kok.add_child(sepet)
	alan = Control.new()                         # parmak nereye giderse sepet oraya gelir
	alan.position = Vector2(0, 330)
	alan.size = Vector2(SAHNE.x, 1340)
	alan.gui_input.connect(_parmak)
	kok.add_child(alan)
	for y in yildizlar:
		y.z_index = 4


func _parmak(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.pressed) or (event is InputEventMouseMotion and event.button_mask != 0) \
			or event is InputEventScreenDrag or (event is InputEventScreenTouch and event.pressed):
		hedef_x = clampf(event.position.x, 120.0, SAHNE.x - 120.0)


func hiz() -> float:
	return 330.0 + 45.0 * mini(biten_set(), 6)


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	_dusenleri_sil()
	sayi = 0
	sayac.text = ""
	var renk := biten_set() >= 1 and tur_no % 2 == 1          # ilk setten sonra her ikinci tur renkli balonlar
	var hepsi: Array = (R.RENK.keys() if renk else MEYVELER).filter(func(a): return R.var_mi(a) and Kelimeler.sesi_var(a))
	hepsi.shuffle()
	havuz = hepsi.slice(0, 3 if biten_set() < 2 else 4)
	var zor: String = OyunDurumu.zor_sec(havuz)
	hedef = zor if zor != "" else havuz[0]
	for c in balon.get_children():
		c.queue_free()
	var r := R.yap(hedef, 170.0)
	r.position = Vector2(30, 30)
	balon.add_child(r)
	balon.pivot_offset = balon.size / 2.0
	balon.scale = Vector2.ZERO
	balon.create_tween().tween_property(balon, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_poz("gosterme")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(0.5).timeout
	if benim != sira:
		return
	await get_tree().create_timer(Kelimeler.hemen(hedef) + 0.1).timeout
	if benim != sira:
		return
	_poz("merak_yana")
	bekleme = 0.2
	kilitli = false


func _process(delta: float) -> void:
	if not kok.visible:
		return
	if egim_dugumu != null and egim_dugumu.var_mi and absf(egim_dugumu.egim) > 0.06:
		hedef_x = clampf(hedef_x + egim_dugumu.egim * 1100.0 * delta, 120.0, SAHNE.x - 120.0)
	sepet_x = lerpf(sepet_x, hedef_x, minf(1.0, delta * 14.0))
	sepet.position = Vector2(sepet_x, SEPET_Y)
	if kilitli:
		return
	bekleme -= delta
	if bekleme <= 0.0:
		bekleme = randf_range(0.75, 1.15)
		dusur(hedef if randf() < 0.5 else havuz.pick_random(), randf_range(110.0, SAHNE.x - 110.0))
	for d in dusenler.duplicate():
		var n: Control = d["dugum"]
		n.position.y += d["hiz"] * delta
		n.rotation += d["donus"] * delta
		var orta := n.position + Vector2(MEYVE_BOY, MEYVE_BOY) / 2.0
		if orta.y > SEPET_Y - 70.0 and orta.y < SEPET_Y + 40.0 and absf(orta.x - sepet_x) < 125.0:
			_yakalandi(d)
		elif orta.y > SEPET_Y + 260.0:
			dusenler.erase(d)
			n.queue_free()


## Bir şey düşürür (sınama da çağırır).
func dusur(ad: String, x: float) -> Dictionary:
	var n := R.yap(ad, MEYVE_BOY)
	n.position = Vector2(x - MEYVE_BOY / 2.0, 300.0)
	n.pivot_offset = Vector2(MEYVE_BOY, MEYVE_BOY) / 2.0
	kutu.add_child(n)
	var d := {"dugum": n, "ad": ad, "hiz": hiz() * randf_range(0.9, 1.15), "donus": randf_range(-1.2, 1.2)}
	dusenler.append(d)
	return d


func _yakalandi(d: Dictionary) -> void:
	dusenler.erase(d)
	var n: Control = d["dugum"]
	if d["ad"] != hedef:                          # aranan değil: sepetten geri seker
		SesYoneticisi.efekt("boing", 0.1, -6.0)
		_poz("yan_bak")
		var yon := -1.0 if n.position.x + MEYVE_BOY / 2.0 < sepet_x else 1.0
		var tw := n.create_tween().set_parallel()
		tw.tween_property(n, "position:x", n.position.x + yon * 330.0, 0.5)
		tw.tween_property(n, "position:y", n.position.y - 220.0, 0.25).set_ease(Tween.EASE_OUT)
		tw.tween_property(n, "position:y", n.position.y + 500.0, 0.3).set_delay(0.25).set_ease(Tween.EASE_IN)
		tw.tween_property(n, "modulate:a", 0.0, 0.2).set_delay(0.35)
		tw.chain().tween_callback(n.queue_free)
		return
	sayi += 1
	SesYoneticisi.efekt("pop", 0.1 + 0.06 * sayi, -4.0)
	_poz("sevinc" if sayi == GEREKEN else "merak_yana")
	var tw := n.create_tween().set_parallel()
	tw.tween_property(n, "position", Vector2(sepet_x, SEPET_Y) - Vector2(MEYVE_BOY, MEYVE_BOY) / 2.0, 0.12)
	tw.tween_property(n, "scale", Vector2(0.3, 0.3), 0.15)
	tw.chain().tween_callback(n.queue_free)
	sayac.text = str(sayi)
	sayac.scale = Vector2(1.4, 1.4)
	sayac.create_tween().tween_property(sayac, "scale", Vector2.ONE, 0.2)
	Kelimeler.hemen(Kelimeler.SAYILAR[sayi - 1])
	var ts := sepet.create_tween()
	ts.tween_property(sepet, "scale", Vector2(1.1, 0.9), 0.07)
	ts.tween_property(sepet, "scale", Vector2.ONE, 0.12)
	if sayi >= GEREKEN:
		kilitli = true
		for o in dusenler:
			o["dugum"].create_tween().tween_property(o["dugum"], "modulate:a", 0.0, 0.3)
		SesYoneticisi.efekt("ding", 0.05)
		OyunDurumu.zor_bildi(hedef)
		_tur_bitti(1.4)


func _dusenleri_sil() -> void:
	for d in dusenler:
		if is_instance_valid(d["dugum"]):
			d["dugum"].queue_free()
	dusenler.clear()


func _kapandi() -> void:
	_dusenleri_sil()
