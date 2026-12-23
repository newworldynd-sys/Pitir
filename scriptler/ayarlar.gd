extends Node
## Ebeveyn ayarları. Autoload adı: Ayarlar
## Yalnızca ebeveyn kapısının arkasından değiştirilir; user://ayarlar.cfg dosyasında tutulur.

signal degisti

const YOL := "user://ayarlar.cfg"

var muzik := true
var efekt := true
var kelime_dili := "en"       # Pıtır nesne adlarını bu dilde söyler: "iki" (önce tr, sonra en), "en", "tr", "" = kapalı
var dil_secildi := false      # ebeveyn elle seçti; seçmediyse dil cihazdan gelir
var mikrofon := true          # ses taklidi
var az_hareket := false       # sallanma/titreme yumuşar, parçacıklar azalır
var oturarak := false         # hareket oyunu oturarak yapılabilen hareketlerle
var egme := true              # telefonu eğme ve sallama (ivmeölçer)
var egim_ters := false        # eğme yönü cihazda ters çıkıyorsa
var ufleme := 1               # karahindibayı üfleme: 0 kolay, 1 orta, 2 zor
var sure_siniri := 0          # dakika; 0 = sınırsız. Dolunca Pıtır esneyip uyur.


func _ready() -> void:
	kelime_dili = cihaz_dili()
	yukle()
	# SesYoneticisi kendi bus'larını _ready'de kurar; uygulamayı bir kare sonra yap
	uygula.call_deferred()


func yukle() -> void:
	var c := ConfigFile.new()
	if c.load(YOL) != OK:
		return
	muzik = c.get_value("ses", "muzik", true)
	efekt = c.get_value("ses", "efekt", true)
	mikrofon = c.get_value("ses", "mikrofon", true)
	dil_secildi = c.has_section_key("ses", "kelime_dili")
	if dil_secildi:
		kelime_dili = str(c.get_value("ses", "kelime_dili", "en"))
		if kelime_dili not in ["iki", "en", "tr", ""]:
			kelime_dili = ""
	az_hareket = c.get_value("erisim", "az_hareket", false)
	oturarak = c.get_value("erisim", "oturarak", false)
	egme = c.get_value("erisim", "egme", true)
	egim_ters = c.get_value("erisim", "egim_ters", false)
	ufleme = clampi(int(c.get_value("erisim", "ufleme", 1)), 0, 2)
	sure_siniri = int(c.get_value("sure", "sinir_dk", 0))


func kaydet() -> void:
	var c := ConfigFile.new()
	c.set_value("ses", "muzik", muzik)
	c.set_value("ses", "efekt", efekt)
	c.set_value("ses", "mikrofon", mikrofon)
	if dil_secildi:               # seçilmediyse yazılmaz: cihaz dili değişirse ya da yeni sesler gelirse ona uyar
		c.set_value("ses", "kelime_dili", kelime_dili)
	c.set_value("erisim", "az_hareket", az_hareket)
	c.set_value("erisim", "oturarak", oturarak)
	c.set_value("erisim", "egme", egme)
	c.set_value("erisim", "egim_ters", egim_ters)
	c.set_value("erisim", "ufleme", ufleme)
	c.set_value("sure", "sinir_dk", sure_siniri)
	c.save(YOL)
	uygula()


## Cihaz Türkçe ise iki dil (önce Türkçe, sonra İngilizce), değilse İngilizce.
## Türkçe sesler pakette yokken "iki" kendiliğinden yalnız İngilizce söyler.
func cihaz_dili() -> String:
	return "iki" if OS.get_locale_language() == "tr" else "en"


## Ebeveyn panelinden dil seçimi.
func dil_sec(dil: String) -> void:
	kelime_dili = dil
	dil_secildi = true
	kaydet()


func uygula() -> void:
	var m := AudioServer.get_bus_index("Muzik")
	if m != -1:
		AudioServer.set_bus_mute(m, not muzik)
	for ad in ["Efekt", "Pitir"]:
		var e := AudioServer.get_bus_index(ad)
		if e != -1:
			AudioServer.set_bus_mute(e, not efekt)
	degisti.emit()
