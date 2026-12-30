extends Node2D
## Pıtır bileşeni – pozlar, ses taklidi, dokunma, okşama, ağırlıklı tepkiler, olay zincirleri,
## ritim arayüzü, animasyon, parçacık ve sesler (Godot 4.x)
##
## Sahne:  Pitir (bu script; konumu ayaklarının bastığı nokta)
##           └─ Nefes (Node2D)          nefes alma ve sallanma
##                └─ Govde (Sprite2D)    tepki hareketleri
##                     └─ Sapka (Sprite2D, kodla eklenir)
## Gerekli autoload'lar: SesYoneticisi, OyunDurumu

signal tepki_basladi(ad: String)
signal dokunuldu(bolge: String)     # çocuk Pıtır'a dokundu (ritim oyunu bunu dinleyip kendini kapatır)
signal bosta_kaldi                  # uzun süre etkileşim yok: tek bir davet zamanı
signal duraklatildi                 # uygulama arka plana geçti
signal uyudu
signal uyandi
signal beslendi(ad: String)         # bir yiyecek ya da içecek yendi (açlık ipucu kapanır)

@export_group("Ses algılama")
@export var esik_db: float = -35.0
@export var gurultu_payi_db: float = 14.0
## Oyunun kendi sesi hoparlörden mikrofona döner; çocuğun sesi bu yankıyı en az bu kadar aşmalıdır.
@export var yanki_payi_db: float = 8.0
@export var sessizlik_suresi: float = 0.8
@export var max_konusma: float = 6.0
@export var bekleme_yenileme: float = 5.0

@export_group("Pıtır'ın sesi")
@export_range(1.0, 2.5, 0.05) var tizlik: float = 1.6
@export var agiz_esik_db: float = -28.0

@export_group("Görseller")
@export var normal_tex: Texture2D
@export var goz_kapali_tex: Texture2D
@export var dinliyor_tex: Texture2D
@export var konusuyor_tex: Texture2D
@export var gidiklanma_tex: Texture2D
@export var hapsirma_tex: Texture2D
@export var yemek_tex: Texture2D
@export var uyku_tex: Texture2D
@export var kasima_tex: Texture2D          # henüz yok: gelince burun tepkisine otomatik katılır
@export var burun_kapatma_tex: Texture2D   # henüz yok: gelince burun tepkisine otomatik katılır
@export var oda: CanvasItem

@export_group("Dokunma bölgeleri (görsel pikseli, 1024x1024)")
@export var burun_merkez := Vector2(504, 486)
@export var burun_yaricap := 55.0
@export var gobek_alani := Rect2(410, 740, 190, 160)
@export var kafa_alt_sinir := 400.0
@export var agiz_noktasi := Vector2(504, 560)
@export var kafa_ustu := Vector2(512, 70)
@export var pati_noktasi := Vector2(560, 760)

@export_group("Davranış")
## Buruna dokunma tepkileri ve başlangıç ağırlıkları (testte ayarlanır, GDD P0-02).
@export var burun_agirliklari := {"hapsirma": 35, "kasima": 20, "sasirma": 20, "kikirdama": 15, "kapatma": 10}
@export var davet_araligi := Vector2(30.0, 45.0)   # boşta ilk davet için bekleme (sn)

const EFEKT_DOKU := "res://gorseller/efektler/%s.png"
const YIYECEK_DOKU := {
	"elma": "res://gorseller/ikonlar/elma.png", "muz": "res://gorseller/yiyecek/muz.png",
	"havuc": "res://gorseller/yiyecek/havuc.png", "sut": "res://gorseller/yiyecek/sut.png",
	"brokoli": "res://gorseller/yiyecek/brokoli.png",
	"armut": "res://gorseller/yiyecek/armut.png", "cilek": "res://gorseller/yiyecek/cilek.png",
}
const PARCACIK_OLCEK := 1.8
## Kozmetiklerin her pozdaki yeri: [görsel pikseli, dönüş]. Listede olmayan pozda o kozmetik gizlenir.
## Yeni bir poz karesi gelince buraya bir satır eklenir (önizleme: araclar/sapka_dene.py).
const KOZMETIK_YERI := {
	"sapka": {
		"dans_1": [Vector2(507, 210), 0.0], "dans_2": [Vector2(517, 222), 0.0], "el_sallama_1": [Vector2(506, 254), 0.0],
		"el_sallama_2": [Vector2(509, 236), 0.0], "ziplama": [Vector2(507, 264), 0.0],
		"normal": [Vector2(506, 262), 0.0], "konusuyor": [Vector2(506, 262), 0.0], "dinliyor": [Vector2(470, 272), -0.28],
		"gidiklanma": [Vector2(508, 255), 0.0], "hapsirma": [Vector2(508, 268), 0.0], "yemek": [Vector2(508, 252), 0.0],
		"alkis": [Vector2(506, 262), 0.0], "brokoli_yuz": [Vector2(509, 261), 0.0], "burun_kapatma": [Vector2(508, 259), 0.0],
		"esneme": [Vector2(503, 275), 0.0], "gosterme": [Vector2(506, 262), 0.0], "goz_kapali": [Vector2(505, 261), 0.0],
		"icme": [Vector2(511, 264), 0.0], "kasima": [Vector2(506, 261), 0.0], "merak_yana": [Vector2(557, 268), -0.28],
		"oksanma": [Vector2(448, 288), -0.28], "ritim_vurus": [Vector2(519, 261), 0.0], "sasirma": [Vector2(510, 262), 0.0],
		"sevinc": [Vector2(506, 262), 0.0], "sulama": [Vector2(507, 263), 0.0], "uykulu": [Vector2(503, 268), 0.0],
		"yemek_bos": [Vector2(506, 262), 0.0], "yurume_1": [Vector2(506, 262), 0.0], "yurume_2": [Vector2(506, 262), 0.0],
		"yan_bak": [Vector2(560, 262), 0.06], "yan_yuru_1": [Vector2(545, 262), 0.05], "yan_yuru_2": [Vector2(545, 265), 0.05], "uzanma": [Vector2(540, 268), 0.10], "tasima": [Vector2(508, 240), 0.00], "saklanma": [Vector2(508, 240), 0.00], "oturma": [Vector2(510, 250), 0.00],
	},
	"gozluk": {
		"dans_1": [Vector2(515, 363), 0.0], "dans_2": [Vector2(523, 375), 0.0], "el_sallama_1": [Vector2(509, 425), 0.0],
		"el_sallama_2": [Vector2(512, 420), 0.0], "ziplama": [Vector2(509, 422), 0.0],
		"normal": [Vector2(509, 449), 0.0], "konusuyor": [Vector2(509, 449), 0.0], "dinliyor": [Vector2(521, 433), -0.26],
		"gidiklanma": [Vector2(514, 441), 0.0], "hapsirma": [Vector2(517, 347), 0.0], "yemek": [Vector2(513, 430), 0.0],
		"alkis": [Vector2(509, 449), 0.0], "brokoli_yuz": [Vector2(512, 448), 0.0], "gosterme": [Vector2(509, 448), 0.0],
		"goz_kapali": [Vector2(508, 448), 0.0], "icme": [Vector2(514, 452), 0.0], "merak_yana": [Vector2(640, 512), -0.16],
		"oksanma": [Vector2(499, 448), -0.26], "ritim_vurus": [Vector2(522, 448), 0.0], "sasirma": [Vector2(513, 449), 0.0],
		"sevinc": [Vector2(509, 448), 0.0], "sulama": [Vector2(510, 450), 0.0], "uykulu": [Vector2(505, 452), 0.0],
		"yemek_bos": [Vector2(509, 450), 0.0], "yurume_1": [Vector2(509, 450), 0.0], "yurume_2": [Vector2(509, 450), 0.0],
		"yan_bak": [Vector2(622, 452), 0.00], "yan_yuru_1": [Vector2(615, 430), 0.00], "yan_yuru_2": [Vector2(602, 430), 0.00], "uzanma": [Vector2(632, 422), -0.18], "tasima": [Vector2(507, 425), 0.00], "oturma": [Vector2(510, 446), 0.00],
	},
	"boyun": {
		"el_sallama_1": [Vector2(512, 630), 0.0], "el_sallama_2": [Vector2(514, 628), 0.0], "ziplama": [Vector2(512, 645), 0.0],
		"normal": [Vector2(506, 640), 0.0], "konusuyor": [Vector2(506, 640), 0.0], "dinliyor": [Vector2(518, 640), -0.05],
		"gidiklanma": [Vector2(513, 634), 0.0], "hapsirma": [Vector2(515, 620), 0.0], "uyku": [Vector2(498, 648), 0.0],
		"goz_kapali": [Vector2(505, 639), 0.0], "merak_yana": [Vector2(605, 639), -0.05], "oksanma": [Vector2(496, 645), -0.05],
		"ritim_vurus": [Vector2(519, 639), 0.0], "sasirma": [Vector2(510, 640), 0.0], "sevinc": [Vector2(506, 640), 0.0],
		"uykulu": [Vector2(503, 650), 0.0], "yemek_bos": [Vector2(506, 640), 0.0], "yurume_1": [Vector2(506, 640), 0.0],
		"yurume_2": [Vector2(506, 640), 0.0],
		"yan_bak": [Vector2(560, 635), 0.00], "yan_yuru_1": [Vector2(585, 625), 0.00], "yan_yuru_2": [Vector2(575, 625), 0.00], "uzanma": [Vector2(560, 620), -0.10], "tasima": [Vector2(508, 625), 0.00], "saklanma": [Vector2(508, 640), 0.00], "oturma": [Vector2(510, 625), 0.00],
	},
}
## Kozmetik listesi: yuva ve ölçek. Dosya: gorseller/kozmetik/<ad>.png (512x512, yuvanın yerleşim kuralıyla).
const KOZMETIK := {
	"kasket": ["sapka", 0.68], "davulcu_sapkasi": ["sapka", 0.68], "asci_sapkasi": ["sapka", 0.68],
	"cicek_taci": ["sapka", 0.68], "tac": ["sapka", 0.68], "kurbaga_sapka": ["sapka", 0.68], "kis_beresi": ["sapka", 0.68],
	"yagmur_sapkasi": ["sapka", 0.68],
	"korsan_sapkasi": ["sapka", 0.68], "sihirbaz_sapkasi": ["sapka", 0.68], "parti_kulahi": ["sapka", 0.68],
	"gozluk_gunes": ["gozluk", 0.98], "gozluk_kalp": ["gozluk", 0.98], "madalya": ["boyun", 0.5],
	"gozluk_yuvarlak": ["gozluk", 0.98], "gozluk_yildiz": ["gozluk", 0.98],
	"papyon": ["boyun", 0.42], "atki": ["boyun", 0.62], "can_tasma": ["boyun", 0.5],
}
const KOZMETIK_CAPA := {"sapka": 0.85, "gozluk": 0.5, "boyun": 0.25}   # tuval yüksekliğinin oranı
const KARE_YOLU := "res://gorseller/karakter/%s.png"
const KARE_ONBELLEK := 8
const BOLGE_KELIME := {"burun": "burun", "gobek": "gobek", "kafa": "bas"}   # dokunulan yer -> kelimeler.gd
const MASKE_YOLU := "res://gorseller/karakter/maske/%s.png"
const ZEMIN_Y := 1610.0
const SAPKA_YER_KONUMU := Vector2(250, -20)   # Pitir'e göre yerdeki konum

