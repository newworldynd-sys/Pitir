extends "res://scriptler/oyun_tabani.gd"
## "Ayıkla": ortadaki nesneleri çocuk ait olduğu sepete sürükler. Üç tür tur sırayla gelir:
## renk (kırmızılar, sarılar, yeşiller), büyük–küçük ve yer (orman, plaj, yol, mutfak).
## Sınıflandırma oyunudur. İlk nesneyi Pıtır koyar: kural sözsüz anlaşılır. Yanlış sepet sallanır,
## nesne yerine döner, doğru sepet hoplar; ceza yoktur. İki sepet → üç, dört nesne → altı. Üç tur bir set.

const SEPET_Y := 1270.0
const NESNE_BOY := 190.0
const RENKLER := {
	"kirmizi": ["elma", "cilek", "kirmizi"], "sari": ["muz", "yildiz", "sari"], "yesil": ["armut", "brokoli", "yesil"],
}
const YERLER := {
	"oda_orman": ["tavsan", "sincap", "baykus", "kirpi"], "oda_plaj": ["balik", "yengec", "deniz_yildizi", "kabuk"],
	"oda_yol": ["araba", "otobus", "tren", "ucak"], "oda_mutfak": ["kase", "kasik", "bardak", "havuc"],
}

var tur := "renk"
var sepetler: Array[Control] = []      # meta: ad
var parcalar: Array[Control] = []      # meta: ad, sepet, ev, oturdu
var tutulan: Control
var oturan := 0
var yanildi := false


func _init() -> void:
	etkinlik = "ayikla"
	set_turu = 3
	zemin_rengi = Color(0.93, 0.97, 0.86)
	zemin_odasi = "bahce"
	pitir_boy = 290.0
	pitir_yeri = Vector2(395, 40)


func _dugme_ikonu() -> void:
	for i in 2:
		var s := _resim("bahce/sepet", 58.0)
		s.position = Vector2(8 + i * 50, 54)
		dugme.add_child(s)
	var e := _resim("ikonlar/elma", 40.0)
	e.position = Vector2(17, 20)
	dugme.add_child(e)
	var m := _resim("yiyecek/muz", 42.0)
	m.position = Vector2(66, 18)
	dugme.add_child(m)


func sepet_sayisi() -> int:
	return 2 if tur == "boyut" or biten_set() < 1 else 3


func nesne_sayisi() -> int:
	return 4 if biten_set() < 1 else 6


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	yanildi = false
	tutulan = null
	oturan = 0
	_temizle()
	sepetler.clear()
	parcalar.clear()
	tur = ["renk", "boyut", "yer"][tur_no]
	var gruplar: Array = ["buyuk", "kucuk"]
	if tur != "boyut":
		gruplar = (RENKLER if tur == "renk" else YERLER).keys()
		gruplar.shuffle()
		gruplar = gruplar.slice(0, sepet_sayisi())
	_sepetleri_kur(gruplar)
	_nesneleri_kur(gruplar)
	_poz("merak_yana")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(1.1).timeout
	if benim != sira:
		return
	_poz("gosterme")                           # ilkini Pıtır koyar
	_yerine_koy(parcalar[0], 0.6)
	await get_tree().create_timer(1.5).timeout
	if benim != sira:
		return
	_poz("merak_yana")
	kilitli = false


func _sepetleri_kur(gruplar: Array) -> void:
	var n := gruplar.size()
	var boy := 380.0 if n == 2 else 320.0
	for i in n:
		var s := _resim("bahce/sepet", boy)
		s.position = Vector2(SAHNE.x * (i + 0.5) / n - boy / 2.0, SEPET_Y + (380.0 - boy) / 2.0)
		s.pivot_offset = Vector2(boy, boy) / 2.0
		s.set_meta("ad", gruplar[i])
		var e := _panel(Vector2(boy / 2.0 - 75.0, boy * 0.47), Vector2(150, 150), Color(1, 0.99, 0.95), 75)
		var im: Control
		if tur == "boyut":                       # iki daire: büyük dolu, küçük dolu
			var cap := 104.0 if gruplar[i] == "buyuk" else 40.0
			im = _panel(Vector2.ZERO, Vector2(cap, cap), Color(0.62, 0.4, 0.86), int(cap / 2.0), 5)
		else:
			im = R.yap(gruplar[i], 116.0)
		im.position = (Vector2(150, 150) - im.size) / 2.0
		e.add_child(im)
		s.add_child(e)
		kutu.add_child(s)
		sepetler.append(s)


