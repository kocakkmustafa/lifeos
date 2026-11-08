# DECISIONS — LifeOS (YULA icra kararları / ADR)

Kaynak talimat: Dört Ürün Ana Talimatı (2026-11-08) §4, §5. Her karar: bağlam, karar, sonuç, geri alma.

## ADR-0001 — Capture aday + kaynak izi sözleşmesi (LIFE-P0-02)

- **Tarih / durum:** 2026-11-08 · Önerildi (PR incelemesinde kabul edilir).
- **Bağlam:** Mevcut `CapturedEntry` (`lib/domain/compute/quick_capture_parser.dart`) yalnız `type, amount, unit, raw, confident` taşır; kaynak, kaynak başvurusu, onay ve düzenleme izi yoktur. Capture'da fatura/randevu/garanti/dekont türleri yoktur. Aynı dekont iki kez yazılırsa bunu yakalayan bir sözleşme yoktur (AUDIT-01, senaryo 1–2).
- **Karar:**
  1. Yeni saf-Dart sözleşme `lib/domain/capture/capture_candidate.dart`: `CaptureCandidate`, `SourceProvenance`, `EditRecord`, `CandidateKind`, `CaptureSource`, `DuplicateVerdict`, `checkDuplicate`. `domain/` kuralı gereği data/Drift importu yoktur.
  2. Aday onaylanmadan `canPersist` false'tur. Eksik zorunlu alanlı aday (tutarsız gider, tarihsiz fatura/randevu/garanti, `unknown` tür) `confirm` ile onaylanamaz; sessiz düzeltme/uydurma yok.
  3. Kaynak adları `user_manual, import_csv, healthkit, calendar, photo_ocr, parsed_ai` (ana talimat §5.2) sabit `wireName` ile saklanır.
  4. Çift yazma: aynı `source + sourceRef` (boş başvuru "yok" sayılır) için `checkDuplicate` `identicalSource` döner; içerik parmak izi (tür, tutar 2 hane, birim küçük harf, yerel takvim günü; tarihli belge türlerinde ham metin hariç, diğerlerinde Türkçe-güvenli normalize ham metin dahil) aynıysa `possibleTwin` döner ve karar kullanıcıdadır. Aynı belgenin iki ayrı fotoğrafı (farklı hash) bu yüzden olası ikiz olarak yakalanır. UTC verilen an yerel güne çevrilir.
  4b. **Zorunluluk sınırı:** `checkDuplicate` ve `canPersist` yalnız karar verir; bu PR'da hiçbir yazıcıyı zorunlu kılmaz (çağıran yok). "Bakiye iki kez etkilenmez" garantisi, kalıcı katmanın yazım işleminin içinde `checkDuplicate`'i çağırıp `identicalSource`'ta reddetmesiyle LIFE-P0-03'te sağlanır ve orada test edilir. Aynı ref'li iki bekleyen aday ikisi de onaylanabilir; kapı yazım anındaki denetimdir.
  5. `CapturedEntry` değişmez; `CaptureCandidate.fromCapturedEntry` geriye uyumlu köprüdür. `confident == false` → güven 0.4 (< eşik 0.7, "gözden geçir").
  6. Zorunlu alanlar: gider/gelir/su/uyku/kafein/antrenman/adım/ruh hâli için sonlu ve pozitif miktar (ruh hâli 1–5); fatura/randevu/garanti için tarih; `unknown` tür hiç. Fatura ve dekont için tutar **bilinçli olarak isteğe bağlıdır** ("12'sinde internet faturam var"). Reddedilmiş aday ne onaylanır ne düzenlenir. Onay anı `confirmedAt` ile izde saklanır; `canPersist` durum + kullanıcı onayı + onay anı ister. Açık sınırlar: public kurucu ile onay durumu elle kurulabilir (kalıcı katman yalnız `canPersist` kabul eder); aynı günde yalnız saati değişen düzenleme iz yazmaz; bir alan null'a çekilemez.
  7. **Para birimi:** aday para birimi taşımaz; `unit` ayrıştırıcıdan gelir ve "kahve 85 usd" şu an `tl` çıkabilir. Para birimi uyumu (`captureCurrencyMatches`) LIFE-P0-03'te köprülenir; bu PR'da değil.
