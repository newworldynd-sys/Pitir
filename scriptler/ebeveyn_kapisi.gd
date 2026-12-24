extends CanvasLayer
## Ebeveyn kapısı ve ayarlar paneli (arayüz kodla kurulur).
##  1. Sağ üstteki dişliye 3 sn basılı tut (halka dolar; erken bırakınca iptal).
##  2. Yazıyla verilen çarpımın sonucunu gir (ör. "YEDİ x SEKİZ"). Hem okuma hem çarpım tablosu ister;
##     okumayı yeni öğrenen 5-7 yaş da geçemesin diye. Üç yanlışta kapı kapanır ve 30 sn açılmaz.
##  3. Ayarlar: müzik, efekt, mikrofon, az hareket, oturum süresi sınırı, ilerlemeyi sıfırla.
## Panel açıkken Pıtır dinlemez (yetişkin konuşması taklit edilmez).

signal acildi
signal kapandi

const BASILI_SURE := 3.0
const EN_COK_YANLIS := 3
const BEKLETME := 30.0
const SAYILAR := ["SIFIR", "BİR", "İKİ", "ÜÇ", "DÖRT", "BEŞ", "ALTI", "YEDİ", "SEKİZ", "DOKUZ"]
const DILLER := ["iki", "en", "tr", ""]
const DIL_ADLARI := ["Türkçe + İngilizce", "İngilizce", "Türkçe", "Kapalı"]
const SURELER := [0, 15, 30, 60]
const YAZI := 46
const KONTUR := Color(0.31, 0.11, 0.02)

var disli: TextureButton
var halka: Control
var basili_sure := -1.0
var perde: ColorRect
var kapi_panel: PanelContainer
var ayar_panel: PanelContainer
var gun_panel: PanelContainer           # kapıdan geçince ilk görünen "Bugün" kartı
var gun_kutu: VBoxContainer
var soru_etiket: Label
var giris_etiket: Label
var hedef := ""
var giris := ""
var yanlis := 0
var sure_etiket: Label
var bugun_dk := func() -> int: return 0      # ana.gd verir
var bekletme := 0.0
var sifirla_onay := false
var sifirla_dugme: Button


func _ready() -> void:
	layer = 20
	_disli_kur()
	_perde_kur()
	_kapi_kur()
	_ayar_kur()
	_gun_kur()
	_hepsini_kapat()


# ---------------------------------------------------------------------
# Dişli ve basılı tutma
# ---------------------------------------------------------------------

func _disli_kur() -> void:
	disli = TextureButton.new()
	disli.texture_normal = load("res://gorseller/ikonlar/disli.png")
	disli.ignore_texture_size = true
	disli.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	disli.position = Vector2(966, 34)
	disli.size = Vector2(84, 84)
	disli.modulate = Color(1, 1, 1, 0.75)
	disli.button_down.connect(_disli_basildi)
	disli.button_up.connect(_disli_birakildi)
	add_child(disli)
	halka = Control.new()
	halka.position = disli.position - Vector2(12, 12)
	halka.size = disli.size + Vector2(24, 24)
	halka.mouse_filter = Control.MOUSE_FILTER_IGNORE
	halka.draw.connect(_halka_ciz)
	add_child(halka)


func _disli_basildi() -> void:
	basili_sure = 0.0 if bekletme <= 0.0 else -1.0


func _disli_birakildi() -> void:
	basili_sure = -1.0
	halka.queue_redraw()


func _halka_ciz() -> void:
	if basili_sure <= 0.0:
		return
	var oran := clampf(basili_sure / BASILI_SURE, 0.0, 1.0)
	var m := halka.size / 2
	halka.draw_arc(m, m.x - 4, -PI / 2, -PI / 2 + TAU * oran, 48, Color(0.95, 0.55, 0.3), 8.0, true)


func _process(delta: float) -> void:
	bekletme = maxf(0.0, bekletme - delta)
	disli.modulate.a = 0.75 if bekletme <= 0.0 else 0.3
	if basili_sure >= 0.0:
		basili_sure += delta
		halka.queue_redraw()
		if basili_sure >= BASILI_SURE:
			basili_sure = -1.0
			halka.queue_redraw()
			_kapiyi_ac()


# ---------------------------------------------------------------------
# Paneller
# ---------------------------------------------------------------------

