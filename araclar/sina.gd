extends SceneTree
## Kalıcı sınama: oyunların temel akışını başsız koşar, "GECTI" ya da "KALDI" yazar.
## Kullanım: godot --headless --path . --script araclar/sina.gd
## Görüntü, ses kalitesi ve gerçek dokunma sınanmaz. Kayıt dosyası sınamadan önceki haline döndürülür.

var hata := 0
var sahne
var od
var kelimeler


func denetle(kosul: bool, ad: String) -> void:
	if not kosul:
		hata += 1
	print(("  tamam  " if kosul else "  HATA   ") + ad)


func bekle(sn: float) -> void:
	await create_timer(sn).timeout


## Düşün'de doğru kartı seçer; sıralama sorusunda bütün kartları sırayla.
func dusun_cevapla(d) -> void:
	for i in 6:
		d._secildi(d.kartlar.filter(func(k): return k.get_meta("ad") == d.cevap)[0])
		if d.tur != "sirala" or d.kilitli:
			return
		await bekle(0.45)


func sayac(ad: String) -> int:
	return int(od.veri.get("etkinlik", {}).get(ad, 0))


func sayac_yaz(ad: String, n: int) -> void:
	var e: Dictionary = od.veri.get("etkinlik", {})
	e[ad] = n
	od.veri["etkinlik"] = e


