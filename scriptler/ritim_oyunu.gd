extends Node
## Karşılıklı Ritim (GDD imza mekaniği, P0-01) – dokunmatik davul sürümü.
##
## Akış:
##  1. Çocuk davula vurur → Pıtır dinler, başını ritme sallar.
##  2. Çocuk ~0.9 sn durunca → Pıtır aynı ritmi kendi davulunda çalar (taklit).
##  3. Bazen Pıtır kendi küçük ritmini önerir ve bekler (davul hafifçe nabız atar).
##  4. Çocuk cevap verirse sıra döner; vuruş sayısı tutarsa Pıtır küçük bir sevinç dansı yapar.
##  5. Çocuk 5 sn cevap vermezse Pıtır daveti sessizce bırakır. Puan, yanlış işareti, geri sayım yok.
## Boştayken Pıtır bir kez kendiliğinden davet eder; çocuk etkileşmedikçe tekrar etmez.

@export var pitir_yolu: NodePath
@export var davul_yolu: NodePath

const SIRA_BITTI := 0.9        # çocuğun sırası bu kadar sessizlikle biter
const CEVAP_BEKLEME := 5.0      # Pıtır'ın önerisinden sonra bekleme
const EN_AZ_ARA := 0.14
const EN_COK_ARA := 0.9
const EN_COK_VURUS := 8
const ONERI_OLASILIK := 0.6
const EN_COK_TUR := 4

## Pıtır'ın önerebileceği kısa kalıplar (vuruş aralıkları, sn)
const KALIPLAR := [
	[0.4],                  # tak tak
	[0.4, 0.4],             # tak tak tak
	[0.25, 0.25, 0.5],      # ta-ta-ta  tak
	[0.5, 0.25, 0.25],      # tak  ta-ta-ta
	[0.3, 0.3, 0.3],        # tak tak tak tak
]

enum Faz { KAPALI, COCUK, PITIR, BEKLE }
var faz: Faz = Faz.KAPALI

var pitir
var davul: BaseButton
var vuruslar: Array[float] = []
var son_vurus := 0.0
var bekleme_bas := 0.0
var oneri_vurus := 0          # Pıtır'ın son önerisindeki vuruş sayısı (0 = öneri yok)
var tur := 0
var sira := 0
var nabiz: Tween


func _ready() -> void:
	pitir = get_node(pitir_yolu)
	davul = get_node(davul_yolu)
	davul.button_down.connect(cocuk_vurdu)   # basar basmaz: ilk tepki gecikmesiz
	pitir.dokunuldu.connect(_pitir_dokunuldu)
	pitir.bosta_kaldi.connect(_davet_et)
	pitir.duraklatildi.connect(_sessizce_bitir)
	pitir.uyudu.connect(_sessizce_bitir)
	pitir.tepki_basladi.connect(_pitir_tepki_verdi)


func _process(_delta: float) -> void:
	var simdi := _simdi()
	if faz == Faz.COCUK and simdi - son_vurus > SIRA_BITTI:
		_pitir_cevaplasin()
	elif faz == Faz.BEKLE and simdi - bekleme_bas > CEVAP_BEKLEME:
		_bitir()


# ---------------------------------------------------------------------

func cocuk_vurdu() -> void:
	SesYoneticisi.efekt("davul_cocuk", 0.03)
	_davul_bas_animasyonu()
	if faz != Faz.KAPALI and pitir.durum != pitir.Durum.RITIM:
		_sessizce_bitir()   # Pıtır bu arada başka bir şeye geçtiyse temiz başla
	if pitir.durum == pitir.Durum.UYKU:
		pitir.uyan()      # davul sesi Pıtır'ı neşeyle uyandırır; ritim başlamaz
		return
	if faz == Faz.KAPALI:
		if not pitir.ritim_basla():
			return
		tur = 0
		oneri_vurus = 0
	if faz != Faz.COCUK:
		sira += 1          # Pıtır çalıyorsa sözü çocuğa bırakır
		vuruslar.clear()
		faz = Faz.COCUK
		_nabiz_durdur()
	if vuruslar.size() < EN_COK_VURUS:
		vuruslar.append(_simdi())
	son_vurus = _simdi()
	pitir.etkilesim()
	pitir.ritim_dinle_vurus()


