extends Node2D
## Ana sahne: odalar (yatak odası ↔ mutfak ↔ banyo ↔ bahçe), odaya özel alt tepsiler (sürükle-bırak),
## atölye ve orman (kodla kurulur), hatıra albümü, oturum içi hafif ihtiyaç ipuçları, ebeveyn süre sınırı.
## Banyo ve bahçe betikleri ortak bir araç arayüzü sunar: ARACLAR, arac_tut, arac_dokun, arac_birak,
## girildi, cikildi. Yeni oda eklemek için aynı arayüzü sunup ODALAR'a eklemek yeterlidir.

const ODA_GENISLIK := 1080.0
const SAHNE := Vector2(1080, 1920)
const BANT := 480.0            # oda görselinin üstüne ve altına uzatılan kenar (1080x2880'e kadar yeter)
const TASMA := Vector2(900, 900)
const PERDE_RENGI := Color(1, 0.803, 0.706)
const GECIS_SURE := 0.9
const SURE_YOLU := "user://sure.cfg"
const ZEMIN_UST := 1290.0      # bunun altı zemin: dokununca Pıtır yürür
const YURU_SOL := 380.0
const YURU_SAG := 700.0
const ODA_RESMI := ["yatak", "mutfak", "banyo", "bahce", "atolye", "orman", "plaj", "yol"]
## Sahne dosyasında olmayan, kodla kurulan odalar: [ad, betik]. Sıra ODA_RESMI ile aynıdır.
const EK_ODALAR := [["atolye", "res://scriptler/atolye.gd"], ["orman", "res://scriptler/orman.gd"],
	["plaj", "res://scriptler/plaj.gd"], ["yol", "res://scriptler/yol.gd"]]
const ACLIK_SN := 240.0       # bu kadar süre yemeden oynanınca tek bir açlık ipucu (oturum içi)
const UYKU_SN := 480.0        # bu kadar uyanık kalınca tek bir esneme ipucu
const YIYECEK_DOKU := {
	"elma": "res://gorseller/ikonlar/elma.png", "muz": "res://gorseller/yiyecek/muz.png",
	"havuc": "res://gorseller/yiyecek/havuc.png", "sut": "res://gorseller/yiyecek/sut.png",
	"brokoli": "res://gorseller/yiyecek/brokoli.png",
}

@onready var pitir = $Pitir
@onready var kamera: Camera2D = $Kamera
@onready var yatak_odasi: Sprite2D = $Odalar/YatakOdasi
@onready var mutfak = $Odalar/Mutfak
@onready var banyo = $Odalar/Banyo
@onready var bahce = $Odalar/Bahce
@onready var album = $Album
@onready var esyalar = $Esyalar
@onready var bag = $Bag
@onready var gardrop = $Gardrop
@onready var hareket = $Hareket
@onready var dis = $DisFircalama
@onready var balonlar = $Odalar/YatakOdasi/Balonlar
@onready var balon_buton: Button = $UI/YatakButonlari/BalonButon
@onready var hareket_buton: Button = $UI/YatakButonlari/HareketButon
@onready var ui: CanvasLayer = $UI
@onready var yatak_butonlari: Control = $UI/YatakButonlari
@onready var uyku_buton: Button = $UI/YatakButonlari/UykuButon
@onready var sag_ok: TextureButton = $UI/SagOk
@onready var sol_ok: TextureButton = $UI/SolOk
@onready var ebeveyn = $EbeveynKapisi

