extends "res://scriptler/oyun_tabani.gd"
## "Sayıyla boya": karelerden oluşan bir resim; her karede bir rakam yazar. Altta rakamlı boyalar durur.
## Çocuk bir boya seçer (Pıtır rengin adını söyler), sonra o rakamı taşıyan karelere dokunur ya da
## parmağını üstlerinde gezdirir; kareler boyanır. Başka rakamlı kare boyanmaz, sallanır. Bütün kareler
## boyanınca resim ortaya çıkar (kalp, ağaç, ev, çiçek, gökkuşağı). Rakam tanıma, renk adları, dikkat.
## Resimler kolaydan zora sıralıdır (iki renkten beş renge). Üç resim bir settir.

const DESENLER := [
	{"ad": "kalp", "renkler": ["kirmizi", "mavi"],
		"satirlar": ["21212", "11111", "11111", "21112", "22122"]},
	{"ad": "agac", "renkler": ["yesil", "turuncu", "mavi"],
		"satirlar": ["31113", "11111", "31113", "33233", "33233"]},
	{"ad": "ev", "renkler": ["kirmizi", "sari", "mor", "mavi"],
		"satirlar": ["44144", "41114", "11111", "42224", "42324"]},
	{"ad": "cicek", "renkler": ["pembe", "sari", "yesil", "mavi"],
		"satirlar": ["41114", "41214", "41114", "44344", "43344"]},
	{"ad": "gokkusagi", "renkler": ["kirmizi", "turuncu", "sari", "yesil", "mavi"],
		"satirlar": ["11111", "22222", "33333", "44444", "55555"]},
]
const UST := 380.0
const KARE := 170.0
const BOYA_Y := 1360.0

var desen: Dictionary
var kareler: Array = []                # [{panel, etiket, sayi, boyali}]
var boyalar: Array[Button] = []
var secili := 0                        # seçili boyanın rakamı (0: yok)
var kalan := 0
var kose := Vector2.ZERO
var alan: Control


func _init() -> void:
	etkinlik = "sayi_boya"
	set_turu = 3
	zemin_rengi = Color(0.97, 0.95, 0.9)
	zemin_odasi = "atolye"
	pitir_boy = 260.0
	pitir_yeri = Vector2(410, 70)


func _dugme_ikonu() -> void:
	var renkler := [R.RENK["kirmizi"], R.RENK["sari"], R.RENK["mavi"], R.RENK["yesil"]]
	for i in 4:
		var p := _panel(Vector2(26 + (i % 2) * 38, 26 + (i / 2) * 38), Vector2(34, 34), renkler[i], 6, 3)
		var e := _etiket(str(i + 1), 22)
		e.size = Vector2(34, 34)
		p.add_child(e)
		dugme.add_child(p)


func _kuruldu() -> void:
	alan = Control.new()
	alan.gui_input.connect(_parmak)
	kok.add_child(alan)


func desen_no() -> int:
	return (biten_set() * set_turu + tur_no) % DESENLER.size()


