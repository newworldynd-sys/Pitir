extends Node
## Pıtır, çocuğun o an dokunduğu nesnenin adını bir kez söyler. Autoload adı: Kelimeler
## Soru, tekrar isteği, puan yoktur. Dil ebeveyn ayarındadır (Ayarlar.kelime_dili: "iki", "en", "tr" ya da "" = kapalı).
## "iki": önce Türkçe, kısa bir aradan sonra İngilizce ("elma ... apple"). Bir dilin sesi yoksa yalnız öbürü söylenir.
## Ses: res://ses/kelime/<dil>/<kelime>.ogg (ikinci okunuş varsa <kelime>_2.ogg). Dosya yoksa sessiz geçer.
## Yeni kelime: buraya satır ekle, olduğu yerde Kelimeler.soyle("anahtar") çağır, sesi araclar/kelime_uret.py ile hazırla.

const KELIMELER := {
	"elma": {"en": "apple", "tr": "elma"},
	"armut": {"en": "pear", "tr": "armut"},
	"cilek": {"en": "strawberry", "tr": "çilek"},
	"muz": {"en": "banana", "tr": "muz"},
	"havuc": {"en": "carrot", "tr": "havuç"},
	"sut": {"en": "milk", "tr": "süt"},
	"brokoli": {"en": "broccoli", "tr": "brokoli"},
	"top": {"en": "ball", "tr": "top"},
	"cicek": {"en": "flower", "tr": "çiçek"},
	"kelebek": {"en": "butterfly", "tr": "kelebek"},
	"agac": {"en": "tree", "tr": "ağaç"},
	"sepet": {"en": "basket", "tr": "sepet"},
	"sabun": {"en": "soap", "tr": "sabun"},
	"ordek": {"en": "duck", "tr": "ördek"},
	"havlu": {"en": "towel", "tr": "havlu"},
	"dis_fircasi": {"en": "toothbrush", "tr": "diş fırçası"},
	"sapka": {"en": "hat", "tr": "şapka"},
	"balon": {"en": "balloon", "tr": "balon"},
	"davul": {"en": "drum", "tr": "davul"},
	"ay": {"en": "moon", "tr": "ay"},
	# renkler (saksı boyama, balon seçimi)
	"kirmizi": {"en": "red", "tr": "kırmızı"},
	"mavi": {"en": "blue", "tr": "mavi"},
	"sari": {"en": "yellow", "tr": "sarı"},
	"yesil": {"en": "green", "tr": "yeşil"},
	"mor": {"en": "purple", "tr": "mor"},
	"turuncu": {"en": "orange", "tr": "turuncu"},
	"pembe": {"en": "pink", "tr": "pembe"},
	# şekiller (balon seçimi)
	"kalp": {"en": "heart", "tr": "kalp"},
	"yildiz": {"en": "star", "tr": "yıldız"},
	"daire": {"en": "circle", "tr": "daire"},
	# Pıtır'ın bedeni
	"burun": {"en": "nose", "tr": "burun"},
	"gobek": {"en": "tummy", "tr": "göbek"},
	"bas": {"en": "head", "tr": "baş"},
	"dis": {"en": "tooth", "tr": "diş"},
	# banyo
	"su": {"en": "water", "tr": "su"},
	"kopuk": {"en": "bubble", "tr": "köpük"},
	# bahçe
	"tohum": {"en": "seed", "tr": "tohum"},
	"saksi": {"en": "pot", "tr": "saksı"},
	"ruzgar": {"en": "wind", "tr": "rüzgâr"},
	# mutfak
	"kase": {"en": "bowl", "tr": "kase"},
	"kasik": {"en": "spoon", "tr": "kaşık"},
	"bardak": {"en": "glass", "tr": "bardak"},
	"meyve_suyu": {"en": "juice", "tr": "meyve suyu"},
	# gardrop
	"gozluk": {"en": "glasses", "tr": "gözlük"},
	"atki": {"en": "scarf", "tr": "atkı"},
	"papyon": {"en": "bow tie", "tr": "papyon"},
	"tac": {"en": "crown", "tr": "taç"},
	"kurbaga": {"en": "frog", "tr": "kurbağa"},
	"can": {"en": "bell", "tr": "çan"},
	# odalar (oda değişince)
	"oda_yatak": {"en": "bedroom", "tr": "yatak odası"},
	"oda_mutfak": {"en": "kitchen", "tr": "mutfak"},
	"oda_banyo": {"en": "bathroom", "tr": "banyo"},
	"oda_bahce": {"en": "garden", "tr": "bahçe"},
	"oda_atolye": {"en": "workshop", "tr": "atölye"},
	"oda_orman": {"en": "forest", "tr": "orman"},
	# atölye (şekiller; daire, yıldız, kalp yukarıda)
	"kare": {"en": "square", "tr": "kare"},
	"ucgen": {"en": "triangle", "tr": "üçgen"},
	# orman
	"tavsan": {"en": "rabbit", "tr": "tavşan"},
	"sincap": {"en": "squirrel", "tr": "sincap"},
	"kus": {"en": "bird", "tr": "kuş"},
	"kirpi": {"en": "hedgehog", "tr": "kirpi"},
	"baykus": {"en": "owl", "tr": "baykuş"},
	"yaprak": {"en": "leaf", "tr": "yaprak"},
	"mantar": {"en": "mushroom", "tr": "mantar"},
	# plaj
	"oda_plaj": {"en": "beach", "tr": "plaj"},
	"deniz": {"en": "sea", "tr": "deniz"},
	"balik": {"en": "fish", "tr": "balık"},
	"yengec": {"en": "crab", "tr": "yengeç"},
	"deniz_yildizi": {"en": "starfish", "tr": "deniz yıldızı"},
	"kabuk": {"en": "shell", "tr": "deniz kabuğu"},
	"kova": {"en": "bucket", "tr": "kova"},
	"kum_kalesi": {"en": "sandcastle", "tr": "kum kalesi"},
	"marti": {"en": "seagull", "tr": "martı"},
	"hediye": {"en": "gift", "tr": "hediye"},
	# duygular ve boyut
	"mutlu": {"en": "happy", "tr": "mutlu"},
	"uzgun": {"en": "sad", "tr": "üzgün"},
	"saskin": {"en": "surprised", "tr": "şaşkın"},
	"uykulu": {"en": "sleepy", "tr": "uykulu"},
	"kizgin": {"en": "angry", "tr": "kızgın"},
	"buyuk": {"en": "big", "tr": "büyük"},
	"kucuk": {"en": "small", "tr": "küçük"},
	# kalıcı dünya ve üfleme (bahçe)
	"yumurta": {"en": "egg", "tr": "yumurta"},
	"civciv": {"en": "chick", "tr": "civciv"},
	"tavuk": {"en": "hen", "tr": "tavuk"},
	"karahindiba": {"en": "dandelion", "tr": "karahindiba"},
	"papagan": {"en": "parrot", "tr": "papağan"},
	"resim": {"en": "picture", "tr": "resim"},
	# zıt anlamlar ("Düşün"ün zıt sorusu, orman, mutfak)
	"sicak": {"en": "hot", "tr": "sıcak"},
	"soguk": {"en": "cold", "tr": "soğuk"},
	"dolu": {"en": "full", "tr": "dolu"},
	"bos": {"en": "empty", "tr": "boş"},
	"acik": {"en": "open", "tr": "açık"},
	"kapali": {"en": "closed", "tr": "kapalı"},
	"hizli": {"en": "fast", "tr": "hızlı"},
	"yavas": {"en": "slow", "tr": "yavaş"},
	"gunduz": {"en": "day", "tr": "gündüz"},
	"gece": {"en": "night", "tr": "gece"},
	# gökyüzü (pencereler, bahçe, plaj) ve salyangoz
	"gunes": {"en": "sun", "tr": "güneş"},
	"bulut": {"en": "cloud", "tr": "bulut"},
	"yagmur": {"en": "rain", "tr": "yağmur"},
	"salyangoz": {"en": "snail", "tr": "salyangoz"},
	# sayılar (sesleri hazır dursun; sayarak oynama bağlanınca kullanılır)
	"bir": {"en": "one", "tr": "bir"},
	"iki": {"en": "two", "tr": "iki"},
	"uc": {"en": "three", "tr": "üç"},
	"dort": {"en": "four", "tr": "dört"},
	"bes": {"en": "five", "tr": "beş"},
	"alti": {"en": "six", "tr": "altı"},
	"yedi": {"en": "seven", "tr": "yedi"},
	"sekiz": {"en": "eight", "tr": "sekiz"},
	"dokuz": {"en": "nine", "tr": "dokuz"},
	"on": {"en": "ten", "tr": "on"},
	# havaya göre giyinme
	"bere": {"en": "beanie", "tr": "bere"},
	"kar": {"en": "snow", "tr": "kar"},
	# hayvan bakımı (bahçe)
	"ac": {"en": "hungry", "tr": "aç"},
	"tok": {"en": "full", "tr": "tok"},
	"tuy": {"en": "feather", "tr": "tüy"},
	# gün düzeni (gece yukarıda)
	"sabah": {"en": "morning", "tr": "sabah"},
	"oglen": {"en": "noon", "tr": "öğle"},
	"aksam": {"en": "evening", "tr": "akşam"},
	# taşıtlar (yol)
	"oda_yol": {"en": "road", "tr": "yol"},
	"araba": {"en": "car", "tr": "araba"},
	"otobus": {"en": "bus", "tr": "otobüs"},
	"tren": {"en": "train", "tr": "tren"},
	"ucak": {"en": "plane", "tr": "uçak"},
	"gemi": {"en": "ship", "tr": "gemi"},
	"dur": {"en": "stop", "tr": "dur"},
	"gec": {"en": "go", "tr": "geç"},
	# iyi gel (duygular ve çareleri)
	"korkmus": {"en": "scared", "tr": "korkmuş"},
	"saril": {"en": "hug", "tr": "sarıl"},
	"isik": {"en": "light", "tr": "ışık"},
	"nefes": {"en": "breathe", "tr": "nefes"},
	"yatak": {"en": "bed", "tr": "yatak"},
	# Pıtır'a öğret, paylaş
	"evet": {"en": "yes", "tr": "evet"},
	"hayir": {"en": "no", "tr": "hayır"},
	"paylas": {"en": "share", "tr": "paylaş"},
	# hangisi eksik, terazi
	"eksik": {"en": "missing", "tr": "eksik"},
	"esit": {"en": "equal", "tr": "eşit"},
}
const SAYILAR := ["bir", "iki", "uc", "dort", "bes", "alti", "yedi", "sekiz", "dokuz", "on"]
const YOL := "res://ses/kelime/%s/%s.ogg"
## Harfler: ses/harf/<dil>/<ad>.ogg. Türkçeye özgü harflerin dosya adı: ç c2, ğ g2, ı i2, ö o2, ş s2, ü u2.
const HARFLER := {"tr": "abcçdefgğhıijklmnoöprsştuüvyz", "en": "abcdefghijklmnopqrstuvwxyz"}
const HARF_YOLU := "res://ses/harf/%s/%s.ogg"
const HARF_ADI := {"ç": "c2", "ğ": "g2", "ı": "i2", "ö": "o2", "ş": "s2", "ü": "u2"}
const ARA_SN := 2.0            # iki kelime arasında en az bu kadar sessizlik
const DAKIKADA_EN_COK := 4     # üst sınır, hedef değil: gerisi sessizce atlanır
const AYNI_SN := 12.0          # aynı kelime bu süre içinde yinelenmez: dırdır etmesin
const DIL_ARASI_SN := 0.45     # iki dilde söylerken aradaki nefes

