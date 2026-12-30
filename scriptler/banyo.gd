extends Node2D
## Banyo: Pıtır odaya girince küvete atlar. kuvet_on.png arka plandaki küvetin ön yüzüdür, Pıtır arada durur.
## Alt tepsideki araçlar sürüklenir ya da dokunulur:
##   sabun  → köpük birikir, çok olunca köpükten şapka
##   duş    → köpük ve lekeler gider, sonunda Pıtır silkelenir
##   havlu  → kurular, sevinir
##   fırça  → Diş Fırçala oyunu (dis_fircalama.gd)
##   ördek  → küvette yüzer; dokununca vıklar
## Sıra zorunlu değildir, yanlış araç yoktur. Araç arayüzü: arac_tut / arac_dokun / arac_birak (ana.gd çağırır).

signal fircala_istendi

@export var pitir_yolu: NodePath
const ARACLAR := {
	"sabun": "res://gorseller/banyo/sabun.png", "dus": "res://gorseller/banyo/dus.png",
	"havlu": "res://gorseller/banyo/havlu.png", "ordek": "res://gorseller/banyo/ordek.png",
	"dis_fircasi": "res://gorseller/banyo/dis_fircasi.png",
}
const ORDEK_YERI := Vector2(925, 912)
const KOPUK_YERLERI := [Vector2(280, 1390), Vector2(540, 1330), Vector2(800, 1400), Vector2(410, 1560), Vector2(680, 1570)]
const EN_COK_TUR := 3
const KUVET := Vector2(745, 1130)          # Pıtır'ın küvetteki ayak noktası (oda pikseli)

var pitir
var ordek: Sprite2D
var su                      # kuvet_suyu.gd
var ayna                    # komik yüzler
var birikim := 0.0
var durula_sayac := 0.0
var damla_sayac := 0.0
var ses_sayac := 0.0
var poz_sayac := 0.0
var yikaniyor := false      # bu duşta gerçekten bir şey temizlendi mi
var oto := ""               # dokununca kendiliğinden çalışan araç
var oto_kalan := 0.0
var iceride := false
var sessizlik := 0.0        # son araç kullanımından beri geçen süre
var ufleme_hakki := false
var ufleme_tur := 0
var yuzen: Array[Sprite2D] = []      # Pıtır'ın çocuğa üflediği, patlatılmayı bekleyen köpükler
var yuzen_omur := 0.0
var saklambac := false      # ördek yüzen köpüklerden birinin arkasında
var saklandi := false       # bu ziyarette saklandı mı
var ordek_tw: Tween


func _ready() -> void:
	pitir = get_node(pitir_yolu)
	su = preload("res://scriptler/kuvet_suyu.gd").new()
	add_child(su)
	ayna = preload("res://scriptler/ayna.gd").new()
	ayna.pitir = pitir
	add_child(ayna)


func girildi() -> void:
	saklandi = false
	iceride = true
	su.doldur()
	get_tree().create_timer(0.62).timeout.connect(func():
		if iceride:
			su.sicrat(KUVET.x, 18))
	pitir.atla(to_global(KUVET), 0.6, func():
		$KuvetOn.z_index = 3
		pitir.sapkayi_gizle(true))


func cikildi() -> void:
	iceride = false
	su.bosalt()
	ayna.kapat()
	ufleme_hakki = false
	_kopukleri_kaldir()
	oto = ""
	yikaniyor = false
	$KuvetOn.z_index = 0
	pitir.sapkayi_gizle(false)


## Karşılıklı köpük: çocuk köpürtür → durunca Pıtır üç köpük üfler → çocuk patlatır → Pıtır yine üfler (en çok 3 tur).
## Çocuk patlatmazsa köpükler kendiliğinden söner ve Pıtır ısrar etmez.
func _kopuk_sirasi(delta: float) -> void:
	sessizlik += delta
	if not yuzen.is_empty():
		yuzen_omur -= delta
		if yuzen_omur <= 0.0:
			_kopukleri_kaldir()
		return
	if iceride and ufleme_hakki and oto == "" and sessizlik > 1.6 and pitir.kopukler.size() >= 4 and pitir.durum == pitir.Durum.DINLIYOR:
		ufleme_hakki = false
		if ordek and not saklandi:
			_ordek_saklansin()
		else:
			_ufle()


