# LifeOS — Claude Design Prompt (Tam Kapsamlı UI Yeniden Tasarım Brief'i)

> Bu dokümanı olduğu gibi Claude'a ("Claude Design" / "Claude.ai" artifact modu) yapıştırarak çalıştır. Çıktı olarak çalışan, interaktif, tıklanabilir HTML + Tailwind prototipleri bekleniyor. Tasarım felsefesi: **sakin, minimalist, okunabilir, Claude'un kendi imza estetiği**.

---

## 0. Brief'in Özü — Tek Cümlede

> LifeOS, sağlık / finans / eğitim / yaşam hedeflerini offline-first bir Flutter uygulamasında birleştiren bir kişisel yaşam işletim sistemi. Mevcut arayüz çok karmaşık, iç içe geçmiş ve tutarsız. Senden, **backend'in tüm özelliklerini kapsayan ama "daha az şey göstererek daha çok şey anlatan"** bir arayüz tasarlamanı istiyorum. Estetik referans: Claude.ai'nin kendi artifact'larındaki sakin, kâğıt hissiyatlı, bol-boşluklu, net-tipografik dil.

---

## 1. Tasarım Felsefesi (Bunu ihlal eden her karar yanlıştır)

1. **Sakinlik > Yoğunluk.** Ekran başına bilgi yoğunluğunu düşür. Boşluk (whitespace) bir lüks değil, zorunluluktur.
2. **Kâğıt hissiyatı.** Soğuk mavi "tech" paleti yok. Sıcak off-white arka plan, hafif kontrastlı doku.
3. **Tipografi öncelikli.** Renk ve ikon değil, tipografik hiyerarşi bilgi taşısın.
4. **Kart salvosu yok.** Ekran, "shadow'lu kartların yan yana dizildiği" bir galeri değil; bir **belge / defter** gibi akar.
5. **Maks. 3 vurgu rengi.** Geri kalan her şey grayscale + warm tint.
6. **İkonografi minimal.** Tek-çizgili, 1.5px stroke, Lucide benzeri. Dolu ikon yok.
7. **Animasyon = nefes.** Bouncing, spring, parallax yok. Yalnızca 200ms ease-out opacity + 4–8px translate.
8. **Veri gösterirken saygı.** Kullanıcının 3 yıllık kilo grafiği bir "feature" değil, bir hatıradır — öyle sun.

---

## 2. Görsel Sistem

### Renk Paleti (Claude-esque warm minimal)

```
--bg-primary:    #FAF9F6   (kâğıt beyazı)
--bg-elevated:   #F3F1EC   (hafif yükseltilmiş alan)
--bg-inset:      #ECE9E2   (input, kod bloğu)
--ink-primary:   #1F1E1B   (ana metin)
--ink-secondary: #5C5A53   (yardımcı metin)
--ink-tertiary:  #8A887F   (placeholder, metadata)
--line:          #E2DFD7   (ayırıcı, border)

--accent:        #C86B3C   (terracotta — yalnız CTA, aktif durum, progress)
--accent-soft:   #EADFCF   (accent'in soft zemini)
--success:       #6B8E5A   (sage yeşili — sadece "tamamlandı")
--warning:       #B88A3E   (ambra — sadece "dikkat")
--danger:        #A84A3A   (restrained red — sadece "sil / geri alınamaz")

Dark mode:
--bg-primary:    #17160F
--bg-elevated:   #1F1D14
--ink-primary:   #EDEAD9
--accent:        #D88255
```

### Tipografi

- **Başlıklar (H1–H3):** `Fraunces` veya `Source Serif 4` — serif, optik boyutlu.
- **Gövde:** `Inter` veya `Söhne` — 15/16px gövde, 1.55 satır aralığı.
- **Sayısal veriler:** `iA Writer Duo` / `JetBrains Mono` — tabular-nums. Kilo, tutar, süre HEP mono.
- **Hiyerarşi:**
  - H1: 28px serif, tracking -0.02em
  - H2: 20px serif
  - Section label: 11px sans, uppercase, letter-spacing 0.08em, ink-tertiary
  - Body: 15px sans, ink-primary
  - Caption: 13px sans, ink-secondary

