extends Node2D
## Keşif parıltısı: odalarda dokununca bir şey olan ama kendini belli etmeyen yerler (lamba, ayna, güneş, denizaltı...)
## ilk dokunuşa kadar arada bir ışıldar. Dokunulan yer kayıtta "kesif" listesine girer ve bir daha ışıldamaz.
## Odada aynı anda tek yer ışıldar. Pıtır uyurken, oyun ve pencere açıkken görünmez. Dokunuşu kesmez.

## oda sırası: [[ad, oda pikseli], ...] önce ışıldayacak olan önde
const YERLER := {
	0: [["disko", Vector2(540, 150)], ["yatak", Vector2(110, 990)]],
	2: [["ayna", Vector2(227, 600)]],
	3: [["fiskiye", Vector2(545, 850)], ["karahindiba", Vector2(1000, 1020)]],
	5: [["ates_bocegi", Vector2(735, 285)]],
	6: [["dalis", Vector2(400, 750)]],
	7: [["isik", Vector2(940, 760)]],
}
const YARICAP := 130.0
const BEKLE_SN := 3.5

var ana
var guc := 0.0
var durgun := 0.0
var zaman := 0.0
var simdi: Array = []


func _ready() -> void:
	z_index = 6


func siradaki(oda: int) -> Array:
	var l: Array = OyunDurumu.veri.get("kesif", [])
	for y in YERLER.get(oda, []):
		if not l.has(y[0]):
			return y
	return []


func _uygun() -> bool:
	return not ana.gecis and not ana.pitir.dinleme_engeli and ana.pitir.durum != ana.pitir.Durum.UYKU \
		and not ana.disko.acik and not ana.odalar[5].bocekler.acik


func _process(delta: float) -> void:
	var uygun := _uygun()
	durgun = durgun + delta if uygun else 0.0
	var hedef: Array = siradaki(ana.oda) if durgun > BEKLE_SN else []
	if hedef != simdi and guc <= 0.0:
		simdi = hedef
	guc = move_toward(guc, 1.0 if hedef == simdi and not simdi.is_empty() else 0.0, delta * 2.0)
	if simdi.is_empty():
		return
	zaman += delta
	position = Vector2(1080.0 * ana.oda, 0) + simdi[1]
	queue_redraw()


func _draw() -> void:
	if guc <= 0.0:
		return
	for i in 5:
		var t := fposmod(zaman * 0.55 + i * 0.2, 1.0)
		var p := Vector2.from_angle(i * 2.6 + floorf(zaman * 0.55 + i * 0.2) * 1.3) * (45.0 + 13.0 * i)
		var b := sin(t * PI) * (42.0 + 6.0 * (i % 3)) * guc
		if b < 1.0:
			continue
		for k in [[1.5, Color(0.93, 0.45, 0.1, 0.9)], [1.0, Color(1, 1, 0.92)]]:
			var n := PackedVector2Array()
			for a in 8:
				n.append(p + Vector2.from_angle(a * PI / 4.0) * b * k[0] * (1.0 if a % 2 == 0 else 0.26))
			draw_colored_polygon(n, k[1])


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and _uygun():
		dokunuldu(get_canvas_transform().affine_inverse() * event.position - Vector2(1080.0 * ana.oda, 0))


## p: oda pikseli. Yakınındaki yer artık biliniyor.
func dokunuldu(p: Vector2) -> void:
	for y in YERLER.get(ana.oda, []):
		var l: Array = OyunDurumu.veri.get("kesif", [])
		if p.distance_to(y[1]) < YARICAP and not l.has(y[0]):
			OyunDurumu.veri["kesif"] = l + [y[0]]
			OyunDurumu.kaydet()
