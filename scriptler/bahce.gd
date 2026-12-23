extends Node2D
## Bahçe: üç saksı (tohum → su → filiz → tomurcuk → çiçek), saksı boyama, çimene serbest çiçek,
## kelebek ve rüzgâr gülü. Büyüme gerçek zamana değil çocuğun eylemine bağlıdır; hiçbir şey solmaz.
## Araç arayüzü: arac_tut / arac_dokun / arac_birak (ana.gd çağırır).

@export var pitir_yolu: NodePath
const ARACLAR := {
	"tohum": "res://gorseller/bahce/tohum.png", "sulama": "res://gorseller/bahce/sulama_kabi.png",
	"boya": "res://gorseller/ikonlar/boya.png",
}
const YERLER := [Vector2(130, 1240), Vector2(860, 1240), Vector2(1000, 1240)]   # saksının tabanı
const RENK_ADI := ["turuncu", "mavi", "sari", "yesil", "mor", "pembe"]     # RENKLER ile aynı sırada (kelimeler.gd)
const RENKLER := [Color("#f2a076"), Color("#8fc4f5"), Color("#ffe07a"), Color("#8fd9b6"), Color("#c9a4f0"), Color("#ff9fb2")]
const BITKI := ["", "ekili", "filiz_1", "filiz_2", "cicek"]
const CICEK := 4
const SU_SURESI := 1.1
const EN_COK_CICEK := 60
const SAKSI_OLCEK := 0.6
const GUL_YERI := Vector2(905, 880)
const CIM := Rect2(20, 890, 1040, 235)      # çiçek ekilebilen çimen (oda pikseli)
const TOP_YERLERI := [Vector2(170, 1600), Vector2(920, 1600)]
const EL_PX := Vector2(512, 730)            # Pıtır'ın topu tuttuğu yer (karakter pikseli)
const KAFA_PX := Vector2(512, 130)
const BEKLEME_SN := 6.0
const DAVET_SN := 9.0
const SAPKA_KONAK := [Vector2(330, 835), Vector2(640, 735), Vector2(800, 735)]   # salıncak, çit
const SAKIN_SN := 4.0       # macera ancak çocuk bu kadar süre bir şeye dokunmadıysa başlar

var pitir
var acik := false
var saksilar := []          # {"kok", "dolgu", "bitki", "asama", "renk", "su"}
var cicek_kok: Node2D
var gul: Sprite2D
var gul_hiz := 0.0
var oyun_topu: Sprite2D
var top_yeri := 0
var top_durum := "yerde"    # yerde, elde (çocukta), ucuyor, pitirde
var top_tw: Tween
var top_tur := 0
var top_oynandi := false    # bu oturumda top daveti yapıldı ya da çocuk oynadı
var sapka_sayac := -1.0     # rüzgârın şapkayı alması; iki ziyarette bir, ziyaret başına bir kez
var ziyaret_no := 0
var bekleme := -1.0         # Pıtır'ın tek seferlik topa bakışı için geri sayım
var kelebek: Sprite2D
var kelebek_sayac := 5.0
var kelebek_tw: Tween
var damla_sayac := 0.0
var ses_sayac := 0.0
var oto_saksi := -1
var oto_kalan := 0.0


func _ready() -> void:
	pitir = get_node(pitir_yolu)
	cicek_kok = Node2D.new()
	add_child(cicek_kok)
	var cubuk := Sprite2D.new()
	cubuk.texture = load("res://gorseller/bahce/ruzgar_cubuk.png")
	cubuk.scale = Vector2(0.9, 0.62)
	cubuk.position = GUL_YERI + Vector2(0, 100)
	add_child(cubuk)
	gul = Sprite2D.new()
	gul.texture = load("res://gorseller/bahce/ruzgar_gulu.png")
	gul.position = GUL_YERI
	gul.scale = Vector2.ONE * 0.85
	add_child(gul)
	oyun_topu = Sprite2D.new()
	oyun_topu.texture = load("res://gorseller/bahce/top.png")
	oyun_topu.scale = Vector2.ONE * 0.55
	oyun_topu.position = TOP_YERLERI[0]
	oyun_topu.z_index = 2
	add_child(oyun_topu)
	for i in 3:
		saksilar.append(_saksi_kur(i))
	_kayittan_yukle()
	OyunDurumu.sifirlandi.connect(_kayittan_yukle)
	pitir.duraklatildi.connect(_topu_yere)