const ARKADAS_PERDE := 1.2    # arkadaşın (papağan) sesi: aynı kayıt, daha ince

signal soylendi(anahtar: String)
signal arkadas_konusuyor(acik: bool)
signal sayildi(n: int)

var oynatici: AudioStreamPlayer
var pitir                      # pitir.gd kendini tanıtır
var _serbest_an := 0.0
var _anlar: Array = []         # son bir dakikada söylenenlerin anları
var _son := {}                 # anahtar -> son söylendiği an
var _okunus := {}              # anahtar -> sıradaki okunuş
var _bekleyen := 0
var _sirada := false            # söylenmek üzere bekleyen kelime var
var _say_dil := 1              # sayarken sıradaki dil (iki dilde: her sayışta değişir)
var _kuyruk: Array = []          # iki dilde: ikinci dilin sesi
## İki dil seçiliyken ikinci dili (İngilizce) Pıtır değil arkadaşı söyler (arkadas.gd kendini tanıtır).
var arkadas
var _arkadasta := false
var _son_anahtar := ""


func _ready() -> void:
	SesYoneticisi._bus("Kelime")
	oynatici = AudioStreamPlayer.new()
	oynatici.bus = "Kelime"
	add_child(oynatici)
	oynatici.finished.connect(_bitti)