var oda := 0                 # 0 yatak odası, 1 mutfak, 2 banyo, 3 bahçe
var gecis := false
var odalar := []             # oda betikleri / düğümleri, sırayla
var arka_planlar := []
var tepsiler := {}           # oda numarası -> HBoxContainer
var tepsi: HBoxContainer     # mutfak tepsisi
var balon_secim
var bul                      # "Bul bakalım" oyunu
var esle                     # "Eşini bul" oyunu
var resim                    # "Resim yap" tuvali
var golge                    # "Gölgesini bul" oyunu
var muzik                    # ksilofon
var yaz                      # harf ve rakam yazma
var dusun                    # farklı olan, örüntü, kaç tane
var duygu                    # iyi gel: Pıtır'ın derdine çare
var ogret                    # Pıtır'a öğret: evet / hayır
var paylas                   # eşit paylaştırma
var dukkan                   # yıldızla alışveriş
var soyle                    # söyle, Pıtır tekrar etsin
var yakala                   # düşenleri sepetle yakala
var eksik                    # hangisi eksik (görsel hafıza)
var terazi                   # kaç tane daha (toplamaya giriş)
var seksek                   # taşlara sırayla bas (sayı sırası)
var balik                    # söylenen rakamı taşıyan balığı tut
var yapboz                   # parçaları yerine sürükle
var labirent                 # Pıtır'ı hedefe götür
var ses_treni                # harfle başlayan resim vagona biner
var sayi_boya                # rakama göre boya
var ayikla                   # sepetlere ayırma (renk, boyut, yer)
var karistir                 # iki boyadan yeni renk
var havai                    # gece göğünde havai fişek
var pasta                    # doğum günü pastası, mum üfleme
var kardan_adam              # kartopu yuvarla, giydir
var uzay                     # roketle yıldız topla
var ucurtma                  # renkli kurdele yakala
var meyve_suyu               # blender
var dalis                    # denizaltıyla canlı ara
var yikama                   # oto yıkama
var pizza                    # pizza yap, pişir, ye
var kesif                    # keşfedilmemiş yerlerin parıltısı
var disko                    # yatak odasında dans partisi
var yatak                    # Pıtır'ın yattığı yer
var su                       # dere ve denizin dalgası
var fiskiye                  # bahçede renkli su ve gökkuşağı
var ruya                     # uyurken günün kelimeleri
var oyunlar: Array = []      # menüdeki sırayla
var gun_dugumu               # gün ışığı ve günün sürprizi
var gok                      # pencerelerde ve açık havada gece, gündüz, yağmur (gok.gd)
var giyin                    # havaya göre giyinme önerisi (giyin.gd)
var rutin                    # gün düzeni: saate göre istek balonu (rutin.gd)
var sovale                   # son resmin asılı durduğu, dokununca canlandığı şövale
var arkadas                  # ikinci dili söyleyen papağan
var egim                     # telefonu eğme ve sallama
var menu_dugme: Button       # oyun düğmelerini açıp kapatan tek düğme
var menu_acik := false
var park                     # oyun seçme ekranı
var oturum_sn := 0.0
var gunluk_sn := 0.0         # bugün oyunun açık kaldığı süre; kapatıp açınca sürer, gece yarısı sıfırlanır
var gun := ""
var sure_kayit_sayac := 0.0
var uyanik_sn := 0.0
var son_yemek_sn := 0.0
var aclik_ipucu := false
var uyku_ipucu := false
var sinir_doldu := false
var parilti := {}
var kayma := Vector2.ZERO    # sahnenin ekrandaki kayması (uzun ya da geniş ekranda)
var yan_perde: Array[ColorRect] = []

var suruklenen: TextureRect
var surukle_bas := Vector2.ZERO
var surukle_zaman := 0.0
var arac := ""               # elde tutulan banyo/bahçe aracı
var arac_kaynak: TextureRect
var arac_ekran := Vector2.ZERO
var arac_onceki := Vector2.ZERO