func _perde_kur() -> void:
	perde = ColorRect.new()
	perde.color = Color(0, 0, 0, 0.55)
	perde.position = Vector2.ZERO
	perde.size = Vector2(1080, 1920)
	perde.mouse_filter = Control.MOUSE_FILTER_STOP   # panel açıkken oyuna dokunulmaz
	add_child(perde)


func _panel(genislik: float) -> PanelContainer:
	var p := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(1, 0.97, 0.9)
	st.border_color = KONTUR
	st.set_border_width_all(6)
	st.set_corner_radius_all(36)
	st.set_content_margin_all(40)
	p.add_theme_stylebox_override("panel", st)
	p.custom_minimum_size = Vector2(genislik, 0)
	p.position = Vector2((1080 - genislik) / 2, 360)
	add_child(p)
	return p


func _etiket(metin: String, boyut: int = YAZI) -> Label:
	var l := Label.new()
	l.text = metin
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", boyut)
	l.add_theme_color_override("font_color", KONTUR)
	return l


func _dugme(metin: String, boyut: int = YAZI) -> Button:
	var b := Button.new()
	b.text = metin
	b.add_theme_font_size_override("font_size", boyut)
	b.custom_minimum_size = Vector2(0, 96)
	return b


func _kapi_kur() -> void:
	kapi_panel = _panel(820)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 24)
	kapi_panel.add_child(v)
	v.add_child(_etiket("Ebeveyn bölümü", 56))
	v.add_child(_etiket("Çarpımın sonucunu girin:", 40))
	soru_etiket = _etiket("", 52)
	v.add_child(soru_etiket)
	giris_etiket = _etiket("", 64)
	v.add_child(giris_etiket)
	var izgara := GridContainer.new()
	izgara.columns = 3
	izgara.add_theme_constant_override("h_separation", 18)
	izgara.add_theme_constant_override("v_separation", 18)
	v.add_child(izgara)
	for t in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Sil", "0", "Kapat"]:
		var b := _dugme(t, 52)
		b.custom_minimum_size = Vector2(230, 110)
		b.pressed.connect(_tus.bind(t))
		izgara.add_child(b)


func _ayar_kur() -> void:
	ayar_panel = _panel(880)
	ayar_panel.position.y = 130
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 22)
	ayar_panel.add_child(v)
	v.add_child(_etiket("Ayarlar", 56))
	v.add_child(_onay("Müzik", "muzik"))
	v.add_child(_onay("Efekt sesleri", "efekt"))
	v.add_child(_onay("Mikrofon (ses taklidi)", "mikrofon"))
	v.add_child(_onay("Az hareket", "az_hareket"))
	v.add_child(_onay("Hareketler oturarak", "oturarak"))
	v.add_child(_onay("Eğme ve sallama", "egme"))
	v.add_child(_onay("Eğme yönünü ters çevir", "egim_ters"))
	var ufle := OptionButton.new()
	ufle.add_theme_font_size_override("font_size", YAZI)
	ufle.custom_minimum_size = Vector2(0, 96)
	for u in ["Üfleme: kolay", "Üfleme: orta", "Üfleme: zor"]:
		ufle.add_item(u)
	ufle.selected = Ayarlar.ufleme
	ufle.item_selected.connect(func(i: int):
		Ayarlar.ufleme = i
		Ayarlar.kaydet())
	v.add_child(ufle)
	v.add_child(_etiket("Pıtır nesnelerin adını söylesin", 40))
	var dil := OptionButton.new()
	dil.add_theme_font_size_override("font_size", YAZI)
	dil.custom_minimum_size = Vector2(0, 96)
	for d in DIL_ADLARI:
		dil.add_item(d)
	dil.selected = maxi(0, DILLER.find(Ayarlar.kelime_dili))
	dil.item_selected.connect(func(i: int):
		Kelimeler.sus()
		Ayarlar.dil_sec(DILLER[i]))
	v.add_child(dil)
	v.add_child(_etiket("Günlük süre sınırı", 40))
	var secim := OptionButton.new()
	secim.add_theme_font_size_override("font_size", YAZI)
	secim.custom_minimum_size = Vector2(0, 96)
	for dk in SURELER:
		secim.add_item("Sınırsız" if dk == 0 else "%d dakika" % dk)
	secim.selected = maxi(0, SURELER.find(Ayarlar.sure_siniri))
	secim.item_selected.connect(_sure_secildi)
	v.add_child(secim)
	sure_etiket = _etiket("", 30)
	v.add_child(sure_etiket)
	sifirla_dugme = _dugme("İlerlemeyi sıfırla")
	sifirla_dugme.pressed.connect(_sifirla)
	v.add_child(sifirla_dugme)
	var kapat := _dugme("Kapat")
	kapat.pressed.connect(_hepsini_kapat)
	v.add_child(kapat)


