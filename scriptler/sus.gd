extends Node2D
## Yatak odasının süsleri: dükkândan alınanlar odada kalır (kayıtta "susler").
## Her süsün yeri sabittir; Pıtır'ın, yatağın ve düğmelerin önünü kapatmayacak biçimde seçildi.
## Yeni süs: resmi gorseller/sus/<ad>.png, buraya yeri, dukkan.gd RAFLAR'a fiyatı.

## ad: [ortası (oda pikseli), genişliği]
const YERLER := {
	"flama": [Vector2(765, 395), 600.0],
	"isik_zinciri": [Vector2(246, 470), 410.0],
	"ayi": [Vector2(150, 1035), 220.0],
	"mobil": [Vector2(850, 150), 210.0],
}


func _ready() -> void:
	OyunDurumu.sus_alindi.connect(func(_ad): kur())
	OyunDurumu.sifirlandi.connect(kur)
	kur()


func kur() -> void:
	for c in get_children():
		c.queue_free()
	for ad in OyunDurumu.veri.get("susler", []):
		var yol := "res://gorseller/sus/%s.png" % ad
		if not YERLER.has(ad) or not ResourceLoader.exists(yol):
			continue
		var s := Sprite2D.new()
		s.name = ad
		s.texture = load(yol)
		s.position = YERLER[ad][0]
		s.scale = Vector2.ONE * float(YERLER[ad][1]) / s.texture.get_width()
		add_child(s)
		if ad == "mobil":                         # hafifçe salınır
			s.offset = Vector2(0, s.texture.get_height() / 2.0)
			s.position.y -= s.texture.get_height() * s.scale.y / 2.0
			var tw := s.create_tween().set_loops()
			tw.tween_property(s, "rotation", 0.05, 1.6).set_trans(Tween.TRANS_SINE)
			tw.tween_property(s, "rotation", -0.05, 1.6).set_trans(Tween.TRANS_SINE)
