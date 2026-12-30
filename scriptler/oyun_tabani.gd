extends CanvasLayer
## Tam ekran küçük oyunların ortak tabanı: menü düğmesi, zemin, küçük Pıtır, yıldız sırası, kapat düğmesi,
## açma–kapama ve tur/set ilerlemesi. Yeni oyun bunu genişletir (yakala.gd, eksik.gd, terazi.gd):
## _init içinde etkinlik, set_turu, zemin_rengi verilir; _dugme_ikonu(), _tur_basla() ve gerekirse
## _kuruldu(), _kapandi() yazılır. Tur bitince _tur_bitti() çağrılır: yıldız yanar, set dolunca kutlanır.

signal acildi
signal kapandi

const SAHNE := Vector2(1080, 1920)
const TASMA := Vector2(900, 900)
const CIZGI := Color(0.31, 0.11, 0.02)
const YAZI_TIPI := "res://yazitipi/harf.ttf"
const R := preload("res://scriptler/kelime_resmi.gd")

var etkinlik := ""                     # OyunDurumu sayacının adı
var set_turu := 5
var zemin_rengi := Color(0.88, 0.95, 0.98)
var zemin_odasi := ""                  # verilirse o odanın resmi zeminde silik durur (gorseller/odalar)
var pitir_boy := 300.0
var pitir_yeri := Vector2(390, 40)

var dugme: Button
var kok: Control
var pitir_resmi: TextureRect
var kutu: Control
var yildizlar: Array[TextureRect] = []
var tur_no := 0
var kilitli := true
var sira := 0
var arka: TextureRect                  # zemin_odasi resmi


func _ready() -> void:
	layer = 16
	dugme = Button.new()
	dugme.size = Vector2(124, 124)
	var st := _stil(Color(1, 0.96, 0.88, 0.95), 62, 6)
	for ad in ["normal", "hover", "pressed", "focus"]:
		dugme.add_theme_stylebox_override(ad, st)
	_dugme_ikonu()
	dugme.pressed.connect(ac)
	add_child(dugme)

	kok = Control.new()
	kok.size = SAHNE
	kok.visible = false
	add_child(kok)
	var zemin := ColorRect.new()
	zemin.color = zemin_rengi
	zemin.position = -TASMA
	zemin.size = SAHNE + TASMA * 2.0
	zemin.mouse_filter = Control.MOUSE_FILTER_STOP
	kok.add_child(zemin)
	if zemin_odasi != "":                  # zeminin çocuğu: oyunların kok içindeki katman sırası bozulmaz
		arka = oda_zemini(zemin_odasi)
		arka.position = TASMA
		zemin.add_child(arka)
	pitir_resmi = _resim("karakter/merak_yana", pitir_boy)
	pitir_resmi.position = pitir_yeri
	kok.add_child(pitir_resmi)
	kutu = Control.new()
	kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(kutu)
	for i in set_turu:
		var y := _resim("efektler/yildiz", 96.0)
		y.position = Vector2(540 - set_turu * 60 + i * 120 + 12, 1700)
		y.pivot_offset = Vector2(48, 48)
		kok.add_child(y)
		yildizlar.append(y)
	_kuruldu()
	var kapat_dugme := TextureButton.new()
	kapat_dugme.texture_normal = load("res://gorseller/ikonlar/kapat.png")
	kapat_dugme.ignore_texture_size = true
	kapat_dugme.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	kapat_dugme.position = Vector2(24, 24)
	kapat_dugme.size = Vector2(130, 130)
	kapat_dugme.pressed.connect(kapat)
	kok.add_child(kapat_dugme)


func _dugme_ikonu() -> void:
	pass


func _kuruldu() -> void:
	pass


func _tur_basla() -> void:
	pass


func _kapandi() -> void:
	pass


## Silik oda resmi: çizgili ve sıcak bir zemin verir ama öndeki kartlarla yarışmaz.
static func oda_zemini(oda: String, gorunurluk: float = 0.32) -> TextureRect:
	var r := TextureRect.new()
	r.texture = load("res://gorseller/odalar/%s.png" % oda)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.size = SAHNE
	r.modulate.a = gorunurluk
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## Resmi ekranın boyuna yayar: uzun telefonda üstte ve altta düz şerit kalmasın.
static func zemini_yay(r: TextureRect, ofs: Vector2 = Vector2.ZERO) -> void:
	var boy := maxf(r.get_viewport().get_visible_rect().size.y, SAHNE.y)
	r.size = Vector2(SAHNE.x, boy)
	r.position = ofs + Vector2(0, (SAHNE.y - boy) / 2.0)


## Gökte ağır ağır süzülen bulutlar; ebeveyn üstüne eklenir (gök şeridi ya da zemin).
func _bulutlar(ust: Control, yerler: Array) -> void:
	for y in yerler:                          # [yer, boy]
		var b := _resim("efektler/bulut", y[1], Color(1, 1, 1, 0.85))
		b.position = y[0]
		ust.add_child(b)
		var tw := b.create_tween().set_loops()
		tw.tween_property(b, "position:x", y[0].x + 60.0, 7.0 + y[1] * 0.01).set_trans(Tween.TRANS_SINE)
		tw.tween_property(b, "position:x", y[0].x, 7.0 + y[1] * 0.01).set_trans(Tween.TRANS_SINE)