func _ready() -> void:
	Ayarlar.uygula()
	_sureyi_yukle()
	uyku_buton.button_down.connect(_uyku)
	odalar = [yatak_odasi, mutfak, banyo, bahce]
	arka_planlar = [yatak_odasi, mutfak.get_node("Arkaplan"), banyo.get_node("Arkaplan"), bahce.get_node("Arkaplan")]
	for e in EK_ODALAR:
		var d := Node2D.new()
		d.name = e[0].capitalize()
		d.position = Vector2(ODA_GENISLIK * odalar.size(), 0)
		d.set_script(load(e[1]))
		d.ana = self
		d.pitir = pitir
		var a := Sprite2D.new()
		a.name = "Arkaplan"
		a.texture = load("res://gorseller/odalar/%s.png" % e[0])
		a.position = SAHNE / 2.0
		d.add_child(a)
		$Odalar.add_child(d)
		odalar.append(d)
		arka_planlar.append(a)
	bahce_mevsimi(preload("res://scriptler/canlilik.gd").mevsim())
	sag_ok.pressed.connect(func(): oda_degistir(oda + 1))
	sol_ok.pressed.connect(func(): oda_degistir(oda - 1))
	for ok in [sag_ok, sol_ok]:             # okun üstünde gidilecek odanın resmi
		var r := TextureButton.new()
		r.name = "OdaResmi"
		r.ignore_texture_size = true
		r.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		r.position = Vector2(2, -112)
		r.size = Vector2(116, 116)
		r.pressed.connect(func(): ok.pressed.emit())
		ok.add_child(r)
	pitir.yuruyebilir = _yuruyebilir
	pitir.uyudu.connect(_uyudu)
	pitir.uyandi.connect(_uyandi)
	pitir.beslendi.connect(_beslendi)
	pitir.duraklatildi.connect(_araci_birak)
	$UI/YatakButonlari/GardropButon.pressed.connect(gardrop.ac)
	hareket_buton.button_down.connect(_hareket)
	hareket.bitti.connect(func(): hareket_buton.modulate = Color.WHITE)
	banyo.fircala_istendi.connect(dis.ac)
	balon_buton.button_down.connect(balonlar.bas)
	balon_buton.button_up.connect(_balon_birakildi)
	OyunDurumu.sifirlandi.connect(_balon_ikonu.call_deferred)
	balonlar.balon_uctu.connect(_balon_ikonu)
	balon_secim = preload("res://scriptler/balon_secim.gd").new()
	yatak_butonlari.add_child(balon_secim)
	balon_secim.kur(balonlar)
	balon_secim.secildi.connect(_balon_ikonu)
	balon_buton.button_down.connect(balon_secim.goster)
	_balon_ikonu()
	ebeveyn.bugun_dk = func() -> int: return int(gunluk_sn / 60.0)
	bul = preload("res://scriptler/bul.gd").new()
	add_child(bul)
	esle = preload("res://scriptler/esle.gd").new()
	add_child(esle)
	resim = preload("res://scriptler/resim.gd").new()
	add_child(resim)
	golge = preload("res://scriptler/golge.gd").new()
	add_child(golge)
	muzik = preload("res://scriptler/muzik.gd").new()
	add_child(muzik)
	yaz = preload("res://scriptler/yaz.gd").new()
	add_child(yaz)
	dusun = preload("res://scriptler/dusun.gd").new()
	add_child(dusun)
	duygu = preload("res://scriptler/duygu.gd").new()
	add_child(duygu)
	ogret = preload("res://scriptler/ogret.gd").new()
	add_child(ogret)
	paylas = preload("res://scriptler/paylas.gd").new()
	add_child(paylas)
	soyle = preload("res://scriptler/soyle.gd").new()
	soyle.pitir = pitir
	add_child(soyle)
	yakala = preload("res://scriptler/yakala.gd").new()
	add_child(yakala)
	eksik = preload("res://scriptler/eksik.gd").new()
	add_child(eksik)
	terazi = preload("res://scriptler/terazi.gd").new()
	add_child(terazi)
	seksek = preload("res://scriptler/seksek.gd").new()
	add_child(seksek)
	balik = preload("res://scriptler/balik.gd").new()
	add_child(balik)
	yapboz = preload("res://scriptler/yapboz.gd").new()
	add_child(yapboz)
	labirent = preload("res://scriptler/labirent.gd").new()
	add_child(labirent)
	ses_treni = preload("res://scriptler/tren.gd").new()
	add_child(ses_treni)
	sayi_boya = preload("res://scriptler/boya.gd").new()
	add_child(sayi_boya)
	ayikla = preload("res://scriptler/ayikla.gd").new()
	add_child(ayikla)
	karistir = preload("res://scriptler/karistir.gd").new()
	add_child(karistir)
	havai = preload("res://scriptler/havai.gd").new()
	add_child(havai)
	pasta = preload("res://scriptler/pasta.gd").new()
	pasta.pitir = pitir
	add_child(pasta)
	kardan_adam = preload("res://scriptler/kardan_adam.gd").new()
	add_child(kardan_adam)
	uzay = preload("res://scriptler/uzay.gd").new()
	add_child(uzay)
	ucurtma = preload("res://scriptler/ucurtma.gd").new()
	add_child(ucurtma)
	meyve_suyu = preload("res://scriptler/meyve_suyu.gd").new()
	add_child(meyve_suyu)
	dalis = preload("res://scriptler/dalis.gd").new()
	add_child(dalis)
	yikama = preload("res://scriptler/yikama.gd").new()
	add_child(yikama)
	pizza = preload("res://scriptler/pizza.gd").new()
	add_child(pizza)
	oyunlar = [bul, esle, golge, dusun, ogret, duygu, paylas, yakala, eksik, terazi, seksek, balik, yapboz, labirent, ses_treni, sayi_boya, ayikla, karistir, yaz, resim, muzik, havai, pasta, kardan_adam, uzay, ucurtma, meyve_suyu, dalis, yikama, pizza, soyle]
	dukkan = preload("res://scriptler/dukkan.gd").new()
	add_child(dukkan)
	dukkan.alindi.connect(_dukkandan_alindi)
	var sus := Node2D.new()                    # dükkândan alınan oda süsleri
	sus.name = "Sus"
	sus.position = -SAHNE / 2.0
	sus.set_script(preload("res://scriptler/sus.gd"))
	yatak_odasi.add_child(sus)
	yatak_odasi.move_child(sus, 0)
	gun_dugumu = preload("res://scriptler/gun.gd").new()
	gun_dugumu.ana = self
	add_child(gun_dugumu)
	gok = preload("res://scriptler/gok.gd").new()
	gok.ana = self
	add_child(gok)
	giyin = preload("res://scriptler/giyin.gd").new()
	giyin.ana = self
	giyin.pitir = pitir
	add_child(giyin)
	su = preload("res://scriptler/su.gd").new()
	su.ana = self
	add_child(su)
	yatak = preload("res://scriptler/yatak.gd").new()
	yatak.ana = self
	yatak.pitir = pitir
	yatak.position = -SAHNE / 2.0
	yatak_odasi.add_child(yatak)
	yatak_odasi.move_child(yatak, 0)
	pitir.yatak = yatak
	disko = preload("res://scriptler/disko.gd").new()
	disko.ana = self
	disko.pitir = pitir
	disko.position = -SAHNE / 2.0
	yatak_odasi.add_child(disko)
	fiskiye = preload("res://scriptler/fiskiye.gd").new()
	fiskiye.ana = self
	fiskiye.pitir = pitir
	bahce.add_child(fiskiye)
	ruya = preload("res://scriptler/ruya.gd").new()
	ruya.ana = self
	ruya.pitir = pitir
	add_child(ruya)
	pitir.uyudu.connect(ruya.basla)
	pitir.uyandi.connect(ruya.bitir)
	rutin = preload("res://scriptler/rutin.gd").new()
	rutin.ana = self
	rutin.pitir = pitir
	add_child(rutin)
	sovale = preload("res://scriptler/sovale.gd").new()
	sovale.ana = self
	sovale.pitir = pitir
	add_child(sovale)
	for b in [["civciv", "res://scriptler/civciv.gd"], ["karahindiba", "res://scriptler/karahindiba.gd"], ["bakim", "res://scriptler/bakim.gd"]]:
		var d: Node2D = load(b[1]).new()       # bahçenin kalıcı yuvası ve üflenen karahindibası
		d.name = b[0].capitalize()
		d.ana = self
		d.pitir = pitir
		if b[0] == "karahindiba":
			d.bahce = bahce
		if b[0] == "bakim":
			d.civciv = bahce.get_node("Civciv")
		bahce.add_child(d)
	_menu_kur()
	var canlilik := preload("res://scriptler/canlilik.gd").new()
	canlilik.ana = self
	add_child(canlilik)
	arkadas = preload("res://scriptler/arkadas.gd").new()
	arkadas.ana = self
	add_child(arkadas)
	egim = preload("res://scriptler/egim.gd").new()
	egim.ana = self
	egim.canlilik = canlilik
	yakala.egim_dugumu = egim
	add_child(egim)
	kesif = preload("res://scriptler/kesif.gd").new()
	kesif.ana = self
	add_child(kesif)
	dis.kok.visibility_changed.connect(_oyun_dugmeleri)
	for panel in [ebeveyn, album, gardrop, dukkan] + oyunlar:
		panel.acildi.connect(_panel_degisti)
		panel.kapandi.connect(_panel_degisti)
	Ayarlar.degisti.connect(_ayarlar_degisti)
	tepsi = _tepsi_kur(YIYECEK_DOKU, _yiyecek_girdi)
	tepsiler = {1: tepsi, 2: _tepsi_kur(banyo.ARACLAR, _arac_girdi), 3: _tepsi_kur(bahce.ARACLAR, _arac_girdi)}
	for i in odalar.size():                   # kodla kurulan odaların tepsisi (araç arayüzü sunuyorsa)
		if i > 3 and odalar[i].get_script().get_script_constant_map().has("ARACLAR"):
			tepsiler[i] = _tepsi_kur(odalar[i].ARACLAR, _arac_girdi)
	_oda_arayuzu()
	_bantlari_kur()
	get_viewport().size_changed.connect(_yerlesim)
	_yerlesim()


