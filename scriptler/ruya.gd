extends Node2D
## Rüya: Pıtır uyuyunca başının üstünde bir rüya balonu belirir ve bugün duyulan kelimelerden
## en çok üçünün resmi sırayla geçer. Balona dokununca Pıtır uyanmaz; resmin adı söylenir ve
## sıradaki resim gelir. Dokunulmazsa resimler kendiliğinden döner. Gün sonu sakin bir tekrardır:
## öğrenilen şey görünür olur. Bugün resimli bir kelime duyulmadıysa rüya çıkmaz.

const R := preload("res://scriptler/kelime_resmi.gd")
const ADET := 3
const ILK_BEKLEME := 3.5
const RESIM_SN := 7.0

var ana
var pitir
var balon: Node2D
var liste: Array = []             # bu uykunun rüya kelimeleri
var no := 0
var gorulen := {}                 # dokunulanlar
var bekleme := -1.0               # sıradaki resme kalan süre (-1: rüya yok)
var kalan := 0.0


func _ready() -> void:
	z_index = 8
	balon = preload("res://scriptler/dusunce_balonu.gd").new()
	add_child(balon)


## Bugün duyulan, resmi olan kelimeler; en son duyulan başta.
func adaylar() -> Array:
	var b: Dictionary = OyunDurumu.veri.get("bugun", {})
	if b.get("gun", "") != Time.get_date_string_from_system():
		return []
	var l: Array = b.get("kelimeler", []).filter(func(a): return _doku_yolu(a) != "")
	l.reverse()
	return l.slice(0, ADET)


func _doku_yolu(a: String) -> String:
	var yol := "res://gorseller/%s.png" % str(R.NESNE.get(a, R.ALBUM_EK.get(a, "")))
	return yol if (R.NESNE.has(a) or R.ALBUM_EK.has(a)) and ResourceLoader.exists(yol) else ""


func basla() -> void:
	liste = adaylar()
	no = 0
	gorulen.clear()
	balon.visible = false
	bekleme = ILK_BEKLEME if not liste.is_empty() else -1.0


func bitir() -> void:
	balon.visible = false
	bekleme = -1.0
	liste = []


func _process(delta: float) -> void:
	if pitir == null or liste.is_empty():
		return
	if pitir.durum != pitir.Durum.UYKU:
		bitir()
		return
	if bekleme >= 0.0:
		bekleme -= delta
		if bekleme < 0.0:
			_goster()
	if balon.visible:
		balon.izle(pitir)
		kalan -= delta
		if kalan <= 0.0:                      # dokunulmadı: sıradaki resim
			_sonraki(1.2)


func _goster() -> void:
	balon.goster(load(_doku_yolu(liste[no])), pitir)
	kalan = RESIM_SN


func _sonraki(ara: float) -> void:
	balon.visible = false
	no = (no + 1) % liste.size()
	bekleme = ara


func _unhandled_input(event: InputEvent) -> void:
	if not balon.visible:
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p: Vector2 = get_canvas_transform().affine_inverse() * event.position
	if balon.isabet(p):
		get_viewport().set_input_as_handled()
		dokun()


## Balondaki resmin adı söylenir, sıradaki gelir. Hepsi görülünce rüya biter.
func dokun() -> void:
	if not balon.visible:
		return
	var a: String = liste[no]
	SesYoneticisi.efekt("pop", 0.12, -8.0)
	var sn: float = Kelimeler.hemen(a)
	gorulen[a] = true
	if gorulen.size() >= liste.size():
		OyunDurumu.etkinlik_say("ruya")
		balon.visible = false
		bekleme = -1.0
		liste = []
		return
	_sonraki(maxf(sn, 0.6) + 0.5)
