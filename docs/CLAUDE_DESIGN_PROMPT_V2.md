# LifeOS — Claude Design Prompt V2 (Production-Ready, Tabs + Günlük Plan Hibrit)

> **Yapıştırma talimatı:** Bu dokümanı olduğu gibi `claude.ai` üzerinde **artifact modunda** Claude'a ver. Çıktı olarak çalışan, tıklanabilir HTML + Tailwind prototipleri istiyorum. Hiçbir madde yorumlanmaya açık değil — tasarım felsefesi ihlali = yeniden çiz. Üreteceğin her ekran, son aşamada birebir Flutter widget'larına çevrilecek; isterken bunu zihninde tut.
>
> **Versiyon notu:** Bu V2, Nisan 21 V1'inin üzerine kurulu. Yeni eklenenler: (1) **Tabs + Günlük Plan** hibrit şablonu — her domain ekranı pill-nav + saatlik timeline ile çalışacak. (2) **Vehicle** modülü. (3) **Z-Raporu** ve **AI Companion** ekran spec'leri. (4) **Production-ready Flutter widget eşleme tablosu**. (5) Backend tamamen ayakta — UI'ı mevcut provider'lara bağlayacaksın.

---

## 0. Tek Cümlede Brief

LifeOS, **sağlık · finans · eğitim · yaşam · araç** alanlarını tek bir offline-first Flutter uygulamasında birleştiren kişisel yaşam işletim sistemi. Backend %95+ hazır (5 modül, 23 Supabase tablosu, Gemini AI, korelasyon motoru, Z-Raporu, AI Companion). Frontend yenidir. Senden, **"daha az şey göstererek daha çok şey anlatan"** ve **"tablar + günlük plan" hibrit yapısıyla** her domain ekranını gezen, sakin, kâğıt hissiyatlı bir arayüz tasarlamanı istiyorum. Estetik referans: Claude.ai'nin kendi artifact dilinin ruhu.

---

## 1. Tasarım Felsefesi (İhlal eden her karar yanlıştır)

1. **Sakinlik > Yoğunluk.** Ekran başına bilgi yoğunluğunu düşür. Boşluk (whitespace) lüks değil zorunluluktur.
2. **Kâğıt hissiyatı.** Soğuk mavi "tech" paleti yok. Sıcak off-white arka plan, hafif kontrastlı doku. Glassmorphism YASAK.
3. **Tipografi öncelikli.** Renk ve ikon değil; tipografik hiyerarşi bilgi taşısın. Başlıklar serif, sayılar mono.
4. **Kart salvosu yok.** Ekran "shadow'lu kartların yan yana dizildiği" galeri değil; bir **belge / defter** gibi akar.
5. **Maks. 3 vurgu rengi.** Geri kalan grayscale + warm tint.
6. **İkonografi minimal.** Tek-çizgili, 1.5 px stroke, Lucide. Dolu ikon yok.
7. **Animasyon = nefes.** Bouncing, spring, parallax yok. Yalnızca 200 ms ease-out opacity + 4–8 px translate.
8. **Veri gösterirken saygı.** Kullanıcının 3 yıllık kilo grafiği bir "feature" değil, hatıradır — öyle sun.
9. **Üretim disiplini.** Her tasarım kararı bir Flutter widget'ına çevrilebilir olmalı. Çevrilemeyen kararı verme.

---

## 2. Görsel Sistem

### 2.1 Renk Paleti (Claude-esque warm minimal)

```css
/* Light */
--bg-primary:    #FAF9F6;   /* kâğıt beyazı */
--bg-elevated:   #F3F1EC;   /* hafif yükseltilmiş alan */
--bg-inset:      #ECE9E2;   /* input, kod bloğu */
--ink-primary:   #1F1E1B;
--ink-secondary: #5C5A53;
--ink-tertiary:  #8A887F;
--line:          #E2DFD7;

--accent:        #C86B3C;   /* terracotta — yalnız CTA, aktif durum, progress */
--accent-soft:   #EADFCF;   /* accent zemini */
--success:       #6B8E5A;   /* sage — sadece "tamamlandı" */
--warning:       #B88A3E;   /* ambra — sadece "dikkat" */
--danger:        #A84A3A;   /* restrained red — sadece "sil/geri alınamaz" */

/* Domain renkleri (sadece chip ve nokta için, yığın grafikte değil) */
--health:    #6B8E5A;       /* sage */
--finance:   #B88A3E;       /* ambra */
--education: #4A6FA5;       /* slate blue */
--life:      #8E6BA0;       /* dusty plum */
--vehicle:   #5C7A8E;       /* ocean grey */

/* Dark */
--bg-primary:    #17160F;
--bg-elevated:   #1F1D14;
--ink-primary:   #EDEAD9;
--accent:        #D88255;
```

### 2.2 Tipografi

- **Başlıklar (H1–H3):** `Fraunces` veya `Source Serif 4` — serif, optik boyutlu.
- **Gövde:** `Inter` veya `Söhne` — 15/16 px, satır aralığı 1.55.
- **Sayısal veriler:** `iA Writer Duo` / `JetBrains Mono` — tabular-nums. Kilo, tutar, süre, KM HEP mono.

| Rol | Boyut | Stil |
|-----|-------|------|
| H1 | 28 px | serif, tracking -0.02em |
| H2 | 20 px | serif |
| Section label | 11 px | sans, uppercase, letter-spacing 0.08em, ink-tertiary |
| Body | 15 px | sans, ink-primary |
| Caption | 13 px | sans, ink-secondary |
| Numeric large | 36 px | mono, tabular-nums |
| Numeric inline | 15 px | mono, tabular-nums |

### 2.3 Spacing & Layout

- 8 px grid. Kart iç padding min 20 px, section aralığı min 32 px.
- Mobil: full-bleed, 24 px yan padding. Tablet/web: 680 px merkez kolon.
- Border yerine **üstten 1 px line** veya hiç çizgi — shadow YOK.
- Radius: 12 px (kart), 8 px (input/chip), 999 px (pill).

