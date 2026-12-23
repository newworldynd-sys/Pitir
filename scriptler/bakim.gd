extends Node2D
## Hayvan bakımı: bahçede civciv çıktıktan sonra iki kap durur, biri yem biri su içindir.
## - Boş kaba dokununca dolar; tavuk ve civcivler koşup yer ya da içer. Kaplar her yeni gün boşalır.
## - Girişte yem kabı boşsa civcivler öter ve "aç" denir; yedikten sonra "tok".
## - İkisi de doldurulan günün ertesinde yuvanın yanında bir tüy bekler. Dokununca çite takılır, tüyler sayılır.
## Bakmamak bir şey kaybettirmez: hayvanlar üzülmez, küçülmez, gitmez. Süre, seri, "kaçırdın" yoktur.

const KAPLAR := {"yem": Vector2(690, 930), "su": Vector2(825, 930)}     # oda pikseli: kabın dibi
const KAP_BOY := 135.0
const TUY_YERI := Vector2(110, 925)
const TUY_BOY := 110.0
const CIT := Vector2(500, 772)             # toplanan tüylerin dizildiği yer (çitin üstü)
const CIT_ARA := 38.0
const EN_COK_TUY := 10
const DOKU := "res://gorseller/civciv/%s.png"

var ana
var pitir
var civciv                       # civciv.gd düğümü (aynı bahçede)
var kaplar := {}                 # "yem"/"su" -> Sprite2D
var tuy: Sprite2D
var cit_tuyleri: Array[Sprite2D] = []
var dolu := {"yem": false, "su": false}
var tuy_bekliyor := false
var tuy_sayisi := 0
var mesgul := false
var ac_dendi := false


