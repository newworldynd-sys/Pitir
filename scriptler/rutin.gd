extends Node2D
## Gün düzeni: cihazın saatine göre Pıtır günün işini düşünür ve başının üstünde balonla gösterir.
## - Sabah (06–10): diş fırçası → banyoda diş fırçalama.
## - Öğle (11–14): elma → mutfakta bir şey yemek ya da içmek.
## - Akşam (17–19): sabun → banyoda yıkanmak.
## - Gece (20–05): ay → yatak odasında uyumak.
## Balona dokununca Pıtır o odaya gider (gece uyku düğmesi parlar). İş yapılınca Pıtır sevinir ve o gün
## aynı iş bir daha istenmez. Balon kendiliğinden kaybolur, seyrek geri gelir; yapmamak bir şey
## kaybettirmez, hiçbir oyun kilitlenmez. Dışarıda hava için giysi balonu (giyin.gd) varsa o önceliklidir.

## ad: [başlangıç saati, bitiş saati (dahil değil), balondaki resim, gidilecek oda, günün vakti kelimesi]
const ISLER := {
	"dis": [6, 11, "banyo/dis_fircasi", 2, "sabah"],
	"yemek": [11, 15, "ikonlar/elma", 1, "oglen"],
	"banyo": [17, 20, "banyo/sabun", 2, "aksam"],
	"uyku": [20, 30, "ikonlar/ay", 0, "gece"],          # 30 = ertesi gün 06.00
}
const ILK_BEKLEME := 7.0           # odaya girdikten ya da boşta kaldıktan sonra
const BALON_SN := 14.0
const ARA_SN := 100.0              # balon kaybolduktan sonra yeniden çıkmadan önce
const EN_COK := 3                  # aynı iş için bir oturumda en çok bu kadar kez sorulur

var ana
var pitir
var balon: Node2D
var is_adi := ""                   # balondaki iş
var bekleme := ILK_BEKLEME
var kalan := 0.0
var soruldu := {}                  # ad -> kaç kez balon çıktı
var saat_zorla := -1               # sınama için
var gun_zorla := ""                # sınama için
var sayac_basi := {}               # ad -> iş istenirkenki etkinlik sayacı


func _ready() -> void:
	z_index = 8
	balon = preload("res://scriptler/dusunce_balonu.gd").new()
	add_child(balon)
	pitir.beslendi.connect(func(_ad): bitti("yemek"))
	pitir.uyudu.connect(func(): bitti("uyku"))


func _saat() -> int:
	return saat_zorla if saat_zorla >= 0 else int(Time.get_time_dict_from_system()["hour"])


## Verilen saatin işi; o saatte iş yoksa "".
static func saatin_isi(saat: int) -> String:
	for ad in ISLER:
		var i: Array = ISLER[ad]
		if (saat >= i[0] and saat < i[1]) or (saat + 24 >= i[0] and saat + 24 < i[1]):
			return ad
	return ""


## Gece yarısından sonraki uyku isteği bir önceki akşama sayılır: 06.00'da yeni gün başlar.
func _gun() -> String:
	if gun_zorla != "":
		return gun_zorla
	var yerel: int = Time.get_unix_time_from_datetime_dict(Time.get_datetime_dict_from_system())
	return Time.get_date_string_from_unix_time(yerel - 6 * 3600)


func _kayit() -> Dictionary:
	var k: Dictionary = OyunDurumu.veri.get("rutin", {})
	if str(k.get("gun", "")) != _gun():
		k = {"gun": _gun(), "biten": []}
		OyunDurumu.veri["rutin"] = k
	return k


func yapildi_mi(ad: String) -> bool:
	return ad in _kayit()["biten"]


## Şu an istenecek iş: saatin işi, bugün yapılmadıysa ve yeterince sorulmadıysa.
func istek() -> String:
	var ad := saatin_isi(_saat())
	if ad == "" or yapildi_mi(ad) or int(soruldu.get(ad, 0)) >= EN_COK:
		return ""
	return ad


func _mesgul() -> bool:
	return ana.gecis or pitir.durum != pitir.Durum.DINLIYOR or ana.gardrop.acik_mi() or ana.album.acik_mi() \
		or ana.ebeveyn.acik_mi() or ana.dis.acik_mi() or ana._oyun_acik() or ana.banyo.iceride or ana.mutfak.mesgul \
		or (ana.giyin != null and ana.giyin.balon.visible)


func _process(delta: float) -> void:
	if ana == null:
		return
	_sayaclara_bak()
	if balon.visible:
		kalan -= delta
		balon.izle(pitir)
		if kalan <= 0.0 or ana.gecis or pitir.durum == pitir.Durum.UYKU or ana._oyun_acik() or ana.dis.acik_mi() \
				or (ana.giyin != null and ana.giyin.balon.visible) or istek() != is_adi:
			_gizle(ARA_SN)
		return
	if _mesgul():
		bekleme = maxf(bekleme, 3.0)
		return
	bekleme -= delta
	if bekleme <= 0.0:
		var ad := istek()
		if ad == "":
			bekleme = 20.0
		else:
			goster(ad)


func goster(ad: String) -> void:
	is_adi = ad
	soruldu[ad] = int(soruldu.get(ad, 0)) + 1
	kalan = BALON_SN
	sayac_basi[ad] = _sayac(ad)
	balon.goster(load("res://gorseller/%s.png" % ISLER[ad][2]), pitir)
	if soruldu[ad] == 1:
		Kelimeler.soyle(ISLER[ad][4], 0.3)


func _gizle(sonra: float) -> void:
	balon.visible = false
	bekleme = sonra


func _sayac(ad: String) -> int:
	return int(OyunDurumu.veri.get("etkinlik", {}).get(ad, 0))


## Diş ve banyo kendi sayaçlarını tutar; artınca iş yapılmış sayılır.
func _sayaclara_bak() -> void:
	for ad in ["dis", "banyo"]:
		var n := _sayac(ad)
		if sayac_basi.has(ad) and n > int(sayac_basi[ad]):
			bitti(ad)
		sayac_basi[ad] = n


func _unhandled_input(event: InputEvent) -> void:
	if not balon.visible or ana == null or ana.gecis:
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if balon.isabet(get_canvas_transform().affine_inverse() * event.position):
		get_viewport().set_input_as_handled()
		dokun()


## Balona dokunuldu: Pıtır işin odasına gider; gece ise uyku düğmesi parlar.
func dokun() -> void:
	var ad := is_adi
	if ad == "":
		return
	var hedef: int = ISLER[ad][3]
	_gizle(45.0)
	SesYoneticisi.efekt("pop", 0.12)
	Kelimeler.soyle(ISLER[ad][4], 0.1)
	if ana.oda != hedef:
		ana.oda_degistir(hedef)
	elif ad == "uyku":
		ana._parilt(ana.uyku_buton)
	else:
		pitir.ilgilen()


## Günün işi yapıldı (saatinde yapıldıysa): bir kez sevinir, o gün bir daha istenmez.
func bitti(ad: String) -> void:
	if saatin_isi(_saat()) != ad or yapildi_mi(ad):
		return
	var k := _kayit()
	k["biten"].append(ad)
	OyunDurumu.veri["rutin"] = k
	OyunDurumu.etkinlik_say("rutin")
	OyunDurumu.kaydet()
	if balon.visible:
		_gizle(ARA_SN)
	if ad != "uyku":
		get_tree().create_timer(1.6).timeout.connect(func():
			if pitir.durum == pitir.Durum.DINLIYOR:
				pitir.sevin("rutin"))