enum Durum { DINLIYOR, KAYDEDIYOR, KONUSUYOR, BEKLIYOR, TEPKI, UYKU, RITIM, OYUN }
var _kare_sirasi: Array[String] = []      # isteğe bağlı karelerin son kullanım sırası
var durum: Durum = Durum.BEKLIYOR

@onready var nefes: Node2D = $Nefes
@onready var govde: Sprite2D = $Nefes/Govde

# ses
var mic_bus: int
var ses_bus: int
var capture: AudioEffectCapture
var kayit: AudioEffectRecord
var mic_oynatici: AudioStreamPlayer
var ses_oynatici: AudioStreamPlayer
var horlama: AudioStreamPlayer
var kayit_bas_zamani := 0.0
var konusma_bas := 0.0
var son_ses := 0.0
var zemin_db := -60.0
var cikis_db := -80.0                  # oyunun kendi sesinin (müzik, efekt, kelime) tutulmuş tepe düzeyi
var yanki_esik := -80.0                # üfleme anında geçerli ek eşik (karahindiba okur)
var yanki_farki := 6.0                 # mikrofona dönen yankı eksi çıkış düzeyi; cihazda dinlerken öğrenilir

# animasyon
var temel_olcek := Vector2.ONE
var hareket: Tween
var nefes_tw: Tween
var sallanma_tw: Tween
var sira := 0
var kirpma_sayac := 3.0
var sallanma_sayac := 10.0
var davet_sayac := 35.0
var zzz_sayac := 0.0
var _dokular := {}
var son_burun_tepkisi := ""
var duraklatildi_mi := false
var mikrofon_acik := true       # Ayarlar'dan gelir
var ufleme := false             # üfleme anı (karahindiba): taklit durur, mikrofon seviyesi mik_db'ye yazılır
var mik_db := -80.0
var dinleme_engeli := false     # ebeveyn paneli açıkken vb. geçici olarak dinleme
var az_hareket := false         # Ayarlar'dan gelir
var yon := 1.0                # yan pozlarda baktığı taraf: 1 sağ, -1 sol (kare aynalanır)
var yuruyor := false          # oda içinde bir yere yürüyor; her yeni tepki yürüyüşü keser
var yuruyebilir := func() -> bool: return true    # ana.gd verir
var son_etkilesim := 0.0
var ucan_sapka: Sprite2D       # havadaki şapka
var sapka_macerasi := false    # şapkayı rüzgâr götürdü: konduğu yerde sallanır
var saklaniyor := false       # ce-e: gözlerini kapattı, çocuk bekleniyor
var ce_hakki := 0
var son_bosta := ""
var eli_dolu := false          # saksı taşıyor (esyalar.gd)
var yatak                       # yatak.gd: varsa uyumak için yatağa gider
var kalkiyor := false           # yataktan inerken: yürüme komutu beklemez, yok sayılır
var dinlenme_kilidi := false    # süre sınırı doldu: Pıtır uyur ve uyanmaz

# dokunma / okşama
var basili := false
var kafa_basili := false
var surukleme := 0.0
var oksaniyor := false
var oksama_sayac := 0.0

# şapka
var sapka: Sprite2D
var takilar := {}               # yuva -> Sprite2D
var sapka_yerde: Sprite2D
var sapka_ucuyor := false
var sapka_gizli := false        # banyoda şapka çıkar

# üstündeki lekeler ve köpük (Govde'nin çocuğu: Pıtır'la birlikte hareket eder)
var ustu: Node2D
var lekeler: Array[Sprite2D] = []
var kopukler: Array[Sprite2D] = []
var islak := false
var kopuk_sapkasi := false
var uykulu := false                # uykululuk ipucundan sonra, çocuk dokunana kadar
var konum_tw: Tween
var icecek_ust: Sprite2D           # içme pozundaki içeceğin boyanan katmanı
var gosterme_sayac := 28.0
const LEKE_YERLERI := [Vector2(430, 960), Vector2(585, 900), Vector2(372, 590), Vector2(505, 850), Vector2(640, 610), Vector2(420, 780)]
const EN_COK_KOPUK := 16


func _ready() -> void:
	Kelimeler.pitir = self
	temel_olcek = govde.scale
	kasima_tex = kare("kasima", kasima_tex)
	burun_kapatma_tex = kare("burun_kapatma", burun_kapatma_tex)
	_buslari_kur()
	_oynaticilari_kur()
	_sapka_kur()
	_gorsel(normal_tex)
	if OS.get_name() == "Android":
		get_tree().on_request_permissions_result.connect(_izin_sonucu)
		OS.request_permissions()
	_mic_baslat()
	_nefes_baslat(1.0)
	davet_sayac = randf_range(davet_araligi.x, davet_araligi.y)
	Ayarlar.degisti.connect(_ayarlar_degisti)
	_ayarlar_degisti()
	SesYoneticisi.muzik("muzik_ana", 1.5)
	_selamla()


func _ayarlar_degisti() -> void:
	az_hareket = Ayarlar.az_hareket
	if mikrofon_acik != Ayarlar.mikrofon:
		mikrofon_acik = Ayarlar.mikrofon
		if mikrofon_acik:
			_mic_yeniden_baslat()
			if durum == Durum.DINLIYOR or durum == Durum.KAYDEDIYOR:
				_dinlemeye_basla()
		else:
			_mic_sira += 1
			mic_oynatici.stop()
			kayit.set_recording_active(false)
			if durum == Durum.KAYDEDIYOR:
				_dinlemeye_basla()


# =====================================================================
# Kurulum
# =====================================================================

func _buslari_kur() -> void:
	mic_bus = AudioServer.get_bus_index("Mic")
	if mic_bus == -1:
		mic_bus = AudioServer.bus_count
		AudioServer.add_bus()
		AudioServer.set_bus_name(mic_bus, "Mic")
		AudioServer.add_bus_effect(mic_bus, AudioEffectCapture.new(), 0)
		AudioServer.add_bus_effect(mic_bus, AudioEffectRecord.new(), 1)
		AudioServer.set_bus_mute(mic_bus, true)   # mikrofon hoparlöre gitmesin
	capture = AudioServer.get_bus_effect(mic_bus, 0)
	kayit = AudioServer.get_bus_effect(mic_bus, 1)

	ses_bus = AudioServer.get_bus_index("Pitir")
	if ses_bus == -1:
		ses_bus = AudioServer.bus_count
		AudioServer.add_bus()
		AudioServer.set_bus_name(ses_bus, "Pitir")
		AudioServer.set_bus_send(ses_bus, "Master")


func _oynaticilari_kur() -> void:
	_mic_oynatici_kur(false)

	ses_oynatici = AudioStreamPlayer.new()
	ses_oynatici.bus = "Pitir"
	add_child(ses_oynatici)
	ses_oynatici.finished.connect(_konusma_bitti)

	horlama = AudioStreamPlayer.new()
	horlama.bus = "Efekt"
	horlama.volume_db = -4.0
	if ResourceLoader.exists("res://ses/efekt/horlama.ogg"):
		var h: AudioStream = load("res://ses/efekt/horlama.ogg").duplicate()
		if h is AudioStreamOggVorbis:
			h.loop = true
		horlama.stream = h
	add_child(horlama)


func _sapka_kur() -> void:
	for yuva in ["boyun", "gozluk", "sapka"]:
		var t := Sprite2D.new()
		t.visible = false
		govde.add_child(t)
		takilar[yuva] = t
	sapka = takilar["sapka"]
	ustu = Node2D.new()
	govde.add_child(ustu)
	icecek_ust = Sprite2D.new()
	icecek_ust.texture = kare("icme_sivi", null)
	icecek_ust.offset = govde.offset
	icecek_ust.visible = false
	govde.add_child(icecek_ust)
	kozmetikleri_yukle()
	OyunDurumu.sifirlandi.connect(kozmetikleri_yukle)


## Giyilenleri kayıttan yükler (gardrop değişince de çağrılır).
func kozmetikleri_yukle() -> void:
	for yuva in takilar:
		var t: Sprite2D = takilar[yuva]
		var ad := OyunDurumu.giyilen(yuva)
		var yol := "res://gorseller/kozmetik/%s.png" % ad
		if not KOZMETIK.has(ad) or not ResourceLoader.exists(yol):
			t.texture = null
			continue
		t.texture = load(yol)
		var boy: Vector2 = t.texture.get_size()
		t.scale = Vector2.ONE * float(KOZMETIK[ad][1]) * 512.0 / boy.x
		t.offset = Vector2(0, boy.y * (0.5 - KOZMETIK_CAPA[yuva]))   # orijin = yerleşim noktası
	_sapka_guncelle()


## İsteğe bağlı kare: gorseller/karakter/<ad>.png varsa onu, yoksa yedeği verir.
## Yeni kare üretilip klasöre konunca kod değişmeden kullanılır.
## Kareler bellekte açık durur (1024x1024, her biri 4 MB); bu yüzden yalnız son KARE_ONBELLEK tanesi tutulur,
## eskisi bırakılır ve gerekince diskten yeniden okunur.
func kare(ad: String, yedek: Texture2D) -> Texture2D:
	var anahtar := "kare:" + ad
	if not _dokular.has(anahtar):
		var yol := KARE_YOLU % ad
		_dokular[anahtar] = load(yol) if ResourceLoader.exists(yol) else null
	var t: Texture2D = _dokular[anahtar]
	if t:
		_kare_sirasi.erase(anahtar)
		_kare_sirasi.append(anahtar)
		while _kare_sirasi.size() > KARE_ONBELLEK:
			_dokular.erase(_kare_sirasi.pop_front())
	return t if t else yedek


## Godot'da durdurulan bir mikrofon oynatıcısı yeniden başlatılamıyor (4.4'te test edildi);
## bu yüzden her yeniden başlatmada yeni bir oynatıcı kurulur.
func _mic_oynatici_kur(ertele := true) -> void:
	if mic_oynatici:
		mic_oynatici.stop()
		mic_oynatici.queue_free()
	mic_oynatici = AudioStreamPlayer.new()
	mic_oynatici.stream = AudioStreamMicrophone.new()
	mic_oynatici.bus = "Mic"
	# Uygulama öne gelirken (bildirim ağaca yayılırken) doğrudan add_child reddedilir; ertelenir.
	if ertele:
		add_child.call_deferred(mic_oynatici)
	else:
		add_child(mic_oynatici)


func _mic_baslat() -> void:
	if not mic_oynatici.playing:
		mic_oynatici.play()


var _mic_sira := 0


