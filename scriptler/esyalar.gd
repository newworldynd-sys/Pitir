extends Node2D
## Odalar arası eşya: bahçede açan çiçek saksısıyla birlikte alınır, Pıtır taşır, başka odada yerine konur.
## Tek kaynak OyunDurumu.veri["esyalar"]: her eşya {"tur", "renk", "oda", "yer"}. oda = ELDE ise Pıtır taşıyordur.
## Eşya hiçbir anda iki yerde ya da hiçbir yerde değildir; taşırken oyun kapansa da kaybolmaz.
##   sürükle → Pıtır'a bırak: taşır · yere bırak: en yakın boş yere konur
##   dokun: elindekini bu odada boş yere koyar; duran saksı sallanır
## Yeni eşya türü için _yap() içine çizimini eklemek yeterlidir.

const ELDE := -1
const BAHCE := 3
const YERLER := {
	0: [Vector2(650, 792), Vector2(770, 792), Vector2(890, 792)],    # yatak odası penceresi
	1: [Vector2(500, 716), Vector2(645, 716)],                       # mutfak penceresi
	2: [Vector2(322, 362)],                                          # banyo rafı
}
const OLCEK := 0.44
const EL_PIKSEL := Vector2(512, 850)            # saksı tabanının Pıtır üzerindeki yeri
const KUVET_YANI := Vector2(2160 + 250, 1560)   # Pıtır küvetteyken saksı halıda bekler
const CEKME_ESIK := 40.0

var ana
var pitir
var bahce
var dugumler: Array[Node2D] = []     # veri["esyalar"] ile aynı sırada
var cekilen := -1                    # sürüklenen eşya
var cekilen_saksi := -1              # bahçeden henüz alınmamış saksı
var cekme_bas := Vector2.ZERO
var cekiliyor := false
var hayalet: Node2D
var koklanan := -1                   # bir kez dokunulan saksı; ikinci dokunuş Pıtır'a verir
var kokla_sayac := 0.0


func _ready() -> void:
	z_index = 3
	ana = get_parent()
	pitir = ana.get_node("Pitir")
	bahce = ana.get_node("Odalar/Bahce")
	pitir.duraklatildi.connect(_cekmeyi_birak)
	OyunDurumu.sifirlandi.connect(_yukle)
	_yukle()


func _liste() -> Array:
	return OyunDurumu.veri["esyalar"]


func _yukle() -> void:
	_cekmeyi_birak()
	for d in dugumler:
		d.queue_free()
	dugumler.clear()
	# bozuk ya da çakışan kayıt eşyayı yok etmez: elde sayılır ya da boş yere kayar
	var temiz := []
	var dolu := {}
	for e in OyunDurumu.veri.get("esyalar", []):
		if typeof(e) != TYPE_DICTIONARY:
			continue
		var k := {"tur": str(e.get("tur", "saksi")), "renk": int(e.get("renk", 0)), "oda": int(e.get("oda", ELDE)), "yer": int(e.get("yer", 0))}
		var gecerli: bool = k["oda"] == ELDE and not dolu.has(ELDE)
		if YERLER.has(k["oda"]) and k["yer"] >= 0 and k["yer"] < YERLER[k["oda"]].size() and not dolu.has([k["oda"], k["yer"]]):
			gecerli = true
		if not gecerli:
			for o in YERLER:
				for y in YERLER[o].size():
					if not gecerli and not dolu.has([o, y]):
						k["oda"] = o
						k["yer"] = y
						gecerli = true
		if gecerli:
			dolu[ELDE if k["oda"] == ELDE else [k["oda"], k["yer"]]] = true
			temiz.append(k)
	OyunDurumu.veri["esyalar"] = temiz
	for e in temiz:
		var d := _yap(e)
		add_child(d)
		dugumler.append(d)
		d.position = _elde_yeri() if e["oda"] == ELDE else _yer(e["oda"], e["yer"])
	_eli_guncelle()


func _yap(e: Dictionary) -> Node2D:
	var kok := Node2D.new()
	kok.scale = Vector2.ONE * OLCEK
	for p in [["saksi_dolgu", Vector2(0, -98)], ["saksi_cizgi", Vector2(0, -98)], ["cicek", Vector2(0, -216)]]:
		var s := Sprite2D.new()
		s.texture = load("res://gorseller/bahce/%s.png" % p[0])
		s.position = p[1]
		if p[0] == "saksi_dolgu":
			s.modulate = bahce.RENKLER[posmod(e["renk"], bahce.RENKLER.size())]
		kok.add_child(s)
	return kok


func _yer(oda: int, yer: int) -> Vector2:
	return Vector2(1080.0 * oda, 0) + YERLER[oda][yer]


