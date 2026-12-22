extends Node
## Pıtır, çocuğun o an dokunduğu nesnenin adını bir kez söyler. Autoload adı: Kelimeler
## Soru, tekrar isteği, puan yoktur. Dil ebeveyn ayarındadır (Ayarlar.kelime_dili: "en", "tr" ya da "" = kapalı).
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
}
const YOL := "res://ses/kelime/%s/%s.ogg"
const ARA_SN := 2.0            # iki kelime arasında en az bu kadar sessizlik
const DAKIKADA_EN_COK := 4     # üst sınır, hedef değil: gerisi sessizce atlanır
const AYNI_SN := 12.0          # aynı kelime bu süre içinde yinelenmez: dırdır etmesin

signal soylendi(anahtar: String)

var oynatici: AudioStreamPlayer
var pitir                      # pitir.gd kendini tanıtır
var _serbest_an := 0.0
var _anlar: Array = []         # son bir dakikada söylenenlerin anları
var _son := {}                 # anahtar -> son söylendiği an
var _okunus := {}              # anahtar -> sıradaki okunuş
var _bekleyen := 0
var _sirada := false            # söylenmek üzere bekleyen kelime var


func _ready() -> void:
	SesYoneticisi._bus("Kelime")
	oynatici = AudioStreamPlayer.new()
	oynatici.bus = "Kelime"
	add_child(oynatici)
	oynatici.finished.connect(_bitti)


## Dosya adı: ş, ğ, ı ve boşluk içermez. "diş fırçası" -> "dis_fircasi"
static func dosya_adi(kelime: String) -> String:
	var s := kelime.to_lower().replace(" ", "_")
	for c in {"ç": "c", "ğ": "g", "ı": "i", "ö": "o", "ş": "s", "ü": "u"}:
		s = s.replace(c, {"ç": "c", "ğ": "g", "ı": "i", "ö": "o", "ş": "s", "ü": "u"}[c])
	return s


func _sesler(anahtar: String) -> Array:
	var ad := dosya_adi(KELIMELER[anahtar][Ayarlar.kelime_dili])
	var l := []
	for ek in ["", "_2", "_3"]:
		var y := YOL % [Ayarlar.kelime_dili, ad + ek]
		if ResourceLoader.exists(y):
			l.append(y)
	return l


func konusuyor() -> bool:
	return oynatici.playing


## Kelime söyleniyor ya da birazdan söylenecek: Pıtır'ın tepki sesi araya girmez.
func mesgul() -> bool:
	return _sirada or oynatici.playing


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
	var sesler := _sesler(anahtar)
	if sesler.is_empty():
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
	oynatici.stream = load(sesler[no % sesler.size()])
	oynatici.play()
	_son[anahtar] = _an()
	_anlar.append(_an())
	_serbest_an = _an() + oynatici.stream.get_length() + ARA_SN
	SesYoneticisi.muzigi_kis(true)
	if pitir:
		pitir.agiz_ac(true)
	soylendi.emit(anahtar)


func sus() -> void:
	_bekleyen += 1
	_sirada = false
	if oynatici.playing:
		oynatici.stop()
		_bitti()


func _bitti() -> void:
	SesYoneticisi.muzigi_kis(false)
	if pitir:
		pitir.agiz_ac(false)


func _an() -> float:
	return Time.get_ticks_msec() / 1000.0