### Spacing & Layout

- 8px grid. Kart iç padding min 20px, section aralığı min 32px.
- İçerik max-width: mobilde full-bleed ama 24px yan padding; geniş ekranda 680px merkez kolon.
- Border yerine **üstten 1px line** veya hiç çizgi — shadow kullanma.
- Radius: 12px (kart), 8px (input, chip), 999px (pill).

### Çizim Kuralları

- **Gölge yok.** Sadece border veya zemin tonu değişimi.
- **Gradient yok.** Yalnız progress ring'lerde tek-renk sweep.
- **Illustration yok.** Boş state'lerde küçük monokrom ikon + bir cümle.
- **Emoji sadece kullanıcı içeriğinde** (journal, not). UI'da emoji yok.

---

## 3. Information Architecture — Tüm Ekranlar

Uygulama **4 sekmeli bir tab bar + 1 global + komut paleti** ile çalışmalı. Bütün diğer ekranlar bunların altına `push` ile açılır.

### 3.1 Alt Tab Bar (her zaman görünür, 4 ikon)

| Tab | Route | Amaç |
|-----|-------|------|
| **Bugün** | `/today` | Günlük akış, quick entry, mood, AI journal, streak |
| **Alanlar** | `/home` | 4 domain'e giriş (Sağlık, Finans, Eğitim, Yaşam) |
| **İçgörü** | `/analytics` | Cross-domain korelasyonlar, haftalık/aylık özet, arşiv |
| **Ben** | `/settings` | Profil, premium, yedekleme, gizlilik, tema, dil |

### 3.2 Global üst çubuk (her ekranda)

Sol: ekran başlığı (serif). Sağ: **🔍 komut paleti** (Cmd-K / aşağıdan sheet), **＋ quick-add**, **⋯ AI companion**.

### 3.3 Ekran envanteri (backend'den türetilmiş TAM liste)

Her ekran tasarlanmalı. Mevcut backend route'ları:

**Günlük akış**
- `/today` — günün akışı, ritual, mood, quick entries, journal özeti
- `/journal` — günlük yazım, AI destekli refleksiyon
- `/quick-add` — modal sheet, alan seçimi → değer girişi (ses destekli)
- `/ai-companion` — Gemini / Gemma sohbet ekranı

**Alanlar (Domains)**
- `/home` — 4 alan kartı + streak + bugünkü özet satırı
- `/health` — sağlık anasayfası (ring + timeline)
  - `/health/workouts` — antrenman programları, session detay
  - `/health/nutrition` — makro/mikro, öğün, hidrasyon
  - `/health/bloodwork` — kan test sonuçları timeline
  - `/health/body-measurements` — kilo, yağ %, ölçümler grafik
  - `/health/stress` — PSS-10, stres günlüğü, nefes
  - `/health/recovery` — uyku, HRV, readiness detay
  - `/health/medication` — ilaç / supplement takvimi
  - `/health/routines` — sağlık rutinleri
- `/finance` — finans anasayfası (net değer satırı)
  - `/finance/dashboard` — portföy özeti
  - `/finance/budget` — bütçe & giderler
  - `/finance/portfolio` — varlık, alış/satış, getiri
  - `/finance/goals` — mali hedefler (emeklilik, ev, acil fon)
  - `/finance/subscriptions` — abonelikler
  - `/finance/news` — piyasa haber akışı
  - `/finance/entry` — işlem girişi (hızlı ve detaylı)
- `/education` — eğitim anasayfası
  - `/education/courses` — kurs listesi + ilerleme
  - `/education/course/:id` — kurs detay + dersler
  - `/education/focus-session` — Pomodoro timer
  - `/education/weekly-planning` — haftalık plan
  - `/education/weekly-review` — haftalık değerlendirme
  - `/education/analytics` — çalışma süresi, başarı
