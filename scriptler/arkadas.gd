extends CanvasLayer
## Pıtır'ın arkadaşı papağan: ekranın sağ üstünde dalında oturur, her odada oradadır.
## İki dil seçiliyken (Türkçe telefonda olağan durum) kelimenin Türkçesini Pıtır, İngilizcesini papağan söyler:
## çocuk iki dili iki ayrı karakterle eşler. Papağanın sesi aynı kaydın ince perdesidir (kelimeler.gd).
## Papağana dokununca son söylenen kelimeyi İngilizce bir kez daha söyler; söyleyecek kelime yoksa yalnız hoplar.
## Tek dil seçiliyken ya da kelimeler kapalıyken papağan görünmez. Soru sormaz, puan vermez.

const YER := Vector2(905, 430)            # sahne pikseli: dalın ortası
const BOY := 210.0
## Oda -> aşağı kayma: bahçede güneşin (gece ayın), ormanda baykuşun önünde durmasın.
const ODA_KAYMA := {3: 250.0, 5: 250.0}
const DOKU := "res://gorseller/arkadas/%s.png"

var ana
var govde: TextureButton
var dokular := {}
var konusuyor := false
var agiz := 0.0
var kayma := 0.0
var poz_sira := 0


func _ready() -> void:
	layer = 2
	add_to_group("canlilik")              # konfeti yağınca o da sevinir
	for ad in ["papagan", "papagan_konusuyor", "papagan_sevinc"]:
		dokular[ad] = load(DOKU % ad) if ResourceLoader.exists(DOKU % ad) else null
	govde = TextureButton.new()
	govde.texture_normal = dokular["papagan"]
	govde.ignore_texture_size = true
	govde.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	govde.size = Vector2(BOY, BOY)
	govde.position = YER - Vector2(BOY / 2.0, BOY * 0.72)
	govde.pivot_offset = Vector2(BOY / 2.0, BOY * 0.72)
	govde.pressed.connect(dokun)
	add_child(govde)
	Kelimeler.arkadas = self
	Kelimeler.arkadas_konusuyor.connect(_konusma)
	Ayarlar.degisti.connect(_gorunurluk)
	_gorunurluk()
	var tw := govde.create_tween().set_loops()          # dalında hafifçe sallanır
	tw.tween_property(govde, "rotation", 0.035, 1.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(govde, "rotation", -0.035, 1.6).set_trans(Tween.TRANS_SINE)


## İkinci dili papağan söyler mi: yalnız iki dil seçiliyken.
func aktif() -> bool:
	return Ayarlar.kelime_dili == "iki" and dokular["papagan"] != null


func _gorunurluk() -> void:
	govde.visible = aktif() and not (ana and ana.pitir.durum == ana.pitir.Durum.UYKU)


func _process(delta: float) -> void:
	var k: float = ODA_KAYMA.get(ana.oda, 0.0) if ana else 0.0
	if k != kayma:
		kayma = k
		govde.position.y = YER.y - BOY * 0.72 + kayma
	if ana and govde.visible != (aktif() and ana.pitir.durum != ana.pitir.Durum.UYKU):
		_gorunurluk()
	if not konusuyor:
		return
	agiz += delta
	if agiz >= 0.13:                       # gaga açılıp kapanır
		agiz = 0.0
		var acik: bool = govde.texture_normal == dokular["papagan"]
		govde.texture_normal = dokular["papagan_konusuyor"] if acik else dokular["papagan"]


func _konusma(acik: bool) -> void:
	konusuyor = acik
	agiz = 0.0
	if acik:
		govde.texture_normal = dokular["papagan_konusuyor"]
		_hopla()
	else:
		govde.texture_normal = dokular["papagan"]


func dokun() -> void:
	_hopla()
	if not Kelimeler.arkadas_tekrar():
		SesYoneticisi.efekt_ya("hayvan_kus", "pop", 0.15, -6.0)


func konfeti() -> void:
	poz_sira += 1
	var benim := poz_sira
	govde.texture_normal = dokular["papagan_sevinc"]
	_hopla()
	await get_tree().create_timer(1.8).timeout
	if benim == poz_sira and not konusuyor:
		govde.texture_normal = dokular["papagan"]


func _hopla() -> void:
	var y := YER.y - BOY * 0.72 + kayma
	var tw := govde.create_tween()
	tw.tween_property(govde, "position:y", y - 26.0, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(govde, "position:y", y, 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
