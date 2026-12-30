extends CanvasLayer
## Oyun parkı: oyun seçme ekranı. Oyunlar türüne göre renkli şeritlerde büyük düğmelerle durur
## (kelime, sayı, düşünme, sanat ve duygu); yazı yoktur, şeridin köşesindeki resim türü anlatır.
## Pıtır her gün en az oynanan oyunlardan birini önerir: balonunda gösterir, o düğme yıldız taşır.
## Pıtır'a ya da balonuna dokununca önerilen oyun açılır. Öneriye uymamak bir şey değiştirmez.
## Düğmeler oyunların kendi düğmeleridir; burası yalnız yerleştirir. Yeni oyun: SERITLER'e adını ekle.

signal kapat_istendi

const TABAN := preload("res://scriptler/oyun_tabani.gd")
const CIZGI := Color(0.31, 0.11, 0.02)
const OLCEK := 1.5                     # 124 piksellik düğme burada 186 piksel
const ADIM := 204.0
const DAR := 0.835                     # altılı satırda düğmeler bu oranda küçülür
const SATIR := 206.0
const UST := 366.0
## [renk, satırlar]; satırdaki adlar ana.gd değişkenleridir.
const SERITLER := [
	[Color(1.0, 0.78, 0.72), [["bul", "ogret", "yaz", "ses_treni", "soyle"]]],
	[Color(0.7, 0.86, 1.0), [["yakala", "balik", "seksek", "terazi", "paylas"]]],
	[Color(0.76, 0.91, 0.68), [["golge", "esle", "ayikla", "yapboz"], ["dusun", "eksik", "labirent", "uzay", "dalis"]]],
	[Color(0.87, 0.78, 0.97), [["resim", "sayi_boya", "karistir", "pasta", "meyve_suyu", "pizza"], ["muzik", "duygu", "havai", "kardan_adam", "ucurtma", "yikama"]]],
]
const SAYAC_ADI := {"muzik": "ezgi"}   # etkinlik sayacı adından farklı olanlar

var ana
var kok: Control
var arka: TextureRect
var pitir_dugme: TextureButton
var balon: Panel
var rozet: TextureRect
var oneri := ""
var _oneri_gunu := -1


func _ready() -> void:
	layer = 15
	var c := TABAN.new()                   # yalnız çizim yardımcıları için
	kok = Control.new()
	kok.size = TABAN.SAHNE
	kok.visible = false
	add_child(kok)
	var zemin := ColorRect.new()
	zemin.color = Color(1.0, 0.95, 0.85)
	zemin.position = -TABAN.TASMA
	zemin.size = TABAN.SAHNE + TABAN.TASMA * 2.0
	kok.add_child(zemin)
	arka = TABAN.oda_zemini("bahce", 0.3)
	kok.add_child(arka)
	var y := UST
	var simgeler := [c._etiket("A", 50), c._etiket("1", 50), c._etiket("?", 50), c._resim("efektler/kalp", 52.0)]
	for i in SERITLER.size():
		var boy: float = SERITLER[i][1].size() * SATIR + 30.0
		kok.add_child(c._panel(Vector2(20, y), Vector2(1040, boy), SERITLER[i][0], 60))
		var s: Panel = c._panel(Vector2(4, y - 26), Vector2(84, 84), Color.WHITE, 42, 5)
		simgeler[i].size = Vector2(52, 52) if i == 3 else Vector2(84, 84)
		simgeler[i].position = Vector2(16, 17) if i == 3 else Vector2.ZERO
		s.add_child(simgeler[i])
		kok.add_child(s)
		y += boy + 34.0
	pitir_dugme = TextureButton.new()
	pitir_dugme.texture_normal = load("res://gorseller/karakter/gosterme.png")
	pitir_dugme.ignore_texture_size = true
	pitir_dugme.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	pitir_dugme.position = Vector2(270, 20)
	pitir_dugme.size = Vector2(310, 310)
	pitir_dugme.pressed.connect(_oneriyi_ac)
	kok.add_child(pitir_dugme)
	balon = c._panel(Vector2(600, 60), Vector2(230, 230), Color.WHITE, 115)
	balon.mouse_filter = Control.MOUSE_FILTER_STOP
	balon.pivot_offset = Vector2(115, 115)
	balon.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _oneriyi_ac())
	kok.add_child(balon)
	rozet = c._resim("efektler/yildiz", 58.0)
	rozet.position = Vector2(84, -14)
	var x := TextureButton.new()
	x.texture_normal = load("res://gorseller/ikonlar/kapat.png")
	x.ignore_texture_size = true
	x.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	x.position = Vector2(24, 24)
	x.size = Vector2(130, 130)
	x.pressed.connect(func(): kapat_istendi.emit())
	kok.add_child(x)
	c.free()


