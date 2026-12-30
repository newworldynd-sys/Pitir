extends Node2D
## Yol: taşıtlar odası. Denizde gemi, rayda tren, yolda araba ve otobüs, gökte uçak.
## - Taşıta dokununca sesi duyulur, adı söylenir ve bir hareket yapar: araba yola çıkıp dolanır, otobüs korna
##   çalar, tren düdük çalıp gelir, uçak takla atar, gemi hoplar.
## - Otobüs, tren ve uçak arada bir kendiliğinden geçer.
## - Trafik ışığına dokununca kırmızı ile yeşil arasında değişir ("dur", "geç"). Kırmızıda araba ve otobüs
##   dur çizgisinde bekler, yeşilde yürür.
## - Telefon eğilince araba eğildiği yana yuvarlanır (egim.gd); sallanınca hepsi korna çalar.
## Süre, hedef, ceza yoktur. Pıtır odaya girince halının soluna geçer; yolun sağ yarısı, park yeri ve ışık
## açıkta kalır, taşıtlar soldan gelirken onun arkasından geçer.

## Oda pikseli (1080x1920). Arka plana (gorseller/odalar/yol.png) göre ayarlanır.
const DENIZ := Rect2(170, 579, 910, 135)
const GEMI_Y := 700.0                       # geminin su çizgisi
const GEMI_X := Vector2(340, 900)
const TREN_Y := 828.0                       # tekerleklerin bastığı ray
const RAY := Rect2(0, 736, 1080, 110)
const YOL := Rect2(0, 970, 1080, 178)
const ARABA_Y := 1130.0                     # yakın şerit
const OTOBUS_Y := 1052.0                    # uzak şerit
const ARABA_PARK := 690.0                   # Pıtır sola çekildiği için yolun sağ yarısı açık kalır
const PITIR_X := 385.0                      # odaya girince Pıtır'ın durduğu yer (halının solu)
const ARABA_X := Vector2(110, 975)          # eğimle yuvarlanabildiği aralık
const UCAK_Y := 300.0
const ISIK_YERI := Vector2(940, 968)        # direğin dibi
const DUR_X := 820.0                        # kırmızıda taşıtların burnunun durduğu yer
const BOY := {"araba": 230.0, "otobus": 330.0, "tren": 400.0, "ucak": 240.0, "gemi": 290.0}
const DOKU := "res://gorseller/yol/%s.png"
## Çizimin 512 pikselli resimdeki en alt dolu satırı: taşıt zemine otursun diye (uçak ortasından tutulur).
const ALT := {"araba": 425.0, "otobus": 385.0, "tren": 495.0, "ucak": 256.0, "gemi": 491.0}
const KIRMIZI := Color(0.93, 0.24, 0.22)
const YESIL := Color(0.36, 0.76, 0.36)
const SONUK := Color(0.32, 0.26, 0.24)
const CIZGI := Color(0.31, 0.11, 0.02)

var ana
var pitir
var acik := false
var tasit := {}                  # ad -> Sprite2D
var yesil := true
var lambalar := {}               # "kirmizi"/"yesil" -> Panel
var araba_suruyor := false
var araba_hiz := 0.0
var araba_dondu := false         # sağdan çıkıp soldan girdi: park yerine gelince durur
var otobus_yolda := false
var tren_yolda := false
var ucak_yolda := false
var takla := false
var gemi_t := 0.0
var gemi_yon := 1.0
var sayac := {"otobus": 5.0, "tren": 9.0, "ucak": 3.0}
var soz_sira := 0
var yer_alacak := false


func _ready() -> void:
	for ad in ["gemi", "tren", "otobus", "araba", "ucak"]:        # çizim sırası: uzaktan yakına
		var s := Sprite2D.new()
		if ResourceLoader.exists(DOKU % ad):
			s.texture = load(DOKU % ad)
		s.scale = Vector2.ONE * (BOY[ad] / 512.0)
		s.set_meta("olcek", BOY[ad] / 512.0)
		s.offset = Vector2(0, 256.0 - ALT[ad])                    # orijin tekerleklerde / su çizgisinde
		add_child(s)
		tasit[ad] = s
	tasit["gemi"].position = Vector2(GEMI_X.x + 200.0, GEMI_Y)
	tasit["araba"].position = Vector2(ARABA_PARK, ARABA_Y)
	for ad in ["otobus", "tren", "ucak"]:
		tasit[ad].position = Vector2(-600, {"otobus": OTOBUS_Y, "tren": TREN_Y, "ucak": UCAK_Y}[ad])
	tasit["ucak"].offset = Vector2.ZERO
	_isik_kur()


