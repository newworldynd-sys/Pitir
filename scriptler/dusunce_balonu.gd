extends Node2D
## Düşünce balonu: Pıtır'ın başının üstünde beliren, içinde tek bir resim duran yuvarlak balon.
## Sözsüz öneri dilidir (giyin.gd: giysi, rutin.gd: günün işi). Dokunmayı sahibi dinler.

const BOY := 190.0
const KAYMA := Vector2(0, -545)            # Pıtır'ın ağzından balonun ortasına: kulakların üstü
const CIZGI := Color(0.31, 0.11, 0.02)

var ikon: TextureRect


func _ready() -> void:
	visible = false
	for d in [[Vector2(-70, 150), 26.0], [Vector2(-40, 108), 40.0]]:      # kuyruk
		add_child(_daire(d[0], d[1]))
	add_child(_daire(Vector2.ZERO, BOY))
	ikon = TextureRect.new()
	ikon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ikon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ikon.size = Vector2.ONE * BOY * 0.78
	ikon.position = -ikon.size / 2.0
	ikon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ikon)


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


func goster(doku: Texture2D, pitir) -> void:
	ikon.texture = doku
	izle(pitir)
	visible = true
	scale = Vector2.ZERO
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("pop", 0.15, -6.0)


func izle(pitir) -> void:
	position = pitir.agiz_global() + KAYMA


## p: dünya pikseli.
func isabet(p: Vector2) -> bool:
	return visible and p.distance_to(position) < BOY * 0.6
