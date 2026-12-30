extends "res://scriptler/oyun_tabani.gd"
## "Renk karıştır": Pıtır bir renk ister (balonunda gösterir, söyler). Çocuk iki boyaya dokunur;
## boyalar palette karışır ve çıkan rengin adı söylenir. İstenen renk çıkmadıysa bu da bir buluştur:
## adı yine söylenir, palet temizlenir, yeniden denenir. İki denemeden sonra doğru boyalar hoplar.
## Ana renkler kırmızı, mavi, sarı; ilk setten sonra beyaz da gelir (pembe). Üç renk bir settir.

const PALET := Vector2(540, 800)
const BOYA_BOY := 220.0
const BOYA_Y := 1270.0
const BOYALAR := {
	"kirmizi": Color(0.93, 0.24, 0.22), "sari": Color(1.0, 0.84, 0.2), "mavi": Color(0.25, 0.56, 0.96), "beyaz": Color(1, 1, 1),
}
## Karışım -> iki boya. Kırmızı–mavi–sarı dışında yalnız adı bilinen karışım (kırmızı + beyaz) vardır.
const TARIF := {
	"turuncu": ["kirmizi", "sari"], "yesil": ["sari", "mavi"], "mor": ["kirmizi", "mavi"], "pembe": ["kirmizi", "beyaz"],
}
const ACIK := {"sari": Color(1.0, 0.93, 0.62), "mavi": Color(0.65, 0.81, 0.98)}   # beyazla açılan öbür iki renk

var hedef := ""
var siradakiler: Array = []
var secilen: Array = []
var boyalar: Array[Button] = []
var damlalar: Control
var balon: Panel
var deneme := 0


func _init() -> void:
	etkinlik = "karistir"
	set_turu = 3
	zemin_rengi = Color(0.95, 0.91, 0.98)
	zemin_odasi = "atolye"
	pitir_boy = 330.0
	pitir_yeri = Vector2(200, 50)


func _dugme_ikonu() -> void:
	var l := [[Vector2(22, 22), Color(0.93, 0.24, 0.22)], [Vector2(56, 22), Color(1.0, 0.84, 0.2)], [Vector2(39, 52), Color(1.0, 0.58, 0.14)]]
	for d in l:
		dugme.add_child(_panel(d[0], Vector2(46, 46), d[1], 23, 4))


func _kuruldu() -> void:
	balon = _panel(Vector2(560, 90), Vector2(250, 250), Color.WHITE, 125)
	balon.pivot_offset = Vector2(125, 125)
	kok.add_child(balon)