func _isik_kur() -> void:
	var kok := Node2D.new()
	kok.position = ISIK_YERI
	add_child(kok)
	var direk := ColorRect.new()
	direk.color = CIZGI
	direk.size = Vector2(18, 150)
	direk.position = Vector2(-9, -150)
	direk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(direk)
	var kutu := Panel.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.42, 0.34, 0.3)
	st.border_color = CIZGI
	st.set_border_width_all(6)
	st.set_corner_radius_all(26)
	kutu.add_theme_stylebox_override("panel", st)
	kutu.size = Vector2(96, 178)
	kutu.position = Vector2(-48, -320)
	kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(kutu)
	for i in 2:
		var l := Panel.new()
		var ls := StyleBoxFlat.new()
		ls.border_color = CIZGI
		ls.set_border_width_all(5)
		ls.set_corner_radius_all(32)
		l.add_theme_stylebox_override("panel", ls)
		l.size = Vector2(64, 64)
		l.position = Vector2(16, 16 + i * 82)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kutu.add_child(l)
		lambalar["kirmizi" if i == 0 else "yesil"] = l
	_isigi_ciz()


func _isigi_ciz() -> void:
	lambalar["kirmizi"].get_theme_stylebox("panel").bg_color = SONUK if yesil else KIRMIZI
	lambalar["yesil"].get_theme_stylebox("panel").bg_color = YESIL if yesil else SONUK


func girildi() -> void:
	acik = true
	yer_alacak = true                                        # boşa çıktığı ilk anda sola geçer (_process)
	sayac = {"otobus": 4.0, "tren": 8.0, "ucak": 2.5}


func cikildi() -> void:
	acik = false
	yer_alacak = false


## Ekran dışında bekleyen taşıt soldaki odanın (plaj) içinde görünmesin.
func _bekleyenleri_gizle() -> void:
	for ad in tasit:
		tasit[ad].visible = acik or tasit[ad].position.x > BOY[ad] / 2.0


func _process(delta: float) -> void:
	_bekleyenleri_gizle()
	if not acik:
		return
	if yer_alacak and pitir and ana and not ana.gecis and pitir.durum == pitir.Durum.DINLIYOR:
		yer_alacak = false
		pitir.git(global_position.x + PITIR_X)
	# gemi ağır ağır gidip gelir ve hafifçe sallanır
	gemi_t += delta
	var gemi: Sprite2D = tasit["gemi"]
	gemi.position.x += gemi_yon * 22.0 * delta
	if gemi.position.x > GEMI_X.y or gemi.position.x < GEMI_X.x:
		gemi_yon = -gemi_yon
		gemi.position.x = clampf(gemi.position.x, GEMI_X.x, GEMI_X.y)
	gemi.flip_h = gemi_yon < 0.0
	gemi.rotation = sin(gemi_t * 1.6) * 0.04
	# kendiliğinden geçenler
	for ad in sayac:
		sayac[ad] -= delta
	if sayac["otobus"] <= 0.0 and not otobus_yolda:
		otobus_yolda = true
		tasit["otobus"].position.x = -BOY["otobus"]
	if sayac["tren"] <= 0.0 and not tren_yolda:
		tren_gelsin()
	if sayac["ucak"] <= 0.0 and not ucak_yolda:
		ucak_yolda = true
		tasit["ucak"].position = Vector2(-BOY["ucak"], UCAK_Y)
	_otobusu_yurut(delta)
	_arabayi_yurut(delta)
	if tren_yolda:
		var t: Sprite2D = tasit["tren"]
		t.position.x += 430.0 * delta
		if t.position.x > 1080.0 + BOY["tren"]:
			tren_yolda = false
			sayac["tren"] = randf_range(18.0, 28.0)
	if ucak_yolda:
		var u: Sprite2D = tasit["ucak"]
		u.position.x += 190.0 * delta
		u.position.y = UCAK_Y + sin(u.position.x / 150.0) * 28.0
		if u.position.x > 1080.0 + BOY["ucak"]:
			ucak_yolda = false
			sayac["ucak"] = randf_range(12.0, 20.0)


## Kırmızıda burnu dur çizgisini geçmemiş taşıt çizgide bekler.
func _ilerle(s: Sprite2D, ad: String, hiz: float, delta: float) -> void:
	var burun: float = s.position.x + BOY[ad] * 0.44
	var yeni: float = s.position.x + hiz * delta
	if not yesil and burun <= DUR_X and yeni + BOY[ad] * 0.44 > DUR_X:
		yeni = DUR_X - BOY[ad] * 0.44
	s.position.x = yeni


func _otobusu_yurut(delta: float) -> void:
	if not otobus_yolda:
		return
	var o: Sprite2D = tasit["otobus"]
	_ilerle(o, "otobus", 250.0, delta)
	if o.position.x > 1080.0 + BOY["otobus"]:
		otobus_yolda = false
		sayac["otobus"] = randf_range(14.0, 22.0)


func _arabayi_yurut(delta: float) -> void:
	if not araba_suruyor:
		return
	var a: Sprite2D = tasit["araba"]
	araba_hiz = minf(araba_hiz + 900.0 * delta, 620.0)
	var once := a.position.x
	_ilerle(a, "araba", araba_hiz, delta)
	if is_equal_approx(a.position.x, once):
		araba_hiz = 0.0                                  # kırmızıda bekliyor
	if a.position.x > 1080.0 + BOY["araba"]:             # sağdan çıkar, soldan girip park eder
		a.position.x = -BOY["araba"]
		araba_dondu = true
	if araba_dondu and a.position.x >= ARABA_PARK:
		a.position.x = ARABA_PARK
		araba_suruyor = false
		araba_dondu = false
		araba_hiz = 0.0