## Dosya adı: ş, ğ, ı ve boşluk içermez. "diş fırçası" -> "dis_fircasi"
static func dosya_adi(kelime: String) -> String:
	var s := kelime.to_lower().replace(" ", "_")
	for c in {"ç": "c", "ğ": "g", "ı": "i", "ö": "o", "ş": "s", "ü": "u", "â": "a", "î": "i", "û": "u"}:
		s = s.replace(c, {"ç": "c", "ğ": "g", "ı": "i", "ö": "o", "ş": "s", "ü": "u", "â": "a", "î": "i", "û": "u"}[c])
	return s


## Ayara göre söylenecek diller, sırayla.
func _diller() -> Array:
	match Ayarlar.kelime_dili:
		"iki": return ["tr", "en"]
		"": return []
	return [Ayarlar.kelime_dili]


func _sesler(anahtar: String, dil: String) -> Array:
	var ad := dosya_adi(KELIMELER[anahtar][dil])
	var l := []
	for ek in ["", "_2", "_3"]:
		var y := YOL % [dil, ad + ek]
		if ResourceLoader.exists(y):
			l.append(y)
	return l


## Kelimenin, şu an söylenecek dillerin en az birinde sesi var mı (sesi olmayan kelime sorulmaz).
func sesi_var(anahtar: String) -> bool:
	if not KELIMELER.has(anahtar):
		return false
	var diller := _diller()
	if diller.is_empty():
		diller = ["tr", "en"] if Ayarlar.cihaz_dili() == "iki" else ["en"]
	return diller.any(func(d): return not _sesler(anahtar, d).is_empty())


