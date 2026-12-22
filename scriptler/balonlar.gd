extends Node2D
## Balonlar: balon düğmesine basılı tut = Pıtır'la birlikte şişir, bırak = tavana süzülür ve odada kalır.
## Kısa dokunuş da kendiliğinden bir balon şişirir. Düğme, sıradaki balonun rengini ve şeklini gösterir.
## Balon çok şişince patlamaz, kendiliğinden bırakılır. Uçan balona dokununca patlar (çocuğun seçimi).
## Yatak odası görselinin çocuğudur: gece onunla birlikte kararır.

signal balon_uctu

@export var pitir_yolu: NodePath
const SEKILLER := ["yuvarlak", "kalp", "yildiz"]
const SEKIL_ADI := ["daire", "kalp", "yildiz"]                                # kelimeler.gd anahtarları
const RENK_ADI := ["kirmizi", "mavi", "sari", "yesil", "mor", "turuncu"]       # RENKLER ile aynı sırada
const RENKLER := [Color("#ff8f8f"), Color("#8fc4f5"), Color("#ffd95a"), Color("#8fd9b6"), Color("#c9a4f0"), Color("#ffb37a")]
const EN_COK := 10
const EN_KUCUK := 0.45
const EN_BUYUK := 0.95
const SISME_HIZI := 0.38

var pitir
var balonlar: Array[Dictionary] = []     # {"dugum", "x", "y", "renk", "sekil", "boy", "faz", "ucuyor"}
var sisen: Node2D
var sisen_boy := 0.0
var basili := false
var oto_boy := 0.0
var renk := 0                            # sıradaki balonun rengi ve şekli
var sekil := 0
var elle_secildi := false                # çocuk seçtiyse sıra kendiliğinden ilerlemez
var ses_sayac := 0.0


var _pat_sayi := 0
var _pat_an := -100.0


func _ready() -> void:
	pitir = get_node(pitir_yolu)
	pitir.duraklatildi.connect(birak)
	OyunDurumu.sifirlandi.connect(_yukle)
	_yukle()


func _yukle() -> void:
	for b in balonlar:
		b["dugum"].queue_free()
	balonlar.clear()
	for k in OyunDurumu.veri.get("balonlar", []):
		var d := _balon_yap(int(k["renk"]), int(k["sekil"]))
		d.scale = Vector2.ONE * float(k["boy"])
		d.position = Vector2(k["x"], k["y"])
		add_child(d)
		balonlar.append({"dugum": d, "x": float(k["x"]), "y": float(k["y"]), "renk": int(k["renk"]), "sekil": int(k["sekil"]),
			"boy": float(k["boy"]), "faz": randf() * TAU, "ucuyor": false})
	renk = balonlar.size() % RENKLER.size()
	sekil = balonlar.size() % SEKILLER.size()
	elle_secildi = false


func _kaydet() -> void:
	var l := []
	for b in balonlar:
		l.append({"x": b["x"], "y": b["y"], "renk": b["renk"], "sekil": b["sekil"], "boy": b["boy"]})
	OyunDurumu.veri["balonlar"] = l
	OyunDurumu.kaydet()


func siradaki() -> Array:
	return [SEKILLER[sekil], RENKLER[renk]]


## Çocuk şekil ya da renk seçti (-1: o özellik değişmez).
func sec(yeni_sekil: int, yeni_renk: int) -> void:
	if yeni_sekil >= 0:
		sekil = yeni_sekil
	if yeni_renk >= 0:
		renk = yeni_renk
	elle_secildi = true


func _balon_yap(renk: int, sekil: int) -> Node2D:
	var n := Node2D.new()                 # orijin: balonun düğümü
	var ip := Line2D.new()
	ip.points = PackedVector2Array([Vector2.ZERO, Vector2(8, 60), Vector2(-6, 120), Vector2(4, 180)])
	ip.width = 5
	ip.default_color = Color(0.31, 0.11, 0.02, 0.8)
	n.add_child(ip)
	for parca in ["dolgu", "cizgi"]:
		var s := Sprite2D.new()
		s.texture = load("res://gorseller/balon/%s_%s.png" % [SEKILLER[posmod(sekil, 3)], parca])
		s.offset = Vector2(0, -102)
		if parca == "dolgu":
			s.modulate = RENKLER[posmod(renk, RENKLER.size())]
		n.add_child(s)
	return n


# --------------------------------------------------------------------- şişirme

func bas() -> void:
	if sisen or pitir.durum == pitir.Durum.UYKU:
		return
	basili = true
	oto_boy = 0.0
	sisen = _balon_yap(renk, sekil)
	sisen.set_meta("renk", renk)
	sisen.set_meta("sekil", sekil)
	sisen_boy = 0.15
	sisen.scale = Vector2.ONE * sisen_boy
	sisen.z_index = 6                     # Pıtır'ın önünde
	sisen.position = to_local(pitir.agiz_global()) + Vector2(150, 20)
	add_child(sisen)
	ses_sayac = 0.0