func _ufle() -> void:
	ufleme_tur += 1
	yuzen_omur = 10.0
	pitir._tepki(pitir.kare("sasirma", pitir.konusuyor_tex), 1.1, pitir._zipla, "ufleme")
	SesYoneticisi.efekt("ruzgar", 0.2, -4.0)
	var agiz: Vector2 = to_local(pitir.agiz_global())
	var yerler := KOPUK_YERLERI.duplicate()
	yerler.shuffle()
	for i in 3:
		var s := Sprite2D.new()
		s.texture = load("res://gorseller/efektler/kopuk_topak.png")
		s.position = agiz
		s.scale = Vector2.ZERO
		s.z_index = 5
		add_child(s)
		yuzen.append(s)
		var hedef: Vector2 = yerler[i] + Vector2(randf_range(-25, 25), randf_range(-25, 25))
		var boy: float = 1.5 * 128.0 / s.texture.get_width()
		var tw := s.create_tween().set_parallel()
		tw.tween_property(s, "position", hedef, 1.0).set_delay(i * 0.15).set_trans(Tween.TRANS_SINE)
		tw.tween_property(s, "scale", Vector2.ONE * boy, 0.8).set_delay(i * 0.15)
		var sal := s.create_tween().set_loops(8)
		sal.tween_property(s, "rotation", 0.15, 0.8).set_trans(Tween.TRANS_SINE)
		sal.tween_property(s, "rotation", -0.15, 0.8).set_trans(Tween.TRANS_SINE)


