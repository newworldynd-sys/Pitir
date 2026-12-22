extends Node2D
## Gün: cihazın saatine göre odaların ışığı ve günün sürprizi.
## - Işık: sabah ılık, gündüz olduğu gibi, akşam turuncu, gece hafif mavi. Yalnız bir tondur; hiçbir şeyi kilitlemez.
## - Sürpriz: her takvim günü yatak odasında bir hediye kutusu bekler. Dokununca açılır, içinden bir kelime
##   çıkartması çıkar (adı söylenir, albüme girer). Açılmayan kutu kaybolmaz; ertesi gün yine tek kutu vardır.
##   Seri, sayaç, "kaçırdın" yoktur.

const KUTU_YERI := Vector2(190, 1540)        # yatak odası pikseli: halının sol kenarı
const KUTU_BOYU := 210.0
const R := preload("res://scriptler/kelime_resmi.gd")
## [bu saatten itibaren, ton]
const TONLAR := [[0, Color(0.86, 0.87, 0.98)], [6, Color(1.0, 0.97, 0.92)], [9, Color.WHITE],
	[17, Color(1.0, 0.94, 0.88)], [20, Color(0.86, 0.87, 0.98)]]

var ana
var isik: CanvasModulate
var kutu: Sprite2D
var kutu_tw: Tween
var aciliyor := false
var sayac := 0.0


func _ready() -> void:
	isik = CanvasModulate.new()
	isik.color = ton(_saat())
	add_child(isik)
	if not surpriz_acildi_mi():
		_kutu_koy()


func _process(delta: float) -> void:
	sayac += delta
	if sayac < 60.0:
		return
	sayac = 0.0
	var hedef := ton(_saat())
	if not isik.color.is_equal_approx(hedef):
		create_tween().tween_property(isik, "color", hedef, 4.0)
	if kutu == null and not aciliyor and not surpriz_acildi_mi():      # oyun açıkken gün döndü
		_kutu_koy()


func _saat() -> int:
	return int(Time.get_time_dict_from_system()["hour"])


static func ton(saat: int) -> Color:
	var c: Color = TONLAR[0][1]
	for t in TONLAR:
		if saat >= t[0]:
			c = t[1]
	return c


func _bugun() -> String:
	return Time.get_date_string_from_system()


func surpriz_acildi_mi() -> bool:
	return str(OyunDurumu.veri.get("surpriz_gun", "")) == _bugun()


func _kutu_koy() -> void:
	kutu = Sprite2D.new()
	kutu.texture = load("res://gorseller/efektler/hediye.png")
	kutu.position = KUTU_YERI
	kutu.offset = Vector2(0, -kutu.texture.get_height() / 2.0)       # tabanından büyüsün, zıplasın
	var olcek := KUTU_BOYU / kutu.texture.get_width()
	kutu.scale = Vector2(olcek, olcek)
	kutu.z_index = 4
	add_child(kutu)
	kutu_tw = kutu.create_tween().set_loops()                        # "bana bak" zıplaması
	kutu_tw.tween_interval(2.4)
	kutu_tw.tween_property(kutu, "position:y", KUTU_YERI.y - 36.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	kutu_tw.tween_property(kutu, "position:y", KUTU_YERI.y, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	kutu_tw.parallel().tween_property(kutu, "rotation", 0.08, 0.1)
	kutu_tw.tween_property(kutu, "rotation", -0.08, 0.1)
	kutu_tw.tween_property(kutu, "rotation", 0.0, 0.1)


func _unhandled_input(event: InputEvent) -> void:
	if kutu == null or aciliyor or ana == null or ana.oda != 0 or ana.gecis:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if get_global_mouse_position().distance_to(KUTU_YERI + Vector2(0, -KUTU_BOYU / 2.0)) < KUTU_BOYU * 0.62:
			get_viewport().set_input_as_handled()
			ac()


## Çıkacak kelime: resmi ve sesi olanlardan, mümkünse albümde henüz olmayan.
func _kelime_sec() -> String:
	var havuz: Array = R.NESNE.keys().filter(func(a): return R.var_mi(a) and Kelimeler.sesi_var(a))
	var duyulan: Array = OyunDurumu.veri.get("kelimeler", [])
	var yeni: Array = havuz.filter(func(a): return not duyulan.has(a))
	if not yeni.is_empty():
		return yeni.pick_random()
	return havuz.pick_random() if not havuz.is_empty() else ""


func ac() -> void:
	if kutu == null or aciliyor:
		return
	aciliyor = true
	OyunDurumu.veri["surpriz_gun"] = _bugun()
	OyunDurumu.etkinlik_say("surpriz")
	if kutu_tw:
		kutu_tw.kill()
	var olcek := kutu.scale.x
	kutu.position = KUTU_YERI
	SesYoneticisi.efekt("tik", 0.05)
	var tw := kutu.create_tween()                    # sallanır, basılır, açılır
	for a in [0.14, -0.14, 0.1, -0.1, 0.0]:
		tw.tween_property(kutu, "rotation", a, 0.07)
	tw.tween_property(kutu, "scale", Vector2(olcek * 1.15, olcek * 0.8), 0.1)
	await tw.finished
	kutu.texture = load("res://gorseller/efektler/hediye_acik.png")
	kutu.create_tween().tween_property(kutu, "scale", Vector2(olcek * 1.2, olcek * 1.2), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("pop", 0.05)
	SesYoneticisi.efekt("yildiz", 0.0, -4.0)
	get_tree().call_group("canlilik", "konfeti")
	var ad := _kelime_sec()
	if ad != "":
		var boyut := 300.0
		var c := R.yap(ad, boyut)                    # çıkartma kutudan yükselir
		c.position = KUTU_YERI + Vector2(-boyut / 2.0, -KUTU_BOYU - boyut / 2.0)
		c.pivot_offset = Vector2(boyut, boyut) / 2.0
		c.scale = Vector2.ZERO
		c.z_index = 7
		add_child(c)
		var hedef := Vector2(540 - boyut / 2.0, 700)
		var ct := c.create_tween()
		ct.tween_property(c, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		ct.parallel().tween_property(c, "position", hedef, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await get_tree().create_timer(0.7).timeout
		var sn: float = Kelimeler.hemen(ad)
		if ana and ana.pitir:
			ana.pitir.sevin("surpriz")
		await get_tree().create_timer(maxf(sn, 0.6) + 1.0).timeout
		var git := c.create_tween()                  # albüme doğru uçar
		git.tween_property(c, "position", Vector2(20, 120), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		git.parallel().tween_property(c, "scale", Vector2(0.2, 0.2), 0.5)
		git.tween_callback(c.queue_free)
	else:
		await get_tree().create_timer(1.5).timeout
	var son := kutu.create_tween()
	son.tween_interval(0.4)
	son.tween_property(kutu, "modulate:a", 0.0, 0.5)
	son.tween_callback(kutu.queue_free)
	kutu = null
	aciliyor = false
	OyunDurumu.kaydet()
