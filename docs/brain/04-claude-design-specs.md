# LifeOS v2 — Claude Design İçin Yeni-UI Spesifikasyonları

> **Amaç:** Bu 3 yeni özelliğin **arayüzünü** Claude Design tasarlasın; **mantığı +
> beyin entegrasyonunu** Claude Code (ben) bağlayacağım. Her spec; tasarım
> sistemini, ekran akışını, durumları ve **beyin-entegrasyon sözleşmesini** verir.
>
> **Tasarım sistemi (ZORUNLU — hardcoded renk/stil YOK):**
> - `lib/shared/design/tokens.dart` → `LifeTokens` (renk/spacing/radius), `LifeType` (tipografi rolleri)
> - `lib/shared/design/atoms.dart` → `LifePageScaffold`, `LifeTopBar`, `LifeButton`(+`.accent`/`.ghost`), `AiCard`, `MetricRow`, `ChipAtom`, `EmptyState`
> - Referans olarak hizalanacak ekranlar: `brain_insights_screen.dart`, `brain_setup_screen.dart`, `z_report_screen.dart` (aynı iskelet: scaffold + topbar + `.when`/setState).
>
> **Ortak ilke:** Her yeni tracker'ın verisi **beyne measurement/concept hücresi**
> olarak akmalı (Wave 1 `RoutineBrainSync` deseni) → alanlar-arası içgörü motoru
> ("X yaptığın günler Y") onu korele edebilsin. Beyin entegrasyonunu ben yapacağım;
> tasarımın yalnız UI + bir `onSubmit(payload)` geri-çağrısı sunması yeterli.

---

## 1) Günlük Mood + Enerji Check-in  ⭐ P0 (en yüksek öncelik)

**Neden:** Rakiplerin tümünde var (Bearable/Finch/Stoic/Gyroscope). Beynin
korelasyon motorunun ihtiyaç duyduğu **#1 subjektif girdi** — onsuz beyin yarı-kör
(yalnız objektif rutin verisi korele eder). "Mood ↔ uyku ↔ antrenman" gibi
içgörüler bu girdiyle doğar.

**Nerede:** Today/Home ekranında üstte tek-dokunuşluk bir **mood şeridi** (günde
bir kez) + isteğe bağlı detay sayfası. Route önerisi: gömülü widget (ayrı route
gerekmez) + `/mood` opsiyonel geçmiş sayfası.

**UI akışı:**
- **Hızlı giriş (Today kartı):** 5 seviyeli ruh hali (çok kötü→çok iyi, emoji veya
  nokta-ölçek) + 5 seviyeli enerji. Tek satır, tek dokunuş. Seçince ince bir
  onay (haptize/checkmark). Bugün girildiyse kart "bugünkü mood: X" özetine döner.
- **(Ops.) etkileyen faktör çipleri:** uyku, stres, iş, ilişki, beslenme — `ChipAtom`
  çoklu-seçim. Atlanabilir.
- **(Ops.) `/mood` geçmiş:** son 30 gün mini-çizgi (Recharts yok; basit sparkline)
  + boş durumda `EmptyState`.
- **Durumlar:** bugün-girilmedi / bugün-girildi / yükleniyor.

**Beyin sözleşmesi (ben bağlayacağım):**
- Tasarım `onSubmit(MoodEntry{moodScore:1..5, energyScore:1..5, factors:List<String>, date})`
  çağırsın. Ben bunu iki measurement hücresine yazacağım: `kind:'mood'` (kTracked'te
  zaten var) + `kind:'energy'` (insight kartı için kanonik etiket "Enerji" eklendi),
  `provenance: userStated`, `value: score`, gün-başına idempotent.
- Persist + provider'ı ben yazacağım (`MoodRepository` + `moodTodayProvider`).
  Tasarımın yalnız değerleri + `onSubmit` sunması yeterli.

---

## 2) Affedici Streak (Freeze + Skip)  ⭐ P0 (retention)

**Neden:** Duolingo verisi: streak-freeze churn'u %21 düşürür, 7-günlük streak →
3.6× retention. Mevcut rutinlerde streak var ama **"her-şey-ya-da-hiç"** kırılganlığı
("What-the-Hell Effect") riskli. Way-of-Life "Skip" + freeze affedici yapar.

**Nerede:** Rutin detay (`routine_detail_screen.dart`) + rutin listesi kartları +
Today rutin satırları. Streak rozeti + "dondur"/"atla" aksiyonları.