- `/life` — yaşam anasayfası
  - `/life/goals` — uzun vadeli hedefler
  - `/life/alignment` — günlük değer hizalama skoru

**İçgörü & Yapı**
- `/analytics` — korelasyon matrisi, trend
- `/weekly` — haftalık özet (digest)
- `/monthly` — aylık özet
- `/archive` — takvim arşivi (table_calendar)
- `/trackers` — özel tracker listesi
- `/trackers/:id` — tracker detayı
- `/routines/templates` — rutin şablonları
- `/search` — global arama

**Ayarlar**
- `/settings` — kök
- `/settings/profile` — kişisel bilgi
- `/settings/premium` — abonelik
- `/settings/health-connect` — HealthKit / Health Connect izinleri
- `/settings/backup-restore` — yedekleme & geri yükleme
- `/settings/privacy` — şifreleme, gizlilik
- `/settings/appearance` — tema, font, dil
- `/settings/notifications` — bildirim tercihleri
- `/settings/export` — CSV/JSON dışa aktarım
- `/settings/diagnostics` — log, tanı

**Onboarding (ilk açılış)**
- `/onboarding/welcome`
- `/onboarding/health` (opt-in + HealthKit izni)
- `/onboarding/finance` (para birimi, gelir, risk)
- `/onboarding/education` (öğrenme hedefleri)
- `/onboarding/life` (değerler, alanlar)
- `/onboarding/done`

---

## 4. Ekran-Ekran Tasarım Talimatları

### 4.1 `/today` — Günün Akışı (EN KRİTİK EKRAN)

Bu ekran uygulamanın kalbidir. Bir "dashboard" gibi DEĞİL, **bir günlük defterinin o günkü sayfası** gibi görünmeli.

**Yapı (yukarıdan aşağı):**

1. **Selamlama** (serif 28px): "Günaydın, Kaan." altında tarih, hava durumu (opsiyonel), Gregorian+Haftaiçi. Sağda minimal streak rozeti (`● 12 gün`).
2. **Bugünün tek cümlesi** — AI tarafından üretilmiş, günün odak noktası. Örnek: *"Dün az uyudun; bugün yoğun kardiyoyu atla, 20 dakika yürüyüş yeterli."* — italik serif, 17px, quote stili.
3. **Ritual şeridi** — 3–5 tamamlanacak rutin, tek satır checkbox listesi (başlık + süre). Tıklanınca üstü çizilir, silinmez.
4. **Alan satırları** (4 tane, her biri TEK SATIR):
   - `SAĞLIK  ·  7.240 adım  ·  1.890 kcal  ·  uyku 7s 12d`
   - `FİNANS  ·  +₺420 bugün  ·  bütçe %68`
   - `EĞİTİM  ·  1 pomodoro  ·  2 görev bekliyor`
   - `YAŞAM   ·  hizalama 8/10`
   Tıklanınca o alan ekranına gider. Alan ismi 11px uppercase ink-tertiary; sayılar mono.
5. **Quick entry satırı** — yatay chip'ler: `+ kilo`  `+ öğün`  `+ işlem`  `+ pomodoro`  `+ ruh hali`. `＋` dokunuşu global quick-add sheet açar.
6. **Mood slider** — 1–10, kaydırmalı, tek satır, etiketsiz. Altında küçük "bugün nasıl hissediyorsun?" prompt'u.
7. **Journal giriş alanı** — full-width, placeholder *"Bugün aklından neler geçiyor?"*, 3 satır yüksekliğinde. Altında sadece `Kaydet` metin linki.
8. **AI refleksiyon** — journal yazdıkça altında Claude-esque bir gri zemin kutusu: "Bunu okudum. Dünkü yazınla birlikte şu örüntüyü görüyorum…" — opsiyonel, expand edilir.

