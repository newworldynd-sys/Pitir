extends CanvasLayer
## Dükkân: çocuk oyunlarda kazandığı yıldızlarla eşya alır. Gerçek para ve reklam yoktur;
## yıldız yalnız oynayarak kazanılır (OyunDurumu.YILDIZ_KAZANCI) ve yalnız burada harcanır.
## Yazı yoktur: her eşyanın altında bir yıldız ve fiyatın rakamı durur. Yıldızı yetmeyen eşya soluktur;
## dokununca kart sallanır ve Pıtır fiyatı söyler. Alınan eşyada rakamın yerinde yeşil tik durur.
## İki raf: giysiler (alınınca gardroba girer ve Pıtır hemen giyer) ve oda süsleri (yatak odasında kalır, sus.gd).
## Resmi henüz üretilmemiş eşya rafta görünmez.

signal acildi
signal kapandi
signal alindi(raf: String, ad: String)

const SAHNE := Vector2(1080, 1920)
const CIZGI := Color(0.31, 0.11, 0.02)
const YAZI_TIPI := "res://yazitipi/harf.ttf"
const ZEMIN := Color(1.0, 0.95, 0.84)
const KART := Vector2(300, 370)
const SUTUN := 3
const RAF_Y := 540.0                    # ilk rafın üstü
const RAF_ARA := 420.0
## [ad, fiyat]. Giysi resimleri gorseller/kozmetik/, süsler gorseller/sus/ altında.
const RAFLAR := {
	"giysi": [["parti_kulahi", 5], ["gozluk_gunes", 6], ["gozluk_kalp", 7], ["korsan_sapkasi", 8],
		["madalya", 9], ["sihirbaz_sapkasi", 10]],
	"sus": [["ayi", 6], ["flama", 8], ["isik_zinciri", 9], ["mobil", 10]],
}
const KLASOR := {"giysi": "kozmetik", "sus": "sus"}
const RAF_IKONU := {"giysi": "kozmetik/kasket", "sus": "ikonlar/oda_yatak"}

var dugme: TextureButton
var rozet: Label                        # düğmenin üstündeki yıldız sayısı
var perde: ColorRect
var kumbara: Control
var sayi: Label
var kutu: Control
var raf := "giysi"
var sekmeler := {}
var kartlar: Array[Button] = []
var mesgul := false
var satici: TextureRect                 # tezgâhın arkasındaki Pıtır


