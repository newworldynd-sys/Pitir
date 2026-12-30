extends Node
## Oyun ilerlemesi ve kayıt. Autoload adı: OyunDurumu
## Kaydedilenler yalnızca oyun ilerlemesidir: ziyaret sayısı, açılan kozmetikler, üretimler,
## etkinlik sayaçları. Ses, konuşma içeriği, kimlik ya da zaman damgalı davranış geçmişi tutulmaz.
## Uygulama kapalıyken hiçbir şey azalmaz (GDD D02).

signal degisti
signal sifirlandi
signal kozmetik_acildi(ad: String)
signal yildiz_degisti(n: int)
signal sus_alindi(ad: String)

const YOL := "user://kayit.json"
const YEDEK := "user://kayit.yedek.json"      # bir önceki geçerli kayıt
const GECICI := "user://kayit.gecici.json"    # yazılırken; ancak doğrulanınca asıl dosyanın yerine geçer
const BOZUK := "user://kayit.bozuk.json"      # okunamayan kayıt silinmez, kenara alınır
const SURUM := 2
const BASTA_ACIK := ["kasket", "papyon", "gozluk_yuvarlak"]
const KAYIT_GECIKME := 2.0
## Dükkânın parası: bitirilen her etkinlik şu kadar yıldız kazandırır. Yıldız yalnız oynayarak kazanılır.
const YILDIZ_KAZANCI := {
	"bul": 3, "esle": 3, "dusun": 3, "ogret": 3, "duygu": 3, "paylas": 3, "soyle": 3, "yakala": 3, "eksik": 3, "terazi": 3, "balik": 3, "seksek": 2, "yapboz": 2, "labirent": 2, "ses_treni": 3, "sayi_boya": 2, "ayikla": 3, "karistir": 2, "havai": 1, "pasta": 2, "kardan_adam": 2, "uzay": 2, "ucurtma": 2, "meyve_suyu": 2, "dalis": 2, "yikama": 2, "pizza": 2, "disko": 1, "ates_bocegi": 1, "golge": 2, "yaz": 2,
	"dis": 2, "hareket": 2, "ritim": 2, "resim": 1, "ezgi": 1, "rutin": 1, "bakim": 1, "giyin": 1,
}
const BASLANGIC_YILDIZI := 5

var veri := {}
var _kayit_bekliyor := false
var _sayac := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	yukle()
	veri["ziyaret"] = int(veri.get("ziyaret", 0)) + 1
	kaydet()


func _varsayilan() -> Dictionary:
	return {
		"surum": SURUM,
		"ziyaret": 0,
		"kozmetik_acik": BASTA_ACIK.duplicate(),
		"giyilen": {"sapka": "kasket", "gozluk": "", "boyun": ""},
		"balonlar": [],                # odada duran balonlar
		"uretimler": [],
		"saksilar": [],                # [{"asama": 0..4, "renk": 0..5}] x3
		"esyalar": [],                 # odalarda duran ya da taşınan eşyalar (esyalar.gd)
		"sepet": {"yer": "bahce", "icerik": []},   # meyve sepeti (bag.gd)
		"cicekler": [],                # çimene ekilenler: [{"x", "y", "renk"}]
		"kelimeler": [],               # duyulan kelimeler (albümdeki çıkartmalar)
		"etkinlik": {},                # ör. {"ritim": 3}; yalnızca kişiselleştirme için, ebeveyn sıfırlayabilir
	}


func yukle() -> void:
	veri = _varsayilan()
	var okunan = _oku(YOL)
	if okunan == null:
		if FileAccess.file_exists(YOL):
			DirAccess.rename_absolute(YOL, BOZUK)
		# asıl dosya yoksa ya da bozuksa: yazımı bitmiş ama yerine geçememiş kayıt, sonra bir önceki kayıt
		for y in [GECICI, YEDEK]:
			okunan = _oku(y)
			if okunan != null:
				push_warning("Kayıt %s dosyasından geri yüklendi." % y)
				break
	if okunan == null:
		return
	okunan = _goc(okunan)
	for k in okunan:
		veri[k] = okunan[k]