- **Kapsam dışı (bu PR):** Drift tablosu/migrasyonu, `schemaVersion` artışı, UI değişikliği, `canonical_fact` ve `notification_event` türleri. Gerekçe: şema değişikliği tek başına geri alınması pahalı bir iştir; önce sözleşme testle kilitlenir.
- **Sonraki adım ve geri alma:**
  - Kalıcı yazım, LIFE-P0-03'te ekleneceği tablo `capture_candidates` (kaynak/ref/güven/onay/izi sütunları) ile yeni tablo olarak gelir: eski kayıtlar etkilenmez, `schemaVersion` bir artar, geri alma = tabloyu bırakıp sürümü geri almak (veri yalnız yeni tabloda olduğundan kayıp yoktur). Bu plan LIFE-P0-03 bileti içinde yeniden doğrulanır.
  - Bu PR'ın geri alınması: dosyaları silmek yeterlidir; hiçbir çağıran yoktur (özellik bayrağı gerekmez).
- **Maliyet / veri akışı / izin:** yeni maliyet 0; yeni veri akışı yok; yeni izin yok.

## ADR-0002 — Aday kalıcı yazımı ve onay yolu (LIFE-P0-03)

- **Tarih / durum:** 2026-11-08 · Önerildi (PR incelemesinde kabul edilir).
- **Bağlam:** ADR-0001 4b kapıyı yazım anına bıraktı. Mevcut hızlı kayıt onayı `CapturedEntry` ile çalışıyor, fatura/randevu/garanti/dekont türleri ve tarih yok.
- **Karar:**
  1. **Tablo:** `capture_candidates` (Drift v23, additive). Yalnız `canPersist` olan (onaylı, eksiksiz) adaylar yazılır. `owner_ref` (finans A/1 ile aynı: `guest`/`acct:<scope>`) zorunlu; karşılaştırma yalnız aynı sahip içindedir. Veritabanı ayrıca `(owner_ref, source, source_ref)` benzersiz anahtarını tutar (yarış durumunda sert kapı).
  2. **Kapı:** `CaptureCandidateStore.write` çift-yazma denetimini ve yazımı tek işlemde yapar. `identicalSource` → reddedilir; `possibleTwin` → yalnız belge türlerinde (`CandidateKind.isDocument`) sorulur, ölçüm/finans satırları ("su 250" iki kez) meşru tekrardır.
  3. **Sıra:** `CaptureCommitService`: önce aday satırı, sonra (yalnız ölçüm/finans türlerinde) mevcut yüzeyler. Aşağı akış patlarsa satır geri alınır; böylece yeniden denemede çift etki ya da "satır var, bakiye yok" oluşmaz.
  4. **Para birimi (ADR-0001 madde 7):** `captureCandidateCurrencyMatches` tüm partiyi yazımdan ÖNCE doğrular; çelişen tek satır tüm yazımı durdurur (`CaptureCurrencyChanged`). Tutar dönüştürülmez.
  5. **Fatura/dekont finans kaydı değildir:** onaylanan fatura/randevu/garanti/dekont adayı yalnız `capture_candidates`'a yazılır; gider/gelir olarak finans tablolarına GİTMEZ. Bir dekontun bakiyeyi etkilemesi ayrı ve açık bir adımdır (içe aktarma, LIFE-P1-01). Gerekçe: dekont çoğu zaman zaten kaydedilmiş bir harcamanın belgesidir; sessizce ikinci gider yazmak §5.4/2'yi ihlal ederdi.
  6. **Ayrıştırıcı:** `parseCaptureCandidates` (saf Dart, deterministik): tarih (ISO, "12 Kasım [yıl]", "Nov 12", `12/11`, bugün/yarın/dün, hafta günü), yılsız tarihte fatura/randevu/garanti için en yakın gelecek, dekont için en yakın geçmiş gün (aynı yıl içindeyse güven 0.8; yıl atlıyorsa 0.6 → varsayılan seçili gelmez); fatura no, adet/süre ve iki haneli yıl tutar/tarih sayılmaz; "pazar" belirsiz sayılır; gün/ay belirsizliği, binlik ayırıcı belirsizliği, çoklu tutar/tarih/tür düşük güven (0.5–0.6) ve varsayılan seçili gelmez; tarih yoksa onaylanamaz. Legacy `parseQuickCapture` davranışı değişmedi; yalnız bölme işlevi paylaşıldı, " and " ayırıcısı yalnız aday yolunda açık.
  7. **Hesap silme:** `FinanceOwnerPurge` aynı işlemde `capture_candidates` satırlarını siler ve sayar.