### 2.4 Çizim Kuralları

- **Gölge YOK.** Sadece border veya zemin tonu değişimi.
- **Gradient YOK.** Yalnız progress ring'lerde tek renk sweep.
- **Illustration YOK.** Boş state'lerde küçük monokrom ikon + bir cümle.
- **Emoji sadece kullanıcı içeriğinde** (journal, not). UI'da emoji yok.

---

## 3. Information Architecture (TAM ekran envanteri — backend mevcut)

Uygulama **4 sekmeli alt tab bar + global üst çubuk + komut paleti** ile çalışır. Diğer ekranlar bunların altına `push` ile açılır.

### 3.1 Alt Tab Bar (her zaman görünür)

| Tab | Route | Provider Anchor | Amaç |
|-----|-------|-----------------|------|
| **Bugün** | `/today` | `today_models`, `streak_provider` | Günlük akış, quick entry, mood, AI journal, ritüel |
| **Alanlar** | `/home` | `home_dashboard_provider` | 5 domain'e giriş + bugünkü tek satır özetleri |
| **İçgörü** | `/analytics` | `correlation_engine_provider`, `cross_domain_insights_provider` | Cross-domain bulgular, weekly/monthly digest |
| **Ben** | `/settings` | `auth_service_provider`, `entitlement_provider` | Profil, premium, yedekleme, gizlilik, tema, dil |

### 3.2 Global üst çubuk (her ekranda)

- **Sol:** ekran başlığı (serif 20 px) + alt satırda küçük breadcrumb (`Sağlık · Antrenman`).
- **Sağ:** 🔍 komut paleti (Cmd-K / aşağıdan sheet) · ＋ quick-add · ⋯ AI companion erişimi.
- **Sync rozeti** üst çubukta sağ-üst köşe: `● senkronize` / `◐ senkronize ediliyor` / `○ çevrimdışı`.

### 3.3 Domain ekranlarının ortak iskeleti — **TABS + GÜNLÜK PLAN HİBRİT** (yeni şablon)

Bu, V2'nin imza yeniliğidir. **Sağlık · Finans · Eğitim · Yaşam · Araç** her birinin ana ekranı şu yapıyı izler:

```
┌─────────────────────────────────────────────┐
│  [breadcrumb]  Sağlık                       │   ← üst çubuk (serif 20)
│                                             │
│  Bugün iyi durumdasın.                      │   ← AI tek cümle (serif italic 17)
│  Readiness 78 · Streak 12 gün               │
│                                             │
│  ┌─Bugün─┬─Antrenman─┬─Beslenme─┬─Uyku─┐    │   ← Pill nav (yatay scroll)
│  │       │           │          │     │    │
│  │       │           │          │     │    │
│  │ ── BUGÜN sekmesi içeriği (varsayılan) ── │
│  │                                         │
│  │   06:30  Uyku bitti              7s 12d │
│  │   ─────────────────────────────────── │
│  │   07:15  Sabah supplement'ları    [✓] │
│  │   ─────────────────────────────────── │
│  │   08:00  Kahvaltı                +680  │
│  │   ─────────────────────────────────── │
│  │   12:30  Öğle yemeği             +540  │
│  │   ─────────────────────────────────── │
│  │   17:00  Antrenman (planlanmış)        │
│  │         Upper body · 45 dk             │
│  │   ─────────────────────────────────── │
│  │   22:00  İlaç (planlanmış)             │
│  │                                         │
│  │   ＋ Etkinlik / log ekle               │
│  │                                         │
└─────────────────────────────────────────────┘
```

**Bugün sekmesi (her domain için varsayılan açılır):**
- Vertical timeline. Saat solda mono. Olay başlığı serif. Detay sans.
- Geçmiş olaylar ink-primary, planlanmış olaylar ink-tertiary, biten + işaretli.
- Tıklanınca ilgili detay (workout detayı, transaction, pomodoro session, vb.) sheet'te açılır.
- En altta `＋ Etkinlik ekle` chip → ilgili quick-add tile'ı ön seçili olarak modal sheet açar.
- Boş gün için: küçük monokrom ikon + "Bugün için henüz veri yok. İlk girişini yap." + opsiyonel link.

**Diğer sekmeler:** o domain'e özgü detaylı görünüm (aşağıda her domain için ayrı tariflenmiş).

> **Kritik:** Tablar yatay scroll edilebilir. Aktif tab ink-primary zemin / bg-primary metin. Pasif tab transparent zemin / ink-secondary metin. Underline veya badge yok.

### 3.4 Tüm ekran envanteri