**UI akışı:**
- **Streak rozeti:** mevcut streak sayısı + tür (esnek/katı) — `routine_detail`'de
  zaten heatmap/streak var, ona **freeze/skip durumunu** ekle.
- **Skip:** bir günü "atlandı" işaretle (kayıp değil) — kaydırma aksiyonu veya
  uzun-bas menüsü. Atlanan gün heatmap'te nötr renk (`LifeTokens.line` tonu),
  streak'i KIRMAZ.
- **Freeze (dondurucu):** kullanıcının N adet "streak dondurucusu" olsun; kaçırılan
  gün otomatik bir dondurucu harcar (streak korunur). Kalan dondurucu sayısı rozet.
- **Boş/limit durumları:** dondurucu bitti → nazik uyarı; streak kırıldı → suçlayıcı
  DEĞİL, "yeniden başla" tonu (Finch shame-free ilkesi).

**Beyin/mantık sözleşmesi (ben bağlayacağım):**
- Streak hesabı + freeze/skip durumu zaten `RoutineLogs`/streak alanlarında kısmen
  var (streakType 'flexible'). Ben `StreakEngine`'i (freeze sayacı + skip state +
  affedici hesap) yazacağım/genişleteceğim; tasarım rozet + aksiyonları + 3 durumu
  (aktif / donduruldu / kırıldı-yeniden-başla) sunsun. Skip/freeze de beyne
  "atlandı/donduruldu" concept hücresi olarak akabilir (ops.).

---

## 3) Regl / Kadın Fizyolojisi Onboarding Modülü  ⭐ Vizyon manşeti

**Neden:** Vizyonun bayrak örneği (regl döngüsü → enerji → iş → ilişki). Şu an
**hiçbir yerde toplanmıyor** → o çapraz-alan içgörü kurulamaz. Gizlilik kozu:
on-device → Flo/Clue'dan kaçan kullanıcı kitlesi (Roe sonrası bulut-güvensizliği).

**Nerede:** Genişletilmiş beyin/onboarding akışında **koşullu adım** — yalnız
cinsiyet/kimlik uygunsa + açık opt-in. Mevcut `brain_setup_screen` veya yeni bir
`/brain/cycle-setup` adımı.

**UI akışı:**
- **Kapı sorusu:** "Regl/döngü takip etmek ister misin?" (Evet / Hayır / Atla).
  Yalnız Evet'te devam. Net gizlilik cümlesi: "Cihazında kalır, çıkmaz."
- **Toplananlar:** ortalama döngü uzunluğu (gün), son adet başlangıç tarihi (→ faz
  çıkarımı), düzenlilik, doğum kontrolü/HRT (serbest metin ops.), gebelik/emzirme/
  perimenopoz durumu.
- **Günlük (ops.):** semptom/akış hızlı girişi (sonraki sürüm; şimdilik onboarding
  yeterli).
- **Durumlar:** opt-in yok (modül gizli) / kuruldu / düzenle.

**Beyin sözleşmesi (ben bağlayacağım):**
- Tasarım `onSubmit(CycleProfile{cycleLength, lastPeriodStart, regularity, status,...})`
  çağırsın. Ben bunu `entity` + `concept` hücrelerine (`kind:'menstrual_cycle'`,
  `'cycle_phase'` — tarihten faz çıkarımı deterministik) yazacağım, `userStated`,
  cihazda şifreli. Faz çıkarımı + çapraz-alan korelasyonu (faz ↔ mood/enerji/uyku)
  motorunu ben yazacağım. Tasarım yalnız koşullu adımı + alanları + opt-in'i sunsun.

---

## Tasarım çıktısı nasıl gelmeli (Claude Design'a not)
- Her ekran **ayrı bir Stateless/ConsumerWidget** olarak, **yalnız `LifeTokens`/
  `LifeType`/atoms** kullanarak (hardcoded `Color(0x..)`/`TextStyle` YOK).
- Veri/persist YOK — her ekran props ile değer alıp `onSubmit(payload)` çağırsın
  (ben repository + provider + beyin köprüsünü bağlayacağım).
- Türkçe metin, mevcut ekranların ton/iskeletiyle tutarlı (`brain_insights_screen`
  referans).
- Boş/yükleniyor/hata durumları `EmptyState` + `CircularProgressIndicator` ile.

*Hazır olduğunda tasarımları bana ver; mantığı + beyin entegrasyonunu bağlayıp
test edeyim (Wave 1/2 deseniyle: measurement/concept hücresi → dinamik içgörü).*