func _pitir_cevaplasin() -> void:
	faz = Faz.PITIR
	tur += 1
	var benim := sira
	var araliklar := _araliklar(vuruslar)
	await _bekle(0.35)
	if benim != sira:
		return
	# Önerisine aynı sayıda vuruşla cevap geldiyse: birlikte çaldık!
	if oneri_vurus > 0 and vuruslar.size() == oneri_vurus:
		pitir.ritim_sevin()
		OyunDurumu.etkinlik_say("ritim")
		OyunDurumu.kozmetik_ac("gozluk_yildiz")
		await _bekle(0.8)
		if benim != sira:
			return
	# Çocuğun ritmini taklit et (çocuğun uydurduğu ritim de değerlidir)
	var tamam: bool = await _cal(araliklar, benim)
	if not tamam:
		return
	OyunDurumu.kozmetik_ac("davulcu_sapkasi")
	oneri_vurus = 0
	if tur < EN_COK_TUR and randf() < ONERI_OLASILIK:
		await _bekle(0.6)
		if benim != sira:
			return
		var kalip: Array = KALIPLAR.pick_random()
		var calindi: bool = await _cal(kalip, benim)
		if not calindi:
			return
		oneri_vurus = kalip.size() + 1
		_cocugu_bekle()
	else:
		await _bekle(0.4)
		if benim == sira:
			_bitir()


func _davet_et() -> void:
	if faz != Faz.KAPALI or not davul.is_visible_in_tree() or not pitir.ritim_basla():
		return   # davul yalnızca yatak odasında; mutfakta ritim daveti yok
	tur = 0
	sira += 1
	var benim := sira
	faz = Faz.PITIR
	await _bekle(0.3)
	if benim != sira:
		return
	var kalip: Array = KALIPLAR[0]
	var calindi: bool = await _cal(kalip, benim)
	if not calindi:
		return
	oneri_vurus = kalip.size() + 1
	_cocugu_bekle()


func _cocugu_bekle() -> void:
	faz = Faz.BEKLE
	bekleme_bas = _simdi()
	pitir.ritim_bekle()
	_nabiz_baslat()


## Kalıbı Pıtır'ın davulunda çalar. Araya çocuk girerse false döner.
func _cal(araliklar: Array, benim: int) -> bool:
	faz = Faz.PITIR
	pitir.ritim_vur()
	for a in araliklar:
		await _bekle(a)
		if benim != sira:
			return false
		if pitir.durum != pitir.Durum.RITIM:
			_sessizce_bitir()
			return false
		pitir.ritim_vur()
	await _bekle(0.25)
	if benim == sira and pitir.durum != pitir.Durum.RITIM:
		_sessizce_bitir()
		return false
	return benim == sira


func _araliklar(zamanlar: Array[float]) -> Array:
	var a := []
	for i in range(1, zamanlar.size()):
		a.append(clampf(zamanlar[i] - zamanlar[i - 1], EN_AZ_ARA, EN_COK_ARA))
	return a


func _bitir() -> void:
	sira += 1
	faz = Faz.KAPALI
	oneri_vurus = 0
	_nabiz_durdur()
	pitir.ritim_bitir()


## Pıtır başka bir tepkiye geçtiyse ya da uygulama duraklatıldıysa: Pıtır'ın durumuna dokunmadan kapan.
func _sessizce_bitir() -> void:
	sira += 1
	faz = Faz.KAPALI
	oneri_vurus = 0
	_nabiz_durdur()


func _pitir_tepki_verdi(_ad: String) -> void:
	if faz != Faz.KAPALI:
		_sessizce_bitir()


func _pitir_dokunuldu(_bolge: String) -> void:
	if faz != Faz.KAPALI:
		_sessizce_bitir()


# ---------------------------------------------------------------------

func _davul_bas_animasyonu() -> void:
	davul.pivot_offset = davul.size / 2
	var tw := create_tween()
	tw.tween_property(davul, "scale", Vector2(0.88, 0.88), 0.05)
	tw.tween_property(davul, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _nabiz_baslat() -> void:
	_nabiz_durdur()
	davul.pivot_offset = davul.size / 2
	nabiz = create_tween().set_loops()
	nabiz.tween_property(davul, "scale", Vector2(1.08, 1.08), 0.4).set_trans(Tween.TRANS_SINE)
	nabiz.tween_property(davul, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_SINE)


func _nabiz_durdur() -> void:
	if nabiz and nabiz.is_valid():
		nabiz.kill()
	if davul:
		davul.scale = Vector2.ONE


func _bekle(sn: float) -> void:
	await get_tree().create_timer(sn).timeout


func _simdi() -> float:
	return Time.get_ticks_msec() / 1000.0