## Eski oynatıcı durdurulduğu karede yenisi başlatılırsa motor mikrofonu açamıyor (4.4'te test edildi);
## bu yüzden yeni oynatıcı iki kare sonra başlatılır.
func _mic_yeniden_baslat() -> void:
	_mic_sira += 1
	var benim := _mic_sira
	_mic_oynatici_kur()
	for i in 2:
		await get_tree().process_frame
	if benim != _mic_sira or duraklatildi_mi or not mikrofon_acik:
		return
	if mic_oynatici.is_inside_tree():
		mic_oynatici.play()
	capture.clear_buffer()


func _izin_sonucu(izin: String, verildi: bool) -> void:
	if verildi and izin.ends_with("RECORD_AUDIO"):
		_mic_yeniden_baslat()
		if durum == Durum.DINLIYOR or durum == Durum.KAYDEDIYOR:
			_dinlemeye_basla()


# =====================================================================
# Uygulama yaşam döngüsü: arka plana geçiş en yüksek kesme önceliğidir
# =====================================================================

func _notification(what: int) -> void:
	if not is_node_ready():
		return
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			_duraklat()
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			_devam_et()


func _duraklat() -> void:
	Kelimeler.sus()
	SesYoneticisi.pitir_sus()
	if duraklatildi_mi:
		return
	duraklatildi_mi = true
	sira += 1
	ses_oynatici.stop()
	kayit.set_recording_active(false)   # bellekteki kayıt bırakılır
	capture.clear_buffer()
	mic_oynatici.stop()
	horlama.stop()
	oksaniyor = false
	basili = false
	kafa_basili = false
	if durum != Durum.UYKU:
		durum = Durum.BEKLIYOR
		_hareketi_sifirla()
		_gorsel(normal_tex)
	SesYoneticisi.muzigi_kis(false)
	duraklatildi.emit()


func _devam_et() -> void:
	if not duraklatildi_mi:
		return
	duraklatildi_mi = false
	_mic_yeniden_baslat()
	if durum == Durum.UYKU:
		if horlama.stream:
			horlama.play()
	else:
		_dinlemeye_basla()


# =====================================================================
# Ana döngü
# =====================================================================

func _process(delta: float) -> void:
	if ufleme:
		mik_db = _seviye_db() if mikrofon_acik and not duraklatildi_mi else -80.0
		yanki_esik = yanki_esigi(mik_db, _cikis_tepesi(), delta, true)
	match durum:
		Durum.DINLIYOR, Durum.KAYDEDIYOR:
			if mikrofon_acik and not dinleme_engeli and not ufleme and not Kelimeler.konusuyor():   # kendi sesini taklit etmesin
				_dinle()
			else:
				capture.clear_buffer()
		Durum.KONUSUYOR:
			capture.clear_buffer()
			_agiz_oynat()
		_:
			capture.clear_buffer()

	if durum == Durum.DINLIYOR:
		_bosta(delta)
	elif durum == Durum.UYKU:
		zzz_sayac -= delta
		if zzz_sayac <= 0.0:
			zzz_sayac = 1.7
			_parcacik("zzz", _px(Vector2(640, 300)), Vector2(randf_range(30, 70), -110), 2.2, 0.35, 0.3)
	if oksaniyor:
		oksama_sayac -= delta
		if oksama_sayac <= 0.0:
			oksama_sayac = 1.5
			SesYoneticisi.efekt("mirlama", 0.05, -2.0)
			_parcacik("kalp", _px(Vector2(randf_range(380, 640), 200)), Vector2(randf_range(-50, 50), -200), 1.3, 0.4)


func _bosta(delta: float) -> void:
	kirpma_sayac -= delta
	if kirpma_sayac <= 0.0:
		kirpma_sayac = randf_range(2.5, 6.0)
		_goz_kirp()
	sallanma_sayac -= delta
	if sallanma_sayac <= 0.0:
		sallanma_sayac = randf_range(8.0, 15.0)
		if not az_hareket:
			_sallan()
	gosterme_sayac -= delta
	if gosterme_sayac <= 0.0:
		gosterme_sayac = randf_range(28.0, 50.0)
		if not uykulu:
			_bosta_bir_sey_yap()
			return
	davet_sayac -= delta
	if davet_sayac <= 0.0:
		# tek davet; çocuk etkileşime girmedikçe tekrarlanmaz (ısrar yok)
		davet_sayac = INF
		bosta_kaldi.emit()


## Çocuk herhangi bir şekilde etkileşime girdi: davet zamanlayıcısı yeniden kurulur.
func etkilesim() -> void:
	uykulu = false
	son_etkilesim = _simdi()
	davet_sayac = randf_range(davet_araligi.x, davet_araligi.y)


# =====================================================================
# Ses taklidi
# =====================================================================

func _dinlemeye_basla() -> void:
	sira += 1
	capture.clear_buffer()
	kayit.set_recording_active(false)
	if mikrofon_acik and not dinleme_engeli:
		kayit.set_recording_active(true)
	kayit_bas_zamani = _simdi()
	durum = Durum.DINLIYOR
	_gorsel(normal_tex)
	SesYoneticisi.muzigi_kis(false)


func _dinle() -> void:
	var t := _simdi() - kayit_bas_zamani
	var seviye := _seviye_db()
	var esik := maxf(maxf(esik_db, zemin_db + gurultu_payi_db),
		yanki_esigi(seviye, _cikis_tepesi(), get_process_delta_time(), durum == Durum.DINLIYOR))
	var yuksek := seviye > esik

	if durum == Durum.DINLIYOR:
		if not yuksek and seviye > -79.0:
			zemin_db = lerpf(zemin_db, seviye, 0.02)
		if yuksek:
			durum = Durum.KAYDEDIYOR
			konusma_bas = t
			son_ses = t
			_gorsel(dinliyor_tex)
			SesYoneticisi.muzigi_kis(true)
		elif t > bekleme_yenileme:
			_dinlemeye_basla()
	else:
		if yuksek:
			son_ses = t
		if t - son_ses > sessizlik_suresi or t - konusma_bas > max_konusma:
			_tekrar_et()


## Pıtır oyunun kendi sesini (müzik, efekt, kelime) çocuk sanıp taklit etmesin diye ek eşik.
## tepe: ana çıkışın o anki tepe düzeyi. Yankı mikrofona gecikmeli döndüğü için düzey bir süre tutulur.
## Çıkış ile mikrofona dönen yankı arasındaki fark cihaza ve ses ayarına göre değişir; dinlerken
## eşiğin altında kalan en yüksek düzeyden öğrenilir. Oyun sessizken -80 döner (ek eşik yok).
func yanki_esigi(seviye: float, tepe: float, dt: float, ogren: bool) -> float:
	cikis_db = maxf(tepe, cikis_db - 40.0 * dt)
	if cikis_db < -55.0:
		return -80.0
	var fark := seviye - cikis_db
	if ogren and seviye > -79.0 and fark < yanki_farki + yanki_payi_db:
		yanki_farki = clampf(maxf(yanki_farki - 8.0 * dt, fark), -40.0, 12.0)
	return cikis_db + yanki_farki + yanki_payi_db


func _cikis_tepesi() -> float:
	return maxf(AudioServer.get_bus_peak_volume_left_db(0, 0), AudioServer.get_bus_peak_volume_right_db(0, 0))


func _tekrar_et() -> void:
	kayit.set_recording_active(false)
	var wav: AudioStreamWAV = kayit.get_recording()
	if wav == null or son_ses - konusma_bas < 0.15:
		_dinlemeye_basla()
		return
	_kirp(wav, konusma_bas - 0.2, son_ses + 0.25)
	durum = Durum.KONUSUYOR
	ses_oynatici.pitch_scale = tizlik
	ses_oynatici.stream = wav
	ses_oynatici.play()
	_zipla()
	etkilesim()
	tepki_basladi.emit("konusma")


func _konusma_bitti() -> void:
	if durum != Durum.KONUSUYOR:
		return
	durum = Durum.BEKLIYOR
	_gorsel(normal_tex)
	_sonra_dinle(0.35)


# =====================================================================
# Tepkiler
# =====================================================================

func _tepki(tex: Texture2D, sure: float, hareket_fn: Callable, ad: String) -> void:
	if yuruyor:
		_konumu_birak()
	saklaniyor = ad == "saklanma"
	if durum == Durum.KONUSUYOR:
		ses_oynatici.stop()
	kayit.set_recording_active(false)
	durum = Durum.TEPKI
	_gorsel(tex)
	hareket_fn.call()
	_sonra_dinle(sure)
	tepki_basladi.emit(ad)


func _sonra_dinle(sure: float) -> void:
	sira += 1
	var benim := sira
	await get_tree().create_timer(sure).timeout
	if benim == sira and durum != Durum.UYKU and durum != Durum.RITIM and not oksaniyor and not duraklatildi_mi:
		_dinlemeye_basla()


## Sıcak karşılama: her açılışta, ne kadar ara verilmiş olursa olsun aynı sevinç (GDD D02).
func _selamla() -> void:
	durum = Durum.TEPKI
	_gorsel(kare("el_sallama_1", konusuyor_tex))       # el sallayarak karşılar
	SesYoneticisi.efekt("yildiz", 0.0, -8.0 if SesYoneticisi.pitir_sesi("selam") else -4.0)
	var tw := _yeni_hareket()
	for i in 2:
		tw.tween_property(govde, "scale", temel_olcek * Vector2(1.08, 0.92), 0.09)
		tw.tween_property(govde, "scale", temel_olcek * Vector2(0.95, 1.07), 0.12)
		tw.tween_property(govde, "scale", temel_olcek, 0.14)
	_patlama("yildiz", 5, Vector2(512, 300), 240.0, 0.8, 0.3)
	_sonra_dinle(1.1)


## Buruna dokununca: ağırlıklı ve tekrarsız tepki seçimi.
func burun() -> void:
	var havuz := {}
	for ad in burun_agirliklari:
		if ad == son_burun_tepkisi:
			continue   # aynı tepki art arda gelmez
		if ad == "kasima" and kasima_tex == null:
			continue
		if ad == "kapatma" and burun_kapatma_tex == null:
			continue
		havuz[ad] = burun_agirliklari[ad]
	var secim := _agirlikli_sec(havuz)
	son_burun_tepkisi = secim
	match secim:
		"hapsirma": hapsir()
		"sasirma": sasir()
		"kikirdama": gidiklan()
		"kasima": _tepki(kasima_tex, 1.2, _titre, "kasima")
		"kapatma":
			_tepki(burun_kapatma_tex, 1.2, _zipla, "kapatma")
			SesYoneticisi.efekt("pop", 0.1)
		_: hapsir()


func _agirlikli_sec(havuz: Dictionary) -> String:
	var toplam := 0.0
	for ad in havuz:
		toplam += float(havuz[ad])
	if toplam <= 0.0:
		return "hapsirma"
	var r := randf() * toplam
	for ad in havuz:
		r -= float(havuz[ad])
		if r <= 0.0:
			return ad
	return havuz.keys().back()