func _tur_basla() -> void:
	var benim := sira
	kilitli = true
	_temizle()
	kareler.clear()
	boyalar.clear()
	secili = 0
	desen = DESENLER[desen_no()]
	var satirlar: Array = desen["satirlar"]
	var sutun: int = satirlar[0].length()
	kose = Vector2((SAHNE.x - sutun * KARE) / 2.0, UST)
	alan.position = kose
	alan.size = Vector2(sutun, satirlar.size()) * KARE
	kalan = 0
	for y in satirlar.size():
		for x in sutun:
			var n := int(satirlar[y][x])
			var p := _panel(kose + Vector2(x, y) * KARE, Vector2(KARE, KARE), Color(1, 1, 1), 6, 3)
			p.pivot_offset = Vector2(KARE, KARE) / 2.0
			var e := _etiket(str(n), 84)
			e.size = Vector2(KARE, KARE)
			e.modulate = Color(1, 1, 1, 0.55)
			p.add_child(e)
			kutu.add_child(p)
			kareler.append({"panel": p, "etiket": e, "sayi": n, "boyali": false})
			kalan += 1
	var renkler: Array = desen["renkler"]
	var gen := 170.0
	var ara := (SAHNE.x - renkler.size() * gen) / (renkler.size() + 1.0)
	for i in renkler.size():
		var e := _etiket(str(i + 1), 100)
		e.size = Vector2(gen - 20.0, gen - 20.0)
		var k := _kart(e, str(i + 1), Vector2(gen, gen), _boya_secildi)
		var st := _stil(R.RENK[renkler[i]], int(gen / 2.0), 7)
		for a in ["normal", "hover", "pressed", "focus", "disabled"]:
			k.add_theme_stylebox_override(a, st)
		k.position = Vector2(ara + i * (gen + ara), BOYA_Y)
		boyalar.append(k)
	_poz("merak_yana")
	SesYoneticisi.efekt("pop", 0.1, -6.0)
	await get_tree().create_timer(0.5).timeout
	if benim != sira:
		return
	kilitli = false


func _boya_secildi(k: Button) -> void:
	if kilitli:
		return
	secili = int(k.get_meta("ad"))
	for b in boyalar:
		b.create_tween().tween_property(b, "scale", Vector2(1.22, 1.22) if b == k else Vector2(0.9, 0.9), 0.12)
	SesYoneticisi.efekt("tik", 0.1, -6.0)
	Kelimeler.hemen(desen["renkler"][secili - 1])


func _parmak(event: InputEvent) -> void:
	var basildi: bool = event is InputEventMouseButton and event.pressed
	if basildi or (event is InputEventMouseMotion and event.button_mask != 0):
		var sutun: int = desen["satirlar"][0].length()
		var x := int(event.position.x / KARE)
		var y := int(event.position.y / KARE)
		if x >= 0 and y >= 0 and x < sutun and y < desen["satirlar"].size():
			boya(y * sutun + x, basildi)


## Kareyi seçili boyayla boyar (sınama da çağırır). Rakam tutmuyorsa, yalnız dokunuşta, kare sallanır.
func boya(i: int, tepki: bool = true) -> bool:
	if kilitli:
		return false
	var k: Dictionary = kareler[i]
	if k["boyali"]:
		return false
	if secili == 0:                               # önce boya seçilmeli: boyalar kendini gösterir
		if tepki:
			for b in boyalar:
				var tw := b.create_tween()
				tw.tween_property(b, "scale", Vector2(1.15, 1.15), 0.12)
				tw.tween_property(b, "scale", Vector2.ONE, 0.15)
		return false
	if k["sayi"] != secili:
		if tepki:
			SesYoneticisi.efekt("boing", 0.1, -8.0)
			_poz("yan_bak")
			var p: Panel = k["panel"]
			var tw := p.create_tween()
			tw.tween_property(p, "rotation", 0.12, 0.05)
			tw.tween_property(p, "rotation", -0.12, 0.08)
			tw.tween_property(p, "rotation", 0.0, 0.05)
		return false
	k["boyali"] = true
	var renk: Color = R.RENK[desen["renkler"][secili - 1]]
	var st := _stil(renk, 6, 3)
	st.shadow_size = 0
	k["panel"].add_theme_stylebox_override("panel", st)
	k["etiket"].visible = false
	k["panel"].scale = Vector2(0.8, 0.8)
	k["panel"].create_tween().tween_property(k["panel"], "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("pop", randf_range(0.05, 0.3), -8.0)
	kalan -= 1
	if kalan <= 0:
		kilitli = true
		SesYoneticisi.efekt("ding", 0.1)
		for b in boyalar:
			b.create_tween().tween_property(b, "modulate:a", 0.0, 0.3)
		_tur_bitti(1.6)
	return true


func _kapandi() -> void:
	_temizle()
	kareler.clear()
	boyalar.clear()