func girildi() -> void:
	acik = true
	for ad in ["Civciv", "Bakim"]:
		if has_node(ad):
			get_node(ad).girildi()
	kelebek_sayac = randf_range(3.0, 6.0)
	bekleme = -1.0 if top_oynandi else DAVET_SN
	ziyaret_no += 1
	sapka_sayac = randf_range(14.0, 24.0) if ziyaret_no % 2 == 1 else -1.0


func cikildi() -> void:
	acik = false
	if has_node("Karahindiba"):
		get_node("Karahindiba").cikildi()
	oto_saksi = -1
	_topu_yere()


# --------------------------------------------------------------------- kurulum ve kayıt

func _saksi_kur(i: int) -> Dictionary:
	var kok := Node2D.new()
	kok.position = YERLER[i]
	kok.scale = Vector2.ONE * SAKSI_OLCEK
	kok.z_index = 0             # Pıtır önünden geçer
	add_child(kok)
	var dolgu := Sprite2D.new()
	dolgu.texture = load("res://gorseller/bahce/saksi_dolgu.png")
	dolgu.position = Vector2(0, -98)
	kok.add_child(dolgu)
	var cizgi := Sprite2D.new()
	cizgi.texture = load("res://gorseller/bahce/saksi_cizgi.png")
	cizgi.position = dolgu.position
	kok.add_child(cizgi)
	var bitki := Sprite2D.new()
	bitki.offset = Vector2(0, -63)      # orijin: toprağın ortası
	bitki.position = Vector2(0, -153)
	kok.add_child(bitki)
	return {"kok": kok, "dolgu": dolgu, "bitki": bitki, "asama": 0, "renk": 0, "su": 0.0}


func _kayittan_yukle() -> void:
	var k: Array = OyunDurumu.veri.get("saksilar", [])
	for i in 3:
		var d: Dictionary = k[i] if i < k.size() and typeof(k[i]) == TYPE_DICTIONARY else {}
		saksilar[i]["asama"] = clampi(int(d.get("asama", 0)), 0, CICEK)
		saksilar[i]["renk"] = posmod(int(d.get("renk", 0)), RENKLER.size())
		saksilar[i]["su"] = 0.0
		_saksi_ciz(i)
	for c in cicek_kok.get_children():
		c.queue_free()
	for c in OyunDurumu.veri.get("cicekler", []):
		_cimen_cicegi(Vector2(c["x"], clampf(c["y"], CIM.position.y, CIM.end.y)), int(c["renk"]), false)


func _kaydet() -> void:
	var k := []
	for s in saksilar:
		k.append({"asama": s["asama"], "renk": s["renk"]})
	OyunDurumu.veri["saksilar"] = k
	OyunDurumu.kaydet()


func _saksi_ciz(i: int) -> void:
	var s: Dictionary = saksilar[i]
	s["dolgu"].modulate = RENKLER[s["renk"]]
	s["bitki"].texture = load("res://gorseller/bahce/%s.png" % BITKI[s["asama"]]) if s["asama"] > 0 else null


func _saksi_zipla(i: int) -> void:
	var b: Sprite2D = saksilar[i]["bitki"]
	b.scale = Vector2(0.7, 0.4)
	b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _yakin_saksi(yerel: Vector2) -> int:
	var en := -1
	var uzaklik := 1e9
	for i in 3:
		var f: Vector2 = yerel - (YERLER[i] + Vector2(0, -110))
		if absf(f.x) < 105.0 and absf(f.y) < 260.0 and absf(f.x) < uzaklik:
			en = i
			uzaklik = absf(f.x)
	return en


# --------------------------------------------------------------------- araçlar

func arac_tut(ad: String, dunya: Vector2, delta: float, _mesafe: float) -> void:
	if ad != "sulama":
		return
	ses_sayac -= delta
	damla_sayac -= delta
	var agiz := to_local(dunya) + Vector2(68, -18)     # kabın ağzı
	if damla_sayac <= 0.0:
		damla_sayac = 0.06
		_damla(agiz + Vector2(randf_range(-14, 14), 0))
	if ses_sayac <= 0.0:
		ses_sayac = 0.9
		SesYoneticisi.efekt("sulama", 0.05, -3.0)
		pitir.etkinlik_pozu(pitir.kare("sulama", pitir.dinliyor_tex), 1.2)
	var i := _yakin_saksi(agiz)
	if i >= 0:
		_sula(i, delta)