# ---------------------------------------------------------------------
# Ekran oranı: sahne 1080x1920 olarak ortada durur; daha uzun ekranda üstte ve altta kalan
# boşluğu odanın kendi kenarı doldurur, daha geniş ekranda (tablet) yanlar perdeyle kapanır.
# Arayüz katmanları sahneyle aynı miktarda kaydırılır: katman koordinatı = oda koordinatı.
# ---------------------------------------------------------------------

func _yerlesim() -> void:
	var g: Vector2 = get_viewport().get_visible_rect().size
	kayma = ((g - SAHNE) / 2.0).max(Vector2.ZERO)
	for k in [ui, gardrop, dis, album, dukkan, ebeveyn, arkadas, park] + oyunlar:
		k.offset = kayma
	yan_perde[0].size = Vector2(kayma.x, g.y)
	yan_perde[1].position.x = kayma.x + SAHNE.x
	yan_perde[1].size = Vector2(kayma.x + 2.0, g.y)


func _bantlari_kur() -> void:
	# her oda görselinin en üst ve en alt satırı, görselin dışına doğru uzatılır
	for a in arka_planlar:
		var doku: Texture2D = a.texture
		for ust in [true, false]:
			var b := Sprite2D.new()
			b.texture = doku
			b.region_enabled = true
			b.region_rect = Rect2(0, 1 if ust else doku.get_height() - 2, doku.get_width(), 1)
			b.scale.y = BANT
			b.position.y = (-1.0 if ust else 1.0) * (doku.get_height() + BANT) / 2.0
			b.z_index = -1
			a.add_child(b)
	var katman := CanvasLayer.new()
	katman.layer = 30
	add_child(katman)
	for i in 2:
		var p := ColorRect.new()
		p.color = PERDE_RENGI
		p.mouse_filter = Control.MOUSE_FILTER_STOP
		katman.add_child(p)
		yan_perde.append(p)
	# tam ekran paneller sahnenin dışını da kapatsın
	ebeveyn.perde.position = -TASMA
	ebeveyn.perde.size = SAHNE + TASMA * 2.0
	_dolgu(album, album.perde, album.perde.color)
	_dolgu(dukkan, dukkan.perde, dukkan.perde.color)
	_dolgu(dis, dis.kok, Color(0.99, 0.61, 0.34))


func _dolgu(katman: CanvasLayer, perde: Control, renk: Color) -> void:
	var d := ColorRect.new()
	d.color = renk
	d.position = -TASMA
	d.size = SAHNE + TASMA * 2.0
	d.visible = perde.visible
	perde.visibility_changed.connect(func(): d.visible = perde.visible)
	katman.add_child(d)
	katman.move_child(d, 0)


