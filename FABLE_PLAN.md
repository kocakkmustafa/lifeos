# LifeOS — Production-Ready Yol Haritası (FABLE_PLAN)

> Tarihsel; güncel değil (2026-07 planı; Gemma, Plus/Pro ve develop dalı artık geçerli değil).

> Üreten: Fable (claude-fable-5) · Tarih: 2026-07-08 · **Rev.2: 2026-07-09** (4 yeni araştırma akışı — sondaki "REV.2 EKİ" bölümüne bak)
> Yöntem: Obsidian hedef/durum notları + geçmiş denetim arşivi + salt-okunur kod keşfi (6 paralel denetim ajanı: route envanteri, mock avcısı, tasarım tutarlılığı, i18n, sağlık/mağaza uyumu, test kapsamı; ~945k token inceleme).
> Kapsam: Bu belge PLAN'dır — bu oturumda hiçbir kod değiştirilmedi. Uygulama ayrı oturum(lar)da, faz faz.

---

## 0. Yönetici Özeti

- **iOS canlı** (1.5.0 build 18, READY_FOR_SALE; Plus+Pro APPROVED). Mağaza tarafında kalan tek iş **Android production** ve o da büyük ölçüde operasyonel (kod değil).
- **İyi haber:** Geçmişte tekrar tekrar kaçan "detay ekranı mock" hastalığı büyük ölçüde tedavi edilmiş — bu keşifte 15 kritik ekran tek tek doğrulandı ve TEMİZ (EmptyState/gerçek repo).
- **Kötü haber:** Aynı hastalığın **2 yeni vakası** bulundu: (1) `systemStrainProvider` 6 sabit biyometrik değerle skor üretiyor ve bu, ücretli `advancedAnalytics` özelliğinin insight'larına + Unified Health Index motoruna karışıyor; (2) `/health/connect` ekranı **tamamen sahte** bir entegrasyon ekranı (izinler 300ms sahte gecikmeyle hep "verildi", sync hiçbir şey yapmıyor) ve Sağlık ekranının "..." menüsünden **gerçekten erişilebilir**.
- **Kök hastalık üç başlı:** ikiz/legacy kod yolları (gerçek + sahte versiyon yan yana yaşıyor), route-yüzeyinin gezinme-yüzeyinden %27 büyük olması (37 orphan route) ve CI'da hiçbir "dürüstlük kapısı" olmaması (0 golden test, 24/37 feature'da 0 test — mock regresyonunu bugün hiçbir otomatik test yakalayamaz).
- **En yüksek kaldıraç:** Faz 2 (bağışıklık sistemi). P0 fix'ler 1-2 gün; ama Faz 2 yapılmazsa döngü tekrarlar — bu roadmap'in varlık sebebi o döngüyü kırmak.
- **Rev.2 (2026-07-09):** GTM/pazarlanabilirlik denetimi + rakip tazeleme + vaat denetimi (kod-vs-iddia) + teknoloji radarı eklendi. En kritik yeni bulgu: paywall'da satılan 3 özellik UI'dan erişilemiyor (canlı iOS'ta). Detay: dosya sonundaki REV.2 EKİ.

---

## 1. Bulgular (kanıtlı)

### A. Sürüm/Repo Hijyeni

- **A1 🔴 Canlı build 18'in kodu develop'ta DEĞİL.** Repo `fix/store-audit-2026-06-23` dalında, develop'tan 5 commit ileride (`b463d6a…c9ec94b`). App Store'daki binary bu daldan çıktı; develop'tan yapılacak herhangi bir yeni iş, shipped fix'leri regrese eder. (USER kararı bekliyordu; artık en öncelikli hijyen işi.)
- **A2** Eski fix dalları duruyor (`audit/lifeos-hardening-2026-06-17`, `fix/ui-audit-demock-2026-06-20`, `fix/finance-nav-mock-ios-2026-06-19`, `deps/flutter-core-majors`) — merge sonrası temizlik listesi.
- **A3** Untracked `ci_scripts/` dizini working tree'de — triage (commit mi, sil mi).

### B. Dürüstlük (mock/sahte veri/ölü özellik)

- **B1 🔴 P0 — `systemStrainProvider` sabit biyometri:** `lib/features/health/providers/health_providers_v2.dart:704-722` — `restingHR 62/60, HRV 55/60, weekLoad 3500/3000` hepsi hardcoded; null-guard yok. Zincir: → `uhiV2Provider` strain-modifier (skoru gerçekten değiştiriyor, `unified_health_index_engine.dart:124-126`) → `healthInsightsProvider` → `health_analytics_screen.dart:16` (**Pro ücretli özellik**, `PremiumFeature.advancedAnalytics`). Not: `/health/analytics` route'u bugün UI'dan bağlanmamış (orphan, yalnız deep-link) — yani günlük kullanıcı görmüyor; ama binary'de ücretli bir özellik fabrike veriyle duruyor ve UHI motoruna sabit veri karışıyor. Dosyanın geri kalanındaki dürüst desen ("veri yoksa null") burada uygulanmamış.
- **B2 🔴 P0 — `/health/connect` SAHTE entegrasyon ekranı:** `lib/features/health/presentation/screens/health_connect_screen.dart` — `_requestHealthPermission()` her zaman `true` döner (300ms sahte gecikme, `health` paketine hiç dokunmuyor, satır 280-291), `_triggerSync()` 2sn bekleyip hiçbir veri çekmeden "senkronladım" der (264-278), izin-reddi SnackBar'ı ölü kod. **Erişilebilir:** Sağlık ekranı "..." menüsü (`health_screen.dart:609-613`) + `health_score_detail_screen.dart:53` CTA. Oysa GERÇEK yol ayrı ve doğru çalışıyor: `HealthConnectCard` → `healthSyncProvider` → `HealthPlatformServiceImpl` (kalıcı `health_connected` Hive bayrağı, 2.5.1 fix'i sağlam). Apple 2.3.1 (doğru işlevsellik) + kullanıcı güveni riski: kullanıcı sahte ekranda "bağladım" sanıyor, veri gelmiyor.
- **B3 🟠 P1 — Vehicle özelliği fiilen ölü:** `vehicle_screen.dart` temiz (sahte Civic/Yamaha gitti) AMA `VehicleNotifier.addVehicle`'ı çağıran SIFIR yer var; `/quick-add` araç desteklemiyor; ekran `vehicleProvider`'ı watch bile etmiyor (koşulsuz `_emptyView`). Home/Today satırları vehicle verisi gösterebilir ama kullanıcının araç EKLEYEBİLECEĞİ hiçbir yol yok. "Boş-durum dürüstlüğü" sağlanmış ama özellik kilitli.
- **B4 🟡 Şeffaf eksikler (dürüst, ama envanterde):** 3 "yakında" metni (lifestyle ekleme FAB'ı → snackbar; smart_routine_builder hatırlatıcı bildirimi ×2 — rutin bildirim vizyon iddiasıyla çelişip çelişmediği doğrulanmalı) + 7 dürüst TODO (dashboard_query_service agregasyonları, growth_feed, kullanıcı yaş/cinsiyet bağlanmamış, health milestones).
- **B5 ✅ Doğrulanan temizler:** health_screen, health_engine_provider (bilinçli null), bloodwork/vitals/body-measurements, education_screen + task repo ("mock seeding removed"), life_dashboard + character/freedom/vision/project detayları, weekly, home — hepsi EmptyState/gerçek provider. Ölü buton: 0. Geçmiş de-mock savaşı TUTMUŞ.

### C. Navigasyon / Erişim

- **C1 🔴 37/138 route orphan (%27)** — UI'dan hiçbir push/go çağrısı almıyor; yalnız deep-link. Tarihsel olarak mock çürümesinin saklandığı yüzey tam da bu.
- **C2** Kopuk hub'lar: `/health/bloodwork` hub'ı erişilemezken alt-panel route'u erişilebilir; `/trackers` hub'ına hiçbir buton yok ama `/trackers/:id` erişilebilir.
- **C3** 4 domain onboarding alt-akışı (`/onboarding/{education,finance,life,health}`) tamamen orphan — kayda değer iş mantığı taşıyorlar ama V2 onboarding'den sonra hiç çağrılmıyorlar.
- **C4** Gömülü-ama-keşfedilemez özellikler: `/search`, `/monthly` (premium!), `/weekly`, `/mood`, `/archive`, `/ai-journal`, `/z-raporu`, `/today/*` hızlı-giriş ekranları (hydration/meds/finance income-expense-savings), `/education/analytics` (premium)... Kullanıcı için yok hükmünde; reviewer için deep-link'le ulaşılabilir yüzey.
- **C5** `categories_screen` hâlâ legacy 2-sekmeli `AppBottomNavBar` kullanıyor (3 yer); uygulamanın geri kalanı 4-sekmeli `LifeMainTabs` — çifte bottom-nav ailesi.
- **C6** `/medical-disclaimer` legacy route (disclaimer V2 onboarding ekran 1'e yedirilmiş; router-gate Hive bayrağıyla zorluyor — route kalıntı).
- **C7 ✅** Gerçek ölü ekran dosyası: 0 (113 ekranın 111'i route'lu; 2'si bilinçli boot/crash fallback).

### D. Tasarım Sistemi

- **D1 ✅ Çekirdek sağlam:** `LifeTokens`/`LifeType` (lib/shared/design/tokens.dart) tek-kaynak, 8px grid, light-only bilinçli. `EmptyState` atomu 37 yerde.
- **D2 🟠 3 paralel isim-alanı:** kanonik `LifeTokens` + köprü `GlassTheme` (70+ ekran referanslı, 414 satır alias) + köprü `ClaudeDesign` (onboarding). Ayrıca **2 rakip widget ailesi:** `LifeButton`/atoms (canlı, 22+ kullanım) vs eski `GlassButton`/`GlassCard` (hâlâ 7 kullanım: user_profile, bloodwork_entry, marker_detail). Migrasyon yarım.
- **D3 🔴 Domain-renk ÇELİŞKİSİ (semantik bug):** `routines_list_screen.dart:461-473` health=kırmızımsı `0xFFB85C5C`, finance=sage gösteriyor; kanonik harita (tokens.dart:41-45) health=sage, finance=amber. Kullanıcı aynı "Sağlık" kavramını iki ekranda iki farklı renkte görüyor. Aynı dosyada 489-501 modül etiketleri hardcoded Türkçe — aynı dosyanın 46-59. satırlarında l10n key'leri ZATEN VAR.
- **D4 🔴 En kötü ekran `backup_restore_screen.dart` (1/5):** ham Scaffold/AppBar/Material Card (LifePageScaffold/atoms yok); satır 228'de **terk edilmiş WCAG-fail eski inkTertiary değeri** hardcoded; satır 255'te accent'in token'sız kopyası.
- **D5 🟠 Eksik token rolleri:** "accent üzerinde metin" (`onAccent`) yok → onboarding'de 16 `Colors.white`; chart/seri paleti yok → `portfolio_screen.dart:27-34` kendi 6-renk paletini icat etmiş.
- **D6 🟠 Hub-sheet deseni 4× kopyalanmış** (health/finance/education/vehicle `_openHubSheet`+`_sheetRow` ~40 satır) — şimdiden aralarında sapma başlamış.
- **D7** Küçük kaçaklar: health_screen 2×, settings 2× elle stilize `ElevatedButton` (LifeButton yerine); education `_weekDays` sabit TR kısaltmalar + `roleTag: 'MENTOR'` hardcoded.
- **D8 Karne:** Today 5/5, Home 5/5, Finance 5/5, Paywall 5/5 (bespoke-bilinçli), Vehicle 5/5, Health 4/5, Portfolio 4/5, Education 4/5, Settings 4/5, Routines 3/5, **Backup 1/5**.

### E. i18n

- **E1 ✅** EN/TR anahtar seti tam simetrik: 3101/3101 (fark 0). Klasik `Text('...')` literal kaçağı pratikte yok — UI katmanı disiplinli.
- **E2 🟠 ~13-16 reachable hardcoded kaçak**, asıl sınıf **servis katmanında üretilen görünür metin** (basit grep'i atlatıyor): `gratitude_journal_screen.dart:152` 'Kaydet' (tüm dillerde TR!); education `'{value} sa/saat/dk'` (weekly_planning:110, education_onboarding_flow:166,376); `analytics_service.dart` "Xh Ym" formatı (weekly_review_screen:82 render ediyor); router hata metinleri EN (router.dart:242,256; education_routes:91).
- **E3 🟡 8 dil (de/es/fr/ja/ko/pt/ru/ar): her birinde AYNI 999 anahtar eksik** (2102/3101, EN-fallback). Dağılım: health* 310 (%31), legal 60, trackers 55, finance 51, templates 50, meditation 48... (Store-blocker değil; bilinçli ertelenmişti.)
- **E4 📌 Doktor PDF raporu İngilizce = BİLİNÇLİ ÜRÜN KARARI** ("klinik-İngilizce etiketler", 2026-06 kararı). i18n taraması bunu "kaçak" diye işaretledi — DOKUNMA, karar belgelensin ki tekrar tekrar "bulgu" olarak dirilmesin.
- **E5** Ölü-ama-riskli: `analytics_service` momentumLabel/rangeSubtitle vb. EN string'ler şu an render edilmiyor; UI'a bağlanırsa anında kaçak olur. `lifestyle_factor_model.quickSummary` sıfır tüketicili.

### F. Mağaza / Gizlilik / Telif Uyumu

- **F1 🔴 Sentry opt-out VAADİ var, KODU yok:** Settings "KVKK & Sentry opt-out" (10 dilde) + gizlilik metni "can be opted out" diyor; ama `/settings/privacy` ekranındaki toggle yalnız YEREL log verbosity — `SentryFlutter.init` hiçbir runtime kullanıcı bayrağı okumuyor. Beyan↔kod uyuşmazlığı = Play Data Safety + KVKK/GDPR riski. (Olumlu: `sendDefaultPii=false`, `event.user=null`, başka analytics SDK yok.)
- **F2 🟠 Health Connect izin fazla-beyanı:** Manifest 15 READ izni deklare ediyor; kod yalnız 7 tip okuyor (steps, HR, HRV, sleep, workout, weight, SpO2). HYDRATION/NUTRITION/BLOOD_GLUCOSE/RESPIRATORY_RATE/DISTANCE/TOTAL_CALORIES vb. için kod kanıtı yok → Play Health Connect incelemesinde "bu izni neden istiyorsun" sorusu açıkta.
- **F3 🟡 iOS Info.plist:** `NSHealthUpdateUsageDescription` yazma vaat ediyor ama `writeBiometric()` stub (yalnız debugPrint). Share-description metni HRV/SpO2/weight'i saymıyor (okunuyorlar). Hizalanmalı.
- **F4 ✅ Tıbbi dil disiplinli:** non-diagnostic çerçeve tutarlı, disclaimer onboarding'de router-gate ile zorunlu + 5 bağlamsal yüzey. Tek gözden geçirilecek: bloodwork_catalog:210 "Dehidrasyon veya uyku apnesi" (katalog bağlamı, teşhis değil — yumuşatma opsiyonel).
- **F5 ✅ Data Safety lehine güçlü gerçek:** Sağlık verisi CİHAZDA kalıyor (Hive; Supabase'e health push kodu YOK); bulut sync yalnız `trackers`+`tracker_entries` (opsiyonel hesap). Beyan bu gerçeği yansıtmalı.
- **F6 Telif:** Evidence library alıntılı (118+ şablon, kaynaklı); bloodwork kataloğu taksonomik referans verisi (kullanıcı verisi taklidi değil); bilinen telif kırmızı bayrağı bu turda yok.

### G. Test / CI

- **G1 🔴 24/37 feature'da SIFIR test.** Widget testi yalnız brain (5 ekran) + onboarding (1) + health_connect_card. Vehicle/weekly: hiçbir katmanda 0 test.
- **G2 🔴 0 golden test.** `architecture_check.sh` yalnız katman-import denetliyor (4 rg deseni) — mock/i18n/tasarım ihlali yakalayamaz.
- **G3 🔴 Cevap net: "Mock regresyonu tekrar olsa hangi test yakalardı?" → HİÇBİRİ.** 1143 yeşil test, fabrike UI ile yan yana yaşayabilir (geçmişte yaşadı da).
- **G4** integration_test: 2 dosya, üst-seviye smoke + cross-domain compute; detay ekranı açıp EmptyState/mock assert etmiyor. E2E bayrağı (`kE2E`) altyapısı sağlam.

### H. Android Production (operasyonel kalanlar)

- **H1** Kapalı test: 8/12 testçi (2026-07-01 itibarıyla) → +4 testçi gerek; 14 gün kesintisiz sayaç.
- **H2 ✅** Data Safety + content rating + sağlık beyanı: Play Console'da TAMAMLANMIŞ doğrulandı (07-01 canlı denetim; "Sorun bulunmadı").
- **H3** Sonra: "Apply for production" → vc18 promote (claude-api ile yapılabilir).
- **H4 🟡 Latent:** kişisel hesap + sağlık kategorisi org-hesap riski (aktif engel değil; USER kararı).

---

## 2. Kök-Neden Analizi — "Detay ekranları neden tekrar tekrar kaçtı?"

**KN1 — İkiz kod yolları (ana motor).** Her büyük yeniden yazım (V2), eskisini SİLMEDEN yanına kuruldu: eski FinanceRepository seed'i yeni Drift repo'nun yanında yaşadı (C-011); legacy HealthRepositoryImpl koşulsuz uydurup Hive'ı zehirledi (2. tur); bugün de GERÇEK HealthConnectCard'ın yanında SAHTE HealthConnectScreen (B2), dürüst providers'ın yanında sabit-değerli systemStrainProvider (B1), LifeTokens'ın yanında GlassTheme/ClaudeDesign, LifeMainTabs'ın yanında AppBottomNavBar duruyor. Kanonik yol düzeltilince ikiz gölgede kalıyor; her denetim "bir küme daha" buluyor. **Ders: düzeltme = eskisini silmek/yönlendirmek; yaşatmak değil.**

**KN2 — Route-yüzeyi > gezinme-yüzeyi + örnekleme-tabanlı doğrulama.** Binary'de 138 route var, UI'dan 101'ine gidilebiliyor. Denetimler UI'dan gezdi (reviewer gibi) → orphan %27'lik yüzey hiç görülmedi; mock tam orada saklandı. Üstüne, agregasyon kartları gerçek repo okurken detay ekranları kendi const verisini basıyordu — kartlara bakan denetçi "veri gerçek" dedi (06-19 sweep'inin hatası buydu). **Envanter yoktu; her denetim haritayı yeniden çizdi ve farklı yerleri örnekledi.**

**KN3 — CI'da dürüstlük kapısı yok.** Testler mantığı doğruluyor, verinin PROVENANCE'ını değil. 0 golden, detay ekranlarında 0 widget test, hardcoded-veri/i18n-kaçak grep'i CI'da yok. "analyze temiz + 1143 test yeşil" = sahte-veri özgürlük belgesi oldu. Build 17'yi kurtaran şey test değil, adversarial insan-denetimiydi — bu kurumsallaşmadı, krize saklandı.

**KN4 — "Demo-önce" geliştirme alışkanlığı.** Ekranlar geliştirme sırasında güzel görünsün diye gömülü const demo veriyle yazıldı (tasarım zayıflığını telafi refleksi), "de-mock" sonradan ayrı bir faz oldu. Yeni ekran DoD'u ("repo-bağlı veya EmptyState, ilk günden") olmadığı sürece her yeni özellik aynı borcu yeniden üretir.

**KN5 — Servis katmanı görünür-metin üretiyor.** UI katmanı l10n'de disiplinli; ama servisler display-string döndürüyor ("Xh Ym", momentum etiketleri, PDF başlıkları). Text() grep'leri bunları göremiyor → i18n sızıntısı hep "sürpriz" oldu. alignment/stress fix'lerinde doğru desen bulundu (key/enum döndür, widget lokalize etsin) ama mimari KURAL hâline gelmedi.

**KN6 — Doğrulama ekonomisi ve erken kapanış.** Sweep'ler kesildi (deep-link artefaktı, ajan limitleri) ve "pattern başka yerde kanıtlandı + analyze/test yeşil" tamamlanma sayıldı; "kod bitti" varsayımı build 17'de az kalsın üçüncü reddi yiyordu. Kapsam defteri (hangi route görüldü/görülmedi) tutulmadığı için "bitti" iddiası hiçbir zaman ölçülebilir olmadı.

**Tasarım-özel kök neden:** (a) token sisteminde eksik roller (onAccent, chart paleti) ekranları improvizasyona zorluyor; (b) 3 isim-alanı + 2 widget ailesi "tek doğru yol"u belirsizleştiriyor; (c) ortak atom eksikleri (HubSheet) kopyala-yapıştır üretiyor; (d) görsel doğrulama zahmetli olduğu için utility ekran redesign'ı süresiz ertelendi (backup ekranı böyle 1/5 kaldı); (e) golden/design-review kapısı olmadığından sapmalar sessizce birikti.

---

## 3. Öncelik Sıralı Görev Listesi

> Etiketler: **[OPUS]** = yargı/tasarım/riskli karar gerektirir; **[SONNET]** = spec'i net mekanik iş; **[USER]** = yalnız kullanıcı yapabilir/karar verebilir. Süreler tek-kişilik odaklı gün tahmini.

### FAZ 0 — Repo hijyeni (0.5 gün) — her şeyden önce

- **0.1 [USER onayı → SONNET]** `fix/store-audit-2026-06-23` → develop merge + push. (Canlı binary'nin kodu ana hatta girsin; A1.)
- **0.2 [SONNET]** Merge edilmiş eski dalların temizlik listesi + `ci_scripts/` triage (ne olduğunu belirle: commit/sil önerisi).

### FAZ 1 — Dürüstlük P0'ları (1-1.5 gün)

- **1.1 [SONNET]** `systemStrainProvider` de-mock: 6 sabit → gerçek veri; veri yoksa `null` dön (dosyadaki mevcut desen); `uhiV2Provider` strain-modifier null-safe; `health_analytics_screen` veri yoksa EmptyState. Orphan `impactEstimations*` + `healthDashboardProvider` (aspirasyonel, hiç watch edilmiyor) → sil veya bağla kararıyla birlikte.
- **1.2 [OPUS]** `/health/connect` sahte ekranı: önerim SİL + "..." menüsü ve score-detail CTA'sını gerçek `HealthConnectCard` akışına yönlendir (alternatif: ekranı `healthSyncProvider`'a gerçekten bağla — daha çok iş, kazanım az). UX kararı + dikkatli söküm (route, menü, CTA üç nokta).
- **1.3 [USER karar → SONNET]** Vehicle: (a) ekleme akışını bağla (quick-add'e araç tipi veya vehicle_screen'e gerçek liste+form) veya (b) domain'i Home/Today'den ve hub'dan tamamen gizle (yol haritasına "sonra"). Yarım-canlı bırakma.

### FAZ 2 — Bağışıklık Sistemi: test + CI kapıları (2-3 gün) ⭐ EN YÜKSEK KALDIRAÇ

- **2.1 [OPUS]** Dürüstlük test mimarisi: taze-kurulum widget-test şablonu (ekranı sahte-boş repo'larla pump et → EmptyState/sıfır-değer assert; sabit-veri sızarsa kırmızı). Hangi 20 ekranın kritik olduğunu belirle (health/education/vehicle/life/weekly detayları + analytics + monthly başta).
- **2.2 [SONNET]** Şablonla ~20 kritik ekrana widget testi yaz.
- **2.3 [SONNET]** `tool/honesty_check.sh` + CI'ya ekle: (a) `*_screen.dart` içinde const kullanıcı-verisi listesi deseni, (b) boş `onPressed/onTap`, (c) `Colors.` beyaz-liste dışı kullanım, (d) servis dosyalarında EN/TR görünür-metin literal deseni. Bilinen-temiz istisnalar beyaz-listeyle.
- **2.4 [SONNET]** Golden testler: Today, Home, Health, Finance, Paywall, Routines (light-only olduğundan ucuz; tasarım sapmasını CI'da kilitler).
- **2.5 [SONNET]** `docs/screen-registry.md`: 138 route × {erişim yolu, veri kaynağı, test var mı, l10n durumu, tasarım notu} yaşayan envanter. Bundan sonra her denetim/release bu defterin üstünden — haritayı bir daha kimse yeniden çizmesin (KN2'nin kalıcı ilacı).

### FAZ 3 — Navigasyon triage (1-2 gün)

- **3.1 [OPUS]** 37 orphan route'un TEK TEK kararı: bağla / sil / bilinçli-deep-link (belgele). Öncelik önerilerim: bağla → `/search`, `/monthly`, `/weekly`, `/mood`, `/trackers` hub, `/health/bloodwork` hub, `/today/*` hızlı girişler; sil → `/medical-disclaimer` (legacy), sahte `/health/connect` (1.2'yle), muhtemelen 4 orphan onboarding alt-akışı (K2 kararı); belgele → `/reset-password` benzeri kasıtlılar.
- **3.2 [SONNET]** Kararların uygulanması + `categories_screen` legacy `AppBottomNavBar` → `LifeMainTabs` (C5) + kopuk hub bağlantıları.
- ⚠️ Sıra kuralı: bir orphan'ı BAĞLAMADAN önce o ekranın Faz-2 dürüstlük testi yazılmış olmalı (yüzey büyütmeden önce güvence).

### FAZ 4 — Tasarım konsolidasyonu (2-3 gün)

- **4.1 [SONNET]** D3 semantik bug: routines domain-renkleri → `LifeTokens.domain*`; hardcoded TR modül etiketleri → mevcut l10n key'ler. (Hızlı, görünür kazanç.)
- **4.2 [SONNET]** Token rolleri: `LifeTokens.onAccent` + 6'lı chart paleti ekle; onboarding 16 `Colors.white` → onAccent; portfolio `_palette` → token.
- **4.3 [SONNET]** `GlassButton`/`GlassCard` 7 kullanımı → `LifeButton`/atoms; sonra `ClaudeDesign` alias'ını söküm; `GlassTheme` alias'ı için aşamalı söküm planı (70+ referans — mekanik ama geniş; feature-feature, her adımda analyze+test).
- **4.4 [SONNET]** `HubSheet`/`HubSheetRow` ortak atomu çıkar; 4 kopyayı bağla.
- **4.5 [OPUS]** `backup_restore_screen` redesign: LifePageScaffold + LifeTopBar + tokens + EmptyState; ardından design-review-auditor/screenshot doğrulaması (K8 kararına göre).
- **4.6 [SONNET]** Kalan `ElevatedButton` kaçakları (health ×2, settings ×2) → LifeButton; education `_weekDays`/`'MENTOR'` → l10n.

### FAZ 5 — i18n kapanışı (1 gün + karar)

- **5.1 [SONNET]** ~13 reachable kaçak: 'Kaydet', 'sa/saat/dk', "Xh Ym" (analytics_service → key/enum döndürsün), router hata metinleri.
- **5.2 [OPUS]** Mimari kural yaz + uygula: "Servisler görünür-metin DEĞİL key/enum/değer döndürür; lokalizasyon widget katmanında" — alignment/stress deseni referans; `analytics_service`'in ölü EN alanları (momentumLabel vb.) ya silinir ya desene çevrilir. honesty_check (2.3) bu kuralı grep'ler.
- **5.3 [USER karar]** 8 dil × 999 anahtar native çeviri: kapsam/zaman (health 310 önce mi, hepsi mi, ertelensin mi). Store-blocker değil; vision hedefi.
- **5.4 [SONNET]** E4'ü belgele: FABLE_PLAN + screen-registry'ye "Doktor PDF EN = bilinçli karar" notu (tekrar bulgu diye dirilmesin).

### FAZ 6 — Gizlilik/uyum hizalaması (1 gün)

- **6.1 [OPUS]** Sentry opt-out (F1): ÖNERİ — gerçek toggle implement et (Hive bayrağı → `beforeSend`'de drop veya init-gate; default: açık/mevcut davranış) — alternatifi (10 dilden vaadi silmek) hem daha zayıf hem yine 10-dil string işi. Karar + dikkatli uygulama + Data Safety beyanıyla senkron.
- **6.2 [SONNET]** Manifest Health Connect izinlerini fiilen okunan 7 tipe indir (F2).
- **6.3 [SONNET]** Info.plist hizalama (F3): share-description'a HRV/SpO2/weight ekle; write vaadi → stub `writeBiometric`'i kaldır + `NSHealthUpdateUsageDescription`'ı çıkar (yazma özelliği plana girene dek).
- **6.4 [SONNET, opsiyonel]** bloodwork_catalog "uyku apnesi" ifadesini "olası nedenler arasında…" çerçevesine yumuşat.

### FAZ 7 — Android Production (operasyonel; kod işi değil)

- **7.1 [USER]** +4 testçi ekle (8→12) → testçiler katılsın → 14 gün kesintisiz sayaç. (Data Safety + content rating ZATEN tamam — 07-01 doğrulandı.)
- **7.2 [USER→SONNET]** Süre dolunca "Apply for production" → vc18 promote (claude-api ile yapılabilir) → staged rollout önerilir (%20 → %100) + ilk 48 saat Sentry/ANR izleme.
- **7.3 [USER karar]** Org-hesap latent riski (H4): şimdilik izle / org'a geçişi planla.
- 📌 Not: Faz 1 fix'leri Android production build'ine girecekse vc bump + kapalı-test sayacının etkilenip etkilenmeyeceği kontrol edilmeli — 14 gün TRACK bazlı işler; yeni build yüklemek sayacı sıfırlamaz ama teyit edilsin. Aksi hâlde vc18 yayınla, fix'ler vc19 olarak arkadan gelsin (önerim: sayacı riske atma, vc18'le çık).

### FAZ 8 — Sonrası (mevcut yol haritasıyla hizalı)

- 8.1 8-dil native çeviri (5.3 kararı) · 8.2 Brief E native widget'lar (Xcode oturumu) · 8.3 Witness Sosyal Faz 3 (Supabase RLS + edge-fn; backend onay kapısı) · 8.4 Orphan premium yüzeylerin (monthly/analytics) gerçek veriyle canlandırılması (3.1 kararlarına bağlı) · 8.5 Rutin hatırlatıcı "yakında"larının kapatılması (B4 doğrulamasına göre).

---

## 4. Kullanıcıya Sorulacak Kararlar

| # | Karar | Seçenekler | Önerim |
|---|---|---|---|
| K1 | Vehicle domaininin kaderi | (a) ekleme akışı bağla (b) gizle/ertele | (b) gizle — Faz 8'de geri getir; şu an yarım-canlı |
| K2 | 4 orphan onboarding alt-akışı | bağla / sil | SİL (V2 tek akış; ölü yüzey taşımayalım) |
| K3 | Sentry opt-out yönü | gerçek toggle / vaadi metinden çıkar | Gerçek toggle |
| K4 | 8 dil × 999 anahtar çeviri | şimdi (health önce) / Android sonrası / ertele | Android production SONRASI, health 310 ile başla |
| K5 | Orphan premium ekranlar (/monthly, /health/analytics, /education/analytics) | bağla / kes | Dürüstlük testi + gerçek veri şartıyla BAĞLA (ücretli değer görünür olsun); veri hazır değilse KES |
| K6 | Faz 0 merge onayı (`fix/store-audit-2026-06-23` → develop) | evet/hayır | EVET, ilk iş |
| K7 | Play org-hesap | izle / org'a geçiş planla | İzle (aktif engel yok); sağlık kategorisi büyüyecekse org planla |
| K8 | Backup redesign görsel onayı | simülatör screenshot turu / golden yeterli | Screenshot turu (tasarım hassasiyeti yüksek) |

---

## 5. Bu Proje İçin "Production-Ready" Tanımı

Ölçülebilir 8 madde — hepsi yeşilse "production-ready" denir, değilse denmez:

1. **Yüzey bütünlüğü:** `docs/screen-registry.md` 138 route'un %100'ünü kapsar; her route ya UI'dan erişilir ya "bilinçli deep-link/silindi" olarak belgelidir. Orphan-belirsiz: 0.
2. **Veri dürüstlüğü:** Taze kurulumda hiçbir ekran gerçek-olmayan veri göstermez — kritik ~20 ekran için widget testiyle KANITLI (iddia değil).
3. **CI kapıları:** analyze + tüm testler + architecture_check + honesty_check + golden'lar her PR'da zorunlu ve yeşil.
4. **i18n:** EN/TR simetrik ve tam; reachable hardcoded görünür-metin 0; 8 dil ya native ya belgeli-EN-fallback; servis-katmanı metin kuralı yürürlükte.
5. **Tasarım tek-sistem:** Tek token API (alias'lar söküldü), tek widget ailesi; karnede 3/5 altı ekran yok; domain renkleri tek harita.
6. **Beyan=kod:** Gizlilik/Data Safety/Info.plist/Manifest'teki her iddia kodda birebir karşılıklı (Sentry opt-out dahil).
7. **İki mağazada production + izleme:** iOS ✅ + Android production canlı; Sentry + Supabase keepalive + release sonrası 48-saat izleme rutini.
8. **Repo bütünlüğü:** develop = mağazadaki kod; başıboş fix dalı yok; untracked artefakt yok.

---

## 6. Gerekli Testler / Doğrulama Planı

**T1 — Taze-kurulum dürüstlük suite'i (Faz 2.1-2.2).** Senaryo: her kritik ekran boş repo/provider'larla pump edilir. Kabul: ekran EmptyState veya sıfır-değer gösterir; hiçbir sayısal/metinsel değer sabit kaynaklı değildir; sabit sızarsa test kırmızı. Kapsam: health(+analytics,+score-detail,+bloodwork,+vitals,+body-meas), education(+analytics,+weekly-review), vehicle, life×4, weekly, monthly, home, today.

**T2 — Golden suite (Faz 2.4).** Today/Home/Health/Finance/Paywall/Routines light golden'ları. Kabul: piksel sapması bilinçli commit gerektirir. (Backup redesign golden'ı redesign SONRASI eklenir.)

**T3 — honesty_check.sh (Faz 2.3).** Kabul: CI'da 4 desen (const-veri, boş handler, Colors. dışı, servis-literal) sıfır eşleşme (beyaz-liste hariç).

**T4 — Route-tur protokolü (her release öncesi).** `screen-registry.md`'den üretilen deep-link listesi (`xcrun simctl openurl io.supabase.lifeos:///<route>`) + mobile-mcp sweep; kapsam defteri işaretlenir. Kabul: görülmemiş route kalmaz; kalanlar release notunda gerekçeli.

**T5 — Adversarial pre-submit (her mağaza gönderimi öncesi standart).** 2 bağımsız skeptic ajan: "bu build hangi gerekçeyle reddedilir?" (build 17'yi kurtaran pratik kurumsallaşır). Kabul: bulgular kapatılmadan submit yok.

**T6 — Fix-doğrulama kuralı.** "DÜZELTİLDİ" = diff + ilgili test + (UI ise) screenshot kanıtı; "pattern başka yerde kanıtlandı" tek başına kapanış sayılmaz (KN6 ilacı).

**T7 — Sağlık entegrasyonu canlı testi (Faz 1.2 sonrası).** Gerçek cihaz/simülatörde: Connect kartı → GERÇEK izin diyaloğu → izin ver/reddet iki dalı → `health_connected` bayrağı persist → veri çekimi veya dürüst hata. Kabul: sahte "bağlandı" durumu hiçbir yoldan üretilemez.

**T8 — Android release smoke (Faz 7).** vc18 kapalı-test build'inde: onboarding uçtan uca, IAP sandbox satın alma/restore, Health Connect izin akışı, bildirimler. Kabul: sıfır çökme, IAP iki yönlü çalışır.

---

## 7. Riskler

- **R1** systemStrain düzeltmesi UHI skorlarını değiştirir → mevcut kullanıcı skor düşüşü görebilir; changelog/insight metniyle açıkla.
- **R2** Manifest izin daraltması Play'de yeni inceleme tetikleyebilir (düşük risk; release ile birlikte gider).
- **R3** Sentry opt-out yanlış kurulursa crash görünürlüğü kaybolur → default AÇIK tut, opt-out açık tercih olsun.
- **R4** GlassTheme alias sökümü 70+ dosyaya dokunur → aşamalı yap, her adımda analyze+test+golden; tek dev PR'dan kaçın.
- **R5** Orphan bağlamak yüzeyi büyütür: her yeni erişilebilir ekran store-görünür olur → önce T1 testi, sonra bağla (Faz 3 sıra kuralı).
- **R6** 14-gün Android sayacı testçi katılımına bağlı — takvim kayması olası; testçileri erken topla.
- **R7** Kişisel hesap + sağlık kategorisi: Play politika değişikliğinde org-hesap şartı geri gelebilir (latent).
- **R8** Tek kişi + 8 faz → odak riski: Faz 2 atlanıp Faz 3-4'e geçilirse mock döngüsü TEKRARLAR. Sıra: 0→1→2 kesin; 3-6 arası esnek; 7 paralel (takvim işi).
- **R9** Bu plandaki satır numaraları 2026-07-08 anlık görüntüsüdür; uygulama oturumları başlamadan önce ilgili dosyayı yeniden doğrula (kod bu arada değişmiş olabilir).

---

# REV.2 EKİ — Derin Araştırma Turu (2026-07-09)

> Yöntem: 4 paralel araştırma akışı — (1) GTM/pazarlama-hazırlık denetimi (growth çerçevesi + 2026 web kaynakları), (2) rakip analizi tazeleme (2026-07 canlı web), (3) **vaat denetimi: kod-vs-iddia** (statik, dosya:satır kanıtlı, ~82 araç çağrısı), (4) teknoloji radarı (resmi doküman + üretici blog). Rev.1 gövdesi yukarıda değişmeden durur; bu ek onu genişletir ve birkaç bulgusunu **düzeltir**. Satır numaraları 2026-07-09 working-tree anlık görüntüsüdür.

## E0. Rev.1'e ve ara-raporlara düzeltmeler (yeni kanıt eskisini değiştirdi)

| Eski iddia | Rev.2 gerçeği | Kanıt |
|---|---|---|
| GTM raporu: "paywall fallback fiyatı hardcoded ($8.90/$17.90), kullanıcı yanlış fiyat görebilir" | **UI'da sabit fiyat YOK** — fiyat her zaman store'dan; yüklenemezse "—" + Retry, CTA fiyat gelene dek pasif. $8.90/$17.90 yalnız bayat YORUMLARDA. Statü: doc-rot, kullanıcı riski değil | `paywall_screen.dart:266-270, 688-726, 295`; bayat yorumlar `subscription_service.dart:26,111` + `premium_service.dart:16-17` |
| Rev.1 B4: "smart_routine_builder hatırlatıcı 'yakında' ×2" | Bayatmış — **rutin bildirimleri GERÇEK zamanlanıyor** (awesome_notifications, kanal+izin+NotificationCalendar+persona sesi; onboarding ve builder-save çağrıları canlı). Kalan gerçek boşluklar: boot'ta `rehydrateAll()` çağrılmıyor; `preciseAlarm:true` ↔ merged-manifest exact-alarm cihaz doğrulaması yapılmadı | `routine_notification_service.dart:137-213, 262-266`; `onboarding_v2_screen.dart:125-141`; `smart_routine_builder_screen.dart:395-408` (bayat yorum `:392-394`) |
| Teknoloji radarı ilk okuma: "pubspec: flutter_gemma pasif iskelet" | Pubspec YORUMU bayat — **Gemma beyin zinciri uçtan uca gerçek**: indirme (consent'li, 4.2.3ii) + inference + Q&A. Yeni gerçek boşluk: **embedder modeli HF'de GATED** → token'sız RAG embedding boş döner | `flutter_gemma_local_ai_service.dart:276-306, 347-365, 446-452` (embedder `:37-41, 477-481`); `main.dart:149-155, 200`; bayat yorum `pubspec.yaml:106-110` |
| `docs/competitive-analysis-and-roadmap-2026-06.md:35`: "10 dil ~2.4k key simetrik" | Bayat — EN/TR 3101 string; 8 dil 2102 (**999 anahtar EN-fallback, %32**) | ARB sayımı (rev.1 E3 ile tutarlı) |

## E1. Vaat Denetimi — kritik bulgular (Bulgular bölümü I)

**🔴 I1 — Paywall parayla satıp erişim VERMİYOR (EN KRİTİK; canlı iOS'ta geçerli).** Üç satır gate'li route olarak mevcut ama hiçbir UI navigasyonu yok — Plus/Pro alan kullanıcı bu özellikleri AÇAMAZ:
- `monthlyDigest` → `/monthly` (tek referans `router.dart:176-180`)
- `advancedAnalytics` → `/health/analytics` (`health_routes.dart:87-92`) + `/education/analytics` (`education_routes.dart:58-63`)
- `aiJournalAnalysis` → `/ai-journal` (`router.dart:264-265`; Today kart sistemi v2 `today_providers.dart:28-33` tüketicisiz, default kart kapalı `today_config_repository.dart:96`)
İade/şikâyet + App Store 2.1 dürüstlük riski. Ekranlar HAZIR — iş çoğunlukla navigasyon eklemek.

**🔴 I2 — Weekly digest (FREE satırı) da orphan:** `/weekly` route'una hiçbir push/go yok (`router.dart:174` tek referans).

**🔴 I3 — Voice Z-Report default'ta sessiz:** transkripsiyon yalnız `localAiService.transcribe` → Gemma native ses SADECE E4B/`full` profilde; varsayılan `standard` profilde `''` döner. `speech_to_text` paketi pubspec'te var ama YENİ akışa bağlı fallback yok. Kayıt olur, metin gelmez. (`flutter_gemma_local_ai_service.dart:577-580, :193`; `z_report_screen.dart:81`)

**⚠️ I4 — Karşılaştırma tablosu iki yönde yanlış:** (a) HealthKit satırı Free'de "–" ama kod hiç gate'lemiyor — `PremiumFeature.healthConnect` hiçbir yerde kontrol edilmiyor, kart herkese açık (kullanıcı lehine; Apple 2.5.1 anlatısıyla uyumlu olan da bu). (b) "Active routines 5/∞/∞" — rutinlerde limit YOK; 5-limit TRACKER'da (`trackers_screen.dart:262-271`) ve `/trackers` liste ekranı da orphan.

**⚠️ I5 — "Nothing leaves your device." mutlak hero cümlesi** (`app_en.arb:2871`) — opsiyonel tracker-sync (Supabase) + Sentry crash gerçeğiyle niteliksiz mutlak iddia; data-safety'nin beyan ettiği "Sentry opt-out" için uygulama içi anahtar YOK (rev.1 F1 teyit + genişleme).

**⚠️ I6 — Pitch aşırı-iddiaları:** "HealthKit read/**write**" (yalnız READ; write çağrısı yok) ve "LlmRouter… Apple FM tercih eder" (o adda sınıf yok; yalnız iOS-26 köprü servisi `core/services/on_device_llm_service.dart` var).

**⚠️ I7 — deviceId nüansı:** `sync_service.dart:130` cihaz-ID üretip sync akışına veriyor ↔ data-safety-matrix "Device/other IDs: HAYIR". Sunucuya yazılıyorsa Play beyanı güncellenmeli (doğrulanacak).

**🟡 I8 — "Encrypted cloud sync + backup" kapsam aşımı:** senkron YALNIZ trackers+tracker_entries; rutin/sağlık/finans/journal senkron olmuyor; "backup" zaten gate'siz ve ücretsiz.

**🟡 I9 — Bildirim güvenilirliği:** boot'ta rehydrate yok; exact-alarm merged-manifest doğrulaması bekliyor. Onboarding "günde en fazla 1" vaadi rutin-BAŞINA — çok rutinli kullanıcıda aşılabilir (mikro).

**🟡 I10 — Embedder GATED (HF token)** → RAG embedding boş; graph-fallback davranışı doğrulanmadı.

**✅ Teslim edildiği DOĞRULANANLAR:** Gemma zinciri uçtan uca (V1); offline-first/no-account/sync-default-kapalı/Sentry-PII-korumalı (V2); SQLCipher+secure_storage (V3); tam 118 şablon + citation render + kanıt rozeti (V5 — 112/118 evidence'lı); cross-domain correlations + 5-gün eşiği mikrocopy (V6e); Data export CSV/JSON + Doktor PDF (V6k); rutin bildirim çekirdeği (V7); programlar mektup/mezuniyet/pause (V8 — mektup deterministik l10n şablonu, store'da "haftalık **AI** mektubu" DEME); heatmap (V9); hesap silme + backup (V10); paywall fiyat disiplini — sabit fiyat yok (V11); login'siz tam akış (V12a); cloud-AI compile-time kapalı (V12b); HealthKit "two taps" (V12c).

## E2. Rakip Konum 2026-07 (Bulgular bölümü J)

- **Tez güncellemeleri:** "İlk 60 saniye" çıtası yükseldi (AI-first girenler ilk anı sohbet yapıyor — Miora/Neura). "Takipten aksiyona" artık fark değil BEKLENTİ (Exist.io saf-korelasyonda breakout yok; Gyroscope $39/ay AI-koça döndü). **Recovery-aware streak artık PARİTE** (STRIK/Loop/Productify — pazarlanmadığı için görünmez tabela). **On-device AI TEK BAŞINA artık moat değil** — Apple Foundation Models gen-3 (WWDC26) açık kaynaklanıyor, Stoic Apple'ın on-device vitrini oldu. **Apple'ın AI sağlık koçu Şubat 2026'da küçültüldü** (Bloomberg) → LifeOS'a 6-12 ay pencere; bu pencere pazarlama değil İNŞA penceresi.
- **Savunulabilir konum (tek cümle):** sağlık+finans+eğitim+yaşamın TAMAMINI tek grafikte birleştirip o grafik üzerinde CİHAZDAN ÇIKMADAN (on-device Gemma+GraphRAG) çalışan, gerçekten offline, 10 dilde native TEK MOBİL uygulama — her rakip en az bir bacakta kırılıyor (Stoic/Reflection/Rosebud tek-alan; Google Health/Oura bulut+donanım+sadece-sağlık; runlifeos.com web+bulut+traction-yok; Apple gecikti).
- **"Alanında tek ve en iyi" dürüst hüküm:** GENİŞ pazar için "en iyi yaşam uygulaması" SAVUNULAMAZ (Finch daha yapışkan, Daylio/Stoic daha ucuz-basit, Google/Oura daha entegre). DAR bileşik iddia bugün DOĞRU ve savunulabilir = **niş liderliği**. On-device AI 12-24 ayda commodity'leşiyor → farkı **çapraz-alan grafın bütünlüğü + veri-sahipliği kontrol düzleminde** derinleştir (kopyalanması en pahalı bacak).
- **Parite borçları (table-stakes):** ① yıllık plan (kategoride gelirin %68'i yıllık — RevenueCat 2026; aylık churn %8.5-12 vs yıllık %3.1-7), ② interaktif home/lock-screen widget, ③ veri import/export'un "no lock-in" anlatısına bağlanması (export ✅ var; import/backup-restore yüzeyi zayıf).
- **Fiyat konumu:** $8.99 = tek-tracker bandının TAVANI / AI-günlük bandının tabanı (Reflection $8, Rosebud $12.99, Mindsera $14.99) — algılanan kategoriye bağımlı; $15.99 yalnız "whole-life graph" anlatısıyla savunulur. Yıllık yokluğu kanıtlı gelir/retention kaybı.
- **⚠️ İsim çakışması:** "LifeOS" adı 2026'da kalabalık — runlifeos.com (aynı konum iddiası, ücretsiz, ama web-only+bulut), GitHub LifeOS'lar, Play'de "LifeOS: Focus & Habit Tracker", App Store'da "LifeOS – Track Your Life" (id6738305942 — **BİZİM DEĞİL**; bizim app id 6771527233, dahili doğrulandı). ASO/marka erozyonu riski → ayırt edici tagline/alt-başlık + store başlığında teknik ayrışma ("on-device AI · offline · private").
- **Tehdit radarı:** 🟠 platform AI-koçları (Google Health Gemini-koç CANLI, Oura tescilli LLM CANLI, Apple Health'e sızacak) — hepsi sağlık-only + bulut/donanım-gated, kadranımıza girmiyorlar; tetik = Apple/Google'ın çok-alan (finans/eğitim) genişlemesi. 🟢 VC-fonlu D2C klon riski DÜŞÜK (wellness fonlaması ~%50 düştü, para klinik/işveren platformlarına aktı). 🟡 "AI koç/terapist" dili = regülasyon+itibar riski (Character.AI davası) — KULLANMA; "kişisel yaşam grafiği analizi" dili güvenli.

## E3. GTM / Pazarlanabilirlik (Bulgular bölümü K)

**MANŞET: Bugün itibarıyla reklam NO-GO. Darboğaz edinim değil AKTİVASYON** — reklama para dökmek sızdıran kovaya su taşımak. Onboarding "60 saniyede aha" vermiyor; yıllık plan yok; review ~0; Android tek mağaza.

**Sıralı GO-kapıları (her biri öncekine dayanır):**
1. **Aktivasyon kanıtı:** aha-moment tanımla (ör. "ilk log + ilk içgörü") → konsol-proxy ile ölç (D1 retention + trial-start) → onboarding revizyonu sonrası İYİLEŞME gör. Eşik: organik trial→paid ≥ ~%3 (H&F medyanı %6.9'un yarısı) — altındaysa reklam değil ürün işi.
2. **Yıllık plan canlı** (+lifetime çapası değerlendir — on-device AI = sıfır marjinal maliyet).
3. **Store sayfası reklam kalitesinde:** SS seti (SS2 = privacy açısı) + 30sn preview video + landing page (lifeos-legal'in ötesinde tek ürün sayfası).
4. **Ölçüm primitifleri kurulu:** AdServices `attributionToken()` (iOS — ATT'den muaf, MMP'siz, hacimden bağımsız kampanya-ID) + Play Install Referrer (Android canlı olunca). Gizlilik metnine 1 satır: "reklam kurulum ölçümü için Apple/Google'a anonim kurulum sinyali gider".
5. **Organik baseline okundu:** 2-4 hafta ASC App Analytics + Play Console funnel'ı (impression→sayfa→kurulum→trial→paid, kaynak-tipi kırılımı; ASC Mart-2026 güncellemesiyle abonelik cohort'ları geldi).
6. **Sosyal kanıt:** ≥4.5★ / ≥15-25 review (ReviewPromptService organik seeding).
7. **Tek pazar + tek kanal:** iOS + yüksek-niyet EN pazarı (Kanada/Avustralya→US) + yalnız **Apple Search Ads** (CPI ~$3-7, en yüksek niyet, D30 retention iOS ortalamasının %38 üstü, gizlilik-uyumlu attribution).

**Ölçüm mimarisi (SDK'sız, "veri cihazda" vaadini bozmadan):** Katman 0 = ASC/Play konsolları (bedava, hemen kur). Katman 1 = AdServices + Install Referrer (kurulum-metadata'sı, yaşam-verisi değil). Katman 2 = YALNIZ konsol-proxy yetmezse: self-host Aptabase / TelemetryDeck tek-metrik, default KAPALI + açık opt-in (K15 kararı; refleks olarak EKLEME).

**YAPMA listesi:** Meta/TikTok paralı ilk çeyrekte yok (SKAN crowd-anonymity düşük hacimde kör + kreatif yükü); TR'ye paralı bütçe yok (PPP fiyatı CAC:LTV kapatmaz — TR = ölçüm/editoryal laboratuvarı); Google UAC yok (kara-kutu); influencer/PR burst yok; >2 eşzamanlı kanal yok; 0-review sayfaya trafik yok; genel launch ilanı iki mağaza + ASO hazır olmadan yok.

**90 gün ölçüm planı:** Gün 0-30 baseline (paralı YOK; eşik trial→paid ≥%3) → Gün 30-60 ASA pilotu (tek pazar; CPI ≤ $5-7 VE ASA-cohort trial-start ≥ organik → devam; CPI > $10 → kes) → Gün 60-90 payback sinyali (yıllık-trial cohort'unda ödeyen-abone-CAC < yıllık fiyat → ölçekle; değilse DUR, ürün/paywall'a dön). Küçük örneklemde yüzde savaşı yapma; payda daima yaz.

## E4. Teknoloji Radarı kararları (Bulgular bölümü L)

**BENİMSE (şimdi / brain-öncesi):**
- **Flutter 3.44 + Dart 3.12 SDK bump + flutter_gemma 1.2.x migrasyonu** — flutter_gemma 1.x hattı Dart 3.12 şart koşuyor; 3 haftada 1.0.0→1.2.2 (aktif bakım; Gemma-4 tool-calling fix, Mali GPU fix). Brain işlerinin ÖN KOŞULU. Efor: 2-3 gün bump + 1-2 gün migrasyon. Zamanlama = K14.
- **EmbeddingGemma + qdrant-edge RAG hattı** — 0.16'dan beri flutter_gemma'nın İÇİNDE ve default (EmbeddingGemma 308M, 100+ dil, <200MB RAM; FilterSchema metadata filtreleri). On-device RAG altyapı arayışı KAPANDI; sqlite-vec/ObjectBox → YOKSAY. Efor: 1-2 gün (brain aktivasyonunun parçası; I10 embedder-erişimi çözümüyle birlikte).
- **AI-içerik etiketi + report mekanizması + disclosure** — Apple Kas-2025 5.1.2(i) + Haz-2026 guideline güncellemesi; Play GenAI-content policy; **EU AI Act Article 50 = 2 Ağustos 2026**. Brain çıktılarının "AI-üretimi" olduğunun görünür beyanı + report akışı. On-device mimari 5.1.2(i)'yi otomatik geçiyor = pazarlanabilir uyum avantajı. Efor: 1-2 gün; SONRAKI SUBMISSION ÖNCESİ.
- **Play sağlık-beyan formları** yeni granular-permission diliyle (Android 16 yeni hassas tipler; Fit SDK sunset — biz zaten Health Connect'teyiz ✅). Efor: saatler; zaten açık Android işi.
- **`fm` CLI / Python SDK'yı dev-eval aracı olarak** (Mac'te OpenAI-uyumlu yerel endpoint; LifeOS prompt/eval hattını AFM'e karşı koşmak). Efor: ~1 gün. Ürün değil tooling.
- **CPP ×3 + PPO** (limit 70'e çıktı; CPP'ye özel keyword ataması) — "sağlık takibi / finans / rutin" segment sayfaları. Efor: ~1 gün içerik; büyüme fazında.

**BENİMSE (Android production sonrası ilk feature):** **İnteraktif home-screen widget** (home_widget; iOS 17+ App Intents butonlu + Android RemoteViews; widget UI'ı native yazılır) — rakip table-stakes borcu ②. Efor: 4-6 gün ilk widget.

**İZLE:** Apple FM gen-3 ikincil motor pilotu (topluluk paketi `foundation_models_framework` çıktı; tetik = framework'ün açık kaynaklanması + **10-dil kapsamının doğrulanması** — LifeOS dilleriyle eşleşme DOĞRULANMADI; pilot 2-3 gün). health paketi 14.x / iOS-26 tipleri (hipertansiyon eventi, menopoz) — paket 13.3.1'de bayat, çeyreklik kontrol; acilse platform-channel köprüsü 2-3 gün/özellik. **Health Connect background-read** (~15dk periyot; "sen uyurken brain işlesin" — kategoride az kullanılan gerçek ayrışma; İZLE→BENİMSE brain v2+). Live Activities (native Swift extension gerekir; Apple'ın Haz-2026 guideline diline dikkat). App Intents/Siri (`flutter_app_intents`; widget işinden genişlet). Wear OS (Flutter'la mümkün). AFM LoRA adapter (kişiselleştirilmiş özetleyici; adapter base-model sürümüne kilitli; 2027).

**YOKSAY:** Gemini Nano/ML Kit GenAI (yalnız flagship cihazlar; Flutter köprüsü yok; Gemma 4 zaten her cihazda), watchOS companion (tam native efor), sunucu-AFM (bulut-AI kullanmıyoruz), sqlite-vec/ObjectBox.

**Regülasyon notu (T6):** EU AI Act — kullanıcının KENDİ girdiği mood verisi emotion-recognition kapsamında DEĞİL (Recital 18: yorgunluk/fiziksel durum tespiti sayılmaz); LifeOS minimal/limited-risk tarafta. "Coach/terapist" kelimesini store metinlerinde kullanmamaya devam. Article 50 hijyeni = yukarıdaki AI-disclosure işiyle aynı.

## E5. Görev listesi değişiklikleri (rev.1 fazlarına ekler + 2 yeni faz)

**FAZ 1'e EKLE (P0):**
- **1.4 [SONNET]** Paywall-orphan üçlüsünü TESLİM ET (K10; önerim teslim — ekranlar hazır, iş çoğunlukla navigasyon): `/monthly`'ye Home/Archive girişi; `/health/analytics`'e Health "..." menü satırı (`health_screen.dart:598-600` deseni) + `/education/analytics`'e Education girişi — **1.1 systemStrain fix'i ÖN KOŞUL**; `/ai-journal`'a Today journal bölümünden "AI ile ayrıştır" girişi; `/weekly`'ye Home/tab girişi (I2). Her bağlama işi Faz-2 dürüstlük testiyle birlikte gelir (R5 kuralı).
- **1.5 [SONNET]** Voice Z-Report: `transcribe` boş dönerse `speech_to_text` tabanlı mevcut `voice_recording_service.dart`'ı fallback bağla (K11; on-device kalır, 5.1.2 uyumlu). Alternatif: satırı "desteklenen cihazlarda" diye düzelt.
- **1.6 [SONNET]** Dürüst-metin düzeltmeleri: hero → "Nothing leaves your device unless you turn on sync."; paywall HealthKit satırı Free ✓; "Active routines 5" → "Custom trackers 5/∞" (+ `/trackers`'a giriş); sync satırı → "Tracker sync across devices" (backup ibaresini çıkar — zaten free); `pw2FreePrice` "₺0" hardcoded → locale-aware.
- **1.7 [SONNET]** Bildirim güvenilirliği: main bootstrap'a `rehydrateAll()`; merged-manifest exact-alarm cihaz doğrulaması (T11).
- **1.8 [SONNET→USER]** Embedder erişimi (I10): UNGATED embedder alternatifi veya HF-token akışı kararı; RAG embed boş dönmesin; graph-fallback testi (T12).

**FAZ 2'ye EKLE:**
- **2.6 [OPUS tasarım → SONNET uygulama] PAYWALL-CONTRACT TESTİ:** paywall tablosundaki HER satır için otomatik doğrulama — (a) route UI'dan erişilebilir, (b) gate doğru tier'da, (c) özellik gerçek işlev (EmptyState-only değil). KN7'nin kalıcı ilacı; CI'da koşar (T9).

**FAZ 3 revizyonu:** Orphan triage'ın bir kısmı vaat denetimiyle NETLEŞTİ: `/monthly`, `/weekly`, `/ai-journal`, `/health/analytics`, `/education/analytics`, `/trackers` = **BAĞLA** (Faz 1.4/1.6'da); sahte `/health/connect` = **SİL/redirect** (1.2). Kalan ~29 orphan için 3.1 triage'ı sürüyor.

**FAZ 5'e EKLE:**
- **5.5 [SONNET]** Doc-rot temizliği: pitch "HealthKit read/write"→"read" + "LlmRouter" ifadesi; pubspec "SAFE SKELETON" yorumu; `subscription_service.dart:26,111` + `premium_service.dart:16-17` fiyat yorumları; `smart_routine_builder_screen.dart:392-394` "no-op" yorumu; competitive doc "simetrik 10 dil"; review-notes/trial "Day 12 reminder" düğümünü "store reminder" diye nitele.

**FAZ 6'ya EKLE:**
- **6.5 [SONNET]** AI-içerik etiketi + report mekanizması + Play GenAI beyanı + EU AI Act Art.50 disclosure (2 Ağustos 2026 ÖNCESİ; sonraki submission ile).
- **6.6 [SONNET]** deviceId ↔ Data-Safety doğrulaması (I7): sunucuya yazılıyorsa "Device or other IDs" beyanını güncelle.
- **6.7** 6.1 Sentry opt-out işine ek şart: data-safety-matrix'teki "opt-out" beyanıyla birebir senkron.

**YENİ FAZ 9 — PAZARLANABİLİRLİK (GTM-hazırlık; Android production sonrası paralel):**
- **9.1 [USER K9 → operasyon]** Yıllık plan (%30-40 indirimli, paywall'da hero) + lifetime değerlendirme; iki mağazada IAP kurulumu. (Reklam ön-koşulu #1; en yüksek getirili en düşük riskli hamle.)
- **9.2 [OPUS]** Aha-moment tanımı + aktivasyon konsol-proxy ölçümü + onboarding "ilk 60 saniyede ilk içgörü" revizyonu.
- **9.3 [SONNET]** AdServices token (iOS) + Install Referrer (Android) + gizlilik metni satırı.
- **9.4 [OPUS+içerik]** Store varlıkları: SS seti (SS2=privacy), 30sn preview video, landing page, CPP×3, PPO ilk testi.
- **9.5 [USER]** Organik review seeding → ≥4.5★/15-25.
- **9.6 [SONNET]** İnteraktif widget (E4; parite borcu ②) — rutin işaretleme + streak.
- **9.7** 2-4 hafta baseline → **GO/NO-GO değerlendirmesi** (E3 kapıları).
- **9.8 [USER K12]** İsim/tagline ayrışması → store başlığı/alt-başlık + ASO turu.

**YENİ FAZ 10 — TEKNOLOJİ TABANI:**
- **10.1 [SONNET]** Flutter 3.44/Dart 3.12 + flutter_gemma 1.2.x migrasyonu (K14 zamanlaması; her adımda analyze+test+golden).
- **10.2 [SONNET]** EmbeddingGemma+qdrant-edge RAG hattı + FilterSchema tasarımı (1.8 ile birlikte).
- **10.3 [OPUS, İZLE-tetikli]** Apple FM ikincil motor PoC (10-dil kapsamı doğrulandıktan sonra).
- **10.4** İZLE kalemleri: health 14.x, HC background-read ("gece brain"), Live Activities, App Intents genişletme, LoRA adapter.

## E6. Yeni kullanıcı kararları (K9-K15)

| # | Karar | Seçenekler | Önerim |
|---|---|---|---|
| K9 | Yıllık plan + lifetime | ekle / ekleme; fiyat noktaları | **EKLE** — yıllık ~%30-40 indirimli hero; lifetime değerlendir (sıfır marjinal maliyet). Reklam ön-koşulu |
| K10 | Paywall-orphan üçlüsü (monthly/analytics/ai-journal) | teslim et / tablodan çıkar | **TESLİM ET** — ekranlar hazır; tablodan çıkarmak değer anlatısını zayıflatır |
| K11 | Voice Z-Report | STT fallback bağla / metni "desteklenen cihazlarda" yap | **FALLBACK bağla** (on-device kalır) |
| K12 | İsim/tagline ("LifeOS" kalabalığı) | tagline+alt-başlık ayrışması / rebrand | **Tagline/alt-başlık** — rebrand maliyetli; store başlığına teknik ayrışma |
| K13 | Reklam zamanlaması | GO-kapıları çerçevesi / hemen dene | **GO-kapıları** — kapılar sağlanmadan paralı kanal yok |
| K14 | SDK bump (Flutter 3.44+gemma 1.x) zamanlaması | Android vc18 promote SONRASI / hemen | **SONRASI** — vc18'i bozma; fix'ler vc19 |
| K15 | Katman-2 telemetri (opt-in aktivasyon ölçümü) | ekle / ekleme | **EKLEME** (default) — konsol-proxy yetmezse yeniden değerlendir |

## E7. "Pazarlamaya-Değer (GO)" Tanımı — rev.1 DoD'un üstüne 6 kapı

Rev.1 "Production-Ready" 8 maddesi + şu 6 kapı sağlanınca ürün pazarlamaya/reklama DEĞER:
1. **Vaat=teslim:** paywall-contract testi (T9) yeşil; store/onboarding/pitch'teki her iddia kod-kanıtlı (E1 bulguları kapalı).
2. **Aktivasyon kanıtı:** aha metriği tanımlı + ölçülüyor + onboarding revizyonu sonrası iyileşme; organik trial→paid ≥ ~%3.
3. **Yıllık plan canlı.**
4. **Store yüzeyi:** SS + preview video + landing + ≥4.5★/15+ review.
5. **Ölçüm katmanı:** ASC/Play baseline okunmuş + AdServices/Install Referrer kurulu.
6. **Uyum:** AI-içerik etiketi/report + Sentry opt-out + beyan=kod (Art.50 hazır, Ağustos 2026 öncesi).

**Dürüst çerçeve:** "Bir daha geliştirme gerekmeyecek" durumu YOKTUR — platform/policy/rakip akışkan (Art.50 Ağustos 2026; health paketi; Apple FM penceresi 6-12 ay; platform AI-koçlarının çok-alan genişleme tetiği). Ama "tamam ve yeter"in ölçülebilir tanımı budur: DoD 8 madde + GO 6 kapı yeşilse ürün hem dürüst hem pazarlanabilir; sonrası bakım ritmi (çeyreklik radar tazeleme) + bilinçli büyüme.

## E8. Yeni test/doğrulama kalemleri (T9-T12)

- **T9 — Paywall-contract testi:** her paywall satırı ↔ route erişilebilirliği ↔ gate tier'ı ↔ gerçek işlev; CI'da. Kabul: tablo ile kod arasında sıfır uyumsuzluk.
- **T10 — Baseline ölçüm protokolü:** ASC App Analytics + Play Console funnel'ı 2-4 hafta; eşikler E3; payda raporlanır.
- **T11 — Bildirim cihaz testi:** izin akışı, exact-alarm merged-manifest, reboot sonrası rehydrate, çok-rutinli günde frekans, persona sesi.
- **T12 — Brain gerçek-cihaz testi:** model indirme (Wi-Fi onay diyaloğu), E2B inference gecikmesi, embedder'sız graph-fallback, E4B'de voice transcribe, Art.50 AI-etiketi görünürlüğü.

## E9. Yeni riskler (R10-R15)

- **R10** İsim çakışması/ASO erozyonu — "LifeOS" kalabalığı; App Store'daki id6738305942 bizim değil, kullanıcı karışıklığı olası; tagline ayrışması gecikirse organik keşif zayıflar.
- **R11** Platform AI-koçları (Google canlı, Oura canlı, Apple 6-12 ayda Health'e sızar) — sağlık-only kaldıkça kadran dışılar; çok-alan genişlemesi = tetik; izleme çeyreklik.
- **R12** SDK bump regresyonu (Flutter 3.44 + gemma 1.x aynı anda) — Android release ile ÇAKIŞTIRMA (K14); bump sonrası tam test + golden turu.
- **R13** EU AI Act Art.50 — 2 Ağustos 2026; disclosure/etiket hazır değilse AB görünürlüğü riskli. 6.5 zamanında yapılmalı.
- **R14** CANLI paywall-vaat açığı — fix gelene dek iOS'ta 3 erişilemez satır satılıyor; iade/şikâyet/inceleme riski. 1.4+1.6'yı ilk iOS güncellemesine (1.5.1) al, geciktirme.
- **R15** Aktivasyon kanıtı olmadan pazarlama baskısı — sızdıran kova; GO-kapılarına sadakat (K13).

## E10. Kaynak notu

GTM + rakip + teknoloji akışlarının tam raporları (kaynak linkleriyle) bu oturumun kayıtlarındadır; karar-değiştiren kaynakların özeti: RevenueCat State of Subscription Apps 2026 · Adapty H&F Benchmarks 2026 · Apptweak Apple Ads Benchmarks · Apple AdServices/AdAttributionKit dokümanları · Apple WWDC26 Foundation Models oturumları · flutter_gemma pub.dev changelog · Google EmbeddingGemma duyurusu · Android Health Connect dokümanları · Play GenAI-content & sağlık-izin politikaları · artificialintelligenceact.eu uygulama takvimi · Bloomberg (Apple AI sağlık koçu, 2026-02-05) · Sensor Tower/AppMagic (Finch ~$30-40M ARR). Vaat denetimi tamamen yerel kod kanıtına dayanır (dosya:satır yukarıda).
