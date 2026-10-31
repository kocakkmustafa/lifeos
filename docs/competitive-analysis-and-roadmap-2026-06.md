# LifeOS — Rakip Analizi, Gap Analizi ve Rekabete Hazırlık Yol Haritası

**Tarih:** 2026-06-11 · **Kapsam:** develop branch (v1.5.0+15) · **Yöntem:** 2 kod denetimi (ürün/UX envanteri + güvenlik/compliance) + 3 web araştırması (gamified rakipler, tracker/QS rakipleri, 2025-26 store politikaları), kritik bulgular kodda elle doğrulandı.

---

## 1. Yönetici Özeti

**Tez:** LifeOS'un mimarisi (on-device AI + SQLCipher + 5 domain + cross-domain korelasyon) kategoride **kimsede olmayan** bir paket. Sorun teknoloji değil; sorun (a) ilk 60 saniyenin değer göstermemesi, (b) duygusal/yapışkan katmanın eksikliği, (c) bu rakipsiz gizlilik hikâyesinin hiçbir yerde anlatılmaması. Rakiplerin hiçbiri teknik olarak bizden iyi değil; hepsi **ilk dakika ve günlük döngü tasarımında** bizden iyi.

**5 ana bulgu:**

1. **Kategori kazananları "ilk 60 saniye"yi kazanıyor.** Finch 15. saniyede pet doğurtuyor ve $30-40M ARR'a VC'siz ulaştı; Daylio 2 dokunuşluk loglamayla 20M+ kullanıcıda. LifeOS onboarding'i 5 adım + 5 domain akışı = değer göstermeden veri istiyor. **En yüksek kaldıraçlı tek iş: onboarding'i yeniden tasarlamak.**
2. **"Korelasyon göster" ürün değil; "değişim yaptır" ürün.** Exist.io 12 yılda ~1.000 abonede kaldı (saf korelasyon); Gyroscope ancak AI koça pivot edince fiyat alabildi. Bizim Brain çıktıları her zaman bir eyleme (rutin önerisi, program ayarı, haftalık deney) inmeli — altyapısı (programs + evolver + AI letter) zaten bizde var.
3. **Cezalandırma bilimsel olarak geri tepiyor; bizim recovery-aware streak doğru tasarım ama pazarlanmıyor.** Habitica'nın ceza modeli akademik çalışmada 45/45 katılımcıda negatif etki üretti; Finch'in affedici modeli kategori şampiyonu. Bizdeki plannedRest/sick streak sınıflandırması rakip-üstü — onboarding ve store metinlerinde anlatılmalı.
4. **On-device AI 2027'de hijyen faktörü olacak; farklılaştırıcı modelin yeri değil, grafın bütünlüğü.** Stoic ve Structured zaten Apple Foundation Models'la cihaz-üstü AI'da. Kalıcı konum: **"hayatının tamamını gören tek AI — ve hiçbir şey cihazından çıkmıyor."** Apple/Google bu yüzeyi asla birleştiremez (Health verisini harcama verinle birleştirmeyecekler).
5. **Store tarafında öldürücü risk kalmadı, ama 6 P0 düzeltme var** (yaş derecelendirme anketi, Play medical disclaimer, paywall fallback fiyatları, model indirme onayı, data-safety senkronu, CFBundleLocalizations). Denetimdeki iki "kritik" bulgu yanlış alarm çıktı (.env git'te değil; Supabase token şifreli saklanıyor).

**Kazanma planı tek cümlede:** Faz 0'da red-proof yap → Faz 1'de ilk-7-gün deneyimini Finch/Daylio seviyesine getir → Faz 2'de widget+rapor+platform yerlisi özelliklerle parite → Faz 3'te twin görselleştirme + sosyal tanıklık ile moat.

---

## 2. LifeOS Bugün: Ne Durumdayız

### Zaten iyi yaptıklarımız (korunacak güçler)

| Alan | Durum | Not |
|---|---|---|
| Gizlilik mimarisi | ✅ Sınıf birincisi | SQLCipher + Hive AES-256 + flutter_secure_storage; Supabase auth token `SecureLocalStorage` ile şifreli (doğrulandı `lib/core/services/supabase_service.dart:26`); Sentry `sendDefaultPii:false` + user=null |
| On-device AI kapsamı | 🟡 Kodda var, production'da kısmen | **Düzeltme 2026-10-31 (develop `e15b62c3`):** cross-domain korelasyon deterministik Pearson ve çalışıyor; Z-Rapor online AI (gateway) arkasında. Cihaz-içi Gemma/GraphRAG production'da stub (`local_ai_service.dart:139-141`). Haftalık mektup deterministik şablon, AI değil. Mentor persona ve AI memory ekranları hiçbir prompt'a bağlı değil. Ayrıntı `docs/design/anlati-envanter.md` |
| Domain genişliği | ✅ Rakipsiz | Health+Finance+Education+Life+Vehicle tek yerde; kategoride venture-ölçekli eşdeğer yok |
| Streak felsefesi | ✅ Doğru tasarım | Recovery-aware (active/plannedRest/sick/injured) — Habitica'nın kanıtlı hatasından kaçınıyor |
| Quick-add hızı | ✅ İyi | Su/kilo 1-2 tap; rutin tamamlama 2-3 tap; pinned tracker'lar |
| Bildirimler | ✅ Gerçek | `AwesomeRoutineNotificationService` DI'da bağlı (doğrulandı; dosya başındaki "NoOp ships in 1.1.1" yorumu bayat — temizlenmeli) |
| i18n | ✅ 10 dil | ~2.4k key simetrik; native review eksik (bilinen iş) |
| Compliance temeli | ✅ Büyük ölçüde | In-app hesap silme + edge function; paywall'da Restore + Terms + Privacy linkleri; Health Connect rationale activity; READ_MEDIA_IMAGES kaldırılmış (politika gereğiydi, doğru hamle); PrivacyInfo.xcprivacy mevcut |
| Bilimsel zemin | ✅ Farklılaştırıcı | 45 cited template + evidence library + formül kaynakları — Apple 1.4.1'in "metodolojini açıkla" şartına hazır altyapı |

### Zayıf noktalar (özet — detay §5)

- Onboarding 5 adım + 5 domain akışı; aha-moment yok; gizlilik hikâyesi anlatılmıyor.
- Kutlama/duygu katmanı yok (animasyon, ses, maskot/karakter, rozet — hiçbiri).
- Widget yok, Watch yok, dark mode yok.
- Today ekranı 8+ blok (greeting, AI, mood, cycle, rutinler, 5 domain, quick-add, journal, Z-report CTA) — hiyerarşi boğuluyor.
- Paywall'da ürün yüklenemezse hardcoded $8.90/$17.90 gösteriliyor (`paywall_screen.dart:325-326`) — gerçek fiyattan saparsa 3.1.2 riski.
- Brain cold-start: boş insights ekranı "ne loglarsam ne göreceğim"i söylemiyor; model indirme boyut/wifi onayı belirsiz.

---

## 3. Rakip Analizi

### 3.1 Pazar haritası

| Uygulama | Konum | Fiyat (US) | Ölçek | En güçlü yanı | En büyük zaafı |
|---|---|---|---|---|---|
| **Finch** | Self-care pet | $9.99/ay, $69.99/yıl | ~$30-40M ARR, VC'siz, 4.95★ | Duygusal bağ + affedicilik | Fiyat şikâyeti, kalabalık UI |
| **Daylio** | Mood/micro-journal | $35.99/yıl | 20M+ kullanıcı | 2-tap loglama, privacy-default | Eski tasarım, Watch yok |
| **Fabulous** | Bilimsel rutin koçu | $39.99-79.99/yıl + $250 lifetime | Düşüşte (~$90k/ay) | Ritüel/journey tasarımı | Değer-öncesi paywall, 1.3★ Trustpilot faturalama |
| **Habitica** | RPG habit | $47.99/yıl | 4.5M kayıt, ~$30k/ay | Sosyal parti baskısı | Ceza mekaniği (akademik olarak zararlı) |
| **Forest** | Odak gamification | Free+Plus (2025 pivotu) | 60M+ indirme | Tek mekanik mükemmelliği | Düşük ARPU |
| **Me+** | ADHD rutin planner | $39.99-69.99/yıl | 10M+ indirme | Şablonlu hızlı başlangıç | Sürpriz ücret şikâyetleri (güven 33.7/100) |
| **Streaks** | Apple-tasarım habit | **$5.99 one-time** | Küçük ama 10 yıldır kârlı | Widget/Watch/HealthKit otomasyonu, ADA | Kapsam dar (bilinçli) |
| **Structured** | Timeline planner | $29.99/yıl, $99.99 lifetime | 1.5M aktif, Editors' Choice | Görsel metafor + on-device AI parçalama | — |
| **Bearable** | Semptom×faktör | ~$39.99/yıl | 900k kullanıcı | Güvenli korelasyon dili, niş topluluk sevgisi | Watch yok |
| **Exist.io** | QS aggregator | $62.90/yıl | ~1.000 abone (12 yılda) | Cross-domain korelasyon öncüsü | Eylem katmanı yok → büyüyemedi |
| **Welltory / Gyroscope** | Premium sağlık verisi | $99/yıl / $30+/ay | Orta | Veri derinliği | Agresif paywall → marka hasarı; koça pivot zorunluluğu |

### 3.2 Rakiplerin doğru yaptıkları ve YÖNTEMLERİ (kullanım kolaylığını nasıl sağlıyorlar)

1. **İlk 60 saniyede canlı bir an.** Finch pet'i 15. saniyede doğuyor; kişisel veri istemeden ÖNCE duygusal sahiplik kuruluyor ("Not About You" tekniği: önce kuşu kişiselleştir, kendini değil). Quiz var ama karar yükü düşük (22 ekranın sadece 11'i karar istiyor — hazır seçenekler, serbest yazı yok).
2. **Ana eylem ≤2 dokunuş.** Daylio: bildirimden direkt giriş ekranı → emoji seç → ikon seç → bitti; not/foto opsiyonel ve akışı bloklamıyor. "Boş sayfa" hiç yok. Streaks: HealthKit görevleri **otomatik tamamlanıyor** — takip işi takip gibi hissettirmiyor.
3. **Asla boş başlatmama.** Finch kolay hedefleri otomatik dolduruyor; Me+ quiz'den hazır rutin kuruyor ("Better Sleep Routine"); Habitica'nın çıplak başlangıcı = dik öğrenme eğrisi şikâyetlerinin kaynağı.
4. **Affedici streak.** Finch: streak opsiyonel + 4 yoğunluk seviyesi + kazanılan tamir hakkı + Pause Mode + pet asla üzülmez. Habitica'nın HP-ceza modeli IJHCS çalışmasında tüm katılımcılarda negatif etki üretti — kanıt netleşmiş durumda.
5. **Değerden SONRA paywall.** Finch: quiz değer gösterdikten sonra ~02:35'te soft paywall + şeffaf deneme zaman çizelgesi ("deneme şu gün biter" görseli) → 4.95★. Fabulous/Me+: değer öncesi agresif paywall + exit-intent indirim sayacı → kısa vadeli dönüşüm, uzun vadede 1.3★ Trustpilot ve "predatory" şikâyetleri.
6. **Bakımı dışsallaştırma.** Finch kurucu içgörüsü: "İnsanlar kendine bakmaz ama başka bir şeye bakar." Forest'ın ağacı aynı prensip. Veri girişi "form doldurma" değil "besleme" olarak çerçeveleniyor.
7. **Tek görsel metafor.** Streaks (kartlar), Structured (dikey timeline), Forest (ağaç) — özellik listesi değil metafor satıyorlar; Apple featuring'i (ADA, Editors' Choice) bu netliğe geliyor ve pazarlama bütçesinin yerini tutuyor.
8. **Güvenli korelasyon dili (Bearable playbook).** "İlişkili görünüyor" kalıbı, asla nedensellik; min-veri eşiği şeffaf ("faktörlü 3 gün + faktörsüz 3 gün, 30 gün önerilir"); 1-7 gün gecikmeli etki pencereleri; her kartta "korelasyon ≠ nedensellik" mikrocopy; deneyler "eğlenceli alışkanlık testi" çerçevesinde. Hem kullanıcı güveni hem Apple 1.4.1 çözümü.
9. **AI'ı kişisel hafızaya bağlama.** Rosebud'un değer kanıtı: AI geçmiş girişlerine referans verince "biriyle konuşuyormuş gibi" deniyor; jenerik övgü gimmick sayılıyor. Stoic on-device Foundation Models'a geçti ve Apple'ın resmi vitrin örneği oldu — "private AI journaling" mainstream'leşti.
10. **Bildirim karakterin sesinden + widget'ta duygu.** Finch check-in'leri kuşun ağzından (suçlamasız); widget liste değil kuşu gösteriyor. Me+ lock-screen widget kullanıyor.

