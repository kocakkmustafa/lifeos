# Claude Design — Kopyala-Yapıştır Ekran Prompt'ları

> Bu ekranların **mantığı + beyin entegrasyonu HAZIR** (provider'lar aşağıda).
> Claude Design yalnız **arayüzü** üretsin; ekran props ile değer alıp verilen
> provider metodunu çağırsın. Persistence YOK — verilen controller beyne yazıyor.
>
> **Tasarım sistemi (her ekranda ZORUNLU):** `lib/shared/design/tokens.dart`
> (`LifeTokens`, `LifeType`) + `lib/shared/design/atoms.dart` (`LifePageScaffold`,
> `LifeTopBar`, `LifeButton`/`.accent`/`.ghost`, `AiCard`, `MetricRow`, `ChipAtom`,
> `EmptyState`). Hardcoded `Color(0x..)`/`TextStyle` YOK. Referans iskelet:
> `lib/features/brain/presentation/brain_insights_screen.dart`. Türkçe metin.

---

## PROMPT 1 — Günlük Mood + Enerji Check-in (P0)

```
LifeOS Flutter uygulamasına "Günlük Mood + Enerji Check-in" özelliği için bir UI
tasarla. Tasarım sistemi: yalnız LifeTokens/LifeType + shared/design/atoms.dart
(hardcoded renk/stil yok). Türkçe. brain_insights_screen.dart iskeletine uy.

İki parça üret:
1) Today/Home ekranında gömülü kompakt bir "MoodCheckInCard" widget'ı:
   - Tek dokunuşla 5 seviyeli RUH HALİ (çok kötü→çok iyi) + 5 seviyeli ENERJİ.
   - (Opsiyonel) etkileyen faktör çipleri (ChipAtom, çoklu-seçim): uyku, stres,
     iş, ilişki, beslenme, egzersiz. Atlanabilir.
   - Bugün girilmişse kart "bugünkü mood: X / enerji: Y" özetine döner (düzenlenebilir).
2) Opsiyonel "/mood" geçmiş sayfası: son ~30 gün için basit bir sparkline + boş
   durumda EmptyState.

VERİ SÖZLEŞMESİ (persistence HAZIR — sadece bunu çağır):
- Kaydet: ref.read(moodBrainControllerProvider).submit(
    MoodEntry(mood: 1..5, energy: 1..5, factors: <String>[...], date: DateTime.now()))
  sonra ref.invalidate(moodTodayProvider).
- Bugünkü durumu oku: ref.watch(moodTodayProvider) → AsyncValue<MoodEntry?>
  (null = bugün girilmedi). MoodEntry alanları: mood, energy, factors, date.
- Importlar: 'package:lifeos/features/brain/mood_brain_controller.dart'.
Durumlar: bugün-girilmedi / bugün-girildi(özet) / yükleniyor.
```

---

## PROMPT 2 — Regl / Döngü Onboarding (koşullu, opt-in)

```
LifeOS Flutter uygulamasına "Regl/Döngü Takibi" için koşullu, opt-in bir
onboarding adımı + küçük bir durum kartı tasarla. Tasarım sistemi: LifeTokens/
LifeType + atoms (hardcoded yok). Türkçe. Gizlilik tonu yüksek.

UI:
1) Kapı sorusu kartı: "Regl/döngü takip etmek ister misin? (Evet / Hayır / Atla)"
   + net gizlilik cümlesi: "Tamamen cihazında kalır, dışarı çıkmaz." Yalnız Evet'te
   form açılır.
2) Form: ortalama döngü uzunluğu (gün, 21-40 slider/stepper), son adet başlangıç
   tarihi (date picker), düzenlilik (düzenli/düzensiz chip), durum (opsiyonel
   serbest metin: gebelik/emzirme/doğum kontrolü/perimenopoz).
3) Kurulduktan sonra küçük "DöngüDurumKartı": bugünkü fazı gösterir (Adet/Folliküler/
   Ovülasyon/Luteal) + "Düzenle".

VERİ SÖZLEŞMESİ (mantık + faz çıkarımı HAZIR):
- Kaydet: ref.read(cycleBrainControllerProvider).submit(
    CycleProfile(cycleLength: int, lastPeriodStart: DateTime, regularity: String,
                 status: String?))
  sonra ref.invalidate(cycleProfileProvider).
- Profili oku: ref.watch(cycleProfileProvider) → AsyncValue<CycleProfile?>
  (null = opt-in yok → kart/adım gizli).
- Bugünkü faz: CycleBrainController.phaseOn(profile, DateTime.now()) → CyclePhase
  (.tr getter'ı Türkçe etiket verir: 'Adet'/'Folliküler'/'Ovülasyon'/'Luteal').
- Import: 'package:lifeos/features/brain/cycle_brain_controller.dart'.
Durumlar: opt-in-yok(gizli) / kuruldu(faz kartı) / düzenle.
```

---

## PROMPT 3 — Affedici Streak görünürlüğü (freeze + skip)

```
LifeOS'ta rutin streak'lerini "affedici" gösterecek UI iyileştirmesi tasarla.
ÖNEMLİ: streak + freeze/grace MANTIĞI ZATEN VAR (computeStreak → StreakResult{
current, longest, freezeActive}; flexible "Nazik streak" 2-gün grace kuralı).
Sen yalnız GÖRÜNÜRLÜĞÜ güçlendir. Tasarım sistemi: LifeTokens/atoms. Türkçe.
routine_detail_screen.dart + routine kartları + today rutin satırları için.

UI:
- StreakResult.freezeActive true iken belirgin bir "🔥 dondurucu aktif — serin
  korunuyor" rozeti/şeridi (suçlayıcı değil, Finch shame-free tonu).
- Heatmap'te: tamamlanan gün = accent; ATLANAN gün = nötr (LifeTokens.line tonu,
  streak'i kırmaz); kaçırılan = boş.
- Streak kırıldığında: "yeniden başla" pozitif tonu (ceza dili yok).
- (Opsiyonel) bir günü "atla" aksiyonu (kaydırma/uzun-bas): backend'i bağlamak için
  bir onSkip(routineId, date) callback'i bırak — mantığını ben (Claude Code)
  bağlayacağım (RoutineLog skip-marker).

VERİ: ref.watch ile mevcut streak stats (currentStreak/longestStreak/freezeActive)
zaten geliyor; yeni provider gerekmez. Yalnız bu değerleri yukarıdaki gibi çiz.
```

---

## PROMPT 4 — (Karar/Tasarım) 5 boş placeholder ekranı

```
Şu 5 route şu an boş "DashboardPlaceholder"a düşüyor (Education dashboard'dan
erişilebilir, yarım görünüyor): /education/courses, /education/books,
/education/habits, /education/goals, /life/daily-summary.

İki seçenek — karar ver + uygula:
(a) Her biri için gerçek içerikli basit bir dashboard ekranı tasarla (LifeTokens/
    atoms; ilgili repo'dan veri okuyup liste/boş-durum), VEYA
(b) İçerik istenmiyorsa: bu nav girişlerini Education/Life dashboard'dan kaldır
    (erişilemez olsun, "yarım" görünmesin).
```

---

*Tasarımlar gelince bana ver: her ekranı design-system uyumu için kontrol edip
provider'lara bağlayıp test edeceğim (skip-callback gibi kalan ufak backend'leri de
o sırada bağlarım).*