func _sula(i: int, delta: float) -> void:
	var s: Dictionary = saksilar[i]
	if s["asama"] < 1 or s["asama"] >= CICEK:
		return
	s["su"] += delta
	if s["su"] < SU_SURESI:
		return
	s["su"] = 0.0
	s["asama"] += 1
	_saksi_ciz(i)
	_saksi_zipla(i)
	_kaydet()
	if s["asama"] == CICEK:
		OyunDurumu.uretim_ekle({"tur": "cicek", "renk": s["renk"]})
		OyunDurumu.kozmetik_ac("cicek_taci")
		Kelimeler.soyle("cicek", 0.8)
		ses_sayac = 1.5                # sevinci sulama pozu bölmesin
		pitir.sevin("cicek")
	else:
		SesYoneticisi.efekt("pop", 0.1)
		pitir.kirlen(1)                # su sıçrar: banyoya doğal bir neden


func arac_dokun(ad: String) -> void:
	match ad:
		"tohum":
			for i in 3:
				if saksilar[i]["asama"] == 0:
					_ek(i)
					return
			_cimene_ek(Vector2([randf_range(230, 330), randf_range(740, 830)].pick_random(), randf_range(960, 1120)))
		"sulama":
			for i in 3:
				if saksilar[i]["asama"] in [1, 2, 3]:
					oto_saksi = i
					oto_kalan = SU_SURESI + 0.15
					return
			pitir.ilgilen()
		"boya":
			_boya(randi() % 3)


func arac_birak(ad: String, dunya: Vector2) -> bool:
	var yerel := to_local(dunya)
	var i := _yakin_saksi(yerel)
	match ad:
		"tohum":
			if i >= 0 and saksilar[i]["asama"] == 0:
				_ek(i)
				return true
			if i < 0 and CIM.has_point(yerel):
				return _cimene_ek(yerel)
		"boya":
			if i >= 0:
				_boya(i)
				return true
	return false


func _ek(i: int) -> void:
	saksilar[i]["asama"] = 1
	saksilar[i]["su"] = 0.0
	_saksi_ciz(i)
	_saksi_zipla(i)
	SesYoneticisi.efekt("pop", 0.1)
	Kelimeler.soyle("tohum")
	pitir.ilgilen()
	_kaydet()