func _elde_yeri() -> Vector2:
	return KUVET_YANI if pitir.sapka_gizli else pitir.to_global(pitir._px(EL_PIKSEL)) + Vector2(0, pitir.govde.position.y)


func eldeki() -> int:
	var l := _liste()
	for i in l.size():
		if l[i]["oda"] == ELDE:
			return i
	return -1


func _eli_guncelle() -> void:
	pitir.eli_dolu = eldeki() >= 0 or (ana.has_node("Bag") and ana.get_node("Bag").elde())


## Odadaki boş yerlerden noktaya en yakını; yoksa -1.
func _bos_yer(oda: int, dunya: Vector2) -> int:
	if not YERLER.has(oda):
		return -1
	var dolu := []
	for e in _liste():
		if e["oda"] == oda:
			dolu.append(e["yer"])
	var en := -1
	var uzaklik := INF
	for y in YERLER[oda].size():
		var u := _yer(oda, y).distance_to(dunya)
		if y not in dolu and u < uzaklik:
			uzaklik = u
			en = y
	return en


func _herhangi_bos_yer() -> bool:
	for o in YERLER:
		if _bos_yer(o, Vector2.ZERO) >= 0:
			return true
	return false


# --------------------------------------------------------------------- taşıma

func _process(delta: float) -> void:
	kokla_sayac -= delta
	var i := eldeki()
	if i >= 0 and not (cekiliyor and cekilen == i):
		# yürürken gecikmesin: yatayda Pıtır'a kilitli; küvete girip çıkarken ve ele alınırken yumuşak
		var h := _elde_yeri()
		var d := dugumler[i]
		d.position = h if d.position.distance_to(h) < 60.0 else d.position.lerp(h, 1.0 - exp(-delta * 22.0))


## Oda geçişi bitti: yatak odasında boş yer varsa Pıtır saksıyı kendisi yerleştirir.
func odaya_girildi(oda: int) -> void:
	if oda != 0 or eldeki() < 0:
		return
	await get_tree().create_timer(0.6).timeout
	if ana.oda == 0 and not ana.gecis and not cekiliyor and eldeki() >= 0:
		_koy(eldeki(), dugumler[eldeki()].position)


func _koy(i: int, dunya: Vector2) -> bool:
	var e: Dictionary = _liste()[i]
	if ana.oda == BAHCE:
		var bos: int = bahce.bos_saksi_yeri(dunya)
		if bos < 0:
			pitir.ilgilen()
			return false
		_liste().remove_at(i)
		dugumler[i].queue_free()
		dugumler.remove_at(i)
		bahce.saksiyi_geri_koy(bos, e["renk"])
	else:
		var yer := _bos_yer(ana.oda, dunya)
		if yer < 0:
			pitir.ilgilen()
			return false
		e["oda"] = ana.oda
		e["yer"] = yer
		var d := dugumler[i]
		var bas := d.position
		var hedef := _yer(ana.oda, yer)
		var tw := d.create_tween()
		tw.tween_method(func(t: float): d.position = bas.lerp(hedef, t) - Vector2(0, sin(t * PI) * 160.0), 0.0, 1.0, 0.55)
		tw.tween_callback(func(): SesYoneticisi.efekt("pop", 0.1))
		_salla(d, 0.55)
	SesYoneticisi.efekt("boing", 0.1, -5.0)
	_eli_guncelle()
	OyunDurumu.kaydet()
	pitir.sevin("esya")
	return true


func _eline_al(i: int) -> void:
	_liste()[i]["oda"] = ELDE
	_eli_guncelle()
	OyunDurumu.kaydet()
	OyunDurumu.etkinlik_say("tasima")
	SesYoneticisi.efekt("pop", 0.1)
	pitir.ilgilen()


func _bahceden_al(saksi: int, dunya: Vector2) -> bool:
	if pitir.eli_dolu or not _herhangi_bos_yer():
		return false
	var e := {"tur": "saksi", "renk": int(bahce.saksilar[saksi]["renk"]), "oda": ELDE, "yer": 0}
	bahce.saksiyi_bosalt(saksi)       # aynı karede listeye girer: arada kayıt yazılamaz
	_liste().append(e)
	var d := _yap(e)
	d.position = dunya
	add_child(d)
	dugumler.append(d)
	_eline_al(_liste().size() - 1)
	return true


func _salla(d: Node2D, gecikme: float = 0.0) -> void:
	var tw := d.create_tween()
	tw.tween_interval(gecikme)
	for a in [0.12, -0.1, 0.06, 0.0]:
		tw.tween_property(d, "rotation", a, 0.09)


