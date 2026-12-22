extends Node
## Müzik ve efekt çalar. Autoload adı: SesYoneticisi
## Kullanım:
##   SesYoneticisi.muzik("muzik_ana")        # res://ses/muzik/muzik_ana.ogg, çapraz geçişle
##   SesYoneticisi.efekt("boing")            # res://ses/efekt/boing.ogg, hafif perde oynamasıyla
##   SesYoneticisi.muzigi_kis(true/false)    # Pıtır konuşurken / çocuk konuşurken müziği kıs

const MUZIK_YOLU := "res://ses/muzik/%s.ogg"
const EFEKT_YOLU := "res://ses/efekt/%s.ogg"
const MUZIK_DB := -9.0     # normal müzik seviyesi
const KISIK_DB := -26.0    # konuşma sırasında
const EFEKT_KANAL := 8
const PITIR_YOLU := "res://ses/pitir/%s.ogg"
const PITIR_ARA_SN := 1.2          # Pıtır'ın iki tepki sesi arasında en az bu kadar boşluk
const PITIR_AYNI_SN := 7.0         # aynı tepki sesi bu süre içinde yinelenmez

var muzik_bus: int
var efekt_bus: int
var _muzik_a: AudioStreamPlayer
var _muzik_b: AudioStreamPlayer
var _aktif: AudioStreamPlayer
var _efektler: Array[AudioStreamPlayer] = []
var _onbellek := {}
var _kisik := false
var _kis_tw: Tween
var _pitir: AudioStreamPlayer
var _pitir_bitis := -100.0
var _pitir_son := {}               # tepki adı -> son çalındığı an
var _pitir_no := {}                # tepki adı -> sıradaki kayıt


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	muzik_bus = _bus("Muzik")
	efekt_bus = _bus("Efekt")
	AudioServer.set_bus_volume_db(muzik_bus, MUZIK_DB)
	_muzik_a = _oynatici("Muzik")
	_muzik_b = _oynatici("Muzik")
	for i in EFEKT_KANAL:
		_efektler.append(_oynatici("Efekt"))
	_pitir = _oynatici("Efekt")


func muzik(ad: String, gecis: float = 0.8) -> void:
	var s := _yukle(MUZIK_YOLU % ad)
	if s == null:
		return
	if _aktif and _aktif.stream == s and _aktif.playing:
		return
	if s is AudioStreamOggVorbis:
		s.loop = true
	var yeni := _muzik_b if _aktif == _muzik_a else _muzik_a
	yeni.stream = s
	yeni.volume_db = -40.0
	yeni.play()
	var tw := create_tween().set_parallel()
	tw.tween_property(yeni, "volume_db", 0.0, gecis)
	if _aktif:
		var eski := _aktif
		tw.tween_property(eski, "volume_db", -40.0, gecis)
		tw.chain().tween_callback(eski.stop)
	_aktif = yeni


func muzigi_durdur(gecis: float = 0.8) -> void:
	if _aktif == null:
		return
	var eski := _aktif
	_aktif = null
	var tw := create_tween()
	tw.tween_property(eski, "volume_db", -40.0, gecis)
	tw.tween_callback(eski.stop)


func efekt(ad: String, perde_oynama: float = 0.08, ses_db: float = 0.0) -> AudioStreamPlayer:
	var s := _yukle(EFEKT_YOLU % ad)
	if s == null:
		return null
	var p: AudioStreamPlayer = null
	for o in _efektler:
		if not o.playing:
			p = o
			break
	if p == null:
		p = _efektler[0]
	p.stream = s
	p.pitch_scale = 1.0 + randf_range(-perde_oynama, perde_oynama)
	p.volume_db = ses_db
	p.play()
	return p


## Yeni bir efekt dosyası konduysa onu, yoksa eldeki yakın sesi çalar.
func efekt_ya(ad: String, yedek: String, perde_oynama: float = 0.08, ses_db: float = 0.0) -> AudioStreamPlayer:
	return efekt(ad if _yukle(EFEKT_YOLU % ad) != null else yedek, perde_oynama, ses_db)


## Pıtır'ın kelimesiz tepki sesi: ses/pitir/<ad>.ogg, <ad>_2.ogg, <ad>_3.ogg (sırayla kullanılır).
## Kayıt yoksa false döner, çağıran eski efekti çalar. Kelime söylenirken ya da ses yeni çalmışken susar, true döner.
func pitir_sesi(ad: String, ayni_sn: float = PITIR_AYNI_SN) -> bool:
	var kayitlar := []
	for ek in ["", "_2", "_3"]:
		var s := _yukle(PITIR_YOLU % (ad + ek))
		if s:
			kayitlar.append(s)
	if kayitlar.is_empty():
		return false
	var an := Time.get_ticks_msec() / 1000.0
	if Kelimeler.mesgul() or _pitir.playing or an - _pitir_bitis < PITIR_ARA_SN or an - _pitir_son.get(ad, -100.0) < ayni_sn:
		return true
	var no: int = _pitir_no.get(ad, 0)
	_pitir_no[ad] = no + 1
	_pitir.stream = kayitlar[no % kayitlar.size()]
	_pitir.pitch_scale = randf_range(0.97, 1.04)
	_pitir.play()
	_pitir_son[ad] = an
	_pitir_bitis = an + _pitir.stream.get_length()
	return true


func pitir_konusuyor() -> bool:
	return _pitir.playing


func pitir_sus() -> void:
	_pitir.stop()


func muzigi_kis(kis: bool) -> void:
	if kis == _kisik:
		return
	_kisik = kis
	if _kis_tw and _kis_tw.is_valid():
		_kis_tw.kill()
	var bas := AudioServer.get_bus_volume_db(muzik_bus)
	var hedef := KISIK_DB if kis else MUZIK_DB
	_kis_tw = create_tween()
	_kis_tw.tween_method(_bus_seviye, bas, hedef, 0.25 if kis else 0.8)


func _bus_seviye(db: float) -> void:
	AudioServer.set_bus_volume_db(muzik_bus, db)


func _bus(ad: String) -> int:
	var i := AudioServer.get_bus_index(ad)
	if i == -1:
		i = AudioServer.bus_count
		AudioServer.add_bus()
		AudioServer.set_bus_name(i, ad)
		AudioServer.set_bus_send(i, "Master")
	return i


func _oynatici(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p


func _yukle(yol: String) -> AudioStream:
	if not _onbellek.has(yol):
		_onbellek[yol] = load(yol) if ResourceLoader.exists(yol) else null
	return _onbellek[yol]