func _nesneleri_kur(gruplar: Array) -> void:
	var n := nesne_sayisi()
	var secim: Array = []                        # [nesne, sepet sırası, boy]
	if tur == "boyut":
		var adlar := _nesneler(n / 2)               # aynı nesnenin büyüğü ve küçüğü
		for a in adlar:
			secim.append([a, 0, 235.0])
			secim.append([a, 1, 110.0])
	else:
		for i in gruplar.size():
			var l: Array = (RENKLER if tur == "renk" else YERLER)[gruplar[i]].filter(func(a): return R.var_mi(a))
			l.shuffle()
			for a in l.slice(0, n / gruplar.size()):
				secim.append([a, i, NESNE_BOY])
	secim.shuffle()
	var sutun := 2 if n == 4 else 3
	for i in secim.size():
		var boy: float = secim[i][2]
		var p := Control.new()
		p.size = Vector2(250, 250)
		p.pivot_offset = p.size / 2.0
		p.mouse_filter = Control.MOUSE_FILTER_STOP
		var r := R.yap(secim[i][0], boy)
		r.position = (p.size - r.size) / 2.0
		p.add_child(r)
		var ev := Vector2(540.0 + (i % sutun - (sutun - 1) / 2.0) * 310.0, 540.0 + (i / sutun) * 310.0) - p.size / 2.0
		p.position = ev
		p.set_meta("ad", secim[i][0])
		p.set_meta("sepet", secim[i][1])
		p.set_meta("ev", ev)
		p.set_meta("oturdu", false)
		p.gui_input.connect(_parca_girdi.bind(p))
		p.scale = Vector2.ZERO
		var tw := p.create_tween()
		tw.tween_interval(0.07 * i)
		tw.tween_property(p, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		kutu.add_child(p)
		parcalar.append(p)


func _parca_girdi(event: InputEvent, p: Control) -> void:
	if p.get_meta("oturdu"):
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and not kilitli and tutulan == null:
			tutulan = p
			p.move_to_front()
			p.scale = Vector2(1.12, 1.12)
			SesYoneticisi.efekt("tik", 0.1, -8.0)
		elif not event.pressed and tutulan == p:
			tutulan = null
			birak(p)
	elif event is InputEventMouseMotion and tutulan == p:
		p.position += event.relative


## Nesne bırakıldı (sınama da çağırır): sepetin üstündeyse denetlenir, değilse yerine döner.
func birak(p: Control) -> void:
	var orta := p.position + p.size / 2.0
	for i in sepetler.size():
		var s := sepetler[i]
		if not Rect2(s.position - Vector2(10, 90), s.size + Vector2(20, 180)).has_point(orta):
			continue
		if i == p.get_meta("sepet"):
			_yerine_koy(p, 0.18)
			return
		if not yanildi:
			OyunDurumu.zor_isaretle(sepetler[p.get_meta("sepet")].get_meta("ad"))
		yanildi = true
		_salla(s, false)
		_hopla(sepetler[p.get_meta("sepet")])
		break
	p.scale = Vector2.ONE
	if orta.distance_to(p.get_meta("ev") + p.size / 2.0) < 30.0:
		_hopla(sepetler[p.get_meta("sepet")])        # yalnız dokundu: nereye gideceğini sepet gösterir
	p.create_tween().tween_property(p, "position", p.get_meta("ev"), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _hopla(s: Control) -> void:
	var tw := s.create_tween()
	tw.tween_property(s, "scale", Vector2(1.12, 1.12), 0.14)
	tw.tween_property(s, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _yerine_koy(p: Control, sure: float) -> void:
	var s := sepetler[p.get_meta("sepet")]
	p.set_meta("oturdu", true)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	oturan += 1
	var kacinci := parcalar.filter(func(q): return q.get_meta("oturdu") and q.get_meta("sepet") == p.get_meta("sepet")).size()
	var hedef := s.position + Vector2(s.size.x / 2.0 + (kacinci - 2) * 70.0, s.size.y * 0.24) - p.size / 2.0
	var tw := p.create_tween()
	tw.tween_property(p, "position", hedef, sure).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(p, "scale", Vector2(0.6, 0.6), sure)
	SesYoneticisi.efekt("pop", 0.1 + 0.05 * oturan, -4.0)
	_hopla(s)
	# yer turunda nesnenin adı, öbürlerinde sepetin adı (kırmızı, büyük) söylenir
	var sn: float = Kelimeler.hemen(p.get_meta("ad") if tur == "yer" else s.get_meta("ad"))
	if oturan >= parcalar.size():
		kilitli = true
		if not yanildi:
			OyunDurumu.zor_bildi(s.get_meta("ad"))
		SesYoneticisi.efekt("ding", 0.1)
		_tur_bitti(maxf(sn, 0.5) + 0.8)


func _kapandi() -> void:
	tutulan = null
	_temizle()
	sepetler.clear()
	parcalar.clear()