### 3.3 Rakiplerin zaafları = bizim saldırı alanlarımız

- **Güven krizi:** Fabulous/Me+/Welltory'nin en büyük şikâyet hacmi faturalama/sürpriz ücret. → Bizim "dürüst free tier + şeffaf trial + verin cihazından çıkmaz" konumumuz doğrudan bu yaraya basmalı.
- **Tek-domain darlık:** Finch self-care'de, Daylio mood'da, Structured planlamada dar. Hiçbiri sağlık×finans×rutin bağlantısı kuramıyor. → "Uykusuz günlerde %X fazla harcıyorsun" tipi insight'ı sadece biz üretebiliriz.
- **Cloud-AI maliyeti:** Rosebud token maliyeti yüzünden $107.99/yıl almak zorunda. → Bizim marjinal AI maliyetimiz sıfır; fiyat esnekliği (lifetime dahil) bizde.
- **Watch/widget ihmali:** Daylio ve Bearable'da Watch yok; Finch'te bile yok. → Orta vadede açık kapı.

### 3.4 Platform riski ve on-device AI trendi

- Apple Journal (iOS 26'da iPad+Mac'e genişledi) + Health "State of Mind" + Pixel Journal (on-device AI'lı) **yüzeysel tek-domain loglamayı bedavalaştırdı.** İndie'lerin savunulabilir alanı: cross-domain füzyon, şifreleme/veri sahipliği, derinlik (Day One'ın hayatta kalma reçetesi).
- Journaling Suggestions API tehdit değil **bedava sensör** — entegre edilebilir.
- Apple Foundation Models (~3B on-device, ücretsiz inference) ile "on-device AI" hızla beklentiye dönüşüyor. Bizim hikâye "lokal model kullanıyoruz" (mimari) değil, **"hayatının tamamını gören tek AI + hiçbir şey cihazdan çıkmaz"** (kapsam+güven) olmalı.

### 3.5 Exist.io dersi (digital-twin konumlandırması için en kritik vaka)

Exist kapanmadı ama 12 yılda ~1.000 ödeyen abonede kaldı. Kendi anketlerinin itirafı: %35 "daha derin analiz istiyorum" (korelasyon listesi hızla "bunu biliyordum"a dönüşüyor), %17 "manuel giriş zahmetli", içgörüden sonra **eylem katmanı yok** → "ilginç ama vazgeçilebilir" abonelik. Kullanımın %71'i duygu/mental sağlık — yani jenerik "her şeyi takip et" konumlandırması gerçek kullanımla örtüşmüyordu.
**Çıkarım:** Genişliği tek yakıcı derde demirle (örn. "enerjini/mood'unu ne yönetiyor: uyku × harcama × rutin"), diğer domain'ler o sorunun cevabını zenginleştiren sessiz veri kaynakları olsun. Korelasyon ham madde; ürün, değişim.

---

## 4. "Yapabiliyor muyuz? İyi mi yapıyoruz?" — Gap Matrisi

| Yetenek | Rakip standardı | LifeOS | Verdict | Aksiyon |
|---|---|---|---|---|
| İlk 60 sn değer | Finch 15 sn | 5+5 adımlı form | ❌ | Faz 1: onboarding redesign |
| ≤2 tap loglama | Daylio | Quick-add 1-2 tap ✓ | ✅ | Koru; widget'la 0-tap'a taşı |
| Otomatik tamamlama | Streaks (HealthKit) | RoutineHealthSync var | 🟡 | Kapsamı genişlet + görünür yap |
| Affedici streak | Finch pause/repair | Recovery-aware ✓ | ✅ | **Pazarla** (onboarding+SS+açıklama) |
| Hazır şablonlar | Me+ quiz→rutin | 45 cited template + 3 seed program | 🟡 | Onboarding'e bağla (quiz→otomatik kurulum) |
| Kutlama anları | Finch konfeti+haptic | Sadece haptic | ❌ | Faz 1: micro-animasyon (skip'lenebilir) |
| Maskot/duygusal vekil | Finch pet, Forest ağaç | Yok (mentor persona metinsel) | ❌ | Faz 3: twin görselleştirme (büyük ark) |
| Home widget | Hepsi (Finch/Me+/Streaks) | Yok | ❌ | Faz 2 başı (iOS+Android) |
| Watch | Streaks/Forest/Habitica | Yok | ❌ | Faz 2 sonu/Faz 3 |
| Dark mode | Kategori standardı | Yok (light sabit) | ❌ | Faz 2 (karar: Claude Design V2 light-only kararını esnet) |
| Bildirim | Karakter sesli (Finch) | Gerçek impl ✓, ton nötr | 🟡 | Persona sesiyle yaz; Android exact-alarm davranışını cihazda doğrula |
| AI insight | Yüzeysel (çoğunda yok) | Cross-domain Pearson (deterministik) + tek soru Q&A (geçmiş gönderilmez) + deterministik mektup (düzeltme 2026-10-31) | 🟡 | Cold-start eşiklerini görünür yap (Bearable: "3+3 gün") |
| AI→eylem | Structured AI parçalama | Programs+evolver+AI letter | ✅ | Insight kartlarından tek-tap "rutine çevir" |
| Güvenli tıbbi dil | Bearable playbook | "Not diagnostic" var | 🟡 | Mikrocopy standardı: her korelasyon kartına |
| Doktor PDF raporu | Exist (kanıtlı talep: %82.5) | Yok | ❌ | Faz 2: düşük maliyet, premium gerekçesi |
| Privacy hikâyesi | Daylio default'ta anlatıyor | Mimari var, anlatı yok | 🟡 | Onboarding ekran 1 + SS2 + açıklama ilk paragraf |
| Sosyal | Finch goal-buddies | Yok | ❌ | Faz 3 (witness modeli; ceza ortaklığı ASLA) |
| Free tier dürüstlüğü | Finch/Habitica cömert | 5 tracker + temel akış | 🟡 | Free'de tam loop çalışsın; premium = derinlik |
| Lifetime/one-time | Structured $99.99, Fabulous $250 | Yok | ❌ | Faz 2: lifetime çapası (on-device AI = sıfır marjinal maliyet) |
| i18n | Çoğu 5-6 dil | 10 dil | ✅ | Native review (bilinen iş) + locale-bazlı ASO |

**Net cevap:** Teknik olarak yapamadığımız hiçbir şey yok. Eksiklerin tamamı ürün/deneyim katmanında ve hepsi mevcut mimari üzerine inşa edilebilir.

---

## 5. UI/UX Değerlendirmesi ve Claude Design Adayları

### Sorunlu akışlar (önem sırasıyla)

1. **Onboarding (P0 — Claude Design adayı #1).** 5 adım (biometrics→health→motion→recharge→north star) + 5 domain alt-akışı; medical disclaimer en başta soğuk bir kapı; aha-moment yok. Hedef akış: ekran 1'de gizlilik vaadi ("verin cihazından çıkmaz") → 3-4 hafif soru (hazır kartlar, yazı yok) → quiz'den **otomatik ilk rutin + 1 hazır içgörü vaadi** kurulumu → 60. saniyede "ilk şeyini logla, twin'in öğrenmeye başladı" anı → kalan her şey deferred ("Finish later" banner zaten var, ana yol bu olmalı). Medical disclaimer'ı tek net cümle + ilerlemeyi kesmeyen onay olarak yedir.
2. **Today ekranı (P1 — Claude Design adayı #2).** 8+ blok tek scroll'da: hiyerarşi yok, "bugün ne yapmalıyım" 3 saniyede okunamıyor. Hedef: üstte tek "şimdi yapılacak" kartı (rutin/check-in), altında 5 domain özetinin tek satıra inmiş hâli, Z-report CTA'sı akşam saatlerinde contextual görünsün.
3. **Paywall (P1 — Claude Design adayı #3).** Pro default seçili (dark-pattern algısı riski), free tier'ın ne içerdiği belirsiz, fallback hardcoded fiyat. Hedef: 3 kolonlu dürüst karşılaştırma tablosu, fiyat her zaman store product'tan, trial zaman çizelgesi görseli (Finch pattern), "Free ile devam et" görünür çıkış.
4. **Empty state'ler (P2 — Claude Design adayı #4).** Düz metin; yönlendirme yok. Brain insights boş ekranı "2 hafta mood+uyku logla, ilk örüntün burada belirecek" + şablon kısayolu vermeli. Mood history boş durumda sonsuz spinner var — StateView.empty fallback eklenecek.
5. **Celebration dili (P2).** Tamamlamada konfeti/spring animasyonu + haptic + (opsiyonel) ses; uzun kutlamalar skip'lenebilir. Accent (terracotta) her CTA'da kullanılıyor — destructive aksiyonlar kırmızıya, ikincil aksiyonlar nötre ayrılmalı.
6. **Settings (P2).** 18 düz satır → gruplu/expandable bölümler. Diagnostics kullanıcıdan gizlenmeli (5-tap gesture veya debug-only).

### Korunacak tasarım kararları
Sade/sakin estetik (wellness'ta açık temalar dönüşümde iyi performans veriyor), recovery-aware streak UI'ı (42-gün heatmap), quick-add sheet, template player.

---

## 6. Store Compliance — Red-Proof Checklist

### Doğrulama notu (denetim yanlış alarmları — vakit kaybetme)
- ✅ `.env` git'e **hiç girmemiş** (ls-files'ta yok, history temiz; sadece lokal). Tek iş: build sırasında dart-define ile gömülen HF token'ın binary'de kalıp kalmadığını bir kez kontrol et.
- ✅ Supabase auth token `SecureLocalStorage` ile şifreli — plaintext değil.
- ✅ **Sign in with Apple ZORUNLU DEĞİL:** Guideline 4.8 yalnızca 3. taraf/sosyal login (Google/Facebook) sunan app'lere uygulanır; bizde sadece email/password var. (İleride Google Sign-In eklenirse zorunlu olur.)
- ✅ Bildirimler gerçek (AwesomeRoutineNotificationService bağlı). Dosya başındaki bayat "NoOp" yorumu temizlenmeli ki kafa karıştırmasın.

### 🔴 Apple P0 (submit öncesi)
1. **Yaş derecelendirme anketi (deadline 31 Oca 2026 GEÇTİ):** ASC > App Information > Age Rating'de yeni sorular ("medical or wellness topics" + AI chatbot içerik soruları) yanıtsızsa update submit edilemez. Muhtemel sonuç 13+/16+ — kabul et, değiştirmeye çalışma.
2. **IAP'leri version sayfasından UI ile bağla** (geçmiş reddin kök nedeni — API-only submit yetmiyor) + Review Notes şablonu: "login'siz tam kullanım; paywall'a Settings>Plans'tan ulaşılır; AI özellikleri opsiyonel ~XGB model indirir, indirmeden tüm diğer özellikler çalışır; test için: …".
3. **Paywall fiyat denetimi (3.1.2):** Hardcoded $8.90/$17.90 fallback'i kaldır (`paywall_screen.dart:325-326`) — ürün yüklenmeden CTA gösterme (loading state); fiyat daima `productDetails.price`'tan. Yıllık plan eklenirse toplam yenileme tutarı en baskın öğe olmalı.
4. **Gemma indirme akışı (4.2.3(ii)):** boyut bildirimi + onay + cellular uyarısı; modelsiz app tam fonksiyonel (zaten öyle — Review Notes'ta açıkça yaz).
5. **Cloud Gemini kararı (5.1.2(i), Kasım 2025 güncellemesi):** "Üçüncü taraf AI'ya veri gönderimi öncesi açık izin + nereye gittiğinin beyanı" zorunlu. Şu an `GEMINI_API_KEY` boş (cloud yol fiilen kapalı). **En temiz çözüm: bu sürümde Gemini'yi build'den tamamen çıkar** ("100% on-device" hikâyesini de güçlendirir); ileride açılacaksa ayrı explicit consent ekranıyla.
6. **Export compliance:** SQLCipher varken `ITSAppUsesNonExemptEncryption=false` savunulabilir değil → YES + "standard algorithms" yolu + Fransa beyanını ASC'den yükle (veya ilk launch'ta Fransa'yı territory'den çıkar).
7. **CFBundleLocalizations:** 10 dili Info.plist'e ekle (1 dakikalık iş; store'da dil listesi görünürlüğü).

### 🔴 Google Play P0
1. **Açıklamanın İLK paragrafına** "This app is not a medical device and does not diagnose, treat, cure, or prevent any condition" — **10 dilde** (Oca 2026 health enforcement'ı update reddi veriyor).
2. **Data safety formu senkronu:** Sentry (crash+diagnostics — DSN şu an boş olsa bile build'e girecekse beyan), Supabase (email + tracker verisi; sync opt-in işaretle), Gemini (çıkarıldıysa beyan gerekmez). Privacy policy ↔ form ↔ gerçek trafik birebir örtüşmeli.
3. **Web tabanlı hesap/veri silme sayfası:** app içi silme yetmiyor; `lifeos-legal.vercel.app/delete-account` türü basit bir sayfa + Play Console'a linki.
4. **Health Connect izin gerekçeleri:** her veri tipi → kullanıcıya görünen spesifik özellik cümlesi; kullanılmayan veri tipi manifest'te kalmasın ("excessive data access" gerçek red mesajı).
5. **Kapalı test:** 12 tester / 14 gün kesintisiz (15 tester buffer'ımız doğru); "üretime başvur" formunda spesifik feedback örnekleri + yapılan değişiklikler (PR geçmişi malzeme dolu).
6. **Manifest doğrulaması:** USE_EXACT_ALARM yok ✓ (app manifest'inde exact-alarm izni yok; awesome_notifications'ın merged-manifest'e ne kattığını `aapt dump permissions` ile bir kez doğrula + Android 14+ cihazda zamanlanmış bildirimin gerçekten geldiğini test et). FGS declaration "yok" olarak işaretle.

### 🟡 Orta öncelik
- Privacy Nutrition Label: Health & Fitness "Linked to you" beyanı sync senaryosu için.
- DSA trader status (EU yayını için adres/telefon doğrulaması — kişisel adres EU store'da görünür olur; sanal ofis değerlendir).
- HealthKit verisinin Sentry breadcrumb'larına sızmadığını bir kez kontrol et.
- Review prompt: `in_app_review` henüz yok → Faz 1'de pozitif anlara bağlı ekle (politika-uyumlu: ön-soru sormadan).

---

## 7. Yol Haritası

### Faz 0 — Red-Proof + Temizlik (1-2 hafta) → hedef: store'lara güvenle çıkmak
| # | İş | Gerekçe |
|---|---|---|
| 0.1 | §6'daki Apple P0 1-7 + Play P0 1-6 | Red riskini kapatır |
| 0.2 | Gemini'yi build'den çıkar (karar) | 5.1.2(i) + "100% on-device" hikâyesi |
| 0.3 | Paywall fallback fiyat fix + loading state | 3.1.2 |
| 0.4 | Bayat NoOp yorumu + InsightsPage (legacy) temizliği | Kod hijyeni, vizyon ("ölü kod yok") |
| 0.5 | Mood history boş durumda spinner→empty state | Görünür bug |
| 0.6 | Android 14+ gerçek cihazda bildirim smoke test | "Reminder set ama gelmiyor" riskini sıfırla |

### Faz 1 — İlk 7 Gün Deneyimi (2-4 hafta) → hedef: aktivasyon + trial dönüşümü
| # | İş | Kanıt/Gerekçe |
|---|---|---|
| 1.1 | **Onboarding redesign** (Claude Design arkı): privacy-first açılış, ≤90 sn, quiz→otomatik şablon kurulumu, aha = ilk log + "twin öğrenmeye başladı" | Finch 15 sn pet; trial'ların %80-90'ı Day-0'da başlıyor, iptallerin %55'i Day-0 → ilk 60 dk her şey |
| 1.2 | Today ekranı hiyerarşi sadeleştirme (Claude Design) | 8 blok → "şimdi ne yapmalı" netliği |
| 1.3 | Celebration micro-animasyonlar + haptic standardı (skip'lenebilir) | Tamamlama dopamini; Finch/Streaks |
| 1.4 | Empty state'lere eşik + yönlendirme ("3+3 gün → ilk örüntü") | Bearable playbook; brain cold-start |
| 1.5 | Korelasyon kartlarına güvenli-dil mikrocopy standardı | 1.4.1 + güven |
| 1.6 | 14 gün trial + şeffaf zaman çizelgesi; paywall karşılaştırma tablosu | 17-32 gün trial %42.5 vs ≤4 gün %25.5 conversion; H&F kategori medyanı %39.9 |
| 1.7 | Review prompt (7-gün streak / program mezuniyeti sonrası) | 365 günde 3 hak; pozitif an kuralı |
| 1.8 | Bildirim metinlerini mentor persona sesiyle yaz | Finch pattern |

### Faz 2 — Platform Yerlisi + Parite (4-8 hafta) → hedef: retention + featuring
| # | İş | Gerekçe |
|---|---|---|
| 2.1 | **iOS WidgetKit + Android widget**: twin durumu + tek-tap log | Kategori standardı; "0-tap" loglama |
| 2.2 | **Doktor/terapist PDF raporu** (seçili domain+aralık) | Exist anketi: %82.5 talep; premium gerekçesi; dört kazanım tek özellikte |
| 2.3 | Dark mode | Kategori beklentisi (design system kararını gerektirir) |
| 2.4 | Lifetime fiyat çapası + yıllık plan hero | On-device AI = sıfır marjinal maliyet → Structured/$99.99 modeli bizde daha savunulabilir; yıllık renewal %83.4 |
| 2.5 | Insight kartından tek-tap "rutine/programa çevir" | Exist dersi: korelasyon→eylem |
| 2.6 | HealthKit/Health Connect otomatik rutin tamamlamayı genişlet + görünür yap | Streaks pattern |
| 2.7 | In-app events (aylık ritim: "21-day reset" vb.) + ASO iterasyonu | Arama görünürlüğü |
| 2.8 | Apple Watch (tek-tap log + complication) — kapasiteye göre | Daylio/Bearable/Finch'te yok → açık kapı |

### Faz 3 — Moat (sürekli) → hedef: kategoride kopyalanamaz konum
| # | İş | Gerekçe |
|---|---|---|
| 3.1 | **Twin görselleştirme** (Claude Design büyük arkı): brain'e duygusal-görsel vekil — "beslenen, öğrenen, büyüyen" bir varlık; pet değil, "senin ikizin" | Finch'in kurucu içgörüsü × bizim digital-twin vizyonu; veri girişini "besleme"ye çevirir |
| 3.2 | Sosyal: witness/goal-buddy (feed yok, rekabet yok, ceza yok) | Finch modeli kanıtlı; Habitica modeli kanıtlı zararlı |
| 3.3 | Apple Foundation Models entegrasyonu/duyurusu: "ilk cross-domain on-device yaşam ikizi" hikâyesiyle featuring başvurusu | Stoic/Structured vitrin oldu; bizim hikâye daha güçlü |
| 3.4 | Journaling Suggestions API'ı sensör olarak entegre et | Platform tehdidini tedarikçiye çevir |
| 3.5 | PPP fiyat genişletme (TR+BR+IN+MX, 8-12 pazar) | +%20-50 uluslararası gelir |

---

## 8. Monetizasyon & Launch Playbook (özet kararlar)

- **Fiyat:** $8.99/$15.99 bandı ABD/EU için savunulabilir (yüksek fiyat düşükten 2x iyi konvert ediyor — RevenueCat 2026). TR: Plus ₺99-129/ay, Pro ₺199-229/ay bandı (US'in ~0.29x'i); kur volatilitesi nedeniyle ayda bir gözden geçir. Yıllık planı hero yap (H&F'te satışların %68'i yıllık), lifetime çapası ekle.
- **Paywall stratejisi:** Soft-gated onboarding paywall (kapatılabilir) — hard paywall %10.7 vs freemium %2.1 konversiyona karşılık bizim "dürüst free tier" vizyonumuzla orta yol. Free'de tam loop çalışsın; premium derinlik (Brain Q&A, Z-report, sınırsız tracker, PDF rapor, export).
- **AI uyarısı:** AI-özellikli app'ler yıl-1'de %41 daha yüksek gelir AMA %36 kötü 12-ay retention — AI'ı novelty değil haftalık ritüele göm (AI mektubu + program evolver zaten doğru tasarım).
- **Soft launch:** Faz 1 = Türkiye (ana dil, ucuz feedback, editorial şansı) + Kanada/Avustralya (EN conversion verisi), 4-8 hafta → Faz 2 global. iOS'ta ilk sürümü manuel release + Sentry'de ilk saatleri izle. Play'de staged rollout %'li.
- **ASO:** Title "LifeOS: Habit & Life Tracker" kalıbı; SS1 = streak/ilerleme + SPESİFİK SAYI; SS2 = "On-device AI — your data never leaves your phone" (kategoride az kullanılan güçlü açı); SS caption'larına keyword (Haziran 2025'ten beri iOS aramada indeksleniyor); 10 dilde ayrı keyword araştırması ("alışkanlık takibi" TR'de düşük rekabet).
- **Play istemsiz churn:** iptallerin %31'i billing failure → grace period + account hold açık tut.

---

## 9. Seçili Kaynaklar

- RevenueCat State of Subscription Apps 2025/2026 — revenuecat.com/state-of-subscription-apps
- Apple Review Guidelines (Kasım 2025 güncellemesi: 5.1.2(i) third-party AI consent) — developer.apple.com/app-store/review/guidelines + developer.apple.com/news/?id=ey6d8onl
- Apple yaş derecelendirme reformu — developer.apple.com/news/?id=ks775ehf
- Play Health Apps 2026 — support.google.com/googleplay/android-developer/answer/16679511
- Play kapalı test kuralları (12 tester/14 gün) — support.google.com/googleplay/android-developer/answer/14151465
- Finch analizleri — blog.sparrowapps.io ($30-40M ARR), retention.blog/p/life-of-a-birb, help.finchcare.com (streak/pause)
- Habitica ceza mekaniği akademik bulgu — sciencedirect.com/science/article/abs/pii/S1071581918305135
- Exist.io anketi/post-mortem sinyalleri — exist.io/blog/exist-survey-2025
- Bearable korelasyon metodu — bearable.app/support/howto/how-to-find-correlations
- Apple Foundation Models + Stoic vitrin — apple.com/newsroom/2025/09 (Foundation Models lansmanı)
- Fiyat lokalizasyonu — mirava.io/blog/app-pricing-guide-turkey, revenuecat.com/blog/growth/price-localization-for-apps

*(Ajan raporlarındaki tam URL listeleri session transkriptinde; buraya karar-değiştiren kaynaklar alındı.)*