func _boya(i: int) -> void:
	saksilar[i]["renk"] = (saksilar[i]["renk"] + 1) % RENKLER.size()
	_saksi_ciz(i)
	var kok: Node2D = saksilar[i]["kok"]
	var tw := kok.create_tween()
	tw.tween_property(kok, "scale", Vector2(1.12, 0.9) * SAKSI_OLCEK, 0.08)
	tw.tween_property(kok, "scale", Vector2.ONE * SAKSI_OLCEK, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("pop", 0.15)
	Kelimeler.soyle(RENK_ADI[saksilar[i]["renk"]])
	pitir.ilgilen()
	_kaydet()


func _cimene_ek(yerel: Vector2) -> bool:
	var liste: Array = OyunDurumu.veri.get("cicekler", [])
	if liste.size() >= EN_COK_CICEK:
		pitir.ilgilen()
		return false
	var renk := randi() % RENKLER.size()
	liste.append({"x": yerel.x, "y": yerel.y, "renk": renk})
	OyunDurumu.veri["cicekler"] = liste
	OyunDurumu.kaydet()
	_cimen_cicegi(yerel, renk, true)
	SesYoneticisi.efekt("pop", 0.15)
	pitir.ilgilen()
	return true


func _cimen_cicegi(yer: Vector2, renk: int, canli: bool) -> void:
	var s := Sprite2D.new()
	s.texture = load("res://gorseller/efektler/cimen_sap.png")
	s.offset = Vector2(0, -60)
	var tac := Sprite2D.new()
	tac.texture = load("res://gorseller/efektler/cimen_tac.png")
	tac.modulate = RENKLER[posmod(renk, RENKLER.size())]
	tac.offset = s.offset
	s.add_child(tac)
	s.position = yer
	s.scale = Vector2.ONE * 0.6
	cicek_kok.add_child(s)
	if canli:
		s.scale = Vector2.ZERO
		s.create_tween().tween_property(s, "scale", Vector2.ONE * 0.6, 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _damla(yerel: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = load("res://gorseller/efektler/damla.png")
	s.scale = Vector2.ONE * 0.22
	s.position = yerel
	s.z_index = 4
	add_child(s)
	var tw := s.create_tween().set_parallel()
	tw.tween_property(s, "position:y", yerel.y + 170, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(s, "modulate:a", 0.0, 0.1).set_delay(0.26)
	tw.chain().tween_callback(s.queue_free)


# --------------------------------------------------------------------- canlı çevre

func _process(delta: float) -> void:
	if gul_hiz > 0.01:
		gul.rotation += gul_hiz * delta
		gul_hiz = lerpf(gul_hiz, 0.0, delta * 0.7)
	if not acik:
		return
	if oto_saksi >= 0:
		oto_kalan -= delta
		arac_tut("sulama", to_global(YERLER[oto_saksi] + Vector2(-60, -290)), delta, 0.0)
		if oto_kalan <= 0.0:
			oto_saksi = -1
	if top_durum == "pitirde" and top_tw and top_tw.get_total_elapsed_time() < 0.7:
		oyun_topu.position = _pitir_noktasi(EL_PX) + Vector2(0, pitir.govde.position.y)
	if sapka_sayac > 0.0:
		sapka_sayac = maxf(sapka_sayac - delta, 0.01)
		if sapka_sayac <= 0.01 and bekleme <= 0.0 and top_durum == "yerde" and pitir._simdi() - pitir.son_etkilesim > SAKIN_SN:
			_ruzgar_essin()
	if bekleme > 0.0:
		bekleme -= delta
		if bekleme <= 0.0:
			_topa_bak()
	if kelebek == null and pitir.durum != pitir.Durum.UYKU:
		kelebek_sayac -= delta
		if kelebek_sayac <= 0.0:
			_kelebek_gelsin()
	elif kelebek:
		kelebek.texture = load("res://gorseller/bahce/kelebek_%d.png" % (1 + int(Time.get_ticks_msec() / 130.0) % 2))


# --------------------------------------------------------------------- karşılıklı top
# Çocuk topa dokunur ya da fırlatır → Pıtır tutar, kafa atar ya da havaya atıp yakalar → geri atar → sıra çocukta.
# Düşürme, sayı ya da süre yoktur; cevap gelmezse Pıtır bir kez topa bakar ve bırakır.

func _top_uc(hedef: Vector2, sure: float, yukseklik: float, sonra: Callable) -> void:
	top_durum = "ucuyor"
	var bas := oyun_topu.position
	var y := yukseklik * (0.5 if pitir.az_hareket else 1.0)
	_top_dur()
	top_tw = create_tween().set_parallel()
	top_tw.tween_method(func(t: float): oyun_topu.position = bas.lerp(hedef, t) - Vector2(0, sin(t * PI) * y), 0.0, 1.0, sure)
	top_tw.tween_property(oyun_topu, "rotation", oyun_topu.rotation + (3.0 if hedef.x > bas.x else -3.0), sure)
	top_tw.chain().tween_callback(sonra)


func _top_dur() -> void:
	if top_tw and top_tw.is_valid():
		top_tw.kill()


func _pitir_noktasi(px: Vector2) -> Vector2:
	return to_local(pitir.to_global(pitir._px(px)))


func _cocuk_atti() -> void:
	top_oynandi = true
	bekleme = -1.0
	top_tur += 1
	OyunDurumu.etkinlik_say("top")
	Kelimeler.soyle("top")
	SesYoneticisi.efekt("boing", 0.15)
	pitir._tepki(pitir.dinliyor_tex, 1.2, pitir._zipla, "top_bekle")
	if pitir.eli_dolu or top_tur % 4 == 2:
		_top_uc(_pitir_noktasi(KAFA_PX), 0.55, 260.0, _kafa_at)
	else:
		_top_uc(_pitir_noktasi(EL_PX), 0.5, 200.0, _pitir_tuttu.bind(top_tur % 4 == 0))


func _kafa_at() -> void:
	if not acik:
		return
	pitir._tepki(pitir.kare("sasirma", pitir.dinliyor_tex), 0.9, pitir._zipla, "top_kafa")
	_topu_geri_at()


func _pitir_tuttu(havaya: bool) -> void:
	if not acik:
		return
	top_durum = "pitirde"
	SesYoneticisi.efekt("pop", 0.1)
	pitir._tepki(pitir.kare("alkis", pitir.konusuyor_tex), 2.6, pitir._zipla, "top_tut")
	top_tw = create_tween()
	top_tw.tween_interval(0.7)
	if havaya:
		top_tw.tween_callback(func():
			SesYoneticisi.efekt("boing", 0.2, -3.0)
			pitir._tepki(pitir.kare("sevinc", pitir.konusuyor_tex), 2.0, pitir._zipla, "top_havaya"))
		top_tw.tween_property(oyun_topu, "position", _pitir_noktasi(Vector2(512, -260)), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		top_tw.tween_property(oyun_topu, "position", _pitir_noktasi(EL_PX), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		top_tw.tween_callback(func():
			SesYoneticisi.efekt("kikirdama", 0.08, -2.0)
			pitir._tepki(pitir.kare("alkis", pitir.konusuyor_tex), 1.2, pitir._zipla, "top_tut"))
		top_tw.tween_interval(0.5)
	top_tw.tween_callback(func():
		pitir._tepki(pitir.konusuyor_tex, 0.8, pitir._zipla, "top_at")
		_topu_geri_at())


func _topu_geri_at() -> void:
	top_yeri = 1 - top_yeri
	var hedef: Vector2 = TOP_YERLERI[top_yeri] + Vector2(randf_range(-30, 30), randf_range(-25, 15))
	SesYoneticisi.efekt("boing", 0.15, -2.0)
	_top_uc(hedef, 0.6, 240.0, func():
		SesYoneticisi.efekt("boing", 0.2, -8.0)
		_top_uc(hedef, 0.35, 90.0, func():
			top_durum = "yerde"
			bekleme = BEKLEME_SN))


func _ruzgar_essin() -> void:
	if not pitir.sapka_ucur(to_global(SAPKA_KONAK.pick_random())):
		return
	sapka_sayac = -1.0
	gul_hiz = 16.0
	SesYoneticisi.efekt("ruzgar", 0.05)
	for i in (3 if pitir.az_hareket else 8):
		pitir.get_parent().bag._yaprak()


## Tek seferlik davet: Pıtır topa bakar, top yerinde hoplar. Tekrarlanmaz.
func _topa_bak() -> void:
	bekleme = -1.0
	top_oynandi = true
	if top_durum != "yerde" or pitir.durum != pitir.Durum.DINLIYOR:
		return
	pitir._tepki(pitir.kare("merak_yana", pitir.dinliyor_tex), 1.4, pitir._hmm, "topa_bak")
	_top_uc(oyun_topu.position, 0.45, 80.0, func(): top_durum = "yerde")


## Pıtır eşyanın yanına yürür ve uzanır.
func _yanina_git(x: float) -> void:
	var dunya_x := to_global(Vector2(x, 0)).x
	pitir.git(to_global(Vector2(clampf(x + (330.0 if x < 540.0 else -330.0), 380.0, 700.0), 0)).x, func(): pitir.uzan(dunya_x))


func _topu_yere() -> void:
	_top_dur()
	top_durum = "yerde"
	oyun_topu.position = TOP_YERLERI[top_yeri]
	bekleme = -1.0


func _input(event: InputEvent) -> void:
	if top_durum != "elde" or not (event is InputEventMouse):
		return
	var y := to_local(get_canvas_transform().affine_inverse() * event.position)
	if event is InputEventMouseMotion:
		get_viewport().set_input_as_handled()
		oyun_topu.position = y.clamp(Vector2(70, 400), Vector2(1010, 1640))
	elif event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		_cocuk_atti()


# --------------------------------------------------------------------- saksının odalara taşınması (esyalar.gd çağırır)

func saksiyi_bosalt(i: int) -> void:
	saksilar[i]["asama"] = 0
	saksilar[i]["su"] = 0.0
	_saksi_ciz(i)
	_kaydet()


## Verilen noktaya en yakın, içi boş saksının yeri; yoksa -1.
func bos_saksi_yeri(dunya: Vector2) -> int:
	var en := -1
	for i in 3:
		if saksilar[i]["asama"] == 0 and (en < 0 or to_global(YERLER[i]).distance_to(dunya) < to_global(YERLER[en]).distance_to(dunya)):
			en = i
	return en


func saksiyi_geri_koy(i: int, renk: int) -> void:
	saksilar[i]["asama"] = CICEK
	saksilar[i]["renk"] = renk
	_saksi_ciz(i)
	_saksi_zipla(i)
	_kaydet()


func _kelebek_gelsin() -> void:
	kelebek = Sprite2D.new()
	kelebek.texture = load("res://gorseller/bahce/kelebek_1.png")
	kelebek.scale = Vector2.ONE * 0.55
	kelebek.z_index = 5
	add_child(kelebek)
	var soldan := randf() < 0.5
	var bas_x := -80.0 if soldan else 1160.0
	var son_x := 1160.0 if soldan else -80.0
	var y := randf_range(620, 820)
	kelebek_tw = kelebek.create_tween()
	kelebek_tw.tween_method(func(t: float): kelebek.position = Vector2(lerpf(bas_x, son_x, t), y + sin(t * 14.0) * 70.0), 0.0, 1.0, 7.0)
	kelebek_tw.tween_callback(_kelebek_gitti)


func _kelebek_gitti() -> void:
	if kelebek:
		kelebek.queue_free()
	kelebek = null
	kelebek_sayac = randf_range(9.0, 16.0)


## Dokununca kaçmaz: Pıtır'ın başının çevresinde bir tur atıp gider.
func _kelebek_oyna() -> void:
	SesYoneticisi.efekt_ya("kelebek", "ruzgar", 0.2, -4.0)
	Kelimeler.soyle("kelebek")
	pitir.ilgilen()
	if kelebek_tw and kelebek_tw.is_valid():
		kelebek_tw.kill()
	var merkez: Vector2 = to_local(pitir.to_global(pitir._px(Vector2(512, 230))))
	kelebek_tw = kelebek.create_tween()
	kelebek_tw.tween_property(kelebek, "position", merkez + Vector2(300, 0), 0.7).set_trans(Tween.TRANS_SINE)
	kelebek_tw.tween_method(func(a: float): kelebek.position = merkez + Vector2(cos(a) * 300.0, sin(a) * 130.0), 0.0, TAU * 2.0, 3.4)
	kelebek_tw.tween_property(kelebek, "position", Vector2(1180, 300), 1.6).set_trans(Tween.TRANS_SINE)
	kelebek_tw.tween_callback(_kelebek_gitti)


## Telefon sallandı (egim.gd): rüzgâr gülü döner.
func sallandi() -> void:
	gul_hiz = 18.0
	SesYoneticisi.efekt("ruzgar", 0.1)
	Kelimeler.soyle("ruzgar", 0.7)


func _unhandled_input(event: InputEvent) -> void:
	if not acik or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var y := to_local(get_canvas_transform().affine_inverse() * event.position)
	if kelebek and kelebek.position.distance_to(y) < 100.0:
		get_viewport().set_input_as_handled()
		_kelebek_oyna()
	elif top_durum == "yerde" and y.distance_to(oyun_topu.position) < 100.0:
		get_viewport().set_input_as_handled()
		_top_dur()
		top_durum = "elde"
		pitir.etkilesim()
	elif y.distance_to(GUL_YERI) < 120.0:
		get_viewport().set_input_as_handled()
		gul_hiz = 14.0
		SesYoneticisi.efekt("ruzgar", 0.1)
		Kelimeler.soyle("ruzgar", 0.7)
		_yanina_git(GUL_YERI.x)
	else:
		var i := _yakin_saksi(y)
		if i >= 0 and saksilar[i]["asama"] > 0:
			get_viewport().set_input_as_handled()
			_saksi_zipla(i)            # çiçek açmış saksıya dokunuşu esyalar.gd alır
			Kelimeler.soyle("saksi")
			_yanina_git(YERLER[i].x)
