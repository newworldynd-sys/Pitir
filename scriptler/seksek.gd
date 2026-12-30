extends "res://scriptler/oyun_tabani.gd"
## "Seksek": derenin üstünde rakamlı taşlar durur. Çocuk taşlara sırayla dokunur (1, 2, 3, ...);
## Pıtır taştan taşa zıplar ve her sayıyı söyler. Yanlış taşa dokununca taş sallanır, sıradaki taş
## zıplayarak kendini gösterir. İlk setlerde taşlar yol gibi dizilidir; sonra karışır, taş sayısı artar
## (5 → 7 → 10) ve setin son turu geriye doğru sayılır. Üç tur bir settir.

const TAS := 190.0
const BASLANGIC := Vector2(440, 1480)

var taslar: Array[Button] = []
var dizi: Array = []                   # basılacak sayılar, sırayla
var siradaki := 0
var geri := false
var yanildi := false


func _init() -> void:
	etkinlik = "seksek"
	set_turu = 3
	zemin_rengi = Color(0.62, 0.86, 0.96)
	pitir_boy = 200.0
	pitir_yeri = BASLANGIC


func _dugme_ikonu() -> void:
	var yerler := [Vector2(14, 62), Vector2(46, 24), Vector2(74, 64)]
	for i in 3:
		var t := _panel(yerler[i], Vector2(40, 40), Color(0.84, 0.84, 0.8), 20, 4)
		var e := _etiket(str(i + 1), 26)
		e.size = Vector2(40, 40)
		t.add_child(e)
		dugme.add_child(t)


func _kuruldu() -> void:
	pitir_resmi.z_index = 2
	pitir_resmi.pivot_offset = Vector2(pitir_boy / 2.0, pitir_boy)
	var kiyi := ColorRect.new()                  # çimenli kıyı
	kiyi.color = Color(0.56, 0.82, 0.46)
	kiyi.position = Vector2(-TASMA.x, 1590)
	kiyi.size = Vector2(SAHNE.x + TASMA.x * 2.0, 1400)
	kiyi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(kiyi)
	kok.move_child(kiyi, 1)
	_dalgalar(kok.get_child(0), [Vector2(420, 300), Vector2(60, 420), Vector2(860, 520), Vector2(470, 760), Vector2(80, 900),
			Vector2(850, 1010), Vector2(430, 1220), Vector2(60, 1400)].map(func(v): return v + TASMA))


func adet() -> int:
	return 5 if biten_set() < 2 else 7 if biten_set() < 4 else 10


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	yanildi = false
	_temizle()
	taslar.clear()
	siradaki = 0
	var n := adet()
	geri = biten_set() >= 1 and tur_no == set_turu - 1
	dizi = range(1, n + 1)
	if geri:
		dizi.reverse()
	var yerlesim: Array = dizi.duplicate()        # yol boyunca hangi taşta hangi sayı var
	if biten_set() >= 2:
		yerlesim.shuffle()
	for i in n:
		var e := _etiket(str(yerlesim[i]), 120)
		e.size = Vector2(TAS, TAS)
		var k := _kart(e, str(yerlesim[i]), Vector2(TAS, TAS), _secildi)
		var st := _stil(Color(0.86, 0.86, 0.82), int(TAS / 2.0), 7)
		for a in ["normal", "hover", "pressed", "focus", "disabled"]:
			k.add_theme_stylebox_override(a, st)
		k.position = Vector2((300.0 if i % 2 == 0 else 780.0) + randf_range(-70.0, 70.0) - TAS / 2.0,
				1290.0 - i * (940.0 / (n - 1)) - TAS / 2.0 + 95.0)
		k.scale = Vector2.ZERO
		var tw := k.create_tween()
		tw.tween_interval(0.05 * i)
		tw.tween_property(k, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		taslar.append(k)
	pitir_resmi.create_tween().tween_property(pitir_resmi, "position", BASLANGIC, 0.3)
	_poz("merak_yana")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(0.9).timeout
	if benim != sira:
		return
	_goster()
	kilitli = false


func tas(sayi: int) -> Button:
	for k in taslar:
		if int(k.get_meta("ad")) == sayi:
			return k
	return null


## Sıradaki taş zıplayarak kendini gösterir.
func _goster() -> void:
	var k := tas(dizi[siradaki])
	var tw := k.create_tween()
	tw.tween_property(k, "scale", Vector2(1.18, 1.18), 0.14)
	tw.tween_property(k, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _secildi(k: Button) -> void:
	if kilitli or k.disabled:
		return
	var n := int(k.get_meta("ad"))
	var beklenen: int = dizi[siradaki]
	if n != beklenen:
		if not yanildi:
			OyunDurumu.zor_isaretle(Kelimeler.SAYILAR[beklenen - 1])
		yanildi = true
		_salla(k, false)
		_goster()
		return
	k.disabled = true
	k.self_modulate = Color(1.0, 0.86, 0.3)
	siradaki += 1
	SesYoneticisi.efekt("pop", 0.1 + 0.05 * siradaki, -5.0)
	_poz("ziplama")
	var hedef := k.position + Vector2(TAS / 2.0 - pitir_boy / 2.0, TAS * 0.42 - pitir_boy)
	var tw := pitir_resmi.create_tween()
	tw.tween_property(pitir_resmi, "position", hedef, 0.24).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(pitir_resmi, "scale", Vector2(0.92, 1.12), 0.12)
	tw.tween_property(pitir_resmi, "scale", Vector2.ONE, 0.12)
	var sn: float = Kelimeler.hemen(Kelimeler.SAYILAR[n - 1])
	if siradaki >= dizi.size():
		kilitli = true
		if not yanildi:
			OyunDurumu.zor_bildi(Kelimeler.SAYILAR[n - 1])
		SesYoneticisi.efekt("ding", 0.3)
		_tur_bitti(maxf(sn, 0.4) + 0.8)


func _kapandi() -> void:
	pitir_resmi.position = BASLANGIC
	pitir_resmi.scale = Vector2.ONE
