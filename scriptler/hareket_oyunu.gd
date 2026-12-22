extends Node
## Pıtır'la Hareket: Pıtır müzikle hareket eder, çocuk isterse karşısında eşlik eder.
## Telefon sabit durur: oyun sırasında ekrana dokunmak, kamera ya da ivmeölçer gerekmez; doğrulama ve puan yoktur.
## Pıtır'a ya da herhangi bir düğmeye dokunmak oyunu bırakır. Ebeveyn "oturarak" seçerse yalnızca
## oturarak yapılabilen hareketler gelir.

signal bitti

@export var pitir_yolu: NodePath
const VURUS := 60.0 / 124.0        # muzik_oyun.ogg temposu
const TEKRAR := 4
const AYAKTA := ["zipla", "yana_egil", "comel", "uzan", "don", "sallan", "dans", "el_salla"]
const OTURARAK := ["yana_egil", "uzan", "sallan", "el_salla"]
const HAREKET_SAYISI := 8

var pitir
var calisiyor := false
var liste: Array = []
var adim := 0
var tekrar := 0
var sayac := 0.0


func _ready() -> void:
	pitir = get_node(pitir_yolu)


func dugme() -> void:
	if calisiyor:
		dur()
	else:
		basla()


func basla() -> void:
	if calisiyor or not pitir.oyun_basla():
		return
	calisiyor = true
	liste = _liste_kur()
	adim = 0
	tekrar = 0
	sayac = 0.6
	SesYoneticisi.muzik("muzik_oyun", 0.4)


## Aynı hareket art arda gelmez.
func _liste_kur() -> Array:
	var kaynak: Array = OTURARAK if Ayarlar.oturarak else AYAKTA
	var l := []
	while l.size() < HAREKET_SAYISI:
		var tur := kaynak.duplicate()
		tur.shuffle()
		if not l.is_empty() and tur[0] == l.back():
			tur.reverse()
		l.append_array(tur)
	return l.slice(0, HAREKET_SAYISI)


func _process(delta: float) -> void:
	if not calisiyor:
		return
	if pitir.durum != pitir.Durum.OYUN:      # dokunma, davul, uyku, oda değişimi, arka plan
		_kapan()
		return
	sayac -= delta
	if sayac > 0.0:
		return
	if adim >= liste.size():
		_kapan()
		pitir.sevin("hareket")
		OyunDurumu.etkinlik_say("hareket")
		OyunDurumu.kozmetik_ac("kis_beresi")
		return
	pitir.hareket_yap(liste[adim], VURUS * 2.0, tekrar)
	SesYoneticisi.efekt("pop" if tekrar == 0 else "tik", 0.04, -8.0)
	sayac += VURUS * 2.0
	tekrar += 1
	if tekrar >= TEKRAR:
		tekrar = 0
		adim += 1
		sayac += VURUS * 2.0                  # hareketler arasında kısa nefes


func dur() -> void:
	if calisiyor:
		_kapan()
		pitir.oyun_bitir()


func _kapan() -> void:
	calisiyor = false
	if pitir.durum != pitir.Durum.UYKU:
		SesYoneticisi.muzik("muzik_ana", 0.8)
	bitti.emit()
