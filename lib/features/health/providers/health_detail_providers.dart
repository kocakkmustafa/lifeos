import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/core/services/app_refresh.dart';

import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

/// v2 L-043 — `/health/fitness`, `/health/diet`, `/health/biology`
/// ekranlarının KANONİK veri kaynağı.
///
/// ÖNCE: üç ekran da `health_repository.dart` (v1) üzerinden
/// `_key('fitness'|'nutrition'|'vitals'|'bodyComp', date)` anahtarlarını
/// okuyordu. `healthV2CacheBox.put` çağrılarının tamamı tarandı: bu dört
/// anahtara YAZAN kod yok. Yani üç ekran da yapısal olarak boştu.
///
/// En keskin hâli **split-brain**'di: kullanıcı vücut ölçümünü GERÇEKTEN
/// kaydediyor (`health_screen` → `saveBiometric('weight'|'body_fat')` +
/// `saveBodyMeasurement` → `bodyMeasure_list`), `/health/body-measurements`
/// ekranında görüyordu — ama `fitness_detail_screen` `bodyComp` anahtarını
/// okuduğu için "Henüz vücut verisi yok" KALICI olarak yazıyordu.
/// Aynı veri iki yerde: biri yazar, öteki okur, hiç buluşmazlar.
///
/// Çözüm: yeni depo AÇMAK değil — okuyucuyu YAZANIN yanına taşımak
/// (`HealthRepositoryV2` = tek yazar, L4 disiplini).

/// Ağırlık ve yağ oranı ayrı ayrı biyometrik olarak yazılıyor; vücut
/// kompozisyonu bunların + çevre ölçümlerinin BİRLEŞİMİ.
class BodyCompositionSnapshot {
  const BodyCompositionSnapshot({
    this.weightKg,
    this.bodyFatPct,
    this.measurement,
  });

  final double? weightKg;
  final double? bodyFatPct;
  final BodyMeasurementRecord? measurement;

  /// Hiçbiri yoksa ekran dürüst boş durum gösterir — sıfır BASMAZ.
  bool get hasData =>
      weightKg != null || bodyFatPct != null || measurement != null;
}

/// Belirli bir biyometrik anahtarın EN SON kaydı (yoksa `null`).
final _latestBiometricProvider =
    FutureProvider.family<BiometricReading?, String>((ref, metricKey) async {
      final repo = ref.watch(healthRepoV2Provider);
      // Geniş pencere: "en son ölçüm" zaman filtresine takılıp kaybolmamalı.
      final readings = await repo.getBiometrics(
        metricKey,
        DateTime(2020),
        DateTime.now(),
      );
      if (readings.isEmpty) return null;
      readings.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return readings.last;
    });

final bodyCompositionSnapshotProvider = FutureProvider<BodyCompositionSnapshot>((
  ref,
) async {
  final repo = ref.watch(healthRepoV2Provider);
  final weight = await ref.watch(_latestBiometricProvider('weight').future);
  final fat = await ref.watch(_latestBiometricProvider('body_fat').future);

  // Adversarial tur (2026-07-27) iki delik buldu — ikisi de aynı kökten:
  //
  // (1) ZAMAN FİLTRESİ YUTUYORDU. `bodyMeasurementsProvider`
  //     `healthTimeFilterProvider`a bağlı (varsayılan: son 7 gün). 1 Temmuz'da
  //     bel ölçüsü giren kullanıcı 20 Temmuz'da "Henüz vücut verisi yok"
  //     görüyordu — kapattığımız bug'ın ta kendisi, 7 günlük pencerenin
  //     arkasında. Biyometri tarafında bu bilinçli olarak geniş pencereyle
  //     çözülmüştü; ölçüm tarafına uygulanmamıştı.
  // (2) HER KAYIT TEK ALAN DOLDURUYOR. `health_screen` "Bel 85" için
  //     `BodyMeasurementRecord(date: now, waistCm: 85)`, sonra "Kalça 95"
  //     için ayrı bir kayıt yazıyor. Yalnız EN SON kaydı almak, bir önceki
  //     ölçümü EKRANDAN SİLİYORDU: iki "kaydedildi" mesajı, sıfır satır.
  //     Alan alan en yeni dolu değer birleştirilir.
  final measurements = await repo.getBodyMeasurements(
    DateTime(2020),
    DateTime.now(),
  );

  BodyMeasurementRecord? merged;
  if (measurements.isNotEmpty) {
    final oldestFirst = [...measurements]
      ..sort((a, b) => a.date.compareTo(b.date));
    double? pick(double? Function(BodyMeasurementRecord) f) {
      double? out;
      for (final m in oldestFirst) {
        final v = f(m);
        if (v != null) out = v;
      }
      return out;
    }

    merged = BodyMeasurementRecord(
      date: oldestFirst.last.date,
      chestCm: pick((m) => m.chestCm),
      waistCm: pick((m) => m.waistCm),
      hipsCm: pick((m) => m.hipsCm),
      leftArmCm: pick((m) => m.leftArmCm),
      rightArmCm: pick((m) => m.rightArmCm),
      leftThighCm: pick((m) => m.leftThighCm),
      rightThighCm: pick((m) => m.rightThighCm),
      leftCalfCm: pick((m) => m.leftCalfCm),
      rightCalfCm: pick((m) => m.rightCalfCm),
      neckCm: pick((m) => m.neckCm),
      shouldersCm: pick((m) => m.shouldersCm),
    );
  }

  return BodyCompositionSnapshot(
    weightKg: weight?.value,
    bodyFatPct: fat?.value,
    measurement: merged,
  );
});