func hapsir() -> void:
	_tepki(hapsirma_tex, 1.5, _geri_sicra, "hapsirma")
	SesYoneticisi.efekt("hapsu", 0.05)
	var benim := sira
	await get_tree().create_timer(0.72).timeout
	if benim != sira:
		return
	_patlama("bulut", 5, burun_merkez, 190.0, 0.8, 0.4)
	# olay zinciri: şapka düşer → Pıtır şapkaya bakar → çocuk isterse tekrar takar
	if sapka.visible and not sapka_ucuyor:
		_sapka_dusur()


func gidiklan() -> void:
	_tepki(gidiklanma_tex, 1.5, _titre, "gidiklanma")
	SesYoneticisi.efekt("kikirdama", 0.06)
	for i in 5:
		_parcacik("kalp", _px(gobek_alani.get_center() + Vector2(randf_range(-90, 90), -40)),
			Vector2(randf_range(-90, 90), randf_range(-280, -200)), 1.2, randf_range(0.35, 0.5), randf_range(-0.4, 0.4), i * 0.15)


func sasir() -> void:
	_tepki(kare("sasirma", dinliyor_tex), 0.9, _zipla, "sasirma")
	SesYoneticisi.efekt("pop", 0.1)
	SesYoneticisi.pitir_sesi("saskin")
	_parcacik("unlem", _px(kafa_ustu + Vector2(150, 0)), Vector2(0, -40), 0.9, 0.55)


func zipla_tepki() -> void:
	_tepki(null, 0.5, _zipla, "zipla")
	SesYoneticisi.efekt("boing", 0.12)


func elma_ver() -> void:
	ye("elma")


## Bir yiyeceği yer. Tokluk puanı yok; değeri komik ve memnun tepkidir (GDD).
func ye(ad: String) -> void:
	etkilesim()
	if durum == Durum.UYKU:
		uyan()
		return
	Kelimeler.soyle(ad)
	if ad == "brokoli":
		_brokoli()
		return
	if ad == "elma":
		_tepki(yemek_tex, 1.8, _cignem, "yemek")   # elmalı kare
	else:
		_tepki(kare("yemek_bos", goz_kapali_tex), 1.8, _cignem, "yemek")
		_agizda_kucult(ad, 1.4)
	SesYoneticisi.efekt("citir", 0.05)
	_kirintilar()
	beslendi.emit(ad)
	_gec_ses("lezzet", 1.25)


func _kirintilar() -> void:
	for k in 4:
		for j in 3:
			_parcacik("kirinti", _px(agiz_noktasi + Vector2(randf_range(-40, 40), 140)),
				Vector2(randf_range(-120, 120), randf_range(120, 220)), 0.7, randf_range(0.18, 0.28), randf_range(-2, 2), 0.05 + k * 0.36, true)