```
GÜNLÜK AKIŞ
├─ /today                                 — TodayScreen (kalp ekran)
├─ /journal                               — JournalScreen (serbest yazım + AI)
├─ /quick-add                             — QuickAddScreen (modal sheet)
├─ /ai-companion                          — AiCompanionScreen (multi-agent chat)
├─ /z-raporu                              — Z-Raporu (gün-sonu sesli debrief)
└─ /ai-journal                            — AiJournalEntryScreen

ALANLAR (Domains)
├─ /home                                  — HomeScreen (5 alan satırı)
├─ /health                                — HealthScreen [tabs+timeline]
│   ├─ /health/workout                    — FitnessDetailScreen
│   ├─ /health/nutrition                  — DietDetailScreen
│   ├─ /health/biology                    — BiologyDetailScreen (kan tahlili, ölçüm)
│   ├─ /health/medications                — MedicationDetailScreen
│   ├─ /health/score-detail               — HealthScoreDetailScreen
│   ├─ /today/health/sleep                — SleepFrontScreen
│   ├─ /today/health/stress               — StressFrontScreen
│   ├─ /today/health/hydration            — HydrationFrontScreen
│   ├─ /today/health/diet                 — DietFrontScreen
│   ├─ /today/health/meds                 — MedsFrontScreen
│   └─ /today/health/program/{workout|cardio|stretch}
├─ /finance                               — FinanceDashboardScreen (PremiumGate) [tabs+timeline]
│   ├─ /finance/portfolio                 — PortfolioScreen
│   ├─ /finance/budget                    — BudgetScreen
│   ├─ /finance/goals                     — GoalsScreen
│   ├─ /finance/news                      — NewsFeedScreen
│   └─ /today/finance/{income|expense|savings}
├─ /education                             — EducationScreen [tabs+timeline]
│   ├─ /education/courses                 — DomainModuleScreen(Courses)
│   ├─ /education/books
│   ├─ /education/habits
│   ├─ /education/goals
│   └─ /today/education/task/:id
├─ /life-dashboard                        — LifeScreen [tabs+timeline]
│   ├─ /life/journal                      — JournalScreen
│   ├─ /life/daily-summary
│   └─ /life/insights                     — InsightsPage
└─ /vehicle (yeni)                        — VehicleScreen [tabs+timeline]
    ├─ /vehicle/service
    ├─ /vehicle/insurance
    ├─ /vehicle/fuel
    └─ /vehicle/cost

İÇGÖRÜ & ARŞİV
├─ /analytics                             — AnalyticsScreen
├─ /weekly                                — WeeklyScreen
├─ /monthly                               — MonthlyScreen
├─ /archive                               — CalendarPage (table_calendar)
├─ /trackers                              — TrackersScreen
├─ /trackers/:id                          — TrackerDetailScreen
└─ /search                                — SearchScreen

AYARLAR
├─ /settings                              — SettingsScreen
├─ /settings/identity                     — OnboardingScreen (edit mode)
├─ /settings/health-logs                  — HealthLogsScreen
├─ /settings/backup                       — BackupRestoreScreen
├─ /settings/export                       — ExportScreen
├─ /settings/archive-center               — ArchiveCenterScreen
├─ /settings/privacy                      — PrivacyDataScreen
└─ /settings/diagnostics                  — DiagnosticsScreen

ONBOARDING (ilk açılış)
├─ /onboarding                            — OnboardingScreen (persona + medical disclaimer)
├─ /onboarding/health                     — HealthOnboardingFlow
├─ /onboarding/finance                    — FinanceOnboardingFlow
├─ /onboarding/education                  — EducationOnboardingFlow
└─ /onboarding/life                       — LifeOnboardingFlow
```

---

## 4. Ekran Tasarım Talimatları (sırayla teslim)

### 4.1 `/today` — Günün Akışı (KALP EKRAN)

Bir günlük defterinin o günkü sayfası gibi. Dashboard değil, **sayfa**.

**Yukarıdan aşağı:**

1. **Selamlama** — serif 28 px: "Günaydın, Kaan." Altında tarih + hava (opsiyonel) + Gregorian + haftaiçi. Sağda streak rozeti `● 12 gün`.
2. **Bugünün tek cümlesi** — AI tarafından üretilmiş günün odak noktası. Italic serif 17 px, quote stili.
   > Örnek: *"Dün az uyudun; bugün yoğun kardiyoyu atla, 20 dakika yürüyüş yeterli."*
3. **Ritual şeridi** — 3–5 tamamlanacak rutin, tek satır checkbox listesi. Tıklanınca üstü çizilir.
4. **Alan satırları** (5 tane, her biri TEK SATIR):
   ```
   SAĞLIK   ·  7.240 adım  ·  1.890 kcal  ·  uyku 7s 12d
   FİNANS   ·  +₺420 bugün · bütçe %68
   EĞİTİM   ·  1 pomodoro  ·  2 görev bekliyor
   YAŞAM    ·  hizalama 8/10
   ARAÇ     ·  92.400 km    · servis 3 hafta sonra
   ```
   Tıklanınca o alana gider. Alan ismi 11 px uppercase ink-tertiary; sayılar mono. Sağdaki `●` accent renk = bekleyen aksiyon var.
5. **Quick entry chips** — yatay: `+ kilo` `+ öğün` `+ işlem` `+ pomodoro` `+ ruh hali` `+ km`. `＋` global quick-add sheet.
6. **Mood slider** — 1–10 kaydırmalı, etiketsiz. Altında *"bugün nasıl hissediyorsun?"* prompt.
7. **Journal alanı** — full-width, placeholder *"Bugün aklından neler geçiyor?"*, 3 satır. Altında `Kaydet` text link.
8. **AI refleksiyon** — journal yazdıkça gri zemin kutusu (sol 2 px accent line, italic serif): *"Bunu okudum. Dünkü yazınla birlikte şu örüntüyü görüyorum…"* — opsiyonel expand.
9. **Z-Raporu CTA** — gün sonu (saat 22:00 sonrası): *"Bugünü 5 dakika anlat."* tek buton, terracotta.

**Etkileşim:** Modal yok. Her şey in-place expand. Scroll jank'siz.

### 4.2 `/home` — Alanlar (5 satır)

Her domain bir blok. Yatay çizgiyle ayrılmış. Kart değil.

```
──────────────────────────
SAĞLIK                          ●
Bugün iyi durumdasın
Readiness 78  ·  Streak 12 gün
[7 günlük mini sparkline]
──────────────────────────
FİNANS                          ●
Bu ay +%2.3
Net değer ₺248.120  ·  Bütçe %68
[7 günlük mini sparkline]
──────────────────────────
EĞİTİM
12 saat çalışma · 4 kurs aktif
[7 günlük mini sparkline]
──────────────────────────
YAŞAM
Hizalama 8.2/10 · 3 hedef aktif
[7 günlük mini sparkline]
──────────────────────────
ARAÇ
92.400 km · servis 3 hafta sonra
[son 30 gün km sparkline]
──────────────────────────
```