/// Seçili zaman filtresindeki antrenman + kardiyo kayıtları, tarihe göre
/// yeniden eskiye. `/health/fitness` "Antrenman" bölümünün kaynağı.
class TrainingEntry {
  const TrainingEntry({
    required this.date,
    required this.title,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.isCardio,
  });

  final DateTime date;
  final String title;
  final int durationMinutes;
  final int caloriesBurned;
  final bool isCardio;
}

final trainingEntriesProvider = FutureProvider<List<TrainingEntry>>((
  ref,
) async {
  final workouts = await ref.watch(workoutsProvider.future);
  final cardio = await ref.watch(cardioSessionsProvider.future);

  final entries = <TrainingEntry>[
    for (final w in workouts)
      TrainingEntry(
        date: w.date,
        // Kullanıcının verdiği ad varsa o; yoksa tür etiketini UI çözer
        // (dil sızıntısı olmasın diye burada TR/EN metin ÜRETİLMEZ).
        title: w.sessionName ?? w.programName ?? '',
        durationMinutes: w.durationMinutes,
        caloriesBurned: w.caloriesBurned,
        isCardio: false,
      ),
    for (final c in cardio)
      TrainingEntry(
        date: c.date,
        title: c.activityName,
        durationMinutes: c.durationMinutes,
        caloriesBurned: c.caloriesBurned,
        isCardio: true,
      ),
  ]..sort((a, b) => b.date.compareTo(a.date));

  return entries;
});

/// `/health/biology` — kullanıcının gerçekten kaydettiği yaşamsal ölçümler.
/// v1'in `vitals` anahtarı yazarı olmayan bir anahtardı; bunlar
/// `saveBiometric` ile yazılan gerçek kayıtlar.
const kVitalMetricKeys = <String>[
  // L2-078: a pulse said in the chat without "at rest" (never counted as a
  // resting one).
  'heart_rate',
  'resting_hr',
  'hrv_rmssd',
  'systolic_bp',
  'diastolic_bp',
  'spo2',
  'body_temp',
  'blood_glucose',
];

final latestVitalsProvider = FutureProvider<List<BiometricReading>>((
  ref,
) async {
  final repo = ref.watch(healthRepoV2Provider);
  final out = <BiometricReading>[];
  for (final key in kVitalMetricKeys) {
    final readings = await repo.getBiometrics(
      key,
      DateTime(2020),
      DateTime.now(),
    );
    if (readings.isEmpty) continue;
    final sorted = [...readings]
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    out.add(sorted.last);
  }
  out.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  return out;
});

/// v2 P1-2 (adversarial tur 2026-07-29) — `/health` Uyku pill'inin kaynağı.
///
/// Bu turda "uyku yazarı YOK" diye rapor edip ekrana "bu sürümde henüz açık
/// değil" yazmıştım. **İDDİA YANLIŞTI.** Üç canlı yazar var:
///   • `/today/health/sleep` (`sleep_front_screen._saveSleep`) — TST/TIB/SE
///   • hızlı yakalama (`quick_capture_apply_service`) — `sleepTstMin`
///   • AI günlük (`ai_entry_apply_service`) — `healthDailyLogs.sleepHours`
/// Üstelik veri Home ekranında ZATEN gösteriliyordu. Yani bu, projenin
/// tekrar eden "bir taraf üretiyor, öteki taraf başka yere bakıyor"
/// hatasının yeni bir vakasıydı — üstüne dürüstlük iddiası eklenmiş hâli.
///
/// Son 14 günün uyku kayıtları, yeniden eskiye.
// autoDispose: it watches the logged hours, which are dropped with the screen.
final sleepEntriesProvider = Provider.autoDispose<List<DailyEntry>>((ref) {
  // LIFE-246: kayıtlar hesaba bağlı; hesap değişiminde yeniden okunur.
  ref.watch(appRefreshProvider);
  // L2-080: a sleep saved in the chat or changed in the history is read again.
  ref.watch(healthEntryChangesProvider);
  final repo = ref.watch(dailyEntryRepositoryProvider);
  ref.watch(appDayProvider);
  final now = ref.watch(clockProvider).now();
  final from = DateTime(now.year, now.month, now.day - 13);
  final entries = repo.listEntriesByDateRange(
    from,
    now,
    TrackerTypes.sleepTstMin,
  );
  // A night can stand only as the logged hours of its day: shown for a day
  // that has no entry, as in Sleep details. Held in memory, never saved.
  final read = ref.watch(aiSleepMinutesProvider);
  // While it is read again the copy before is not shown: it can be old.
  final logged = read.isLoading ? null : read.value;
  final today = DateTime(now.year, now.month, now.day);
  final entered = {for (final e in entries) e.dateBucket};
  final fromLog = [
    for (final MapEntry(key: day, value: minutes)
        in (logged ?? const <DateTime, double>{}).entries)
      if (!day.isBefore(from) && !day.isAfter(today) && !entered.contains(day))
        DailyEntry(
          id: 'logged-sleep-${day.toIso8601String()}',
          date: day,
          trackerType: TrackerTypes.sleepTstMin,
          value: minutes,
          unit: 'min',
          createdAt: day,
        ),
  ];
  // Of one day first the night saved last: the one the day counts, as in Sleep
  // details.
  return [...entries, ...fromLog]..sort((a, b) {
    final byDay = b.dateBucket.compareTo(a.dateBucket);
    return byDay != 0 ? byDay : b.createdAt.compareTo(a.createdAt);
  });
});
