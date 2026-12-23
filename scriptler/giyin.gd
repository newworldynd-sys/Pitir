extends Node2D
## Havaya göre giyinme: dışarıda kar ya da yağmur varsa Pıtır ürperir ve başının üstünde bir düşünce
## balonu belirir; balonda o havaya uygun giysi durur. Balona dokununca giyer, adı söylenir.
## - Kar (kışın bahçe): bere, sonra atkı.
## - Yağmur (yağmurlu günde bahçe, orman, plaj; kış değilse): sarı yağmur şapkası.
## Giysi gardropta yoksa açılır. Balon bir süre sonra kendiliğinden kaybolur; giymemek bir şey kaybettirmez.
## Tam giyinik çıkınca Pıtır günde bir kez sevinir.

const BAHCE := 3
const BALON_BOY := 190.0
const BALON_SN := 16.0
const BALON_KAYMA := Vector2(0, -545)      # ağızdan balonun ortasına: kulakların üstü
const KAR := [["sapka", "kis_beresi", "bere"], ["boyun", "atki", "atki"]]
const YAGMUR := [["sapka", "yagmur_sapkasi", "sapka"]]
const CIZGI := Color(0.31, 0.11, 0.02)

var ana
var pitir
var balon: Node2D
var ikon: TextureRect
var onerilen: Array = []          # balondaki giysi: [yuva, ad, kelime]
var son_oda := -1
var bekleme := -1.0               # odaya girdikten sonra tepkiye kalan süre
var kalan := 0.0
var soz_sira := 0


func _ready() -> void:
	z_index = 8
	balon = Node2D.new()
	balon.visible = false
	add_child(balon)
	for d in [[Vector2(-70, 150), 26.0], [Vector2(-40, 108), 40.0]]:      # düşünce balonunun kuyruğu
		balon.add_child(_daire(d[0], d[1]))
	balon.add_child(_daire(Vector2.ZERO, BALON_BOY))
	ikon = TextureRect.new()
	ikon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ikon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ikon.size = Vector2.ONE * BALON_BOY * 0.78
	ikon.position = -ikon.size / 2.0
	ikon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	balon.add_child(ikon)


func _daire(yer: Vector2, boy: float) -> Panel:
	var p := Panel.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(1, 1, 1, 0.96)
	st.border_color = CIZGI
	st.set_border_width_all(6)
	st.set_corner_radius_all(int(boy / 2.0))
	p.add_theme_stylebox_override("panel", st)
	p.size = Vector2(boy, boy)
	p.position = yer - p.size / 2.0
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


## Bu odanın havasının istediği giysiler: [[yuva, ad, kelime], ...]; görseli olmayan sayılmaz.
func gerekenler(oda: int) -> Array:
	var l: Array = []
	if ana.gok.kis_mi():
		if oda == BAHCE:
			l = KAR
	elif ana.gok.durum == "yagmur" and oda in ana.gok.ACIK_HAVA:
		l = YAGMUR
	return l.filter(func(g): return pitir.KOZMETIK.has(g[1]) and ResourceLoader.exists("res://gorseller/kozmetik/%s.png" % g[1]))


func eksikler(oda: int) -> Array:
	return gerekenler(oda).filter(func(g): return OyunDurumu.giyilen(g[0]) != g[1])


func _mesgul() -> bool:
	return ana.gecis or pitir.durum == pitir.Durum.UYKU or ana.gardrop.acik_mi() or ana.album.acik_mi() or ana._oyun_acik()


func _process(delta: float) -> void:
	if ana == null:
		return
	if ana.oda != son_oda or ana.gecis:
		son_oda = ana.oda
		bekleme = 1.4
		_gizle()
		return
	if bekleme >= 0.0 and not _mesgul():
		bekleme -= delta
		if bekleme < 0.0:
			odaya_girildi()
	if balon.visible:
		kalan -= delta
		balon.position = pitir.agiz_global() + BALON_KAYMA
		if kalan <= 0.0 or _mesgul():
			_gizle()


## Odaya girildikten biraz sonra: eksik varsa ürperir ve balon çıkar, tam giyinikse günde bir sevinir.
func odaya_girildi() -> void:
	var e := eksikler(ana.oda)
	if not e.is_empty():
		pitir.urper()
		Kelimeler.soyle((["soguk", "kar"][soz_sira % 2]) if ana.gok.kis_mi() else "yagmur", 0.2)
		soz_sira += 1
		_goster(e[0])
	elif not gerekenler(ana.oda).is_empty():
		var bugun := Time.get_date_string_from_system()
		if str(OyunDurumu.veri.get("giyin_gun", "")) != bugun:
			OyunDurumu.veri["giyin_gun"] = bugun
			OyunDurumu.kaydet()
			pitir.sevin("giyinme")


func _goster(g: Array) -> void:
	onerilen = g
	ikon.texture = load("res://gorseller/kozmetik/%s.png" % g[1])
	kalan = BALON_SN
	balon.position = pitir.agiz_global() + BALON_KAYMA
	balon.visible = true
	balon.scale = Vector2.ZERO
	var tw := balon.create_tween()
	tw.tween_property(balon, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("pop", 0.15, -6.0)


func _gizle() -> void:
	balon.visible = false
	onerilen = []


func _unhandled_input(event: InputEvent) -> void:
	if not balon.visible or ana == null or ana.gecis:
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p: Vector2 = get_canvas_transform().affine_inverse() * event.position
	if p.distance_to(balon.position) < BALON_BOY * 0.6:
		get_viewport().set_input_as_handled()
		giy()


## Balondaki giysiyi giyer; başka eksik varsa balon onu gösterir, yoksa Pıtır sevinir.
func giy() -> void:
	if onerilen.is_empty():
		return
	var g := onerilen
	var acik: Array = OyunDurumu.veri.get("kozmetik_acik", [])
	if g[1] not in acik:                       # hediye töreni olmadan gardroba girer
		acik.append(g[1])
		OyunDurumu.veri["kozmetik_acik"] = acik
	OyunDurumu.giy(g[0], g[1])
	SesYoneticisi.efekt("pop", 0.12)
	Kelimeler.soyle(g[2])
	pitir.kozmetik_degisti(g[0], true)
	var e := eksikler(ana.oda)
	if e.is_empty():
		_gizle()
		OyunDurumu.etkinlik_say("giyin")
		OyunDurumu.veri["giyin_gun"] = Time.get_date_string_from_system()
		get_tree().create_timer(1.0).timeout.connect(func():
			if pitir.durum != pitir.Durum.UYKU:
				pitir.sevin("giyinme"))
	else:
		_goster(e[0])
