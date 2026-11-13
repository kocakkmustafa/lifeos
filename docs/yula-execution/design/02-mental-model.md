# LIFE-UX-01 — LifeOS kullanıcı zihinsel modeli (Aşama 2)

Bilet: LIFE-UX-01 · Talimat: `40 Referanslar/📑 Dört Ürün Arayüz ve Deneyim Talimatı (2026-11-09).md` §7 Aşama 2 · Taban: `develop` `777e08d4` (2026-11-09) · Kanıt kaynağı: [01-audit.md](./01-audit.md) (aşağıda "§N" = 01-audit bölümü; "T§" = talimat bölümü).

Kapsam: yalnız bulgu. Kod, tema ve renk değişmedi; tasarım önerisi ve konsept yok (UX-02/03). Atıfsız tahmin yok; doğrulanamayan yerler "doğrulanmadı" diye yazıldı.

## 1. Aşama 2'nin 9 sorusu

### (1) Kullanıcı burada hangi sonuca ulaşmak istiyor?

- Talimat vizyonu (T§3.1): hayatının sağlık, finans, eğitim/iş, yaşam, hedef ve varlık alanlarını ortak bağlamda anlamlandırmak, planlamak, daha bilinçli karar vermek; günlük deneyim "kayıt tutmaya" değil "hayatımda neler oluyor, onu yönetiyorum" duygusuna dayanır.
- Bugünkü ürün bunu üç yerde karşılar: günü yönetmek (Bugün, §1), alanlara göre incelemek (Keşfet lensleri, ADR-0007), kayıtlarına soru sormak (MemoryAskEntry `today_screen.dart:76`; İçgörü "Kayıtlarına sor", §10 #3).
- Sonuç ifadesi (çıkarım, doğrulanmış tek kaynak yok): "Hayatımın neresinde olduğumu ve yaklaşan sorumluluklarımı bir bakışta bilmek." Bugünkü kod bu sonucu yalnız **onaylı fatura/randevu/garanti** için üretir (ADR-0003); diğer yaşam alanlarında "ne oldu / ne olacak" sentezi yoktur (§10 gözlem 1).

### (2) Uygulamayı neden açıyor?

| Neden (talimat T§3.2-A/C) | Bugünkü karşılık | Kanıt |
|---|---|---|
| Bugünün planını görmek | Rutin (≤3) ve öncelik kartları; yalnız veri varsa gelir, boş veride görünmüyor | `today_screen.dart:74,107`; §10 gözlem 1 |
| Hızlıca bir şey kaydetmek (harcama, su, kilo) | CaptureBar + 7 hızlı giriş çipi (ekrana 4'ü sığar, gerisi yatay kaydırmayla) + su düğmeleri | `capture_bar.dart:465`; `today_screen.dart:206-219`; §10 #2 |
| Soru sormak ("faturalarım?") | Bugün'de "Kayıtlarımdan sor" + İçgörü'de "Kayıtlarına sor" | `memory_ask_section.dart:17`; §10 #2,#3 |
| Bir alana dalmak (finans, sağlık) | Keşfet lensleri → alan ekranları | `home_screen.dart:105`; ADR-0007 |
| Yaklaşan ödeme/garanti/randevu | Öncelik kartı (yalnız onaylı aday) | ADR-0003 |
| Ayar, yedek, hafıza yönetimi | Ben (`/settings`) | `settings_screen.dart:37`; §1 |

- Mevcut kanıt "neden açıyor" için kullanıcı verisi içermez (telemetri yok: ADR-0007/0008 maliyet-veri akışı satırları). Yukarıdaki tablo koddan çıkarılmış davranış haritasıdır; gerçek kullanım sıklığı **doğrulanmadı**.

### (3) İlk 5 saniyede ne anlamalı?

- Bugünkü gerçek açılış: `initialLocation: '/home'` (`router.dart:59`; `/`→`/home` :106; onboarding sonrası `/home` :86). İlk ekran **Keşfet**, Bugün değil.
- Keşfet ilk ekranda (§10 #1): "5 alan · 9 Kas" şeridi, arama/takvim/kitap simgeleri, Health Connect kartı, 5 lens kartı. Formu yok (§1, `home_screen.dart:30`).
- Kullanıcı "Bugün" sekmesine geçince (§10 #2): tarih şeridi, 5 alan çipi, CaptureBar, 4 "+" çip, "Kayıtlarımdan sor", Su ve Uyku kartı.
- Talimat T§3.2-A: açılışta cevaplanması gereken 8 soru (bugün ne yapacağım, saat/yer, görevler, tamamlananlar, acil, ne değişti, ne fark edildi, karar). Boş veride bunlardan **hiçbiri** ilk ekranda görünmüyor (§10 gözlem 1); dolu veriyle doğrulanmadı.
- İlk 5 saniyede bugün anlaşılan: "Alanlara girebilirim" (Keşfet) veya "bir şey yazabilirim/kaydedebilirim" (Bugün). "Bugün ne olacak" anlaşılmaz (§10).
- Dikkat: Keşfet'in takvim simgesi takvim değil, Premium kilitli aylık özete gider (§10 #8, `home_screen.dart:64`). İlk bakışta yanlış beklenti kurar.

### (4) En çok hangi ekrana geri dönecek?

| Soru | Bugünkü gerçek | Talimat vizyonu |
|---|---|---|
| Açılış ekranı | Keşfet `/home` (`router.dart:59`) | Bugün "en önemli ekran" (T§3.2-A) |
| Alt bar sırası | Bugün · Keşfet · İçgörü · Ben (`life_main_tabs.dart:11-23`; §2) | Talimat sıra belirtmez; Bugün + Sor + Keşfet ana model (ADR-0007 bağlamı) |
| Alt bar kapsamı | **Global değil**; ekran başına çizilir (`app_shell.dart:18-102`; §2). Alan ekranları `LifeBottomTabBar` kullanır (`atoms.dart:956`) | Doğrulanmadı |
| Sık dönülen yer | En olası aday Bugün (günlük giriş, öncelik, su, rutin); **kanıt yok** (telemetri yok) | Bugün |

- Çıkarım (kanıtsız, işaretli): açılış ile "geri dönülen" ekran ayrışabilir; Bugün sekmesi ikinci sırada, açılış Keşfet'te. Bu ayrım UX-02'nin yanıtlaması gereken boşluktur (§6-1).
- Alan ekranları kendi iç sekmeleriyle çalışır (§10 #9, Finans: Bugün/Portföy/Bütçe/Hedefler/Abonelik); Bugün/Keşfet'ten farklı kalıp.

### (5) Kullanıcının sürekli tekrar ettiği işler neler?

Bugün'ün ilk ekranında **manuel giriş yüzeyi baskın** (§10 gözlem 1). Tekrarlayan işler ve yüzeyleri:

| İş | Yüzey | Kanıt |
|---|---|---|
| Serbest metin / sesle kayıt ("kahve 45, su 500") | CaptureBar (TextField, mikrofon, fiş tarama, gönder) → onay sheet'i | `capture_bar.dart:465,477,483`; onay `capture_confirm_sheet.dart` |
| Kilo, öğün, işlem, pomodoro, ruh hâli, km | 7 hızlı giriş çipi (kilo, öğün, işlem, pomodoro, ruh hâli, km, yaşam merkezi); yatay kaydırmalı satırda ekrana 4'ü sığar; her biri ayrı forma gider | `today_screen.dart:206-219` (`/today/lifecenter` :216); §10 #2 (4 çip görüldü) |
| Su ekleme | +250/+500 ml düğmeleri | §10 #2; `hydration_card.dart` |
| Gün sonu günlüğü | TextField (minLines 3) | `today_screen.dart:248`; §7 |
| Rutin tamamlama | `TodayRoutinesSection(maxItems: 3)` | `today_screen.dart:107` |
| Derin formlar (nadir, ayrıntılı) | `quick_add`, `log_edit`, `finance_quick_entry`, `habits`, `course_form`, `goal_setting`, `AssetFormScreen`, `bloodwork_entry` | §7 |
| Düzeltme/silme | Hafıza satırında × silme; kayıt düzeltme ekranı log_edit | `memory_facts_screen.dart:361`; §7 |

- Hızlı giriş çipleri hedef sayfaya `context.push` ile gider (`today_screen.dart:227`); yani çip, CaptureBar'ın "onay önizlemesi" akışından geçmeyen **ayrı form yoludur**. Çip→aday bağlantısı doğrulanmadı.
- Kayıt yazım yolu: CaptureBar onayı → önce `capture_candidates` (kaynak izi, çift-yazma kapısı) → sonra ölçüm/finans yüzeyleri (ADR-0002 §3; `capture_bar.dart:185`). Çipler bu yolu kullanmaz (kodda bağlantı bulunamadı).

### (6) Hangi bilgiler otomatik gelebilir?

| Kaynak | Bugün durum | Kanıt |
|---|---|---|
| Health Connect / HealthKit okuma | **Çalışır, kullanıcı izniyle**; Android yalnız READ, iOS read-only; bağlı değilse "Bağlan" kartı çıkar (Bugün'de yalnız Sağlık alan çipi seçiliyken, Keşfet'te her zaman) | `health_sync_provider.dart:133`; `AndroidManifest.xml:26-35`; `Info.plist:92`; `today_screen.dart:83-86` |
| Takvim entegrasyonu (EventKit/CalendarContract) | **YOK** (kodda arandı) | §3; §11 |
| Bildirim (yerel hatırlatma) | **Çalışır** (`awesome_notifications`, rutin bildirimi) | `routine_notification_service.dart:36`; §6 |
| Bulut AI aday çıkarımı (`parsed_ai`) | **Kapalı** (`ENABLE_AI_GATEWAY` varsayılan false; `cloudAiEnabled=false`; registry boş, policy disabled) | `ai_config.dart:3-6`; `docs/AI_GATEWAY.md:3-4`; §6 |
| Yerel Gemma | Bağımlılık var; model dosyası/indirme yolu **doğrulanmadı** | `pubspec.yaml:125-126`; §9 |
| Çevrimdışı ayrıştırıcı (regex) | **Çalışır**, her cihazda; kural tabanlı | `offline_parse_service.dart:1-10`; dosya düzeyinde: `capture_bar.dart` (doc yorumu: "Model gerekmez; her cihazda çalışır") |
| Aday ayrıştırıcı (tarih/tür, fatura/randevu/garanti) | **Çalışır**, deterministik saf Dart | ADR-0002 §6 |
| Fiş taraması (OCR) | **Çalışır**, cihazda; sistem izni o an istenir; zorunlu onay | `capture_bar.dart` `_scanReceipt` (:305) |
| Ses → metin | **Çalışır** (`speech_to_text`, `record`); otomatik gönderim yok | `capture_bar.dart` `_toggleVoice` (:400); §6 |
| Ekran widget'ı / kısayol "anlat" | Çalışır (FK7) | `capture_bar.dart` `voiceCaptureRequestProvider` (:443-456) |
| CSV içe aktarma | Var (`/settings/import`) | §1; `your_data_screen.dart:79` |

- Hiçbir otomatik kaynak, kullanıcı onayı olmadan kalıcı yazmaz: `canPersist` onay şartı (ADR-0001 §2). Bu zaten iyi kurulu bir güven kapısıdır.
- Bugün odak seçici (`TodayFocusPicker`) Bugün ekranında çağrılmıyor; yalnız `onboarding_v2_screen.dart:568` ve `settings/today_focus_screen.dart:52` içinde (§11 "doğrulanamayanlar" bu yönde kapanır).
- Çevrimiçi sağlık: `HealthConnectCard` Bağlı değilken: Keşfet'te her zaman (`home_screen.dart:99-101`), Bugün'de yalnız `selected == LifeDomain.health` iken (`today_screen.dart:81-87`); izin reddi Bugün'ü etkilemez (ADR-0003 §6).

### (7) Kullanıcı ne zaman konuşmalı, ne zaman dokunmalı, ne zaman ayrıntıları incelemeli?

Bugünkü yüzeyler üzerinden durum → mod haritası (talimat T§2.2 "önce niyet"; bugünkü karşılık ve boşluk işaretli):

| Durum | Uygun mod | Bugünkü yüzey | Not |
|---|---|---|---|
| Elleri meşgul / hızlı not ("su 500, kahve 45") | Konuş veya yaz | CaptureBar + mikrofon | `capture_bar.dart:465,483`; çalışır, ses otomatik gönderilmez |
| Tek tuşla sayı ekleme (su, kilo) | Dokun | +250/+500 ml; çipler | §10 #2 |
| Soru ("bu ay ne kadar harcadım?") | Konuş/yaz (Sor) | "Kayıtlarımdan sor"; İçgörü "Kayıtlarına sor"; "Beyne sor" (bulut, onaylı) | Yerel sorgu yalnız fatura/randevu/garanti (ADR-0004 §1); genel finans sorusu "unsupported" olabilir (doğrulanmadı) |
| Aday kaydı doğrulama | Dokun (onay/düzelt) | Onay sheet'i | `capture_confirm_sheet.dart`; ADR-0002 |
| Hangi alanda ne var? | Dokun (çip/lens) | Alan çipleri (Bugün), lens kartları (Keşfet) | `today_domain_panel.dart`; ADR-0007 |
| Tarihe/ay/hafta bakmak | İncele | `/weekly` (chevron), `/monthly` (Premium) | **Takvim yok**; Bugün'de gün gezinmesi yok (§3, §10 gözlem 2) |
| Ayrıntılı sağlık/finans | İncele | Alan ekranları iç sekmeleri | §10 #9 |
| Hafıza düzeltme/silme | İncele + dokun | `/settings/ai-memory` | `memory_facts_screen.dart:361` |

- "Konuş" yalnız CaptureBar'da; ses her yerde değil. Soru-yanıt kanalları üç ayrı yerde (Bugün, İçgörü, Beyne sor); tek "Anlat/Sor" girişi yok (§6-4).

### (8) Hangi karmaşıklık gizlenebilir?

| Karmaşıklık | Boyut | Bugünkü konum (derinde / üst düzeyde) | Kanıt / gerekçe |
|---|---|---|---|
| 134 rota | §1 | Derinde: rota kullanıcıya görünmez; ilk seviyede yalnız alan çipleri/lensler | `router.dart`; gezinme Home → alan çipleri |
| 43 Drift tablosu | §6 | Derinde: kullanıcıya görünmez | `app_database.dart:23-68` |
| Hive/Drift ikiliği | §6, §11 | Derinde: kullanıcıya görünmez; göç yok (eğitim görevi ilerlemesi Hive'da) | `daily_task_progress_repository.dart:11`; §3 |
| Tek "görev" entity yok (3 farklı model) | §3 | Derinde: kullanıcıya görünmez; 3 model nedeniyle birleşik "görevler" görünümü yok | `domain/models/education/daily_task_progress.dart:7`; `education_compute_service.dart:28` |
| Premium kapıları | `/monthly`, `/education/analytics` vb. | Üst düzeyde: kilitli ekran Keşfet'te takvim simgesinin arkasında duruyor (§10 #8) | `home_screen.dart:64` |
| Şifreleme, yedek, sürüm, Supabase sync | §6 | Derinde: durum göstergesi yalnız çevrimdışı şeridinde (bkz. 9) | `encrypted_db_migrator.dart:53-56` |
| 5+ çip/segment seti, ≥10 alt-rota/alan | §1 | Kısmen: ayrıntı ekranları derinde; ilk seviyede 5 lens | ADR-0007 |
| Çoklu sağlık alt ekranı (biyoloji, kan, kronik…) | §1 | Derinde: alan ekranı içinde; izin yüzeyi merkezi değil (doğrulanmadı) | §1 Sağlık satırı |
| 14 dil, 17 ARB | ADR-0005/0007 | Derinde: kullanıcıya görünmez | l10n |
| Hızlı giriş çipleri (7 tanım, 4 görüldü) | `today_screen.dart:206-219` | Bugün'ün ilk ekranında üst düzeyde duruyor; 7 çipin 3'ü ekran dışında (kaydırma) | §10 #2 |

- Tablo yalnız bugünkü konumu saptar; hiçbir işlev silinmiş değildir (T§2.5). Gizlenmemesi gerekenler (9) ayrı listelenir.

### (9) Hangi kritik bilgiler asla gizlenmemeli?

| Bilgi | Bugünkü yüzey / kanıt | Durum |
|---|---|---|
| Kaynak ve güvenilirlik | Öncelik kartı dokununca kaynak sheet'i: ham metin, tür, tarih, kaynak, onay zamanı (ADR-0003 §4); hafıza satırında `%güven` ve türetilmiş kaynak çiftleri (`memory_facts_screen.dart:463-496`) | Var; Bugün'de yalnız aday kartlarında |
| Onay bekleyen aday kayıtlar | Onay sheet'i anlık; **bekleyen aday listesi/kutusu yok** (kodda arandı: yalnız `confirmedFor`; ADR-0003 §1 yalnız onaylıyı okur) | Kısmen: onay anında var, "bekleyenler" yüzeyi yok (doğrulanmadı) |
| Yaklaşan ödeme / yenileme | Fatura −7..+14, garanti 0..+30 öncelik kartı (ADR-0003 §3); abonelik yenilemesi `/finance/subscriptions` (§1) | Var, onaylı aday şartıyla; abonelik→Bugün bağlantısı doğrulanmadı |
| Sağlık verisi izni | Health Connect kartı + izin istemi (`health_sync_provider.dart:133`); izin kapatma Ayarlar'da **doğrulanmadı** | Kısmen |
| Doğrulanmamış bilgi etiketi | `grounded:false` bulut yanıtında tutar uyarısı (ADR-0008); ayrıştırıcı güveni <0.7 → "gözden geçir" (ADR-0001 §5); "bilmiyorum" (ADR-0004 §3) | Var |
| Korelasyon ≠ nedensellik | `brainCorrelationFootnote`, `brainInsightNotCausation` (`app_tr.arb:164,195`); nedensellik dili lint testi 14 dilde (commit `75d75acc`, PR #235) | Var |
| Çevrimdışı durum | `app_shell.dart:55-83` genel çevrimdışı şerit | Var |
| Senkron durumu | Bugün üst çubuğunda senkron/bağlantı göstergesi yok: ekranlar sabit `synced` geçer ve rozet çizilmez (`atoms.dart:119-123`; `today_screen.dart:57`); gerçek bağlantı durumu yalnız çevrimdışı şeridinde (`app_shell.dart:55-83`) | Üst çubukta gösterge yok; yalnız çevrimdışı şeridi |
| Silme / dışa aktarma | `/settings/backup`, `/export`, `/import`, `/your-data` (`your_data_screen.dart:75-98`); hesap silme akışı ADR-0006 | Var, Ben sekmesinde derin |
| AI kapalı olduğu | Bulut AI varsayılan kapalı (`ai_config.dart`); kapalı olduğunun Bugün'de açıkça anlatıldığı doğrulanmadı | Doğrulanmadı |
| Teşhis/yatırım tavsiyesi değildir | `brainDisclaimerShort` (`app_tr.arb:140`); İçgörü ekranı (§10 #3) | Var |

## 2. Temel UX kararı (T§3.1): "manuel giriş birincil değildir"

**Bugünkü durum.** Boş veride Bugün'ün görünen ilk bölgesi tamamen giriş odaklı (§10 gözlem 1):

| Bileşen | Tür | Kanıt |
|---|---|---|
| CaptureBar (yaz/ses/fiş/gönder) | Giriş (aday yoluyla) | `today_screen.dart:69`; `capture_bar.dart:465` |
| 7 hızlı çip (ilk 4'ü ekranda: + kilo, + öğün, + işlem, + pomodoro; gerisi kaydırmayla) | Manuel form kapısı | `today_screen.dart:207-212`; §10 #2 |
| "+" düğmesi (üst) | Manuel giriş | §10 #2 |
| +250/+500 ml düğmeleri (Su kartı) | Manuel sayaç | §10 #2 |
| Gün sonu günlüğü TextField | Serbest metin | `today_screen.dart:248` |
| Ruh hâli düğmesi | Manuel | `today_screen.dart:101` |
| Öncelik kartları (≤ onaylı aday kadar) | **Çıktı** | `today_screen.dart:74`; ADR-0003 |
| Rutin listesi (≤3) | Karma (görev gösterir, tamamlama dokunuşu) | `today_screen.dart:107` |
| Günün özeti | Çıktı | `today_screen.dart:112` |

Açılış ekranı Keşfet'tir ve formsuzdur (§1 `home_screen.dart:30`); yani T§3.3 ilk madde ("açılışı formlarla doldurmak") açılış ekranı için karşılanmıyor, Bugün için kısmen ihlal (bkz. §4).

**Korunan (manuel girişin gerçek rolü):**
- Düzeltme: onay sheet'i düzenleme kaydı tutar (ADR-0001 `EditRecord`; ADR-0002 açık sınır: elle düzeltilen satır çipi yok).
- Tamamlama: eksik zorunlu alanlı aday onaylanamaz (ADR-0001 §2); eksik veri tamamlama onay sheet'inde.
- Aday onayı: aday kalıcı olmadan `canPersist` false (ADR-0001 §2); tek onay ile yazım (`capture_bar.dart:185`).
- Derin formlar (T§3.1 "kayıt oluşturabilmeli"): §7 listesi, kaldırılmadı.

**İkincil olması gerekenler (bulgu, tasarım değil):** hızlı giriş çipleri ve +düğmeleri, T§3.1'e göre birincil olmaması gereken yüzeylerdir; bugün birincildir. Bunun sonucu: Bugün "ne oldu / ne olacak"tan önce "ne gireceksin" sorusunu sorar.

**Mevcut "otomatik" tarafın gerçek gücü:** onaylı aday → öncelik kartı zinciri çalışır, ama aday kaynağı **kullanıcının yazdığı/ses/fişi**dir; sağlık verisi dışında dış kaynak (takvim, e-posta, banka) yok (bkz. 1-6). Yani "manuel olmayan" giriş bugün büyük ölçüde "yarı-manuel (yaz→ayrıştır→onayla)".

## 3. T§3.2 A–F alanlarının mevcut karşılıkları

| Alan | Talimatın istediği | Bugünkü karşılık (ekran/dosya:satır) | Durum | Boşluk |
|---|---|---|---|---|
| **A. Bugün** | 8 soru (yapılacak, saat/yer, görev, tamamlanan, acil, ne değişti, ne fark edildi, karar); tamamlanan/yaklaşan/öneri/doğrulanmış ayrımı; gerçekleşmemişi gerçekleşmiş gösterme | `/today` `today_screen.dart:28,65-118`: CaptureBar, öncelik kartı, rutin ≤3, günün özeti, su/uyku kartı (§10 #2) | **KISMİ** | Saat/yer/etkinlik, tamamlananlar, "bugün ne değişti" boş veride görünmüyor (§10 gözlem 1); tek "görev" modeli yok (§3); "karar" yüzeyi yok (doğrulanmadı) |
| **B1. Günlük görünüm** | Gün görünümü | Bugün tek gün; tarih yalnız başlık metni (`today_screen.dart:56,190`; §10 #2) | **KISMİ** | `todayDateProvider` StateProvider (`health_entry_providers.dart:20`) ama değiştiren UI bulunamadı; gün gezinmesi yok |
| **B2. Haftalık görünüm** | Hafta görünümü | `/weekly` (`weekly_screen.dart:33`, chevron :183,204) | **KISMİ** | Özet ekranı; takvim değil, görev/etkinlik göstermez (doğrulanmadı) |
| **B3. Aylık görünüm** | Ay görünümü | `/monthly` Premium kilitli (§10 #8) | **KISMİ** | Premium kapısı; takvim yerine özet; Keşfet'teki takvim simgesi buraya gider |
| **B4. Uzun ufuk** | İsteğe bağlı uzun ufuk | `/life/quarterly-plan`, `/vision` (§1 Yaşam) | **KISMİ** | Takvim bağlantısı yok; plan ekranları, ufuk gezinmesi değil (içerik doğrulanmadı) |
| **B5. Tarihe hızlı geçiş** | Herhangi tarihe geçiş | `showDatePicker` yalnız form içinde, 12 dosya (§3); `table_calendar` bağımlı, kullanım 0 (`pubspec.yaml:76`) | **YOK** | Gün/ay seçici, yarına geçiş yok |
| **B6. Erteleme / yeniden planlama** | Tamamla, ertele, yeniden planla | Rutin tamamlama var (`today_screen.dart:107`); ertele/yeniden planla kodda bulunamadı (arama: `today`, `routines`) | **YOK** (erteleme) | Rutin tamamlama dışında yok |
| **B7. Planlanan–gerçekleşen ayrımı** | Planlı ve gerçekleşen ayrı | Aday kayıt kaynak izi `parsed_ai/user_manual…` (ADR-0001 §3) ama plan/gerçek ayrımı yok; `CaptureSource.calendar` sabit kayıtlı, çağıran yok | **YOK** | Randevu adayı "planlanan"dır ama gerçekleşme durumu yok (ADR-0003 §3: geçmiş randevu kart vermez) |
| **B8. İzinli takvim bağlantısı** | Eşitleme | `CaptureSource.calendar` yalnız ad (ADR-0001 §3); EventKit/CalendarContract kodda yok (§3) | **YOK** | Android yalnız sağlık READ (§11); takvim izni ve bağlantı yok |
| **C. Anlat / Sor** | Doğal dil/ses; niyet anla; eksik sor; düzeltme; yalnız soruysa kayıt açma | CaptureBar (`capture_bar.dart:465,483`) + onay sheet'i; "Kayıtlarımdan sor" (`memory_ask_section.dart:17`); `/ai-journal` (§1); "Beyne sor" (`brain_insights_screen.dart:456`) | **KISMİ** | Tek giriş yok: yazı ve soru ayrı yerde; niyet ayrımı (kayıt mı soru mu) otomatik değil (doğrulanmadı); ses var; çok turlu mentör E2E açık (§11) |
| **D1. Finans** | Gelir-gider, işlem, bütçe, abonelik, borç, birikim, yaklaşan ödeme, nakit akışı, senaryo | `/finance` (`finance_screen.dart:25`) + `/portfolio /budget /goals /quick-entry /subscriptions` (§1) | **KISMİ** | Segmentler var (§10 #9); borç, senaryo karşılaştırma, nakit akışı kodda arandı: doğrulanmadı; para birimi kaynağı doğrulanmadı (§10) |
| **D2. Sağlık** | İzinli veri, aktivite, uyku, rutin, geçmiş, güvenilir eğilim | `/health` + 11 alt rota (§1); HealthSync (`health_sync_provider.dart`) | **VAR** | İzin durumu merkezi görünürlüğü doğrulanmadı |
| **D3. Eğitim / İş** | Hedef, plan, proje, görev, tamamlanan, gelişim | `/education` + courses/pomodoro/weekly-plan/history (§1); `education_routes.dart:95` | **KISMİ** | "İş/proje" ayrı yok; 3 görev modeli (§3); eğitim görevi ilerlemesi Hive'da (§11) |
| **D4. Yaşam** | Rutin, alışkanlık, günlük kayıt, hedef, değerlendirme | `/life-dashboard` + habits/goals/gratitude/meditation… (§1) | **VAR** | — |
| **D5. Varlıklar** | Araç, cihaz, garanti, sigorta, bakım, abonelik, yaşam döngüsü | `/assets` + `PhysicalAssets`, `AssetMaintenanceRecords`, `AssetReminders` tabloları (§6); garanti adayı (ADR-0002) | **KISMİ** | Sigorta, abonelik→varlık bağlantısı doğrulanmadı |
| **E. Değişimler ve içgörüler** | Geçen haftadan beri, yaklaşanlar, düzen değişimi, ertelenen hedef, olası ilişki, tutarsızlık; kaynak + güvenilirlik; korelasyon≠nedensellik | İçgörü `/insights/cross-domain` (≥5 ortak gün; §10 #3); `/brain/insights`; ADR-0008 tutar uyarısı; `brainCorrelationFootnote` (`app_tr.arb:164`); nedensellik lint #235 (commit `75d75acc`) | **KISMİ** | "Geçen haftadan beri" zaman farkı görünümü yok (doğrulanmadı); kaynak+güven var içgörü/hafızada (`memory_facts_screen.dart:463-496`); tutarsızlık gösterimi doğrulanmadı |
| **F1. Hafıza gör/düzelt** | Neyi bildiğini gör, düzelt | `/settings/ai-memory` liste, ekle (composer), sil, filtre (`memory_facts_screen.dart:77-361`) | **VAR** | Düzenleme (satır içi) doğrulanmadı; ekle+sil var |
| **F2. Silme** | Veri silme | `/settings/backup`, hesap silme, hafıza × (ADR-0006) | **VAR** | `capture_candidates` yedekte yok (ADR-0006 b) |
| **F3. Dışa aktarma** | Dışa aktar | `/settings/export`, `/import` (`your_data_screen.dart:75-98`) | **KISMİ** | Adaylar dışa aktarmada yok (ADR-0006 b) |
| **F4. İzin kapatma** | İzinleri kapat | Health Connect izni sistem düzeyinde; uygulama içi "kapat" yüzeyi doğrulanmadı; Bugün odak seçimi `/settings/today-focus` | **KISMİ** | İzin merkezi yok (doğrulanmadı) |
| **F5. Yerel/bulut seçimi** | Yerel/bulut davranışı | `/your-data` anlatı (`your_data_screen.dart:49-52`), AI varsayılan kapalı, bulut yalnız onaylı istek (`brainSettingsDisclaimerPlain` `app_tr.arb:402`); Supabase sync `encrypted_sync_repository.dart:348` | **KISMİ** | Seçim anahtarı vs. yalnız bilgi ekranı: doğrulanmadı |

## 4. T§3.3 "istenmeyenler" (7/7)

| # | İstenmeyen | Bugün var mı? | Kanıt |
|---|---|---|---|
| 1 | Açılışı manuel formlarla doldurmak | **Kısmen.** Açılış Keşfet (formsuz); Bugün'ün ilk ekranı CaptureBar + 7 çip (4'ü görünür) + "+" + su düğmeleri ile giriş ağırlıklı | `router.dart:59`; `home_screen.dart:30`; §10 gözlem 1 |
| 2 | Günlük kullanım için tüm alanlara tek tek kayıt şart koşmak | **Hayır (zorunlu değil), ama teşvik var.** Hiçbir yüzey zorunlu kılmaz; çipler ve boş "Henüz uyku kaydı yok" kartı dolum çağrısı yapar | §10 #2; `today_screen.dart:207-212` |
| 3 | Kaynağı olmayan AI içgörüsü | **Hayır.** Bulut AI varsayılan kapalı; hafıza yanıtları yalnız onaylı kayıttan, kaynaklı; kaynaksız bulut yanıtı uyarılı | `ai_config.dart:3-6`; ADR-0004 §3; ADR-0008 |
| 4 | Sürekli puan / performans yargısı | **Kısmen.** Karakter ekranı "trait skorları" otomatik hesaplar (`lifeCharacterFooter`, `app_tr.arb:1550`); Bugün'de puan yok (§10 #2); diğer ekranlardaki puan kullanımı taranmadı | `/life/character` (§1); doğrulanmadı |
| 5 | Takvimi ikincil/zor bulunan özelliğe dönüştürmek | **Evet.** Takvim ekranı yok; takvim simgesi kilitli aylık özete gider | §3; §10 #8; `pubspec.yaml:76` |
| 6 | Finans/sağlık analizini sadeleştirme bahanesiyle kaldırmak | **Hayır.** `/finance` (5 segment), `/health` + 11 alt rota duruyor | §1; §10 #9 |
| 7 | Onaysız geri alınması zor işlem | **Hayır (aday yolunda).** Onay `canPersist` zorunlu; çift-yazma kapısı; hesap silme akışı ADR-0006. Kaydedilmemiş form koruması yok (`PopScope` 0, §2) ama bu veri yazmaz | ADR-0001 §2; ADR-0002 §2; ADR-0006; §2 |

## 5. T§3.4 tasarım testi (7/7): rehber okumadan yeni kullanıcı başarabilir mi?

| # | Görev | Yanıt | Gerekçe ve kanıt |
|---|---|---|---|
| 1 | Bugünkü görevlerini bulabilmek | **Kısmen** | "Bugün" sekmesi alt barda (`life_main_tabs.dart:11-23`) ama açılış Keşfet (`router.dart:59`); Bugün'de rutin ≤3 ve öncelik kartları yalnız veri varsa gelir (`today_screen.dart:74,107`); görev tek model değil (§3). Boş veride görünür görev yok (§10 gözlem 1) |
| 2 | Yarının takvimine geçebilmek | **Hayır** | Bugün'de gün gezinmesi yok; `todayDateProvider`'ı değiştiren UI bulunamadı (`health_entry_providers.dart:20`); takvim ekranı yok (§3); tarih yalnız metin (§10 #2) |
| 3 | Gelecek ayın herhangi bir gününü incelemek | **Hayır** | `table_calendar` kullanımı 0 (§3); `/monthly` Premium kilitli ve özet (§10 #8); tarih seçici yalnız formlarda (§3) |
| 4 | Doğal dilde yeni etkinlik oluşturmak | **Kısmen** | "Yarın 14.00'te toplantı" CaptureBar'a yazılabilir; ayrıştırıcı tarih+randevu türünü çıkarır (ADR-0002 §6: "randevu", bugün/yarın), saat bilgisi saklanıyor mu doğrulanmadı; etkinlik takvimde görünmez (§3), yalnız öncelik kartında randevu (+14 gün, ADR-0003 §3) |
| 5 | Geçmiş harcama/sağlık bilgisine ulaşmak | **Evet** | `/finance` (işlemler, §10 #9), `/health`, `/health/timeline` (§1); Keşfet lensleri (ADR-0007). Ulaşım 2 dokunuş (Keşfet → lens). Segment adları görünür |
| 6 | LifeOS'un bilgiyi nereden öğrendiğini görmek | **Kısmen** | Aday kartında kaynak sheet'i (ADR-0003 §4); hafıza satırında `%güven` ve kaynak (`memory_facts_screen.dart:463-496`); ama yol Ben→Hafıza gibi derin (`settings_screen.dart:108-115`); ana ekranlarda kaynak etiketi yok |
| 7 | Hatalı bilgiyi düzeltebilmek | **Kısmen** | Onay sheet'inde düzeltme (ADR-0001 `EditRecord`); hafıza × silme (`memory_facts_screen.dart:361`); onaylanmış adayı sonradan düzeltme yolu doğrulanmadı; elle düzeltilen satır çipi yok (ADR-0002 açık sınır) |

Simülatör gözlemleri §10 #1–9; kod yolu `today_screen.dart`, `capture_bar.dart`, `memory_facts_screen.dart`, `your_data_screen.dart` okunarak doğrulandı.

## 6. Çıkarımlar (UX-02 için; ≤10, yalnız bulgu)

1. **Açılış ≠ vizyon.** Açılış Keşfet (`router.dart:59`); talimatın "en önemli ekranı" Bugün ikinci sekmede. Hangi ekranın "ilk ekran" sayılacağı yanıtsız (soru 4).
2. **Bugün boş veride 8 soruya cevap vermiyor** (saat/yer, tamamlananlar, acil, ne değişti): bölümler veri yoksa hiç çizilmiyor (§10 gözlem 1). Dolu veride görünümü doğrulanmadı.
3. **Takvim bütünüyle eksik** (B1–B8: 1 KISMİ'den fazlası YOK): gün gezinmesi, tarihe atlama, erteleme, planlanan/gerçekleşen, izinli bağlantı. Keşfet'teki takvim simgesi takvim değil (§10 #8).
4. **Tek "Anlat/Sor" kapısı yok.** Kayıt (CaptureBar), soru (Bugün/İçgörü/Beyne sor) ve günlük (AiJournal) ayrı; niyet ayırımı otomatik değil.
5. **Manuel giriş baskın ve onay yolundan geçmeyen çipler var:** hızlı çipler form açar, aday/kaynak izi kapısına girmez (§2; ADR-0002).
6. **"Görev" kavramı bölünmüş:** eğitim görevi (Hive), Routines/Programs (Drift), `TaskWithProgress` (§3); birleşik "bugünkü görevler" yüzeyi için veri modeli tek değil.
7. **Dış otomatik kaynak yok:** takvim, e-posta, banka yok; yalnız sağlık okuma, bildirim ve OCR; bulut AI kapalı (§1-6). "Otomatik gelen" bilgi bugün yarı-manueldir.
8. **Güven göstergeleri dağınık:** üst çubukta senkron/bağlantı göstergesi yok (rozet çizilmiyor, `atoms.dart:119-123`); durum yalnız çevrimdışı şeridinde (`app_shell.dart:55-83`); kaynak sheet'i yalnız aday kartında; bekleyen aday yüzeyi yok.
9. **Premium kapıları keşfedilebilirliği kırıyor:** takvim simgesi → `/monthly` kilidi (§10 #8); `/education/analytics` Premium (§1).
10. **Çelişkiler/belirsizlikler:** README Gemini/HealthKit write/SQLCipher ifadeleri koddan sapmış (§9); Gemma model yolu, dolu veride Bugün, para birimi kaynağı (`$`, §10), Settings geri akışı, öncelik kartı `take(5)` doğrulanmadı (§11); nedensellik lint'i yalnız korelasyon bulgusu metinleri için (PR #235), diğer AI çıktıları için doğrulanmadı.