func _ready() -> void:
	for ad in KAPLAR:
		var s := _sprite(KAPLAR[ad], KAP_BOY)
		kaplar[ad] = s
	tuy = _sprite(TUY_YERI, TUY_BOY)
	tuy.texture = _doku("tuy")
	var tw := tuy.create_tween().set_loops()
	tw.tween_property(tuy, "rotation", 0.14, 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(tuy, "rotation", -0.14, 0.9).set_trans(Tween.TRANS_SINE)
	gunu_isle()
	OyunDurumu.sifirlandi.connect(func(): gunu_isle())


func _sprite(yer: Vector2, boy: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.position = yer
	s.offset = Vector2(0, -256)
	s.scale = Vector2.ONE * (boy / 512.0)
	s.set_meta("olcek", boy / 512.0)
	add_child(s)
	return s


func _doku(ad: String) -> Texture2D:
	return load(DOKU % ad) if ResourceLoader.exists(DOKU % ad) else null


func hazir_mi() -> bool:
	return civciv != null and civciv.asama >= 3 and _doku("kap_bos") != null


func _kayit() -> Dictionary:
	return OyunDurumu.veri.get("bakim", {})


## Yeni günde kaplar boşalır; dün ikisi de doldurulduysa bugün bir tüy bekler.
func gunu_isle(bugun: String = "") -> void:
	if bugun == "":
		bugun = Time.get_date_string_from_system()
	var k := _kayit()
	var onceki := str(k.get("gun", ""))
	if onceki != bugun:
		if onceki != "" and str(k.get("yem_gun", "")) == onceki and str(k.get("su_gun", "")) == onceki:
			k["tuy_bekliyor"] = true
		k["gun"] = bugun
		OyunDurumu.veri["bakim"] = k
		OyunDurumu.kaydet()
	dolu["yem"] = str(k.get("yem_gun", "")) == bugun
	dolu["su"] = str(k.get("su_gun", "")) == bugun
	tuy_bekliyor = bool(k.get("tuy_bekliyor", false))
	tuy_sayisi = int(k.get("tuy", 0))
	_ciz()


func _ciz() -> void:
	var gor := hazir_mi()
	for ad in kaplar:
		kaplar[ad].visible = gor
		kaplar[ad].texture = _doku(("kap_" + ad) if dolu[ad] else "kap_bos")
	tuy.visible = gor and tuy_bekliyor and tuy.texture != null
	var adet := mini(tuy_sayisi, EN_COK_TUY) if gor else 0
	while cit_tuyleri.size() > adet:
		cit_tuyleri.pop_back().queue_free()
	while cit_tuyleri.size() < adet:
		var s := _sprite(CIT + Vector2(CIT_ARA * cit_tuyleri.size(), 0), 62.0)
		s.texture = _doku("tuy")
		s.rotation = 0.2 if cit_tuyleri.size() % 2 == 0 else -0.15
		cit_tuyleri.append(s)


func girildi() -> void:
	gunu_isle()
	ac_dendi = false
	if not hazir_mi() or dolu["yem"]:
		return
	await get_tree().create_timer(2.4).timeout
	if not is_inside_tree() or ana == null or ana.odalar[ana.oda] != get_parent() or dolu["yem"] or ac_dendi:
		return
	ac_dendi = true                                  # girişte bir kez: civcivler öter, "aç"
	for s in civciv.yavrular:
		civciv._hopla(s)
	SesYoneticisi.efekt_ya("vik", "pop", 0.25, -6.0)
	Kelimeler.soyle("ac", 0.3)


func _unhandled_input(event: InputEvent) -> void:
	if ana == null or ana.gecis or ana.odalar[ana.oda] != get_parent() or not hazir_mi():
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p: Vector2 = get_parent().to_local(get_canvas_transform().affine_inverse() * event.position)
	if tuy.visible and p.distance_to(TUY_YERI + Vector2(0, -TUY_BOY * 0.45)) < TUY_BOY * 0.7:
		get_viewport().set_input_as_handled()
		tuyu_al()
		return
	for ad in KAPLAR:
		if p.distance_to(KAPLAR[ad] + Vector2(0, -KAP_BOY * 0.4)) < KAP_BOY * 0.62:
			get_viewport().set_input_as_handled()
			kaba_dokun(ad)
			return


## Boş kap dolar ve hayvanlar gelir; dolu kap yalnız sallanır.
func kaba_dokun(ad: String) -> void:
	var s: Sprite2D = kaplar[ad]
	var o: float = s.get_meta("olcek")
	var tw := s.create_tween()
	tw.tween_property(s, "scale", Vector2(o * 1.15, o * 0.88), 0.09)
	tw.tween_property(s, "scale", Vector2.ONE * o, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if dolu[ad]:
		SesYoneticisi.efekt("pop", 0.15, -6.0)
		Kelimeler.soyle("tok" if ad == "yem" else "su", 0.15)
		return
	if mesgul:
		return
	dolu[ad] = true
	var k := _kayit()
	k[ad + "_gun"] = Time.get_date_string_from_system()
	k["gun"] = k[ad + "_gun"]
	OyunDurumu.veri["bakim"] = k
	OyunDurumu.etkinlik_say("bakim")
	OyunDurumu.kaydet()
	_ciz()
	SesYoneticisi.efekt_ya("su" if ad == "su" else "citir", "pop", 0.1, -4.0)
	_hayvanlar_gelsin(ad)


## Tavuk ve civcivler kabın çevresine koşar, birkaç kez eğilir, yerlerine döner.
func _hayvanlar_gelsin(ad: String) -> void:
	mesgul = true
	var hepsi: Array = [civciv.govde] + Array(civciv.yavrular)
	var yerler := []
	for i in hepsi.size():
		var s: Sprite2D = hepsi[i]
		yerler.append(s.position)
		var hedef: Vector2 = KAPLAR[ad] + Vector2(-95.0 - 58.0 * i, 34.0 + 10.0 * (i % 2))
		var tw := s.create_tween()
		tw.tween_interval(0.12 * i)
		tw.tween_property(s, "position", hedef, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		for n in 3:                                  # gagalama
			tw.tween_property(s, "rotation", 0.3, 0.14)
			tw.tween_property(s, "rotation", 0.0, 0.14)
	await get_tree().create_timer(1.9 + 0.12 * hepsi.size()).timeout
	if not is_inside_tree():
		return
	SesYoneticisi.efekt_ya("vik", "pop", 0.2, -5.0)
	Kelimeler.soyle("tok" if ad == "yem" else "su", 0.1)
	for i in hepsi.size():
		if is_instance_valid(hepsi[i]):
			hepsi[i].create_tween().tween_property(hepsi[i], "position", yerler[i], 0.6).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(0.7).timeout
	mesgul = false
	if dolu["yem"] and dolu["su"] and is_inside_tree():      # bugünün bakımı tamam
		SesYoneticisi.efekt("yildiz", 0.0, -5.0)
		if pitir and pitir.durum != pitir.Durum.UYKU:
			pitir.sevin("bakim")


## Dünkü bakımın hediyesi: tüy çite uçar, tüyler sayılır.
func tuyu_al() -> void:
	if not tuy_bekliyor:
		return
	tuy_bekliyor = false
	tuy_sayisi += 1
	var k := _kayit()
	k["tuy_bekliyor"] = false
	k["tuy"] = tuy_sayisi
	OyunDurumu.veri["bakim"] = k
	OyunDurumu.etkinlik_say("tuy")
	OyunDurumu.kaydet()
	SesYoneticisi.efekt("yildiz", 0.0, -4.0)
	if tuy_sayisi == 1:
		Kelimeler.soyle("tuy", 0.1)
	else:
		Kelimeler.say(tuy_sayisi)
	var hedef: Vector2 = CIT + Vector2(CIT_ARA * mini(tuy_sayisi - 1, EN_COK_TUY - 1), 0)
	var ucan := _sprite(TUY_YERI, TUY_BOY)
	ucan.texture = tuy.texture
	tuy.visible = false
	var tw := ucan.create_tween()
	tw.tween_property(ucan, "position", hedef, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(ucan, "scale", Vector2.ONE * (62.0 / 512.0), 0.7)
	tw.tween_callback(func():
		ucan.queue_free()
		_ciz())