## Arayüz katmanındaki bir noktanın oda (dünya) karşılığı ve tersi.
func _ui_dunya(p: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() * (p + kayma)


func _dunya_ui(p: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform() * p - kayma


func _dinleme_guncelle() -> void:
	pitir.dinleme_engeli = ebeveyn.acik_mi() or album.acik_mi() or gardrop.acik_mi() or dukkan.acik_mi() or _oyun_acik() or menu_acik


func _panel_degisti() -> void:
	_dinleme_guncelle()
	if not gecis:
		_oda_arayuzu()


func _process(delta: float) -> void:
	if pitir.duraklatildi_mi or ebeveyn.acik_mi():
		return
	if arac != "" and suruklenen:
		var dunya: Vector2 = _ui_dunya(arac_ekran)
		odalar[oda].arac_tut(arac, dunya, delta, (arac_ekran - arac_onceki).length())
		arac_onceki = arac_ekran
	oturum_sn += delta
	_sureyi_say(minf(delta, 1.0))
	if pitir.durum == pitir.Durum.UYKU:
		uyanik_sn = 0.0
	else:
		uyanik_sn += delta
	var bosta: bool = pitir.durum == pitir.Durum.DINLIYOR and not gecis
	if not aclik_ipucu and bosta and oturum_sn - son_yemek_sn > ACLIK_SN:
		aclik_ipucu = true
		pitir.ipucu_aclik()
		_parilt(tepsi if oda == 1 else (sag_ok if oda == 0 else sol_ok))
	if not uyku_ipucu and bosta and uyanik_sn > UYKU_SN:
		uyku_ipucu = true
		pitir.esne()
		_parilt(uyku_buton if oda == 0 else sol_ok)
	if Ayarlar.sure_siniri > 0 and not sinir_doldu and gunluk_sn > Ayarlar.sure_siniri * 60.0:
		_sure_doldu()


# ---------------------------------------------------------------------
# Odalar
# ---------------------------------------------------------------------

func oda_degistir(yeni: int) -> void:
	if yeni == oda or yeni < 0 or yeni >= odalar.size() or gecis or pitir.durum == pitir.Durum.UYKU:
		return
	gecis = true
	SesYoneticisi.efekt("tik", 0.05)
	pitir.etkilesim()
	_araci_birak()
	esyalar._cekmeyi_birak()
	bag.cikildi()
	gardrop.kapat()
	dis.kapat()
	balonlar.birak()
	if odalar[oda].has_method("cikildi"):
		odalar[oda].cikildi()
	var sure := _gecis_suresi(absi(yeni - oda))
	oda = yeni
	Kelimeler.soyle("oda_" + ODA_RESMI[oda], sure * 0.6)
	sag_ok.visible = false
	sol_ok.visible = false
	yatak_butonlari.visible = false
	menu_acik = false
	park.goster(false)
	_dinleme_guncelle()
	menu_dugme.visible = false
	for o in oyunlar:
		o.dugme.visible = false
	for t in tepsiler.values():
		t.visible = false
	var hedef_x := 540.0 + ODA_GENISLIK * yeni
	var tw := create_tween()
	tw.tween_property(kamera, "position:x", hedef_x, sure).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pitir.yuru(hedef_x, sure)
	await tw.finished
	gecis = false
	_oda_arayuzu()
	if odalar[oda].has_method("girildi"):
		odalar[oda].girildi()
	esyalar.odaya_girildi(oda)
	bag.odaya_girildi(oda)


## Zemine dokununca Pıtır oraya yürür. Bütün oda düğümlerinden sonra çalışır: eşyaya dokunuş buraya düşmez.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or gecis:
		return
	var p: Vector2 = get_canvas_transform().affine_inverse() * event.position
	if p.y > ZEMIN_UST and p.y < 1700.0 and pitir.durum in [pitir.Durum.DINLIYOR, pitir.Durum.TEPKI]:
		if not _yuruyebilir():
			if pitir.durum == pitir.Durum.DINLIYOR:
				pitir.ilgilen()          # küvette ya da tarif sürerken: yürümez ama dokunuş cevapsız kalmaz
			return
		pitir.git(ODA_GENISLIK * oda + clampf(p.x - ODA_GENISLIK * oda, YURU_SOL, YURU_SAG))


## Bahçenin resmi mevsime göre değişir (araclar/mevsim_uret.py): kış karlı, sonbahar sarı, ilkbahar çiçekli.
func bahce_mevsimi(mevsim: String) -> void:
	var yol := "res://gorseller/odalar/bahce_%s.png" % mevsim
	if mevsim == "yaz" or not ResourceLoader.exists(yol):
		yol = "res://gorseller/odalar/bahce.png"
	var arka: Sprite2D = arka_planlar[3]
	arka.texture = load(yol)
	for c in arka.get_children():              # sahnenin dışına taşan bantlar da aynı resimden
		if c is Sprite2D and c.region_enabled and c.z_index == -1:
			c.texture = arka.texture


func _yuruyebilir() -> bool:
	return not (gecis or gardrop.acik_mi() or album.acik_mi() or dukkan.acik_mi() or banyo.iceride or mutfak.mesgul or mutfak.teklif != null \
		or bahce.top_durum != "yerde")


func _gecis_suresi(oda_farki: int) -> float:
	return GECIS_SURE + 0.45 * (oda_farki - 1)


## Dükkândan alınan giysiyi Pıtır hemen giyer.
func _dukkandan_alindi(raf: String, ad: String) -> void:
	if raf == "giysi" and pitir.KOZMETIK.has(ad):
		var yuva: String = pitir.KOZMETIK[ad][0]
		OyunDurumu.giy(yuva, ad)
		pitir.kozmetik_degisti(yuva, true)


func _oyun_acik() -> bool:
	return oyunlar.any(func(o): return o.acik_mi())


## Sol üstteki menü düğmesi: dört renkli kare. Dokununca oyun parkı (oyun seçme ekranı) açılır.
func _menu_kur() -> void:
	menu_dugme = Button.new()
	menu_dugme.position = Vector2(24, 158)
	menu_dugme.size = Vector2(124, 124)
	menu_dugme.pivot_offset = menu_dugme.size / 2.0
	var st := StyleBoxFlat.new()
	st.bg_color = Color(1, 0.96, 0.88, 0.95)
	st.border_color = Color(0.31, 0.11, 0.02)
	st.set_border_width_all(6)
	st.set_corner_radius_all(62)
	st.shadow_color = Color(0, 0, 0, 0.14)
	st.shadow_size = 6
	for ad in ["normal", "hover", "pressed", "focus"]:
		menu_dugme.add_theme_stylebox_override(ad, st)
	var renkler := [Color(0.93, 0.24, 0.22), Color(1.0, 0.84, 0.2), Color(0.25, 0.56, 0.96), Color(0.36, 0.76, 0.36)]
	for i in 4:
		var k := Panel.new()
		k.position = Vector2(32 + (i % 2) * 33, 32 + (i / 2) * 33)
		k.size = Vector2(27, 27)
		k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ks := StyleBoxFlat.new()
		ks.bg_color = renkler[i]
		ks.border_color = st.border_color
		ks.set_border_width_all(3)
		ks.set_corner_radius_all(8)
		k.add_theme_stylebox_override("panel", ks)
		menu_dugme.add_child(k)
	menu_dugme.pressed.connect(_menu_degistir)
	ui.add_child(menu_dugme)
	park = preload("res://scriptler/oyun_parki.gd").new()
	park.ana = self
	park.kapat_istendi.connect(_menu_degistir)
	add_child(park)


func _menu_degistir() -> void:
	SesYoneticisi.efekt("tik", 0.05)
	_bas_animasyonu(menu_dugme)
	menu_acik = not menu_acik
	_panel_degisti()                      # park açıkken Pıtır görünmez: mikrofon da dinlemesin
	if menu_acik:
		park.canlandir()


## Menü ve oyun düğmeleri: uyku, geçiş ve açık panel sırasında görünmez.
func _oyun_dugmeleri() -> void:
	var g: bool = pitir.durum != pitir.Durum.UYKU and not gecis and not _oyun_acik() \
		and not album.acik_mi() and not ebeveyn.acik_mi() and not dis.acik_mi() and not dukkan.acik_mi()
	menu_dugme.visible = g
	dukkan.dugme.visible = g and not menu_acik
	park.goster(menu_acik and (g or _oyun_acik()))      # oyun kapanınca yeniden parka dönülür
	for o in oyunlar:
		o.dugme.visible = g and menu_acik and not (o.has_method("gizli_mi") and o.gizli_mi())


func _oda_arayuzu() -> void:
	var uyuyor: bool = pitir.durum == pitir.Durum.UYKU
	yatak_butonlari.visible = oda == 0 and not gardrop.acik_mi()
	for n in tepsiler:
		tepsiler[n].visible = n == oda
	sag_ok.visible = oda < odalar.size() - 1 and not uyuyor and not gardrop.acik_mi()
	sol_ok.visible = oda > 0 and not uyuyor
	_oyun_dugmeleri()
	pitir.oda = arka_planlar[oda]
	for y in [[sag_ok, oda + 1], [sol_ok, oda - 1]]:
		if y[1] >= 0 and y[1] < ODA_RESMI.size():
			var ikon := "res://gorseller/ikonlar/oda_%s.png" % ODA_RESMI[y[1]]
			y[0].get_node("OdaResmi").texture_normal = load(ikon) if ResourceLoader.exists(ikon) else null


func _uyku() -> void:
	SesYoneticisi.efekt("tik", 0.05)
	_bas_animasyonu(uyku_buton)
	pitir.uyku_dugmesi()


func _hareket() -> void:
	SesYoneticisi.efekt("tik", 0.05)
	_bas_animasyonu(hareket_buton)
	hareket.dugme()
	if hareket.calisiyor:
		hareket_buton.modulate = Color(0.8, 1.0, 0.75)


func _balon_birakildi() -> void:
	balonlar.birak()
	_bas_animasyonu(balon_buton)


## Balon düğmesi sıradaki balonu gösterir.
func _balon_ikonu() -> void:
	var b: Array = balonlar.siradaki()
	balon_buton.get_node("Dolgu").texture = load("res://gorseller/balon/%s_dolgu.png" % b[0])
	balon_buton.get_node("Dolgu").modulate = b[1]
	balon_buton.get_node("Cizgi").texture = load("res://gorseller/balon/%s_cizgi.png" % b[0])


func _uyudu() -> void:
	menu_acik = false
	_dinleme_guncelle()
	gardrop.kapat()
	uyku_ipucu = false
	_parilti_durdur(uyku_buton)
	_parilti_durdur(sol_ok)
	uyku_buton.modulate = Color(1, 1, 0.7)
	_oda_arayuzu()


func _uyandi() -> void:
	uyku_buton.modulate = Color.WHITE
	uyanik_sn = 0.0
	_oda_arayuzu()


func _beslendi(_ad: String) -> void:
	son_yemek_sn = oturum_sn
	aclik_ipucu = false
	for c in [sag_ok, sol_ok, tepsi]:
		_parilti_durdur(c)


# ---------------------------------------------------------------------
# Süre sınırı (ebeveyn ayarı)
# ---------------------------------------------------------------------

func _sure_doldu() -> void:
	sinir_doldu = true
	menu_acik = false
	_panel_degisti()
	for o in oyunlar:
		o.kapat()
	if oda != 0:
		while gecis:
			await get_tree().process_frame
		var sure := _gecis_suresi(oda)
		oda_degistir(0)
		await get_tree().create_timer(sure + 0.2).timeout
	pitir.esne()
	await get_tree().create_timer(1.4).timeout
	if sinir_doldu:                      # bu arada ebeveyn süreyi uzatmış olabilir
		pitir.dinlenmeye_gec()


func _bugun() -> String:
	return Time.get_date_string_from_system()


func _sureyi_yukle() -> void:
	gun = _bugun()
	var c := ConfigFile.new()
	if c.load(SURE_YOLU) != OK:
		return
	var kayitli := str(c.get_value("sure", "gun", ""))
	if kayitli >= gun:                   # aynı gün; saat geri alındıysa da sayaç sıfırlanmaz
		gun = kayitli
		gunluk_sn = float(c.get_value("sure", "sn", 0.0))


func _sureyi_kaydet() -> void:
	var c := ConfigFile.new()
	c.set_value("sure", "gun", gun)
	c.set_value("sure", "sn", gunluk_sn)
	c.save(SURE_YOLU)


func _sureyi_say(delta: float) -> void:
	if not sinir_doldu:
		gunluk_sn += delta
	sure_kayit_sayac += delta
	if sure_kayit_sayac < 10.0:
		return
	sure_kayit_sayac = 0.0
	_gunu_denetle()
	_sureyi_kaydet()


## Yeni gün: sayaç sıfırlanır; Pıtır dinleniyorsa artık uyandırılabilir.
func _gunu_denetle() -> void:
	if _bugun() > gun:
		gun = _bugun()
		gunluk_sn = 0.0
		_ayarlar_degisti()


func _notification(what: int) -> void:
	if gun != "" and what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		_sureyi_kaydet()


func _ayarlar_degisti() -> void:
	if sinir_doldu and (Ayarlar.sure_siniri == 0 or gunluk_sn < Ayarlar.sure_siniri * 60.0):
		sinir_doldu = false
		pitir.dinlenmeyi_bitir()


# ---------------------------------------------------------------------
# Yiyecek tepsisi: dokun = Pıtır'a yedir, sürükle = kaseye ya da Pıtır'a bırak
# ---------------------------------------------------------------------

func _tepsi_kur(ogeler: Dictionary, girdi: Callable) -> HBoxContainer:
	var kap := HBoxContainer.new()
	kap.position = Vector2(30, 1710)
	kap.size = Vector2(1020, 180)
	kap.add_theme_constant_override("separation", 22)
	kap.alignment = BoxContainer.ALIGNMENT_CENTER
	ui.add_child(kap)
	var stil: StyleBox = uyku_buton.get_theme_stylebox("normal")
	for ad in ogeler:
		var kutu := PanelContainer.new()
		kutu.add_theme_stylebox_override("panel", stil)
		kutu.custom_minimum_size = Vector2(176, 176)
		var t := TextureRect.new()
		t.texture = load(ogeler[ad])
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(150, 150)
		t.gui_input.connect(girdi.bind(ad, t))
		kutu.add_child(t)
		kap.add_child(kutu)
	return kap


func _surukleme_resmi(kaynak: TextureRect, ekran: Vector2) -> void:
	surukle_bas = ekran
	surukle_zaman = Time.get_ticks_msec() / 1000.0
	suruklenen = TextureRect.new()
	suruklenen.texture = kaynak.texture
	suruklenen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	suruklenen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	suruklenen.size = Vector2(170, 170)
	suruklenen.pivot_offset = suruklenen.size / 2
	suruklenen.position = ekran - suruklenen.size / 2
	suruklenen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(suruklenen)
	kaynak.modulate.a = 0.35


func _kisa_dokunus(ekran: Vector2) -> bool:
	return (ekran - surukle_bas).length() < 40.0 and Time.get_ticks_msec() / 1000.0 - surukle_zaman < 0.5


func _tepsiye_don(s: TextureRect, kaynak: TextureRect) -> void:
	var tw := s.create_tween()
	tw.tween_property(s, "position", kaynak.global_position + kaynak.size / 2 - s.size / 2, 0.25)
	tw.parallel().tween_property(s, "modulate:a", 0.0, 0.25)
	tw.tween_callback(s.queue_free)


# ---------------------------------------------------------------------
# Banyo ve bahçe araçları: elde tutuldukça odanın arac_tut'u her karede çalışır
# ---------------------------------------------------------------------

func _arac_girdi(event: InputEvent, ad: String, kaynak: TextureRect) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var ekran: Vector2 = kaynak.global_position + event.position
		if event.pressed:
			if suruklenen or gecis:
				return
			pitir.etkilesim()
			SesYoneticisi.efekt("tik", 0.1, -6.0)
			_surukleme_resmi(kaynak, ekran)
			arac = ad
			arac_kaynak = kaynak
			arac_ekran = ekran
			arac_onceki = ekran
		elif arac != "" and suruklenen:
			var oge := arac
			var yerine_kondu := false
			if _kisa_dokunus(ekran):
				odalar[oda].arac_dokun(oge)
			else:
				yerine_kondu = odalar[oda].arac_birak(oge, _ui_dunya(ekran))
			_araci_birak(yerine_kondu)
	elif event is InputEventMouseMotion and arac != "" and suruklenen:
		arac_ekran = kaynak.global_position + event.position
		suruklenen.position = arac_ekran - suruklenen.size / 2


## Eldeki aracı ya da yiyeceği güvenle bırakır (oda değişimi, arka plana geçiş, normal bırakma).
func _araci_birak(yerine_kondu: bool = false) -> void:
	if suruklenen:
		if arac_kaynak and not yerine_kondu:
			_tepsiye_don(suruklenen, arac_kaynak)
		else:
			suruklenen.queue_free()
	if arac_kaynak:
		arac_kaynak.modulate.a = 1.0
	suruklenen = null
	arac = ""
	arac_kaynak = null


func _yiyecek_girdi(event: InputEvent, ad: String, kaynak: TextureRect) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var ekran: Vector2 = kaynak.global_position + event.position
		if event.pressed:
			if suruklenen or gecis:
				return
			pitir.etkilesim()
			SesYoneticisi.efekt("tik", 0.1, -6.0)
			_surukleme_resmi(kaynak, ekran)
			arac_kaynak = kaynak
		elif suruklenen:
			kaynak.modulate.a = 1.0
			var s := suruklenen
			suruklenen = null
			arac_kaynak = null
			if _kisa_dokunus(ekran):
				_yedir(ad, s)
				return
			var dunya: Vector2 = _ui_dunya(ekran)
			if mutfak.birak(ad, dunya):
				s.queue_free()
			else:
				_tepsiye_don(s, kaynak)
	elif event is InputEventMouseMotion and suruklenen:
		suruklenen.position = kaynak.global_position + event.position - suruklenen.size / 2


## Dokunulan yiyecek Pıtır'ın ağzına uçar ve yenir.
func _yedir(ad: String, s: TextureRect) -> void:
	var agiz_ekran: Vector2 = _dunya_ui(pitir.agiz_global())
	var tw := s.create_tween().set_parallel()
	tw.tween_property(s, "position", agiz_ekran - s.size / 2, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(s, "scale", Vector2(0.5, 0.5), 0.35)
	tw.chain().tween_callback(func():
		s.queue_free()
		pitir.ye(ad))


# ---------------------------------------------------------------------
# Küçük yardımcılar
# ---------------------------------------------------------------------

func _bas_animasyonu(b: Control) -> void:
	b.pivot_offset = b.size / 2
	var tw := create_tween()
	tw.tween_property(b, "scale", Vector2(0.88, 0.88), 0.06)
	tw.tween_property(b, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Bir arayüz öğesine yumuşak parıltı verir (ipucu); ısrar etmez, 12 sn sonra kendiliğinden söner.
func _parilt(c: CanvasItem) -> void:
	_parilti_durdur(c)
	var tw := create_tween().set_loops(15)
	tw.tween_property(c, "modulate", Color(1.35, 1.25, 0.9), 0.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(c, "modulate", Color.WHITE, 0.4).set_trans(Tween.TRANS_SINE)
	parilti[c] = tw


func _parilti_durdur(c: CanvasItem) -> void:
	if parilti.has(c):
		var tw: Tween = parilti[c]
		if tw and tw.is_valid():
			tw.kill()
		parilti.erase(c)
		c.modulate = Color.WHITE