**Etkileşim:** Hiçbir şey modal değil. Her şey in-place expand. Scroll bile jank'siz.

### 4.2 `/home` — Alanlar

Dört bölüm, her biri **bir sayfa başlığı + 2 sayı + 1 sparkline** şeklinde. Kart değil — yatay çizgiyle ayrılmış dört blok.

```
──────────────────────────
SAĞLIK                          ●
Bugün iyi durumdasın
Readiness 78  ·  Streak 12 gün
[7 günlük mini çizgi grafiği]
──────────────────────────
FİNANS                          ●
Bu ay +%2.3
Net değer ₺248.120  ·  Bütçe %68
[7 günlük mini çizgi grafiği]
──────────────────────────
```

Tıklanınca alan detayına gider. Sağdaki `●` noktası o alan için bekleyen aksiyon varsa accent renkte.

### 4.3 `/health` — Sağlık

- Üstte **tek büyük readiness ring** (fl_chart, tek halka, 160px çap). Ortasında sayı, altında "readiness" label.
- Altında 3 metrik satırı: Uyku / Hareket / Beslenme. Her birinde durum (ink-primary) + hedefe uzaklık (ink-tertiary).
- Altta **zaman çizelgesi** — bugünün olayları (antrenman, öğün, uyku, supplement) vertical timeline olarak. Saat solda mono, event başlığı serif, not sans.
- En altta pill navigation: `Antrenman` `Beslenme` `Kan Tahlili` `Ölçümler` `Stres` `Uyku` `İlaç`.

### 4.4 `/health/workouts` — Antrenman

- Bu hafta planı: 7 gün grid, her gün için küçük etiket (Upper / Rest / Cardio).
- Son 5 session liste halinde: tarih · program · süre · RPE ortalama.
- Sağ alt `＋ Yeni session` FAB (terracotta, tek buton).
- Detay ekranında: egzersiz listesi, set-reps-weight tablosu mono font.

### 4.5 `/health/nutrition` — Beslenme

- Üstte 3 progress bar: Protein / Karbonhidrat / Yağ. Çizgi grafikleri değil, ince horizontal bar. Sayılar yanda mono.
- Su: 8 küçük kare, içilen miktarda dolu (accent), kalan boş (line).
- Öğün listesi: breakfast / lunch / dinner / snacks. Her öğün expand edilince besin listesi.
- Alt `＋ Öğün ekle` chip.

### 4.6 `/health/bloodwork` — Kan Tahlili

- Timeline stili: her test bir satır, tarih + panel adı. Tıklayınca expand → marker listesi, her marker için değer + referans aralığı (mini dot plot).
- Anomaliler terracotta nokta ile işaretli.

### 4.7 `/health/body-measurements` — Ölçümler

- Üstte 4 metrik (kilo, yağ%, kas%, bel) — her biri büyük sayı + 30 günlük sparkline.
- Aşağıda tam-çizelge: fl_chart line chart, tek alan.
- `＋ Ölçüm` sheet: kilo/yağ/kas/bel inputları mono.

### 4.8 `/health/stress` — Stres

- PSS-10 skoru büyük serif sayı + "orta" etiketi.
- Son 30 günlük heatmap (5 sütun × 6 satır), her hücre stres seviyesi tonu.
- `＋ PSS-10 anketini doldur` tek buton. Anket full-screen, soru başı tek sayfa.

### 4.9 `/health/recovery` — Uyku & Toparlanma

- Dün gece: toplam süre (mono büyük), derin uyku, REM, verim %. 4 tek satırlık metrik.
- 7 günlük sparkline.
- HRV, istirahat kalp atışı altında ayrı iki blok.

### 4.10 `/health/medication` — İlaç & Supplement

- Bugünkü çizelge: sabah / öğlen / akşam 3 grup, her grup içinde checkbox satırları.
- Listede: ad, doz, sıklık. Arşiv eklendi/çıkarıldı tarihi.

