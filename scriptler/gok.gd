extends Node2D
## Gökyüzü: pencerelerde ve açık havada gece ile gündüz, bazı günler yağmur.
## - Gece (20.00–06.00): pencere camlarında ve bahçe ile plajın göğünde ay ve yıldızlar görünür.
## - Yağmur: takvim gününden hesaplanır (dört günde bir, internet gerekmez). Gök grileşir, açık havada damla yağar.
## - Dokununca Pıtır gördüğünü söyler: gündüz "güneş, bulut, gündüz", gece "ay, yıldız, gece", yağmurda "yağmur, bulut".
## Katman resimleri araclar/gok_uret.py ile oda resimlerinden üretilir; YER sabiti o aracın çıktısıdır.
## Hiçbir şeyi kilitlemez; yalnız görünüş ve kelimedir.

## oda resmi: [katmanın sol üstü, boyutu, güneşin (gece ayın) yeri]
const YER := {
	"yatak_odasi": [Vector2(587, 411), Vector2(355, 362), Vector2(835, 509)],
	"mutfak": [Vector2(423, 395), Vector2(305, 306), Vector2(639, 477)],
	"banyo": [Vector2(693, 398), Vector2(270, 266), Vector2(882, 469)],
	"atolye": [Vector2(587, 411), Vector2(353, 361), Vector2(836, 508)],
	"bahce": [Vector2(0, 0), Vector2(1080, 730), Vector2(877, 318)],
	"plaj": [Vector2(0, 0), Vector2(1080, 652), Vector2(743, 170)],
	"yol": [Vector2(0, 0), Vector2(1080, 577), Vector2(771, 130)],
}
## Oda sırası ana.gd'deki ODA_RESMI ile aynıdır; "" = gökyüzü katmanı yok.
const ODA_GOK := ["yatak_odasi", "mutfak", "banyo", "bahce", "atolye", "", "plaj", "yol"]
const ACIK_HAVA := [3, 5, 6, 7]                # yağmurun yağdığı odalar
const SOZLER := {
	"gunduz": ["gunes", "bulut", "gunduz"],
	"gece": ["ay", "yildiz", "gece"],
	"yagmur": ["yagmur", "bulut"],
}
const GUNES_YARICAP := 150.0
const SAHNE := Vector2(1080, 1920)
const BANT := 900.0

var ana
var durum := "gunduz"
var zorla := ""                              # sınama için: boş değilse saat ve takvim yerine bu geçerlidir
var katmanlar: Array = []                    # oda sırasıyla {"gece": Sprite2D, "yagmur": Sprite2D} ya da {}
var damlalar: Array[CPUParticles2D] = []
var soz_sira := 0
var mevsim_zorla := ""                       # sınama için
var sayac := 0.0


func _ready() -> void:
	z_index = 5
	for i in ODA_GOK.size():
		var k := {}
		if ODA_GOK[i] != "" and ana and i < ana.arka_planlar.size():
			var arka: Sprite2D = ana.arka_planlar[i]
			for ad in ["gece", "yagmur"]:
				var yol := "res://gorseller/gok/%s_%s.png" % [ODA_GOK[i], ad]
				if not ResourceLoader.exists(yol):
					continue
				var s := Sprite2D.new()
				s.texture = load(yol)
				s.centered = false
				s.position = YER[ODA_GOK[i]][0] - (SAHNE / 2.0 if arka.centered else Vector2.ZERO)
				s.modulate.a = 0.0
				s.visible = false
				if YER[ODA_GOK[i]][0].y <= 0.0:    # açık hava: uzun ekranda sahnenin üstüne taşan bant da aynı gök olsun
					var b := Sprite2D.new()
					b.texture = s.texture
					b.centered = false
					b.region_enabled = true
					b.region_rect = Rect2(0, 1, s.texture.get_width(), 1)
					b.scale.y = BANT
					b.position.y = -BANT
					s.add_child(b)
				arka.add_child(s)
				arka.move_child(s, 0)            # arka planın hemen üstünde, odanın eşyalarının altında
				k[ad] = s
		katmanlar.append(k)
	for i in ACIK_HAVA:
		var p := _damla()
		p.position = Vector2(SAHNE.x * i + 540.0, -40.0)
		add_child(p)
		damlalar.append(p)
	guncelle(true)


