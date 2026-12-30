extends Node2D
## Küvetin suyu: Pıtır banyoya girince musluk akar, su dolar, dalgalanır ve üstünde köpükler yüzer.
## Musluğa dokununca yeniden akar ve suyun rengi değişir (mavi, pembe, yeşil, mor, sarı); rengin adı söylenir.
## Suya dokununca sıçrar. Arka yarısı Pıtır'ın arkasında, ön şeridi önünde çizilir: belden aşağısı suda görünür.
## Konumlar oda pikselidir (banyo.gd ile aynı).

const ORTA := Vector2(755, 939)            # küvetin içi
const YARI := Vector2(272, 33)
const MUSLUK := Vector2(921, 842)          # musluğun ağzı
const MUSLUK_ALANI := Rect2(890, 755, 150, 170)
const RENKLER := [["mavi", Color(0.42, 0.78, 0.98)], ["pembe", Color(1.0, 0.62, 0.8)], ["yesil", Color(0.52, 0.88, 0.58)],
	["mor", Color(0.74, 0.58, 0.96)], ["sari", Color(1.0, 0.87, 0.4)]]

var on: Node2D                             # Pıtır'ın önündeki şerit
var kat: Node2D                            # sıçrayan damlalar
var damlalar: Array = []                   # {"p", "v", "t", "r"}
var doluluk := 0.0
var hedef := 0.0
var renk: Color = RENKLER[0][1]
var renk_no := 0
var akan := 0.0                            # musluğun akacağı süre
var zaman := 0.0
var calkanti := 0.0                        # sıçramadan sonra dalga büyür, durulur


func _ready() -> void:
	on = Node2D.new()
	on.z_index = 2
	on.draw.connect(_on_ciz)
	add_child(on)
	kat = Node2D.new()
	kat.z_index = 4
	kat.draw.connect(_damlalari_ciz)
	add_child(kat)


func doldur() -> void:
	hedef = 1.0
	akan = 1.8
	SesYoneticisi.efekt("sulama", 0.05, -5.0)


func bosalt() -> void:
	hedef = 0.0
	akan = 0.0


func _process(delta: float) -> void:
	if doluluk <= 0.0 and hedef <= 0.0 and akan <= 0.0 and damlalar.is_empty():
		return
	for d in damlalar:
		d["t"] += delta
	damlalar = damlalar.filter(func(d): return d["t"] < 0.75)
	kat.queue_redraw()
	zaman += delta
	akan = maxf(0.0, akan - delta)
	calkanti = maxf(0.0, calkanti - delta * 0.8)
	doluluk = move_toward(doluluk, hedef, delta * (0.8 if hedef > 0.0 else 1.6))
	queue_redraw()
	on.queue_redraw()


func _dalga(x: float) -> float:
	return sin(x * 0.045 + zaman * 2.4) * (3.0 + 9.0 * calkanti) + sin(x * 0.1 - zaman * 3.1) * (1.5 + 4.0 * calkanti)


## Küvetin içini dolduran su; doluluk azken dipte dar bir göl gibidir.
func _draw() -> void:
	if doluluk > 0.0:
		var orta := ORTA + Vector2(0, (1.0 - doluluk) * 16.0)
		var yari := YARI * Vector2(lerpf(0.55, 1.0, doluluk), lerpf(0.35, 1.0, doluluk))
		var n := PackedVector2Array()
		for i in 48:
			var a := TAU * i / 48.0
			var x := cos(a) * yari.x
			n.append(orta + Vector2(x, sin(a) * yari.y + _dalga(x) * 0.5 * doluluk * maxf(0.0, -sin(a))))
		draw_colored_polygon(n, renk)
		for i in 5:                              # açık renkli dalga çizgileri
			var y := -0.6 + 0.3 * i
			var yarim := sqrt(1.0 - y * y) * yari.x * 0.8
			var bas := fmod(zaman * 28.0 + i * 170.0, yarim * 1.4) - yarim
			var c := PackedVector2Array()
			for k in 9:
				var x := bas + k * 13.0
				c.append(orta + Vector2(x, y * yari.y + sin(k * 0.8 + zaman * 3.0) * 3.0))
			draw_polyline(c, Color(1, 1, 1, 0.55), 4.0, true)
	if akan > 0.0:                             # musluktan akan su
		var alt := ORTA.y - 4.0
		var gen := 11.0 + sin(zaman * 24.0) * 1.5
		draw_line(MUSLUK, Vector2(MUSLUK.x, alt), renk.darkened(0.12), gen + 6.0, true)
		draw_line(MUSLUK, Vector2(MUSLUK.x, alt), renk.lightened(0.45), gen, true)
		for i in 5:
			var f := fmod(zaman * 2.2 + i * 0.2, 1.0)
			draw_circle(Vector2(MUSLUK.x + (i - 2) * 20.0 * f, alt - sin(f * PI) * 24.0), 6.0 * (1.0 - f) + 2.0, renk.lightened(0.5))