### 4.11 `/finance` — Finans

- **Net değer** serif 36px, altında bugünkü değişim (+₺420 · %0.17) mono.
- **Allocation chart** — donut değil, **yatay stacked bar** (hisse/kripto/nakit/diğer). Renkler: ink-secondary'den terracotta'ya gradasyon YOK — 4 sabit tone.
- Altta 3 kısa satır: **Bütçe** (bu ay %68), **Hedef** (acil fon 4/6 ay), **Gelecek ay**.
- Pill navigation: `Dashboard` `Bütçe` `Portföy` `Hedefler` `Abonelikler` `Haberler`.

### 4.12 `/finance/dashboard` — Portföy Özeti

- Net değer + 1Y/6M/3M/1M/1W chart (fl_chart line).
- Varlık listesi tablosu: Ad · Tutar · %değişim. Mono. Renk yok, + pozitif yeşil sage, – negatif restrained red.

### 4.13 `/finance/budget` — Bütçe

- Her kategori tek satır: **Kategori · harcanan / limit · %bar**.
- Üstte bu ayın özeti: Toplam gelir / Toplam gider / Kalan.
- Alttaki "Son işlemler" 7 satır.

### 4.14 `/finance/portfolio` — Portföy

- Tablo: Sembol · Adet · Ort. maliyet · Şu an · K/Z (%). Mono.
- Satıra tıklayınca detay sheet — işlem geçmişi, eklenme/satış kayıtları.

### 4.15 `/finance/goals` — Mali Hedefler

- Liste: Her hedef bir blok — başlık serif, ilerleme çubuğu, hedefe kalan ay mono.
- Örnek: "Acil fon · 4/6 ay · hedef Aralık 2026".

### 4.16 `/finance/subscriptions` — Abonelikler

- Liste: Logo-sız, sadece isim · aylık tutar · sonraki çekim. Toplam altta kalın mono.
- `Bu abonelik gerçekten gerekli mi?` soft rename bir link her satırın altında — kullanıcıya yansıtıcı sorular (Claude imzası).

### 4.17 `/finance/news` — Haber Akışı

- RSS tarzı: başlık + kaynak + zaman. Resim minimal. Tıklama in-app reader.

### 4.18 `/finance/entry` — İşlem Girişi

- Üstte iki tab: `Hızlı` (tutar + kategori) · `Detaylı` (tutar + kategori + hesap + tarih + not + etiket).
- Sayısal keyboard büyük, mono. `Gelir / Gider` toggle.

### 4.19 `/education` — Eğitim

- Bu hafta: aktif kurslar (max 3) liste halinde — ad + % ilerleme.
- Bugünkü görevler (max 5) — checkbox, süre.
- **Pomodoro** tek buton orta büyüklükte: `▶ Odak başlat`.
- Pill navigation: `Kurslar` `Pomodoro` `Haftalık Plan` `Değerlendirme` `Analiz`.

### 4.20 `/education/courses` — Kurs Listesi

- Her kurs: başlık + platform (opsiyonel) + % ilerleme bar + sonraki ders adı.

### 4.21 `/education/course/:id` — Kurs Detay

- Dersler liste, tamamlananın yanı sage ●; aktif dersin yanı terracotta ○.
- Notlar (markdown).

### 4.22 `/education/focus-session` — Pomodoro

- Tam ekran, ortasında büyük sayaç serif 72px (25:00).
- Altında çalışılan konu (girilebilir), tura göstergesi (● ● ○ ○) — 4 pomodoro sonrası uzun mola.
- Sadece 2 buton: `Duraklat` · `Bitir`. Ses yok, hafif titreşim.

### 4.23 `/education/weekly-planning` & `weekly-review`

- 7 gün kolon grid, her gün görev listesi.
- Review: geçen hafta neyi tamamladın / atladın + kısa AI yorumu.

### 4.24 `/life` — Yaşam