func _process(delta: float) -> void:
	sayac += delta
	if sayac >= 30.0:
		sayac = 0.0
		guncelle()
	if ana == null:
		return
	var yagiyor := durum == "yagmur" and not kis_mi()
	for i in damlalar.size():                    # yalnız görünen oda ve komşuları çalışsın
		var gor: bool = yagiyor and absi(ACIK_HAVA[i] - ana.oda) <= 1
		if damlalar[i].emitting != gor:
			damlalar[i].emitting = gor


## Dört günde bir yağmurlu gün; aynı gün boyunca değişmez.
static func yagmurlu_mu(tarih: String) -> bool:
	return absi(tarih.hash()) % 4 == 0


static func gece_mi(saat: int) -> bool:
	return saat >= 20 or saat < 6


static func durum_bul(saat: int, tarih: String) -> String:
	if gece_mi(saat):
		return "gece"
	return "yagmur" if yagmurlu_mu(tarih) else "gunduz"


## Kışın bahçeye zaten kar yağar; üstüne yağmur damlası eklenmez.
func kis_mi() -> bool:
	if mevsim_zorla != "":
		return mevsim_zorla == "kis"
	return preload("res://scriptler/canlilik.gd").mevsim() == "kis"


func guncelle(aninda: bool = false) -> void:
	var yeni := zorla if zorla != "" else durum_bul(int(Time.get_time_dict_from_system()["hour"]), Time.get_date_string_from_system())
	if yeni == durum and not aninda:
		return
	durum = yeni
	soz_sira = 0
	for k in katmanlar:
		for ad in k:
			var s: Sprite2D = k[ad]
			var hedef := 1.0 if ad == durum else 0.0
			if aninda:
				s.modulate.a = hedef
				s.visible = hedef > 0.0
			elif not is_equal_approx(s.modulate.a, hedef):
				s.visible = true
				var tw := s.create_tween()
				tw.tween_property(s, "modulate:a", hedef, 3.0)
				if hedef == 0.0:
					tw.tween_callback(func(): s.visible = false)


## Sınama ve önizleme: "gece", "yagmur", "gunduz"; "" = yeniden saate ve takvime bak.
func durum_zorla(d: String) -> void:
	zorla = d
	guncelle(true)


## p: oda içi piksel. Pencerenin camı ya da açık havada güneş/ay dokunulabilir.
func gokte_mi(oda: int, p: Vector2) -> bool:
	if oda < 0 or oda >= ODA_GOK.size() or ODA_GOK[oda] == "":
		return false
	var y: Array = YER[ODA_GOK[oda]]
	if oda in ACIK_HAVA:
		return p.distance_to(y[2]) < GUNES_YARICAP
	return Rect2(y[0], y[1]).has_point(p)


func _unhandled_input(event: InputEvent) -> void:
	if ana == null or ana.gecis:
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p: Vector2 = get_canvas_transform().affine_inverse() * event.position - Vector2(SAHNE.x * ana.oda, 0)
	if gokte_mi(ana.oda, p):
		get_viewport().set_input_as_handled()
		dokun(ana.oda)


func dokun(oda: int) -> String:
	var sozler: Array = SOZLER[durum]
	var soz: String = sozler[0] if oda in ACIK_HAVA else sozler[soz_sira % sozler.size()]
	soz_sira += 1
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	Kelimeler.soyle(soz, 0.15)
	OyunDurumu.etkinlik_say("gok")
	var k: Dictionary = katmanlar[oda]
	if k.has(durum):                             # katman bir an parlar
		var s: Sprite2D = k[durum]
		var tw := s.create_tween()
		tw.tween_property(s, "modulate", Color(1.35, 1.35, 1.35, 1.0), 0.12)
		tw.tween_property(s, "modulate", Color.WHITE, 0.3)
	if ana and ana.pitir and ana.pitir.durum == ana.pitir.Durum.DINLIYOR:
		ana.pitir.ilgilen()
	return soz


func _damla() -> CPUParticles2D:
	var im := Image.create(4, 26, false, Image.FORMAT_RGBA8)
	im.fill(Color.WHITE)
	var p := CPUParticles2D.new()
	p.texture = ImageTexture.create_from_image(im)
	p.amount = 46
	p.lifetime = 1.5
	p.emitting = false
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(600, 10)
	p.direction = Vector2(-0.12, 1)
	p.spread = 2.0
	p.initial_velocity_min = 950.0
	p.initial_velocity_max = 1250.0
	p.gravity = Vector2.ZERO
	p.angle_min = -7.0
	p.angle_max = -7.0
	p.color = Color(0.62, 0.76, 0.95, 0.7)
	return p
