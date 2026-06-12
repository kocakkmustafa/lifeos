# LifeOS — Claude Design Brief'leri (Faz 1)

Bu dosyadaki her brief, Claude Design'a TEK SEFERDE yapıştırılmak üzere kendi kendine yeterli yazıldı. Sıra önerisi: önce A (Onboarding), sonra B (Today), sonra C (Paywall). Çıktı her seferinde: ekran listesi + her ekranın tam layout/copy'si + komponent envanteri (Flutter'a elle port edilecek; kod üretimi şart değil, spec yeterli).

---

## ORTAK BAĞLAM (her brief'in başına ekle)

**Ürün:** LifeOS — privacy-first, offline-first kişisel yaşam işletim sistemi. 5 domain (Sağlık, Finans, Eğitim, Yaşam, Araç) + tamamen cihaz-içi AI "beyin" (Gemma; PKG + cross-domain korelasyon). Veri cihazdan çıkmaz (SQLCipher şifreli). Hesapsız tam kullanım; opsiyonel sync. 10 dil. iOS+Android (Flutter).

**Konum cümlesi:** "Hayatının tamamını gören tek AI — ve hiçbir şey cihazından çıkmıyor."

**Mevcut görsel dil (Claude Design V2 — KORUNACAK, yeniden icat edilmeyecek):**
- Zemin: paper `#FAF9F6` · elevated `#F3F1EC` · inset `#ECE9E2` · hairline `#E2DFD7`
- Mürekkep: primary `#1F1E1B` · secondary `#5C5A53` · tertiary `#8A887F`
- Vurgu: terracotta `#C86B3C` (+soft `#EADFCF`) · success sage `#6B8E5A` · warning amber `#B88A3E` · danger `#A84A3A`
- Domain renkleri: Sağlık sage `#6B8E5A` · Finans amber `#B88A3E` · Eğitim slate `#4A6FA5` · Yaşam plum `#8E6BA0` · Araç ocean `#5C7A8E`
- Tipografi: başlıklar Fraunces (serif), gövde Inter. Ton: sakin, edebi, "akıllı defter" hissi. Emoji yok, gradient yok, glassmorphism yok. Light tema (dark yok).
- Buton: stadium (pill) FilledButton terracotta; ikincil = hairline çerçeveli şeffaf.

**Sert kısıtlar:** Tıbbi iddia dili yasak ("teşhis/tedavi" yok; korelasyon ≠ nedensellik mikrocopy'si korunur). Tüm metinler 10 dile çevrileceği için kısa ve kültür-nötr. Her CTA gerçek bir aksiyona bağlanabilir olmalı (ölü buton yasak). Dark pattern yok (sahte sayaç, suçlayıcı vazgeçme metni yasak).

---

## BRIEF A — Onboarding Redesign (en yüksek öncelik)

**Problem:** Mevcut onboarding 5 adım form (biometri → sağlık → hareket → uyku → kuzey yıldızı) + 5 domain alt-akışı. Değer göstermeden veri istiyor; aha-moment yok; gizlilik hikâyesi anlatılmıyor. Kanıt: trial başlatanların %80-90'ı ilk gün başlıyor, iptallerin %55'i ilk gün — ilk 90 saniye her şey. Rakip referansı: Finch pet'i 15. saniyede doğuruyor ve kişisel veri istemeden duygusal sahiplik kuruyor.

**Hedef akış (≤90 saniye, ekran sayısı ≤7, karar yükü düşük — serbest yazı YOK, hazır kartlar):**
1. **Açılış/Vaat** — tek ekran: "Hayatının tamamını gören tek AI. Hiçbir şey cihazından çıkmaz." + 3 mikro-kanıt satırı (şifreli · hesapsız · cihaz-içi AI). CTA: "Başla". (Medical disclaimer tek cümle + "Anladım" olarak bu ekranın altına yedirilebilir — ayrı soğuk kapı OLMASIN.)
2. **Niyet seçimi** — "Şu an en çok neyi düzeltmek istiyorsun?" 4-6 hazır kart (uyku, enerji, para kontrolü, odak/öğrenme, alışkanlık tutarlılığı, genel denge). Tek seçim.
3. **Mikro-bağlam** — seçime göre 2-3 hafif soru (hepsi kart/slider; ör. uyku seçtiyse: yatış saati + kalkış hedefi). Biometri/ilaç gibi ağır sorular BURADA DEĞİL (sonra, ilgili özellik ilk kullanılırken).
4. **"Twin'in kuruluyor"** — kısa, SAHİCİ kurulum anı: seçimlerden gerçekten ilk rutin + ilk tracker'lar seed'leniyor (sahte progress bar değil; ne kurulduğu madde madde yazılır: "✓ Akşam sarma rutini · ✓ Uyku takibi · ✓ İlk içgörü hedefi: 5 günlük veri").
5. **İlk log = aha** — kurulan rutinin İLK öğesini şimdi yaptır ("Bugün için tek dokunuş: suyunu logla"). Tamamlanınca kutlama mikro-animasyonu + "Twin'in öğrenmeye başladı — 5 günlük veriyle ilk örüntünü gösterecek."
6. **Bildirim izni (pre-prompt)** — gerekçeli: "Akşam rutinini hatırlatalım mı? Mentor'un sesinden, günde en fazla 1." → sistem izni.
7. **Soft paywall (kapatılabilir)** — Brief C'deki paywall; "Free ile devam et" görünür.

**İstenen çıktı:** 7 ekranın tam tasarımı (mobil, 390×844), her ekranın TR+EN copy'si, kart/CTA komponent spec'leri, geçiş/animasyon notları (hafif; konfeti yok, mürekkep-leke/spring dozunda), edge-case'ler (izin reddi, geri navigasyon, "Finish later").

---

## BRIEF B — Today Ekranı Hiyerarşi Sadeleştirme

**Problem:** Today tek scroll'da 8+ blok: greeting + AI koç cümlesi + mood check-in + (ops.) cycle + rutin listesi + 5 domain satırı + quick-add çipleri + journal + akşam Z-Report CTA. "Şu an ne yapmalıyım?" 3 saniyede okunamıyor.

**Hedef hiyerarşi:**
1. **Üst blok (hero):** tarih/greeting MİNİMAL + tek "şimdi" kartı: sıradaki rutin VEYA mood check-in VEYA (akşamsa) Z-Report — saat bağlamına göre TEK öneri. AI koç cümlesi bu kartın alt satırı (ayrı kart değil).
2. **Rutinler:** maks 3 satır + "tümünü gör"; tamamlama tek dokunuş + pop animasyonu.
3. **Domain nabzı:** 5 domain TEK kompakt şerit (renk noktası + tek metrik); detay domain sayfasında.
4. **Hızlı giriş:** quick-add çipleri tek satır yatay scroll.
5. **Günlük + arşiv girişleri** en altta; cycle kartı yalnız opt-in'liyse ve kompakt.

**İstenen çıktı:** Yeni Today layout'u (sabah/öğle/akşam 3 durum varyantı), "şimdi kartı" kural seti (hangi koşulda ne gösterir), komponent spec + TR/EN copy. Bilgi yoğunluğu Structured/Things sadeliği hedefler; mevcut renk/tip dili korunur.

---

## BRIEF C — Paywall (karşılaştırma + trial şeffaflığı)

**Problem:** Mevcut paywall 3 dikey kart; Pro default seçili; free'nin kapsamı belirsiz; trial zaman çizelgesi yok. (Fiyatlar HER ZAMAN mağazadan gelir — tasarım sabit fiyat YAZMAZ, placeholder kullanır.)

**Hedef:**
- Üstte değer cümlesi + 3 kolonlu DÜRÜST karşılaştırma tablosu (Free dahil; Free sütunu küçümseme dili olmadan). Satırlar (gerçek entitlement'lar): 5 domain temel takip ✓✓✓ · Hızlı ekleme ✓✓✓ · Haftalık özet ✓✓✓ · 5 aktif rutin ✓ / sınırsız ✓✓ · Cihaz-içi AI günlük analizi –✓✓ · Alanlar-arası korelasyon –✓✓ · HealthKit/Health Connect –✓✓ · Aylık özet –✓✓ · Sesli Z-Raporu ––✓ · Gelişmiş analitik ––✓ · Şifreli bulut sync+yedek ––✓ · Veri dışa aktarımı ––✓
- **Trial zaman çizelgesi görseli** (Finch pattern; trial mağazada tanımlıysa gösterilir): Bugün → 12. gün "hatırlatma" → 14. gün "ücretlendirme başlar" — tarihli, dürüst.
- Restore + Terms + Privacy linkleri ve otomatik yenileme açıklaması korunur. "Free ile devam et" eşit görünürlükte çıkış. Ürün yüklenemezse fiyat alanı "—" + Retry (mevcut davranış).

**İstenen çıktı:** Paywall tek ekran (kompakt + scroll durumu), tablo komponenti, trial-timeline komponenti, durum varyantları (trial'lı ürün / trial'sız / ürün yüklenemedi), TR/EN copy.

---

## BRIEF D — Twin Görselleştirme (Faz 3 moat arkı — büyük)

**Problem/Fırsat:** Finch'in kurucu içgörüsü: "İnsanlar kendine bakmaz ama başka bir şeye bakar." LifeOS'un cihaz-içi "beyni" şu an görünmez bir veritabanı; veri girişi "form doldurma" gibi hissettiriyor. Hedef: beyne duygusal-görsel bir vekil vermek — ama PET DEĞİL (çocuksu olmayan, yetişkin-ciddiyetinde): **senin ikizin** — besledikçe netleşen/canlanan, ihmal edilince ASLA suçlamayan, soyut-organik bir varlık.

**Kavramsal yön (öneri; alternatif öner):** Mürekkep-lekesi / nefes alan organik form metaforu — Claude Design V2'nin "akıllı defter" diline uyar. Veri geldikçe: form belirginleşir, domain renklerinden iplikler dokunur (sage/amber/slate/plum/ocean), yeni korelasyon bulununca iki iplik birbirine sarılır. Veri yokken: form yumuşakça soluklaşır (üzülmez, cezalandırmaz — Habitica anti-pattern'i).

**Yüzeyler:** (1) Today hero'da mini-twin (durumu tek bakışta), (2) Brain ekranında tam-twin + dokununca "bugün ne öğrendim" balonları, (3) home-screen widget'ta statik twin anlık görüntüsü, (4) onboarding 4. ekranda doğum anı.

**Sert kısıtlar:** Lottie/rive eklenebilir ama hafif kalmalı; bilimsellik korunur (twin konuşursa korelasyon ≠ nedensellik dili); 10 dil; göz/yüz antropomorfizmi YOK (uncanny + çocuksu riski).

**İstenen çıktı:** 3-5 görsel konsept yönü → seçilen yönün durum makinesi (boş/az veri/zengin veri/yeni-içgörü anı/uzun ihmal), 4 yüzey için kompozisyonlar, animasyon spec'i (Flutter'da CustomPainter/rive ile uygulanabilir düzeyde), TR/EN mikrocopy seti.

---

## BRIEF E — Home-Screen Widget'ları (iOS WidgetKit + Android Glance)

**Hedef:** Kategori standardı eksik parçamız. İlke (rakip dersi): widget LİSTE değil DUYGU gösterir — Finch widget'ı kuşu gösteriyor, biz twin'i göstereceğiz.

**Widget seti:**
1. **Small (iOS) / 2×2 (Android):** mini-twin durumu + bugünkü tamamlanma oranı (ör. 2/3 nokta) — tap → Today.
2. **Medium / 4×2:** twin + sıradaki rutin adı + tek-tap tamamlama butonu (iOS interactive widget / Android action) + streak rozeti.
3. **Lock screen (iOS) / pill:** sadece bugün kalan rutin sayısı.

**Sert kısıtlar:** Veri widget'a App Group/SharedPreferences köprüsüyle gider — SADECE gösterilen alanlar (rutin adı, sayaç, twin durumu); sağlık değerleri widget'a YAZILMAZ (kilitli ekranda görünür olur — gizlilik). Light tema; sistem widget arkaplan kurallarına uyum.

**İstenen çıktı:** 3 widget'ın boş/dolu/tamamlanmış-gün durum tasarımları, redaksiyon kuralları (uzun rutin adı), iOS+Android boyut varyantları, TR/EN copy. (Native implementasyon ayrı iş — Xcode target gerektirir; tasarım onayından sonra kodlanacak.)