- Üstte bu ayın **hizalama skoru** (0–10), bir halka değil **tek dikey çizgi üstünde nokta**.
- Altında aktif uzun vadeli hedefler — her biri bir satır. Başlık serif, hedef tarih mono ink-tertiary.
- `Değerlerim` pasif link → değerler düzenlenebilir.

### 4.25 `/life/goals` — Uzun Vadeli Hedefler

- Liste / timeline karması. Her hedef: başlık, açıklama, hedef tarihe kalan süre, ilerleme logları (son 5 tanesi timeline).

### 4.26 `/life/alignment` — Hizalama

- 10 noktalı günlük slider: "Bugün değerlerinle ne kadar hizalıydın?" — tek soru, tek input, kısa not alanı.

### 4.27 `/analytics` — İçgörü

- **Korelasyon matrisi** değil — **3 AI-üretilmiş doğal-dil bulgusu**. Her biri bir paragraf + küçük grafik.
- Örn: *"Son 30 günde 7+ saat uyuduğun günlerde odak süresi ortalama %34 daha uzun."*
- Altında seçilebilir alan filtreleri (chip).

### 4.28 `/weekly` & `/monthly` — Digest

- Bir dergi sayfası gibi. Üstte dönem. Başlıklar: *Bu hafta öne çıkanlar*, *Sayılar*, *Claude'un notu*, *Gelecek hafta için öneri*.
- Paylaşılabilir PNG export (premium).

### 4.29 `/archive` — Takvim Arşivi

- Ay görünümü. Her gün için nokta(lar): hangi alanda veri girişi olduysa o rengin noktası.
- Güne tıklayınca o günün summary sheet'i aşağıdan açılır.

### 4.30 `/trackers` — Özel Tracker'lar

- Kullanıcının tanımladığı metrikler (kafein alımı, meditasyon dakikası, su içimi vb.)
- Her biri: ad + bugünkü değer + 7g sparkline.
- `＋ Yeni tracker` sheet (tür: number / scale / checklist / duration / money / boolean / text).

### 4.31 `/routines/templates` — Rutin Şablonları

- Liste: sabah rutini, antrenman öncesi, yatmadan önce.
- Her şablon: başlık + adım sayısı + tahmini süre.
- Düzenle / uygula.

### 4.32 `/ai-companion` — AI Asistan

- Claude.ai mesajlaşma penceresi gibi. Mesaj balonu yok — **solda 18px ince çizgi** ile AI mesajları, sağa hizalı kullanıcı mesajları. Avatar yok.
- Önerilen promptlar başlangıçta chip olarak: *"Bu haftanın özeti"*, *"Kilo trendimi yorumla"*, *"Bütçemde ne tasarruf edebilirim?"*

### 4.33 `/quick-add` — Modal Sheet

- Aşağıdan açılır, %60 yükseklik.
- İlk sayfa: 8 alan tile (Kilo, Öğün, İşlem, Pomodoro, Mood, Su, Adım, Not). Seçince ilgili inline form.
- Ses girişi: mikrofon ikonu üstte. Parse offline (Gemma) veya Gemini.

### 4.34 `/search` — Arama

- Cmd-K sheet. Tek input. Altında canlı sonuçlar kategorize: Ekran, Giriş, Not, Varlık, Kişi…
- Boşken "son açılanlar" + "hızlı aksiyonlar".

### 4.35 `/settings/*` — Ayarlar

- iOS Settings stili ama daha hava boşluklu. Section header 11px uppercase.
- Toggle'lar sağa hizalı, ink-primary + accent when on.
- `/settings/premium`: tek sayfa, özellikler 5 madde, 3 fiyat kartı (aylık / yıllık / ömür boyu), terracotta CTA.
- `/settings/backup-restore`: son yedek zamanı, 2 buton.
- `/settings/health-connect`: izin durumu her kaynak için (Adım, Uyku, Nabız, Kalori, Egzersiz) — yeşil/gri.
- `/settings/export`: CSV / JSON / PDF seçimi + tarih aralığı.