# --------------------------------------------------------------------- dokunma ve sürükleme

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if ana.gecis or cekilen >= 0 or cekilen_saksi >= 0 or pitir.durum == pitir.Durum.UYKU:
		return
	var p: Vector2 = get_canvas_transform().affine_inverse() * event.position
	for i in dugumler.size():
		var f := p - (dugumler[i].position + Vector2(0, -65))
		if absf(f.x) < 70.0 and absf(f.y) < 90.0:
			cekilen = i
			break
	if cekilen < 0 and ana.oda == BAHCE and p.y > 960.0:
		var s: int = bahce._yakin_saksi(bahce.to_local(p))
		if s >= 0 and bahce.saksilar[s]["asama"] == bahce.CICEK:
			cekilen_saksi = s
	if cekilen >= 0 or cekilen_saksi >= 0:
		get_viewport().set_input_as_handled()
		pitir.etkilesim()
		cekme_bas = p


func _input(event: InputEvent) -> void:
	if cekilen < 0 and cekilen_saksi < 0:
		return
	if not (event is InputEventMouse):
		return
	var p: Vector2 = get_canvas_transform().affine_inverse() * event.position
	if event is InputEventMouseMotion:
		get_viewport().set_input_as_handled()
		if not cekiliyor and p.distance_to(cekme_bas) > CEKME_ESIK:
			cekiliyor = true
			if cekilen_saksi >= 0:
				hayalet = _yap({"renk": bahce.saksilar[cekilen_saksi]["renk"]})
				add_child(hayalet)
				bahce.saksilar[cekilen_saksi]["kok"].modulate.a = 0.25
		if cekiliyor:
			(hayalet if hayalet else dugumler[cekilen]).position = p + Vector2(0, 60)
	elif event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		var i := cekilen
		var s := cekilen_saksi
		var suruklendi := cekiliyor
		_cekmeyi_birak()
		if s >= 0:
			_saksi_birakildi(s, p, suruklendi)
		else:
			_esya_birakildi(i, p, suruklendi)


func _pitirde_mi(p: Vector2) -> bool:
	return pitir.govdede_mi(p) or p.distance_to(pitir.to_global(pitir._px(Vector2(512, 600)))) < 260.0


func _saksi_birakildi(s: int, p: Vector2, suruklendi: bool) -> void:
	if suruklendi:
		if not (_pitirde_mi(p) and _bahceden_al(s, p)):
			bahce._saksi_zipla(s)
			pitir.ilgilen()
	elif koklanan == s and kokla_sayac > 0.0 and _bahceden_al(s, bahce.to_global(bahce.YERLER[s])):
		koklanan = -1                 # sürükleyemeyen küçük eller: ikinci dokunuş da verir
	else:
		koklanan = s
		kokla_sayac = 6.0
		bahce._saksi_zipla(s)
		Kelimeler.soyle("cicek")
		var x: float = bahce.YERLER[s].x
		pitir.git(1080.0 * BAHCE + clampf(x + (330.0 if x < 540.0 else -330.0), 380.0, 700.0), pitir.kokla)


func _esya_birakildi(i: int, p: Vector2, suruklendi: bool) -> void:
	var elde: bool = _liste()[i]["oda"] == ELDE
	if elde:
		if not suruklendi or not _pitirde_mi(p):
			_koy(i, p)
	elif suruklendi and _pitirde_mi(p) and not pitir.eli_dolu:
		_eline_al(i)
	elif suruklendi:
		var yer := _bos_yer(ana.oda, p)
		var e: Dictionary = _liste()[i]
		if yer >= 0 and _yer(ana.oda, yer).distance_to(p) < _yer(ana.oda, e["yer"]).distance_to(p):
			e["yer"] = yer
			OyunDurumu.kaydet()
		dugumler[i].create_tween().tween_property(dugumler[i], "position", _yer(e["oda"], e["yer"]), 0.25)
		SesYoneticisi.efekt("pop", 0.1)
	else:
		_salla(dugumler[i])
		Kelimeler.soyle("cicek")
		pitir.kokla()


## Yarım kalan sürükleme: eşya kayıttaki yerine döner.
func _cekmeyi_birak() -> void:
	if hayalet:
		hayalet.queue_free()
		hayalet = null
	if cekilen_saksi >= 0:
		bahce.saksilar[cekilen_saksi]["kok"].modulate.a = 1.0
	if cekiliyor and cekilen >= 0 and cekilen < dugumler.size() and _liste()[cekilen]["oda"] != ELDE:
		dugumler[cekilen].position = _yer(_liste()[cekilen]["oda"], _liste()[cekilen]["yer"])
	cekilen = -1
	cekilen_saksi = -1
	cekiliyor = false