## Geçerli bir kayıt sözlüğü ya da null.
func _oku(yol: String) -> Variant:
	if not FileAccess.file_exists(yol):
		return null
	var j := JSON.new()                # bozuk dosya beklenen bir durum: konsola hata basmaz
	if j.parse(FileAccess.get_file_as_string(yol)) != OK or typeof(j.data) != TYPE_DICTIONARY or not j.data.has("surum"):
		return null
	return j.data


## Eski sürüm kayıtlarını yeni biçime taşır.
func _goc(eski: Dictionary) -> Dictionary:
	# JSON sayıları ondalıklı okur; tam sayı alanlarını düzelt
	eski["surum"] = int(eski.get("surum", 0))
	eski["ziyaret"] = int(eski.get("ziyaret", 0))
	if eski["surum"] < 2:
		# 1 → 2: tek şapka yerine üç yuva; açılmış hiçbir şey kaybolmaz
		if typeof(eski.get("giyilen")) == TYPE_STRING:
			eski["giyilen"] = {"sapka": eski["giyilen"], "gozluk": "", "boyun": ""}
		var acik: Array = eski.get("kozmetik_acik", [])
		for ad in BASTA_ACIK:
			if ad not in acik:
				acik.append(ad)
		eski["kozmetik_acik"] = acik
		eski["surum"] = 2
	return eski


func ziyaret() -> int:
	return int(veri.get("ziyaret", 1))


func giyilen(yuva: String) -> String:
	return str(veri["giyilen"].get(yuva, ""))


func giy(yuva: String, ad: String) -> void:
	veri["giyilen"][yuva] = ad
	kaydet()


func kozmetik_ac(ad: String) -> bool:
	var liste: Array = veri.get("kozmetik_acik", [])
	if ad in liste:
		return false
	liste.append(ad)
	veri["kozmetik_acik"] = liste
	kaydet()
	kozmetik_acildi.emit(ad)
	return true


## Çocuğun yaptığı bir şeyi kalıcı olarak saklar (içecek, saksı, oyuncak...). Hiçbir şey zamanla kaybolmaz.
func uretim_ekle(kayit: Dictionary) -> void:
	var u: Array = veri.get("uretimler", [])
	u.append(kayit)                   # eskiler sessizce silinmez; yalnızca ebeveyn sıfırlar
	veri["uretimler"] = u
	kaydet()


## Duyulan kelime albüme çıkartma olur (ilk duyuluş sırasıyla).
## Ayrıca o günün listesine girer (ebeveyn ekranındaki "Bugün" kartı).
func kelime_duyuldu(anahtar: String) -> void:
	var gun := Time.get_date_string_from_system()
	var b: Dictionary = veri.get("bugun", {})
	if b.get("gun", "") != gun:
		b = {"gun": gun, "kelimeler": []}
	if not b["kelimeler"].has(anahtar):
		b["kelimeler"].append(anahtar)
		veri["bugun"] = b
		kaydet()
	var l: Array = veri.get("kelimeler", [])
	if l.has(anahtar):
		return
	l.append(anahtar)
	veri["kelimeler"] = l
	kaydet()


func etkinlik_say(ad: String) -> void:
	var e: Dictionary = veri.get("etkinlik", {})
	e[ad] = int(e.get(ad, 0)) + 1
	veri["etkinlik"] = e
	kaydet()
	if YILDIZ_KAZANCI.has(ad):
		yildiz_ekle(YILDIZ_KAZANCI[ad])


# --- Akıllı tekrar: çocuğun yanıldığı kelime ve sayılar puan alır, bildikçe puan düşer.
# Oyunlar soru seçerken zor olanları daha sık getirir (zor_sec); ebeveyn kartında da görünür.