func _onay(metin: String, alan: String) -> Button:
	var b := _dugme("")
	b.toggle_mode = true
	b.button_pressed = Ayarlar.get(alan)
	b.set_meta("metin", metin)
	_onay_yazisi(b)
	b.toggled.connect(_onay_degisti.bind(alan, b))
	return b


func _onay_yazisi(b: Button) -> void:
	b.text = "%s:  %s" % [b.get_meta("metin"), "AÇIK" if b.button_pressed else "KAPALI"]
	b.modulate = Color(0.85, 1.0, 0.85) if b.button_pressed else Color(1.0, 0.85, 0.85)


func _onay_degisti(acik: bool, alan: String, b: Button) -> void:
	Ayarlar.set(alan, acik)
	Ayarlar.kaydet()
	_onay_yazisi(b)


func _sure_secildi(i: int) -> void:
	Ayarlar.sure_siniri = SURELER[i]
	Ayarlar.kaydet()


# ---------------------------------------------------------------------

func _kapiyi_ac() -> void:
	SesYoneticisi.efekt("tik", 0.0)
	perde.visible = true
	kapi_panel.visible = true
	ayar_panel.visible = false
	yanlis = 0
	_yeni_soru()
	acildi.emit()


func _yeni_soru() -> void:
	var a := randi_range(6, 9)           # sonuç her zaman iki basamaklı
	var b := randi_range(4, 9)
	hedef = str(a * b)
	soru_etiket.text = "%s x %s" % [SAYILAR[a], SAYILAR[b]]
	giris = ""
	giris_etiket.text = "_ _"


func _tus(t: String) -> void:
	match t:
		"Kapat":
			_hepsini_kapat()
			return
		"Sil":
			giris = giris.substr(0, maxi(0, giris.length() - 1))
		_:
			if giris.length() < 2:
				giris += t
	giris_etiket.text = (" ".join(giris.split("")) + " _".repeat(2 - giris.length())).strip_edges()
	if giris.length() == 2:
		if giris == hedef:
			kapi_panel.visible = false
			_gun_doldur()
			gun_panel.visible = true
		else:
			var tw := create_tween()
			for i in 4:
				tw.tween_property(kapi_panel, "position:x", kapi_panel.position.x + (14 if i % 2 == 0 else -14), 0.05)
			tw.tween_property(kapi_panel, "position:x", (1080 - kapi_panel.size.x) / 2, 0.05)
			yanlis += 1
			if yanlis >= EN_COK_YANLIS:
				bekletme = BEKLETME
				_hepsini_kapat()
				return
			_yeni_soru()


# ---------------------------------------------------------------------
# "Bugün" kartı: çocuğun bugün duyduğu kelimeler ve evde denenecek bir öneri.
# Öğrenilen ekrandan eve taşınsın diye; kapıdan geçen ebeveyn önce bunu görür.
# ---------------------------------------------------------------------

func _gun_kur() -> void:
	gun_panel = _panel(880)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 26)
	gun_panel.add_child(v)
	v.add_child(_etiket("Bugün", 56))
	gun_kutu = VBoxContainer.new()
	gun_kutu.add_theme_constant_override("separation", 18)
	v.add_child(gun_kutu)
	var ayarlar := _dugme("Ayarlar")
	ayarlar.pressed.connect(_ayarlari_ac)
	v.add_child(ayarlar)
	var kapat := _dugme("Kapat")
	kapat.pressed.connect(_hepsini_kapat)
	v.add_child(kapat)


func _gun_doldur() -> void:
	for c in gun_kutu.get_children():
		c.queue_free()
	var k := gun_karti()
	gun_kutu.add_child(_etiket("%d dakika oynadı, %d kelime duydu." % [bugun_dk.call(), k["adet"]], 36))
	for cift in k["kelimeler"]:
		gun_kutu.add_child(_etiket("%s  –  %s" % cift, 44))
	if k["adet"] > k["kelimeler"].size():
		gun_kutu.add_child(_etiket("... ve %d kelime daha (hepsi albümde)." % (k["adet"] - k["kelimeler"].size()), 30))
	if not k["zor"].is_empty():
		gun_kutu.add_child(_etiket("Zorlandıkları: " + ",  ".join(k["zor"].map(func(c): return "%s – %s" % c)), 32))
	var oneri := _etiket("Birlikte deneyin: " + k["oneri"], 38)
	oneri.add_theme_color_override("font_color", Color(0.1, 0.38, 0.2))
	gun_kutu.add_child(oneri)