## Suyun üstünde gidip gelen açık renkli çizgiler.
func _dalgalar(ust: Control, yerler: Array) -> void:
	for i in yerler.size():
		var d := _panel(yerler[i], Vector2(130 + (i % 3) * 50, 14), Color(1, 1, 1, 0.35), 7, 0)
		(d.get_theme_stylebox("panel") as StyleBoxFlat).shadow_size = 0
		ust.add_child(d)
		var tw := d.create_tween().set_loops()
		tw.tween_property(d, "position:x", yerler[i].x + 70.0, 2.6 + 0.3 * (i % 4)).set_trans(Tween.TRANS_SINE)
		tw.tween_property(d, "position:x", yerler[i].x, 2.6 + 0.3 * (i % 4)).set_trans(Tween.TRANS_SINE)


func acik_mi() -> bool:
	return kok.visible


func ac() -> void:
	if kok.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	Kelimeler.sus()
	SesYoneticisi.pitir_sus()
	kok.visible = true
	if arka:
		zemini_yay(arka, TASMA)
	kok.modulate.a = 0.0
	kok.create_tween().tween_property(kok, "modulate:a", 1.0, 0.2)
	dugme.visible = false
	sira += 1
	acildi.emit()
	tur_no = 0
	_yildizlari_sondur()
	_tur_basla()


func kapat() -> void:
	if not kok.visible:
		return
	SesYoneticisi.efekt("tik", 0.05)
	sira += 1
	kilitli = true
	Kelimeler.sus()
	_kapandi()
	kok.visible = false
	dugme.visible = true
	OyunDurumu.kaydet()
	kapandi.emit()


func biten_set() -> int:
	return int(OyunDurumu.veri.get("etkinlik", {}).get(etkinlik, 0))


func _temizle() -> void:
	for c in kutu.get_children():
		c.queue_free()


func _yildizlari_sondur() -> void:
	for y in yildizlar:
		y.modulate = Color(0.45, 0.3, 0.2, 0.22)


## Tur bitti: yıldız yanar; set dolduysa sayaç artar ve kutlanır, sonra yeni set başlar.
func _tur_bitti(bekleme: float = 0.9) -> void:
	var benim := sira
	kilitli = true
	_poz("sevinc")
	var y := yildizlar[tur_no]
	var ty := y.create_tween()
	ty.tween_property(y, "modulate", Color.WHITE, 0.15)
	ty.parallel().tween_property(y, "scale", Vector2(1.5, 1.5), 0.15)
	ty.tween_property(y, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(bekleme).timeout
	if benim != sira:
		return
	tur_no += 1
	if tur_no < set_turu:
		_tur_basla()
		return
	OyunDurumu.etkinlik_say(etkinlik)
	get_tree().call_group("canlilik", "konfeti")
	_poz("alkis")
	SesYoneticisi.efekt("yildiz", 0.0, -4.0)
	SesYoneticisi.pitir_sesi("sevinc", 0.0)
	await get_tree().create_timer(2.2).timeout
	if benim != sira:
		return
	tur_no = 0
	_yildizlari_sondur()
	_tur_basla()


## Yanlış seçim: kart sallanır; sol = true ise solar ve bir daha seçilemez.
func _salla(k: Control, sol: bool = true) -> void:
	SesYoneticisi.efekt("boing", 0.1, -6.0)
	_poz("yan_bak")
	var x := k.position.x
	var tw := k.create_tween()
	for i in 3:
		tw.tween_property(k, "position:x", x + 16.0, 0.05)
		tw.tween_property(k, "position:x", x - 16.0, 0.05)
	tw.tween_property(k, "position:x", x, 0.05)
	if sol:
		if k is Button:
			k.disabled = true
		tw.parallel().tween_property(k, "modulate", Color(1, 1, 1, 0.35), 0.3)


func _kart(icerik: Control, ad: String, boyut: Vector2, basildi: Callable) -> Button:
	var k := Button.new()
	k.size = boyut
	k.pivot_offset = boyut / 2.0
	var st := _stil(Color(1, 0.99, 0.95), 42, 7)
	for a in ["normal", "hover", "pressed", "focus", "disabled"]:
		k.add_theme_stylebox_override(a, st)
	icerik.position = (boyut - icerik.size) / 2.0
	k.add_child(icerik)
	k.set_meta("ad", ad)
	k.pressed.connect(basildi.bind(k))
	kutu.add_child(k)
	return k


func _nesneler(adet: int) -> Array:
	var havuz: Array = R.NESNE.keys().filter(func(a): return R.var_mi(a) and Kelimeler.sesi_var(a))
	havuz.shuffle()
	return havuz.slice(0, adet)


func _poz(ad: String) -> void:
	pitir_resmi.texture = load("res://gorseller/karakter/%s.png" % ad)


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


func _resim(ad: String, boyut: float, renk: Color = Color.WHITE) -> TextureRect:
	var r := TextureRect.new()
	r.texture = load("res://gorseller/%s.png" % ad)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.size = Vector2(boyut, boyut)
	r.modulate = renk
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _panel(yer: Vector2, boyut: Vector2, renk: Color, kose: int, kenar: int = 6) -> Panel:
	var p := Panel.new()
	p.position = yer
	p.size = boyut
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", _stil(renk, kose, kenar))
	return p


func _stil(renk: Color, kose: int, kenar: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = renk
	st.border_color = CIZGI
	st.set_border_width_all(kenar)
	st.set_corner_radius_all(kose)
	st.shadow_color = Color(0, 0, 0, 0.14)
	st.shadow_size = 6
	return st