func konusuyor() -> bool:
	return oynatici.playing


## Kelime söyleniyor ya da birazdan söylenecek: Pıtır'ın tepki sesi araya girmez.
func mesgul() -> bool:
	return _sirada or oynatici.playing or not _kuyruk.is_empty()


## Kelimeyi küçük bir gecikmeyle söyler (önce nesnenin kendi sesi duyulsun). Uygun an değilse sessizce vazgeçer.
func soyle(anahtar: String, gecikme: float = 0.35) -> void:
	if Ayarlar.kelime_dili == "" or not KELIMELER.has(anahtar):
		return
	var an := _an()
	if an + gecikme < _serbest_an or an - _son.get(anahtar, -INF) < AYNI_SN:
		return
	_anlar = _anlar.filter(func(a): return an - a < 60.0)
	if _anlar.size() >= DAKIKADA_EN_COK:
		return
	var diller := []                # sesi olan diller: [[dil, okunuşlar], ...]
	for d in _diller():
		var l := _sesler(anahtar, d)
		if not l.is_empty():
			diller.append(l)
	if diller.is_empty():
		return
	_serbest_an = an + gecikme + ARA_SN
	_bekleyen += 1
	var benim := _bekleyen
	_sirada = true
	await get_tree().create_timer(gecikme).timeout
	# Pıtır tepki sesi çıkarıyorsa önce o bitsin
	for i in 15:
		if benim != _bekleyen or not SesYoneticisi.pitir_konusuyor():
			break
		await get_tree().create_timer(0.1).timeout
	if benim != _bekleyen:
		return
	_sirada = false
	if oynatici.playing or Ayarlar.kelime_dili == "":
		return
	# çocuk konuşuyorsa ya da Pıtır onu taklit ediyorsa araya girilmez
	if pitir and (pitir.duraklatildi_mi or pitir.durum in [pitir.Durum.KAYDEDIYOR, pitir.Durum.BEKLIYOR, pitir.Durum.KONUSUYOR]):
		return
	var no: int = _okunus.get(anahtar, 0)
	_okunus[anahtar] = no + 1
	var akislar: Array = diller.map(func(l: Array): return load(l[no % l.size()]))
	_ses_sahibi(false)
	oynatici.stream = akislar.pop_front()
	oynatici.play()
	_kuyruk = akislar
	_son_anahtar = anahtar
	_son[anahtar] = _an()
	_anlar.append(_an())
	var toplam: float = oynatici.stream.get_length()
	for a in akislar:
		toplam += DIL_ARASI_SN + a.get_length()
	_serbest_an = _an() + toplam + ARA_SN
	SesYoneticisi.muzigi_kis(true)
	if pitir:
		pitir.agiz_ac(true)
	soylendi.emit(anahtar)
	OyunDurumu.kelime_duyuldu(anahtar)