func _initialize() -> void:
	od = root.get_node("OyunDurumu")
	kelimeler = root.get_node("Kelimeler")
	sahne = load("res://sahneler/ana.tscn").instantiate()
	root.add_child(sahne)
	# Sınama uzun sürer: saate, mevsime ve geçen süreye bağlı ipuçları (açlık, esneme, gün düzeni balonu)
	# araya girip başka bölümlerin akışını bozmasın. Her biri kendi bölümünde ayrıca sınanır.
	await bekle(1.5)
	sahne.aclik_ipucu = true
	sahne.uyku_ipucu = true
	sahne.rutin.saat_zorla = 15
	var yedek: Dictionary = od.veri.duplicate(true)
	root.get_node("Ayarlar").kelime_dili = "iki"

	print("Kelimeler")
	var sessiz: Array = kelimeler.KELIMELER.keys().filter(func(a): return not kelimeler.sesi_var(a))
	print("  bilgi  sesi bekleyen kelimeler: %s" % str(sessiz))
	denetle(kelimeler.KELIMELER.size() - sessiz.size() >= 127, "en az 127 kelimenin sesi var")
	denetle(kelimeler.harfler().size() >= 26, "harf sesleri var")

	print("Menü")
	denetle(sahne.menu_dugme.visible and not sahne.oyunlar[0].dugme.visible, "menü kapalıyken oyun düğmeleri gizli")
	sahne._menu_degistir()
	denetle(sahne.oyunlar.all(func(o): return o.dugme.visible or (o.has_method("gizli_mi") and o.gizli_mi())), "menü açılınca oyun düğmeleri görünür")
	for o in sahne.oyunlar:
		o.ac()
		await bekle(0.1)
		var acik: bool = o.acik_mi() and not sahne.menu_dugme.visible
		o.kapat()
		await bekle(0.1)
		denetle(acik and not o.acik_mi() and sahne.menu_dugme.visible, "%s açılıp kapanıyor" % o.get_script().resource_path.get_file())
	var prk = sahne.park
	var prk_adlar: Array = prk.adlar()
	denetle(prk_adlar.size() == sahne.oyunlar.size() and sahne.oyunlar.all(func(o): return prk_adlar.any(func(a): return sahne.get(a) == o)), "her oyun parkta bir kez duruyor")
	denetle(prk.kok.visible and sahne.pitir.dinleme_engeli, "oyun kapanınca parka dönülüyor, parkta mikrofon dinlemiyor")
	var prk_yer: Array = prk_adlar.filter(func(a): return not prk.gizli(sahne.get(a))).map(func(a):
		var dgm: Button = sahne.get(a).dugme
		var yari: float = 62.0 * dgm.get_meta("olcek")
		return Rect2(dgm.position + Vector2(62 - yari, 62 - yari), Vector2(yari, yari) * 2.0))
	var prk_cakisma := false
	for i in prk_yer.size():
		for j in i:
			prk_cakisma = prk_cakisma or prk_yer[i].intersects(prk_yer[j])
	denetle(not prk_cakisma and prk_yer.all(func(y): return Rect2(0, 330, 1080, 1590).encloses(y)), "düğmeler ekranda ve çakışmıyor")
	for a in prk_adlar:
		sayac_yaz(prk.SAYAC_ADI.get(a, a), 0 if a == "terazi" else 4)
	denetle(prk.oneri_sec(3) == "terazi" and prk.oneri_sec(20000) == "terazi", "Pıtır en az oynananı öneriyor")
	prk._oneriyi_ac()
	denetle(sahne.get(prk.oneri).acik_mi(), "Pıtır'a dokununca önerilen oyun açılıyor")
	sahne.get(prk.oneri).kapat()
	od.veri["etkinlik"] = yedek.get("etkinlik", {}).duplicate(true)
	sahne._menu_degistir()
	denetle(not prk.kok.visible and not sahne.oyunlar[0].dugme.visible and sahne.dukkan.dugme.visible and not sahne.pitir.dinleme_engeli, "park kapanıyor, Pıtır yeniden dinliyor")

	print("Bul bakalım")
	var b = sahne.bul
	sayac_yaz("bul", 3)
	b.ac()
	for t in b.SET_TURU:
		for i in 60:
			if not b.kilitli:
				break
			await bekle(0.2)
		var yanlis = b.kartlar.filter(func(k): return not k.disabled)
		b._secildi(b.kartlar[0], "olmayan")
		await bekle(3.5)
		b.kilitli = false
		var hedef: String = b.hedef
		var dogru = b.kartlar.filter(func(k): return k.pressed.get_connections()[0]["callable"].get_bound_arguments()[1] == hedef)
		b._dogru(dogru[0])
		await bekle(0.3)
	for i in 60:
		if sayac("bul") > 3:
			break
		await bekle(0.3)
	denetle(sayac("bul") == 4, "beş tur bir set sayılıyor")
	b.kapat()

	print("Eşini bul")
	var e = sahne.esle
	sayac_yaz("esle", 1)
	e.ac()
	await bekle(3.2)
	denetle(e.kartlar.size() == 6 and not e.kilitli, "üç çift, bakıştan sonra açık")
	var a0 = e.kartlar[0]
	var b0 = e.kartlar.filter(func(k): return k.get_meta("ad") != a0.get_meta("ad"))[0]
	e._dokunuldu(a0)
	e._dokunuldu(b0)
	await bekle(5.0)
	denetle(not a0.get_meta("acik") and not b0.get_meta("acik") and not e.kilitli, "tutmayan çift kapanıyor")
	var cift := {}
	for k in e.kartlar:
		cift[k.get_meta("ad")] = cift.get(k.get_meta("ad"), []) + [k]
	for ad in cift:
		e._dokunuldu(cift[ad][0])
		e._dokunuldu(cift[ad][1])
		await bekle(4.5)
	await bekle(2.5)
	denetle(sayac("esle") == 2, "bütün çiftler bulununca oyun sayılıyor")
	e.kapat()

	print("Gölgesini bul")
	var g = sahne.golge
	sayac_yaz("golge", 0)
	g.ac()
	await bekle(1.0)
	var p0 = g.parcalar[0]
	var baska: String = g.golgeler.keys().filter(func(x): return x != p0.get_meta("ad"))[0]
	p0.position = g.golgeler[baska].position
	g._birakildi(p0)
	await bekle(0.6)
	denetle(not p0.get_meta("oturdu") and p0.position.distance_to(p0.get_meta("yuva")) < 2.0, "yanlış gölgede parça yerine dönüyor")
	for p in g.parcalar.duplicate():
		p.position = g.golgeler[p.get_meta("ad")].position + Vector2(15, 10)
		g._birakildi(p)
		await bekle(0.3)
	await bekle(6.0)
	denetle(sayac("golge") == 1, "bütün parçalar oturunca tur sayılıyor")
	g.kapat()

	print("Düşün")
	var d = sahne.dusun
	sayac_yaz("dusun", 4)
	d.ac()
	var tek := true
	var sirala_goruldu := false
	var sirala_saglam := true
	for t in d.SET_TURU:
		await bekle(0.9)
		for i in 30:                  # büyük–küçük sorusunda Pıtır kelimeyi söyleyene kadar kilitli
			if not d.kilitli:
				break
			await bekle(0.1)
		tek = tek and d.kartlar.filter(func(k): return k.get_meta("ad") == d.cevap).size() == 1
		if d.tur == "sirala":
			sirala_goruldu = true
			var yanlis = d.kartlar.filter(func(k): return k.get_meta("ad") != d.cevap)[0]
			d._secildi(yanlis)
			sirala_saglam = sirala_saglam and not yanlis.disabled and d.sira_adim == 0
			await bekle(0.5)
		await dusun_cevapla(d)
		if d.tur == "sirala":
			await bekle(0.5)
			sirala_saglam = sirala_saglam and d.sira_adim == d.basamaklar.size() and d.kartlar.all(func(k): return k.disabled)
		await bekle(3.0)
	await bekle(1.0)
	denetle(tek, "her soruda tam bir doğru kart var")
	denetle(sirala_goruldu and sirala_saglam, "sıralama: yanlış kart solmuyor, bütün kartlar basamağına oturuyor")
	denetle(sayac("dusun") == 5, "beş soru bir set sayılıyor")
	d.kapat()

	print("İyi gel")
	var iy = sahne.duygu
	denetle(iy.DERTLER.all(func(x): return kelimeler.KELIMELER.has(x["duygu"]) and kelimeler.KELIMELER.has(x["care"])), "her derdin ve çarenin kelimesi var")
	print("  bilgi  hazır dertler: %s" % str(iy.hazir_dertler().map(func(x): return x["duygu"])))
	denetle(iy.hazir_dertler().size() >= 3, "en az üç derdin pozu ve çare kartı hazır")
	sayac_yaz("duygu", 1)
	iy.ac()
	var iy_tek := true
	var gorulen := {}
	for t in iy.SET_TURU:
		for i in 60:
			if not iy.kilitli:
				break
			await bekle(0.1)
		gorulen[iy.dert["duygu"]] = true
		iy_tek = iy_tek and iy.kartlar.size() == 3 and iy.kartlar.filter(func(k): return k.get_meta("ad") == iy.dert["resim"]).size() == 1
		if t == 0:
			var iy_yanlis = iy.kartlar.filter(func(k): return k.get_meta("ad") != iy.dert["resim"])[0]
			iy._secildi(iy_yanlis)
			await bekle(0.4)
			denetle(iy_yanlis.disabled and iy.tur_no == 0, "yanlış çare turu geçirmiyor")
		var once: int = iy.tur_no
		iy._secildi(iy.kartlar.filter(func(k): return k.get_meta("ad") == iy.dert["resim"])[0])
		for i in 120:
			if iy.tur_no != once or sayac("duygu") == 2:
				break
			await bekle(0.1)
	await bekle(1.0)
	denetle(iy_tek, "her dertte üç kart, tam bir doğru çare")
	denetle(gorulen.size() >= 2, "art arda aynı dert gelmiyor")
	denetle(sayac("duygu") == 2, "dört dert bir set sayılıyor")
	iy.kapat()
	denetle(not iy.acik_mi() and sahne.menu_dugme.visible, "iyi gel kapanıyor")

	print("Önce–sonra hikâyesi")
	sayac_yaz("dusun", 1)
	d.ac()
	d.tur_no = 3
	d._tur_basla()
	await bekle(1.0)
	denetle(d.tur == "sirala" and d.hikaye and d.kartlar.size() == 3 and d.basamaklar.size() == 3, "tek sayılı sette sıralama bir hikâye, üç resim")
	denetle(d.kartlar.map(func(k): return k.get_meta("ad")) != ["s0", "s1", "s2"], "resimler karışık geliyor")
	await dusun_cevapla(d)
	await bekle(0.5)
	denetle(d.sira_adim == 3 and d.kilitli, "üç resim sırayla yerine oturuyor")
	d.kapat()
	sayac_yaz("dusun", 0)

	print("Pıtır'a öğret")
	var og = sahne.ogret
	denetle(kelimeler.KELIMELER.has("evet") and kelimeler.KELIMELER.has("hayir"), "evet ve hayır kelimeleri var")
	sayac_yaz("ogret", 0)
	og.zorla_yanlis = 1
	og.ac()
	for i in 80:
		if not og.kilitli:
			break
		await bekle(0.1)
	denetle(not og.hakli_mi() and og.adim == 0, "Pıtır yanılıyor (söylediği resimdekinden farklı)")
	og.karar(true)
	await bekle(0.4)
	denetle(og.adim == 0 and og.tur_no == 0 and not og.kilitli, "yanılmışken evet turu geçirmiyor")
	og.karar(false)
	for i in 80:
		if og.adim == 1 and not og.kilitli:
			break
		await bekle(0.1)
	denetle(og.adim == 1 and og.kartlar.size() == 2 and og.kartlar.filter(func(k): return k.get_meta("ad") == og.hedef).size() == 1, "hayır deyince iki kartla doğrusunu gösterme adımı")
	og._secildi(og.kartlar.filter(func(k): return k.get_meta("ad") != og.hedef)[0])
	await bekle(0.4)
	denetle(og.tur_no == 0, "yanlış kart turu geçirmiyor")
	og._secildi(og.kartlar.filter(func(k): return k.get_meta("ad") == og.hedef)[0])
	og.zorla_yanlis = 0                # sonraki sorular kurulmadan: Pıtır haklı olsun
	for i in 100:
		if og.tur_no == 1:
			break
		await bekle(0.1)
	denetle(og.tur_no == 1, "doğrusu gösterilince tur bitiyor")
	og.zorla_yanlis = 0
	var og_hakli := true
	for t in og.SET_TURU - 1:
		for i in 80:
			if not og.kilitli:
				break
			await bekle(0.1)
		og_hakli = og_hakli and og.hakli_mi()
		if t == 0:
			og.karar(false)
			await bekle(0.4)
			og_hakli = og_hakli and og.adim == 0 and og.tur_no == 1
		var og_once: int = og.tur_no
		og.karar(true)
		for i in 100:
			if og.tur_no != og_once:
				break
			await bekle(0.1)
	await bekle(0.5)
	denetle(og_hakli, "Pıtır haklıyken hayır geçirmiyor, evet geçiriyor")
	denetle(sayac("ogret") == 1, "beş soru bir set sayılıyor")
	og.zorla_yanlis = -1
	og.kapat()

	print("Paylaş")
	var pa = sahne.paylas
	sayac_yaz("paylas", 0)
	pa.ac()
	for i in 60:
		if not pa.kilitli:
			break
		await bekle(0.1)
	var pa_toplam: int = pa.yigin.size()
	denetle(pa.tabaklar.size() == 2 and pa_toplam == 2 * pa.pay, "iki arkadaş, meyve sayısı eşit bölünür")
	for i in pa_toplam:
		pa.ver(0)
	denetle(pa.sayilar[0].text == str(pa_toplam), "tabağın rakamı meyve sayısını gösteriyor")
	await bekle(2.8)
	denetle(pa.tur_no == 0 and pa.paylar[0].size() == pa.pay and pa.yigin.size() == pa.pay and not pa.kilitli, "eşit değilse fazlalar yığına dönüyor, tur bitmiyor")
	for t in pa.SET_TURU:
		for i in 60:
			if not pa.kilitli:
				break
			await bekle(0.1)
		var pa_once: int = pa.tur_no
		for i in pa.tabaklar.size():
			while pa.paylar[i].size() < pa.pay:
				pa.ver(i)
		for i in 100:
			if pa.tur_no != pa_once or sayac("paylas") == 1:
				break
			await bekle(0.1)
	await bekle(0.5)
	denetle(sayac("paylas") == 1, "dört eşit paylaştırma bir set sayılıyor")
	pa.kapat()

	print("Müzik")
	var m = sahne.muzik
	m.ac()
	m._ezgi_baslat()
	await bekle(2.4)
	denetle(m.ezgi.size() == 2 and not m.caliyor, "Pıtır iki notalık ezgi çaldı")
	for n in m.ezgi.duplicate():
		m.son_cubuk = -1
		m._dokun(n)
	await bekle(0.8)
	denetle(m.ezgi_boyu == 3, "doğru tekrar ezgiyi uzatıyor")
	m.kapat()

	print("Resim yap")
	var r = sahne.resim
	r.ac()
	r._cizgi_basla(Vector2(100, 100))
	r._sec("yildiz", false)
	r._damga(Vector2(300, 300))
	denetle(r.cizim.get_child_count() == 2, "çizgi ve damga tuvalde")
	r._sayfa_cevir()
	await bekle(0.2)
	denetle(r.sayfa_resmi.texture != null and r.cizim.get_child_count() == 0, "boyama sayfası açılıyor, tuval temizleniyor")
	r.kapat()

	print("Yaz")
	var y = sahne.yaz
	sayac_yaz("yaz", 2)
	denetle(y.siradaki() == "3", "sıra rakamla başlıyor")
	sayac_yaz("yaz", 5)
	denetle(y.siradaki() == "a", "rakamlardan sonra alfabe")

	print("Günün sürprizi ve ağaç")
	var gun = sahne.gun_dugumu
	od.veri["surpriz_gun"] = ""
	if gun.kutu == null:
		gun._kutu_koy()
	gun.ac()
	await bekle(7.0)
	denetle(gun.kutu == null and gun.surpriz_acildi_mi(), "kutu açıldı, bugün yeniden çıkmaz")
	var agac = sahne.odalar[5].agac
	od.veri["agac"] = {"asama": 3, "gun": "2000-01-01", "elma": 0}
	agac.gunu_isle("2000-01-02")
	denetle(agac.asama == 4, "yeni günde ağaç bir aşama büyüyor")
	agac.gunu_isle("2000-01-02")
	denetle(agac.asama == 4, "aynı gün ikinci kez büyümüyor")
	agac.gunu_isle("2000-01-03")
	denetle(agac.asama == 5 and agac.elma == 5, "beşinci aşamada beş elma var")
	for i in 5:
		agac.dokun()
	denetle(agac.elma == 0, "beş dokunuşta elmalar bitiyor")

	print("Şövale ve canlanan resim")
	var sv = sahne.sovale
	var cizim_yolu := "user://cizim.png"
	var eski_cizim := FileAccess.get_file_as_bytes(cizim_yolu) if FileAccess.file_exists(cizim_yolu) else PackedByteArray()
	var im := Image.create(120, 140, false, Image.FORMAT_RGBA8)
	im.fill_rect(Rect2i(30, 40, 60, 60), Color.RED)
	im.save_png(cizim_yolu)
	sv.yukle()
	denetle(sv.resim_var(), "saklanan resim şövalede")
	sayac_yaz("cizim_canlandi", 0)
	sv.dokun()
	await bekle(0.5)
	denetle(sv.geziyor and sv.canli != null, "dokununca resim canlanıyor")
	await bekle(6.0)
	denetle(not sv.geziyor and sv.canli == null and sayac("cizim_canlandi") == 1, "gezip yerine dönüyor")
	if eski_cizim.is_empty():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(cizim_yolu))
	else:
		var f := FileAccess.open(cizim_yolu, FileAccess.WRITE)
		f.store_buffer(eski_cizim)
		f.close()
	sv.yukle()

	print("Kalıcı dünya")
	var civ = sahne.bahce.get_node("Civciv")
	od.veri["civciv"] = {"asama": 1, "gun": "2000-01-01", "yavru": 0, "yumurta": false}
	civ.gunu_isle("2000-01-02")
	civ.gunu_isle("2000-01-02")
	denetle(civ.asama == 2, "yumurta günde bir aşama ilerliyor")
	civ.gunu_isle("2000-01-03")
	civ.gunu_isle("2000-01-04")
	denetle(civ.asama == 4 and not civ.yumurta, "dördüncü günde tavuk")
	civ.gunu_isle("2000-01-05")
	denetle(civ.yumurta, "tavuk ertesi gün yumurtluyor")
	civ.yumurtaya_dokun()
	await bekle(1.5)
	denetle(civ.yavru == 1 and not civ.yumurta, "yumurtadan civciv çıkıyor")
	civ.buyudu = false
	var plaj = sahne.odalar[6]
	od.veri["izler"] = []
	plaj.izleri_yukle()
	denetle(plaj.kumda_mi(Vector2(150, 1100)) and not plaj.kumda_mi(Vector2(540, 1500)) and not plaj.kumda_mi(Vector2(500, 800)),
		"iz yalnız kuma basılıyor (halı ve deniz hariç)")
	for i in plaj.IZ_SAYISI + 3:
		plaj.iz_birak(Vector2(100 + i * 5, 1100))
	denetle(od.veri["izler"].size() == plaj.IZ_SAYISI and plaj.iz_kok.get_child_count() == plaj.IZ_SAYISI, "izler kaydediliyor, en eskisi siliniyor")
	denetle(sahne.get_children().filter(func(c): return c.has_method("mevsim"))[0].mevsim(1) == "kis", "ocak ayı kış")

	print("Üfle ve eğ")
	var kh = sahne.bahce.get_node("Karahindiba")
	sahne.oda_degistir(3)
	await bekle(3.0)
	kh.dokun()
	await bekle(0.5)
	denetle(kh.onde and sahne.pitir.ufleme, "karahindiba öne geliyor, taklit duruyor")
	sahne.pitir.set_process(false)          # başsız kipte mikrofon yok: seviye elle verilir
	sahne.pitir.yanki_esik = 0.0            # oyunun kendi sesi yüksekken
	sahne.pitir.mik_db = -6.0
	await bekle(0.4)
	denetle(kh.dolu, "oyunun kendi sesinin yankısı üfleme sayılmıyor")
	sahne.pitir.yanki_esik = -80.0
	sahne.pitir.mik_db = -40.0
	await bekle(0.4)
	denetle(kh.dolu, "alçak ses üfleme sayılmıyor")
	sahne.pitir.mik_db = -6.0
	await bekle(0.4)
	sahne.pitir.set_process(true)
	denetle(not kh.dolu and sahne.bahce.gul_hiz > 5.0, "üfleyince tohumlar uçuyor, rüzgâr gülü dönüyor")
	await bekle(2.2)
	denetle(not kh.onde and not sahne.pitir.ufleme, "sonra yerine dönüyor, taklit açılıyor")
	var eg = sahne.egim
	sayac_yaz("salla", 0)
	eg.oku(Vector3(20.0, -20.0, 5.0), 0.016)
	eg.oku(Vector3(20.0, -20.0, 5.0), 0.016)
	denetle(sayac("salla") == 1 and sahne.bahce.gul_hiz > 15.0, "sallama bir kez sayılıyor, bahçede rüzgâr gülü dönüyor")
	sahne.oda_degistir(6)
	await bekle(4.5)
	var top_x: float = plaj.top.position.x
	for i in 30:
		eg.oku(Vector3(5.0, -8.4, 0.0), 0.016)
		await bekle(0.016)
	denetle(plaj.top.position.x > top_x + 20.0, "telefon sağa eğilince top sağa yuvarlanıyor")

	print("Arkadaş")
	var olay := []
	kelimeler.arkadas_konusuyor.connect(func(acik): olay.append([acik, kelimeler.oynatici.pitch_scale]))
	await bekle(0.2)
	denetle(sahne.arkadas.govde.visible, "iki dilde papağan görünür")
	kelimeler.hemen("elma")
	denetle(is_equal_approx(kelimeler.oynatici.pitch_scale, 1.0), "ilk dili Pıtır söylüyor")
	await bekle(4.0)
	denetle(olay.size() == 2 and olay[0][0] and olay[0][1] > 1.1 and not olay[1][0], "ikinci dili papağan ince sesle söylüyor")
	denetle(kelimeler.arkadas_tekrar() and kelimeler.oynatici.pitch_scale > 1.1, "papağana dokununca son kelimeyi yineliyor")
	await bekle(1.5)
	root.get_node("Ayarlar").kelime_dili = "en"
	await bekle(0.2)
	denetle(not sahne.arkadas.govde.visible, "tek dilde papağan yok")
	root.get_node("Ayarlar").kelime_dili = "iki"

	print("Gökyüzü")
	var gok = sahne.gok
	var G = load("res://scriptler/gok.gd")
	denetle(G.durum_bul(22, "2026-01-01") == "gece" and G.durum_bul(3, "2026-01-01") == "gece", "akşam sekizden sabah altıya gece")
	var yagmurlu := 0
	for gn in 60:
		yagmurlu += int(G.yagmurlu_mu("2026-03-%02d" % gn))
	denetle(yagmurlu > 3 and yagmurlu < 30, "yağmurlu günler takvimden çıkıyor, her gün değil (60 günde %d)" % yagmurlu)
	gok.durum_zorla("gece")
	denetle(gok.katmanlar[0]["gece"].visible and gok.katmanlar[0]["gece"].modulate.a > 0.99 and not gok.katmanlar[0]["yagmur"].visible,
		"gece yatak odası penceresinde ay katmanı görünür")
	denetle(gok.katmanlar[5].is_empty() and gok.katmanlar[3].has("gece") and gok.katmanlar[6].has("gece"), "bahçe ve plajın göğü var, ormanınki yok")
	denetle(gok.dokun(0) == "ay" and gok.dokun(0) == "yildiz" and gok.dokun(0) == "gece", "gece pencereye dokununca ay, yıldız, gece")
	denetle(gok.dokun(3) == "ay", "bahçede aya dokununca ay")
	gok.durum_zorla("yagmur")
	denetle(gok.katmanlar[1]["yagmur"].visible and not gok.katmanlar[1]["gece"].visible and gok.dokun(1) == "yagmur", "yağmurda pencere gri, kelime yağmur")
	gok.durum_zorla("gunduz")
	denetle(not gok.katmanlar[0]["gece"].visible and gok.dokun(0) == "gunes" and gok.dokun(0) == "bulut", "gündüz boyalı gök, kelime güneş ve bulut")
	denetle(gok.gokte_mi(0, Vector2(700, 520)) and not gok.gokte_mi(0, Vector2(200, 1500)) and gok.gokte_mi(3, Vector2(880, 320))
		and not gok.gokte_mi(3, Vector2(300, 300)) and not gok.gokte_mi(5, Vector2(600, 100)), "dokunma alanı pencere camı ve güneş")
	gok.durum_zorla("")

	print("Zıt anlamlar")
	var KR = load("res://scriptler/kelime_resmi.gd")
	denetle(KR.ZIT.all(func(c): return c.all(func(a): return KR.var_mi(a) and kelimeler.KELIMELER.has(a))), "her zıt çiftin resmi ve kelimesi var")
	var zitlar: Array = d.hazir_zitlar()
	print("  bilgi  sesi hazır zıt çiftler: %s" % str(zitlar))
	if not zitlar.is_empty():
		sayac_yaz("dusun", 5)
		d.ac()
		for t in d.SET_TURU - 1:
			await bekle(0.9)
			await dusun_cevapla(d)
			await bekle(3.0)
		await bekle(0.9)
		for i in 30:
			if not d.kilitli:
				break
			await bekle(0.1)
		denetle(d.tur == "zit" and d.kartlar.size() == 2 and zitlar.any(func(c): return c.has(d.cevap)), "tek sayılı sette son soru zıt çift, iki kart")
		d._secildi(d.kartlar.filter(func(k): return k.get_meta("ad") != d.cevap)[0])
		await bekle(0.5)
		denetle(sayac("dusun") == 5, "yanlış kart seti bitirmiyor")
		d._secildi(d.kartlar.filter(func(k): return k.get_meta("ad") == d.cevap)[0])
		await bekle(4.0)
		denetle(sayac("dusun") == 6, "doğru kartla set bitiyor")
		d.kapat()
	var orman = sahne.odalar[5]
	denetle(orman.salyangoz != null, "ormanda salyangoz var")
	if orman.salyangoz != null:
		sahne.oda_degistir(5)
		await bekle(3.5)
		var sx: float = orman.salyangoz.position.x
		await bekle(1.5)
		var ilerledi: float = orman.salyangoz.position.x - sx
		denetle(ilerledi > 2.0 and ilerledi < 30.0, "salyangoz yavaş yürüyor (1,5 sn'de %.0f piksel)" % ilerledi)
		orman.salyangoza_dokun()
		sx = orman.salyangoz.position.x
		await bekle(1.0)
		denetle(is_equal_approx(orman.salyangoz.position.x, sx), "dokununca kabuğuna çekilip duruyor")

	print("Sayma")
	var can = root.get_tree().get_first_node_in_group("canlilik")
	denetle(kelimeler.SAYILAR.size() == 10, "sayılar ona kadar")
	var r0: int = can.rakam_sayisi
	kelimeler.say(3)
	kelimeler.say(11)
	denetle(can.rakam_sayisi == r0 + 1, "sayılan sayının rakamı ekranda beliriyor, on biri sayılmıyor")
	var yer_tamam := true
	for n in range(1, 11):
		var yl: Array = d.kac_yerleri(n)
		yer_tamam = yer_tamam and yl.size() == n and yl.all(func(y): return absf(y.x) <= 430.0 and absf(y.y) <= 220.0)
	denetle(yer_tamam, "kaç tane sorusunda bir ile on arası nesne alana sığıyor")
	sayac_yaz("dusun", 0)
	denetle(d.kac_ust_siniri() == 5, "ilk setlerde kaç tane sorusu beşe kadar")
	sayac_yaz("dusun", 3)
	var on_hazir: bool = ["alti", "yedi", "sekiz", "dokuz", "on"].all(func(x): return kelimeler.sesi_var(x))
	denetle(d.kac_ust_siniri() == (10 if on_hazir else 5), "üç setten sonra sesler hazırsa ona kadar (şu an %d)" % d.kac_ust_siniri())
	var civ2 = sahne.bahce.get_node("Civciv")
	od.veri["civciv"] = {"asama": 4, "gun": "2000-01-01", "yavru": 3, "yumurta": false}
	civ2.gunu_isle("2000-01-01")
	r0 = can.rakam_sayisi
	civ2.dokun()
	await bekle(3.0)
	denetle(can.rakam_sayisi == r0 + 3 and not civ2.sayiyor, "tavuğa dokununca üç civciv sayılıyor")

	print("Havaya göre giyinme")
	var gy = sahne.giyin
	gok.mevsim_zorla = "kis"
	od.veri["giyilen"] = {"sapka": "kasket", "gozluk": "", "boyun": ""}
	sayac_yaz("giyin", 0)
	denetle(gy.gerekenler(0).is_empty() and gy.gerekenler(5).is_empty() and gy.eksikler(3).size() == 2, "kışın yalnız bahçe bere ve atkı ister")
	sahne.oda_degistir(3)
	await bekle(6.0)
	denetle(gy.balon.visible and gy.onerilen.size() == 3 and gy.onerilen[1] == "kis_beresi", "karlı bahçede balonda bere beliriyor")
	gy.giy()
	denetle(od.giyilen("sapka") == "kis_beresi" and gy.balon.visible and gy.onerilen[1] == "atki" and "kis_beresi" in od.veri["kozmetik_acik"],
		"bere giyiliyor ve gardroba giriyor, balon atkıyı gösteriyor")
	gy.giy()
	denetle(od.giyilen("boyun") == "atki" and not gy.balon.visible and sayac("giyin") == 1, "atkıyla giyinme tamamlanıyor, balon kapanıyor")
	gok.mevsim_zorla = "yaz"
	gok.durum_zorla("yagmur")
	denetle(gy.eksikler(5).size() == 1 and gy.eksikler(5)[0][1] == "yagmur_sapkasi" and gy.gerekenler(1).is_empty(), "yağmurda açık hava yağmur şapkası ister")
	gok.durum_zorla("gunduz")
	denetle(gy.gerekenler(3).is_empty(), "güneşli günde öneri yok")
	gok.mevsim_zorla = ""
	gok.durum_zorla("")

	print("Hayvan bakımı")
	var bk = sahne.bahce.get_node("Bakim")
	var bugun: String = Time.get_date_string_from_system()
	od.veri["civciv"] = {"asama": 2, "gun": bugun, "yavru": 0, "yumurta": false}
	civ2.gunu_isle(bugun)
	od.veri["bakim"] = {}
	bk.gunu_isle()
	denetle(not bk.kaplar["yem"].visible, "civciv çıkmadan kaplar görünmüyor")
	od.veri["civciv"] = {"asama": 4, "gun": bugun, "yavru": 2, "yumurta": false}
	civ2.gunu_isle(bugun)
	bk.gunu_isle()
	if bk.hazir_mi():
		denetle(bk.kaplar["yem"].visible and not bk.dolu["yem"] and not bk.tuy.visible, "tavukla birlikte boş kaplar geliyor, tüy yok")
		sayac_yaz("bakim", 0)
		var tavuk_yeri: Vector2 = civ2.govde.position
		bk.kaba_dokun("yem")
		await bekle(1.2)
		denetle(bk.dolu["yem"] and civ2.govde.position.distance_to(tavuk_yeri) > 100.0, "yem kabı doluyor, tavuk kaba koşuyor")
		await bekle(2.6)
		denetle(civ2.govde.position.distance_to(tavuk_yeri) < 2.0 and not bk.mesgul, "yedikten sonra yerine dönüyor")
		bk.kaba_dokun("yem")
		bk.kaba_dokun("su")
		await bekle(4.0)
		denetle(bk.dolu["su"] and sayac("bakim") == 2, "dolu kap yeniden sayılmıyor, su da doluyor")
		bk.gunu_isle("2999-01-01")
		denetle(not bk.dolu["yem"] and not bk.dolu["su"] and bk.tuy_bekliyor and bk.tuy.visible, "ertesi gün kaplar boş, tüy bekliyor")
		bk.tuyu_al()
		bk.tuyu_al()
		await bekle(1.0)
		denetle(bk.tuy_sayisi == 1 and not bk.tuy.visible and bk.cit_tuyleri.size() == 1, "tüy bir kez alınıyor ve çite takılıyor")
		bk.gunu_isle("2999-01-02")
		denetle(not bk.tuy_bekliyor, "bakılmayan günün ertesinde tüy yok, başka bir şey de kaybolmuyor")
	else:
		print("  bilgi  bakım görselleri yok, akış sınanmadı")

	print("Gün düzeni")
	var rt = sahne.rutin
	var RT = load("res://scriptler/rutin.gd")
	denetle(RT.saatin_isi(7) == "dis" and RT.saatin_isi(12) == "yemek" and RT.saatin_isi(18) == "banyo" and RT.saatin_isi(22) == "uyku"
		and RT.saatin_isi(3) == "uyku" and RT.saatin_isi(15) == "" and RT.saatin_isi(16) == "", "saatin işi: sabah diş, öğle yemek, akşam banyo, gece uyku")
	gok.mevsim_zorla = "yaz"
	gok.durum_zorla("gunduz")
	rt.gun_zorla = "sinama-1"
	rt.saat_zorla = 12
	rt.soruldu = {}
	od.veri["rutin"] = {}
	sayac_yaz("rutin", 0)
	sahne.oda_degistir(0)
	rt.bekleme = 1.0
	await bekle(7.0)
	denetle(rt.balon.visible and rt.is_adi == "yemek", "öğle vakti boştayken yemek balonu çıkıyor")
	rt.dokun()
	await bekle(4.5)
	denetle(sahne.oda == 1 and not rt.balon.visible, "balona dokununca Pıtır mutfağa gidiyor")
	sahne.pitir.beslendi.emit("elma")
	denetle(rt.yapildi_mi("yemek") and sayac("rutin") == 1 and rt.istek() == "", "yiyince iş bitiyor, bir daha istenmiyor")
	sahne.pitir.beslendi.emit("elma")
	denetle(sayac("rutin") == 1, "aynı iş günde bir kez sayılıyor")
	rt.saat_zorla = 7
	denetle(rt.istek() == "dis", "sabah diş isteniyor")
	sayac_yaz("dis", sayac("dis") + 1)
	await bekle(0.3)
	denetle(rt.yapildi_mi("dis") and sayac("rutin") == 2, "diş fırçalanınca sabah işi bitiyor")
	rt.saat_zorla = 18
	sahne.pitir.beslendi.emit("elma")
	denetle(not rt.yapildi_mi("banyo") and sayac("rutin") == 2, "saati olmayan iş sayılmıyor")
	rt.gun_zorla = "sinama-2"
	rt.saat_zorla = 12
	denetle(rt.istek() == "yemek", "ertesi gün yeniden isteniyor")
	rt.saat_zorla = 15
	denetle(rt.istek() == "", "ara saatlerde istek yok")
	rt.saat_zorla = -1
	rt.gun_zorla = ""
	gok.mevsim_zorla = ""
	gok.durum_zorla("")

	print("Kendi sesini taklit etmeme")
	var pt = sahne.pitir
	var eski_fark: float = pt.yanki_farki
	pt.cikis_db = -80.0
	pt.yanki_farki = 6.0
	denetle(pt.yanki_esigi(-30.0, -80.0, 0.1, true) < -79.0, "oyun sessizken ek eşik yok")
	var ye := 0.0
	var tetik := false
	for i in 60:                       # müzik -20 dB çalıyor, mikrofona -30 dB dönüyor
		ye = pt.yanki_esigi(-30.0, -20.0, 0.1, true)
		tetik = tetik or -30.0 > ye
	denetle(not tetik, "oyunun kendi sesi eşiği hiç aşmıyor")
	denetle(ye < -18.0 and ye > -30.0, "eşik yankının biraz üstüne oturuyor (%.1f dB)" % ye)
	denetle(-15.0 > pt.yanki_esigi(-15.0, -20.0, 0.1, true), "müzik çalarken çocuğun sesi eşiği aşıyor")
	for i in 20:
		ye = pt.yanki_esigi(-60.0, -80.0, 0.1, true)
	denetle(ye < -79.0, "müzik susunca ek eşik kalkıyor")
	pt.yanki_farki = eski_fark
	pt.cikis_db = -80.0

	print("Yakala")
	var yk = sahne.yakala
	sayac_yaz("yakala", 0)
	sahne.egim.egim = 0.0             # önceki eğme sınamasından kalan eğim sepeti sürüklemesin
	yk.ac()
	for i in 80:
		if not yk.kilitli:
			break
		await bekle(0.1)
	denetle(yk.havuz.has(yk.hedef) and yk.havuz.size() == 3, "aranan şey düşenlerin arasında")
	yk.set_process(false)              # düşüşü elle yönet
	var yanlis_ad: String = yk.havuz.filter(func(a): return a != yk.hedef)[0]
	yk._yakalandi(yk.dusur(yanlis_ad, 540.0))
	denetle(yk.sayi == 0, "aranmayan şey sayılmıyor")
	for i in yk.GEREKEN:
		yk._yakalandi(yk.dusur(yk.hedef, 540.0))
	denetle(yk.sayi == yk.GEREKEN and yk.sayac.text == "5" and yk.kilitli, "beş doğru yakalayınca tur bitiyor")
	yk.set_process(true)
	yk.hedef_x = 300.0
	await bekle(0.6)
	denetle(absf(yk.sepet.position.x - 300.0) < 20.0, "sepet parmağın gösterdiği yere gidiyor")
	for i in 60:
		if yk.tur_no == 1 and not yk.kilitli:
			break
		await bekle(0.1)
	denetle(yk.tur_no == 1 and yk.sayi == 0, "sonraki tur sıfırdan başlıyor")
	var d0 = yk.dusur(yk.hedef, 700.0)
	yk.hedef_x = 700.0
	yk.sepet_x = 700.0
	for i in 60:
		if yk.sayi == 1:
			break
		await bekle(0.1)
	denetle(yk.sayi == 1, "düşen meyve sepete değince yakalanıyor")
	yk.kapat()
	denetle(yk.dusenler.is_empty() and not yk.acik_mi(), "kapanınca düşenler temizleniyor")

	print("Hangisi eksik")
	var ek = sahne.eksik
	sayac_yaz("eksik", 4)
	ek.ac()
	for t in ek.set_turu:
		for i in 120:
			if not ek.kilitli:
				break
			await bekle(0.1)
		if t == 0:
			denetle(ek.nesneler.size() == 5 and ek.nesneler.has(ek.eksik) and ek.kartlar.size() == 3, "beş nesne, biri eksik, üç seçenek")
			denetle(ek.kartlar.filter(func(k): return k.get_meta("ad") == ek.eksik).size() == 1 and ek.kartlar.all(func(k): return k.get_meta("ad") == ek.eksik or not ek.nesneler.has(k.get_meta("ad"))), "çeldiriciler rafta olmayanlardan")
			var ek_y = ek.kartlar.filter(func(k): return k.get_meta("ad") != ek.eksik)[0]
			ek._secildi(ek_y)
			await bekle(0.4)
			denetle(ek_y.disabled and ek.tur_no == 0, "yanlış kart turu geçirmiyor")
		var ek_once: int = ek.tur_no
		ek._secildi(ek.kartlar.filter(func(k): return k.get_meta("ad") == ek.eksik)[0])
		for i in 80:
			if ek.tur_no != ek_once or sayac("eksik") == 5:
				break
			await bekle(0.1)
	await bekle(0.5)
	denetle(sayac("eksik") == 5, "beş soru bir set sayılıyor")
	ek.kapat()

	print("Terazi")
	var tz = sahne.terazi
	sayac_yaz("terazi", 1)
	tz.ac()
	for t in tz.set_turu:
		for i in 60:
			if not tz.kilitli:
				break
			await bekle(0.1)
		if t == 0:
			denetle(tz.sayilar[0] - tz.sayilar[1] == tz.cevap and tz.cevap >= 1 and tz.kol.rotation < -0.02, "sol kefe ağır, terazi sola eğik")
			denetle(tz.kartlar.size() == 3 and tz.kartlar.filter(func(k): return int(k.get_meta("ad")) == tz.cevap).size() == 1, "üç rakam, biri doğru")
			var tz_y = tz.kartlar.filter(func(k): return int(k.get_meta("ad")) != tz.cevap)[0]
			var tz_sag: int = tz.sayilar[1]
			tz._secildi(tz_y)
			for i in 60:
				if not tz.kilitli:
					break
				await bekle(0.1)
			denetle(tz.sayilar[1] == tz_sag and tz_y.disabled and tz.tur_no == 0, "yanlış rakamda eklenenler geri alınıyor")
		var tz_once: int = tz.tur_no
		tz._secildi(tz.kartlar.filter(func(k): return int(k.get_meta("ad")) == tz.cevap)[0])
		for i in 30:
			if tz.sayilar[0] == tz.sayilar[1]:
				break
			await bekle(0.1)
		if t == 0:
			await bekle(1.0)
			denetle(tz.sayilar[0] == tz.sayilar[1] and absf(tz.kol.rotation) < 0.02, "doğru rakamda kefeler eşit, terazi düz")
		for i in 80:
			if tz.tur_no != tz_once or sayac("terazi") == 2:
				break
			await bekle(0.1)
	await bekle(0.5)
	denetle(sayac("terazi") == 2, "beş soru bir set sayılıyor")
	tz.kapat()

	print("Seksek")
	var sek = sahne.seksek
	sayac_yaz("seksek", 0)
	sek.ac()
	for t in sek.set_turu:
		for i in 60:
			if not sek.kilitli:
				break
			await bekle(0.1)
		if t == 0:
			denetle(sek.taslar.size() == 5 and sek.dizi == [1, 2, 3, 4, 5], "beş taş, birden beşe")
			sek._secildi(sek.tas(3))
			denetle(sek.siradaki == 0 and not sek.tas(3).disabled, "sırası gelmeyen taş sayılmıyor")
		var sek_once: int = sek.tur_no
		for n in sek.dizi.duplicate():
			sek._secildi(sek.tas(n))
		if t == 0:
			denetle(sek.kilitli and sek.taslar.all(func(k): return k.disabled), "sırayla basınca tur bitiyor")
		for i in 80:
			if sek.tur_no != sek_once or sayac("seksek") == 1:
				break
			await bekle(0.1)
	await bekle(0.5)
	denetle(sayac("seksek") == 1, "üç tur bir set sayılıyor")
	for i in 60:
		if not sek.kilitli and sek.tur_no == 0:
			break
		await bekle(0.1)
	sek.tur_no = sek.set_turu - 1
	sek._tur_basla()
	for i in 60:
		if not sek.kilitli:
			break
		await bekle(0.1)
	denetle(sek.geri and sek.dizi == [5, 4, 3, 2, 1], "ilk setten sonra son tur geriye sayılıyor")
	sek.kapat()

	print("Balık tut")
	var blk = sahne.balik
	sayac_yaz("balik", 0)
	blk.ac()
	for t in blk.set_turu:
		for i in 80:
			if not blk.kilitli:
				break
			await bekle(0.1)
		if t == 0:
			denetle(blk.baliklar.size() == 3 and blk.balik(blk.hedef) != null and blk.hedef <= 5, "üç balık, biri aranan rakamı taşıyor")
			denetle(blk.balon.get_child_count() == blk.hedef, "balonda sayı kadar yıldız")
			var blk_y = blk.baliklar.filter(func(b): return int(b["dugum"].get_meta("ad")) != blk.hedef)[0]["dugum"]
			var blk_x: float = blk.balik(blk.hedef).position.x
			await bekle(0.3)
			denetle(not is_equal_approx(blk.balik(blk.hedef).position.x, blk_x), "balıklar yüzüyor")
			blk._secildi(blk_y)
			denetle(blk_y.disabled and blk.tur_no == 0 and not blk.kilitli, "yanlış balık kaçıyor, tur sürüyor")
		var blk_once: int = blk.tur_no
		blk._secildi(blk.balik(blk.hedef))
		for i in 80:
			if blk.tur_no != blk_once or sayac("balik") == 1:
				break
			await bekle(0.1)
	await bekle(0.5)
	denetle(sayac("balik") == 1, "beş balık bir set sayılıyor")
	blk.kapat()
	denetle(blk.baliklar.is_empty(), "kapanınca balıklar temizleniyor")

	print("Yapboz")
	var ypz = sahne.yapboz
	sayac_yaz("yapboz", 0)
	ypz.ac()
	for t in ypz.set_turu:
		for i in 80:
			if not ypz.kilitli:
				break
			await bekle(0.1)
		if t == 0:
			denetle(ypz.parcalar.size() == 4 and ypz.parcalar.all(func(p): return p.position.y > 1100.0), "dört parça tepside")
			var ypz_p = ypz.parcalar[0]
			ypz_p.position = ypz.yuva_yeri(3) + Vector2(10, 10)
			ypz.birak(ypz_p)
			await bekle(0.5)
			denetle(not ypz_p.get_meta("oturdu") and ypz_p.position.distance_to(ypz_p.get_meta("ev")) < 2.0, "yanlış yuvaya bırakılan parça tepsiye dönüyor")
			ypz_p.position = ypz.yuva_yeri(0) + Vector2(40, -30)
			ypz.birak(ypz_p)
			await bekle(0.3)
			denetle(ypz_p.get_meta("oturdu") and ypz_p.position.distance_to(ypz.yuva_yeri(0)) < 2.0 and ypz.oturan == 1, "yuvasına yaklaşan parça oturuyor")
		var ypz_once: int = ypz.tur_no
		for p in ypz.parcalar:
			if not p.get_meta("oturdu"):
				p.position = ypz.yuva_yeri(p.get_meta("yuva"))
				ypz.birak(p)
		if t == 0:
			denetle(ypz.kilitli and ypz.oturan == 4, "bütün parçalar oturunca resim tamamlanıyor")
		for i in 80:
			if ypz.tur_no != ypz_once or sayac("yapboz") == 1:
				break
			await bekle(0.1)
	await bekle(0.5)
	denetle(sayac("yapboz") == 1, "üç resim bir set sayılıyor")
	ypz.kapat()

	print("Labirent")
	var lbr = sahne.labirent
	sayac_yaz("labirent", 0)
	lbr.ac()
	for t in lbr.set_turu:
		for i in 60:
			if not lbr.kilitli:
				break
			await bekle(0.1)
		if t == 0:
			denetle(lbr.sutun == 4 and lbr.satir == 5 and lbr.gecit.size() == 19 and lbr.hedef != lbr.konum, "4×5 labirent, her kareye tek yol")
			var lbr_duvar := Vector2i(-1, -1)
			for lbr_yon in [Vector2i(1, 0), Vector2i(0, -1)]:
				if not lbr.acik(lbr.konum, lbr.konum + lbr_yon):
					lbr_duvar = lbr.konum + lbr_yon
			var lbr_bas: Vector2i = lbr.konum
			denetle(lbr_duvar == Vector2i(-1, -1) or (not lbr.git(lbr_duvar) and lbr.konum == lbr_bas), "duvardan geçilmiyor")
		var lbr_once: int = lbr.tur_no
		for lbr_h in lbr.yol():
			lbr.git(lbr_h)
		if t == 0:
			denetle(lbr.konum == lbr.hedef and lbr.kilitli, "yolu izleyince hedefe varılıyor")
		for i in 80:
			if lbr.tur_no != lbr_once or sayac("labirent") == 1:
				break
			await bekle(0.1)
	await bekle(0.5)
	denetle(sayac("labirent") == 1, "üç labirent bir set sayılıyor")
	lbr.kapat()

	print("İlk ses treni")
	var trn = sahne.ses_treni
	if trn.gizli_mi():
		print("  bilgi  sesi hazır harf yok: tren sınanmadı")
	else:
		sayac_yaz("ses_treni", 0)
		trn.ac()
		for t in trn.set_turu:
			for i in 80:
				if not trn.kilitli:
					break
				await bekle(0.1)
			if t == 0:
				var trn_dil: String = kelimeler.harf_dili()
				denetle(trn.kartlar.size() == 3 and kelimeler.KELIMELER[trn.cevap][trn_dil].begins_with(trn.harf), "üç resim, doğrusu harfle başlıyor")
				denetle(trn.kartlar.filter(func(k): return kelimeler.KELIMELER[k.get_meta("ad")][trn_dil].begins_with(trn.harf)).size() == 1, "öbür resimler başka harfle başlıyor")
				var trn_y = trn.kartlar.filter(func(k): return k.get_meta("ad") != trn.cevap)[0]
				trn._secildi(trn_y)
				denetle(trn_y.disabled and trn.tur_no == 0 and not trn.kilitli, "yanlış resim binmiyor")
			var trn_once: int = trn.tur_no
			trn._secildi(trn.kartlar.filter(func(k): return k.get_meta("ad") == trn.cevap)[0])
			for i in 100:
				if trn.tur_no != trn_once or sayac("ses_treni") == 1:
					break
				await bekle(0.1)
		await bekle(0.5)
		denetle(sayac("ses_treni") == 1, "beş vagon bir set sayılıyor")
		trn.kapat()

	print("Sayıyla boya")
	var syb = sahne.sayi_boya
	sayac_yaz("sayi_boya", 0)
	syb.ac()
	for t in syb.set_turu:
		for i in 60:
			if not syb.kilitli:
				break
			await bekle(0.1)
		if t == 0:
			denetle(syb.kareler.size() == 25 and syb.boyalar.size() == 2 and syb.desen["ad"] == "kalp", "ilk resim kalp: 25 kare, iki boya")
			denetle(not syb.boya(0) and syb.kalan == 25, "boya seçilmeden kare boyanmıyor")
			syb._boya_secildi(syb.boyalar[0])
			var syb_y: int = range(25).filter(func(i): return syb.kareler[i]["sayi"] != 1)[0]
			denetle(not syb.boya(syb_y) and not syb.kareler[syb_y]["boyali"], "başka rakamlı kare boyanmıyor")
		var syb_once: int = syb.tur_no
		for syb_b in syb.boyalar:
			syb._boya_secildi(syb_b)
			for i in syb.kareler.size():
				syb.boya(i, false)
		if t == 0:
			denetle(syb.kalan == 0 and syb.kilitli and syb.kareler.all(func(k): return k["boyali"]), "bütün kareler boyanınca resim bitiyor")
		for i in 80:
			if syb.tur_no != syb_once or sayac("sayi_boya") == 1:
				break
			await bekle(0.1)
	await bekle(0.5)
	denetle(sayac("sayi_boya") == 1, "üç resim bir set sayılıyor")
	syb.kapat()

	print("Ayıkla")
	var ayk = sahne.ayikla
	sayac_yaz("ayikla", 0)
	ayk.ac()
	for t in ayk.set_turu:
		for i in 80:
			if not ayk.kilitli:
				break
			await bekle(0.1)
		if t == 0:
			denetle(ayk.sepetler.size() == 2 and ayk.parcalar.size() == 4 and ayk.oturan == 1, "iki sepet, dört nesne; ilkini Pıtır koyuyor")
			var ayk_y = ayk.parcalar.filter(func(p): return not p.get_meta("oturdu"))[0]
			var ayk_s = ayk.sepetler[1 - ayk_y.get_meta("sepet")]
			ayk_y.position = ayk_s.position + ayk_s.size / 2.0 - ayk_y.size / 2.0
			ayk.birak(ayk_y)
			await bekle(0.5)
			denetle(not ayk_y.get_meta("oturdu") and ayk_y.position.distance_to(ayk_y.get_meta("ev")) < 2.0, "yanlış sepette nesne yerine dönüyor")
		denetle(ayk.tur == ["renk", "boyut", "yer"][t], "%s turu" % ayk.tur)
		var ayk_once: int = ayk.tur_no
		for p in ayk.parcalar.filter(func(q): return not q.get_meta("oturdu")):
			var s = ayk.sepetler[p.get_meta("sepet")]
			p.position = s.position + s.size / 2.0 - p.size / 2.0
			ayk.birak(p)
		denetle(ayk.kilitli and ayk.oturan == ayk.parcalar.size(), "hepsi sepetinde, tur bitiyor")
		for i in 80:
			if ayk.tur_no != ayk_once or sayac("ayikla") == 1:
				break
			await bekle(0.1)
	await bekle(0.5)
	denetle(sayac("ayikla") == 1, "üç ayıklama bir set sayılıyor")
	ayk.kapat()

	print("Renk karıştır")
	var krs = sahne.karistir
	denetle(krs.karisim("sari", "kirmizi") == "turuncu" and krs.karisim("mavi", "sari") == "yesil" and krs.karisim("kirmizi", "kirmizi") == "" and krs.karisim("sari", "beyaz") == "", "karışım tablosu")
	sayac_yaz("karistir", 0)
	krs.ac()
	for t in krs.set_turu:
		for i in 80:
			if not krs.kilitli:
				break
			await bekle(0.1)
		var krs_boya := func(ad): return krs.boyalar.filter(func(k): return k.get_meta("ad") == ad)[0]
		if t == 0:
			denetle(krs.boyalar.size() == 3, "ilk sette üç ana renk")
			var krs_y: Array = krs.TARIF[["turuncu", "yesil", "mor"].filter(func(a): return a != krs.hedef)[0]]
			krs._secildi(krs_boya.call(krs_y[0]))
			krs._secildi(krs_boya.call(krs_y[0]))
			denetle(krs.secilen.size() == 1, "aynı boya iki kez katılmıyor")
			krs._secildi(krs_boya.call(krs_y[1]))
			for i in 100:
				if not krs.kilitli:
					break
				await bekle(0.1)
			denetle(krs.tur_no == 0 and krs.secilen.is_empty() and krs.deneme == 1, "başka renk çıkınca palet temizleniyor")
		var krs_once: int = krs.tur_no
		for a in krs.TARIF[krs.hedef]:
			krs._secildi(krs_boya.call(a))
		for i in 100:
			if krs.tur_no != krs_once or sayac("karistir") == 1:
				break
			await bekle(0.1)
	await bekle(0.5)
	denetle(sayac("karistir") == 1, "üç renk bir set sayılıyor")
	krs.kapat()

	print("Havai fişek")
	var hvi = sahne.havai
	sayac_yaz("havai", 0)
	hvi.ac()
	hvi.at(Vector2(300, 500))
	await bekle(0.7)
	denetle(hvi.fisekler.size() == 1 and hvi.fisekler[0]["acildi"] and hvi.sayi == 1, "dokununca fişek çıkıp açılıyor")
	denetle(hvi.SEKILLER.all(func(s): return hvi.sekil_noktasi(s, 0.0).length() <= 1.05 and hvi.sekil_noktasi(s, 0.999).distance_to(hvi.sekil_noktasi(s, 0.0)) < 0.1), "şekiller kapalı")
	for t in hvi.set_turu:
		for i in 60:
			if not hvi.kilitli:
				break
			await bekle(0.1)
		while not hvi.kilitli:
			hvi.at(Vector2(540, 600))
			await bekle(0.05)
		if t == 0:
			var hvi_n: int = hvi.fisekler.size()
			hvi.at(Vector2(200, 400))
			denetle(hvi.fisekler.size() == hvi_n + 1, "yıldız yanarken de fişek atılıyor")
	denetle(hvi.gosteri > 0.0, "beşinci yıldızda büyük gösteri")
	for i in 90:
		if sayac("havai") == 1:
			break
		await bekle(0.1)
	denetle(sayac("havai") == 1, "beş yıldız bir set sayılıyor")
	hvi.kapat()

	print("Doğum günü pastası")
	var pst = sahne.pasta
	sayac_yaz("pasta", 0)
	pst.ac()
	for t in pst.set_turu:
		for i in 60:
			if pst.asama == "krema" and not pst.kilitli:
				break
			await bekle(0.1)
		pst.mum_dik()
		pst._krema_sec("mavi")
		for i in 60:
			if pst.asama == "sus" and not pst.kilitli:
				break
			await bekle(0.1)
		if t == 0:
			denetle(pst.mumlar.is_empty() and pst.asama == "sus" and pst.krema.modulate.a > 0.9, "krema seçilince süslemeye geçiyor")
		for i in pst.SUS_ADET + 2:
			pst._sus_koy(pst.SUSLER[i % 4])
		for i in 60:
			if pst.asama == "mum" and not pst.kilitli:
				break
			await bekle(0.1)
		denetle(pst.susler == pst.SUS_ADET and pst.asama == "mum", "altı süsten sonra mumlar")
		for i in pst.mum_hedef + 1:
			pst.mum_dik()
		for i in 60:
			if pst.asama == "ufle":
				break
			await bekle(0.1)
		denetle(pst.mumlar.size() == pst.mum_hedef and sahne.pitir.ufleme, "istenen sayıda mum yanıyor, üfleme dinleniyor")
		if t == 0:
			pst.sondur(0)
			denetle(pst.asama == "ufle" and pst.mumlar[0]["alev"] == null, "dokunulan mum sönüyor")
			sahne.pitir.set_process(false)
			var pst_mik: bool = sahne.pitir.mikrofon_acik
			sahne.pitir.mikrofon_acik = true
			sahne.pitir.mik_db = 0.0
			sahne.pitir.yanki_esik = -80.0
			await bekle(0.5)
			sahne.pitir.mikrofon_acik = pst_mik
			sahne.pitir.set_process(true)
			denetle(pst.asama == "bitti" and not sahne.pitir.ufleme, "üfleyince hepsi sönüyor")
		else:
			pst.uflendi()
		await bekle(0.2)
	for i in 60:
		if sayac("pasta") == 1:
			break
		await bekle(0.1)
	denetle(sayac("pasta") == 1, "üç pasta bir set sayılıyor")
	pst.kapat()

	print("Kardan adam")
	var kda = sahne.kardan_adam
	sayac_yaz("kardan_adam", 0)
	kda.ac()
	for t in kda.set_turu:
		for n in 3:
			for i in 80:
				if kda.top and not kda.kilitli and kda.no == n:
					break
				await bekle(0.1)
			for i in 12:
				kda.yuvarla(200.0 if i % 2 == 0 else -200.0)
			denetle(kda.no == n + 1 and kda.top == null, "%d. top büyüyüp yerine geçiyor" % (n + 1))
		for i in 80:
			if not kda.kilitli and not kda.tepsi.is_empty():
				break
			await bekle(0.1)
		kda.tak("bas", "kozmetik/kasket")
		kda.tak("bas", "kozmetik/tac")
		denetle(kda.takilan.size() == 1 and not kda.kilitli, "yeni şapka eskisinin yerine geçiyor")
		kda.tak("burun", "yiyecek/havuc")
		kda.tak("boyun", "kozmetik/atki")
		denetle(kda.kilitli, "burun, şapka, atkı tamam: kardan adam bitti")
		var kda_once: int = kda.tur_no
		for i in 80:
			if kda.tur_no != kda_once or sayac("kardan_adam") == 1:
				break
			await bekle(0.1)
	await bekle(0.5)
	denetle(sayac("kardan_adam") == 1, "üç kardan adam bir set sayılıyor")
	kda.kapat()

	print("Uzay yolculuğu")
	var uzy = sahne.uzay
	sayac_yaz("uzay", 0)
	uzy.ac()
	for t in uzy.set_turu:
		for i in 80:
			if uzy.asama == "ucus" and uzy.tur_no == t:
				break
			await bekle(0.1)
		if t == 0:
			uzy.yonel(Vector2(300, 1000))
			uzy.roket.position = Vector2(300, 870) - uzy.ROKET / 2.0
			var uzy_c = uzy._cisim("yildiz")
			uzy_c["n"].position = Vector2(300, 860) - uzy_c["n"].size / 2.0
			await bekle(0.15)
			denetle(uzy.toplanan == 1, "rokete değen yıldız toplanıyor")
			var uzy_t = uzy._cisim("tas")
			uzy_t["n"].position = Vector2(300, 860) - uzy_t["n"].size / 2.0
			await bekle(0.15)
			denetle(uzy_t["carpti"] and uzy.asama == "ucus", "göktaşı yalnız sallıyor")
		while uzy.asama == "ucus":
			uzy.topla(uzy._cisim("yildiz"))
		denetle(uzy.toplanan == uzy.istenen and uzy.gezegen != null, "yeterli yıldızla gezegene varılıyor")
	denetle(uzy.duraklar[2] == "ay", "son durak Ay")
	for i in 80:
		if sayac("uzay") == 1:
			break
		await bekle(0.1)
	denetle(sayac("uzay") == 1, "üç durak bir set sayılıyor")
	uzy.kapat()

	print("Uçurtma")
	var ucr = sahne.ucurtma
	sayac_yaz("ucurtma", 0)
	ucr.ac()
	for t in ucr.set_turu:
		for i in 60:
			if ucr.tur_no == t and not ucr.kilitli:
				break
			await bekle(0.1)
		if t == 0:
			ucr.deg(ucr.kurdele_yolla("turuncu"))
			denetle(ucr.yakalanan == 0 and ucr.kuyruk.is_empty(), "başka renk kuyruğa eklenmiyor")
			ucr.kurdele_yolla(ucr.istenen_renk)["p"] = ucr.yer
			await bekle(0.15)
			denetle(ucr.yakalanan >= 1, "uçurtmaya değen kurdele yakalanıyor")
		while not ucr.kilitli:
			ucr.deg(ucr.kurdele_yolla(ucr.istenen_renk))
		denetle(ucr.kuyruk.size() == 3 * (t + 1), "kuyruk uzuyor (%d)" % ucr.kuyruk.size())
	for i in 60:
		if sayac("ucurtma") == 1:
			break
		await bekle(0.1)
	denetle(sayac("ucurtma") == 1, "üç renk bir set sayılıyor")
	ucr.kapat()

	print("Meyve suyu oyunu")
	var mys = sahne.meyve_suyu
	sayac_yaz("meyve_suyu", 0)
	mys.ac()
	for t in mys.set_turu:
		for i in 120:
			if mys.asama == "meyve" and mys.tur_no == t and not mys.kilitli:
				break
			await bekle(0.1)
		mys.blendera_dokun()
		denetle(mys.asama == "meyve", "meyvesiz çalışmıyor")
		for a in ["muz", "cilek", "muz", "elma"]:
			mys.meyve_at(a)
		denetle(mys.secilen.size() == 3, "üç meyve yetiyor")
		for i in 60:
			if mys.asama == "hazir":
				break
			await bekle(0.1)
		mys.blendera_dokun()
		denetle(mys.asama == "karisiyor", "dokununca karışıyor")
		if t == 0:
			await bekle(2.0)
			denetle(mys.seviye > 0.9 and mys.renk.is_equal_approx(mys.karisim(["muz", "muz", "cilek"])), "su meyvelerin renginde")
	for i in 120:
		if sayac("meyve_suyu") == 1:
			break
		await bekle(0.1)
	denetle(sayac("meyve_suyu") == 1, "üç bardak bir set sayılıyor")
	mys.kapat()

	print("Dalış")
	var dls = sahne.dalis
	sayac_yaz("dalis", 0)
	dls.ac()
	for t in dls.set_turu:
		for i in 60:
			if dls.tur_no == t and not dls.kilitli:
				break
			await bekle(0.1)
		denetle(kelimeler.sesi_var(dls.aranan), "aranan canlının sesi var: " + dls.aranan)
		if t == 0:
			dls.deg(dls.CANLILAR.filter(func(a): return a != dls.aranan)[0])
			denetle(not dls.kilitli and dls.tur_no == 0, "başka canlı turu bitirmiyor")
			if dls.canlilar[dls.aranan]["p"].x > 1080.0:
				dls.gecen = 99.0
				await bekle(0.1)
				denetle(dls.ok.visible and not dls.ok.flip_h, "aranan uzaktaysa ok gösteriyor")
			dls.yer = dls.canlilar[dls.aranan]["p"] + Vector2(-60, -60)
			await bekle(0.2)
			denetle(dls.kilitli and dls.kamera > 0.0, "denizaltı değince bulunuyor, kamera kayıyor")
		else:
			dls.deg(dls.aranan)
	for i in 60:
		if sayac("dalis") == 1:
			break
		await bekle(0.1)
	denetle(sayac("dalis") == 1, "dört canlı bir set sayılıyor")
	dls.kapat()

	print("Dans partisi")
	var dsk = sahne.disko
	var dpt = sahne.pitir
	while sahne.gecis:
		await bekle(0.1)
	if sahne.oda != 0:
		sahne.oda_degistir(0)
	for i in 80:
		if not sahne.gecis and dpt.durum == dpt.Durum.DINLIYOR:
			break
		await bekle(0.1)
	sayac_yaz("disko", 0)
	dsk.dokun()
	await bekle(1.5)
	denetle(dsk.acik and dpt.durum == dpt.Durum.OYUN and dsk.guc == 1.0 and dsk.adim >= 1, "lambaya dokununca parti başlıyor, Pıtır dans ediyor")
	dsk.coss()
	denetle(dsk.istek != "" and dpt.durum == dpt.Durum.OYUN, "Pıtır'a dokunmak partiyi bozmuyor")
	dsk.dokun()
	await bekle(1.2)
	denetle(not dsk.acik and dsk.guc == 0.0 and dpt.durum != dpt.Durum.OYUN, "ikinci dokunuşta bitiyor")
	for i in 40:
		if dpt.durum == dpt.Durum.DINLIYOR:
			break
		await bekle(0.1)
	dsk.dokun()
	sahne.hareket.basla()
	await bekle(0.2)
	denetle(not dsk.acik and sahne.hareket.calisiyor, "Hareket başlayınca parti ona yer veriyor")
	sahne.hareket.dur()
	for i in 40:
		if dpt.durum == dpt.Durum.DINLIYOR:
			break
		await bekle(0.1)
	dsk.dokun()
	dsk.kalan = 0.3
	await bekle(0.8)
	denetle(sayac("disko") == 1 and not dsk.acik, "sonuna kadar süren parti sayılıyor")

	print("Ateş böcekleri")
	while sahne.gecis:
		await bekle(0.1)
	sahne.oda_degistir(5)
	await bekle(0.3)
	while sahne.gecis:
		await bekle(0.1)
	var abc = sahne.odalar[5].bocekler
	sayac_yaz("ates_bocegi", 0)
	abc.basla()
	await bekle(1.4)
	denetle(abc.guc == 1.0 and abc.bocekler.size() == 7, "akşam oluyor, yedi böcek çıkıyor")
	abc.yak(0)
	abc.yak(0)
	denetle(abc.yanan == 1, "aynı böcek iki kez sayılmıyor")
	for i in 7:
		abc.yak(i)
	await bekle(1.6)
	denetle(abc.kalp == 1.0 and sayac("ates_bocegi") == 1, "hepsi yanınca kalp çiziyorlar")
	abc.bitir()
	await bekle(1.4)
	denetle(abc.guc == 0.0, "gün geri geliyor")

	print("Oto yıkama")
	var ykm = sahne.yikama
	sayac_yaz("yikama", 0)
	ykm.ac()
	for t in ykm.set_turu:
		for a in 3:
			for i in 80:
				if not ykm.kilitli and ykm.tur_no == t and ykm.asama == a and ykm.lekeler.size() == ykm.LEKE:
					break
				await bekle(0.1)
			denetle(ykm.lekeler.size() == ykm.LEKE and not ykm.kilitli, "%s: dokuz yer işlenecek" % ykm.ARACLAR[a])
			if a == 0 and t == 0:
				ykm.sur(Vector2(540, 1900))
				denetle(ykm.lekeler.size() == ykm.LEKE, "uzaktan silinmiyor")
			for p in ykm.noktalar:
				ykm.sur(ykm.YER + p + (Vector2(20, -90) if a == 1 else Vector2.ZERO))
			denetle(ykm.lekeler.is_empty() and ykm.kilitli, "%s işi bitti" % ykm.ARACLAR[a])
	for i in 80:
		if sayac("yikama") == 1:
			break
		await bekle(0.1)
	denetle(sayac("yikama") == 1, "üç taşıt bir set sayılıyor")
	ykm.kapat()

	print("Pizza")
	var pzz = sahne.pizza
	sayac_yaz("pizza", 0)
	pzz.ac()
	for t in pzz.set_turu:
		for i in 80:
			if pzz.asama == "sos" and pzz.tur_no == t and not pzz.kilitli:
				break
			await bekle(0.1)
		pzz.koy("mantar")
		denetle(pzz.konan == 0, "sos sürülmeden malzeme konmuyor")
		for p in pzz.sos_noktalari:
			pzz.sos_sur(pzz.ORTA + p)
		denetle(pzz.asama == "malzeme", "sos her yere sürüldü")
		for i in pzz.KAC + 1:
			pzz.koy(pzz.MALZEMELER[i % 5])
		denetle(pzz.konan == pzz.KAC, "sekiz malzeme")
		for i in 90:
			if pzz.asama == "ye" and not pzz.kilitli:
				break
			await bekle(0.1)
		denetle(pzz.asama == "ye" and pzz.pisti == 1.0, "fırında pişiyor")
		if t == 0:
			denetle(pzz._dilim_no(pzz.ORTA + Vector2(30, -200)) == 0 and pzz._dilim_no(pzz.ORTA + Vector2(-30, -200)) == 5 and pzz._dilim_no(Vector2(20, 20)) == -1, "dokunulan dilim bulunuyor")
		pzz.dilim_ye(2)
		pzz.dilim_ye(2)
		denetle(pzz.yenen == 1, "yenen dilim bir daha yenmiyor")
		for i in 6:
			pzz.dilim_ye(i)
	for i in 80:
		if sayac("pizza") == 1:
			break
		await bekle(0.1)
	denetle(sayac("pizza") == 1, "üç pizza bir set sayılıyor")
	pzz.kapat()

	print("Keşif parıltısı")
	var ksf = sahne.kesif
	while sahne.gecis:
		await bekle(0.1)
	if sahne.oda != 6:
		sahne.oda_degistir(6)
	await bekle(0.3)
	while sahne.gecis:
		await bekle(0.1)
	od.veri["kesif"] = []
	ksf.durgun = 99.0
	await bekle(1.2)
	denetle(ksf.guc == 1.0 and ksf.simdi[0] == "dalis", "bilinmeyen yer ışıldıyor")
	ksf.dokunuldu(Vector2(400, 1500))
	denetle(ksf.siradaki(6).size() == 2, "başka yere dokunmak keşif sayılmıyor")
	ksf.dokunuldu(Vector2(410, 760))
	await bekle(0.8)
	denetle(ksf.siradaki(6).is_empty() and ksf.guc == 0.0, "dokunulan yer bir daha ışıldamıyor")

	print("Yatak")
	var ytk = sahne.yatak
	var ptr = sahne.pitir
	if sahne.oda != 0:
		sahne.oda_degistir(0)
	for i in 80:
		if not sahne.gecis and ptr.durum == ptr.Durum.DINLIYOR:
			break
		await bekle(0.1)
	ptr.uyku_dugmesi()
	denetle(ptr.durum == ptr.Durum.UYKU and not ytk.isikli, "yat deyince önce yatağa yürüyor")
	await bekle(3.5)
	denetle(ptr.position.distance_to(ytk.PITIR_YERI) < 2.0 and ytk.on.z_index == 3 and absf(sahne.kamera.position.x) < 2.0, "yatakta, yorganın altında, kamera yatakta")
	await bekle(2.5)
	ytk.yildiza_dokun(0)
	denetle(ytk.isikli and ytk.yildizlar.all(func(s): return s.scale.x > 0.0) and ptr.durum == ptr.Durum.UYKU, "tavanda yıldızlar yanıyor, dokununca Pıtır uyanmıyor")
	ptr.uyku_dugmesi()
	await bekle(1.5)
	denetle(ptr.position == Vector2(540, ptr.ZEMIN_Y) and ptr.scale == Vector2.ONE and ytk.on.z_index == 0 and not ytk.isikli and absf(sahne.kamera.position.x - 540.0) < 2.0, "uyanınca yerine dönüyor")
	ptr.uyu()
	await bekle(1.0)
	ptr.uyan()
	await bekle(2.5)
	denetle(ptr.durum != ptr.Durum.UYKU and ptr.scale == Vector2.ONE and ptr.position.y == ptr.ZEMIN_Y and not ytk.isikli, "yolda uyandırılınca yatağa geçmiyor")
	ptr.uyu()
	await bekle(3.5)
	ptr.uyan()
	await bekle(0.2)
	sahne.oda_degistir(2)
	await bekle(0.1)
	denetle(ptr.scale == Vector2.ONE and ytk.on.z_index == 0, "yataktan inerken oda değişirse boyu düzeliyor")

	print("Su")
	if sahne.oda != 2:
		sahne.oda_degistir(2)
	await bekle(4.5)
	var kvs = sahne.banyo.su
	denetle(kvs.doluluk == 1.0, "Pıtır girince küvet doluyor")
	kvs.dokun(kvs.MUSLUK)
	denetle(kvs.renk_no == 1 and kvs.akan > 0.0, "musluğa dokununca suyun rengi değişiyor")
	denetle(kvs.dokun(kvs.ORTA) and not kvs.damlalar.is_empty() and not kvs.dokun(Vector2(200, 1500)), "suya dokununca sıçrıyor")
	denetle(sahne.su.yuzeyler.size() == 3 and sahne.su.suda_mi(6, Vector2(540, 760)) and not sahne.su.suda_mi(6, Vector2(980, 900)) and sahne.su.suda_mi(5, Vector2(780, 830)), "deniz ve dere maskeden tanınıyor, kaya su değil")
	var ayn = sahne.banyo.ayna
	denetle(not ayn.dokun(Vector2(700, 600)) and ayn.dokun(ayn.CAM.get_center()) and ayn.no == 0 and ayn.yuz.texture != null, "aynaya dokununca komik yüz")
	ayn.dokun(ayn.CAM.get_center())
	denetle(ayn.no == 1, "her dokunuşta sıradaki yüz")
	sahne.oda_degistir(3)
	await bekle(2.5)
	denetle(kvs.doluluk == 0.0, "çıkınca küvet boşalıyor")
	sayac_yaz("fiskiye", 0)
	sahne.fiskiye.dokun()
	await bekle(1.5)
	denetle(sahne.fiskiye.gokkusagi == 1.0 and sayac("fiskiye") == 1, "fıskiye açılıyor, gökkuşağı beliriyor")
	sahne.fiskiye.kalan = 0.1
	await bekle(2.5)
	denetle(sahne.fiskiye.gokkusagi == 0.0 and sahne.fiskiye.guc == 0.0, "fıskiye kendiliğinden kapanıyor")
	denetle(["otobus", "tren", "ucak"].all(func(a): return not sahne.odalar[7].tasit[a].visible), "bekleyen taşıtlar plajda görünmüyor")

	print("Akıllı tekrar")
	var ODz = root.get_node("OyunDurumu")
	ODz.veri["zor"] = {}
	denetle(ODz.zor_sec(["elma", "muz"], 1.0) == "", "zor kelime yokken seçim boş")
	ODz.zor_isaretle("muz")
	ODz.zor_isaretle("yedi")
	denetle(ODz.zorlar().has("muz") and ODz.zor_sec(["elma", "muz"], 1.0) == "muz", "yanılınan kelime öne alınıyor")
	denetle(ODz.zor_sec(["elma", "top"], 1.0) == "", "havuzda olmayan zor kelime seçilmiyor")
	ODz.zor_bildi("muz")
	denetle(ODz.zorlar().has("muz"), "bir kez bilmek yetmiyor")
	ODz.zor_bildi("muz")
	denetle(not ODz.zorlar().has("muz"), "iki kez bilince listeden çıkıyor")
	var bl = sahne.bul
	sayac_yaz("bul", 0)
	bl.ac()
	for i in 60:
		if not bl.kilitli:
			break
		await bekle(0.1)
	var bl_hedef: String = bl.hedef
	var bl_yanlis = bl.kartlar.filter(func(k): return not k.disabled)
	bl._secildi(bl_yanlis.filter(func(k): return k != bl.kartlar[0] or true)[0], "__yok__")
	await bekle(0.3)
	denetle(ODz.zorlar().has(bl_hedef), "Bul bakalım'da yanılınan kelime işaretleniyor (%s)" % bl_hedef)
	bl.kapat()
	denetle(sahne.ebeveyn.gun_karti()["zor"].size() >= 1, "ebeveyn kartında zorlandıkları görünüyor")
	ODz.veri["zor"] = {}

	print("Söyle")
	var sy = sahne.soyle
	denetle(not sy.gizli_mi(), "mikrofon açıkken oyun menüde")
	sahne.pitir.mikrofon_acik = false
	denetle(sy.gizli_mi(), "mikrofon kapalıyken oyun gizli")
	sahne.pitir.mikrofon_acik = true
	sayac_yaz("soyle", 0)
	sy.dinleme_sn = 1.0
	sy.ac()
	for i in 80:
		if sy.asama == "dinliyor":
			break
		await bekle(0.1)
	denetle(sy.asama == "dinliyor" and sahne.pitir.ufleme and sy.deneme == 1, "Pıtır kelimeyi söyleyip dinlemeye geçiyor")
	sahne.pitir.set_process(false)          # başsız kipte mikrofon yok: seviye elle verilir
	sahne.pitir.yanki_esik = -80.0
	sahne.pitir.mik_db = -80.0
	var sy_kelime: String = sy.kelime
	for i in 80:
		if sy.deneme == 2 and sy.asama == "dinliyor":
			break
		await bekle(0.1)
	denetle(sy.deneme == 2 and sy.kelime == sy_kelime and sy.tur_no == 0, "ses gelmeyince aynı kelimeyi bir kez daha söylüyor")
	sahne.pitir.mik_db = -5.0
	await bekle(0.5)
	sahne.pitir.mik_db = -80.0
	for i in 80:
		if sy.tur_no == 1:
			break
		await bekle(0.1)
	denetle(sy.tur_no == 1 and sy.konusulan == 1, "çocuk söyleyince tur ilerliyor")
	for i in 80:
		if sy.deneme == 2 and sy.asama == "dinliyor":
			break
		await bekle(0.1)
	for i in 60:
		if sy.tur_no == 2:
			break
		await bekle(0.1)
	denetle(sy.tur_no == 2 and sy.konusulan == 1, "iki kez ses gelmezse sıradaki kelimeye geçiyor")
	sy.kapat()
	sahne.pitir.set_process(true)
	denetle(not sahne.pitir.ufleme and not sy.acik_mi(), "kapanınca Pıtır'ın taklidi geri geliyor")
	sy.dinleme_sn = 5.0

	print("Rüya")
	var ry = sahne.ruya
	ODz.veri["bugun"] = {"gun": Time.get_date_string_from_system(), "kelimeler": ["elma", "kirmizi", "top", "evet", "ay", "muz"]}
	denetle(ry.adaylar() == ["muz", "ay", "top"], "rüya: bugünün resimli son üç kelimesi")
	sahne.oda_degistir(0)
	await bekle(3.5)
	sahne.pitir.uyu()
	await bekle(0.3)
	denetle(ry.liste.size() == 3 and not ry.balon.visible, "uyuyunca rüya hazırlanıyor")
	ry.bekleme = 0.05
	await bekle(0.5)
	denetle(ry.balon.visible, "rüya balonu beliriyor")
	sayac_yaz("ruya", 0)
	ry.dokun()
	denetle(sahne.pitir.durum == sahne.pitir.Durum.UYKU and ry.gorulen.size() == 1, "balona dokununca Pıtır uyanmıyor")
	for n in 2:
		ry.bekleme = 0.05
		await bekle(0.4)
		ry.dokun()
	denetle(sayac("ruya") == 1 and not ry.balon.visible, "üç resim görülünce rüya bitiyor")
	sahne.pitir.uyu()
	await bekle(0.2)
	sahne.pitir.uyan()
	await bekle(0.4)
	denetle(ry.liste.is_empty() and not ry.balon.visible, "uyanınca rüya kalkıyor")
	ODz.veri["bugun"] = {}
	sahne.pitir.uyu()
	await bekle(0.2)
	denetle(ry.liste.is_empty(), "bugün kelime yoksa rüya yok")
	sahne.pitir.uyan()
	await bekle(1.5)

	print("Dükkân")
	var dk = sahne.dukkan
	var ODd = root.get_node("OyunDurumu")
	ODd.veri["yildiz"] = 0
	ODd.veri["susler"] = []
	ODd.veri["kozmetik_acik"] = ["kasket", "papyon", "gozluk_yuvarlak"]
	sayac_yaz("bul", 0)
	ODd.etkinlik_say("bul")
	denetle(ODd.yildiz() == 3 and dk.rozet.text == "3", "set bitince yıldız kazanılıyor, düğmede yazıyor")
	ODd.etkinlik_say("top")
	denetle(ODd.yildiz() == 3, "listede olmayan etkinlik yıldız vermiyor")
	denetle(dk.hazir("giysi").size() >= 4 and dk.hazir("sus").size() >= 3, "iki rafta da eşya var (%d giysi, %d süs)" % [dk.hazir("giysi").size(), dk.hazir("sus").size()])
	denetle(dk.RAFLAR["giysi"].all(func(e): return sahne.pitir.KOZMETIK.has(e[0])) and dk.RAFLAR["sus"].all(func(e): return load("res://scriptler/sus.gd").YERLER.has(e[0])), "her eşyanın giyileceği ya da konacağı yer tanımlı")
	dk.ac()
	await bekle(0.6)
	denetle(dk.acik_mi() and not sahne.menu_dugme.visible and dk.kartlar.size() == dk.hazir("giysi").size(), "dükkân açılıyor, giysi rafı dolu")
	var pahali = dk.kartlar.filter(func(k): return k.get_meta("fiyat") > 3)[0]
	dk._dokunuldu(pahali)
	await bekle(0.8)
	denetle(ODd.yildiz() == 3 and not dk.alinmis("giysi", pahali.get_meta("ad")) and pahali.modulate.a < 0.9, "yıldız yetmeyince alınmıyor, kart soluk")
	ODd.yildiz_ekle(20)
	await bekle(0.2)
	denetle(pahali.modulate.a > 0.9, "yıldız yetince kart canlanıyor")
	var alinan: String = pahali.get_meta("ad")
	var fiyat: int = pahali.get_meta("fiyat")
	dk._dokunuldu(pahali)
	await bekle(1.6)
	denetle(ODd.yildiz() == 23 - fiyat and dk.alinmis("giysi", alinan), "alınca yıldız düşüyor, eşya açılıyor")
	denetle(ODd.giyilen(sahne.pitir.KOZMETIK[alinan][0]) == alinan, "Pıtır aldığı giysiyi hemen giyiyor")
	dk._dokunuldu(pahali)
	await bekle(0.3)
	denetle(ODd.yildiz() == 23 - fiyat, "alınmış eşya ikinci kez satılmıyor")
	dk.raf_sec("sus")
	await bekle(0.5)
	var once_y: int = ODd.yildiz()
	var sk = dk.kartlar[0]
	dk._dokunuldu(sk)
	await bekle(1.6)
	denetle(ODd.veri["susler"].has(sk.get_meta("ad")) and ODd.yildiz() == once_y - sk.get_meta("fiyat"), "oda süsü alınıyor")
	denetle(sahne.yatak_odasi.get_node("Sus").get_child_count() >= 1, "alınan süs yatak odasında duruyor")
	dk.kapat()
	await bekle(4.0)                   # gardrobun hediye animasyonu bitsin
	denetle(not dk.acik_mi() and dk.dugme.visible and sahne.menu_dugme.visible, "dükkân kapanıyor")

	print("Bugün kartı")
	var eb = sahne.ebeveyn
	var OD = root.get_node("OyunDurumu")
	OD.veri["bugun"] = {}
	var bos: Dictionary = eb.gun_karti()
	denetle(bos["adet"] == 0 and bos["kelimeler"].is_empty() and bos["oneri"].contains("henüz"), "kelime duyulmadıysa kart bunu söylüyor")
	OD.veri["bugun"] = {"gun": "2000-01-01", "kelimeler": ["elma"]}
	denetle(eb.gun_karti()["adet"] == 0, "dünün kelimeleri bugüne sayılmıyor")
	for a in ["kirmizi", "elma", "kirmizi", "bes", "uzgun", "top", "muz", "ay"]:
		OD.kelime_duyuldu(a)
	var kart: Dictionary = eb.gun_karti()
	denetle(kart["adet"] == 7, "bugünün kelimeleri bir kez sayılıyor (%d)" % kart["adet"])
	denetle(kart["kelimeler"].size() == 6 and kart["kelimeler"][0] == ["ay", "moon"], "son altı kelime iki dilde, en yenisi üstte")
	denetle(kart["oneri"].length() > 20 and not kart["oneri"].contains("henüz"), "evde denenecek bir öneri var")
	print("  bilgi  öneri: %s" % kart["oneri"])
	eb._gun_doldur()
	eb.gun_panel.visible = true
	await bekle(0.3)
	denetle(eb.gun_kutu.get_child_count() >= 8 and eb.gun_panel.size.y < 1500.0, "kart ekrana sığıyor (%d px)" % int(eb.gun_panel.size.y))
	eb._ayarlari_ac()
	denetle(eb.ayar_panel.visible and not eb.gun_panel.visible, "karttan ayarlara geçiliyor")
	eb.perde.visible = true
	eb._hepsini_kapat()
	denetle(not eb.gun_panel.visible and not eb.ayar_panel.visible, "kapatınca ikisi de gizleniyor")

	print("Ebeveyn ayarları")
	var ay = root.get_node("Ayarlar")
	var KH = load("res://scriptler/karahindiba.gd")
	denetle(KH.ufleme_esigi(-60.0, 0) < KH.ufleme_esigi(-60.0, 1) and KH.ufleme_esigi(-60.0, 1) < KH.ufleme_esigi(-60.0, 2), "üfleme eşiği kolaydan zora yükseliyor")
	var eski_egme: bool = ay.egme
	var eski_ters: bool = ay.egim_ters
	ay.egme = true
	ay.egim_ters = false
	eg.egim = 0.0
	for i in 20:
		eg.oku(Vector3(5.0, -8.4, 0.0), 0.016)
	var duz_egim: float = eg.egim
	ay.egim_ters = true
	eg.egim = 0.0
	for i in 20:
		eg.oku(Vector3(5.0, -8.4, 0.0), 0.016)
	denetle(duz_egim > 0.1 and eg.egim < -0.1, "eğme yönü ayarla ters dönüyor")
	ay.egme = false
	sayac_yaz("salla", 0)
	eg.bekleme = 0.0
	eg.oku(Vector3(20.0, -20.0, 5.0), 0.016)
	denetle(is_zero_approx(eg.egim) and sayac("salla") == 0, "eğme kapalıyken eğim ve sallama okunmuyor")
	ay.egme = eski_egme
	ay.egim_ters = eski_ters

	print("Mevsim görünüşü")
	var CL = load("res://scriptler/canlilik.gd")
	sahne.bahce_mevsimi("kis")
	denetle(sahne.arka_planlar[3].texture.resource_path.ends_with("bahce_kis.png"), "kışın bahçe karlı resimle açılıyor")
	sahne.bahce_mevsimi("sonbahar")
	var bant_tamam := true
	for c in sahne.arka_planlar[3].get_children():
		if c is Sprite2D and c.region_enabled and c.z_index == -1:
			bant_tamam = bant_tamam and c.texture == sahne.arka_planlar[3].texture
	denetle(sahne.arka_planlar[3].texture.resource_path.ends_with("bahce_sonbahar.png") and bant_tamam, "sonbahar resmi ve taşan bantlar aynı resimden")
	sahne.bahce_mevsimi("yaz")
	denetle(sahne.arka_planlar[3].texture.resource_path.ends_with("bahce.png"), "yazın özgün resim")
	sahne.bahce_mevsimi(CL.mevsim())

	print("Taşıtlar odası")
	denetle(sahne.odalar.size() == 8 and sahne.ODA_RESMI[7] == "yol" and gok.katmanlar[7].has("gece"), "sekizinci oda yol, göğü var")
	var yl = sahne.odalar[7]
	if yl.tasit["araba"].texture != null:
		ay.egme = true
		while sahne.gecis:
			await bekle(0.1)
		sahne.oda_degistir(7)
		await bekle(7.0)
		denetle(sahne.oda == 7 and yl.acik and yl.yesil, "yola girildi, ışık yeşil")
		sayac_yaz("tasit", 0)
		yl.isiga_dokun()
		yl.tasita_dokun("araba")
		await bekle(2.5)
		var burun: float = yl.tasit["araba"].position.x + yl.BOY["araba"] * 0.44
		denetle(not yl.yesil and yl.araba_suruyor and absf(burun - yl.DUR_X) < 2.0, "kırmızıda araba dur çizgisinde bekliyor")
		yl.isiga_dokun()
		await bekle(4.5)
		denetle(yl.yesil and not yl.araba_suruyor and absf(yl.tasit["araba"].position.x - yl.ARABA_PARK) < 2.0 and sayac("tasit") == 1,
			"yeşilde yürüyor, dolanıp park yerine dönüyor")
		var ax: float = yl.tasit["araba"].position.x
		for i in 30:
			eg.oku(Vector3(7.0, -7.0, 0.0), 0.016)
			await bekle(0.016)
		denetle(yl.tasit["araba"].position.x > ax + 30.0, "telefon eğilince araba yuvarlanıyor")
		yl.tren_yolda = false                      # kendiliğinden geçen tren çıkmak üzere olabilir
		yl.tren_gelsin()
		var tx: float = yl.tasit["tren"].position.x
		await bekle(0.6)
		denetle(yl.tren_yolda and yl.tasit["tren"].position.x > tx + 100.0, "raya dokununca tren geliyor")
		yl.tasita_dokun("ucak")
		denetle(yl.takla, "uçak takla atıyor")
		ay.egme = eski_egme
	else:
		print("  bilgi  taşıt görselleri yok, akış sınanmadı")

	od.veri = yedek
	od.kaydet_simdi()
	print("GECTI" if hata == 0 else "KALDI: %d hata" % hata)
	quit(1 if hata > 0 else 0)