func _ready() -> void:
	layer = 15
	dugme = TextureButton.new()
	var ikon := "res://gorseller/ikonlar/dukkan.png"
	dugme.texture_normal = load(ikon if ResourceLoader.exists(ikon) else "res://gorseller/efektler/yildiz.png")
	dugme.ignore_texture_size = true
	dugme.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	dugme.position = Vector2(160, 26)
	dugme.size = Vector2(110, 110)
	dugme.pivot_offset = Vector2(55, 55)
	dugme.pressed.connect(ac)
	add_child(dugme)
	var rp := Panel.new()                        # rozet: küçük sarı yuvarlak içinde sayı
	rp.size = Vector2(62, 62)
	rp.position = Vector2(66, 62)
	rp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rp.add_theme_stylebox_override("panel", _stil(Color(1.0, 0.86, 0.25), 31, 4))
	dugme.add_child(rp)
	rozet = _etiket("", 36)
	rozet.size = rp.size
	rp.add_child(rozet)

	perde = ColorRect.new()
	perde.color = ZEMIN
	perde.size = SAHNE
	perde.mouse_filter = Control.MOUSE_FILTER_STOP
	perde.visible = false
	add_child(perde)
	for i in 2:                                  # raf tahtaları
		var t := Panel.new()
		t.position = Vector2(30, RAF_Y + KART.y - 10.0 + i * RAF_ARA)
		t.size = Vector2(1020, 36)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.add_theme_stylebox_override("panel", _stil(Color(0.8, 0.56, 0.34), 14, 5))
		perde.add_child(t)
	var tente := "res://gorseller/dukkan/tente.png"
	if ResourceLoader.exists(tente):
		var tr := TextureRect.new()
		tr.texture = load(tente)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.position = Vector2(0, -20)
		tr.size = Vector2(1080, 360)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		perde.add_child(tr)

	satici = _resim("karakter/gosterme", 600.0)   # Pıtır satıcı: tezgâhın arkasında durur
	satici.position = Vector2(240, 1330)
	perde.add_child(satici)
	var tezgah := Panel.new()
	tezgah.position = Vector2(-40, 1760)
	tezgah.size = Vector2(1160, 1100)
	tezgah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tezgah.add_theme_stylebox_override("panel", _stil(Color(0.8, 0.56, 0.34), 30, 7))
	perde.add_child(tezgah)
	var ortu := Panel.new()                      # tezgâh örtüsü
	ortu.position = Vector2(-40, 1740)
	ortu.size = Vector2(1160, 46)
	ortu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ortu.add_theme_stylebox_override("panel", _stil(Color(0.96, 0.33, 0.36), 20, 6))
	perde.add_child(ortu)

	kumbara = Panel.new()                        # yıldız kumbarası: yıldız ve sayı
	kumbara.size = Vector2(330, 150)
	kumbara.position = Vector2(375, 330)
	kumbara.pivot_offset = kumbara.size / 2.0
	kumbara.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kumbara.add_theme_stylebox_override("panel", _stil(Color(1, 0.99, 0.95), 75, 7))
	perde.add_child(kumbara)
	var y := _resim("efektler/yildiz", 120.0)
	y.position = Vector2(22, 15)
	kumbara.add_child(y)
	sayi = _etiket("0", 100)
	sayi.position = Vector2(140, 0)
	sayi.size = Vector2(170, 150)
	kumbara.add_child(sayi)

	var x := 0
	for ad in RAFLAR:                            # raf sekmeleri
		var b := Button.new()
		b.size = Vector2(150, 150)
		b.position = Vector2(60 + x * 810, 330)
		b.pivot_offset = b.size / 2.0
		var r := _resim(RAF_IKONU[ad], 110.0)
		r.position = Vector2(20, 20)
		b.add_child(r)
		b.pressed.connect(raf_sec.bind(ad))
		perde.add_child(b)
		sekmeler[ad] = b
		x += 1
	kutu = Control.new()
	kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	perde.add_child(kutu)

	var kapat_dugme := TextureButton.new()
	kapat_dugme.texture_normal = load("res://gorseller/ikonlar/kapat.png")
	kapat_dugme.ignore_texture_size = true
	kapat_dugme.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	kapat_dugme.position = Vector2(24, 24)
	kapat_dugme.size = Vector2(130, 130)
	kapat_dugme.pressed.connect(kapat)
	perde.add_child(kapat_dugme)
	OyunDurumu.yildiz_degisti.connect(_yildiz_degisti)
	OyunDurumu.sifirlandi.connect(func(): _yildiz_degisti(OyunDurumu.yildiz()))
	_yildiz_degisti(OyunDurumu.yildiz())


func acik_mi() -> bool:
	return perde.visible


func ac() -> void:
	if perde.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	Kelimeler.sus()
	mesgul = false
	_poz("gosterme")
	perde.visible = true
	dugme.visible = false
	raf_sec(raf)
	acildi.emit()


func kapat() -> void:
	if not perde.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	Kelimeler.sus()
	perde.visible = false
	dugme.visible = true
	kapandi.emit()


## Rafta gösterilecek eşyalar: resmi hazır olanlar.
func hazir(ad_raf: String) -> Array:
	return RAFLAR[ad_raf].filter(func(e): return ResourceLoader.exists(_yol(ad_raf, e[0])))


func _yol(ad_raf: String, ad: String) -> String:
	return "res://gorseller/%s/%s.png" % [KLASOR[ad_raf], ad]