### 4.36 `/onboarding/*` — Karşılama

- Her sayfa **tek soru, tek ekran**, max 90 karakter başlık. Alt kenarda `İleri` + `Şimdilik geç` linki.
- Animasyon: sayfalar arası hafif sağa-sola kayma, opacity.
- İzin sayfaları kibar dil: *"HealthKit'e istediğin kadarını açabilirsin, sonra istediğin zaman değiştirirsin."*

---

## 5. Bileşen Kütüphanesi (Atomlar)

Her ekran şu atomlardan oluşmalı:

- **Section Header** (11px uppercase label)
- **Metric Row** (isim solda, sayı sağda mono)
- **Progress Line** (ince horizontal bar + % sağda)
- **Timeline Item** (saat mono solda, başlık + not)
- **Checkbox Row** (square 16px, kenar çizgili, check simgesi ink)
- **Pill Nav** (yatay scroll, aktif olan ink-primary zemin ink-bg metin)
- **Chip** (16px, subtle border, tıklanabilir)
- **Sheet** (aşağıdan açılır, handle bar, radius 16px top)
- **AI Card** (gri zemin, sol 2px accent line, 15px italic serif)
- **Sparkline** (30px yükseklik, tek renk ink-secondary, son nokta dolu)
- **Empty State** (12px monokrom ikon + tek cümle + opsiyonel CTA link)
- **Toast** (alt-merkez, ink-primary zemin, 3s auto-dismiss)

---

## 6. Durumlar — Her Ekran Için 4 State

Her ekran tasarımında şu 4 state'i GÖSTER:

1. **Loaded** (normal)
2. **Empty** ("Henüz veri yok. İlk girişini yap.")
3. **Loading** (skeleton yerine 300ms sonra tek satır "Yükleniyor..." ink-tertiary)
4. **Error** ("Bağlanılamadı. Verilerin güvende, offline çalışmaya devam.")

Ayrıca:
- **Sync rozeti** üst çubukta: `● senkronize` / `◐ senkronize ediliyor` / `○ çevrimdışı`.
- **Premium gate**: premium feature'lar grileşir + kilit ikonu + "Premium ile aç" link.

---

## 7. Erişilebilirlik

- Her metin en az WCAG AA (ink-primary / bg-primary = 12:1).
- Tap target min 44×44pt.
- Dynamic type desteği — serif başlık kullanıcı fontunu büyütünce 28→40'a uzar.
- Tüm ikonlar aria-label'lı (Flutter Semantics).
- Reduced motion: tüm translate animasyonları devre dışı, sadece opacity.

---

## 8. Lokalizasyon

10 dil destekli (tr, en, de, fr, es, pt, ru, ar, ja, ko). Tasarımda:
- Uzun Almanca / Rusça string'leri sığdır (2 satır wrap OK).
- Arapça için tam RTL mirror — sayıların bile yönü değişmez (mono tabular-nums).
- Tarih / sayı formatı locale-aware (`intl`).

---

## 9. Teslim Edilecekler (Claude Design Çıktı Formatı)

Lütfen şu sırayla üret:

1. **Design system özet sayfası** — renk, tipografi, spacing, radius, atom örnekleri tek HTML artifact.
2. **Ana akış** — `/today`, `/home`, `/health`, `/finance`, `/education`, `/life` tek bir artifact'ta tab switcher ile.
3. **Alt sayfalar** — her domain için en az 3 alt ekran (ör. health için workouts + nutrition + recovery). Her biri ayrı artifact veya sayfa içi navigation.
4. **Yardımcı ekranlar** — quick-add sheet, AI companion, weekly digest, onboarding (ilk 3 adım).
5. **Etkileşim notları** — her artifact'ın altında 3–5 cümle: "Bu ekran şu Flutter widget'larına çevrilecek: …", "Şu provider'lara bağlanacak: …" (aşağıdaki listeyi kullan).