- **Açık sınırlar:** yedek/geri yükleme ve dışa aktarma bu tabloyu henüz özel olarak sınamıyor (LIFE-P0-06); "kahve 85 usd" ayrıştırıcıda `unit: tl` çıkar ama para birimi kapısı reddeder (yazılmaz); fiş taraması `sourceRef` üretmez, bu yüzden aynı fişin ikinci taraması yalnız olası ikiz (içerik + fiş günü) olarak yakalanır ve kullanıcıya sorulur; sheet'te kullanıcının elle düzelttiği satır "kontrol et" çipini kaybeder (başka bir belirsizlik nedeni de dahil: çoklu tür/tutar); "kaydedildi" bildirimi fatura/randevu satırlarını da sayar (bakiyeye işlenmedikleri ayrı metinle söylenmez); yazma ortasında ikinci sink patlarsa ilk sink'in yazdığı satır geri alınmaz (eski `QuickCaptureApplyService` davranışı; taslak "belirsiz" kilidine alınır); sürüm düşürme (v23 veritabanını eski uygulamada açma) doğrulanmadı.
- **Geri alma:** `capture_candidates` tablosunu bırakıp `schemaVersion`'ı 22'ye çekmek (veri yalnız bu tabloda); ayrıştırıcı/sheet değişikliği PR'ın geri alınmasıyla kalkar. Özellik bayrağı yok.
- **Maliyet / veri akışı / izin:** yeni maliyet 0; ağ akışı yok; yeni izin yok. Yeni yerel kişisel veri tablosu (ham metin, tutar) cihazdadır.


## ADR-0003 — Bugün öncelik kartları (LIFE-P0-04)
- **Bağlam:** Bugün config tabanlı bir kontrol listesiydi; "neden şimdi" gerekçesi ve kaynak izi yoktu. LIFE-P0-02/03 onaylı aday + kaynak izini verdi.
- **Karar:** `lib/domain/today/priority/` saf Dart sıralayıcı (`TodayPriorityRanker`) + `TodayPriorityService` (yalnız `CaptureCandidateStore.confirmedFor(ownerRef)`) + `todayPriorityCardsProvider`; `TodayScreen`'de küçük bir bölüm. Config tabanlı akışa dokunulmadı; yeni şema yok.
  1. **Kaynak:** yalnız ONAYLI fatura/randevu/garanti adayları (reddedilmiş/onaysız/onay anı yok → kart yok); sahip kapsamlı.
  2. **Skor (tam sayı):** aciliyet + tür ağırlığı (fatura 30, randevu 25, garanti 10) + hedef artısı (+15, odak türü) + güncellik (onay ≤48 sa +5, ≤7 gün +2). Fatura: gecikmiş `100+min(gün,7)`, bugün 100, ileride `100−6·gün`; garanti `100−3·gün`. Eşitlikte erken tarih, sonra kaynak kimliği; girdi sırası etkisiz. En çok 5 kart.
  3. **Pencere:** fatura −7..+14 gün; randevu bugün..+14 (geçmiş randevuda yapılacak iş yok → kart yok); garanti 0..+30 (bitmiş garanti kart vermez). Gün farkı yerel takvim günüyle (DST testli).
  4. **Gerekçe/kaynak:** yapısal kod + gün sayısı; metin arayüzde l10n ile (14 dil, ICU plural). Dokununca kaynak sheet'i: ham metin, tür, tarih, kaynak, onay zamanı. Boş durumda bölüm hiç çizilmez.
  5. **Yaşam döngüsü:** sağlayıcı `financeOwnerEpochProvider`'ı izler (hesap/misafir değişimi, silme/geri yükleme) ve gece yarısı yeniden kurulur; CaptureBar onayından sonra yenilenir.
  6. **Sağlık:** servis sağlık verisi/iznini hiç okumaz; izin reddi Bugün'ü etkilemez. Depo hatası yutulur (debug günlüğü), liste boş döner.
- **Açık sınırlar:** (a) "kullanıcının seçtiği hedef" girdisi (`focusKinds`) algoritmada var ve testli ama üretimde bağlı değil — OnboardingState'te hedef alanı yok; hedef ayarı gelince bağlanır (kurucu/yönetici kararı gerekir). **ADR-0005 ile bağlandı** (LIFE-P0-04b). (b) Tür ağırlığı farklı türlerde tarih yakınlığını bir ölçüde ezer (bugün biten garanti, 3 gün sonraki faturanın altında kalır); bilinçli tasarım. (c) Kaynak kimliği türetilmiştir (`confirmedFor` satır id'si vermez). (d) Rutin/sağlık kartları bu bölümde yoktur.
- **Geri alma:** PR'ı geri almak; şema, bayrak, migration yok.
- **Maliyet / veri akışı / izin:** maliyet 0; yeni ağ/veri akışı yok; yeni izin yok.