static func gizli(o) -> bool:
	return o.has_method("gizli_mi") and o.gizli_mi()


func adlar() -> Array:
	var l: Array = []
	for s in SERITLER:
		for satir in s[1]:
			l.append_array(satir)
	return l


## Günün önerisi: en az bitirilen oyunlar arasından takvim gününe göre seçilir, gün boyu değişmez.
func oneri_sec(gun: int) -> String:
	var acik: Array = adlar().filter(func(a): return not gizli(ana.get(a)))
	var e: Dictionary = OyunDurumu.veri.get("etkinlik", {})
	var sayi := func(a): return int(e.get(SAYAC_ADI.get(a, a), 0))
	var en_az: int = acik.map(sayi).min()
	var l := acik.filter(func(a): return sayi.call(a) == en_az)
	return l[gun % l.size()]


func goster(acik: bool) -> void:
	if acik and not kok.visible:
		_yerlestir()
	kok.visible = acik


## Düğmeleri satırlara dizer; gizli oyun (mikrofon kapalıyken "Söyle") yerini boş bırakmaz.
func _yerlestir() -> void:
	TABAN.zemini_yay(arka)
	var y := UST
	for s in SERITLER:
		for satir in s[1]:
			var l: Array = satir.filter(func(a): return not gizli(ana.get(a)))
			for i in l.size():
				var d: Button = ana.get(l[i]).dugme
				d.pivot_offset = Vector2(62, 62)
				var oran := DAR if l.size() > 5 else 1.0
				d.set_meta("olcek", OLCEK * oran)
				d.scale = Vector2.ONE * OLCEK * oran
				d.position = Vector2(540.0 + (i - (l.size() - 1) / 2.0) * ADIM * oran, y + 15.0 + SATIR / 2.0) - Vector2(62, 62)
			y += SATIR
		y += 64.0
	var gun := int(Time.get_unix_time_from_datetime_string(Time.get_date_string_from_system()) / 86400.0)
	if gun != _oneri_gunu or gizli(ana.get(oneri)):
		_oneri_gunu = gun
		oneri = oneri_sec(gun)
	for k in balon.get_children():
		k.queue_free()
	var d: Button = ana.get(oneri).dugme
	if rozet.get_parent():
		rozet.get_parent().remove_child(rozet)
	var ornek: Button = d.duplicate(0)     # balondaki resim: düğmenin tıklanmayan kopyası
	ornek.visible = true
	ornek.rotation = 0.0
	ornek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for ad in ["normal", "hover", "pressed", "focus"]:
		ornek.add_theme_stylebox_override(ad, StyleBoxEmpty.new())
	ornek.position = Vector2(53, 53)
	balon.add_child(ornek)
	d.add_child(rozet)


## Açılış: düğmeler sırayla belirir, sonra Pıtır'ın balonu hoplar.
func canlandir() -> void:
	var l: Array = adlar()
	for i in l.size():
		var d: Button = ana.get(l[i]).dugme
		d.scale = Vector2.ZERO
		var tw := d.create_tween()
		tw.tween_interval(0.02 * i)
		tw.tween_property(d, "scale", Vector2.ONE * float(d.get_meta("olcek", OLCEK)), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	balon.scale = Vector2.ZERO
	var tb := balon.create_tween()
	tb.tween_interval(0.55)
	tb.tween_property(balon, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _oneriyi_ac() -> void:
	if oneri != "" and not gizli(ana.get(oneri)):
		ana.get(oneri).ac()