## Kelimeyi bekletmeden ve hız sınırlarına takılmadan söyler ("Bul bakalım" oyunu sorar).
## Ebeveyn kelimeleri kapattıysa cihazın diliyle söylenir. Toplam süreyi döndürür (ses yoksa 0).
func hemen(anahtar: String) -> float:
	sus()
	if not KELIMELER.has(anahtar):
		return 0.0
	var diller := _diller()
	if diller.is_empty():
		diller = ["tr", "en"] if Ayarlar.cihaz_dili() == "iki" else ["en"]
	var akislar := []
	for d in diller:
		var l := _sesler(anahtar, d)
		if not l.is_empty():
			akislar.append(load(l[0]))
	if akislar.is_empty():
		return 0.0
	var toplam := -DIL_ARASI_SN
	for a in akislar:
		toplam += DIL_ARASI_SN + a.get_length()
	_ses_sahibi(false)
	oynatici.stream = akislar.pop_front()
	oynatici.play()
	_kuyruk = akislar
	_son_anahtar = anahtar
	_son[anahtar] = _an()
	_serbest_an = _an() + toplam + ARA_SN
	SesYoneticisi.muzigi_kis(true)
	OyunDurumu.kelime_duyuldu(anahtar)
	return toplam


## Harflerin öğretildiği dil. Harf adları dilden dile değiştiği için tek dildir: İngilizce
## (Türkçe telefonda da). Yalnız ebeveyn dili "Türkçe" seçtiyse Türkçe harfler öğretilir.
func harf_dili() -> String:
	return "tr" if Ayarlar.kelime_dili == "tr" else "en"


## Sesi hazır olan harfler (küçük harf). Ses üretilmediyse boş döner; harf turu o zaman hiç çıkmaz.
func harfler() -> Array:
	var dil := harf_dili()
	var l := []
	for h in HARFLER[dil]:
		if ResourceLoader.exists(HARF_YOLU % [dil, HARF_ADI.get(h, h)]):
			l.append(h)
	return l


## Harfi söyler, süresini döndürür.
func harf_soyle(h: String) -> float:
	sus()
	var yol: String = HARF_YOLU % [harf_dili(), HARF_ADI.get(h, h)]
	if not ResourceLoader.exists(yol):
		return 0.0
	_ses_sahibi(false)
	oynatici.stream = load(yol)
	oynatici.play()
	_serbest_an = _an() + oynatici.stream.get_length() + ARA_SN
	SesYoneticisi.muzigi_kis(true)
	return oynatici.stream.get_length()


