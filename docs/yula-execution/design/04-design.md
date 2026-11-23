# LIFE-UX-03 — LifeOS ayrıntılı tasarım (Aşama 5): Hibrit "Gün Nehri"

Bilet: LIFE-UX-03 · Talimat: `40 Referanslar/📑 Dört Ürün Arayüz ve Deneyim Talimatı (2026-11-09).md` §7 Aşama 5 · Karar: [ADR-D01](./ADR-D01-arayuz-konsepti.md) · Kapsam: yalnız tasarım; kod, tema, renk, şema değişmez.

Atıf: **UX-01 §n** = [01-audit.md](./01-audit.md) · **UX-01/M §n** = [02-mental-model.md](./02-mental-model.md) · **UX-02 §n** = [03-concepts.md](./03-concepts.md) · **T§n** = talimat · **ADR-000n** = `DECISIONS.md` · **ADR-D01/D02** = tasarım kararı (D02 henüz yazılmadı: ADR-D01'in "bırakıldı" dediği konular). **v1/v2:** üreticisi (mevcut servis) olmayan satır v1'de çizilmez ve "v2/ADR-D02" diye etiketlidir. "Açık/karar gerekli" = tasarım ekibi karar vermedi. "Kurucu" = ticari/lisans/harcama kararı, burada alınmaz.

Okuma kuralı: sayılar tahmindir ve "hedef" diye işaretlidir; ölçülmemiştir. Dolu veriyle çalışan ekran görünümü doğrulanmadı (UX-01 §11); bu belge boş veri gözlemine ve koda dayanır.

### Ön tablo A — T§3.2 A–F eşleme (hepsi dolu)

| T§3.2 | Tasarımdaki ekran/katman | Bölüm |
|---|---|---|
| **A. Bugün** | Gün Nehri (`/nehir`, açılış): 8 soru = *ne yapacağım/görevler* Gün içi + saatli satırlar (rutin, onaylı aday, ADR-0003 kartları) · *saat-yer* yalnız saat taşıyan kaynak · *tamamlanan* Geçmiş (Gerçekleşen/Onaylı/Cihazdan) · *acil* ACİL etiketi (ADR-0003) · *karar* ACİL kart "neden şimdi" · *fark etti* mevcut çapraz-alan içgörü (≥5 ortak gün) · *ne değişti* **v2** (zaman farkı hesabı yok) | §3-1, §5-W1 |
| **B1 Günlük** | Nehir gün düzeyi (varsayılan); seçili gün `nehirSeciliGun` | §5-W1 |
| **B2 Haftalık** | Nehir hafta düzeyi (segment "Hafta"; gün başına özet şeridi) | §5-W2 |
| **B3 Aylık** | Nehir ay düzeyi (elle çizilmiş ay ızgarası + yoğunluk işareti; yeni bağımlılık yok); "Aylık Özet" kartı mevcut `/monthly` Premium ekranına gider (Premium kalır) | §5-W2 |
| **B4 Uzun ufuk** | Nehir ufuk düzeyi (çeyrek/yıl şeridi): `/life/quarterly-plan`, `/life/vision` hedef tarihleri satır olarak; ekranlar derin katman | §5-W2 |
| **B5 Tarihe atlama** | Tarih şeridine dokun → "Tarihe git" sheet'i (mini ay + Bugün/Yarın/Gelecek hafta çipleri) | §5-W3 |
| **B6 Erteleme/yeniden planlama** | Satır ayrıntı sheet'i: Tamamla (v1: yalnız rutin) · Ertele/Yeniden planla **v1'de salt-okunur (pasif, nedenli); yazım yolu ADR-D02** (tablo §5-W12) | §5-W12, §14-05b |
| **B7 Planlanan–gerçekleşen** | Her satırda tek durum etiketi (tek tablo): Planlanan · Algılandı · Onaylı · Gerçekleşen · Cihazdan (+ ayrı tür "Öneri") | §6, §5-W1 |
| **B8 İzinli takvim bağlantısı** | Ben > İzinler > "Takvim" satırı (kapalı/izin yok); kod yok (UX-01 §3) → v1'de satır çizilmez ("Yakında" vaadi yok); bağlantı ADR-D02'ye bırakıldı | §5-W10, ADR-D01 Soru 2 |
| **C Anlat/Sor** | Kalıcı Anlat/Sor katmanı (Nehir iskelesinde) + kayıt onay kartı + yanıt kartı. v1 kapsamı: kayıt (randevu/fatura/garanti/ölçüm) ve ADR-0004 sorguları; "iş teklifini kabul edersem bütçem nasıl değişir" (senaryo) ve tutar/harcama soruları **v1 dışı: bulut AI (kapalı)/ADR-D02** | §5-W4, W5 |
| **D1 Finans** | Alanlar > Finans derin (`/finance` + portföy/bütçe/hedef/abonelik/hızlı işlem) | §5-W8 |
| **D2 Sağlık** | Alanlar > Sağlık derin (`/health` + 11 alt rota, Health Connect, su/uyku; Döngü 05e sarmalayıcısı) | §Ön C |
| **D3 Eğitim/İş** | Alanlar > Eğitim & İş (`/education`: plan, ders, pomodoro, görev) | §5-W7 |
| **D4 Yaşam** | Alanlar > Yaşam (`/life-dashboard`: rutin, alışkanlık, hedef, günlük) | §5-W7 |
| **D5 Varlıklar** | Alanlar > Varlıklar (`/assets`: garanti, bakım) | §5-W7 |
| **E Değişimler ve içgörüler** | "Değişimler" sekmesi (`/insights/cross-domain` yeniden çerçeve; çapraz-alan içgörü mevcut üretici); "geçen haftadan beri"/tutarsızlık **v2**; her satır kaynak + güven çipi | §5-W9 |
| **F Hafıza/izinler/ayarlar** | "Ben" sekmesi (`/settings` aynen) + yeni "Hafıza ve izinler" özet başlığı; nehir üstünde tek durum şeridi | §5-W10 |

### Ön tablo B — "gerçek yetenek kaybı yok" kontrolü (UX-01 §1 ekranları)

| UX-01 §1 alan ekranı | Yeni deneyimde yeri | Kaybı yok kanıtı |
|---|---|---|
| Keşfet `/home` + 5 lens (ADR-0007) | Alanlar sekmesi ana ekranı | Rota ve `discover-lens-<id>`/`area-row:<rota>` anahtarları aynı |
| Bugün `/today` (her öğe) | Ön tablo C: öğe öğe yeni yeri | `/today` rotası kalır; kapalıyken aynen; /today→/nehir yönlendirmesi LIFE-UX-05'e kalır (prototipte yalnız /, onboarding sonrası ve /home) |
| Finans `/finance` + `/portfolio /budget /goals /quick-entry /subscriptions` | Alanlar > Finans derin katmanı; segmentler (Bugün/Portföy/Bütçe/Hedefler/Abonelik) aynen | `finance_screen.dart:25` ekranı gömülmez, olduğu gibi açılır |
| Sağlık `/health` + 11 alt rota (workout, nutrition, biology, medications, chronic, bloodwork, body-measurements, recovery, stress-analytics, pss10, timeline) + `/today/health/*` | Alanlar > Sağlık derin katmanı | Rotalar aynen; Health Connect kartı Sağlık başlığında da durur |
| Eğitim/İş `/education` + courses/pomodoro/weekly-plan/weekly-review/history/analytics (Premium) | Alanlar > Eğitim-İş; Premium kapısı değişmez | Aynı rotalar |
| Yaşam `/life-dashboard` + habits/lifestyle/gratitude/meditation/breathing/quarterly-plan/vision/freedom/character/project/goals | Alanlar > Yaşam; çeyrek/vizyon (`/life/vision`) aynı zamanda ufuk düzeyine satır | Aynı rotalar |
| Varlıklar `/assets` (+ new/:id/edit) | Alanlar > Varlıklar | Aynı rotalar |
| Beyin `/brain/*`, `/insights/cross-domain` | Değişimler sekmesi (çapraz örüntüler) + `/brain/z-report`, `/brain/insights` derin | Rotalar aynen; "Kayıtlarına sor" Anlat/Sor'a bağlanır, ekran kalır |
| Zaman `/weekly`, `/monthly` (Premium) | Nehir hafta/ay düzeyi veri kaynağı; ekranlar derin ve aynen (Premium kapısı aynı) | Ödeme hakkı değişmez |
| Hafıza/ayar `/settings`, `/settings/ai-memory`, `/your-data`, `/backup`, `/export`, `/import`… | Ben sekmesi aynen | Rotalar aynen |
| Manuel formlar (`quick_add`, `log_edit`, `finance_quick_entry`, `habits`, `course_form`, `goal_setting`, `AssetFormScreen`, `bloodwork_entry`; UX-01 §7) | Derin katmanda "Ekle/Düzelt" olarak durur; Anlat/Sor onay kartından "Ayrıntılı form" bağlantısı | Silinmez |

### Ön tablo C — Bugün'ün mevcut her öğesi → yeni yeri (`today_screen.dart:59-135`, `today_domain_panel.dart`)

| Bugün öğesi (kaynak) | Yeni yeri |
|---|---|
| Üst tarih şeridi + senkron (`LifeTopBar`, :55-58) | Nehir tarih şeridi (gün gezinmesi) |
| `TodayDomainHeader` (:64; alan başlığı + alan-bağlamlı "+": su/işlem/varlık/pomodoro/günlük) | Başlık = tarih şeridi; "+" = Anlat/Sor **"+ Hızlı kayıt"** sayfası (alan seçimi orada) ve ilgili alan derin görünümünün kendi ekle düğmesi |
| `CaptureBar` (:69) | Anlat/Sor katmanı |
| 7 hızlı çip `_quickChips` (:206-219: kilo, öğün, işlem, pomodoro, ruh hâli, km, yaşam merkezi) | "+ Hızlı kayıt" sayfasında **aynı 7 çip, aynı hedef rotalar**; ayrıca kilo/öğün → Sağlık derin, işlem → Finans derin, pomodoro → Eğitim & İş, km → Varlıklar, yaşam merkezi → Yaşam |
| `TodayPrioritySection` (:74) | Nehir satırları (Planlanan/ACİL) |
| `MemoryAskEntry` (:76) | Anlat/Sor (Sor) |
| `TodayDomainPanel` alan çipleri ve kartları (:77) | Çipler = Alanlar. Panel kartları (bugünkü işlemler, yaklaşan varlık işleri, çalışma dakikası, uyku; `today_domain_panel.dart:195-280`) alan ekranlarında YOK: nehirde **"Alan özeti"** yeni ince bileşenler aynı provider'ları okur; panelin özel iç yapısı yeniden kullanılmaz (05a/05e kalemi) |
| `HydrationCard` +250/+500 ml (`today_domain_panel.dart:201`; `todayDateProvider` okur, `hydration_card.dart:34`), uyku kartı | Hızlı kayıt sayfasında su +250/+500 (yalnız seçili gün = bugün; mevcut kart yazma yolu); uyku/su özeti "Alan özeti"nde salt-okunur; nehirde ölçümler satır (Gerçekleşen) |
| `HealthConnectCard` compact (:83-86) | Sağlık alanı + Ben > İzinler; nehirde "Cihazdan" satırları (bağlıysa) |
| `CycleSection` (yalnız `today_screen.dart:86`; `health_screen.dart`'te YOK) | **05e iş kalemi:** izinliyse Sağlık Alanlar görünümünde (yeni sarmalayıcıda) public `CycleSection` (`cycle_tracking.dart:128`) yeniden kullanılır; mevcut ekrana dokunulmaz; nehirde yalnız izin/üretici kuralıyla "Döngü" satırı |
| "Günlük akış" başlığı + **Ruh hâli** düğmesi (:95-104, `/today/mood`) | Nehrin **"Gün sonu"** bölümü (Ruh hâli düğmesi aynı rota) |
| `TodayRoutinesSection` ≤3 (:107; tarihsiz tüm aktif rutinleri listeler, `today_routines_section.dart:35`) | Nehir rutin satırları: seçili gün = bugün iken mevcut bölüm; ≠ bugün iken gösterilmez (§5-W12 kısıtı) |
| `DaySummaryCard` (:112; `todayDateProvider` okur, `day_summary_card.dart:31`) | Nehir Geçmiş özeti: seçili gün = bugün iken mevcut kart; ≠ bugün iken `nehirSeciliGun` okuyan yeni salt-okunur özet |
| Günlük `TextField` (:114-118; `_journal`/`_saveJournal`/`_archiveRow` `_TodayScreenState` özel üyeleri) | Nehrin **"Gün sonu"** bölümü: yeni `GunSonuBolumu` aynı `journalProvider.addEntry` çağrısıyla yazar; `TodayScreen`'e DOKUNULMAZ. Günlük `DateTime.now()` ile yazar (`today_screen.dart:331`) → yalnız seçili gün = bugün iken yazılabilir; diğer günlerde o günün günlüğü salt-okunur gösterilir |
| Arşiv satırı (:362 `/settings/archive-center`), `/ai-journal` (:273), Z-raporu (:124 `/brain/z-report`), Programlar (:128 `/programs`) | Gün sonu bölümü altında "Daha fazla" satırı (aynı rotalar; AI günlük ve Z-raporu `watchAiAvailable` koşullu, `today_screen.dart:122,271`) |

**Seçili gün ≠ bugün kuralı.** `todayDateProvider` okuyan mevcut bileşenler (`DaySummaryCard` :31, `HydrationCard` :34, `TodayRoutinesSection` invalidate :89,128, `CaptureBar` ölçüm/finans tarihi `capture_bar.dart:113,377`) mevcut dosyalara parametre eklenmeden kullanılır; seçili gün ≠ bugün iken gösterilmez/pasif olur, yerine `nehirSeciliGun` okuyan yeni salt-okunur özet çıkar. Hiçbir yazma bugüne sessizce gitmez (05a testi).

Kanıt ilkesi: tabloda karşılığı olmayan öğe yoktur; yeni yerler §11 ve W1/W13 ile aynıdır.

---

## 1. Tasarım vizyonu ve etkileşim felsefesi

**Vizyon (T§3.1).** LifeOS "kayıt tutuyorum" değil "hayatımda neler oluyor, onu yönetiyorum" duygusu verir. Açıldığında kullanıcı **zamanın içinde nerede olduğunu** görür: bir dikey nehir, ortasında "şimdi" çizgisi; üstte geçmiş (gerçekleşenler), altta gelecek (planlananlar). Giriş formu değil, sonuç görünür (UX-01/M §2).

**Dört ilke.**
1. **Zaman omurgadır.** Gün, hafta, ay, ufuk ayrı ekran değil aynı eksenin yakınlaştırma düzeyidir; yarına bakmak = tek jest veya tek dokunuş. Takvim ikincil değildir: açılış ekranının kendisidir (T§3.3-5; UX-01/M §4-5).
2. **Önce niyet (T§2.2).** Alttaki tek Anlat/Sor katmanı yazılanı/söyleneni niyete göre yönlendirir: kayıt → onay kartı; soru → kaynaklı yanıt kartı; tarih → nehir o güne atlar. Yalnız soran kayıt akışına sokulmaz (T§3.2-C).
3. **Gerçeklik etiketlidir.** Sistem elinde olmayan/gerçekleşmemiş olayı gerçekleşmiş göstermez. Her satır beş durumdan birini taşır (Planlanan · Algılandı · Onaylı · Gerçekleşen · Cihazdan; §6 tek tablo); öneri/içgörü ayrı türdür ve kalıcı kayıt değildir (S5, UX-02 §0).
4. **Güç talep edilince ortaya çıkar (T§2.1).** İlk ekran sade; derinlik katmanlardadır: satır → ayrıntı sheet'i → alan ekranı → manuel form. Hiçbir işlev silinmez (T§2.5; Ön tablo B).

**Etkileşim felsefesi.** Dokun (tamamla, onayla, ata), konuş/yaz (kayıt, soru), incele (alanlar, değişimler) — UX-01/M §1-7 durum→mod haritası aynen: elleri meşgulken konuş/yaz, tek sayıda dokun, ayrıntıda incele.

**Glass'ın işi (T§2.3).** Cam süs değil anlamdır: (a) **derinlik** — Anlat/Sor katmanı ve alt çubuk veriden önde; (b) **odak** — açık sheet arkayı solgunlaştırır; (c) **katman anlamı** — camsı yarı saydam = "henüz kalıcı değil" (algılandı/öneri), opak = onaylı/gerçekleşen. Veri satırları kasıtlı opaktır (`aurora_glass.dart` yorumu: "Data cards are deliberately more opaque").

**Sabit sınırlar.** Renk/marka değişmez (UX-01 §4 tokenları); manuel giriş birincil değil ama kaybolmaz (düzeltme/tamamlama/onay); kaynaksız içgörü yok; korelasyon≠nedensellik (ADR-0008, `brainCorrelationFootnote`); sürekli puan/performans yargısı yok; bulut AI varsayılan kapalı kalır (`ai_config.dart:3-6`).

---

## 2. Bilgi mimarisi ve navigasyon haritası

**Tek mekanik (kabul edildi).** `AppShell` (`app_shell.dart:18-102`) ve `LifeMainTabs` (`life_main_tabs.dart:11-23`) DEĞİŞMEZ. Yeni yüzey yeni rota **`/nehir`** ve kendi iskelesidir (`NehirIskelesi`): kendi alt çubuğu **Bugün · Alanlar · Değişimler · Ben** (sekme adı tek: "Bugün", içerik Gün Nehri; mevcut `LifeMainTabs` etiketleri Keşfet/İçgörü olabilir, etiket birliği UX-04 kararı) ve kalıcı Anlat/Sor. Alanlar → `/home`, Değişimler → `/insights/cross-domain`, Ben → `/settings` mevcut ekranlardır ve kendi `LifeMainTabs`'lerini taşır; onların "Bugün" sekmesi `/today`'e gider, (prototipte `/today`→`/nehir` yönlendirmesi yok; LIFE-UX-05'e kalır). Bayrak router'da yalnız `/nehir` rotasını ve açılış (`initialLocation`) yönlendirmelerini açar (`/today` yönlendirmesi UX-05'e kalır); çift alt çubuk oluşmaz (`/nehir` üzerinde yalnız kendi çubuğu vardır). Anlat/Sor kalıcılığı `/nehir` iskelesindedir; diğer ekranlar v1'de mevcut girişlerini korur.

```mermaid
flowchart TD
  A["Açılış /nehir (bayrak açık)"] --> N[Nehir: Gün düzeyi]
  N -- segment/pinch --> NH[Hafta düzeyi]
  NH --> NA[Ay düzeyi]
  NA --> NU[Ufuk düzeyi]
  N -- tarih şeridi --> TG[Tarihe git sheet]
  TG --> N
  N -- satır --> RS[Satır ayrıntı sheet: kaynak, düzelt, ertele]
  N -- onay şeridi --> OK[Onay kartı: onayla/düzelt/reddet]
  AS[Anlat/Sor katmanı] --> OK
  AS --> YK[Yanıt kartı kaynaklı]
  AS --> TG
  OK -- Ayrıntılı form --> F[Mevcut manuel formlar]
  T[Alt çubuk] --> N
  T --> AL[Alanlar ana /home]
  T --> DG[Değişimler /insights/cross-domain]
  T --> BN[Ben /settings]
  AL --> FIN[Finans /finance + alt rotalar]
  AL --> SAG[Sağlık /health + 11 alt rota]
  AL --> EGT[Eğitim-İş /education]
  AL --> YAS[Yaşam /life-dashboard]
  AL --> VAR[Varlıklar /assets]
  DG --> BZ[/brain/z-report, /brain/insights/]
  BN --> HZ[Hafıza /settings/ai-memory]
  BN --> IZ[Veri: /your-data /backup /export /import]
  AL -- "Keşfet takvim simgesi" --> MA["/monthly Premium"]
  NA -- "Aylık Özet kartı" --> MA
  RS -- kaynak --> KS[Kaynak sheet]
```

**Erişim derinliği (dokunuş, hedef).** Yarın: 1 (segment/ok) · Gelecek ayın günü: 3 · Geçmiş harcama: 3 (Alanlar → Finans → İşlemler) · Kaynak: 1 (satır) · Hafıza: 2 (Ben → Hafıza). Global alt çubuk yokluğu (UX-01 §2) `/nehir` iskelesinin kendi çubuğuyla çözülür; mevcut ekranların çubukları değişmez (§12).

**Rota politikası.** Mevcut rotalar silinmez/yeniden adlandırılmaz (UX-01 §1-2). Yönlendirmeler (`/journal`→`/today`, `/finance-dashboard`→`/finance`…) aynen kalır. Tek yeni rota `/nehir`'dir; diğer yeni yüzeyler sheet/katmandır (`showModalBottomSheet`). Kabul rota listesi anlık görüntüsüne bağlıdır (sayıya değil): mevcut rotalar aynı, tek ekleme `/nehir`.

---

## 3. Bütün temel ekranların listesi

| # | Ad | Amaç | Giriş yolu | Mevcut ekran/rota | Yeni/değişen |
|---|---|---|---|---|---|
| 1 | **Gün Nehri (gün düzeyi)** | Bugünün/seçili günün 8 sorusu + Gün sonu bölümü | Açılış; `/nehir` (`/today` yönlendirmesi UX-05'e kalır) | `/today` `TodayScreen` (`today_screen.dart:28,65-118`) | **Yeni rota** `/nehir`; `/today` bayrak kapalıyken aynen |
| 2 | Hafta düzeyi | Haftanın gün başına özeti | Segment/pinch | `/weekly` yalnız özet veri kaynağı (`weekly_screen.dart:33`) | **Yeni** yüzey |
| 3 | Ay düzeyi | Ay ızgarası + yoğunluk; atlama | Segment/pinch | `/monthly` Premium özeti değişmez | **Yeni** yüzey |
| 4 | Ufuk düzeyi | Çeyrek/yıl hedef ve tarihleri | Segment | `/life/quarterly-plan`, `/life/vision` | **Yeni** yüzey, mevcut ekranlar derin |
| 5 | Tarihe git sheet | Herhangi tarihe 1-3 dokunuşta atlama | Tarih şeridi | `showDatePicker` yalnız formlarda (UX-01 §3) | **Yeni** |
| 6 | Satır ayrıntı sheet | Kaynak, durum, düzelt, ertele, tamamla | Satır | `capture_confirm_sheet.dart`, `log_edit_screen.dart` | **Yeni** kabuk, mevcut düzeltme akışları |
| 7 | Anlat/Sor katmanı | Tek kalıcı giriş | `/nehir` iskelesi (kalıcı) | `CaptureBar` (`capture_bar.dart:465,477,483`) | **Uyarlanır** (kalıcı, niyet yönlendirici, "+ Hızlı kayıt" sayfası) |
| 8 | Kayıt onay kartı | Anlaşılanı göster, eksik sor, düzelt, kaydet | Anlat/Sor | `capture_confirm_sheet.dart` | **Değişen** (kart biçimi; `canPersist` aynen) |
| 9 | Yanıt kartı (Sor) | Kaynaklı yanıt, "bilmiyorum" | Anlat/Sor | `MemoryAskEntry` (`memory_ask_section.dart:17`) + sheet | **Değişen** (tek kanal) |
| 10 | Onay şeridi | Onay bekleyen/algılanan satırlar | Nehir üstü | yok (UX-01/M §1-9) | **Yeni** |
| 11 | Alanlar ana | 5 alan satırı + durum | Sekme Alanlar | `/home` `HomeScreen` + `DiscoverLensesSection` (`home_screen.dart:105`) | **Aynı**; özet satırı bayrak koşullu eklenti (05e) |
| 12 | Alan derin ekranları (5) | Ayrıntılı inceleme | Alanlar satırı | `/finance`, `/health`, `/education`, `/life-dashboard`, `/assets` | **Aynı** (yeniden kullanılır) |
| 13 | Değişimler ve içgörüler | "Geçen haftadan beri", ilişkiler, tutarsızlıklar | Sekme Değişimler | `/insights/cross-domain`, `/brain/*` | **Aynı**; bayrak koşullu eklenti: kaynak+güven çipi; zaman farkı bandı **v2** |
| 14 | Hafıza/izinler/ayarlar | Ne biliyor, hangi izinler, veri | Sekme Ben | `/settings`, `/settings/ai-memory` (`memory_facts_screen.dart:24`), `/your-data` | **Aynı**; bayrak koşullu izin özeti bloğu (05e) |
| 15 | Boş durum nehri | Veri yokken yönlendirme | İlk açılış | yok (UX-01 §10 gözlem 1) | **Yeni** (§8) |

---

## 4. Mobil ve masaüstü kullanım stratejisi

- **Mobil birincil** (tek sütun; başparmak bölgesi: Anlat/Sor ve alt çubuk altta, tarih şeridi üstte).
- **Geniş ekran (tablet/katlanabilir ≥ 840 dp; hedef)**: sol sütun nehir (360–420 dp), sağ sütun seçili satırın ayrıntısı ve kaynak paneli (sheet yerine yan panel); ay düzeyinde ızgara solda, seçili günün nehri sağda. `NehirIskelesi` çubuğu yan raya dönüşür. Alanlar ana: 5 satır solda, derin ekran sağda **yalnız aynı rota yığınıyla** (yeni mantık yok).
- **Masaüstü (macOS/Windows/web):** LifeOS'un bu platformlarda desteklendiği **doğrulanmadı** (UX-01 kapsamı iOS simülatörü + Android); düzen kuralı geniş ekran ile aynıdır, ayrıca masaüstü hedef platform kararı **açık/karar gerekli**.
- **Jest alternatifi (erişilebilirlik):** pinch yerine segment ("Gün/Hafta/Ay/Ufuk") ve ok düğmeleri zorunlu; kaydırma ile erteleme yerine ayrıntı sheet'inde düğme (UX-02 §1 riski).
- **Klavye/imleç (geniş ekran):** `Sol/Sağ` gün değiştirir, `T` bugüne döner, `/` Anlat/Sor'a odaklanır (hedef; Semantics kısayol ipuçlarıyla duyurulur).
- **Yönlendirme:** dikey birincil; yatayda geniş ekran düzeni geçerli (`MediaQuery` genişlik; sabit yatay kilit yok, doğrulanmadı).

---

## 5. Her temel ekranın ayrıntılı wireframe'i

Gösterim: 360×~700 dp telefon; `▓` opak yüzey, `░` camsı (yarı saydam, blur yok), `▒` üst katman cam (LifeGlass, blur), `┄` kesikli kenar = camsı/onaysız. Etiketler: Planlanan · Algılandı · Onaylı · Gerçekleşen · Cihazdan (§6 tek tablo). Renk yeni değildir (§6).

### W1 — Gün Nehri açılış hâli (dolu veri örneği)

```
┌────────────────────────────────────────────┐
│ Pazartesi 9 Kas       [‹] [Bugün] [›]  [⌕] │  tarih şeridi (`nehirSeciliGun`; dokun=Tarihe git)
│ yerel · Sağlık verisi: bağlı        ⓘ      │  tek durum şeridi (§9; dokun → Ben/İzinler)
│ [Gün│Hafta│Ay│Ufuk]                        │  segment (pinch alternatifi)
├────────────────────────────────────────────┤
│ Onay bekleyen 1 ▸                          │  onay şeridi (W6; oturum içi aday); yoksa çizilmez
├ GEÇMİŞ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ┤  yalnız SAATLİ satırlar zaman sıralı
│ ▓ 08:10 Koşu 5 km            ⌚ Cihazdan    │  HC okuması; onay beklemez, aday değil
│ ▓ 09:30 Kahve 45 TL  ✓       Gerçekleşen   │  [yazdın]; harcama kaydı
├ ŞİMDİ 11:42 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ ┤  yalnız saatli satırlar arasında; blur yok
├ GÜN İÇİ (saatsiz) ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ┤  aday tarihi yalnız gün (capture_candidate.dart:184-185)
│ ▓ Elektrik faturası · 2 gün  ACİL Planlanan│  ADR-0003 kart; neden: "son ödeme 11 Kas"
│ ▓ Diş randevusu (saat yok)    Planlanan     │  kaynak: [yazdın · onayladın 8 Kas]
│ ▓ Rutin 2/3  ✓ Gerçekleşen (tamamlananlar)  │  `TodayRoutinesSection`; saat taşıyorsa saatli gruba
│ ░ İçgörü ▸ "Uyku ve kafein birlikte görüldü"│  yalnız çapraz-alan içgörü varsa; kaynak+güven
├ GÜN SONU ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ┤
│ Ruh hâli ▸ (/today/mood)                   │  mevcut düğme
│ [ Günlük… (3 satır)                       ]│  yeni `GunSonuBolumu`; seçili gün ≠ bugün: salt-okunur
│ Daha fazla ▸ Arşiv · Programlar · (AI günlük · Z-raporu: yalnız `watchAiAvailable`) │
├ GELECEK ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ┤
│ Yarın · 2 satır ▸                          │
├────────────────────────────────────────────┤
│▒ Anlat ya da sor…        [+] 🎙  ➤        ▒│  Anlat/Sor (W4); [+] = "+ Hızlı kayıt" sayfası
│▒  Bugün · Alanlar · Değişimler · Ben       ▒│  NehirIskelesi'nin kendi çubuğu (navigation)
└────────────────────────────────────────────┘
```

Okunuş (T§3.2-A, 8 soru ve **üreticisi**): *ne yapacağım/görevler* = Gün içi + saatli satırlar (üreticiler: `TodayRoutinesSection`, ADR-0003 `TodayPriorityService`, onaylı aday); *saat-yer* = yalnız saat taşıyan kaynak (HC/ölçüm zamanı; rutin hatırlatma saati **doğrulanmadı**, `routine_notification_service.dart:36`); yer çipi yok (kaynak yok); *tamamlanan* = Geçmiş + tamamlanmış rutin; *acil* = ACİL (ADR-0003); *karar* = ACİL kartın "neden şimdi" satırı; *fark etti* = çapraz-alan içgörü (mevcut ≥5 ortak gün üreticisi; boşsa çizilmez); *ne değişti* = **v2/ADR-D02** (zaman farkı hesabı ve tutarsızlık dedektörü yok; backlog 05g), v1'de çizilmez. Saatsiz satır "Gün içi" grubunda kalır; saat uydurulmaz.

### W2 — Gün ↔ Hafta ↔ Ay ↔ Ufuk yakınlaştırma

```
 GÜN                    HAFTA                      AY                       UFUK
 [Gün│Hafta│Ay│Ufuk]    [Gün│Hafta│Ay│Ufuk]        [Gün│Hafta│Ay│Ufuk]     [Gün│Hafta│Ay│Ufuk]
 saatli satırlar        Pzt 9  ● ● ○  2 acil       Kasım 2026   ‹ ›         2026 · Q4
 ━ şimdi ━              Sal 10 ●      yarın        P S Ç P C C P            Q4 hedef: Birikim 1/3
                        Çar 11 ● ● ●               2  3  4  5  6  7  8      Q1 ┄ Yenileme: Sigorta
                        ...                        9● 10 11● 12 13 14 15    Vizyon ▸ (/life/vision)
                        Hafta özeti ▸ (/weekly)    16 17 18 …               Çeyrek planı ▸
                                                   ● yoğunluk (sayı değil)   (/life/quarterly-plan)
                                                   Aylık Özet ▸ 🔒 Premium
```

- Geçiş: segment/pinch; `motionBase` (200 ms) kesişme (§7); `reduceMotion` anlık.
- Hafta: gün başına en çok 3 nokta + "N acil"; satırı dokununca o günün gün düzeyi açılır (tek dokunuş).
- Ay: ızgara günü dokununca gün düzeyi. Izgara **mevcut widget'lardan elle çizilir** (`table_calendar` kullanılmaz, yeni bağımlılık yok). Yoğunluk = nokta sayısı (puan/yargı yok). "Aylık Özet" kartı **kilitli kalır**: `/monthly` `PremiumFeatureGate` aynen (UX-01 §10 #8). Izgara v1'de uygulanır; yayındaki Premium durumu **ticari karar: kurucu** (öneri: ızgara kapısız, özet Premium).
- Ufuk: yeni veri modeli yok; mevcut hedef/çeyrek ekranlarının tarihli satırlarını okur (içerik doğrulanmadı, UX-01/M §3 B4) → boşsa boş durum.

### W3 — Tarihe atlama

```
┌────────────────────────────────────────────┐
│ ▒ Tarihe git                           ✕  ▒│  sheet, odak: arkası solgun (blur LifeGlass card)
│   [Bugün] [Yarın] [Gelecek hafta] [Gelecek ay]│
│   ‹  Aralık 2026  ›                         │
│   P  S  Ç  P  C  C  P                       │
│   .  1  2  3  4  5  6                       │
│   7  8● 9  10 11● 12 13     ● = o günde satır var
│   ...                                       │
│   gün dokun = o güne git (ek onay yok)      │
└────────────────────────────────────────────┘
```

Yarın = 1 dokunuş (çip veya şeritteki `›`); gelecek ayın herhangi bir günü = tarih şeridi → `›` (ay) → gün = 3 dokunuş. Geçmiş tarih aynı sheet. **Seçili gün:** `todayDateProvider` global (`health_entry_providers.dart:20`) ve sağlık girişlerini etkiler; ona **yazılmaz**. Nehre özgü yeni `nehirSeciliGunProvider` tanımlanır (yalnız `NehirIskelesi` okur/yazar). Izgara elle çizilir.

### W4 — Anlat/Sor katmanı + kayıt onay kartı

```
Kapalı:  ▒ Anlat ya da sor…      [+]  🎙  📷  ➤ ▒   (örnek çipler, v1 kapsamı: "yarın doktor randevum var", "önümüzdeki 14 günde faturalarım", "garantisi yaklaşan cihazım var mı")
[+] "+ Hızlı kayıt" sayfası: 7 çip (kilo · öğün · işlem · pomodoro · ruh hâli · km · yaşam merkezi; Ön tablo C) + su +250/+500 ml (LIFE-UX-05c2: su çipi doğrudan yazmaz, onay bekleyen taslak açar; onay şeritte); alan seçili ise o alanın ekle'si öne gelir

niyet = KAYIT (yazı: "Yarın doktor randevum var"):
┌────────────────────────────────────────────┐
│ ▒ "Yarın doktor randevum var"              ▒│
│ ▒ Anladığım:                                ▒│  üst katman cam (control)
│ ▒  Tür: Randevu              [düzelt]       ▒│
│ ▒  Tarih: Salı 10 Kas        [düzelt]       ▒│  AÇIK alan; belirsizse işaretli, sorulur
│ ▒  Seçili gün ≠ bugün ise: "12 Kas gününe  ▒│  kayıt SEÇİLİ güne yazılır; sessiz yanlış gün yok
│ ▒   kaydedilecek."  Gelecek gün: Onayla pasif▒│  gerçekleşen kayıt gelecek güne yok, yalnız plan
│ ▒  Saat: ham metinde kalır (ayrı alan yok)  ▒│  aday tarihi yalnız gün; saat saklama = ADR-D02
│ ▒  Kaynak: yazdın · yerel ayrıştırıcı · %80 ▒│
│ ▒  ┄ Algılandı — onaylayınca Planlanan olur ▒│
│ ▒  [Ayrıntılı form]   [Reddet]   [Onayla]   ▒│
└────────────────────────────────────────────┘
Onayla → satır nehirde Gün içi'nde Planlanan (opak); onay öncesi kalıcı yazım YOK (ADR-0001 `canPersist`).
```
> Prototipte (UX-04) yok, UX-05c'ye kalır: "Reddet", "Ayrıntılı form" bağlantısı, 🎙/📷 düğmeleri. Kodda onay kartı düğmeleri: Vazgeç / Düzelt / Onayla.


Niyet ayrımı (ADR-D01 Soru 4): yerel kural; belirsizse tek satır "Kaydet mi, sor mu? [Kaydet] [Sor]". Soru metni kayda dönüşmez. Eksik zorunlu alan (tarihsiz randevu) → "Tarih?" sorulur, "Onayla" pasif (ADR-0001 §2/6). `unknown` tür onaylanamaz. Çift kayıt: `possibleTwin` kartı "[Yine de ekle] [Vazgeç]" (ADR-0002 §2). **Seçili gün kuralı (kurucu kararı, PO 2026-11-09):** Nehir kaydı seçili güne yazar (`CaptureCommitService.commit(day:)`); kartta hedef tarih AÇIK gösterilir; seçili gün bugünden farklıysa kart ayrıca "<tarih> gününe kaydedilecek" uyarısı verir; ayrıştırılan tarih yoksa seçili gün yalnız ÖNERİLİR ve onaylanmadan yazılmaz. Gelecek güne gerçekleşen kayıt (harcama/ölçüm/fiş) YOK, yalnız plan: hedef gün gelecekteyse Onayla pasif ve kart nedenini yazar; tarihli belgeler (randevu/fatura/garanti) plan olarak gelecek güne yazılır. Ölçüm/finans yazımı `CaptureBar`'dan değil `commit(day:)`'den geçer, `todayDateProvider`'a dokunulmaz (eski "bugüne yazılır" notu kalktı). **v1 kapsamı:** kayıt = ADR-0002 türleri; "iş teklifini kabul edersem aylık bütçem nasıl değişir" (T§3.2-C) senaryo/tutar çıkarımıdır → **v1 dışı, bulut AI (kapalı)/ADR-D02**.

### W5 — Sor yanıt kartı (ADR-0004 motorunun gerçek çıktı biçimi: liste)

```
│ ▒ "Önümüzdeki 14 günde faturalarım?"       ▒│
│ ▒ 2 fatura kaydı                            ▒│  tarafsız başlık (ADR-0004 açık sınır a)
│ ▒  • 12 Kas · "internet faturası" · 312 TL  ▒│  madde = kayıttan birebir: ham metin, tarih, tutar
│ ▒    Onay 8 Kas 10:02 · yazdın · [kaynak]   ▒│
│ ▒  • 20 Kas · "elektrik"                    ▒│
│ ▒ Yalnız onayladığın kayıtlar sayılır.      ▒│  ADR-0004 §4 sınırları daima görünür
│ ▒ Ödeme durumu tutulmuyor.                  ▒│
│ ▒ none: "Bu aralıkta kayıt yok" · noRecords: "Bilmiyorum" · unsupported: yönlendirme
```

Durumlar `found/none/noRecords/unsupported` (ADR-0004 §3). "Bu ay ne kadar harcadım" ve diğer tutar/harcama/sağlık soruları yerelde `unsupported`'tır (`memory_question_parser.dart:189,192` `_finance`/`_financePhrase`; 186 randevu): kart "Bunu henüz kayıtlarından hesaplayamıyorum" der ve Alanlar > Finans'a bağlar; hesaplayan yanıt **v1 dışı: bulut AI (kapalı)/ADR-D02**. Bulut yanıtı açılırsa `grounded:false` ve tutar benzeri metin ADR-0008 uyarısı kartta aynen gösterilir.

### W6 — Onay şeridi

```
 Onay bekleyen 2 ▸          (şerit; dokununca açılır)
 ┌ ┄ Toplantı · Salı (saat yok)  Algılandı   [Düzelt] [Onayla] ┐
 └ ┄ Elektrik dekontu 312 TL · 8 Kas  Algılandı  [Düzelt][Onayla]┘
   her kart: kaynak çipi + güven (%) + "yalnız algılandı, gerçekleşen değil"
```

Kurallar: bekleyen kayıt gizlenmez; 0 ise şerit hiç çizilmez (boş durum: "Onay bekleyen yok" yalnız şerit açılırsa). **v1 "Algılandı" kaynağı yalnız** oturum içi aday hattıdır (Anlat/Sor'dan gelen, henüz onaylanmamış `CaptureCandidate`'lar) + Health Connect **bağlantı önerisi** (kart). Kaynak seçenekleri: yazdın/ses/fiş (ADR-0001 §3 `wireName`). Kalıcı "bekleyen" liste **LIFE-UX-05d ile eklendi (ADR-D02, yerel Drift v24 `pending_capture_drafts`)**: onaylanmamış taslak uygulama kapanınca kalır, ama **kayıt değildir** (hiçbir özet/sorgu/bakiye okumaz; onay ya da ret satırı siler; hesap silinince temizlenir); şerit notu bunu yazar ("Taslaklar kayıt değildir…"). Health Connect okumaları aday hattında DEĞİLDİR: "Cihazdan" satırı olarak (§6) gösterilir, onay beklemez, şeritte yer almaz (UX-02 §3). HC okuması için onay/düzeltme akışı **v2/ADR-D02**.

### W7 — Alanlar ana

```
┌────────────────────────────────────────────┐
│ Alanlar                              [⌕]  │
│ ░ Health Connect bağlı değil — Bağlan      │  HealthConnectCard (health_connect_card.dart:24)
│ ┌────────────────────────────────────────┐ │
│ │ ▓ Finans    "Bu ay nereye gitti?"   ›  │ │  Finans rengi şeridi, 1 satır özet (veri varsa)
│ │ ▓ Sağlık    "Yalnız açtığın sinyaller"›│ │
│ │ ▓ Eğitim & İş "Bu hafta ne planlı?" ›  │ │
│ │ ▓ Yaşam     "Rutin ve hedefler"     ›  │ │
│ │ ▓ Varlıklar "Yaklaşan bakım/garanti"›  │ │
│ └────────────────────────────────────────┘ │
│ Tüm alan satırları (ADR-0007 mevcut)       │
└────────────────────────────────────────────┘
```

ADR-0007 lens kartları (`discover-lens-<id>`) ve alan satırları (`area-row:<rota>`) aynen; `/home` v1'de mevcut ekrandır. "Özet satırı" bayrak koşullu eklentidir (05e; bayrak kapalıyken piksel aynı; veri yoksa mevcut bakış sorusu kalır; lens kartı gizlenmez, ADR-0007 c). Alan renk şeridi: mevcut alan token'ları (sağlık `#49745F`, finans `#8A642C`, eğitim `#586DA0`, yaşam `#876399`, varlık `#547B88`; UX-01 §4).

### W8 — Alanlar > Finans derin görünümü

```
┌────────────────────────────────────────────┐
│ ‹ Alanlar   Finans                    ⋯   │  geri = Alanlar ana (rota yığını aynı)
│ Kaynak: yerel · son işlem 8 Kas  ⓘ        │  alan durum başlığı: kaynak/izin/senkron
│ Net değer  $0,00                           │  para birimi kaynağı doğrulanmadı (UX-01 §10)
│ [Bugün│Portföy│Bütçe│Hedefler│Abonelik]    │  mevcut segmentler aynen
│ Bugün için işlem yok                       │
│ [+ İşlem / Şablon ekle]                    │  manuel giriş kaybolmaz (ikincil, derinde)
│ Yaklaşan ödemeler ▸ (nehirde Planlanan)    │  nehir ile tutarlı bağlantı
└────────────────────────────────────────────┘
```

Mevcut `/finance` ekranı olduğu gibi çizilir (`finance_screen.dart:25`); eklenen yalnız bayrak koşullu durum başlığı satırıdır (05e). Anlat/Sor v1'de bu ekranda yok; geri = Alanlar ana, Bugün sekmesi (Bugün sekmesi) nehre döner. Borç, nakit akışı, senaryo karşılaştırma: kodda doğrulanmadı (UX-01/M §3 D1); varsa mevcut segmentlerde kalır, yoksa bu tasarım **yeni işlev vaat etmez** (backlog dışı, ürün kararı).

### W9 — Değişimler ve içgörüler

```
┌────────────────────────────────────────────┐
│ Değişimler            [Geçen hafta ▾]      │  zaman farkı bandı: Geçen hafta / Bu ay
│ ─ Geçen haftadan beri ─                    │
│ ▓ ✓ 7 rutin tamamlandı   kaynak: rutin kayıtları │  üretici: RoutineLogs sayımı
│ ▓ ↻ Uyku düzeni değişti …              [v2]│  üretici yok (zaman farkı hesabı)
│ ▓ ⏱ 1 hedef ertelendi                  [v2]│  üretici yok
│ ░ Olası ilişki (nedensellik değil)         │  ░ öneri; mevcut çapraz-alan üretici
│   Kısa uyku günlerinde kafein daha yüksek  │
│   görüldü · 6 ortak gün · [kaynak] [güven] │  "birlikte görüldü" dili; ≥5 ortak gün
│   Korelasyon, nedensellik değildir.        │  brainCorrelationFootnote
│ ▓ ⚠ Tutarsızlık: aynı fatura 2 kez     [v2]│  dedektör yok
│ Kayıtlarına sor ▸ (Anlat/Sor)              │
└────────────────────────────────────────────┘
```

Kural: kaynaksız satır çizilmez; kaynak çipi + güven zorunlu (S6). **[v2]** işaretli satırların üreticisi yoktur: v1'de çizilmez (vaat edilmez), backlog 05g. Nedensel kalıp ("…yüzünden", "…arttırdı") yasak; "birlikte görüldü" dili (PR #235 lint'i). Tanılama/yatırım tavsiyesi değildir notu kalır (`brainDisclaimerShort`).

### W10 — Hafıza / izinler / ayarlar (Ben)

```
┌────────────────────────────────────────────┐
│ Ben                                        │
│ ░ LifeOS ne biliyor?  12 kayıt ▸           │  → /settings/ai-memory (düzelt/sil, %güven, kaynak)
│ İzinler                                     │
│  Sağlık verisi (Health Connect)   açık  ▸  │  kapat: sistem ayarına yönlendirir (uygulama içi kapat doğrulanmadı)
│  Takvim bağlantısı                —        │  v1'de satır yok (B8 ADR-D02); eklenirse "kapalı"
│  Bulut AI                         kapalı   │  varsayılan kapalı (ai_config.dart:3-6); açma = kurucu kararı
│ Veri: Yerel/bulut · Yedek · Dışa aktar · Sil ▸ │ /your-data aynen
│ Görünüm: Tema · [Camı azalt ○] [Hareketi azalt ○] │ mevcut anahtarlar (appearance_preferences.dart:111-125)
│ Bugün odak alanları ▸                      │ /settings/today-focus
└────────────────────────────────────────────┘
```

"İzinler" bloğu bayrak koşullu yeni özet görünümdür (05e) (UX-01/M §3 F4 "izin merkezi yok"); her satır mevcut ayara/sistem iznine bağlanır, yeni izin eklenmez. Yerel/bulut seçimi anahtar mı bilgi ekranı mı doğrulanmadı (UX-01/M §3 F5) → bilgi satırı olarak kalır.

### W11 — Boş durum hâli (taze kurulum, veri yok)

```
┌────────────────────────────────────────────┐
│ Pazartesi 9 Kas       [‹] [Bugün] [›]  [⌕] │
│ yerel · henüz kaynak bağlı değil           │
│ [Gün│Hafta│Ay│Ufuk]                         │
├ ŞİMDİ 11:42 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━ ┤  eksen ve şimdi çizgisi VAR (UX-01/M §6-2)
│   Bugün için plan yok.                     │
│   Şunu söyleyebilirsin:                    │
│   ░ "Yarın doktor randevum var"            │  tıklanırsa Anlat/Sor'a yazar (gönderme yok)
│   ░ "Önümüzdeki 14 günde faturalarım?"     │  v1 yerel sorgu kapsamı (ADR-0004)
│   ░ "Garantisi yaklaşan cihazım var mı?"   │
│   [Sağlık verisini bağla] (isteğe bağlı)   │
│▒ Anlat ya da sor…               🎙  ➤     ▒│
└────────────────────────────────────────────┘
```

Boş veride bile 8 sorunun yerleri bellidir ("tamamlanan: henüz yok"; "değişen" v2 olduğundan çizilmez); Gün sonu bölümü (günlük, ruh hâli) boşken de durur; sahte veri/gösterge yok.

### W12 — Satır ayrıntı sheet'i (kaynak, düzelt, ertele)

```
│ ▒ Diş randevusu — Salı (saat yok)   Planlanan▒│
│ ▒ Kaynak: yazdın · "diş randevusu yarın 14" ▒│
│ ▒ Onaylandı: 8 Kas 10:02 · güven %80         ▒│
│ ▒ [Düzelt]  [Ertele ▾]  [Tamamla]  [Sil]     ▒│  Sil = onay sorusu (T§3.3-7); pasif düğme nedenini yazar
```

"Ham metin/tür/tarih/kaynak/onay zamanı" ADR-0003 §4 kaynak sheet'inin içeriğidir. Düzelt = `EditRecord` izi (ADR-0001). **v1 yazım yolu tablosu** (kodda arandı; UX-01/M §3 B6 "erteleme YOK"):

| Öğe | Tamamla | Ertele/Yeniden planla | Düzelt |
|---|---|---|---|
| Rutin (Drift `RoutineLogs`) | **var**: `markCompleted` (`routine_repository.dart:218`) ve **Atla** `markSkipped` (`:251`); bölüm `DateTime.now()` ile yazar (`today_routines_section.dart:82,125`) ve tarihsiz tüm aktif rutinleri listeler (`:35`) → **yalnız seçili gün = bugün**; geçmiş/gelecek günde düğmeler pasif | yok (bulunamadı) → **pasif** | rutin ekranı (derin) |
| Eğitim görevi (Hive `daily_task_progress`) | yazım yolu var: `addProgress`/`updateProgress` (`daily_task_progress_repository.dart:85,158`) → bugün için yazılabilir; geçmiş/gelecek pasif; **v1 kararı 05b'de** | yok → pasif | derin ekran |
| Onaylı aday (fatura/randevu/garanti) | yazım yolu yok (durum alanı yok) → pasif | onay sonrası tarih düzeltme doğrulanmadı (ADR-0002 açık sınırı) → **pasif, ADR-D02** | onay sonrası pasif; ADR-D02 |
| Algılandı (onay bekleyen aday) | — | tarih düzelt = `EditRecord` (onay sheet'i) **var** | **var** |

Yani v1 takvimi: görmek, tarihe gitmek, rutini tamamlamak, adayı onaylamak/düzeltmek; **ertele/yeniden planla salt-okunur** (ADR-D02: hangi varlığın tarihi hangi yolla değişir).

---

## 6. Glass tasarım sistemi bileşen ve davranış kuralları

**Renk:** yalnız mevcut tokenlar (açık `LifeTokens` `tokens.dart:22-71`, koyu `LifePalette` `semantic_colors.dart:22-53`): bgPrimary, bgElevated, line, inkPrimary/Secondary/Tertiary, accent, accentSoft, success, warning, danger ve alan renkleri. **Yeni renk, yeni gölge rengi, yeni degrade YOK.** Tipografi `LifeType` aynen (UX-01 §4).

**Üç katman**

| Katman | Yüzey | Blur | Bilgi |
|---|---|---|---|
| **Zemin** | `bgPrimary` düz | yok | arka plan; nehir ekseni çizgisi (`line`) |
| **Yüzey** | opak veya camsı yarı saydam dolgu (`bgElevated`, `accentSoft` alfa) | **yok** (alfa dolgu; liste içinde `BackdropFilter` yasak) | veri satırları, kartlar, öneri/algılandı satırları |
| **Üst katman** | `LifeGlass` | **var** (yalnız burada) | Anlat/Sor katmanı (`GlassLevel.control`, blur 16), alt çubuk (`navigation`, 24), açık sheet/kart (`card`, 10); kaynak: `aurora_glass.dart:37,99` |

**Hangi bilgi hangi katmanda**

| Bilgi | Katman/biçim | Etiket (metin zorunlu, renk tek ipucu değil) |
|---|---|---|
| Durum | Koşul (kaynak → durum; birim test tablosu) | Biçim (renk tek ipucu değil) | Etiket |
|---|---|---|---|
| **Planlanan** | tarih bugün/gelecek VE kaynak = kullanıcı/rutin/**onaylı** aday (fatura, randevu, garanti); tamamlandı işareti yok | opak yüzey, `accent` ince düz kenar | "Planlanan" |
| **Algılandı** | aday hattında onay bekleyen (`canPersist` false), oturum içi; kalıcı değil | camsı dolgu + **kesikli kenar (`inkSecondary`)** + ✋ simge | "Algılandı · onay bekliyor" |
| **Onaylı** | kullanıcı onayladı (`confirmedAt`) VE tarih bugün/geçmiş VE gerçekleşme işareti yok (ör. geçmiş randevu/fatura/garanti: "yapıldı" denmez) | opak, kaynak çipi + onay zamanı | "Onaylı" |
| **Gerçekleşen** | olay gerçekleşmiş kaydı: kullanıcı **tamamla** dedi (rutin/görev) VEYA onaylı ölçüm/finans kaydı (su, harcama, uyku…) | opak, ✓ simgesi | "Gerçekleşen" |
| **Cihazdan** | Health Connect/HealthKit okuması: aday hattında **değil**, izinli, salt-okunur; onay beklemez, kalıcı yazım yok | opak, ⌚ simge, kaynak "cihaz" | "Cihazdan" |
| Öneri/İçgörü (tür) | kalıcı kayıt değil; kaynak+güven zorunlu | camsı `accentSoft`, "Öneri" metni | "Öneri" |
| Acil (ek etiket) | ADR-0003 skoru/penceresi | `danger` ince etiket | "Acil" |

Geçmiş **Onaylı ≠ Gerçekleşen**: onaylı bir randevu tarihi geçtiğinde "Onaylı" kalır, kullanıcı tamamlandı demedikçe gerçekleşmiş gösterilmez. `warning` ile `domainFinance`, `success` ile `domainHealth` AYNI hex'tir (`tokens.dart:45-51`); bu yüzden durum **renkle değil biçimle** (kesik çizgi, simge, etiket) ayrılır ve alan rengi yalnız sol şerittir.

**Kurallar:** (1) `GlassCard`/`GlassButton` düz kalır (UX-01 §4, `glass_card.dart:7-9`); cam yalnız `LifeGlass`. (2) Eşzamanlı blur bütçesi **≤3 katman** (alt çubuk + Anlat/Sor + en çok bir sheet); nehir satırlarında blur yok; "şimdi" bölgesi blur değil `accentSoft` alfa dolgu + çizgi (UX-02 §1'in blurlu bölgesinden bilinçli sapma, performans gerekçesi). (3) Cam = yalnızca derinlik, odak veya katman anlamı taşıyorsa (UX-02 §0 S2). (4) Dokunma durumu `motionFast`; açılma `motionBase`. (5) Kenar çizgisi `line`; vurgu yalnız `accent`; türev/açık-varyant renk YOK, ışık yalnız `LifeGlass`'ın mevcut kenar davranışı.

**Düz yedek tablosu**

| Ayar (kaynak) | Cam yüzey | Algılandı/Öneri | Hareket |
|---|---|---|---|
| Camı azalt (`reduceGlass`, `appearance_preferences.dart:111-125`) veya sistem "saydamlığı azalt" | Blur kapalı (`BackdropFilter.enabled=false`), dolgu opak `bgElevated`, kenar `line` | Kesikli kenar (`inkSecondary`) korunur; camsılık yerine opak dolgu; etiket aynı | Değişmez |
| Yüksek kontrast (`MediaQuery.highContrastOf`; `AuroraSettings.solid`) | Aynı düz yüzey + kenar 2 dp `inkSecondary` | Kesikli kenar 2 dp + simge | Değişmez |
| Hareketi azalt (`reduceMotion`; `disableAnimations`; `accessibleNavigation`; `AuroraSettings.still`, `aurora_glass.dart:27`) | Değişmez | Değişmez | Süre 0 ms: yakınlaştırma/sheet/kart anlık; şimdi çizgisi nabzı yok |
| Hepsi açık | Düz, opak, kenarlı, hareketsiz | Etiket + kesikli/simge ayrımı korunur | Anlık |

Aynı alt ağaç yapısı korunur (`enabled:false`, State bozulmaz; `aurora_glass.dart` yorumu). Düz kipte **bilgi kaybı yok**: durum etiketi her zaman metindir.

---

## 7. Ekranlar arası geçişler

Yalnız mevcut hareket sabitleri: `motionFast` 120 ms, `motionBase` 200 ms, eğri `motionEase` (`Curves.easeOut`) (`tokens.dart:96-98`). Yeni süre/eğri yok.

| Geçiş | Süre/eğri | `reduceMotion` yedeği |
|---|---|---|
| Satır/çip dokunma geri bildirimi, etiket değişimi | 120 ms easeOut | Anlık |
| Gün↔hafta↔ay↔ufuk | 200 ms easeOut (çapraz solma + hafif ölçek; yakınlaştırılan satır yerinde kalır) | Anlık kesme |
| Tarihe atla (şerit ok/sheet) | 200 ms (nehir kayarak hedef güne; uzak mesafede kayma yok, çapraz solma) | Anlık |
| Sheet açılış/kapanış (ayrıntı, onay, tarihe git, yanıt kartı) | 200 ms easeOut, arka solma | Anlık |
| Onayla: algılandı → planlanan/onaylı (camsı→opak) | 200 ms | Anlık, etiket metni değişir |
| Sekme değişimi | 120 ms çapraz solma | Anlık |
| Nehir → Alan derin ekran | Mevcut `context.push` geçişi aynen (yeni geçiş yok) | Sistem |
| Anlat/Sor genişlemesi | 200 ms yukarı büyür | Anlık |

Ekran okuyucu: odak her geçişte yeni katmanın başlığına taşınır; "Hafta görünümü" gibi duyuru (`liveRegion`). Sheet kapanınca odak çağıran satıra döner. Pinch erişilebilir değildir; segment/ok her zaman var.

---

## 8. Gerçek veriyle çalışan ve boş veri durumları

| Alan/ekran | Boş veri | Dolu veri |
|---|---|---|
| Nehir gün | W11: eksen + şimdi + "plan yok" + 3 örnek cümle çipi | W1; satırlar yalnız mevcut üreticilerden (rutin, ADR-0003 kartları, onaylı aday, eğitim görevi, "Cihazdan" HC okuması); durum etiketi §6 tablosundan; veri yoksa satır yok, **uydurma yok** |
| Hafta/Ay | Boş gün hücresi nokta yok; "Bu hafta plan yok" | Gün başına ≤3 nokta + "N acil" |
| Ufuk | "Hedef tarihi yok · [Hedef ekle ▸ `/life/goals/new`]" | Çeyrek/hedef satırları |
| Onay şeridi | Çizilmez | N bekleyen (oturum içi aday; "Cihazdan" satırı şeritte DEĞİL) |
| Alanlar | Her satırda mevcut bakış sorusu; özet satırı yok | Özet satırı (örn. "2 yaklaşan ödeme") yalnız onaylı/yerel veriden |
| Finans | "Bugün için işlem yok" (UX-01 §10 #9) aynen | Mevcut ekran |
| Değişimler | "Çapraz örüntüler." + "≥5 ortak gün gerekir" (UX-01 §10 #3) | W9; kaynaksız satır çizilmez |
| Hafıza | "Henüz bir şey öğrenmedim" | Liste, %güven, kaynak |
| Sor | "Bu konuda kaydın yok" (`noRecords`) | Kaynaklı yanıt |

Veri kalıpları: satır sayısı sınırsız değil: gün düzeyi ilk 50 satır + "daha fazla"; hafta ≤3 nokta; yoğun gün "N satır ▸". Planlanan/gerçekleşen ayrımı veri varken de aynı biçimdedir. **Dolu veriyle görünüm doğrulanmadı** (UX-01 §11); Aşama 6 prototipi boş + dolu + yoğun gün senaryolarını koşar.

---

## 9. Yüklenme, çevrimdışı, hata, izin reddi ve onay durumları

| Durum | Davranış | Atıf |
|---|---|---|
| Yüklenme | Satır iskeleti (düz `bgElevated` bloklar, `reduceMotion`'da sabit); veri gelene dek bölüm hiç çizilmeyebilir: öncelik bölümü "yüklenirken/kart yoksa hiçbir şey çizme" kuralı korunur | ADR-0003 §4, ADR-0005 madde 3 |
| Çevrimdışı | Genel şerit aynen (`app_shell.dart:55-83`); nehir, Sor (yerel), onay, alanlar çevrimdışı çalışır (offline-first); yalnız bulut AI/sync gerektirenler "çevrimdışı" der | UX-01 §2, ADR-0004 |
| Hata (depo/okuma) | "Okunamadı · [Yeniden dene]"; ham hata sızmaz; Bugün düşmez (boş liste) | ADR-0003 §6, ADR-0004 §5 |
| İzin reddi (Health Connect/HealthKit) | Bugün'ü/nehri etkilemez; Sağlık başlığında "Bağlı değil · [Bağlan]" ve Ben > İzinler'de "kapalı"; tekrar tekrar sorma yok | ADR-0003 §6, `health_connect_card.dart:24` |
| Takvim izni | v1'de yok (kod yok); eklenirse red = satır "kapalı", nehir yerel kalır | UX-01 §3, ADR-D02 |
| Ses izni/STT yok | Mikrofon düğmesi pasif + "Yazarak anlat"; otomatik gönderim yok | UX-01/M §1-6 |
| Onay | "Onayla" tek adım; eksik alan varsa pasif + neden; reddet = kalıcı yazım yok; onaylı kayıtta Sil = onay sorusu | ADR-0001 §2, T§3.3-7 |
| Onay bekleyen kalıcılığı | Oturum içi garanti; kapanışta düşen taslak ekranda yazılı (W6); kalıcı kutu ADR-D02 | ADR-D01 Soru 5 |
| Çift kayıt | `identicalSource` reddedilir; `possibleTwin` belge türlerinde sorulur | ADR-0002 §2 |
| Para birimi çelişkisi | Tüm parti durur, kart nedeni söyler; tutar dönüştürülmez | ADR-0002 §4 |
| Kaydedilmemiş form | Derin formlarda `PopScope` koruması eklenir (bugün 0, UX-01 §2); yalnız yeni katmanlarda zorunlu | S8 |
| Senkron/bağlantı göstergesi | Tek durum şeridi (W1); bugün rozet çizilmiyor (`atoms.dart:119-123`); gerçek bağlantı yalnız çevrimdışı şeridinde → gösterge **yeni iş** | UX-01/M §1-9 |

---

## 10. Erişilebilirlik ve performans kuralları

**Erişilebilirlik**
- **Metin ölçeği:** her yeni ekran `textScaler` 2.0 ile sınanır (ADR-0007 madde 4 emsali); satırlar taşmak yerine alt satıra iner; durum etiketi kısaltılmaz. UX-01 §5 boşluğu: uygulama genelinde ölçek sınaması yok → UX-05f'de ana 6 ekran için widget testi.
- **Kalın metin:** `MediaQuery.boldTextOf` yalnız `pomodoro_screen.dart:197`'de (UX-01 §5) → yeni bileşenlerde zorunlu; mevcut ortak bileşenlere (`LifeType`) genel desteği **açık iş** (UX-05f).
- **Semantics:** her satır tek düğüm: "Durum etiketi, başlık, saat, kaynak"; algılanan satırda ek "onayla" eylemi; Anlat/Sor `textField` + durum; yakınlaştırma segmenti `selected` semantiği; sheet'te odak tuzağı ve geri dönüş. Mevcut `Semantics(` 36 satırdır (UX-01 §5); yeni ekranlar `ensureSemantics` testi ile.
- **Dokunma hedefi:** ≥48 dp (≥44 pt alt sınır; ADR-0007 madde 4 ile aynı); satır içi küçük eylemler (kaynak çipi, onay) tek hedef 48 dp.
- **Kontrast:** metin ≥4.5:1, simge/kenar ≥3:1 (WCAG AA hedef). Kontrast ölçümü/testi bugün yok (UX-01 §5) → UX-05f'de token çiftleri ölçülür; **değer değişmez**: yetersiz çift çıkarsa kullanım yeri (hangi token hangi yüzeyde) değişir, değer değişikliği kurucuya taşınır. Renk tek ipucu değildir (etiket + simge + kenar biçimi).
- **Reduce/Contrast/Transparency:** §6 düz yedek tablosu; üç anahtar da tek `AppearanceScope` kaynağından (`appearance_preferences.dart:111-125`).
- **Golden test:** bugün 0 (UX-01 §8); UX-05f'de 6 ekran × açık/koyu × Camı azalt (görüntü karşılaştırması).
- **Ses/konuş:** gürültülü ortam ve dokunma tercihi için çip/dokunma yolları eşdeğer (UX-02 §2 riski).

**Performans**
- **Blur bütçesi:** ≤3 eşzamanlı `BackdropFilter` (alt çubuk, Anlat/Sor, bir sheet); satırlar/kartlar blursuz; Camı azalt veya yüksek kontrast = 0. Düşük donanımın **otomatik algısı kodda yok** (UX-02 §0 S2): v1'de statik bütçe + kullanıcı anahtarı; otomatik algı (kare süresi izleme) **açık/karar gerekli**.
- **Liste:** nehir `SliverList` tembel; satır `const` ve `RepaintBoundary`; gün düzeyi ilk 50 satır; hafta/ay düzeyinde yalnız sayaç sorgusu (satır yüklenmez).
- **Sorgu:** aralık-temelli (gün/hafta/ay penceresi) ve sağlayıcı önbelleği; yeni indeks/şema yok (şema değişikliği önerisi **açık/karar gerekli**).
- **Ölçüm:** hedef 60 fps kaydırma, ilk anlamlı çizim ≤1 sn (hedef, ölçülmedi); gerçek cihaz kanıtı LIFE-P0-08 (BLOCKED_ACCESS, UX-01 §11) bağımlı.

---

## 11. Yeni ve mevcut bileşenlerin eşleştirilmesi

| Mevcut bileşen / dosya (UX-01 atıflı) | Karar | Not |
|---|---|---|
| `TodayScreen` (`today_screen.dart:28,65-118`) | **Dokunma** | Bayrak kapalıyken aynen; açıkken: /today→/nehir yönlendirmesi LIFE-UX-05'e kalır (prototipte yalnız /, onboarding sonrası ve /home); bileşenleri aşağıda yeniden kullanılır |
| `TodayPrioritySection` (ADR-0003, `today_screen.dart:74`) | **Yeniden kullan** | Satır olarak (ACİL/Planlanan); kaynak sheet aynen |
| `TodayRoutinesSection` (`today_routines_section.dart:35,89,128`) | **Uyarla** (parametre yok) | Seçili gün = bugün iken aynen; ≠ bugün iken gösterilmez, yerine yeni salt-okunur rutin satırı |
| `DaySummaryCard` (`day_summary_card.dart:31`) | **Uyarla** (parametre yok) | Seçili gün = bugün iken aynen; ≠ bugün iken yeni salt-okunur özet |
| `HydrationCard` (`hydration_card.dart:34`) | **Uyarla** (parametre yok) | Yalnız seçili gün = bugün iken Hızlı kayıt'ta; aksi halde gösterilmez |
| `TodayDomainPanel` iç kartları (`today_domain_panel.dart:195-280`), `TodayDomainHeader` | **Yeni** (yeniden kullanılmaz) | Özel iç yapı; nehirde "Alan özeti" yeni ince bileşenler aynı provider'ları okur (05a/05e) |
| `CycleSection` (`cycle_tracking.dart:128`, public) | **Yeniden kullan** | 05e: yeni Sağlık sarmalayıcısında, izinliyse; `TodayScreen`/`health_screen.dart` değişmez |
| Günlük `_journal`/`_saveJournal`/`_archiveRow` (`_TodayScreenState` özel) | **Yeni** (`GunSonuBolumu`) | Aynı `journalProvider.addEntry` çağrısı; `TodayScreen`'e dokunulmaz; yalnız seçili gün = bugün iken yazar |
| `CaptureBar` (`capture_bar.dart:465,477,483,113,377`) | **Uyarla** (parametre yok) | Kalıcı Anlat/Sor katmanı; mikrofon/fiş/gönder aynen; ölçüm/finans tarihi `todayDateProvider` = bugün (kart açık söyler, W4) |
| `capture_confirm_sheet.dart` | **Uyarla** | Onay kartı; `canPersist` kapısı değişmez |
| `MemoryAskEntry` (`memory_ask_section.dart:17`), İçgörü "Kayıtlarına sor" | **Uyarla** | Tek kanala bağlanır; `MemoryQuestionParser` aynen |
| `offline_parse_service.dart`, ADR-0002 aday ayrıştırıcı | **Yeniden kullan** | Niyet yönlendirici yeni sarmalayıcı (**Yeni**) |
| `DiscoverLensesSection` (`home_screen.dart:105`), `HomeScreen` | **Yeniden kullan** | Alanlar ana; anahtarlar korunur |
| `HealthConnectCard` (`health_connect_card.dart:24`) | **Yeniden kullan** | Alanlar/Sağlık; nehirde değil |
| `AppShell` (`app_shell.dart:18-102`), `LifeMainTabs` (`life_main_tabs.dart:11-23`) | **Dokunma** | Değişmez; yeni `NehirIskelesi` kendi çubuğunu taşır |
| `LifeBottomTabBar` (`atoms.dart:956`) | **Yeniden kullan** | `NehirIskelesi` çubuğu bunun üzerine |
| `LifeTopBar` (`atoms.dart:1060`), `LifePageScaffold` (`:1135`), `LifeButton` (`:725`), `PillNav` (`:19`) | **Yeniden kullan** | Tarih şeridi `LifeTopBar` üzerine; segment `PillNav` |
| `HubSheetRow` (`hub_sheet.dart:77`) | **Yeniden kullan** | Tarihe git/ayrıntı sheet satırları |
| `LifeGlass` (`aurora_glass.dart:37`), `AuroraSettings`, `AppearanceScope` | **Yeniden kullan** | Üst katman |
| `GlassCard`, `GlassButton` (düz) | **Yeniden kullan** | Yüzey kartları |
| `WeeklyScreen` (`weekly_screen.dart:33`), `/monthly` | **Yeniden kullan (derin)** | Özet ekranları ve veri kaynağı; Premium kapısı aynı |
| `ChipAtom`, `LifeButton`, `Table`/`GridView` | **Yeniden kullan** | Elle çizilen ay ızgarası (yeni bağımlılık yok) |
| Alan ekranları (`finance_screen.dart:25`, `health_screen.dart:26`, `education_screen.dart:22`, `life_dashboard_screen.dart:25`, `assets_list_screen.dart:16`) | **Yeniden kullan** | Derin katman; bayrak koşullu durum başlığı (05e) |
| `memory_facts_screen.dart:24`, `your_data_screen.dart`, `settings_screen.dart:37` | **Yeniden kullan** | Ben; yalnız izin özeti başlığı **yeni** |
| `todayDateProvider` (`health_entry_providers.dart:20`) | **Dokunma** | Global; nehir ona YAZMAZ |
| `table_calendar` (`pubspec.yaml:76`) | **Kullanılmaz** | Yeni bağımlılık/lisans kararı gerekmez |
| **Yeni:** `NehirIskelesi`, `nehirSeciliGunProvider`, `HizliKayitSayfasi`, `GunSonuBolumu`, `NehirEksen`, `NehirSatiri`, `DurumEtiketi` (5 durum), `ZamanSegmenti`, `TariheGitSheet`, `OnayŞeridi`, `YanitKartı`, `NiyetYonlendirici`, `AlanDurumBasligi`, `NehirOkumaModeli` (salt okuma bileşimi) | **Yeni** | `lib/features/nehir/` öneri; `domain/` data import yasağı (`tool/architecture_check.sh`) |

---

## 12. Mevcut ekranlardan yeni deneyime geçiş planı

**İlke: veri ve iş mantığına dokunulmaz (T§7 Aşama 7).** Drift şeması, Hive, repository'ler, ADR-0001/0002/0003/0004 sözleşmeleri değişmez. Yeni katman yalnız okuma bileşimi (view-model) ve sunumdur; kalıcı yazım yine `CaptureCommitService`/mevcut ekranlardan geçer.

1. **UX-04 — Bayrak ve `/nehir` iskeleti.** Bayrak: derleme zamanı `--dart-define` (örnek ad `ENABLE_GUN_NEHRI`; `runtime_flags.dart` deseni) + isteğe bağlı kullanıcı anahtarı (Hive `app_meta` dilimi, ADR-0005 emsali, yeni şema yok); ad ve anahtar kararı UX-04'te. Bayrak router'da **yalnız** `/nehir` rotasını ve açılış yönlendirmelerini açar (`/today` yönlendirmesi UX-05'e kalır); `AppShell`/`LifeMainTabs` ve mevcut ekranlar değişmez. Bayrak kapalıyken **rota listesinin anlık görüntüsü** (sayı değil, tam liste) ve `LifeMainTabs` eşlemesi testle sabitlenir; açıkken tek fark `/nehir` ve yönlendirmedir.
2. **UX-05a–05f** (§14) bayrak arkasında, test-önce, her adım ayrı PR; her PR "bayrak kapalı = regresyon yok" testi içerir.
3. **Açılış:** bayrak açıkken üç `/home` hedefi de `/nehir` olur: `initialLocation` (`router.dart:59`), onboarding sonrası yönlendirme (`:86`) ve `/` yönlendirmesi (`:106`); `/today`→`/nehir` yönlendirmesi LIFE-UX-05'e kalır. `/home` rotası kendisi kalır (Alanlar ana); kapalıyken değişmez. Alanlar/Değişimler/Ben'e eklenen bloklar (özet satırı, durum başlığı, izin özeti) ekran içinde bayrak koşulludur (05e/05f); bayrak kapalıyken piksel aynı.
4. **Keşfet:** `/home` ve ADR-0007 testleri bayrak açıkken de yeşil kalır (anahtarlar aynı).
5. **Yayın:** dahili → kapalı test → varsayılan açık; mağaza/sürüm/varsayılan açma **kurucu onayı** (ürün mağaza durumu: iOS 1.6.1 beklemede; develop'ta P0-02…07; UX-01 §11).
6. **Geri alma:** bayrağı kapatmak (ADR-D01). Yeni veri yazılmadığı için kayıp yok.
7. **Bağımlılıklar:** ADR-D02 (takvim izni, kalıcı bekleyen aday, aday saati, ertele yazımı, Premium kapıları, bulut AI) yalnız 05b'nin ertele yazımı/Premium kapısı, 05c'nin bulut/çip→aday kısmı, 05d'nin kalıcı bekleyen kısmı ve 05g'yi bloklar (§14 sıra ile aynı); 05a, 05e, ızgara/atlama ve diğer v1 işlevler beklemeden başlar. Yeni bağımlılık yoktur.

---

## 13. UX test senaryoları

**Protokol (hedef; ölçülmemiş).** Rehbersiz 5 yeni kullanıcı × 7 görev; ölçüler: tamamlama süresi (sn), dokunuş sayısı (yazma hariç), hata oranı (yanlış ekran/yanlış kayıt/yardım isteme). Eşik: 7 görevin hepsi ≥4/5 kullanıcıda başarılı ve belirtilen süre/dokunuş içinde. Ön koşul: Aşama 6 etkileşimli prototip (yoksa gerçek uygulama bayraklı). Boş **ve** dolu veri iki ayrı tur.

### 13.1 T§3.4 tasarım testi (7/7)

| # | Görev | Bugün (UX-01/M §5) | Yeni yol | Süre | Dokunuş | Hata ölçütü |
|---|---|---|---|---|---|---|
| 1 | Bugünkü görevlerini bul | Kısmen | Açılış = Nehir şimdi bölgesi | ≤5 sn | 0 | Yanlış sekme/yardım isteyen = hata |
| 2 | Yarının takvimine geç | Hayır | `›` veya "Yarın" çipi | ≤5 sn | 1 | Yanlış gün açılan = hata |
| 3 | Gelecek ayın bir gününü incele | Hayır | Tarih şeridi → `›` (ay) → gün (günü dokunmak = git; Git düğmesi yok) | ≤15 sn | ≤3 | Ay ızgarasını bulamayan = hata; ızgara v1'de vardır, Premium durumu ayrı (kurucu) |
| 4 | Doğal dille yeni etkinlik (v1: gün düzeyinde randevu; saat ham metinde) | Kısmen | Anlat/Sor: yaz → gönder → Onayla | ≤25 sn | ≤3 (+yazma) | **Yanlış tarih/saat kalıcı yazılan = 0** (onaysız yazım yok); karttaki yanlışı düzeltemeyen = hata |
| 5 | Geçmiş harcama/sağlık bilgisine ulaş | Evet | Alanlar → Finans/Sağlık → ilgili segment; veya Sor | ≤15 sn | ≤3 | Yanlış alan = hata |
| 6 | LifeOS bilgiyi nereden öğrendi | Kısmen | Satıra dokun → kaynak sheet'i | ≤8 sn | 1 | Kaynağı bulamayan = hata |
| 7 | Hatalı bilgiyi düzelt | Kısmen | Satır → Düzelt → Kaydet | ≤25 sn | ≤3 | Onaylı kayıtta yol yoksa = hata; **veri katmanı açık sınırı (§5 W12)**: çıkana dek 7. görev yalnız oturum içi taslak/rutin için ölçülür |

Ek senaryolar (B6/B7, bu belgenin vaatleri): **8** Rutini tamamla/atla: seçili gün = bugün iken Nehir satırı → Tamamla veya Atla, ≤2 dokunuş, satır "Gerçekleşen"e döner (hata: durum değişmeyen); geçmiş/gelecek günde düğmeler pasif ve nedenli, bugüne yazma 0 (hata: yanlış güne yazılan). **9** Ertele dene: v1'de düğme pasif ve nedeni yazılı (hata: sessizce başarısız olan; ADR-D02 sonrası ≤3 dokunuş). **10** Planlanan↔Gerçekleşen: geçmiş onaylı randevu "Onaylı" görünür ("Gerçekleşen" görünmesi = hata, §6 tablosu). **11** Seçili gün ≠ bugün iken kayıt: kartta tarih açık, kullanıcı seçmeden yazılmayan (hata: sessiz yanlış gün = 0). **12** Bugün öğeleri: Ön tablo C'deki her öğeye ≤3 dokunuşta erişilir (ör. günlük, ruh hâli, su +250).

### 13.2 T§3.3 "istenmeyenler" (7/7) ve tasarımın kaçınması

| # | İstenmeyen | Tasarım nasıl kaçınır | Ölçülebilir kontrol |
|---|---|---|---|
| 1 | Açılışı manuel formlarla doldurmak | Açılış = Nehir; yalnız Anlat/Sor katmanı; hızlı çipler/"+"/su düğmeleri nehir ilk ekranından çıkar; "+ Hızlı kayıt" sayfasında ve alan derin görünümünde durur (Ön tablo C); günlük/ruh hâli Gün sonu bölümünde (aşağıda, sakin alan) | İlk ekranda form alanı ≤1 (Anlat/Sor); manuel "+" düğmesi sayısı 0 |
| 2 | Tüm alanlara tek tek kayıt şart | Hiçbir alan zorunlu değil; "henüz uyku kaydı yok" çağrı kartı yok; boş durumda yalnız örnek cümle | Boş nehirde "Kaydet" çağrı kartı 0 |
| 3 | Kaynaksız AI içgörüsü | Her içgörü/yanıt kaynak + güven çipi; kaynak yoksa "bilmiyorum"; bulut AI kapalı; ADR-0008 uyarısı | Kaynak çipi olmayan içgörü satırı 0 (widget testi) |
| 4 | Sürekli puan/performans yargısı | Puan yok; yoğunluk = nokta sayısı; Değişimler yargısız ("tamamlandı", "ertelendi"); Karakter skoru nehirde yok (`/life/character` derin, aynen) | Nehir/Değişimler'de skor/yüzde-başarı ifadesi 0 (l10n anahtar taraması) |
| 5 | Takvimi ikincil/zor bulunan özellik yapmak | Takvim açılış ekranının kendisi; tarih şeridi kalıcı; yarın 1 dokunuş; ay ızgarası 1 segment | §13.1 #2 ve #3 eşikleri |
| 6 | Finans/sağlık analizini kaldırmak | Ön tablo B: tüm alan rotaları aynen derin katmanda | Rota listesi anlık görüntüsü (tam liste) eşit; Ön tablo C'de karşılıksız Bugün öğesi 0 |
| 7 | Onaysız geri dönüşü zor işlem | Her kalıcı yazım Onayla ister (`canPersist`); Sil onay sorar; ertele/düzelt izli | Onaysız yazım yolu 0 (test: Anlat/Sor onaysız `capture_candidates` yazmaz) |

Ek ölçüt (T§3.2-A/B): "gerçekleşmemişi gerçekleşmiş göstermek" 0 — birim testi §6 tablosunun koşul sütunundan yazılır (girdi: kaynak türü, `canPersist`/`confirmedAt`, tarih, tamamla işareti, HC bayrağı → tek durum; Algılandı/Öneri/Cihazdan'da "Gerçekleşen" çıkamaz; geçmiş onaylı randevu "Onaylı").

---

## 14. Uygulama backlog'u ve kabul kriterleri

Genel kural: her bilet bayrak arkasında (UX-04), test-önce (önce kırmızı test), "bayrak kapalı = mevcut ekranlar aynı" regresyon testi, `flutter analyze` + ilgili widget testleri; renk/tema değişikliği yok; merge/deploy/mağaza kurucu onayı. **Yerelleştirme:** yeni her etiket/metin 14 dil + es_419/pt_BR/zh_Hans takma adlarıyla 17 ARB dosyasına eklenir; nedensellik dili lint'i 14 dilde yeni metinler için koşar (PR #235 kapsamı genişletilir).

| Bilet | Kapsam | Bağımlılık | Kabul (özet) | Boyut |
|---|---|---|---|---|
| **UX-04** | Bayrak + `/nehir` rotası + `NehirIskelesi` (kendi çubuğu, boş); `/today` yönlendirmesi UX-05'e kalır | — | Bayrak kapalı: rota listesi anlık görüntüsü ve `LifeMainTabs` eşlemesi aynı; açık: yalnız `/nehir` eklenir (+ üç `/home` hedefi), çift çubuk yok | S |
| **LIFE-UX-05a** | Gün Nehri çekirdeği: `NehirOkumaModeli` (salt okuma; rutin, onaylı aday, ADR-0003 kartları, HC okuması), `nehirSeciliGunProvider`, `NehirEksen`, saatli/Gün içi gruplar, 5 durum etiketi (§6), Gün sonu bölümü (günlük, ruh hâli), Ön tablo C eşlemesi, W1 ve W11 | UX-04 | 8 soru yanıt yerleri (boşta bile); §6 durum eşleme birim testi; Ön tablo C'de karşılıksız öğe 0; `todayDateProvider`'a yazma 0 (test); seçili gün ≠ bugün → hiçbir yazma bugüne gitmez ve yanlış günün özeti çıkmaz (test: DaySummaryCard/HydrationCard/rutin bölümü gösterilmez, salt-okunur özet çıkar); "Alan özeti" ve Gün sonu bileşenleri; textScaler 2.0; Camı azalt düz yedek; blur ≤3 | L |
| **LIFE-UX-05b** | Zaman: segment (Gün/Hafta/Ay/Ufuk), Tarihe git sheet, `nehirSeciliGunProvider` UI, elle çizilen ay ızgarası (bağımlılık yok), rutin tamamla/atla (yalnız seçili gün = bugün; geçmiş/gelecekte pasif), eğitim görevi yazım kararı (bugün için; v1 kararı bu bilette); ertele/yeniden planla **salt-okunur pasif** (yazım ADR-D02) | 05a; Premium durumu: kurucu (ızgara kapısı yayında bağlanır) | §13.1 #2: 1 dokunuş; #3: ≤3; #8 rutin tamamla/atla (yalnız bugün; geçmiş/gelecek pasif); #9 ertele pasif+neden; #10 Onaylı≠Gerçekleşen; hafta/ay pinch'siz erişilebilir; `/monthly` Premium kapısı değişmez; seçili gün ≠ bugün iken kayıt kartı tarihi açık gösterir (test) | L |
| **LIFE-UX-05c** | Anlat/Sor kalıcı katman: `NiyetYonlendirici` (kural), onay kartı (W4), yanıt kartı (W5), çip→ön doldurma | 05a; ADR-D02 (çip aday yolu); bulut AI kararı: kurucu (kapalı kalır) | "+ Hızlı kayıt" sayfası (7 çip + su); örnek cümleler v1 kapsamında; seçili gün kuralı (W4); soru kayda dönüşmez; onaysız yazım yok; ADR-0001/0002/0004/0008 testleri yeşil; belirsizde [Kaydet][Sor] | L |
| **LIFE-UX-05d** | Onay şeridi/kartları (W6), kaynak/güven çipi, W12 ayrıntı sheet; kalıcı bekleyen aday **şeması hariç** (ADR-D02) | 05a, 05c | Bekleyen kayıt oturum içinde gizlenmez (sınır ekranda yazılı; kalıcı şema ADR-D02); Kaynak 1 dokunuş; onaylı kayıtta düzeltme/ertele durumu ADR-D02'ye kadar pasif ve nedenli | M |
| **LIFE-UX-05e** | Alanlar ana (W7) özet satırı, nehirde "Alan özeti" ince bileşenleri (aynı provider'lar), izinliyse Sağlık sarmalayıcısında public `CycleSection` (üretici/izin kuralıyla; mevcut ekrana dokunmadan), Alanlar durum başlığı (W8), Ben izin özeti (W10); mevcut alan ekranları aynen | UX-04 (05a'dan bağımsız başlayabilir) | ADR-0007 testleri yeşil (anahtarlar aynı); alan rotaları değişmez; izin satırları mevcut ayarlara bağlı, yeni izin yok | M |
| **LIFE-UX-05f** | Değişimler (W9): zaman farkı bandı, kaynak+güven çipi zorunluluğu, tutarsızlık satırı; erişilebilirlik/performans sertleştirme: kalın metin, textScaler genel sınaması, ilk golden altyapısı (6 ekran × açık/koyu × Camı azalt), kontrast ölçümü | 05a, 05e | Kaynaksız satır 0; korelasyon dili lint (PR #235) yeşil; golden ve kontrast raporu; otomatik donanım algısı kararı ADR-D02'de | M |
| **LIFE-UX-05g** (v2 adayı) | Üreticiler: "geçen haftadan beri" fark hesabı, tutarsızlık dedektörü, uyku/hedef değişimi, HC okuması onay/düzeltme akışı, aday saati saklama | ADR-D02 (şema); 05d, 05f | [v2] satırları kaynaklı çizilir; kaynaksız satır 0; nedensellik lint'i yeşil | L |

**Sıra ve paralellik:** UX-04 → 05a → (05b ∥ 05c ∥ 05e) → 05d → 05f; 05g v2. ADR-D02 yalnız şu parçalara bağlıdır: 05b ertele/yeniden planla yazımı ve Premium kapısı, 05c bulut AI ve çip→aday yolu, 05d kalıcı bekleyen aday, 05g tamamı; bu parçalar ADR-D02'den önce başlamaz. Bunun dışındaki kapsam (05a, 05e, ızgara/atlama, rutin tamamla/atla, onay sheet'i, v1 sorgular) ADR-D02 beklemeden başlar.

**Kurucu kararı işaretlenen noktalar (özet):** (1) takvim temel yüzey/ay ızgarası Premium olup olmadığı; (2) bulut AI açılması; (3) izinli dış takvim bağlantısı (izin/gizlilik); (4) mağaza yayını/varsayılan açma; (5) masaüstü hedef platform. Yeni bağımlılık/lisans kararı yok (ızgara elle çizilir). Hiçbiri bu belgede karara bağlanmadı.

**Doğrulanamayanlar:** dolu veride Nehir yoğunluğu; saat bilgisinin aday kaydında saklanıp saklanmadığı (UX-01/M §5-4); Health Connect'in uygulama içinden kapatılması; masaüstü platform desteği; gerçek cihaz performansı (LIFE-P0-08); Ufuk düzeyindeki mevcut ekranların tarihli içeriği.

## 05e uygulama notu (2026-11-11, LIFE-UX-05e)

**Uygulandı (bayrak `ENABLE_NEHIR` arkasında, yeni ekran/Drift şeması yok):** Gün Nehri'nin Alanlar sayfası (`nehir_alanlar.dart`) alan başına mevcut yerel veriden tek satır özet gösterir: Finans "bugün N işlem", Sağlık "bugün N sağlık kaydı", Eğitim & İş bugünkü çalışma dakikası, Yaşam "N aktif rutin", Varlıklar "N varlık · M vadesi geldi". Kaynaklar mevcut sağlayıcılardır (`nehir_alan_ozet.dart`), her biri bağımsız ve paralel okunur; boş/okunamayan kaynakta özet çizilmez. Satır dokunuşu mevcut alan rotasını `push` eder. Sayfa her açılışta `todayStudyLogsProvider` ve `activeRoutinesProvider`'ı tazeler (gece yarısı sonrası eski gün kalmasın). Metinler ARB'de (17 dosya), satırlar ≥48dp ve `Semantics(button, onTap, label)` kalıbında.

**Karar:** W7'deki "`/home` Alanlar ana özet satırı" kalemini Nehir'in Alanlar sayfası karşılar; `/home` ekranı bu dilimde değişmedi (kapalı bayrakta piksel aynı kalır).

**Ertelendi (öneri: 05e2):** uyku/su özeti; Sağlık sarmalayıcısında public `CycleSection` (izin/üretici kuralıyla); Alanlar durum başlığı (W8: kaynak/izin/senkron); Ben izin özeti (W10); `/home` ekranına bayrak koşullu özet satırı (gerekirse). **05d'ye bağlı (BLOCKED_POLICY):** kalıcı bekleyen aday ve ona bağlı her şey; şema/migration yok.