## Küçük macera: ördek köpüklerden birinin arkasına saklanır ve arada başını uzatır.
## Çocuk köpükleri patlatıp bulur. Bulmazsa köpükler söner, ördek küvete kendisi döner.
func _ordek_saklansin() -> void:
	saklandi = true
	saklambac = true
	yuzen_omur = 14.0
	pitir._tepki(pitir.kare("saklanma", pitir.goz_kapali_tex), 2.0, pitir._hmm, "ordek_saklan")
	var yerler := KOPUK_YERLERI.duplicate()
	yerler.shuffle()
	for i in 4:
		var s := Sprite2D.new()
		s.texture = load("res://gorseller/efektler/kopuk_topak.png")
		s.position = yerler[i]
		s.scale = Vector2.ZERO
		s.z_index = 5
		s.set_meta("ordek", i == 0)
		add_child(s)
		yuzen.append(s)
		s.create_tween().tween_property(s, "scale", Vector2.ONE * 1.75 * 128.0 / s.texture.get_width(), 0.5).set_delay(i * 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SesYoneticisi.efekt("kopuk", 0.1)
	ordek.z_index = 4
	_ordek_zipla(yerler[0] + Vector2(0, 14), 0.7)
	for i in 4:                                       # ipucu: ara sıra başını uzatır
		ordek_tw.tween_interval(1.8)
		ordek_tw.tween_callback(func(): SesYoneticisi.efekt("vik", 0.2, -8.0))
		ordek_tw.tween_property(ordek, "position", yerler[0] + Vector2(0, -70), 0.18).set_trans(Tween.TRANS_BACK)
		ordek_tw.tween_interval(0.4)
		ordek_tw.tween_property(ordek, "position", yerler[0] + Vector2(0, 14), 0.18)


func _ordek_zipla(hedef: Vector2, sure: float) -> void:
	if ordek_tw and ordek_tw.is_valid():
		ordek_tw.kill()
	var bas := ordek.position
	ordek_tw = ordek.create_tween()
	ordek_tw.tween_method(func(t: float): ordek.position = bas.lerp(hedef, t) - Vector2(0, sin(t * PI) * 170.0), 0.0, 1.0, sure)


func _saklambac_bitir(bulundu: bool) -> void:
	saklambac = false
	SesYoneticisi.efekt("vik", 0.1)
	_ordek_zipla(ORDEK_YERI, 0.7)
	ordek_tw.tween_callback(func():
		ordek.z_index = 2
		SesYoneticisi.efekt("su", 0.1, -5.0))
	if bulundu:
		OyunDurumu.etkinlik_say("ordek")
		Kelimeler.soyle("ordek", 0.8)
		pitir.sevin("ordek")
	ufleme_hakki = bulundu             # sonra yine köpük üfleme sırası gelebilir
	sessizlik = -2.5                   # sevinç bitmeden yeni oyuna geçmesin


func _kopugu_patlat(s: Sprite2D) -> void:
	yuzen.erase(s)
	SesYoneticisi.efekt("pop", 0.2)
	Kelimeler.soyle("kopuk")
	for i in 5:
		_damla(to_global(s.position) + Vector2(randf_range(-50, 50), randf_range(-40, 20)))
	var tw := s.create_tween()
	tw.tween_property(s, "scale", s.scale * 1.35, 0.07)
	tw.tween_property(s, "scale", Vector2.ZERO, 0.1)
	tw.tween_callback(s.queue_free)
	if saklambac:
		if s.get_meta("ordek", false):
			_saklambac_bitir(true)
			_kopukleri_kaldir()
		else:
			pitir.ilgilen()
	elif yuzen.is_empty():
		pitir.gidiklan()                       # tur tamam: kıkırdar, sırası gelince yine üfler
		ufleme_hakki = ufleme_tur < EN_COK_TUR
		sessizlik = 0.0
	else:
		pitir.ilgilen()


func _kopukleri_kaldir() -> void:
	if saklambac:
		_saklambac_bitir(false)
	for s in yuzen:
		var tw := s.create_tween()
		tw.tween_property(s, "modulate:a", 0.0, 0.4)
		tw.tween_callback(s.queue_free)
	yuzen.clear()


func _process(delta: float) -> void:
	_kopuk_sirasi(delta)
	if oto != "":
		oto_kalan -= delta
		var hedef: Vector2 = pitir.to_global(pitir._px(Vector2(randf_range(380, 640), randf_range(330, 760))))
		if oto == "dus":
			hedef = pitir.to_global(pitir._px(Vector2(512 + sin(oto_kalan * 5.0) * 120.0, 40)))
		arac_tut(oto, hedef, delta, delta * 450.0)
		if oto_kalan <= 0.0:
			oto = ""


func arac_tut(ad: String, dunya: Vector2, delta: float, mesafe: float) -> void:
	if pitir.durum == pitir.Durum.UYKU:
		return
	sessizlik = 0.0
	ses_sayac -= delta
	poz_sayac -= delta
	match ad:
		"sabun":
			if not pitir.govdede_mi(dunya):
				return
			birikim += mesafe
			if birikim > 70.0:
				birikim = 0.0
				if ses_sayac <= 0.0:
					ses_sayac = 0.7
					SesYoneticisi.efekt("kopuk", 0.1, -4.0)
				_poz(pitir.goz_kapali_tex)
				var once: bool = pitir.kopuk_sapkasi
				pitir.kopuk_ekle(dunya)
				Kelimeler.soyle("sabun")
				ufleme_hakki = true
				ufleme_tur = 0
				if pitir.kopuk_sapkasi and not once:
					poz_sayac = 1.3        # köpükten şapka tepkisi bölünmesin
		"dus":
			if ses_sayac <= 0.0:
				ses_sayac = 0.9
				SesYoneticisi.efekt("dus", 0.03)
				Kelimeler.soyle("su", 0.6)
			damla_sayac -= delta
			if damla_sayac <= 0.0:
				damla_sayac = 0.04
				_damla(dunya + Vector2(randf_range(-60, 40), 60))
			var fark: float = absf(dunya.x - pitir.global_position.x)
			if fark > 330.0 or dunya.y > pitir.global_position.y - 100.0:
				return
			_poz(pitir.goz_kapali_tex)
			durula_sayac -= delta
			if durula_sayac <= 0.0:
				durula_sayac = 0.1
				if not pitir.kopukler.is_empty() or not pitir.lekeler.is_empty():
					yikaniyor = true
				if pitir.durula() and yikaniyor:
					yikaniyor = false
					oto = ""
					poz_sayac = 1.1
					pitir.silkelen()
		"havlu":
			if pitir.govdede_mi(dunya) and mesafe > 0.0:
				birikim += mesafe
				Kelimeler.soyle("havlu")
				if ses_sayac <= 0.0 and SesYoneticisi._yukle(SesYoneticisi.EFEKT_YOLU % "kurulama") != null:
					ses_sayac = 0.9
					SesYoneticisi.efekt("kurulama", 0.08, -4.0)
				_poz(pitir.goz_kapali_tex)
				if birikim > 700.0:
					birikim = 0.0
					oto = ""
					if pitir.islak:
						OyunDurumu.etkinlik_say("banyo")
						pitir.kurula()
					else:
						pitir.gidiklan()


## Kısa dokunuş: araç kendi kendine çalışır (sürükleyemeyen küçük eller için).
func arac_dokun(ad: String) -> void:
	birikim = 0.0
	match ad:
		"sabun":
			oto = ad
			oto_kalan = 1.4
		"dus":
			oto = ad
			oto_kalan = 3.4
		"havlu":
			oto = ad
			oto_kalan = 1.8
		"ordek":
			_ordek_koy(ORDEK_YERI)
		"dis_fircasi":
			fircala_istendi.emit()


func arac_birak(ad: String, dunya: Vector2) -> bool:
	birikim = 0.0
	if ad == "ordek":
		var y := to_local(dunya)
		_ordek_koy(Vector2(clampf(y.x, 570, 950), ORDEK_YERI.y))
		return true
	if ad == "dis_fircasi" and pitir.govdede_mi(dunya):
		fircala_istendi.emit()
		return true
	return false


## Poz ve "dinleme" kilidi: her karede değil, aralıklı yenilenir.
func _poz(tex: Texture2D) -> void:
	if poz_sayac <= 0.0 and not pitir.durum == pitir.Durum.UYKU:
		poz_sayac = 0.35
		pitir.etkinlik_pozu(tex, 0.8)


func _damla(dunya: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = load("res://gorseller/efektler/damla.png")
	s.scale = Vector2.ONE * randf_range(0.22, 0.38)
	s.z_index = 4
	s.position = to_local(dunya)
	add_child(s)
	var tw := s.create_tween().set_parallel()
	tw.tween_property(s, "position:y", s.position.y + randf_range(420, 620), 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(s, "modulate:a", 0.0, 0.12).set_delay(0.38)
	tw.chain().tween_callback(s.queue_free)


func _ordek_koy(yer: Vector2) -> void:
	OyunDurumu.kozmetik_ac("kurbaga_sapka")
	Kelimeler.soyle("ordek", 0.6)
	SesYoneticisi.efekt("vik", 0.1)
	if ordek == null:
		ordek = Sprite2D.new()
		ordek.texture = load(ARACLAR["ordek"])
		ordek.scale = Vector2.ONE * 0.62
		ordek.z_index = 2           # suyun üstünde, küvetin ön yüzünün arkasında
		add_child(ordek)
	if saklambac:
		_kopukleri_kaldir()
	if ordek_tw and ordek_tw.is_valid():
		ordek_tw.kill()
	ordek.z_index = 2
	ordek.position = yer + Vector2(0, -120)
	ordek_tw = ordek.create_tween()
	var tw := ordek_tw
	tw.tween_property(ordek, "position", yer, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(func(): SesYoneticisi.efekt("su", 0.1, -5.0))
	pitir.ilgilen()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var d: Vector2 = get_canvas_transform().affine_inverse() * event.position
	for s in yuzen:
		if s.global_position.distance_to(d) < 110.0:
			get_viewport().set_input_as_handled()
			_kopugu_patlat(s)
			return
	if (ordek == null or ordek.global_position.distance_to(d) >= 95.0) and su.dokun(to_local(d)):
		get_viewport().set_input_as_handled()
		pitir.ilgilen()
		return
	if iceride and pitir.durum != pitir.Durum.UYKU and ayna.dokun(to_local(d)):
		get_viewport().set_input_as_handled()
		return
	if ordek and not saklambac and ordek.global_position.distance_to(d) < 95.0:
		get_viewport().set_input_as_handled()
		SesYoneticisi.efekt("vik", 0.15)
		Kelimeler.soyle("ordek", 0.5)
		var tw := ordek.create_tween()
		tw.tween_property(ordek, "rotation", 0.3, 0.08)
		tw.tween_property(ordek, "rotation", -0.25, 0.12)
		tw.tween_property(ordek, "rotation", 0.0, 0.1)
		pitir.ilgilen()