Tıklanınca o domain'in `[tabs+timeline]` ekranına gider. Sağdaki `●` accent = bekleyen aksiyon (servis tarihi yaklaşıyor, bütçe aşılmak üzere, ilaç vs.).

### 4.3 `/health` — Sağlık (TABS + GÜNLÜK PLAN şablonu)

**Üst:** Tek büyük readiness ring (160 px çap, fl_chart, tek halka, terracotta sweep). Ortasında sayı, altında "readiness" label. Yan yanda 3 mini metrik: Uyku · Hareket · Beslenme (durum + hedefe uzaklık ink-tertiary).

**AI cümle:** *"Bugün iyi durumdasın. HRV 58 ms, dünden +6."*

**Pill nav (yatay):** `Bugün` · `Antrenman` · `Beslenme` · `Uyku` · `Stres` · `İlaç` · `Ölçüm` · `Kan Tahlili`

#### `/health` — Bugün sekmesi (varsayılan)
Vertical timeline:
```
06:30  ── Uyku bitti              7s 12d · verim %88
07:15  ── Sabah supplement'ları   [✓ tamamlandı]
08:00  ── Kahvaltı                 680 kcal · 42g protein
12:30  ── Öğle yemeği              540 kcal
14:00  ── 30 dk yürüyüş            2.1 km · 1.840 adım
17:00  ── Antrenman                Upper body · 45 dk · planlanmış
22:00  ── Akşam ilaç                planlanmış
```
`＋ Etkinlik / log ekle` chip altta.

#### `/health/workout` (sekmeden veya direkt route)
- **Üst:** Bu hafta planı — 7 gün grid, her gün etiket (Upper / Rest / Cardio).
- Son 5 session liste: tarih · program · süre · RPE ortalama (mono).
- Sağ alt `＋ Yeni session` FAB (terracotta, tek buton).
- Detay: egzersiz listesi, set-reps-weight tablosu mono.

#### `/health/nutrition`
- 3 progress bar: Protein / Karbonhidrat / Yağ. İnce horizontal bar. Sayılar yanda mono.
- Su: 8 küçük kare, içilen miktarda dolu (accent), kalan boş (line).
- Öğün listesi: breakfast / lunch / dinner / snacks. Expand → besin listesi.
- Alt `＋ Öğün ekle` chip.

#### `/today/health/sleep` (Recovery)
- Dün gece: toplam süre (mono büyük 36 px), derin uyku, REM, verim %.
- 7 günlük sparkline.
- HRV ve istirahat kalp atışı altta ayrı iki blok.