func tren_gelsin() -> void:
	if tren_yolda:
		return
	tren_yolda = true
	tasit["tren"].position.x = -BOY["tren"]
	SesYoneticisi.efekt_ya("tasit_tren", "pop", 0.05, -4.0)


## Telefon eğildi (egim.gd): araba park halindeyken eğildiği yana yuvarlanır; kırmızıda çizgiyi geçmez.
func egildi(egim: float, delta: float) -> void:
	if araba_suruyor or absf(egim) < 0.08:
		return
	var a: Sprite2D = tasit["araba"]
	var burun: float = a.position.x + BOY["araba"] * 0.44
	var yeni: float = clampf(a.position.x + egim * 620.0 * delta, ARABA_X.x, ARABA_X.y)
	if not yesil and burun <= DUR_X and yeni + BOY["araba"] * 0.44 > DUR_X:
		yeni = DUR_X - BOY["araba"] * 0.44
	a.position.x = yeni
	a.flip_h = egim < 0.0


## Telefon sallandı: yoldakiler korna çalar.
func sallandi() -> void:
	for ad in ["araba", "otobus"]:
		_hopla(tasit[ad])
	SesYoneticisi.efekt_ya("tasit_araba", "boing", 0.1, -3.0)


func _hopla(s: Sprite2D) -> void:
	var o: float = s.get_meta("olcek")
	var tw := s.create_tween()
	tw.tween_property(s, "scale", Vector2(o * 1.08, o * 0.9), 0.09)
	tw.tween_property(s, "scale", Vector2(o * 0.95, o * 1.08), 0.1)
	tw.tween_property(s, "scale", Vector2.ONE * o, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _dokunuldu_mu(ad: String, p: Vector2) -> bool:
	var s: Sprite2D = tasit[ad]
	var orta := s.position + (Vector2(0, -BOY[ad] * 0.28) if ad != "ucak" else Vector2.ZERO)
	return s.texture != null and absf(p.x - orta.x) < BOY[ad] * 0.5 and absf(p.y - orta.y) < BOY[ad] * 0.36


func _unhandled_input(event: InputEvent) -> void:
	if not acik or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var p := to_local(get_canvas_transform().affine_inverse() * event.position)
	if Rect2(ISIK_YERI + Vector2(-70, -340), Vector2(140, 350)).has_point(p):
		get_viewport().set_input_as_handled()
		isiga_dokun()
		return
	for ad in ["ucak", "araba", "otobus", "tren", "gemi"]:        # yakından uzağa
		if _dokunuldu_mu(ad, p):
			get_viewport().set_input_as_handled()
			tasita_dokun(ad)
			return
	if RAY.has_point(p):
		get_viewport().set_input_as_handled()
		tren_gelsin()
		Kelimeler.soyle("tren", 0.4)
	elif DENIZ.has_point(p):
		get_viewport().set_input_as_handled()
		SesYoneticisi.efekt("su", 0.15, -5.0)
		Kelimeler.soyle("deniz", 0.3)


func isiga_dokun() -> void:
	yesil = not yesil
	_isigi_ciz()
	SesYoneticisi.efekt("tik", 0.05)
	OyunDurumu.etkinlik_say("isik")
	var sozler: Array = ["gec", "yesil"] if yesil else ["dur", "kirmizi"]
	Kelimeler.soyle(sozler[soz_sira % 2], 0.1)
	if yesil:
		soz_sira += 1
	if pitir.durum == pitir.Durum.DINLIYOR:
		pitir.ilgilen()


func tasita_dokun(ad: String) -> void:
	var s: Sprite2D = tasit[ad]
	_hopla(s)
	OyunDurumu.etkinlik_say("tasit")
	var ses := SesYoneticisi.efekt_ya("tasit_" + ad, "pop", 0.06, -3.0)
	Kelimeler.soyle(ad, ses.stream.get_length() + 0.15 if ses and ses.stream else 0.5)   # önce sesi, sonra adı
	match ad:
		"araba":
			if not araba_suruyor:
				araba_suruyor = true
				araba_hiz = 0.0
				s.flip_h = false
		"ucak":
			if not takla:
				takla = true
				var tw := s.create_tween()
				tw.tween_property(s, "rotation", -TAU, 0.9).set_trans(Tween.TRANS_SINE)
				tw.tween_callback(func():
					s.rotation = 0.0
					takla = false)
		"gemi":
			var y := s.position.y
			var tw := s.create_tween()
			tw.tween_property(s, "position:y", y - 30.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			tw.tween_property(s, "position:y", y, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	if pitir.durum == pitir.Durum.DINLIYOR or pitir.durum == pitir.Durum.TEPKI:
		pitir.ilgilen()