static func karisim(a: String, b: String) -> String:
	for k in TARIF:
		if a != b and TARIF[k].has(a) and TARIF[k].has(b):
			return k
	return ""


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	deneme = 0
	secilen.clear()
	_temizle()
	boyalar.clear()
	if tur_no == 0:
		siradakiler = ["turuncu", "yesil", "mor"]
		if biten_set() >= 1:
			siradakiler.append("pembe")
		siradakiler.shuffle()
	hedef = siradakiler[tur_no]
	for c in balon.get_children():
		c.queue_free()
	var h := R.yap(hedef, 190.0)
	h.position = Vector2(30, 30)
	balon.add_child(h)
	balon.scale = Vector2.ZERO
	balon.create_tween().tween_property(balon, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	kutu.add_child(_panel(PALET - Vector2(330, 270), Vector2(660, 540), Color(1, 0.99, 0.95), 250, 8))
	damlalar = Control.new()
	damlalar.position = PALET
	damlalar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kutu.add_child(damlalar)
	var l: Array = BOYALAR.keys().slice(0, 3 if biten_set() < 1 else 4)
	var ara := 320.0 if l.size() == 3 else 250.0
	for i in l.size():
		var ic := Control.new()
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var k := _kart(ic, l[i], Vector2(BOYA_BOY, BOYA_BOY), _secildi)
		for a in ["normal", "hover", "pressed", "focus", "disabled"]:
			k.add_theme_stylebox_override(a, _stil(BOYALAR[l[i]], int(BOYA_BOY / 2.0), 8))
		var parlak := _panel(Vector2(56, 40), Vector2(48, 28), Color(1, 1, 1, 0.6), 14, 0)
		parlak.rotation = -0.5
		k.add_child(parlak)
		k.position = Vector2(540.0 + (i - (l.size() - 1) / 2.0) * ara - BOYA_BOY / 2.0, BOYA_Y)
		boyalar.append(k)
	_poz("merak_yana")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(0.5).timeout
	if benim != sira:
		return
	Kelimeler.hemen(hedef)
	kilitli = false


func _damla(renk: Color, cap: float) -> Panel:
	var p := _panel(-Vector2(cap, cap) / 2.0, Vector2(cap, cap), renk, int(cap / 2.0), 6)
	p.pivot_offset = Vector2(cap, cap) / 2.0
	return p


func _hopla(k: Control) -> void:
	var tw := k.create_tween()
	tw.tween_property(k, "scale", Vector2(1.16, 1.16), 0.14)
	tw.tween_property(k, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _secildi(k: Button) -> void:
	var ad: String = k.get_meta("ad")
	if kilitli:
		return
	_hopla(k)
	if secilen.has(ad):                          # aynı boya ikinci kez katılmaz
		SesYoneticisi.efekt("boing", 0.1, -8.0)
		return
	secilen.append(ad)
	SesYoneticisi.efekt("pop", 0.1, -4.0)
	var d := _damla(BOYALAR[ad], 230.0)
	var yer := d.position + Vector2(-110 if secilen.size() == 1 else 110, 0)
	d.position = k.position + k.size / 2.0 - PALET + d.position
	d.create_tween().tween_property(d, "position", yer, 0.28).set_trans(Tween.TRANS_SINE)
	damlalar.add_child(d)
	if secilen.size() == 1:
		if BOYALAR.has(ad) and ad != "beyaz":
			Kelimeler.hemen(ad)
		return
	_karistir()


func _karistir() -> void:
	var benim := sira
	kilitli = true
	var sonuc := karisim(secilen[0], secilen[1])
	_poz("sasirma")
	await get_tree().create_timer(0.35).timeout
	if benim != sira:
		return
	SesYoneticisi.efekt("karistirma", 0.05)
	var tw := damlalar.create_tween()            # iki damla döne döne birbirine karışır
	tw.tween_property(damlalar, "rotation", TAU * 2.0, 1.0).set_trans(Tween.TRANS_SINE)
	for d in damlalar.get_children():
		tw.parallel().tween_property(d, "position", -d.size / 2.0, 1.0).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(1.0).timeout
	if benim != sira:
		return
	for d in damlalar.get_children():
		d.queue_free()
	damlalar.rotation = 0.0
	var renk: Color
	if sonuc != "":
		renk = R.RENK[sonuc]
	else:                                       # beyazla açılan sarı ya da mavi: adı yine o rengin adıdır
		var asil: String = secilen.filter(func(a): return a != "beyaz")[0]
		renk = ACIK[asil]
	var b := _damla(renk, 330.0)
	b.scale = Vector2(0.6, 0.6)
	b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	damlalar.add_child(b)
	SesYoneticisi.efekt("pop", 0.2, -4.0)
	var soz: String = sonuc if sonuc != "" else secilen.filter(func(a): return a != "beyaz")[0]
	var sn: float = Kelimeler.hemen(soz)
	if sonuc == hedef:
		if deneme == 0:
			OyunDurumu.zor_bildi(hedef)
		SesYoneticisi.efekt("ding", 0.1)
		_tur_bitti(maxf(sn, 0.5) + 0.9)
		return
	deneme += 1
	await get_tree().create_timer(maxf(sn, 0.5) + 0.5).timeout
	if benim != sira:
		return
	b.create_tween().tween_property(b, "scale", Vector2.ZERO, 0.2)
	secilen.clear()
	await get_tree().create_timer(0.25).timeout
	if benim != sira:
		return
	b.queue_free()
	_poz("merak_yana")
	_hopla(balon)
	Kelimeler.hemen(hedef)
	if deneme >= 2:
		for k in boyalar:
			if TARIF[hedef].has(k.get_meta("ad")):
				_hopla(k)
	kilitli = false


func _kapandi() -> void:
	_temizle()
	boyalar.clear()
	secilen.clear()
