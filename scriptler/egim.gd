extends Node
## Telefonu eğme ve sallama (ivmeölçer). İzin gerektirmez; bilgisayarda ivme sıfır okunur ve hiçbir şey olmaz.
## - Eğim: -1 (sola yatık) ile +1 (sağa yatık) arası yumuşatılmış değer. Odadaki havayı (toz, polen, kar)
##   o yana sürükler; görünen oda `egildi(egim, delta)` sunuyorsa ona da verilir (plajda top yuvarlanır).
## - Sallama: telefon sallanınca görünen odanın `sallandi()` yöntemi çağrılır (ormanda ağaçtan elma düşer,
##   bahçede rüzgâr gülü döner, plajda balık zıplar); oda sunmuyorsa Pıtır ilgilenir.
## Bir oyun paneli açıkken, geçişte ve Pıtır uyurken çalışmaz. "Az hareket" ayarı açıkken hava sürüklenmez.

const YERCEKIMI := 9.8
const SALLAMA_ESIK := 13.0        # yerçekiminden sapma (m/s²): yürürken oluşmaz, bilerek sallamak gerekir
const SALLAMA_ARA := 1.3
const HAVA_ITME := 70.0

var ana
var canlilik
var egim := 0.0
var bekleme := 0.0
var var_mi := false               # cihazda ivmeölçer okundu mu


func _process(delta: float) -> void:
	oku(Input.get_accelerometer(), delta)


## Sınanabilsin diye ivme dışarıdan verilir.
func oku(ivme: Vector3, delta: float) -> void:
	if ana == null:
		return
	bekleme = maxf(0.0, bekleme - delta)
	if ivme == Vector3.ZERO:
		return
	var_mi = true
	if not Ayarlar.egme:                     # ebeveyn kapattı
		egim = 0.0
		return
	var yon := -1.0 if Ayarlar.egim_ters else 1.0
	egim = lerpf(egim, clampf(yon * ivme.x / YERCEKIMI, -1.0, 1.0), minf(1.0, delta * 6.0))
	if ana.gecis or ana._oyun_acik() or ana.album.acik_mi() or ana.ebeveyn.acik_mi() \
			or ana.pitir.durum == ana.pitir.Durum.UYKU or ana.pitir.duraklatildi_mi:
		return
	var oda = ana.odalar[ana.oda]
	if canlilik and not Ayarlar.az_hareket:
		canlilik.havayi_it(ana.oda, egim * HAVA_ITME)
	if oda.has_method("egildi"):
		oda.egildi(egim, delta)
	if bekleme <= 0.0 and absf(ivme.length() - YERCEKIMI) > SALLAMA_ESIK:
		bekleme = SALLAMA_ARA
		salla()


func salla() -> void:
	var oda = ana.odalar[ana.oda]
	ana.pitir.etkilesim()
	OyunDurumu.etkinlik_say("salla")
	if oda.has_method("sallandi"):
		oda.sallandi()
	elif ana.pitir.durum == ana.pitir.Durum.DINLIYOR:
		ana.pitir.ilgilen()