## ADR-0005 — Bugün odak alanları (LIFE-P0-04b)
- **Bağlam:** ADR-0003 sıralayıcının `focusKinds` girdisini (+15 puan) üretimde bağlı bırakmıştı; OnboardingState'te hedef alanı yoktu. Project orchestration (ürün/teknik tercih): atlanabilir çoklu seçim.
- **Karar:** Kullanıcıya görünen üç odak alanı: Faturalar, Randevular, Garantiler (`TodayFocusArea` → `CandidateKind.bill/appointment/warranty`; başka tür yok). Boş seçim = "genel sıralama": hiçbir artı yok, mevcut sıra aynen.
  1. **Saklama:** sahip kapsamlı Hive `app_meta` dilimi (`scopes[<sahip>].todayFocusAreas`, `HiveTodayFocusStore`); yeni Drift şeması/migration yok. Eski kayıtta alan yoksa boş. Hesap değişince başka sahibin seçimi görünmez.
  2. **Silme:** "verilerimi sil"/hesap silme `HiveService.clearAllUserData` sahip dilimini siler; testli (`hive_today_focus_store_test.dart`). Cihaz-yerel SharedPreferences kullanılmadı çünkü o yol silme akışlarında temizlenmiyor.
  3. **Sağlayıcı:** `todayFocusAreasProvider` (sahip dönemini izler); `todayPriorityCardsProvider` onu izler, seçim kaydedilince kartlar yeniden hesaplanır. Okuma hatası = boş küme; Bugün düşmez. Bölümün "kart yoksa/yükleniyorsa hiçbir şey çizme" kuralı korunur.
  4. **Arayüz:** onboarding ekran 2'de (niyet) niyet kartlarının altında isteğe bağlı çip satırı; yeni adım eklenmedi (7 adımlı akış, ilerleme etiketleri ve testler bozulmadı). "Devam" seçimi yazar; seçim yoksa ya da "Şimdilik geç" ile bitince hiçbir şey yazılmaz. Ayarlar > "Bugün odak alanları" (`/settings/today-focus`): aynı çoklu seçim + Kaydet; boş kaydedilebilir. Çipler `FilterChip` (selected + tap semantiği).
  5. **l10n:** 10 yeni anahtar, 17 ARB.
- **İnceleme düzeltmeleri:** onboarding'de seçim yazıldıktan sonra geri dönüp kaldırılırsa boş küme yazılarak temizlenir (`_focusPersisted`; hiç seçilmediyse hiçbir şey yazılmaz). `save` sahip dönemini yazım öncesi/sonrası karşılaştırır, değiştiyse yeni sahibin durumuna dokunmaz; ilk-okuma yarışında yazılan değer build sonucunu ezer. Ayarlar'da saklı seçim okunana dek çipler kapalı. Çift dokunuşta `_seeding` koruması odak yazımından önce alınır. Store sağlayıcısı `lib/app/di/repository_providers.dart` altında (override adı `todayFocusStoreProvider` aynı).
- **Açık sınırlar:** (a) Yedek/geri yükleme ve dışa aktarma bu tercihi özel olarak sınamıyor (LIFE-P0-06). (b) Ayarlar'da Kaydet'e basmadan çıkınca taslak sessizce düşer. (c) Sahip dönemi yenilemesinde sağlayıcı yeniden yüklenirken önceki değeri `.value` ile tutar; `TodayPrioritySection` yüklenirken hiçbir şey çizdiği için bu pratikte kapalıdır. (d) Odak yalnız +15 puandır; tür ağırlığını tamamen ezmez (ADR-0003 b). (e) Hedef (goal) takibi/rutinler kapsam dışı.
- **Geri alma:** PR'ı geri almak; şema, bayrak, migration yok. Hive'daki `todayFocusAreas` anahtarı zararsız kalır.
- **Maliyet / veri akışı / izin:** maliyet 0; yeni ağ/telemetri yok; yeni izin yok; veri yalnız cihazda.