## Düğme bırakıldı. Kısa dokunuşta balon kendi kendine orta boya kadar şişer.
func birak() -> void:
	basili = false
	if sisen and sisen_boy < EN_KUCUK:
		oto_boy = randf_range(0.6, 0.75)


func _process(delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for b in balonlar:
		if not b["ucuyor"]:
			b["dugum"].position = Vector2(b["x"] + sin(t * 0.7 + b["faz"]) * 14.0, b["y"] + sin(t * 1.1 + b["faz"]) * 10.0)
			b["dugum"].rotation = sin(t * 0.7 + b["faz"]) * 0.05
	if sisen == null:
		return
	if basili or sisen_boy < oto_boy:
		sisen_boy = minf(sisen_boy + SISME_HIZI * delta, EN_BUYUK)
		sisen.scale = Vector2.ONE * sisen_boy * (1.0 + sin(t * 18.0) * 0.015)
		ses_sayac -= delta
		if ses_sayac <= 0.0:
			ses_sayac = 0.55
			SesYoneticisi.efekt("ruzgar", 0.1, -8.0)
			pitir.etkinlik_pozu(pitir.kare("sasirma", pitir.konusuyor_tex), 0.9)
		if sisen_boy >= EN_BUYUK:
			_ucur()
	else:
		_ucur()


func _ucur() -> void:
	basili = false
	var d := sisen
	sisen = null
	d.z_index = 0
	SesYoneticisi.efekt("boing", 0.15, -4.0)
	pitir.ilgilen()
	OyunDurumu.etkinlik_say("balon")
	var dolu := balonlar.size() >= EN_COK
	var x := randf_range(130.0, 950.0)
	var en_uzak := -1.0
	for i in 12:                          # öbür balonlardan en uzak yeri seç
		var aday := randf_range(130.0, 950.0)
		var yakin := 1e9
		for b in balonlar:
			yakin = minf(yakin, absf(b["x"] - aday))
		if yakin > en_uzak:
			en_uzak = yakin
			x = aday
	var y := -500.0 if dolu else randf_range(330.0, 480.0)
	var tw := d.create_tween().set_parallel()
	tw.tween_property(d, "position", Vector2(x, y), 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(d, "rotation", 0.0, 0.4)
	if dolu:                              # oda dolu: bu balon gökyüzüne uçar, eskiler yerinde kalır
		tw.chain().tween_callback(d.queue_free)
	else:
		var b := {"dugum": d, "x": x, "y": y, "renk": d.get_meta("renk"), "sekil": d.get_meta("sekil"),
			"boy": sisen_boy, "faz": 0.0, "ucuyor": true}
		balonlar.append(b)
		tw.chain().tween_callback(func():
			b["faz"] = -Time.get_ticks_msec() / 1000.0 * 0.7
			b["ucuyor"] = false)
		_kaydet()
	if not elle_secildi:
		renk = (renk + 1) % RENKLER.size()
		sekil = (sekil + 1) % SEKILLER.size()
	Kelimeler.soyle("balon")
	balon_uctu.emit()


# --------------------------------------------------------------------- patlatma

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p := to_local(get_canvas_transform().affine_inverse() * event.position)
	for i in range(balonlar.size() - 1, -1, -1):
		var b := balonlar[i]
		var d: Node2D = b["dugum"]
		if p.distance_to(d.position + Vector2(0, -130) * b["boy"]) < 125.0 * b["boy"]:
			get_viewport().set_input_as_handled()
			balonlar.remove_at(i)
			_konfeti(d.position + Vector2(0, -130) * b["boy"], RENKLER[b["renk"]])
			d.queue_free()
			SesYoneticisi.efekt("pop", 0.2)
			var an := Time.get_ticks_msec() / 1000.0     # art arda patlatılanlar sayılır
			_pat_sayi = _pat_sayi + 1 if an - _pat_an < 6.0 else 1
			_pat_an = an
			Kelimeler.say(_pat_sayi)
			_kaydet()
			if pitir.durum != pitir.Durum.UYKU and pitir.durum != pitir.Durum.OYUN:
				pitir.sasir()
			return


func _konfeti(yer: Vector2, renk: Color) -> void:
	for i in 10:
		var s := Sprite2D.new()
		s.texture = load("res://gorseller/efektler/kirinti.png")
		s.modulate = renk.lightened(randf() * 0.4)
		s.scale = Vector2.ONE * randf_range(0.25, 0.45)
		s.position = yer
		add_child(s)
		var hedef := yer + Vector2.from_angle(randf() * TAU) * randf_range(80, 210) + Vector2(0, 90)
		var tw := s.create_tween().set_parallel()
		tw.tween_property(s, "position", hedef, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(s, "rotation", randf_range(-4, 4), 0.6)
		tw.tween_property(s, "modulate:a", 0.0, 0.25).set_delay(0.35)
		tw.chain().tween_callback(s.queue_free)
