extends Node2D
## Dans partisi: yatak odasının lambasına dokununca disko topu iner, renkli ışıklar ağır ağır döner, Pıtır dans eder.
## Pıtır'a dokununca döner ya da zıplar; lambaya bir daha dokununca parti biter. Işıklar hiç yanıp sönmez (göz yormaz),
## "az hareket" ayarında daha yavaş döner. Pıtır'ın dansı pitir.gd'deki oyun durumundadır. Konumlar oda pikselidir.

const LAMBA := Rect2(395, 0, 290, 225)
const TOP_YERI := Vector2(540, 400)
const TOP_BOY := 230.0
const PITIR_ALANI := Rect2(300, 850, 480, 790)
const SURE := 24.0
const VURUS := 60.0 / 124.0                # muzik_oyun.ogg temposu
const RENKLER := [Color(1.0, 0.35, 0.45), Color(1.0, 0.75, 0.2), Color(0.4, 0.9, 0.45), Color(0.3, 0.7, 1.0), Color(0.75, 0.45, 1.0), Color(1.0, 0.5, 0.85)]

var ana
var pitir
var top: Sprite2D
var isik: Node2D                           # karartma ve ışık benekleri; Pıtır'ın arkasında
var acik := false
var kalan := 0.0
var guc := 0.0
var zaman := 0.0
var vurus := 0.0
var adim := 0
var istek := ""


func _ready() -> void:
	isik = Node2D.new()
	isik.draw.connect(_isik_ciz)
	add_child(isik)
	top = Sprite2D.new()
	top.texture = load("res://gorseller/duygu/disko_topu.png")
	top.scale = Vector2.ONE * TOP_BOY / top.texture.get_width()
	top.visible = false
	add_child(top)


func dokun() -> void:
	if acik:
		bitir()
	elif pitir.durum == pitir.Durum.DINLIYOR or pitir.durum == pitir.Durum.TEPKI:
		basla()


func basla() -> void:
	if acik or ana.hareket.calisiyor or not pitir.oyun_basla():
		return
	acik = true
	kalan = SURE
	vurus = 0.7
	adim = 0
	istek = ""
	SesYoneticisi.efekt("isik", 0.0, -3.0)
	SesYoneticisi.muzik("muzik_oyun", 0.4)
	Kelimeler.soyle("isik", 0.2)


## Süre doldu ya da çocuk kapattı; Pıtır başka işe geçtiyse yalnız ışıklar söner.
func bitir() -> void:
	if not acik:
		return
	acik = false
	if pitir.durum != pitir.Durum.UYKU:
		SesYoneticisi.muzik("muzik_ana", 0.8)
	pitir.oyun_bitir()


func _process(delta: float) -> void:
	if not acik and guc <= 0.0:
		return
	zaman += delta * (0.4 if Ayarlar.az_hareket else 1.0)
	guc = move_toward(guc, 1.0 if acik else 0.0, delta * 1.4)
	var y := lerpf(-200.0, TOP_YERI.y, ease(guc, 0.35))
	top.position = Vector2(TOP_YERI.x, y)
	top.rotation = 0.08 * sin(zaman * 1.5)
	top.visible = guc > 0.0
	isik.queue_redraw()
	queue_redraw()
	if not acik:
		return
	if ana.hareket.calisiyor:                  # "Hareket" düğmesine basıldı: müzik ve Pıtır artık onun
		acik = false
		return
	if ana.oda != 0 or ana.gecis or pitir.durum != pitir.Durum.OYUN or ana._oyun_acik() or ana.menu_acik:
		bitir()
		return
	kalan -= delta
	if kalan <= 0.0:
		bitir()
		get_tree().call_group("canlilik", "konfeti")
		pitir.sevin("disko")
		OyunDurumu.etkinlik_say("disko")
		return
	vurus -= delta
	if vurus <= 0.0:
		vurus += VURUS * 2.0
		pitir.hareket_yap(istek if istek != "" else ("dans" if adim % 8 != 7 else "don"), VURUS * 2.0, adim)
		istek = ""
		adim += 1


func _draw() -> void:                       # topun ipi
	if guc > 0.0:
		draw_line(Vector2(TOP_YERI.x, -900), top.position, Color(0.31, 0.11, 0.02), 7.0)


func _isik_ciz() -> void:
	if guc <= 0.0:
		return
	isik.draw_rect(Rect2(0, -900, 1080, 3720), Color(0.16, 0.08, 0.36, 0.55 * guc))
	for i in 6:                                # toptan inen ışık huzmeleri
		var a := PI / 2.0 + sin(zaman * 0.5 + i * TAU / 6.0) * 1.05
		var r: Color = RENKLER[i]
		var u := 1700.0
		var n := PackedVector2Array([top.position, top.position + Vector2.from_angle(a - 0.09) * u, top.position + Vector2.from_angle(a + 0.09) * u])
		isik.draw_polygon(n, PackedColorArray([Color(r, 0.5 * guc), Color(r, 0.0), Color(r, 0.0)]))
	for i in 26:                               # duvarda ve yerde gezen benekler
		var a := i * 2.399 + zaman * 0.32
		var u := 210.0 + 27.0 * i
		var p := TOP_YERI + Vector2(cos(a) * u, 330.0 + sin(a) * u * 0.95)
		var b := 22.0 + 6.0 * (i % 4)
		var r: Color = RENKLER[i % 6]
		if p.x > -40.0 and p.x < 1120.0:
			isik.draw_circle(p, b * 1.5, Color(r, 0.28 * guc))
			isik.draw_circle(p, b, Color(r.lightened(0.25), 0.6 * guc))


func _unhandled_input(event: InputEvent) -> void:
	if ana.oda != 0 or ana.gecis or not _basildi(event):
		return
	if LAMBA.has_point(_yer(event)) and pitir.durum != pitir.Durum.UYKU:
		get_viewport().set_input_as_handled()
		dokun()


## Parti sürerken Pıtır'a dokunuş partiyi bozmaz: sıradaki hareketi değiştirir.
func _input(event: InputEvent) -> void:
	if acik and _basildi(event) and not pitir.dinleme_engeli and PITIR_ALANI.has_point(_yer(event)):
		get_viewport().set_input_as_handled()
		coss()


func coss() -> void:
	istek = "zipla" if istek != "zipla" and randf() < 0.5 else "don"
	kalan = maxf(kalan, 8.0)
	SesYoneticisi.efekt("kikirdama", 0.1, -3.0)


func _basildi(event: InputEvent) -> bool:
	return event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT


func _yer(event: InputEvent) -> Vector2:
	return to_local(get_canvas_transform().affine_inverse() * event.position)