const ZOR_TAVAN := 6


func zor_isaretle(anahtar: String) -> void:
	if anahtar == "":
		return
	var z: Dictionary = veri.get("zor", {})
	z[anahtar] = mini(int(z.get(anahtar, 0)) + 2, ZOR_TAVAN)
	veri["zor"] = z
	kaydet()


func zor_bildi(anahtar: String) -> void:
	var z: Dictionary = veri.get("zor", {})
	if not z.has(anahtar):
		return
	z[anahtar] = int(z[anahtar]) - 1
	if int(z[anahtar]) <= 0:
		z.erase(anahtar)
	veri["zor"] = z
	kaydet()


## Zorlanılanlar, en zoru başta.
func zorlar() -> Array:
	var z: Dictionary = veri.get("zor", {})
	var l: Array = z.keys()
	l.sort_custom(func(a, b): return int(z[a]) > int(z[b]))
	return l


## Havuzda zorlanılan bir öğe varsa verilen olasılıkla onu döndürür, yoksa "".
func zor_sec(havuz: Array, olasilik: float = 0.5) -> String:
	var l: Array = zorlar().filter(func(a): return havuz.has(a))
	if l.is_empty() or randf() >= olasilik:
		return ""
	return l[0] if randf() < 0.6 else l.pick_random()


func yildiz() -> int:
	return int(veri.get("yildiz", BASLANGIC_YILDIZI))


func yildiz_ekle(n: int) -> void:
	veri["yildiz"] = yildiz() + n
	kaydet()
	yildiz_degisti.emit(yildiz())


## Yetiyorsa düşer ve true döner.
func yildiz_harca(n: int) -> bool:
	if yildiz() < n:
		return false
	veri["yildiz"] = yildiz() - n
	kaydet()
	yildiz_degisti.emit(yildiz())
	return true


## Dükkândan alınan oda süsü (sus.gd odaya koyar).
func sus_al(ad: String) -> void:
	var l: Array = veri.get("susler", [])
	if ad in l:
		return
	l.append(ad)
	veri["susler"] = l
	kaydet()
	sus_alindi.emit(ad)


## Gecikmeli kayıt: art arda değişiklikler tek yazıma toplanır.
func kaydet() -> void:
	_kayit_bekliyor = true
	_sayac = KAYIT_GECIKME
	degisti.emit()


func kaydet_simdi() -> void:
	_kayit_bekliyor = false
	# Önce geçici dosyaya yaz ve geri oku; sağlamsa eskisini yedeğe alıp yerine koy.
	# Yazarken uygulama kapansa ya da disk dolsa bile elde en az bir geçerli kayıt kalır.
	var f := FileAccess.open(GECICI, FileAccess.WRITE)
	if f == null:
		push_warning("Kayıt yazılamadı: %s" % FileAccess.get_open_error())
		return
	f.store_string(JSON.stringify(veri, "\t"))
	f.close()
	if _oku(GECICI) == null:
		push_warning("Kayıt doğrulanamadı; önceki kayıt korunuyor.")
		return
	if FileAccess.file_exists(YOL):
		DirAccess.rename_absolute(YOL, YEDEK)
	DirAccess.rename_absolute(GECICI, YOL)


func sifirla() -> void:
	veri = _varsayilan()
	veri["ziyaret"] = 1
	kaydet_simdi()
	for y in [YEDEK, BOZUK, GECICI]:       # ebeveyn sıfırladıysa eski kayıt geri gelmesin
		if FileAccess.file_exists(y):
			DirAccess.remove_absolute(y)
	degisti.emit()
	sifirlandi.emit()


func _process(delta: float) -> void:
	if _kayit_bekliyor:
		_sayac -= delta
		if _sayac <= 0.0:
			kaydet_simdi()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST \
			or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if _kayit_bekliyor:
			kaydet_simdi()