### Provider / Entity eşleme tablosu (Claude bunu kullanarak UI'ı backend'e bağlasın)

| Ekran | İlgili Provider(lar) | Ana Entity'ler |
|-------|----------------------|----------------|
| /today | today_models, streak_provider, cross_domain_insights_provider | DailyAlignmentLog, NutritionLog, WorkoutSession, FinanceTransaction |
| /health | health_engine_provider, readiness_provider, energy_sleep_score_provider | HealthDailyLog, RecoveryLog |
| /health/workouts | workout_sessions_provider | WorkoutSession, WorkoutProgram, WorkoutExercise |
| /health/nutrition | nutrition_logs_provider | NutritionLog, DietTarget, HydrationTarget |
| /health/recovery | recovery_provider, health_connect_provider | RecoveryLog, SleepTarget |
| /health/medication | supplements_provider | Supplement |
| /health/stress | stress_provider | PSS10 skoru, stres log |
| /finance | finance_management_provider | FinanceProfile, PortfolioSnapshot |
| /finance/budget | budget_dao_provider | BudgetEntry, FinanceTransaction |
| /finance/portfolio | portfolio_dao_provider | Asset, PortfolioTransaction |
| /finance/goals | asset_goals_provider | AssetGoal |
| /education | education_management_provider | EducationProfile, Course, EducationTask |
| /education/focus-session | pomodoro_provider | StudyDailyLog |
| /life | life_management_provider | LifeProfile, LongTermGoal |
| /life/goals | goal_dao_provider | LongTermGoal, GoalProgressLog |
| /analytics | correlation_engine_provider, cross_domain_insights_provider | — |
| /ai-companion | gemini_service_provider, offline_parse_service_provider | — |
| /trackers | tracker_definitions_provider | TrackerDefinition, TrackerEntry |
| /routines/templates | routine_templates_provider | RoutineTemplate, RoutineSchedule, RoutineTrackerLink |
| /settings | auth_service_provider, entitlement_provider, premium_service_provider | UserProfile, AppSetting |

---

## 10. Bana YAPMA Dediklerim (Anti-Pattern Listesi)

- ❌ Renkli kartların yanyana dizildiği "dashboard" görüntüsü.
- ❌ 3'ten fazla accent renk, gradient, neon.
- ❌ iOS/Android stock ikonları ile dolu tab bar.
- ❌ "Motivational" emoji ve illustration (🎉, 💪, 🔥).
- ❌ Büyük gölgeler, elevation, glassmorphism.
- ❌ Bounce animasyonu, confetti.
- ❌ "Streak kaybettin!" agresif bildirim dili. Her metin sakin, saygılı, Claude tonunda.
- ❌ Ayarlar 4 seviye derinlikte. Max 2 seviye.
- ❌ "Quick action" floating button her ekranda; sadece liste ekranlarında.
- ❌ Karanlık mod = "tüm renkleri ters çevir". Karanlık mod kendi paleti ile tasarlanmalı.

---

## 11. Son Söz — Ton ve Dil

Her metin parçası Claude'un kendi tonunda olmalı: **kibar, kesin, gereksiz sıfatsız, sayılara saygılı, kullanıcıyı küçümsemeyen**.

Örnekler:
- ❌ "Muhteşem! Bugün harikasın! 🎉"
- ✅ "Bu hafta 4 antrenman. Geçen haftadan 1 fazla."
- ❌ "Yedekleme başarısız oldu!!!"
- ✅ "Şu an senkronize edilemiyor. Verilerin cihazda güvende; internet gelince devam ederim."
- ❌ "Premium'a geç!"
- ✅ "Bu özellik Premium'da. İstersen detaylarına bakalım."

---

**Hadi başla. Önce §9'daki 1. maddeyi (design system artifact'ı) teslim et, onayımı aldıktan sonra 2. ve 3. maddelere geç.**