func alinmis(ad_raf: String, ad: String) -> bool:
	return ad in OyunDurumu.veri.get("kozmetik_acik" if ad_raf == "giysi" else "susler", [])


func raf_sec(ad: String) -> void:
	raf = ad
	for s in sekmeler:
		var st := _stil(Color(0.78, 0.94, 0.76) if s == raf else Color(1, 0.99, 0.95), 75, 9 if s == raf else 6)
		for d in ["normal", "hover", "pressed", "focus"]:
			sekmeler[s].add_theme_stylebox_override(d, st)
	for c in kutu.get_children():
		c.queue_free()
	kartlar.clear()
	var liste := hazir(raf)
	var ara := (SAHNE.x - SUTUN * KART.x) / (SUTUN + 1)
	for i in liste.size():
		var k := _kart(liste[i][0], liste[i][1])
		k.position = Vector2(ara + (i % SUTUN) * (KART.x + ara), RAF_Y + (i / SUTUN) * RAF_ARA)
		k.scale = Vector2.ZERO
		var tw := k.create_tween()
		tw.tween_interval(0.04 * i)
		tw.tween_property(k, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _kart(ad: String, fiyat: int) -> Button:
	var k := Button.new()
	k.size = KART
	k.pivot_offset = KART / 2.0
	var st := _stil(Color(1, 0.99, 0.95), 40, 6)
	for d in ["normal", "hover", "pressed", "focus", "disabled"]:
		k.add_theme_stylebox_override(d, st)
	var r := _resim("%s/%s" % [KLASOR[raf], ad], 230.0)
	r.position = Vector2((KART.x - 230.0) / 2.0, 14)
	k.add_child(r)
	var alt := Control.new()                     # fiyat ya da tik
	alt.name = "Alt"
	alt.position = Vector2(0, 250)
	alt.size = Vector2(KART.x, 110)
	alt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.add_child(alt)
	k.set_meta("ad", ad)
	k.set_meta("fiyat", fiyat)
	k.pressed.connect(_dokunuldu.bind(k))
	kutu.add_child(k)
	kartlar.append(k)
	_kart_guncelle(k)
	return k


func _kart_guncelle(k: Button) -> void:
	var alt: Control = k.get_node("Alt")
	for c in alt.get_children():
		c.queue_free()
	var fiyat: int = k.get_meta("fiyat")
	if alinmis(raf, k.get_meta("ad")):
		alt.add_child(_tik(Vector2(KART.x / 2.0, 52)))
		k.modulate = Color.WHITE
		return
	var y := _resim("efektler/yildiz", 84.0)
	y.position = Vector2(62, 10)
	alt.add_child(y)
	var e := _etiket(str(fiyat), 84)
	e.position = Vector2(150, 0)
	e.size = Vector2(110, 104)
	alt.add_child(e)
	k.modulate = Color.WHITE if OyunDurumu.yildiz() >= fiyat else Color(1, 1, 1, 0.5)


func _dokunuldu(k: Button) -> void:
	if mesgul:
		return
	var ad: String = k.get_meta("ad")
	var fiyat: int = k.get_meta("fiyat")
	if alinmis(raf, ad):
		SesYoneticisi.efekt("pop", 0.1, -6.0)
		return
	Kelimeler.hemen(Kelimeler.SAYILAR[clampi(fiyat, 1, 10) - 1])      # fiyat sayılır
	if OyunDurumu.yildiz() < fiyat:               # yetmiyor: kart sallanır, kumbara kendini gösterir
		SesYoneticisi.efekt("boing", 0.1, -6.0)
		_poz("yan_bak")
		var x := k.position.x
		var tw := k.create_tween()
		for i in 3:
			tw.tween_property(k, "position:x", x + 14.0, 0.05)
			tw.tween_property(k, "position:x", x - 14.0, 0.05)
		tw.tween_property(k, "position:x", x, 0.05)
		var tk := kumbara.create_tween()
		tk.tween_property(kumbara, "scale", Vector2(1.15, 1.15), 0.15)
		tk.tween_property(kumbara, "scale", Vector2.ONE, 0.2)
		return
	mesgul = true
	for i in mini(fiyat, 10):                     # yıldızlar kumbaradan karta uçar
		var u := _resim("efektler/yildiz", 70.0)
		u.position = kumbara.position + Vector2(50, 40)
		u.z_index = 5
		perde.add_child(u)
		var tu := u.create_tween()
		tu.tween_interval(0.05 * i)
		tu.tween_property(u, "position", k.position + KART / 2.0 - Vector2(35, 35), 0.35).set_trans(Tween.TRANS_SINE)
		tu.tween_callback(u.queue_free)
	SesYoneticisi.efekt("yildiz", 0.0, -4.0)
	OyunDurumu.yildiz_harca(fiyat)
	await get_tree().create_timer(0.4 + 0.05 * mini(fiyat, 10)).timeout
	SesYoneticisi.efekt("ding", 0.05)
	if raf == "giysi":
		OyunDurumu.kozmetik_ac(ad)                # gardrobun hediye animasyonu da oynar
	else:
		OyunDurumu.sus_al(ad)
		get_tree().call_group("canlilik", "konfeti")
	alindi.emit(raf, ad)
	_poz("sevinc")
	var tb := k.create_tween()
	tb.tween_property(k, "scale", Vector2(1.15, 1.15), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tb.tween_property(k, "scale", Vector2.ONE, 0.2)
	for d in kartlar:
		_kart_guncelle(d)
	mesgul = false


func _yildiz_degisti(n: int) -> void:
	rozet.text = str(mini(n, 99))
	sayi.text = str(n)
	if dugme.visible:
		var tw := dugme.create_tween()
		tw.tween_property(dugme, "scale", Vector2(1.25, 1.25), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(dugme, "scale", Vector2.ONE, 0.25)
	if perde.visible and not mesgul:
		for d in kartlar:
			_kart_guncelle(d)


func _poz(ad: String) -> void:
	var yol := "res://gorseller/karakter/%s.png" % ad
	if ResourceLoader.exists(yol):
		satici.texture = load(yol)


func _tik(orta: Vector2) -> Node2D:
	var kap := Node2D.new()
	kap.position = orta
	kap.scale = Vector2(0.6, 0.6)
	for kr in [[44.0, CIZGI], [28.0, Color(0.36, 0.76, 0.36)]]:
		var l := Line2D.new()
		l.points = PackedVector2Array([Vector2(-70, 5), Vector2(-22, 55), Vector2(72, -55)])
		l.width = kr[0]
		l.default_color = kr[1]
		l.joint_mode = Line2D.LINE_JOINT_ROUND
		l.begin_cap_mode = Line2D.LINE_CAP_ROUND
		l.end_cap_mode = Line2D.LINE_CAP_ROUND
		kap.add_child(l)
	return kap


func _etiket(metin: String, boyut: int) -> Label:
	var y := Label.new()
	y.text = metin
	y.add_theme_font_size_override("font_size", boyut)
	if ResourceLoader.exists(YAZI_TIPI):
		var f := FontVariation.new()
		f.base_font = load(YAZI_TIPI)
		f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 700}
		y.add_theme_font_override("font", f)
	y.add_theme_color_override("font_color", CIZGI)
	y.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	y.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	y.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return y


func _resim(ad: String, boyut: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = load("res://gorseller/%s.png" % ad)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.size = Vector2(boyut, boyut)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _stil(renk: Color, kose: int, kenar: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = renk
	st.border_color = CIZGI
	st.set_border_width_all(kenar)
	st.set_corner_radius_all(kose)
	st.shadow_color = Color(0, 0, 0, 0.14)
	st.shadow_size = 6
	return st