func _ayarlari_ac() -> void:
	gun_panel.visible = false
	ayar_panel.visible = true
	sure_etiket.text = "Bugün %d dakika oynandı. Süre dolunca Pıtır uyur, ertesi gün yeniden uyanır. Süreyi uzatırsanız hemen uyandırılabilir." % bugun_dk.call()
	sifirla_onay = false
	sifirla_dugme.text = "İlerlemeyi sıfırla"


## {"adet": bugün duyulan kelime sayısı, "kelimeler": son altısı [tr, en], "oneri": evde denenecek şey,
##  "zor": oyunlarda yanıldığı en çok dört kelime [tr, en] (akıllı tekrar bunları daha sık sorar)}
func gun_karti() -> Dictionary:
	var b: Dictionary = OyunDurumu.veri.get("bugun", {})
	var l: Array = b.get("kelimeler", []) if b.get("gun", "") == Time.get_date_string_from_system() else []
	l = l.filter(func(a): return Kelimeler.KELIMELER.has(a))
	var son: Array = l.slice(maxi(0, l.size() - 6))
	son.reverse()
	var zor: Array = OyunDurumu.zorlar().filter(func(a): return Kelimeler.KELIMELER.has(a)).slice(0, 4)
	return {"adet": l.size(), "oneri": _oneri(l),
		"zor": zor.map(func(a): return [Kelimeler.KELIMELER[a]["tr"], Kelimeler.KELIMELER[a]["en"]]),
		"kelimeler": son.map(func(a): return [Kelimeler.KELIMELER[a]["tr"], Kelimeler.KELIMELER[a]["en"]])}


## Bugünün kelimelerinden biriyle ekransız bir etkinlik. Hangi türden başlanacağı günden güne değişir.
func _oneri(l: Array) -> String:
	if l.is_empty():
		return "Bugün henüz kelime duymadı. Birlikte bir odayı gezin; Pıtır dokunulan her şeyin adını söyler."
	var R := preload("res://scriptler/kelime_resmi.gd")
	var turler := ["renk", "sayi", "duygu", "nesne"]
	var kayma: int = Time.get_date_dict_from_system()["day"] % turler.size()
	for i in turler.size():
		var tur: String = turler[(i + kayma) % turler.size()]
		for j in range(l.size() - 1, -1, -1):             # en son duyulandan geriye
			var a: String = l[j]
			var tr: String = Kelimeler.KELIMELER[a]["tr"]
			var en: String = Kelimeler.KELIMELER[a]["en"]
			match tur:
				"renk":
					if R.RENK.has(a):
						return "Evde %s (%s) bir şey bulup getirmesini isteyin." % [tr, en]
				"sayi":
					if Kelimeler.SAYILAR.find(a) >= 1:
						return "Birlikte %s (%s) tane şey sayın: kaşık, çorap, oyuncak." % [tr, en]
				"duygu":
					if R.DUYGU.has(a):
						return "Ona en son ne zaman %s (%s) olduğunu sorun; siz de bir örnek verin." % [tr, en]
				"nesne":
					if R.NESNE.has(a):
						return "Evde ya da bir kitapta birlikte %s arayın; İngilizcesini sorun: %s." % [tr, en]
	return "Bugün duyduğu kelimelerden birini sorun: %s İngilizce nasıl söylenir? (%s)" % [Kelimeler.KELIMELER[l[-1]]["tr"], Kelimeler.KELIMELER[l[-1]]["en"]]


func _sifirla() -> void:
	if not sifirla_onay:
		sifirla_onay = true
		sifirla_dugme.text = "Emin misiniz? Tekrar basın"
		return
	OyunDurumu.sifirla()
	sifirla_onay = false
	sifirla_dugme.text = "Sıfırlandı"


func _hepsini_kapat() -> void:
	var acikti := perde.visible
	perde.visible = false
	kapi_panel.visible = false
	ayar_panel.visible = false
	gun_panel.visible = false
	if acikti:
		kapandi.emit()


func acik_mi() -> bool:
	return perde.visible