## Bu harfle başlayan kelimeler (harfin öğretildiği dilde).
func harfle_baslayanlar(h: String) -> Array:
	var dil := harf_dili()
	return KELIMELER.keys().filter(func(k): return KELIMELER[k][dil].begins_with(h))


## Sayarak oynama: n. şeyi sayar (1-10); sayının rakamı da ekranda belirir (canlilik.gd, sayildi sinyali). Hızlı gelen sayılar birbirini keser, hız sınırı yoktur.
## İki dil seçiliyken sayı tek dilde söylenir; her yeni sayışta (n = 1) dil değişir.
func say(n: int) -> void:
	if n < 1 or n > SAYILAR.size():
		return
	sayildi.emit(n)
	if Ayarlar.kelime_dili == "":
		return
	if pitir and (pitir.duraklatildi_mi or pitir.durum in [pitir.Durum.KAYDEDIYOR, pitir.Durum.BEKLIYOR, pitir.Durum.KONUSUYOR]):
		return
	var diller := _diller()
	if n == 1:
		_say_dil += 1
	var l := _sesler(SAYILAR[n - 1], diller[_say_dil % diller.size()])
	if l.is_empty():
		return
	sus()
	var ikinci: bool = diller.size() > 1 and _say_dil % diller.size() > 0
	_ses_sahibi(ikinci)
	oynatici.stream = load(l[0])
	oynatici.play()
	_serbest_an = _an() + oynatici.stream.get_length() + 0.8
	SesYoneticisi.muzigi_kis(true)
	if pitir and not _arkadasta:
		pitir.agiz_ac(true)
	OyunDurumu.kelime_duyuldu(SAYILAR[n - 1])


func sus() -> void:
	_bekleyen += 1
	_sirada = false
	_kuyruk.clear()
	if oynatici.playing:
		oynatici.stop()
		_bitti()


func _bitti() -> void:
	if not _kuyruk.is_empty():       # ikinci dil: kısa bir nefesten sonra
		var benim := _bekleyen
		if pitir:
			pitir.agiz_ac(false)
		await get_tree().create_timer(DIL_ARASI_SN).timeout
		if benim == _bekleyen and not _kuyruk.is_empty() and not oynatici.playing:
			_ses_sahibi(true)
			oynatici.stream = _kuyruk.pop_front()
			oynatici.play()
			if pitir and not _arkadasta:
				pitir.agiz_ac(true)
			return
		if benim != _bekleyen:
			return
	_ses_sahibi(false)
	SesYoneticisi.muzigi_kis(false)
	if pitir:
		pitir.agiz_ac(false)


## Sıradaki sesi kim söylüyor: Pıtır (olağan perde) ya da arkadaşı (ince perde, gagası oynar).
func _ses_sahibi(ikinci_dil: bool) -> void:
	var yeni: bool = ikinci_dil and arkadas != null and arkadas.aktif()
	oynatici.pitch_scale = ARKADAS_PERDE if yeni else 1.0
	if yeni != _arkadasta:
		_arkadasta = yeni
		arkadas_konusuyor.emit(yeni)


## Arkadaş son söylenen kelimeyi kendi dilinde (ikinci dil) bir kez daha söyler. Ses yoksa false.
func arkadas_tekrar() -> bool:
	var diller := _diller()
	if diller.size() < 2 or not KELIMELER.has(_son_anahtar) or mesgul():
		return false
	var l := _sesler(_son_anahtar, diller[1])
	if l.is_empty():
		return false
	sus()
	_ses_sahibi(true)
	oynatici.stream = load(l[0])
	oynatici.play()
	_serbest_an = _an() + oynatici.stream.get_length() + ARA_SN
	SesYoneticisi.muzigi_kis(true)
	return true


func _an() -> float:
	return Time.get_ticks_msec() / 1000.0
