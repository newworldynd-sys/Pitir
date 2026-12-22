extends Node2D
## Meyve Bağı: çocuk bahçedeki ağacı sallar → elma ve armut düşer → dokununca sepete zıplar (ya da sürüklenir) →
## Pıtır dolu sepeti mutfağa taşır → meyveler sepetten kaseye ya da Pıtır'a verilir. Çilek çimende yetişir.
## Yerde kalan meyveyi Pıtır da toplar; odadan çıkınca yerdekiler sepete girer. Sayaç, hedef, çürüme yoktur.
## Sepet tek yerdedir: OyunDurumu.veri["sepet"] = {"yer": "bahce" | "el" | "mutfak", "icerik": [ad, ...]}

const BAHCE_X := 3240.0
const MUTFAK_X := 1080.0
const DOKU := {
	"elma": "res://gorseller/ikonlar/elma.png", "armut": "res://gorseller/yiyecek/armut.png",
	"cilek": "res://gorseller/yiyecek/cilek.png",
}
## Dalların ve çimenin meyve yerleri (bahçe pikseli)
const DALLAR := [
	["elma", Vector2(105, 350)], ["armut", Vector2(215, 285)], ["elma", Vector2(335, 330)],
	["armut", Vector2(455, 400)], ["elma", Vector2(195, 440)], ["armut", Vector2(330, 455)],
	["cilek", Vector2(268, 1062)], ["cilek", Vector2(318, 1112)],
]
const SEPET_BAHCE := Vector2(BAHCE_X + 255, 1430)      # sepetin tabanı
const SEPET_MUTFAK := Vector2(MUTFAK_X + 935, 1660)
const KUVET_YANI := Vector2(2160 + 250, 1600)
const EL_PIKSEL := Vector2(512, 900)
const SEPET_ICI := [Vector2(-58, -38), Vector2(2, -34), Vector2(60, -38), Vector2(-30, -66), Vector2(32, -68), Vector2(0, -92)]
const EN_COK := 6
const MEYVE_BOY := 0.37
const YENIDEN_SN := 14.0       # boşalan dalda yeni meyvenin belirmesi
const YARDIM_SN := 5.0

var ana
var pitir
var esyalar
var dal: Array[Sprite2D] = []             # DALLAR ile aynı sırada; null = dal boş
var dal_sayac: Array[float] = []
var yerde: Array[Sprite2D] = []           # düşmüş meyveler (meta "ad")
var sepet: Node2D
var meyve_kok: Node2D
var cekilen: Sprite2D
var cekilen_sepetten := false
var cekme_bas := Vector2.ZERO
var cekiliyor := false
var sepete_basildi := false
var yardim := -1.0
var sallama_bekle := 0.0
var sepet_tw: Tween


func _ready() -> void:
	z_index = 3
	ana = get_parent()
	pitir = ana.get_node("Pitir")
	esyalar = ana.get_node("Esyalar")
	for i in DALLAR.size():
		dal.append(null)
		dal_sayac.append(0.0)
	sepet = Node2D.new()
	add_child(sepet)
	for p in ["sepet", "", "sepet_on"]:
		if p == "":
			meyve_kok = Node2D.new()
			sepet.add_child(meyve_kok)
			continue
		var s := Sprite2D.new()
		s.texture = load("res://gorseller/bahce/%s.png" % p)
		s.offset = Vector2(0, -114)            # orijin: sepetin tabanı
		sepet.add_child(s)
	pitir.duraklatildi.connect(_cekmeyi_birak)
	OyunDurumu.sifirlandi.connect(_yukle)
	_yukle()


func _yukle() -> void:
	_cekmeyi_birak()
	var k = OyunDurumu.veri.get("sepet")
	var temiz := {"yer": "bahce", "icerik": []}
	if typeof(k) == TYPE_DICTIONARY:
		if k.get("yer") in ["el", "mutfak"] and not (k["yer"] == "el" and esyalar.eldeki() >= 0):
			temiz["yer"] = k["yer"]
		if typeof(k.get("icerik")) == TYPE_ARRAY:
			temiz["icerik"] = k["icerik"].filter(func(a): return a in DOKU).slice(0, EN_COK)
	OyunDurumu.veri["sepet"] = temiz
	for m in yerde:
		m.queue_free()
	yerde.clear()
	for i in DALLAR.size():
		if dal[i] == null:
			_dalda_yetistir(i, false)
	_sepeti_ciz()
	sepet.position = _sepet_yeri()
	esyalar._eli_guncelle()