## Öndeki şerit: üst kenarı dalgalı, altı küvetin ön yüzünün arkasında kalır.
func _on_ciz() -> void:
	if doluluk < 0.6:
		return
	var a := (doluluk - 0.6) / 0.4
	var n := PackedVector2Array()
	var ust := PackedVector2Array()
	for i in 37:
		var x := lerpf(-YARI.x * 0.985, YARI.x * 0.985, i / 36.0)
		var kavis := sqrt(maxf(0.0, 1.0 - pow(x / YARI.x, 2.0)))
		ust.append(ORTA + Vector2(x, 3.0 + _dalga(x + 60.0) * kavis))
	n.append_array(ust)
	for i in 37:
		var x := lerpf(YARI.x * 0.985, -YARI.x * 0.985, i / 36.0)
		n.append(ORTA + Vector2(x, 4.0 + sqrt(maxf(0.0, 1.0 - pow(x / YARI.x, 2.0))) * (YARI.y + 6.0) + 12.0 * sqrt(maxf(0.0, 1.0 - pow(x / YARI.x, 2.0)))))
	on.draw_colored_polygon(n, Color(renk, 0.88 * a))
	on.draw_polyline(ust, Color(1, 1, 1, 0.8 * a), 5.0, true)
	for i in 9:                                # yüzen köpükler
		var x := -230.0 + i * 57.0 + sin(zaman * 0.7 + i) * 10.0
		var r := 9.0 + 5.0 * (i % 3)
		var y := ORTA + Vector2(x, _dalga(x + 60.0) + 2.0)
		on.draw_circle(y, r, Color(1, 1, 1, 0.85 * a))
		on.draw_circle(y + Vector2(-r * 0.3, -r * 0.3), r * 0.28, Color(renk.lightened(0.3), a))


## Sıçrama: x (oda pikseli) çevresinden damlalar fırlar, su çalkalanır.
func sicrat(x: float, adet: int = 14) -> void:
	calkanti = 1.0
	for i in adet:
		damlalar.append({"p": Vector2(x + randf_range(-90, 90), ORTA.y), "v": Vector2(randf_range(-260, 260), randf_range(-620, -300)),
			"t": 0.0, "r": randf_range(7.0, 15.0)})


func _damlalari_ciz() -> void:
	for d in damlalar:
		var p: Vector2 = d["p"] + d["v"] * d["t"] + Vector2(0, 900.0) * d["t"] * d["t"]
		var a := 1.0 - smoothstep(0.55, 0.75, float(d["t"]))
		kat.draw_circle(p, d["r"] + 3.0, Color(renk.darkened(0.3), a))
		kat.draw_circle(p, d["r"], Color(renk.lightened(0.25), a))
		kat.draw_circle(p - Vector2(d["r"], d["r"]) * 0.3, d["r"] * 0.3, Color(1, 1, 1, a))


func musluga_dokun() -> void:
	renk_no = (renk_no + 1) % RENKLER.size()
	create_tween().tween_property(self, "renk", RENKLER[renk_no][1], 1.0)
	akan = 2.2
	calkanti = 0.6
	SesYoneticisi.efekt("sulama", 0.05, -5.0)
	Kelimeler.soyle(RENKLER[renk_no][0], 0.5)


## Dokunuş suda ya da muslukta mı; öyleyse işler ve true döner.
func dokun(p: Vector2) -> bool:
	if hedef <= 0.0:
		return false
	if MUSLUK_ALANI.has_point(p):
		musluga_dokun()
		return true
	if absf(p.x - ORTA.x) < YARI.x and absf(p.y - ORTA.y) < YARI.y + 12.0:
		sicrat(p.x, 8)
		SesYoneticisi.efekt("su", 0.2, -5.0)
		Kelimeler.soyle("su", 0.5)
		return true
	return false