#### `/today/health/stress`
- PSS-10 skoru büyük serif sayı + "orta" etiketi.
- Son 30 günlük heatmap (5 sütun × 6 satır). Her hücre stres tonu (warning ambra'dan başlar).
- `＋ PSS-10 anketini doldur` tek buton. Anket full-screen, tek soru/sayfa.

#### `/health/medications`
- Bugünkü çizelge: sabah / öğlen / akşam 3 grup, her grup içinde checkbox satırları.
- Listede: ad, doz, sıklık. Eklendi/çıkarıldı tarihi ink-tertiary.

#### `/health/biology` — Kan Tahlili & Ölçümler
- Üstte 4 metrik (kilo, yağ%, kas%, bel) — büyük sayı + 30 günlük sparkline.
- Aşağıda fl_chart line chart (kilo trendi).
- Kan tahlili: timeline, her test bir satır → expand → marker listesi (değer + referans aralığı, mini dot plot). Anomaliler terracotta nokta.

### 4.4 `/finance` — Finans (TABS + GÜNLÜK PLAN şablonu)

**Üst:** Net değer serif 36 px mono. Altta bugünkü değişim (`+₺420 · %0.17`) mono. Yan yanda yatay stacked bar — 4 sabit tone (hisse/kripto/nakit/diğer).

**AI cümle:** *"Bu ay 3 abonelik kullanılmıyor. ₺240'lık iptal fırsatı var."*

**Pill nav:** `Bugün` · `Portföy` · `Bütçe` · `Hedefler` · `Abonelikler` · `Haberler`

#### Bugün sekmesi
```
07:42  ── Maaş ödemesi              +₺18.500
09:15  ── Kahve                       -₺45     · gelmek
12:30  ── Öğle yemeği                -₺140     · yemek
14:20  ── Borsa: AAPL +5 hisse      -₺3.420
18:00  ── Spotify (planlanmış)        -₺59     · abonelik
```
`＋ İşlem ekle` chip altta. Pozitif sage, negatif restrained red.

#### `/finance/portfolio`
- Net değer + 1Y/6M/3M/1M/1W chart (fl_chart line).
- Varlık tablosu: Sembol · Adet · Ort. maliyet · Şu an · K/Z (%). Mono.

#### `/finance/budget`
- Her kategori tek satır: **Kategori · harcanan / limit · %bar**.
- Üstte ay özeti: Gelir / Gider / Kalan.
- Alt: Son 7 işlem.

#### `/finance/goals`
- Liste: Her hedef bir blok — başlık serif, ilerleme çubuğu, hedefe kalan ay mono.
- Örnek: *"Acil fon · 4/6 ay · hedef Aralık 2026"*.

#### `/finance/news`
- RSS tarzı: başlık + kaynak + zaman. Resim minimal. In-app reader.

#### `/today/finance/expense` (income/savings benzer)
- Üstte iki tab: `Hızlı` (tutar + kategori) · `Detaylı` (tutar + kategori + hesap + tarih + not + etiket).
- Sayısal keyboard büyük, mono. `Gelir / Gider` toggle.

### 4.5 `/education` — Eğitim (TABS + GÜNLÜK PLAN şablonu)

**Üst:** Bu hafta 12 saat çalışma serif 28 px. Hedefe uzaklık ink-tertiary.

**AI cümle:** *"Pomodoro verimliliğin sabah 09–11 arası %40 daha yüksek. Matematik o saate kayar mı?"*

**Pill nav:** `Bugün` · `Kurslar` · `Kitaplar` · `Pomodoro` · `Plan` · `Değerlendirme`

#### Bugün sekmesi (günlük plan)
```
09:00  ── Matematik · Lineer Cebir   ▶ Başlat   45 dk hedef
10:30  ── İngilizce · Listening      pending
14:00  ── Pomodoro · Algoritmalar    ▶ Başlat   25 dk
16:00  ── "Atomic Habits" 30 sf      pending
```

#### `/education/focus-session` — Pomodoro
- Tam ekran. Ortasında büyük sayaç serif 72 px (`25:00`).
- Altında çalışılan konu (girilebilir), tura göstergesi `● ● ○ ○`.
- Sadece 2 buton: `Duraklat` · `Bitir`. Ses yok, hafif titreşim.

#### `/education/courses`
- Her kurs: başlık + platform (opsiyonel) + % ilerleme bar + sonraki ders adı.

### 4.6 `/life-dashboard` — Yaşam (TABS + GÜNLÜK PLAN şablonu)

**Üst:** Bu ayın hizalama skoru `8.2/10` — bir halka değil, **dikey çizgi üstünde nokta**.

**AI cümle:** *"Hedeflerinin %70'i önümüzdeki 3 ayda. Rota netleşmiş gözüküyor."*

**Pill nav:** `Bugün` · `Hedefler` · `Hizalama` · `Karakter` · `Vizyon`

#### Bugün sekmesi
- *"Bugün değerlerinle ne kadar hizalıydın?"* 1–10 slider (etiketsiz).
- Kısa not alanı.
- Altında bugünkü habit tracker (3–5 alışkanlık checkbox).

#### `/life/insights`
- 3 AI bulgusu paragraf + küçük grafik. Korelasyon matrisi GÖSTERME — doğal-dil cümle. Örn: *"Son 30 günde 7+ saat uyuduğun günlerde odak süresi ortalama %34 daha uzun."*

### 4.7 `/vehicle` — Araç (YENİ — TABS + GÜNLÜK PLAN şablonu)

**Üst:** Aktif araç adı serif 28 px (örn. *"Honda Civic 2018"*). Alt satırda mono: `92.400 km · son dolum 4 gün önce · servis 3 hafta sonra`.

**AI cümle:** *"Yakıt tüketimin son 3 ay %12 arttı. Lastik basıncını kontrol etmeyi düşün."*

**Pill nav:** `Bugün` · `Servis` · `Sigorta` · `Yakıt` · `Maliyet` · `Araçlar`

#### Bugün sekmesi
```
─ Bugün araçla ilişkili olay yok ─
Geçen 7 gün:
  17 Nis  ── Yakıt dolumu          ₺2.140 · 38 L · 56 lt/100km
  14 Nis  ── Servis hatırlatması    25 gün kaldı
  10 Nis  ── Sigorta yenileme        2 ay sonra
```
`＋ Yakıt / Servis / Gider ekle` chip.

#### `/vehicle/service`
- Liste: Tarih · Servis tipi · KM · Tutar · Notlar. Mono.
- Üstte "Sıradaki servis" tek satır highlight (warning ambra dot).

#### `/vehicle/cost`
- Aylık dağılım: Yakıt · Servis · Sigorta · Vergi · Diğer. Yatay stacked bar.
- 12 ay trend: fl_chart line.

#### `/vehicle/fuel`
- Her dolum bir satır: tarih · L · ₺ · ₺/L · KM · tüketim (lt/100km).
- Üstte ortalama tüketim mono büyük.

> **Çoklu araç:** Üst-sağda araç switcher (segment control). Aktif araç ink-primary, diğerleri ink-tertiary.

### 4.8 `/ai-companion` — AI Asistan

- Claude.ai mesajlaşma penceresi gibi. Mesaj balonu YOK — **solda 18 px ince accent çizgi** ile AI mesajları, sağa hizalı kullanıcı mesajları. Avatar yok.
- Önerilen promptlar başlangıçta chip:
  - *"Bu haftanın özeti"* · *"Kilo trendimi yorumla"* · *"Bütçemde ne tasarruf edebilirim?"* · *"Bugün antrenman yapabilir miyim?"*
- Multi-agent context: kullanıcının sorusu Coach / Dietitian / Psych / Finance / Mentor agent'larından ilgili olanı etkinleştirir. Aktif agent rolü mesajın üstünde 11 px uppercase: `KOÇ · DİYETİSYEN`.

### 4.9 `/z-raporu` — Gün Sonu Sesli Debrief

- Tam ekran, full-bleed, sıcak gri zemin.
- Üstte tek cümle serif 24 px: *"Bugünü 5 dakika anlat."*
- Ortada büyük mikrofon ikonu (1.5 px stroke, 96 px) — basılı tutulduğunda kayıt başlar, gerçek zamanlı transcription altında belirir (mono 14 px).
- Sağ üstte küçük klavye ikonu (yazılı moda geçiş).
- Altta küçük chip: `5 dk` `3 dk` `1 dk` (kullanıcı kendine süre seçer).
- Kayıt bittiğinde: `Analiz et` butonu (terracotta) → 3-5 saniye animasyon → `Sonuç Kartı`:
  - "Bugünün özeti" tek cümle.
  - Çıkarılan veriler kategori bazlı satırlar (Uyku · Beslenme · Harcama · Çalışma · Egzersiz · Mood).
  - `Düzenle` (her satır inline editable) · `Onayla` (tüm trackers'a kaydet).
- Onay sonrası AI Companion geri bildirimi (sol 2 px accent line, italic serif): *"Bugün 6 saat uyuman odaklanma zorlugunu açıklıyor. Yarın 30 dk erken yatmayı denemek ister misin?"*

### 4.10 `/quick-add` — Modal Sheet

- Aşağıdan açılır, %60 yükseklik, top radius 16 px.
- İlk sayfa: 8 alan tile grid (4×2): Kilo · Öğün · İşlem · Pomodoro · Mood · Su · Adım · Not. + Vehicle için: KM · Yakıt · Servis (kullanıcı eklemiş ise gösteril).
- Seçince inline form (full sheet'te).
- Sesli giriş: mikrofon ikonu üstte. Parse offline (Gemma) veya Gemini.

### 4.11 `/journal` — Serbest Yazım

- Boş sayfa hissiyatı. En üstte tarih (serif). Sonra full-width text alanı, monospace placeholder.
- Sağ-altta küçük link: *"Sesli yaz"* (mikrofon).
- Kayıt sonrası AI refleksiyon kutusu altında.

### 4.12 `/analytics` — İçgörü

- **Korelasyon matrisi DEĞİL** — 3 AI-üretilmiş doğal-dil bulgusu. Her biri bir paragraf + küçük grafik (sparkline veya 2-bar diff).
- Örnek: *"Son 30 günde 7+ saat uyuduğun günlerde odak süresi ortalama %34 daha uzun."*
- Altında alan filtreleri (chip): Sağlık · Finans · Eğitim · Yaşam · Araç (toggle).
- *"Daha fazla bulgu"* link → Causal chain detail (lagged correlation chart).

### 4.13 `/weekly` & `/monthly` — Digest

- Dergi sayfası gibi. Üstte dönem aralığı.
- Bölümler: *"Bu hafta öne çıkanlar"* · *"Sayılar"* (5 KPI tablosu) · *"Claude'un notu"* (AI uzun paragraf) · *"Gelecek hafta için öneri"*.
- Paylaşılabilir PNG export (premium gate).

### 4.14 `/archive` — Takvim Arşivi

- Ay görünümü (table_calendar). Her gün için renkli nokta(lar) — hangi alanda veri girişi olduysa o domain'in renk noktası.
- Güne tıklayınca aşağıdan summary sheet açılır (saatlik timeline, tıpkı /today gibi ama geçmiş gün için).

### 4.15 `/trackers` — Özel Tracker'lar

- Kullanıcının tanımladığı metrikler (kafein, meditasyon, su, ekran süresi).
- Her biri: ad + bugünkü değer + 7g sparkline + son giriş zamanı (timeago).
- `＋ Yeni tracker` sheet — tür: number / scale / checklist / duration / money / boolean / text.

### 4.16 `/settings/*`

- iOS Settings stili ama daha hava boşluklu. Section header 11 px uppercase.
- Toggle'lar sağa hizalı, ink-primary + accent on.
- `/settings/identity` → onboarding edit mode.
- `/settings/backup`: son yedek zamanı + 2 buton (Yedekle / Geri Yükle).
- `/settings/privacy`: SQLCipher + Hive AES-256 durumu, her toggle için açıklama.
- `/settings/export`: CSV / JSON / PDF + tarih aralığı.
- `/settings/diagnostics`: log seviye, son hatalar, uygulama versiyonu.
- **Premium gate:** premium feature'lar grileşir + kilit ikonu + "Premium ile aç" link.

### 4.17 Onboarding (her sayfa = tek soru, tek ekran)

- Max 90 karakter başlık.
- Alt kenarda `İleri` + `Şimdilik geç` linki.
- Sayfalar arası hafif sağa-sola kayma + opacity.
- Persona seçimi → Medical disclaimer → Domain-specific (Health / Finance / Education / Life) → Done.
- İzin sayfaları kibar dil: *"HealthKit'e istediğin kadarını açabilirsin, sonra istediğin zaman değiştirirsin."*

---

## 5. Bileşen Kütüphanesi (Atomlar — Flutter widget eşlemeli)

| Atom | Görsel | Flutter widget | Yer |
|------|--------|----------------|-----|
| Section Header | 11 px uppercase label | `Text(style: SectionLabelStyle)` | her ekran |
| Metric Row | name solda, sayı sağda mono | `MetricRow(label, value)` | health, finance |
| Progress Line | ince horizontal bar + % sağda | `ProgressLine(value, max)` | budget, nutrition |
| Timeline Item | saat solda mono, başlık serif, not sans | `TimelineItem(time, title, detail)` | tüm Bugün sekmeleri |
| Checkbox Row | square 16 px, kenar çizgili | `RitualCheckbox(label, done)` | today, habits |
| Pill Nav | yatay scroll, aktif ink-primary zemin | `PillNav(items, active)` | tüm domain ekranları |
| Chip | 16 px subtle border | `LifeChip(label, onTap)` | quick entry |
| Sheet | aşağıdan açılır, handle bar, top radius 16 px | `LifeSheet(child)` | quick-add, detail |
| AI Card | gri zemin, sol 2 px accent line, italic serif | `AICard(text)` | today, journal, z-raporu sonuç |
| Sparkline | 30 px yükseklik, tek renk ink-secondary | `Sparkline(values)` | home, today, trackers |
| Empty State | monokrom ikon + tek cümle + opsiyonel CTA link | `EmptyState(icon, message, cta)` | her ekran |
| Toast | alt-merkez, ink-primary zemin, 3 sn auto-dismiss | `LifeToast.show(...)` | global |
| Sync Badge | dot + label `● senkronize` | `SyncBadge(state)` | üst çubuk |
| Domain Dot | renkli nokta (sage/ambra/slate/plum/ocean) | `DomainDot(domain)` | archive, home |

---

## 6. State Spec — Her ekran için 4 durum

Her ekran için aşağıdaki 4 state'i çiz:

1. **Loaded** (normal — gerçekçi seed data ile).
2. **Empty** — *"Henüz veri yok. İlk girişini yap."*
3. **Loading** — skeleton DEĞİL, 300 ms sonra tek satır *"Yükleniyor..."* ink-tertiary.
4. **Error** — *"Bağlanılamadı. Verilerin güvende, offline çalışmaya devam."*

**Ek state'ler:**
- **Sync** üst çubukta: `●` / `◐` / `○` — her ekranda görünür.
- **Premium gate** — premium feature grileşir, kilit ikonu, *"Premium ile aç"* link.
- **Onboarding incomplete banner** — eksik domain için home/today üstünde tek satır banner.

---

## 7. Erişilebilirlik

- WCAG AA — ink-primary / bg-primary kontrast oranı min 12:1.
- Tap target min 44×44 pt.
- Dynamic type — serif başlık 28→40 px büyür.
- Tüm ikonlar `Semantics(label: ...)` (Flutter).
- Reduced motion — translate animasyonları off, sadece opacity.

---

## 8. Lokalizasyon (10 dil hazır)

`tr, en, de, fr, es, pt, ru, ar, ja, ko`. Tasarımda:
- Almanca/Rusça stringleri sığdır (2 satır wrap OK).
- Arapça için tam RTL mirror — sayıların yönü değişmez (mono tabular-nums).
- Tarih/sayı locale-aware (`intl`).

---

## 9. Provider / Entity Eşleme Tablosu (UI → Backend)

| Ekran | Provider(lar) | Entity'ler |
|-------|---------------|-----------|
| `/today` | `today_models`, `streak_provider`, `cross_domain_insights_provider` | `DailyAlignmentLog`, `NutritionLog`, `WorkoutSession`, `FinanceTransaction` |
| `/home` | `home_dashboard_provider` | tüm domain özetleri |
| `/health` | `health_engine_provider`, `readiness_provider`, `energy_sleep_score_provider` | `HealthDailyLog`, `RecoveryLog` |
| `/health/workout` | `workout_sessions_provider` | `WorkoutSession`, `WorkoutProgram`, `WorkoutExercise` |
| `/health/nutrition` | `nutrition_logs_provider` | `NutritionLog`, `DietTarget`, `HydrationTarget` |
| `/today/health/sleep` | `recovery_provider`, `health_connect_provider` | `RecoveryLog`, `SleepTarget` |
| `/today/health/stress` | `stress_provider` | PSS-10 skoru, stres log |
| `/health/medications` | `supplements_provider` | `Supplement` |
| `/health/biology` | `body_measurements_provider`, `bloodwork_provider` | `BodyMeasurement`, `BloodworkResult` |
| `/finance` | `finance_management_provider` | `FinanceProfile`, `PortfolioSnapshot` |
| `/finance/budget` | `budget_dao_provider` | `BudgetEntry`, `FinanceTransaction` |
| `/finance/portfolio` | `portfolio_dao_provider` | `Asset`, `PortfolioTransaction` |
| `/finance/goals` | `asset_goals_provider` | `AssetGoal` |
| `/education` | `education_management_provider` | `EducationProfile`, `Course`, `EducationTask` |
| `/education/focus-session` | `pomodoro_provider` | `StudyDailyLog` |
| `/education/courses` | `courses_provider` | `Course`, `Lesson` |
| `/life-dashboard` | `life_management_provider` | `LifeProfile`, `LongTermGoal` |
| `/life/insights` | `cross_domain_insights_provider`, `correlation_engine_provider` | — |
| `/vehicle` | `vehicle_management_provider` | `Vehicle`, `VehicleService`, `FuelLog`, `VehicleExpense` |
| `/vehicle/fuel` | `fuel_logs_provider` | `FuelLog` |
| `/vehicle/service` | `vehicle_service_provider` | `VehicleService` |
| `/ai-companion` | `gemini_service_provider`, `offline_parse_service_provider`, `ai_orchestrator_provider` | `AgentResponse`, `ConversationMessage` |
| `/z-raporu` | `z_raporu_provider`, `gemini_service_provider`, `speech_to_text_provider` | `DailyDebrief`, distributed entries |
| `/journal` | `journal_provider`, `gemini_service_provider` | `JournalEntry` |
| `/analytics` | `correlation_engine_provider`, `cross_domain_insights_provider`, `causal_inference_provider` | — |
| `/weekly` `/monthly` | `weekly_digest_provider`, `monthly_digest_provider` | — |
| `/archive` | `archive_provider`, `daily_summary_provider` | — |
| `/trackers` | `tracker_definitions_provider`, `tracker_entries_provider` | `TrackerDefinition`, `TrackerEntry` |
| `/settings/identity` | `identity_provider` | `UserProfile` |
| `/settings/backup` | `backup_restore_provider` | encrypted DB blob |
| `/settings/privacy` | `privacy_settings_provider`, `secure_storage_provider` | — |
| `/settings/premium` | `entitlement_provider`, `premium_service_provider` | — |

---

## 10. Anti-Pattern Listesi (YAPMA)

- ❌ Renkli kartların yan yana dizildiği "dashboard" görüntüsü.
- ❌ 3'ten fazla accent renk, gradient, neon, glassmorphism.
- ❌ iOS/Android stock ikonları ile dolu tab bar.
- ❌ "Motivational" emoji ve illustration (🎉, 💪, 🔥). UI'da emoji yok.
- ❌ Büyük gölgeler, elevation, blur arka plan.
- ❌ Bounce animasyonu, confetti, lottie.
- ❌ "Streak kaybettin!" agresif bildirim dili. Her metin sakin, saygılı, Claude tonunda.
- ❌ Ayarlar 4 seviye derinlikte. Max 2 seviye.
- ❌ "Quick action" floating button her ekranda; sadece Today + liste ekranlarında.
- ❌ Karanlık mod = "renkleri ters çevir". Karanlık mod kendi paleti ile tasarlanmalı.
- ❌ Metric Row'da renk kodu (kırmızı kötü / yeşil iyi) — sayı ve hiyerarşi konuşsun, renk değil.
- ❌ Yatay sallanan bar chart "carousel". Liste = vertical, grafik = sabit.

---

## 11. Ton ve Dil

Her metin parçası Claude'un kendi tonunda: **kibar, kesin, gereksiz sıfatsız, sayılara saygılı, kullanıcıyı küçümsemeyen**.

| ❌ Yapma | ✅ Yap |
|---------|--------|
| "Muhteşem! Bugün harikasın! 🎉" | "Bu hafta 4 antrenman. Geçen haftadan 1 fazla." |
| "Yedekleme başarısız oldu!!!" | "Şu an senkronize edilemiyor. Verilerin cihazda güvende; internet gelince devam ederim." |
| "Premium'a geç!" | "Bu özellik Premium'da. İstersen detaylarına bakalım." |
| "Streak kaybettin 😢" | "Streak bugün için durdu. İstediğin zaman yeniden başlar." |
| "Çok pahalı bir gün geçirdin!" | "Bugün 720 ₺. Aylık bütçenin %12'si." |

---

## 12. Teslim Sırası (claude.ai artifact'ları)

Lütfen aşağıdaki sırayla teslim et. Her artifact'tan sonra **dur, onay bekle**.

### Teslim 1 — Design System Sayfası (1 artifact)
- Renk paleti (light + dark, hex değerleri ile).
- Tipografi (5 hiyerarşi örneği).
- Spacing grid (8 px).
- Atom örnekleri (Pill Nav, Metric Row, Timeline Item, AI Card, Empty State, Sync Badge).
- Domain rengleri (5 nokta).

### Teslim 2 — Ana Akış (1 artifact, tab switcher ile)
- `/today` (full state — Loaded)
- `/home` (5 alan satırı)
- 5 domain ana ekranı (`/health`, `/finance`, `/education`, `/life-dashboard`, `/vehicle`) — her biri **TABS + GÜNLÜK PLAN** şablonunda, "Bugün" sekmesi açık.

### Teslim 3 — Sağlık Detayları (1 artifact)
- `/health/workout`, `/health/nutrition`, `/today/health/sleep`, `/today/health/stress`, `/health/medications`, `/health/biology` — pill-nav ile gezinilebilir.

### Teslim 4 — Finans Detayları (1 artifact)
- `/finance/portfolio`, `/finance/budget`, `/finance/goals`, `/today/finance/expense`.

### Teslim 5 — Eğitim & Yaşam & Araç Detayları (1 artifact)
- `/education/focus-session` (Pomodoro full-screen), `/education/courses`.
- `/life/insights`.
- `/vehicle/service`, `/vehicle/fuel`, `/vehicle/cost`.

### Teslim 6 — AI Katmanı (1 artifact)
- `/ai-companion` (multi-agent chat, agent context).
- `/z-raporu` (full flow: mikrofon → kayıt → analiz → sonuç → onay).
- `/journal` (boş sayfa + AI refleksiyon expand).

### Teslim 7 — İçgörü & Arşiv (1 artifact)
- `/analytics`, `/weekly`, `/monthly`, `/archive`, `/trackers`.

### Teslim 8 — Yardımcı & Ayarlar (1 artifact)
- `/quick-add` modal sheet (8-tile grid + sesli giriş).
- `/search` (Cmd-K sheet).
- `/settings/*` (4 alt sayfa: profile, premium, backup, privacy).

### Teslim 9 — Onboarding (1 artifact)
- 5 sayfa: welcome → persona → medical disclaimer → health onboarding (3 adım) → done.

### Her artifact altında zorunlu olarak:
- **Provider bağlama notu** — "Bu ekran şu provider'lara bağlanacak: ..."
- **State spec** — Loaded / Empty / Loading / Error mini önizleme.
- **Flutter widget mapping** — "Pill Nav → `PillNav`, Timeline Item → `TimelineItem`, ..."

---

## 13. Backend Kaynak Notları (Senin için)

Bu uygulama Flutter + Riverpod + Drift + Hive + Supabase üzerine kurulu. Backend %95+ hazır:

- **Storage:** Hive offline-first source of truth (AES-256 encrypted), Drift+SQLCipher local DB, Supabase optional sync (LWW).
- **State:** Flutter Riverpod, DI `lib/app/di/`.
- **Routing:** GoRouter ShellRoute. Persistent bottom bar `AppShell`.
- **AI:** Google Gemini (journal, metric extraction, image analysis), korelasyon motoru (Pearson + lagged), Z-Raporu pipeline, multi-agent orchestrator (Coach/Dietitian/Psych/Finance/Mentor).
- **Health:** HealthKit + Health Connect entegre, scientific services (HRV/VO2max/BMR/Monte Carlo/ACWR/PSQI/SWLS/PERMA/OKR/FSRS).
- **Code generation:** Freezed, JsonSerializable, Hive, Drift — değişiklik sonrası `dart run build_runner build`.
- **Modüller (lib/features):** ai_companion, analytics, archive_center, auth, backup_restore, calendar, categories, common, details, diagnostics, domains, education, export, finance, health, health_logs, home, insights, journal, life, lifecenter, log_edit, memory, monthly, onboarding, paywall, privacy, quick_add, routines, search, settings, system, templates, today, trackers, vehicle, weekly, z_raporu.
- **Lint:** `flutter analyze` 0 hata. UI çevirisi sırasında bunu kırma.

---

## 14. Son Söz

Bu prompt **tek seferde** verilmiştir. Tasarım kararlarını yorumlayıp özelleştirme yetkin var (font seçimi, mikro-interaksiyon detayı), ancak **§1 felsefesi** ihlali kabul edilemez. Her artifact'tan sonra dur, kullanıcı onayı bekle, bir sonrakine geç.

**Hadi başla. Önce Teslim 1 — Design System Sayfası'nı çıkar.**