## Brokoli: komik surat, sonra ya dener ya kenara koyar. İkisi de nötr; ödül ya da üzüntü yok.
func _brokoli() -> void:
	_tepki(kare("brokoli_yuz", dinliyor_tex), 2.4, _hmm, "brokoli")
	_gec_ses("ihh", 0.95)          # önce "broccoli" kelimesi duyulsun
	var b := _agizda_tut("brokoli")
	if kare("brokoli_yuz", null):
		b.visible = false                        # brokoli karenin içinde
	var benim := sira
	await get_tree().create_timer(1.2).timeout
	if benim != sira or not is_instance_valid(b):
		if is_instance_valid(b):
			b.queue_free()
		return
	b.visible = true
	if randf() < 0.5:
		_gorsel(kare("yemek_bos", goz_kapali_tex))
		var tw := _yeni_hareket()
		for i in 3:
			tw.tween_property(govde, "scale", temel_olcek * Vector2(1.04, 0.96), 0.13)
			tw.tween_property(govde, "scale", temel_olcek, 0.2)
		SesYoneticisi.efekt("citir", 0.05, -3.0)
		var k := b.create_tween()
		k.tween_property(b, "scale", Vector2.ZERO, 0.9)
		k.tween_callback(b.queue_free)
		beslendi.emit("brokoli")
	else:
		# kenara koyar: brokoli yere iner, bir süre sonra kaybolur
		_gorsel(normal_tex)
		SesYoneticisi.efekt("pop", 0.05, -4.0)
		var hedef := Vector2(-260, -30)
		var k := b.create_tween()
		k.tween_property(b, "position", hedef, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		k.tween_property(b, "rotation", 0.4, 0.2)
		k.tween_interval(2.5)
		k.tween_property(b, "modulate:a", 0.0, 0.5)
		k.tween_callback(b.queue_free)


func _hmm() -> void:
	var tw := _yeni_hareket()
	tw.tween_property(govde, "rotation", -0.05, 0.25).set_trans(Tween.TRANS_SINE)
	tw.tween_property(govde, "rotation", 0.04, 0.3).set_trans(Tween.TRANS_SINE)
	tw.tween_property(govde, "rotation", 0.0, 0.2)


## Tepkinin ortasında çıkan ses. Bu arada başka bir şey başladıysa çıkmaz.
func _gec_ses(ad: String, gecikme: float) -> void:
	var benim := sira
	await get_tree().create_timer(gecikme).timeout
	# nesnenin adı söyleniyorsa bitmesini kısa süre bekler
	for i in 8:
		if not Kelimeler.mesgul():
			break
		await get_tree().create_timer(0.1).timeout
	if benim == sira and durum == Durum.TEPKI and not duraklatildi_mi:
		SesYoneticisi.pitir_sesi(ad)


## Mutfakta birlikte yapılan içeceğin tadına bakar.
func tat(renk: Color) -> void:
	etkilesim()
	if durum == Durum.UYKU:
		return
	icecek_ust.modulate = renk
	_tepki(kare("icme", goz_kapali_tex), 1.8, _cignem, "tat")
	_gec_ses("lezzet", 0.7)
	SesYoneticisi.efekt("yildiz", 0.0, -4.0)
	for i in 4:
		_parcacik("kalp", _px(Vector2(randf_range(400, 620), 250)), Vector2(randf_range(-70, 70), -230), 1.2, 0.4, 0.0, 0.3 + i * 0.15)
	var kopuk := _doku("kopuk")
	if kopuk:
		for i in 3:
			_parcacik("kopuk", _px(agiz_noktasi + Vector2(randf_range(-60, 60), 0)), Vector2(randf_range(-60, 60), -160), 1.0, 0.2, 0.0, i * 0.2)
	beslendi.emit("icecek")


## Yiyeceği Pıtır'ın ağzının önünde tutar (Pitir'e göre yerel sprite döner).
func _agizda_tut(ad: String) -> Sprite2D:
	var yol: String = YIYECEK_DOKU.get(ad, "")
	if yol == "" or not ResourceLoader.exists(yol):
		return null
	var s := Sprite2D.new()
	s.texture = load(yol)
	s.position = _px(agiz_noktasi + Vector2(0, 90))
	s.scale = Vector2.ONE * 1.1 * 128.0 / s.texture.get_width()
	s.z_index = 6
	add_child(s)
	return s


func _agizda_kucult(ad: String, sure: float) -> void:
	var s := _agizda_tut(ad)
	if s == null:
		return
	var tw := s.create_tween()
	for i in 4:
		tw.tween_property(s, "scale", s.scale * (0.8 - i * 0.2), sure / 4.0)
	tw.tween_callback(s.queue_free)


## Odalar arası yürüyüş: küçük zıplamalarla hedef x'e gider. Oda değişimi her etkinliği iptal eder.
func yuru(hedef_x: float, sure: float) -> void:
	if durum == Durum.KONUSUYOR:
		ses_oynatici.stop()
	sira += 1
	oksaniyor = false
	basili = false
	kafa_basili = false
	kayit.set_recording_active(false)
	durum = Durum.TEPKI
	tepki_basladi.emit("yuruyus")
	if ucan_sapka:
		ucan_sapka.queue_free()
		ucan_sapka = null
		sapka_ucuyor = false
	if sapka_yerde:
		sapka_yerde.queue_free()   # yerdeki şapkayı yanında götürür: zincir yarıda kalsa da kayıp yok
		sapka_yerde = null
	for k in kopukler:               # banyodan köpüklü çıkarsa köpük kendiliğinden gider
		_ustunden_al(k)
	kopukler.clear()
	kopuk_sapkasi = false
	islak = false
	_konumu_birak()
	_yataktan_ayril()
	saklaniyor = false
	yon = signf(hedef_x - position.x) if hedef_x != position.x else 1.0
	konum_tw = create_tween().set_parallel()
	konum_tw.tween_property(self, "position", Vector2(hedef_x, ZEMIN_Y), sure).set_trans(Tween.TRANS_SINE)
	var adim := maxi(2, int(sure / 0.22))
	var tw := _yeni_hareket()
	for i in adim:
		var yari := sure / adim * 0.5
		tw.tween_callback(_adim.bind(i))
		tw.tween_property(govde, "position:y", -34.0, yari).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(govde, "position:y", 0.0, yari).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	_sonra_dinle(sure + 0.1)


func _konumu_birak() -> void:
	yuruyor = false
	if konum_tw and konum_tw.is_valid():
		konum_tw.kill()


## Kelime söylerken ağzı açılır (yalnızca boş duruyorsa; tepki pozları bozulmaz).
func agiz_ac(acik: bool) -> void:
	if durum != Durum.DINLIYOR or eli_dolu:
		return
	if acik and govde.texture == normal_tex:
		_gorsel(konusuyor_tex)
	elif not acik and govde.texture == konusuyor_tex:
		_gorsel(normal_tex)


## Oda içinde yürür (dünya x'i), varınca sonra() çağrılır. Yürünemiyorsa sonra() hemen çalışır.
## Araya giren her tepki yürüyüşü keser; o zaman sonra() hiç çağrılmaz.
func git(hedef_x: float, sonra: Callable = Callable()) -> void:
	etkilesim()
	if kalkiyor or durum in [Durum.UYKU, Durum.OYUN, Durum.RITIM]:
		return
	if sapka_yerde and sapka_macerasi:   # çocuk başka bir şey istedi: macera kısaca kapanır
		_sapkayi_tak()
	var fark := hedef_x - position.x
	if absf(fark) < 40.0 or not yuruyebilir.call():
		if sonra.is_valid():
			sonra.call()
		return
	var sure := absf(fark) / 430.0 + 0.1
	yon = signf(fark)
	_tepki(kare("yan_yuru_1", konusuyor_tex), sure + 0.6, func(): pass, "yurume")
	var adim := maxi(2, roundi(sure / 0.2))
	var tw := _yeni_hareket()
	for i in adim:
		tw.tween_callback(_adim.bind(i))
		tw.tween_property(govde, "position:y", -12.0, sure / adim / 2.0)
		tw.tween_property(govde, "position:y", 0.0, sure / adim / 2.0)
	konum_tw = create_tween()
	konum_tw.tween_property(self, "position:x", hedef_x, sure).set_trans(Tween.TRANS_SINE)
	konum_tw.tween_callback(func():
		yuruyor = false
		_gorsel(kare("yan_bak", normal_tex))
		if sonra.is_valid():
			sonra.call())
	yuruyor = true


## Bir adım: yürüme karesi ve pati sesi.
func _adim(i: int) -> void:
	_gorsel(kare("yan_yuru_%d" % (1 + i % 2), kare("yurume_%d" % (1 + i % 2), konusuyor_tex)))
	SesYoneticisi.efekt("adim", 0.12, -3.0)


## Bir eşyaya doğru uzanır (yon: hangi tarafta).
func uzan(hedef_x: float) -> void:
	yon = 1.0 if hedef_x > position.x else -1.0
	_tepki(kare("uzanma", dinliyor_tex), 0.9, _zipla, "uzanma")


## Boştayken kendi kendine bir şey yapar: oyuncağını gösterir, oturur ya da saklanır.
func _bosta_bir_sey_yap() -> void:
	var secenek: Array = ["gosterme", "oturma", "saklanma"].filter(func(a): return a != son_bosta and kare(a, null) != null)
	if eli_dolu or sapka_gizli:
		return
	son_bosta = secenek.pick_random() if not secenek.is_empty() else ""
	match son_bosta:
		"gosterme":
			_tepki(kare("gosterme", null), 1.8, _zipla, "gosterme")
			SesYoneticisi.pitir_sesi("merak")
		"oturma": _tepki(kare("oturma", null), 7.0, _esneme_hareketi, "oturma")
		"saklanma":
			ce_hakki = 3
			saklan()


## Ce-e: Pıtır gözlerini kapatır. Çocuk dokununca "ce!" der ve yeniden saklanabilir (en çok 3).
## Dokunan olmazsa kendisi açar; ısrar etmez.
func saklan() -> void:
	ce_hakki -= 1
	_tepki(kare("saklanma", goz_kapali_tex), 4.5, _hmm, "saklanma")
	var benim := sira
	await get_tree().create_timer(3.6).timeout
	if benim == sira and saklaniyor:
		ce_hakki = 0
		_ce()


func _ce() -> void:
	_tepki(kare("sevinc", gidiklanma_tex), 1.2, _zipla, "ce")
	if not SesYoneticisi.pitir_sesi("ce", 1.0):
		SesYoneticisi.efekt("kikirdama", 0.08)
	_patlama("yildiz", 5, Vector2(512, 330), 260.0, 0.7, 0.28)
	if ce_hakki <= 0:
		return
	var benim := sira
	await get_tree().create_timer(1.15).timeout
	if benim == sira and durum == Durum.TEPKI:
		saklan()


## Bulunduğu yerden hedefe kavisli atlar (küvete girme). tepede: yarı yolda çağrılır.
func atla(hedef: Vector2, sure: float, tepede: Callable) -> void:
	_konumu_birak()
	_tepki(kare("sevinc", konusuyor_tex), sure + 0.35, _zipla, "atlama")
	SesYoneticisi.pitir_sesi("hoop")
	_yataktan_ayril()
	var bas := position
	var tepe := Vector2(lerpf(bas.x, hedef.x, 0.5), minf(bas.y, hedef.y) - 330.0)
	konum_tw = create_tween()
	konum_tw.tween_method(func(t: float): position = bas.lerp(tepe, t).lerp(tepe.lerp(hedef, t), t), 0.0, 0.55, sure * 0.55)
	konum_tw.tween_callback(tepede)
	konum_tw.tween_method(func(t: float): position = bas.lerp(tepe, t).lerp(tepe.lerp(hedef, t), t), 0.55, 1.0, sure * 0.45)
	konum_tw.tween_callback(func(): SesYoneticisi.efekt("su", 0.05))


## Uykululuk ipucu: esner, kısa bir süre yavaş nefes alır (kilit ya da uyarı yok).
func esne() -> void:
	if durum != Durum.DINLIYOR:
		return
	_tepki(kare("esneme", goz_kapali_tex), 1.4, _esneme_hareketi, "esneme")
	if not SesYoneticisi.pitir_sesi("esneme"):
		SesYoneticisi.efekt("mirlama", 0.0, -6.0)
	uykulu = true


func _esneme_hareketi() -> void:
	var tw := _yeni_hareket()
	tw.tween_property(govde, "scale", temel_olcek * Vector2(0.97, 1.06), 0.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(govde, "scale", temel_olcek, 0.6).set_trans(Tween.TRANS_SINE)


## Açlık ipucu: göbeğine bakar gibi hafif eğilir, küçük bir guruldama.
func ipucu_aclik() -> void:
	if durum != Durum.DINLIYOR:
		return
	_tepki(dinliyor_tex, 1.0, _hmm, "aclik")
	var p := SesYoneticisi.efekt("mirlama", 0.0, -4.0)
	if p:
		p.pitch_scale = 0.6


## Dünya konumu Pıtır'ın gövde karesinin içinde mi (sürükle-bırak için cömert alan).
func govdede_mi(dunya: Vector2) -> bool:
	if govde.texture == null:
		return false
	var yerel := govde.to_local(dunya)
	return govde.get_rect().grow(-120).has_point(yerel)


func agiz_global() -> Vector2:
	return to_global(_px(agiz_noktasi + Vector2(0, 60)))


## Mutfakta kaseye bir şey konunca merakla bakar.
func ilgilen() -> void:
	etkilesim()
	if durum == Durum.DINLIYOR or durum == Durum.TEPKI:
		_tepki(dinliyor_tex, 0.8, _zipla, "ilgilenme")
		SesYoneticisi.pitir_sesi("merak", 20.0)     # her malzemede yinelenmesin


## Karıştırırken neşeyle izler.
func karistirmayi_izle() -> void:
	etkilesim()
	if durum == Durum.UYKU:
		return
	_tepki(konusuyor_tex, 1.6, func(): _titre(), "karistirma")


# =====================================================================
# Oyun modu (HareketOyunu çağırır): mikrofon kapalı, hareketleri oyun verir
# =====================================================================

func oyun_basla() -> bool:
	if durum == Durum.UYKU or duraklatildi_mi:
		return false
	if durum == Durum.KONUSUYOR:
		ses_oynatici.stop()
	sira += 1
	oksaniyor = false
	kayit.set_recording_active(false)
	durum = Durum.OYUN
	SesYoneticisi.muzigi_kis(false)
	_gorsel(normal_tex)
	etkilesim()
	return true


func oyun_bitir() -> void:
	if durum == Durum.OYUN:
		durum = Durum.BEKLIYOR
		_hareketi_sifirla()
		_gorsel(normal_tex)
		_sonra_dinle(0.2)


## Bir hareketin tek tekrarı (sure sn). tekrar: kaçıncı tekrar (yön değiştirmek için).
func hareket_yap(ad: String, sure: float, tekrar: int) -> void:
	if durum != Durum.OYUN:
		return
	var g := 0.5 if az_hareket else 1.0
	var yon := 1.0 if tekrar % 2 == 0 else -1.0
	var tw := _yeni_hareket()
	tw.set_trans(Tween.TRANS_SINE)
	match ad:
		"zipla":
			_gorsel(kare("sevinc", konusuyor_tex))
			tw.tween_property(govde, "scale", temel_olcek * Vector2(1.08, 0.88), sure * 0.25)
			tw.tween_callback(_gorsel.bind(kare("ziplama", kare("sevinc", konusuyor_tex))))      # havadaki kare
			tw.tween_property(govde, "position:y", -130.0 * g, sure * 0.25).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(govde, "scale", temel_olcek * Vector2(0.95, 1.08), sure * 0.2)
			tw.tween_property(govde, "position:y", 0.0, sure * 0.25).set_ease(Tween.EASE_IN)
			tw.tween_property(govde, "scale", temel_olcek, sure * 0.2)
		"comel":
			_gorsel(normal_tex)
			tw.tween_property(govde, "scale", temel_olcek * Vector2(1.0 + 0.12 * g, 1.0 - 0.28 * g), sure * 0.4)
			tw.tween_property(govde, "scale", temel_olcek, sure * 0.4)
		"uzan":
			_gorsel(kare("sevinc", goz_kapali_tex))
			tw.tween_property(govde, "scale", temel_olcek * Vector2(1.0 - 0.06 * g, 1.0 + 0.16 * g), sure * 0.45)
			tw.tween_property(govde, "scale", temel_olcek, sure * 0.45)
		"yana_egil":
			_gorsel(konusuyor_tex)
			tw.tween_property(govde, "rotation", 0.24 * g * yon, sure * 0.45)
			tw.tween_property(govde, "rotation", 0.0, sure * 0.45)
		"dans":      # iki kare dönüşümlü, her karede küçük bir hoplama
			var yedek := kare("alkis", gidiklanma_tex)
			for i in 2:
				tw.tween_callback(_gorsel.bind(kare("dans_%d" % ((tekrar + i) % 2 + 1), yedek)))
				tw.tween_property(govde, "position:y", -45.0 * g, sure * 0.2).set_ease(Tween.EASE_OUT)
				tw.tween_property(govde, "position:y", 0.0, sure * 0.25).set_ease(Tween.EASE_IN)
		"el_salla":
			for i in 4:
				tw.tween_callback(_gorsel.bind(kare("el_sallama_%d" % (i % 2 + 1), konusuyor_tex)))
				tw.tween_property(govde, "rotation", (0.05 if i % 2 == 0 else -0.05) * g, sure * 0.22)
			tw.tween_property(govde, "rotation", 0.0, sure * 0.08)
		"don":
			_gorsel(konusuyor_tex)
			for x in [0.05, -1.0, -0.05, 1.0]:
				tw.tween_property(govde, "scale:x", temel_olcek.x * x, sure * 0.22)
		_:   # "sallan": küçük dans, oturarak da yapılır
			_gorsel(kare("alkis", gidiklanma_tex))
			tw.tween_property(govde, "rotation", 0.12 * g, sure * 0.22)
			tw.tween_property(govde, "rotation", -0.12 * g, sure * 0.36)
			tw.tween_property(govde, "rotation", 0.0, sure * 0.22)


# =====================================================================
# Leke, köpük, su (bahçe kirletir, banyo temizler; yalnızca oturum içinde)
# =====================================================================

## Bir etkinlik sürerken pozu tutar; mikrofon o sırada dinlemez (araç sesleri taklit edilmesin).
func etkinlik_pozu(tex: Texture2D, sure: float) -> void:
	if durum == Durum.UYKU:
		return
	if durum == Durum.KONUSUYOR:
		ses_oynatici.stop()
	if yuruyor:
		_konumu_birak()
	saklaniyor = false
	if durum != Durum.TEPKI:
		tepki_basladi.emit("etkinlik")
	kayit.set_recording_active(false)
	durum = Durum.TEPKI
	oksaniyor = false
	_gorsel(tex)
	etkilesim()
	_sonra_dinle(sure)


func _ustune_koy(doku: String, piksel: Vector2, olcek: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _doku(doku)
	s.position = piksel - Vector2(512, 512) + govde.offset
	s.rotation = randf_range(-0.6, 0.6)
	s.scale = Vector2.ZERO
	ustu.add_child(s)
	s.create_tween().tween_property(s, "scale", Vector2.ONE * olcek, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return s


func _ustunden_al(s: Sprite2D) -> void:
	var tw := s.create_tween()
	tw.tween_property(s, "scale", Vector2.ZERO, 0.18)
	tw.tween_callback(s.queue_free)


## Dünya noktasının görsel pikseli.
func _piksel(dunya: Vector2) -> Vector2:
	return govde.to_local(dunya) - govde.offset + Vector2(512, 512)


func kirlen(adet: int = 1) -> void:
	for i in adet:
		if lekeler.size() >= LEKE_YERLERI.size():
			return
		lekeler.append(_ustune_koy("camur", LEKE_YERLERI[lekeler.size()], randf_range(0.55, 0.8)))


func kopuk_ekle(dunya: Vector2) -> void:
	if durum == Durum.UYKU or kopukler.size() >= EN_COK_KOPUK:
		return
	var p := _piksel(dunya) + Vector2(randf_range(-30, 30), randf_range(-30, 30))
	kopukler.append(_ustune_koy("kopuk_topak", p, randf_range(0.8, 1.15)))
	if kopukler.size() == 9 and not kopuk_sapkasi:
		# olay zinciri: köpükten şapka
		kopuk_sapkasi = true
		for q in [Vector2(440, 235), Vector2(510, 215), Vector2(580, 235), Vector2(475, 165), Vector2(545, 165), Vector2(510, 105)]:
			kopukler.append(_ustune_koy("kopuk_topak", q, 1.15))
		_tepki(gidiklanma_tex, 1.6, _titre, "kopuk_sapkasi")   # kopuk_sapkasi iken köpüklü kare gösterilir
		SesYoneticisi.efekt("kikirdama", 0.06)


## Su değdikçe önce köpükler, sonra lekeler gider. Hepsi bitince true döner.
func durula() -> bool:
	if not kopukler.is_empty():
		_ustunden_al(kopukler.pop_back())
	elif not lekeler.is_empty():
		_ustunden_al(lekeler.pop_back())
	if kopuk_sapkasi and kopukler.size() < 9:
		kopuk_sapkasi = false
		_gorsel(goz_kapali_tex)
	return kopukler.is_empty() and lekeler.is_empty()


## Duştan sonra silkelenir.
func silkelen() -> void:
	islak = true
	_tepki(goz_kapali_tex, 1.0, _titre, "silkelenme")
	SesYoneticisi.efekt("su", 0.08)
	_patlama("damla", 10, Vector2(512, 560), 420.0, 0.7, 0.3)


## Dışarıda üşüyünce ya da ıslanınca ürperir (giyin.gd).
func urper() -> void:
	if durum == Durum.UYKU or durum == Durum.OYUN:
		return
	_tepki(kare("uzgun", goz_kapali_tex), 1.0, _titre, "urperme")


## Bir işi birlikte bitirmenin sevinci (kurulanma, çiçek açması...).
func sevin(ad: String) -> void:
	if durum == Durum.UYKU:
		return
	_tepki(kare("sevinc", gidiklanma_tex), 1.3, _zipla, ad)
	SesYoneticisi.efekt("yildiz", 0.0, -8.0 if SesYoneticisi.pitir_sesi("sevinc") else -3.0)
	_patlama("yildiz", 7, Vector2(512, 380), 300.0, 0.9, 0.3)


func kurula() -> void:
	islak = false
	sevin("kurulanma")


## Çiçek koklama: sevinir, ara sıra polen hapşırtır (şapka zincirini de başlatabilir).
func kokla() -> void:
	if durum == Durum.UYKU:
		return
	etkilesim()
	if randf() < 0.35:
		hapsir()
		return
	_tepki(goz_kapali_tex, 1.3, _esneme_hareketi, "koklama")
	_gec_ses("ohh", 0.3)
	for i in 3:
		_parcacik("kalp", _px(Vector2(randf_range(400, 620), 230)), Vector2(randf_range(-60, 60), -220), 1.2, 0.4, 0.0, i * 0.2)


## Gardroptan bir şey giyildi ya da çıkarıldı.
func kozmetik_degisti(yuva: String, giyildi: bool) -> void:
	if yuva == "sapka" and sapka_yerde:
		sapka_yerde.queue_free()     # yerdeki eski şapka gardroba döner
		sapka_yerde = null
	kozmetikleri_yukle()
	if durum == Durum.UYKU:
		return
	etkilesim()
	if giyildi:
		if yuva == "sapka":
			Kelimeler.soyle("sapka")
		_tepki(konusuyor_tex, 0.7, _zipla, "giyinme")
		_patlama("yildiz", 4, KOZMETIK_YERI[yuva]["normal"][0], 220.0, 0.6, 0.25)
	else:
		_tepki(normal_tex, 0.4, _zipla, "giyinme")


func sapkayi_gizle(gizli: bool) -> void:
	sapka_gizli = gizli
	_sapka_guncelle()


## Süre sınırı dolduğunda: Pıtır uyur ve dokununca yalnızca uykusunda kıpırdar.
func dinlenmeye_gec() -> void:
	dinlenme_kilidi = true
	if durum != Durum.UYKU:
		uyu()


func dinlenmeyi_bitir() -> void:
	dinlenme_kilidi = false


func _uykuda_kipirda() -> void:
	var tw := _yeni_hareket()
	tw.tween_property(govde, "rotation", 0.03, 0.3).set_trans(Tween.TRANS_SINE)
	tw.tween_property(govde, "rotation", 0.0, 0.4).set_trans(Tween.TRANS_SINE)
	_parcacik("zzz", _px(Vector2(640, 300)), Vector2(50, -110), 1.8, 0.35, 0.3)


func uyku_dugmesi() -> void:
	etkilesim()
	Kelimeler.soyle("ay", 0.5)
	if durum == Durum.UYKU:
		uyan()
	else:
		uyu()


func uyu() -> void:
	if durum == Durum.KONUSUYOR:
		ses_oynatici.stop()
	sira += 1
	oksaniyor = false
	kayit.set_recording_active(false)
	durum = Durum.UYKU
	_hareketi_sifirla()
	uyudu.emit()
	if yatak and position.x < 1080.0 and position != yatak.PITIR_YERI:
		_yataga_gec()
	else:
		_uykuya_dal()


## Yatağa yürür, atlar, yorganın altına girer; sonra uykuya dalar. Uyanınca zincir yarıda kesilir.
func _yataga_gec() -> void:
	_konumu_birak()
	kalkiyor = false
	zzz_sayac = 6.0
	yatak.kamerayi_getir(true)
	_gorsel(kare("esneme", goz_kapali_tex))
	if not SesYoneticisi.pitir_sesi("esneme"):
		SesYoneticisi.efekt("mirlama", 0.0, -6.0)
	var kenar := Vector2(yatak.KENAR_X, ZEMIN_Y)
	var sure := clampf(position.distance_to(kenar) / 520.0, 0.1, 1.6)
	var adim := maxi(1, roundi(sure / 0.2))
	yon = signf(kenar.x - position.x)
	konum_tw = create_tween()
	konum_tw.tween_interval(0.7)
	for i in adim:
		konum_tw.tween_callback(_adim.bind(i))
		konum_tw.tween_property(self, "position", position.lerp(kenar, (i + 1.0) / adim), sure / adim)
	konum_tw.tween_callback(func():
		_gorsel(kare("ziplama", konusuyor_tex))
		SesYoneticisi.pitir_sesi("hoop"))
	_kavisli_git(kenar, yatak.PITIR_YERI, yatak.PITIR_OLCEK, 0.55, true)
	konum_tw.tween_callback(func():
		SesYoneticisi.efekt("boing", 0.05, -10.0)
		yatak.yatti()
		_uykuya_dal())


## konum_tw'ye kavisli bir atlayış ekler; yarı yolda yorgan öne (ya da arkaya) geçer.
func _kavisli_git(bas: Vector2, hedef: Vector2, olcek: float, sure: float, one: bool) -> void:
	var ilk := scale.x
	var tepe := Vector2((bas.x + hedef.x) / 2.0, minf(bas.y, hedef.y) - 420.0)
	var ilerle := func(t: float):
		position = bas.lerp(tepe, t).lerp(tepe.lerp(hedef, t), t)
		scale = Vector2.ONE * lerpf(ilk, olcek, t)
	konum_tw.tween_method(ilerle, 0.0, 0.5, sure * 0.5)
	konum_tw.tween_callback(yatak.one_al.bind(one))
	konum_tw.tween_method(ilerle, 0.5, 1.0, sure * 0.5)


func _yataktan_kalk() -> void:
	_konumu_birak()
	kalkiyor = true
	yatak.kalkti()
	yatak.kamerayi_getir(false)
	konum_tw = create_tween()
	_kavisli_git(position, Vector2(540, ZEMIN_Y), 1.0, 0.7, false)
	konum_tw.tween_callback(func():
		kalkiyor = false
		SesYoneticisi.efekt("adim", 0.1))


## Oda değişimi gibi kesintide yatakla ilişkisi hemen biter (ölçek ve katman eski haline döner).
func _yataktan_ayril() -> void:
	if yatak == null:
		return
	kalkiyor = false
	scale = Vector2.ONE
	yatak.one_al(false)
	yatak.kalkti()


func _uykuya_dal() -> void:
	_gorsel(uyku_tex)
	_karart(true)
	_nefes_baslat(0.5)
	zzz_sayac = 1.2
	SesYoneticisi.efekt("isik", 0.0)
	SesYoneticisi.muzigi_kis(false)
	SesYoneticisi.muzik("muzik_ninni", 1.5)
	var benim := sira
	await get_tree().create_timer(1.5).timeout
	if benim == sira and durum == Durum.UYKU and horlama.stream and not duraklatildi_mi:
		horlama.play()


func uyan() -> void:
	if durum != Durum.UYKU:
		return
	if dinlenme_kilidi:
		_uykuda_kipirda()
		return
	horlama.stop()
	_karart(false)
	_nefes_baslat(1.0)
	SesYoneticisi.efekt("isik", 0.0)
	SesYoneticisi.efekt("ding", 0.0, -3.0)
	SesYoneticisi.muzik("muzik_ana", 1.0)
	_patlama("yildiz", 6, Vector2(512, 330), 280.0, 0.8, 0.3)
	_tepki(kare("sevinc", normal_tex) if scale != Vector2.ONE else normal_tex, 0.9, _zipla, "uyanma")
	SesYoneticisi.pitir_sesi("selam")
	if yatak and (position.y != ZEMIN_Y or scale != Vector2.ONE):
		_yataktan_kalk()
	elif yatak and position.x < 1080.0:            # daha yatağa varmadan uyandı
		_konumu_birak()
		yatak.kamerayi_getir(false)
	uyandi.emit()
	OyunDurumu.kozmetik_ac("atki")


func _oksanma_basla() -> void:
	if durum == Durum.KONUSUYOR:
		ses_oynatici.stop()
	sira += 1
	oksaniyor = true
	oksama_sayac = 0.0
	kayit.set_recording_active(false)
	durum = Durum.TEPKI
	_gorsel(kare("oksanma", goz_kapali_tex))
	var tw := _yeni_hareket()
	tw.tween_property(govde, "rotation", 0.05, 0.4).set_trans(Tween.TRANS_SINE)
	tepki_basladi.emit("oksanma")


func _oksanma_bitti() -> void:
	oksaniyor = false
	var tw := _yeni_hareket()
	govde.rotation = 0.05
	tw.tween_property(govde, "rotation", 0.0, 0.3).set_trans(Tween.TRANS_SINE)
	_gorsel(normal_tex)
	_sonra_dinle(1.1 if SesYoneticisi.pitir_sesi("ohh") else 0.4)
	OyunDurumu.kozmetik_ac("can_tasma")


# =====================================================================
# Ritim arayüzü (RitimOyunu bileşeni çağırır)
# =====================================================================

## Ritim sırasına gir: mikrofon kapanır, Pıtır dinleme pozuna geçer. Uyurken false döner.
func ritim_basla() -> bool:
	if durum == Durum.UYKU or duraklatildi_mi:
		return false
	if durum == Durum.KONUSUYOR:
		ses_oynatici.stop()
	sira += 1
	oksaniyor = false
	kayit.set_recording_active(false)
	durum = Durum.RITIM
	_gorsel(dinliyor_tex)
	return true   # davet sayacına dokunmaz: yalnızca çocuğun eylemi yeni bir daveti mümkün kılar


## Çocuk davula vurdu: Pıtır başını ritme sallar.
func ritim_dinle_vurus() -> void:
	Kelimeler.soyle("davul", 0.6)
	if durum != Durum.RITIM:
		return
	_gorsel(dinliyor_tex)
	var tw := _yeni_hareket()
	tw.tween_property(govde, "rotation", -0.05, 0.06)
	tw.tween_property(govde, "rotation", 0.0, 0.12)


## Pıtır kendi davuluna bir kez vurur.
func ritim_vur() -> void:
	if durum != Durum.RITIM:
		return
	_gorsel(kare("ritim_vurus", konusuyor_tex))
	SesYoneticisi.efekt("davul_pitir", 0.02)
	var tw := _yeni_hareket()
	tw.tween_property(govde, "scale", temel_olcek * Vector2(1.06, 0.93), 0.05)
	tw.tween_property(govde, "scale", temel_olcek, 0.12)
	tw.tween_callback(_ritim_poz_normal)
	_parcacik("nota", _px(pati_noktasi + Vector2(randf_range(-60, 60), 0)), Vector2(randf_range(-80, 80), -220), 0.9, 0.35, randf_range(-0.5, 0.5))


func _ritim_poz_normal() -> void:
	if durum == Durum.RITIM:
		_gorsel(normal_tex)


## Pıtır sıranın çocukta olduğunu gösterir.
func ritim_bekle() -> void:
	if durum == Durum.RITIM:
		_gorsel(dinliyor_tex)


## Ortak ritim tuttu: küçük sevinç dansı.
func ritim_sevin() -> void:
	if durum != Durum.RITIM:
		return
	_gorsel(kare("sevinc", gidiklanma_tex))
	SesYoneticisi.efekt("yildiz", 0.0, -8.0 if SesYoneticisi.pitir_sesi("sevinc") else -3.0)
	var tw := _yeni_hareket()
	for i in 2:
		tw.tween_property(govde, "rotation", 0.08, 0.12)
		tw.tween_property(govde, "rotation", -0.08, 0.12)
	tw.tween_property(govde, "rotation", 0.0, 0.1)
	_patlama("nota", 5, Vector2(512, 400), 260.0, 0.9, 0.3)


func ritim_bitir() -> void:
	if durum == Durum.RITIM:
		durum = Durum.BEKLIYOR
		_gorsel(normal_tex)
		_sonra_dinle(0.3)


# =====================================================================
# Dokunma
# =====================================================================

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if _sapkaya_dokundu_mu(event.position):
				get_viewport().set_input_as_handled()
				_sapkayi_tak()
				return
			var p := _dokunulan_piksel(event.position)
			if p.x < 0:
				return
			get_viewport().set_input_as_handled()
			basili = true
			surukleme = 0.0
			_bas(p)
		elif basili:
			basili = false
			if oksaniyor:
				_oksanma_bitti()
			elif kafa_basili:
				sasir()
			kafa_basili = false
	elif event is InputEventMouseMotion and basili:
		surukleme += event.relative.length()
		if kafa_basili and not oksaniyor and surukleme > 60.0:
			_oksanma_basla()


func _bas(p: Vector2) -> void:
	kafa_basili = false
	etkilesim()
	var bolge := "govde"
	if durum == Durum.UYKU:
		bolge = "uyku"
	elif p.distance_to(burun_merkez) < burun_yaricap:
		bolge = "burun"
	elif gobek_alani.has_point(p):
		bolge = "gobek"
	elif p.y < kafa_alt_sinir:
		bolge = "kafa"
	dokunuldu.emit(bolge)
	if saklaniyor and bolge != "uyku":
		_ce()
		return
	if BOLGE_KELIME.has(bolge):
		Kelimeler.soyle(BOLGE_KELIME[bolge], 0.9)     # önce tepkinin kendi sesi
	match bolge:
		"uyku": uyan()
		"burun": burun()
		"gobek": gidiklan()
		"kafa": kafa_basili = true   # bırakınca şaşırır, sürüklerse okşanır
		_: zipla_tepki()


func _dokunulan_piksel(ekran: Vector2) -> Vector2:
	if govde.texture == null:
		return Vector2(-1, -1)
	var yerel := govde.to_local(get_canvas_transform().affine_inverse() * ekran)
	if not govde.get_rect().has_point(yerel):
		return Vector2(-1, -1)
	var piksel := yerel - govde.offset + govde.texture.get_size() / 2.0
	if govde.flip_h:
		piksel.x = govde.texture.get_width() - piksel.x
	var m: Array = _maske(govde.texture)
	if not m.is_empty():
		var img: Image = m[0]
		var oran := Vector2(img.get_size()) / govde.texture.get_size()
		var ip := Vector2i((piksel * oran).clamp(Vector2.ZERO, Vector2(img.get_size()) - Vector2.ONE))
		var c := img.get_pixelv(ip)
		if (c.a if m[1] else c.r) < 0.3:
			return Vector2(-1, -1)
	return piksel


## Karenin dokunma maskesi: [Image, alfa_kanalinda_mi]. Bir kez yüklenir, sonra bellekten okunur.
## Önce gorseller/karakter/maske/<ad>.png (araclar/maske_uret.py, 128x128 gri) aranır; yoksa karenin
## kendisi bir kez okunur (sıkıştırılmış dokuda okunamazsa maske boş kalır: karenin tamamı dokunulur sayılır).
func _maske(tex: Texture2D) -> Array:
	var anahtar := "maske:" + tex.resource_path
	if _dokular.has(anahtar):
		return _dokular[anahtar]
	var sonuc: Array = []
	var yol := MASKE_YOLU % tex.resource_path.get_file().get_basename()
	if ResourceLoader.exists(yol):
		sonuc = [(load(yol) as Texture2D).get_image(), false]
	else:
		var img := tex.get_image()
		if img and (not img.is_compressed() or img.decompress() == OK):
			sonuc = [img, true]
	_dokular[anahtar] = sonuc
	return sonuc


# =====================================================================
# Şapka (kozmetik katmanı ve olay zinciri)
# =====================================================================

func _sapka_guncelle() -> void:
	if takilar.is_empty() or govde.texture == null:
		return
	var poz := govde.texture.resource_path.get_file().get_basename()
	for yuva in takilar:
		var t: Sprite2D = takilar[yuva]
		var yerler: Dictionary = KOZMETIK_YERI[yuva]
		t.visible = t.texture != null and yerler.has(poz) and not sapka_gizli \
			and not (yuva == "sapka" and (sapka_yerde != null or sapka_ucuyor))
		if t.visible:
			t.position = (yerler[poz][0] as Vector2) - Vector2(512, 512) + govde.offset
			t.rotation = yerler[poz][1]
			t.flip_h = govde.flip_h
			if govde.flip_h:
				t.position.x = -t.position.x
				t.rotation = -t.rotation


func _sapka_dusur() -> void:
	sapka_ucuyor = true
	var bas: Vector2 = to_local(sapka.global_position)
	var bas_olcek: Vector2 = sapka.global_scale / global_scale
	sapka.visible = false
	var s := Sprite2D.new()
	s.texture = sapka.texture
	s.offset = sapka.offset
	s.scale = bas_olcek
	s.position = bas
	s.z_index = 4
	add_child(s)
	var hedef := SAPKA_YER_KONUMU
	var tepe := Vector2(lerpf(bas.x, hedef.x, 0.5), bas.y - 160)
	var tw := s.create_tween()
	tw.set_parallel()
	tw.tween_method(func(t: float): s.position = bas.lerp(tepe, t).lerp(tepe.lerp(hedef, t), t), 0.0, 1.0, 0.7)
	tw.tween_property(s, "rotation", TAU + 0.35, 0.7)
	tw.chain().tween_property(s, "position:y", hedef.y - 18, 0.1).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(s, "position:y", hedef.y, 0.1).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func():
		sapka_yerde = s
		sapka_ucuyor = false
		s.rotation = 0.35
		SesYoneticisi.efekt("pop", 0.05, -4.0)
		_sapkaya_bak())


## Zincirin devamı: Pıtır yerdeki şapkaya merakla bakar.
func _sapkaya_bak() -> void:
	if durum == Durum.TEPKI or durum == Durum.DINLIYOR:
		_tepki(kare("merak_yana", dinliyor_tex), 1.0, _zipla, "sapkaya_bakma")
		SesYoneticisi.pitir_sesi("merak")


## Küçük macera: rüzgâr şapkayı alıp bir yere kondurur. Çocuk dokunursa şapka geri uçar;
## dokunmazsa Pıtır uzanıp kendisi alır. Şapka hiçbir durumda kaybolmaz.
func sapka_ucur(hedef_dunya: Vector2) -> bool:
	if durum != Durum.DINLIYOR or not sapka.visible or sapka_yerde or sapka_ucuyor or eli_dolu:
		return false
	var s := Sprite2D.new()
	s.texture = sapka.texture
	s.offset = sapka.offset
	s.scale = sapka.global_scale / global_scale
	s.position = to_local(sapka.global_position)
	s.z_index = 4
	add_child(s)
	ucan_sapka = s
	sapka_ucuyor = true
	_tepki(kare("sasirma", dinliyor_tex), 1.2, _zipla, "sapka_uctu")
	var bas := s.position
	var hedef := to_local(hedef_dunya)
	var dalga := 40.0 if az_hareket else 110.0
	var tw := s.create_tween().set_parallel()
	tw.tween_method(func(t: float): s.position = bas.lerp(hedef, t) + Vector2(sin(t * TAU) * dalga, -sin(t * PI) * dalga * 1.6), 0.0, 1.0, 1.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(s, "rotation", 0.0 if az_hareket else TAU, 1.9)
	tw.chain().tween_callback(_sapka_kondu.bind(s))
	return true


func _sapka_kondu(s: Sprite2D) -> void:
	ucan_sapka = null
	sapka_ucuyor = false
	sapka_yerde = s
	sapka_macerasi = true
	s.rotation = 0.0
	var sal := s.create_tween().set_loops()
	sal.tween_property(s, "rotation", 0.14, 0.45).set_trans(Tween.TRANS_SINE)
	sal.tween_property(s, "rotation", -0.14, 0.45).set_trans(Tween.TRANS_SINE)
	s.set_meta("sal", sal)
	if durum in [Durum.DINLIYOR, Durum.TEPKI] and not yuruyor:
		_tepki(dinliyor_tex, 1.4, _zipla, "sapkaya_bakma")
	await get_tree().create_timer(9.0).timeout
	if is_instance_valid(s) and sapka_yerde == s:
		if durum in [Durum.DINLIYOR, Durum.TEPKI] and not yuruyor:
			uzan(s.global_position.x)
		_sapkayi_tak()


func _sapkaya_dokundu_mu(ekran: Vector2) -> bool:
	if sapka_yerde == null:
		return false
	var yerel := sapka_yerde.to_local(get_canvas_transform().affine_inverse() * ekran)
	return sapka_yerde.get_rect().grow(-40).has_point(yerel)


func _sapkayi_tak() -> void:
	Kelimeler.soyle("sapka", 0.6)
	var s := sapka_yerde
	sapka_yerde = null
	sapka_ucuyor = true
	sapka_macerasi = false
	ucan_sapka = s
	if s.has_meta("sal"):
		s.get_meta("sal").kill()
	var sure := 0.5 if s.position.length() < 500.0 else 0.9
	etkilesim()
	dokunuldu.emit("sapka")
	var bas := s.position
	# hedef: şu anki pozdaki kafa yeri (pozda şapka yeri yoksa normal pozunki)
	var poz := govde.texture.resource_path.get_file().get_basename()
	var yer: Array = KOZMETIK_YERI["sapka"].get(poz, KOZMETIK_YERI["sapka"]["normal"])
	var yerel: Vector2 = (yer[0] as Vector2) - Vector2(512, 512) + govde.offset
	if govde.flip_h:
		yerel.x = -yerel.x
	var hedef := to_local(govde.to_global(yerel))
	var tepe := Vector2(lerpf(bas.x, hedef.x, 0.5), minf(bas.y, hedef.y) - 140)
	var tw := s.create_tween()
	tw.set_parallel()
	tw.tween_method(func(t: float): s.position = bas.lerp(tepe, t).lerp(tepe.lerp(hedef, t), t), 0.0, 1.0, sure)
	tw.tween_property(s, "rotation", 0.0, sure)
	tw.tween_property(s, "scale", sapka.scale * govde.global_scale / global_scale, sure)
	tw.chain().tween_callback(func():
		s.queue_free()
		ucan_sapka = null
		sapka_ucuyor = false
		_sapka_guncelle()
		SesYoneticisi.efekt("ding", 0.0, -5.0)
		_patlama("yildiz", 5, Vector2(506, 200), 200.0, 0.6, 0.25)
		if durum in [Durum.DINLIYOR, Durum.TEPKI] and not yuruyor:
			_tepki(konusuyor_tex, 0.7, _zipla, "sapka_takildi"))


# =====================================================================
# Hareketler
# =====================================================================

func _hareketi_sifirla() -> void:
	if yuruyor:
		_konumu_birak()
	if hareket and hareket.is_valid():
		hareket.kill()
	govde.scale = temel_olcek
	govde.rotation = 0.0
	govde.position.y = 0.0


func _yeni_hareket() -> Tween:
	_hareketi_sifirla()
	hareket = create_tween()
	return hareket


func _zipla() -> void:
	var tw := _yeni_hareket()
	tw.tween_property(govde, "scale", temel_olcek * Vector2(1.1, 0.9), 0.08)
	tw.tween_property(govde, "scale", temel_olcek * Vector2(0.95, 1.08), 0.10)
	tw.tween_property(govde, "scale", temel_olcek, 0.12)


func _titre() -> void:
	var tw := _yeni_hareket()
	var g := 0.025 if az_hareket else 0.06
	for i in 8:
		tw.tween_property(govde, "rotation", g if i % 2 == 0 else -g, 0.08)
	tw.tween_property(govde, "rotation", 0.0, 0.08)


func _geri_sicra() -> void:
	var tw := _yeni_hareket()
	tw.tween_property(govde, "scale", temel_olcek * Vector2(0.95, 1.07), 0.68).set_trans(Tween.TRANS_SINE)
	tw.tween_property(govde, "scale", temel_olcek * Vector2(1.15, 0.85), 0.05)
	tw.tween_property(govde, "scale", temel_olcek, 0.3).set_trans(Tween.TRANS_BACK)


func _cignem() -> void:
	var tw := _yeni_hareket()
	for i in 4:
		tw.tween_property(govde, "scale", temel_olcek * Vector2(1.04, 0.96), 0.13)
		tw.tween_property(govde, "scale", temel_olcek, 0.23)


func _nefes_baslat(hiz: float) -> void:
	if nefes_tw and nefes_tw.is_valid():
		nefes_tw.kill()
	nefes.scale = Vector2.ONE
	var yari := 1.2 / hiz
	var genlik := 0.025 if hiz < 1.0 else 0.018
	nefes_tw = create_tween().set_loops()
	nefes_tw.tween_property(nefes, "scale", Vector2(1.0 + genlik * 0.4, 1.0 + genlik), yari).set_trans(Tween.TRANS_SINE)
	nefes_tw.tween_property(nefes, "scale", Vector2.ONE, yari).set_trans(Tween.TRANS_SINE)


func _sallan() -> void:
	if sallanma_tw and sallanma_tw.is_valid():
		sallanma_tw.kill()
	sallanma_tw = create_tween()
	sallanma_tw.tween_property(nefes, "rotation", 0.04, 0.35).set_trans(Tween.TRANS_SINE)
	sallanma_tw.tween_property(nefes, "rotation", -0.035, 0.5).set_trans(Tween.TRANS_SINE)
	sallanma_tw.tween_property(nefes, "rotation", 0.0, 0.35).set_trans(Tween.TRANS_SINE)


func _goz_kirp() -> void:
	if goz_kapali_tex == null or govde.texture != normal_tex:
		return
	_gorsel(goz_kapali_tex)
	await get_tree().create_timer(0.12).timeout
	if govde.texture == goz_kapali_tex and not oksaniyor:
		_gorsel(normal_tex)


func _karart(karanlik: bool) -> void:
	if oda == null:
		return
	var renk := Color(0.35, 0.38, 0.6) if karanlik else Color.WHITE
	create_tween().tween_property(oda, "modulate", renk, 0.6)


# =====================================================================
# Parçacıklar
# =====================================================================

func _px(p: Vector2) -> Vector2:
	return (p - Vector2(512, 512) + govde.offset) * govde.scale


func _doku(ad: String) -> Texture2D:
	if not _dokular.has(ad):
		var yol := EFEKT_DOKU % ad
		_dokular[ad] = load(yol) if ResourceLoader.exists(yol) else null
	return _dokular[ad]


func _parcacik(ad: String, bas: Vector2, hiz: Vector2, sure: float, boyut: float,
		donus: float = 0.0, gecikme: float = 0.0, yercekimi: bool = false) -> void:
	var tex := _doku(ad)
	if tex == null:
		return
	if az_hareket and randf() < 0.5:
		return   # az hareket: parçacıkların yarısı
	var s := Sprite2D.new()
	s.texture = tex
	s.position = bas
	s.scale = Vector2.ZERO
	s.z_index = 5
	add_child(s)
	var hedef := bas + hiz * sure
	var tw := s.create_tween().set_parallel()
	tw.tween_property(s, "scale", Vector2.ONE * boyut * PARCACIK_OLCEK, 0.18).set_delay(gecikme) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(s, "position:x", hedef.x, sure).set_delay(gecikme)
	tw.tween_property(s, "position:y", hedef.y, sure).set_delay(gecikme) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN if yercekimi else Tween.EASE_OUT)
	tw.tween_property(s, "rotation", donus, sure).set_delay(gecikme)
	tw.tween_property(s, "modulate:a", 0.0, sure * 0.4).set_delay(gecikme + sure * 0.6)
	tw.chain().tween_callback(s.queue_free)


func _patlama(ad: String, adet: int, merkez_px: Vector2, guc: float, sure: float, boyut: float) -> void:
	for i in adet:
		var aci := TAU * i / adet + randf_range(-0.3, 0.3)
		var yon := Vector2(cos(aci), sin(aci))
		_parcacik(ad, _px(merkez_px), yon * guc * randf_range(0.7, 1.1), sure, boyut * randf_range(0.8, 1.2), randf_range(-0.5, 0.5))


# =====================================================================
# Yardımcılar
# =====================================================================

func _seviye_db() -> float:
	var n := capture.get_frames_available()
	if n <= 0:
		return -80.0
	var buf := capture.get_buffer(n)
	var toplam := 0.0
	for f in buf:
		toplam += f.x * f.x + f.y * f.y
	var rms := sqrt(toplam / (buf.size() * 2.0))
	return linear_to_db(maxf(rms, 0.00001))


func _kirp(wav: AudioStreamWAV, bas_sn: float, son_sn: float) -> void:
	if wav.format != AudioStreamWAV.FORMAT_16_BITS and wav.format != AudioStreamWAV.FORMAT_8_BITS:
		return
	var kanal := 2 if wav.stereo else 1
	var ornek_bayt := 2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1
	var kare_bayt := kanal * ornek_bayt
	var toplam_kare: int = wav.data.size() / kare_bayt
	var a := clampi(int(maxf(bas_sn, 0.0) * wav.mix_rate), 0, toplam_kare)
	var b := clampi(int(son_sn * wav.mix_rate), a, toplam_kare)
	wav.data = wav.data.slice(a * kare_bayt, b * kare_bayt)


func _agiz_oynat() -> void:
	var db := AudioServer.get_bus_peak_volume_left_db(ses_bus, 0)
	_gorsel(konusuyor_tex if db > agiz_esik_db else normal_tex)


func _gorsel(tex: Texture2D) -> void:
	if tex == null:
		return
	if kopuk_sapkasi and tex != uyku_tex:
		tex = kare("banyo", tex)                 # her yanı köpük
	elif uykulu and tex == normal_tex and durum == Durum.DINLIYOR:
		tex = kare("uykulu", tex)
	if eli_dolu and tex == normal_tex:
		tex = kare("tasima", tex)
	govde.texture = tex
	var poz := tex.resource_path.get_file()
	govde.flip_h = yon < 0.0 and (poz.begins_with("yan_") or poz.begins_with("uzanma"))
	_sapka_guncelle()
	if ustu:
		ustu.scale.x = -1.0 if govde.flip_h else 1.0
		# oturan uyku pozunda leke yerleri tutmaz; köpüklü karede köpük zaten çizili
		ustu.visible = tex != uyku_tex and tex != kare("banyo", null)
	if icecek_ust:
		icecek_ust.visible = tex == kare("icme", null)


func _simdi() -> float:
	return Time.get_ticks_msec() / 1000.0