func _durum() -> Dictionary:
	return OyunDurumu.veri["sepet"]


func elde() -> bool:
	return typeof(OyunDurumu.veri.get("sepet")) == TYPE_DICTIONARY and OyunDurumu.veri["sepet"].get("yer") == "el"


func _sepet_yeri() -> Vector2:
	match _durum()["yer"]:
		"mutfak": return SEPET_MUTFAK
		"el": return KUVET_YANI if pitir.sapka_gizli else pitir.to_global(pitir._px(EL_PIKSEL)) + Vector2(0, pitir.govde.position.y)
	return SEPET_BAHCE


func _sepet_olcek() -> float:
	return {"bahce": 0.8, "el": 0.68, "mutfak": 0.9}[_durum()["yer"]]


func _meyve(ad: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(DOKU[ad])
	s.set_meta("ad", ad)
	s.scale = _boy(s)
	return s


func _boy(s: Sprite2D) -> Vector2:
	return Vector2.ONE * MEYVE_BOY * (0.85 if s.get_meta("ad") == "cilek" else 1.0) * 256.0 / s.texture.get_width()


func _sepeti_ciz() -> void:
	for c in meyve_kok.get_children():
		c.queue_free()
	var l: Array = _durum()["icerik"]
	for i in range(l.size() - 1, -1, -1):         # üsttekiler arkada başlar, öndekiler son çizilir
		var s := _meyve(l[i])
		s.position = SEPET_ICI[i] + Vector2(0, -84)
		s.scale *= 1.12
		s.rotation = [-0.25, 0.1, 0.3, 0.2, -0.2, 0.0][i]
		meyve_kok.add_child(s)
	sepet.scale = Vector2.ONE * _sepet_olcek()


func _sepet_salla() -> void:
	var tw := sepet.create_tween()
	for a in [0.08, -0.07, 0.04, 0.0]:
		tw.tween_property(sepet, "rotation", a, 0.07)


# --------------------------------------------------------------------- ağaç

func _dalda_yetistir(i: int, canli: bool) -> void:
	var s := _meyve(DALLAR[i][0])
	s.position = Vector2(BAHCE_X, 0) + DALLAR[i][1]
	s.z_index = -3                               # ağaçta: Pıtır'ın arkasında
	add_child(s)
	move_child(s, 0)
	dal[i] = s
	if canli:
		var boy := s.scale
		s.scale = Vector2.ZERO
		s.create_tween().tween_property(s, "scale", boy, 0.9).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _agacta_mi(p: Vector2) -> bool:
	var y := p - Vector2(BAHCE_X, 0)
	var f := (y - Vector2(265, 420)) / Vector2(290, 215)
	return f.length() < 1.0 or (y.x < 140 and y.y > 560 and y.y < 860)


func _agaci_salla() -> void:
	if sallama_bekle > 0.0:
		return
	sallama_bekle = 0.7
	SesYoneticisi.efekt_ya("yaprak", "ruzgar", 0.15)
	Kelimeler.soyle("agac", 0.5)
	for i in (4 if pitir.az_hareket else 9):
		_yaprak()
	var asili := []
	for i in 6:
		if dal[i]:
			asili.append(i)
			var tw := dal[i].create_tween()
			for a in [0.3, -0.28, 0.18, -0.1, 0.0]:
				tw.tween_property(dal[i], "rotation", a, 0.09)
	pitir.ilgilen()
	asili.shuffle()
	var yer: int = 2 if yerde.size() < 5 else 0
	for i in asili.slice(0, yer):
		_dusur(i, randf_range(0.25, 0.55))


func _yaprak() -> void:
	var s := Sprite2D.new()
	s.texture = load("res://gorseller/efektler/yaprak.png")
	s.position = Vector2(BAHCE_X + randf_range(60, 480), randf_range(330, 560))
	s.rotation = randf() * TAU
	s.scale = Vector2.ONE * randf_range(0.5, 0.85)
	add_child(s)
	var sure := randf_range(1.3, 2.2)
	var bas := s.position
	var tw := s.create_tween().set_parallel()
	tw.tween_method(func(t: float): s.position = bas + Vector2(sin(t * 7.0 + bas.x) * 45.0, t * 620.0), 0.0, 1.0, sure)
	tw.tween_property(s, "rotation", s.rotation + randf_range(-4, 4), sure)
	tw.tween_property(s, "modulate:a", 0.0, 0.3).set_delay(sure - 0.3)
	tw.chain().tween_callback(s.queue_free)


func _dusur(i: int, gecikme: float) -> void:
	var s := dal[i]
	dal[i] = null
	dal_sayac[i] = YENIDEN_SN + randf_range(0, 5)
	yerde.append(s)
	s.set_meta("dusuyor", true)
	s.z_index = 0
	yardim = YARDIM_SN
	var yan: float = [randf_range(330, 390), randf_range(700, 800)][yerde.size() % 2]      # iki yana: Pıtır'ın üstünde kalmasın
	var hedef := Vector2(BAHCE_X + yan, randf_range(1470, 1560))
	var tw := s.create_tween()
	tw.tween_interval(gecikme)
	# Pıtır tam altındaysa kafasına düşer: şaşırır, meyve sekip yana iner
	var kafa: Vector2 = pitir.to_global(pitir._px(Vector2(512, 160)))
	if absf(s.position.x - kafa.x) < 130.0 and pitir.durum in [pitir.Durum.DINLIYOR, pitir.Durum.TEPKI] and not pitir.yuruyor:
		tw.tween_property(s, "position:y", kafa.y, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(pitir.sasir)
	var asil := [Vector2.ZERO]
	tw.tween_callback(func(): asil[0] = s.position)
	tw.tween_method(func(t: float): s.position = Vector2(lerpf(asil[0].x, hedef.x, t), lerpf(asil[0].y, hedef.y, t * t)), 0.0, 1.0, 0.6)
	tw.tween_callback(func():
		SesYoneticisi.efekt_ya("meyve_dus", "pop", 0.2, -4.0)
		s.set_meta("dusuyor", false))
	tw.tween_property(s, "position:y", hedef.y - 55.0, 0.13).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(s, "position:y", hedef.y, 0.13).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


# --------------------------------------------------------------------- toplama

## Meyve kavisle sepete girer. Sepet doluysa ya da burada değilse olduğu yerde hoplar.
func _sepete(s: Sprite2D) -> bool:
	if _durum()["yer"] == "mutfak" or _durum()["icerik"].size() >= EN_COK:
		var y := s.position.y
		var h := s.create_tween()
		h.tween_property(s, "position:y", y - 50.0, 0.12)
		h.tween_property(s, "position:y", y, 0.12)
		_sepet_salla()
		return false
	yerde.erase(s)
	var ad: String = s.get_meta("ad")
	_durum()["icerik"].append(ad)
	var kac: int = _durum()["icerik"].size()
	if kac > Kelimeler.SAYILAR.size():
		Kelimeler.soyle(ad)              # kayda hemen girer; animasyon yarıda kalsa da kaybolmaz
	OyunDurumu.etkinlik_say("meyve")
	var bas := s.position
	var hedef := sepet.position + Vector2(0, -100)
	var tw := s.create_tween()
	tw.tween_method(func(t: float): s.position = bas.lerp(hedef, t) - Vector2(0, sin(t * PI) * 190.0), 0.0, 1.0, 0.4)
	tw.tween_callback(func():
		s.queue_free()
		_sepeti_ciz()
		_sepet_salla()
		Kelimeler.say(kac)                 # sepettekiler sayılır: bir, iki, üç...
		SesYoneticisi.efekt("pop", 0.15))
	return true


## Pıtır yerdeki bir meyveyi alıp sepete atar (her sallamada bir kez; çocuk toplamazsa).
func _yardim_et() -> void:
	if ana.oda != 3 or yerde.is_empty() or pitir.eli_dolu or pitir.durum != pitir.Durum.DINLIYOR or cekilen \
			or _durum()["yer"] != "bahce" or _durum()["icerik"].size() >= EN_COK or ana.bahce.top_durum != "yerde":
		return
	var s: Sprite2D = yerde[0]
	pitir.git(BAHCE_X + 640.0, func():
		pitir.uzan(s.position.x if is_instance_valid(s) else BAHCE_X)
		await get_tree().create_timer(0.35).timeout
		if is_instance_valid(s) and s in yerde and s != cekilen:
			_sepete(s))


func _process(delta: float) -> void:
	sallama_bekle -= delta
	if _durum()["yer"] == "el":
		var h := _sepet_yeri()
		sepet.position = h if sepet.position.distance_to(h) < 60.0 else sepet.position.lerp(h, 1.0 - exp(-delta * 20.0))
	if ana.oda != 3 or ana.gecis:
		return
	for i in DALLAR.size():
		if dal[i] == null:
			dal_sayac[i] -= delta
			if dal_sayac[i] <= 0.0:
				_dalda_yetistir(i, true)
	if yardim > 0.0:
		yardim -= delta
		if yardim <= 0.0:
			_yardim_et()


# --------------------------------------------------------------------- sepeti taşıma

func _sepeti_kaldir() -> void:
	if pitir.eli_dolu or _durum()["icerik"].is_empty():
		_sepet_salla()
		pitir.ilgilen()
		return
	pitir.git(BAHCE_X + 480.0, func():
		if pitir.eli_dolu or _durum()["yer"] != "bahce":
			return
		_durum()["yer"] = "el"
		_yer_degisti()
		Kelimeler.soyle("sepet", 0.6)
		pitir.sevin("sepet"))


func _sepeti_koy(yer: String) -> void:
	_durum()["yer"] = yer
	_yer_degisti()
	if sepet_tw and sepet_tw.is_valid():
		sepet_tw.kill()
	var bas := sepet.position
	var hedef := _sepet_yeri()
	sepet_tw = sepet.create_tween()
	sepet_tw.tween_method(func(t: float): sepet.position = bas.lerp(hedef, t) - Vector2(0, sin(t * PI) * 120.0), 0.0, 1.0, 0.45)
	sepet_tw.tween_callback(func():
		SesYoneticisi.efekt("pop", 0.1)
		_sepet_salla())


func _yer_degisti() -> void:
	_sepeti_ciz()
	esyalar._eli_guncelle()
	OyunDurumu.kaydet()


func odaya_girildi(oda: int) -> void:
	if oda == 3 and _durum()["yer"] == "mutfak":
		_durum()["yer"] = "bahce"              # sepet bağa döner; içindekiler durur
		_yer_degisti()
		sepet.position = SEPET_BAHCE
	if oda == 1 and elde():
		await get_tree().create_timer(0.6).timeout
		if ana.oda == 1 and not ana.gecis and elde():
			_sepeti_koy("mutfak")
			pitir.sevin("sepet")


## Bahçeden çıkarken yerdekiler sepete girer (yer varsa).
func cikildi() -> void:
	_cekmeyi_birak()
	yardim = -1.0
	var girdi := false
	for m in yerde:
		if _durum()["yer"] != "mutfak" and _durum()["icerik"].size() < EN_COK:
			_durum()["icerik"].append(m.get_meta("ad"))
			girdi = true
		m.queue_free()
	yerde.clear()
	if girdi:
		_yer_degisti()


# --------------------------------------------------------------------- dokunma

func _sepette_mi(p: Vector2) -> bool:
	var f := (p - sepet.position) / sepet.scale
	return absf(f.x) < 118.0 and f.y > -230.0 and f.y < 15.0


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if ana.gecis or cekilen or pitir.durum == pitir.Durum.UYKU or pitir.durum == pitir.Durum.OYUN:
		return
	var p: Vector2 = get_canvas_transform().affine_inverse() * event.position
	cekme_bas = p
	if ana.oda == 3:
		for s in yerde:
			if not s.get_meta("dusuyor", false) and s.position.distance_to(p) < 75.0:
				cekilen = s
				break
		if cekilen == null:
			for i in [6, 7]:
				if dal[i] and dal[i].position.distance_to(p) < 60.0:   # çilek: çimenden koparılır
					cekilen = dal[i]
					cekilen.z_index = 0
					dal[i] = null
					dal_sayac[i] = YENIDEN_SN
					yerde.append(cekilen)
					break
	if cekilen == null and _sepette_mi(p):
		if _durum()["yer"] == "mutfak" and not _durum()["icerik"].is_empty() or _durum()["yer"] == "bahce":
			sepete_basildi = true
		elif elde():
			get_viewport().set_input_as_handled()
			if ana.oda == 3:
				_sepeti_koy("bahce")
			else:
				pitir.ilgilen()
			return
	if cekilen or sepete_basildi:
		get_viewport().set_input_as_handled()
		pitir.etkilesim()
	elif ana.oda == 3 and _agacta_mi(p):
		get_viewport().set_input_as_handled()
		_agaci_salla()


func _input(event: InputEvent) -> void:
	if (cekilen == null and not sepete_basildi) or not (event is InputEventMouse):
		return
	var p: Vector2 = get_canvas_transform().affine_inverse() * event.position
	if event is InputEventMouseMotion:
		get_viewport().set_input_as_handled()
		if not cekiliyor and p.distance_to(cekme_bas) > 40.0:
			cekiliyor = true
			if sepete_basildi and not _durum()["icerik"].is_empty():
				_sepetten_al(p)
		if cekiliyor and cekilen:
			cekilen.position = p
	elif event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		_birakildi(p)


## Sepetten bir meyve çeker: dokunulan yere en yakın olan. Yerine konana kadar kayıttan düşmez.
func _sepetten_al(p: Vector2) -> void:
	var i := _yakin_meyve(cekme_bas)
	cekilen = _meyve(_durum()["icerik"][i])
	cekilen.set_meta("sira", i)
	cekilen.scale *= 1.25
	cekilen.position = p
	add_child(cekilen)
	cekilen_sepetten = true


func _yakin_meyve(p: Vector2) -> int:
	var en := 0
	for i in _durum()["icerik"].size():
		var a: Vector2 = sepet.to_global(SEPET_ICI[i] + Vector2(0, -84))
		if a.distance_to(p) < sepet.to_global(SEPET_ICI[en] + Vector2(0, -84)).distance_to(p):
			en = i
	return en


func _birakildi(p: Vector2) -> void:
	var s := cekilen
	var sepetten := cekilen_sepetten
	var suruklendi := cekiliyor
	var sepet_dokunus := sepete_basildi and s == null
	cekilen = null
	cekilen_sepetten = false
	cekiliyor = false
	sepete_basildi = false
	if sepet_dokunus:
		if suruklendi:
			return
		if ana.oda == 3:
			_sepeti_kaldir()
		else:                                      # mutfakta dokunuş: yiyecek tepsisi gibi, Pıtır'a uçar
			var i := _yakin_meyve(p)
			var ad: String = _durum()["icerik"][i]
			var m := _meyve(ad)
			m.position = p
			add_child(m)
			_durum()["icerik"].remove_at(i)
			_yer_degisti()
			var tw := m.create_tween()
			tw.tween_property(m, "position", pitir.agiz_global(), 0.35)
			tw.tween_callback(func():
				m.queue_free()
				pitir.ye(ad))
		return
	var ad: String = s.get_meta("ad")
	if sepetten:
		var kullanildi := false
		if ana.oda == 1:
			kullanildi = ana.mutfak.birak(ad, p)
		elif pitir.govdede_mi(p):
			pitir.ye(ad)
			kullanildi = true
		if kullanildi:
			_durum()["icerik"].remove_at(s.get_meta("sira"))
			_yer_degisti()
			s.queue_free()
		else:
			var tw := s.create_tween()
			tw.tween_property(s, "position", sepet.position + Vector2(0, -100), 0.25)
			tw.tween_callback(s.queue_free)
		return
	if suruklendi and not _sepette_mi(p):
		if pitir.govdede_mi(p):
			yerde.erase(s)
			s.queue_free()
			pitir.ye(ad)
			return
		var x := clampf(p.x, BAHCE_X + 200.0, BAHCE_X + 880.0)
		s.create_tween().tween_property(s, "position", Vector2(x, clampf(p.y, 1440.0, 1580.0)), 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		yardim = YARDIM_SN
		return
	_sepete(s)


func _cekmeyi_birak() -> void:
	if cekilen and cekilen_sepetten:
		cekilen.queue_free()                       # kayıttan düşmemişti: hâlâ sepette
	cekilen = null
	cekilen_sepetten = false
	cekiliyor = false
	sepete_basildi = false
