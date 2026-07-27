import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/core/storage/hive_service.dart' as hive;

/// Extended health repository with CRUD + range queries for all new data types.
/// Offline-first: Hive primary, Supabase sync later.
abstract class HealthRepositoryV2 {
  Future<List<WorkoutRecord>> getWorkouts(DateTime from, DateTime to);
  Future<void> saveWorkout(WorkoutRecord record);
  Future<void> deleteWorkout(String id);

  Future<List<CardioRecord>> getCardioSessions(DateTime from, DateTime to);
  Future<void> saveCardioSession(CardioRecord record);

  Future<List<NutritionRecord>> getNutritionRecords(DateTime date);
  Future<List<NutritionRecord>> getNutritionRange(DateTime from, DateTime to);
  Future<void> saveNutritionRecord(NutritionRecord record);
  Future<void> deleteNutritionRecord(String id);

  Future<List<BloodTestRecord>> getBloodTests();
  Future<void> saveBloodTest(BloodTestRecord record);
  Future<void> deleteBloodTest(String id);

  Future<List<MedicalDocument>> getMedicalDocuments();
  Future<void> saveMedicalDocument(MedicalDocument doc);
  Future<void> deleteMedicalDocument(String id);

  Future<List<MedicationRecord>> getMedications();
  Future<void> saveMedication(MedicationRecord record);
  Future<void> deleteMedication(String id);

  Future<RoutineCompletionRecord?> getRoutineCompletion(DateTime date);
  Future<List<RoutineCompletionRecord>> getRoutineRange(
      DateTime from, DateTime to);
  Future<void> saveRoutineCompletion(RoutineCompletionRecord record);

  Future<List<BodyMeasurementRecord>> getBodyMeasurements(
      DateTime from, DateTime to);
  Future<void> saveBodyMeasurement(BodyMeasurementRecord record);

  Future<List<MoodRecord>> getMoodRecords(DateTime from, DateTime to);
  Future<void> saveMoodRecord(MoodRecord record);

  Future<List<BiometricReading>> getBiometrics(
      String metricKey, DateTime from, DateTime to);
  Future<void> saveBiometric(BiometricReading reading);

  Future<List<DailyHealthSnapshot>> getHealthSnapshots(
      DateTime from, DateTime to);
  Future<void> saveHealthSnapshot(DailyHealthSnapshot snapshot);
}

/// Concrete implementation using Hive for local storage with mock data.
class HealthRepositoryV2Impl implements HealthRepositoryV2 {
  String _key(String prefix, DateTime date) =>
      '${prefix}_${date.year}_${date.month}_${date.day}';

  String _rangeKey(String prefix) => '${prefix}_list';

  // ── v2 L-064: oku-değiştir-yaz için FİLTRESİZ okuyucular ────────────────
  //
  // Kalıcılık deseni "listeyi oku → değiştir → TÜMÜNÜ geri yaz". Okuma
  // tarafı tarih penceresiyle filtrelenirse, pencere dışında kalan kayıtlar
  // yazma sırasında sessizce KAYBOLUR. Yazma yolları bu yüzden asla
  // `getX(from, to)` kullanmaz — ham listenin tamamını okur.
  List<Map<String, dynamic>> _rawList(String prefix) {
    try {
      final cached = hive.HiveService.healthV2CacheBox.get(_rangeKey(prefix));
      final list = cached?['list'];
      if (list is! List) return const [];
      return list
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  List<WorkoutRecord> _allWorkouts() =>
      _rawList('workouts').map(WorkoutRecord.fromJson).toList();

  List<CardioRecord> _allCardio() =>
      _rawList('cardio').map(CardioRecord.fromJson).toList();

  List<NutritionRecord> _allNutrition() =>
      _rawList('nutrition').map(NutritionRecord.fromJson).toList();

  // ─── Workouts ──────────────────────────────────────────────────────────────

  @override
  Future<List<WorkoutRecord>> getWorkouts(DateTime from, DateTime to) async {
    try {
      final cached =
          hive.HiveService.healthV2CacheBox.get(_rangeKey('workouts'));
      if (cached != null) {
        final list = (cached['list'] as List)
            .map((e) =>
                WorkoutRecord.fromJson(Map<String, dynamic>.from(e as Map)))
            .where((w) =>
                !w.date.isBefore(from) &&
                w.date.isBefore(to.add(const Duration(days: 1))))
            .toList();
        return list;
      }
    } catch (_) {}
    return [];
  }

  /// v2 L-064 — oku-değiştir-yaz TAM liste üzerinde yapılır.
  ///
  /// Eski sürüm `record.date ± 365 gün` penceresiyle okuyup **tüm listeyi**
  /// geri yazıyordu: pencere dışındaki antrenmanlar her kayıtta sessizce
  /// SİLİNİYORDU. Bugüne kadar zararsızdı çünkü `saveWorkout`'un hiç
  /// çağıranı yoktu — L-051 kayıt akışı bağlandığı an aktifleşecek bir
  /// veri kaybıydı. Adversarial tur bunu "uykuda" diye işaretlemişti.
  @override
  Future<void> saveWorkout(WorkoutRecord record) async {
    final existing = _allWorkouts();
    existing.removeWhere((w) => w.id == record.id);
    existing.add(record);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('workouts'),
      {'list': existing.map((w) => w.toJson()).toList()},
    );
  }

  @override
  Future<void> deleteWorkout(String id) async {
    final existing = _allWorkouts();
    existing.removeWhere((w) => w.id == id);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('workouts'),
      {'list': existing.map((w) => w.toJson()).toList()},
    );
  }

  // ─── Cardio ────────────────────────────────────────────────────────────────

  @override
  Future<List<CardioRecord>> getCardioSessions(
      DateTime from, DateTime to) async {
    try {
      final cached = hive.HiveService.healthV2CacheBox.get(_rangeKey('cardio'));
      if (cached != null) {
        return (cached['list'] as List)
            .map((e) =>
                CardioRecord.fromJson(Map<String, dynamic>.from(e as Map)))
            .where((c) =>
                !c.date.isBefore(from) &&
                c.date.isBefore(to.add(const Duration(days: 1))))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  /// v2 L-064: aynı sınıf hata — `DateTime(2020) → now+1g` penceresi
  /// gelecek tarihli (ör. planlanmış) kaydı düşürürdü. Tam liste okunur.
  @override
  Future<void> saveCardioSession(CardioRecord record) async {
    final existing = _allCardio();
    existing.removeWhere((c) => c.id == record.id);
    existing.add(record);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('cardio'),
      {'list': existing.map((c) => c.toJson()).toList()},
    );
  }

  // ─── Nutrition ─────────────────────────────────────────────────────────────

  @override
  Future<List<NutritionRecord>> getNutritionRecords(DateTime date) async {
    return getNutritionRange(date, date);
  }

  /// v2 L-043 — GÜN sınırıyla filtreler, AN'la değil.
  ///
  /// Eski sürüm `!n.date.isBefore(from)` diyordu ve `getNutritionRecords`
  /// `from = to = DateTime.now()` ile çağrılıyordu (saat bilgisiyle birlikte).
  /// Sonuç: saat 14:32'de ekranı açan kullanıcının 08:00'de girdiği kahvaltı
  /// `isBefore(from)` olduğu için ELENİYORDU — pratikte "bugünün öğünleri"
  /// yalnız o andan SONRA girilenleri gösteriyordu, yani günün başındaki
  /// kayıtlar hiç görünmüyordu.
  ///
  /// Gün aritmetiği `DateTime(y, m, d + 1)` ile yapılır; `add(Duration(days:1))`
  /// DST sınırında aynı güne geri düşebiliyor.
  @override
  Future<List<NutritionRecord>> getNutritionRange(
      DateTime from, DateTime to) async {
    final start = DateTime(from.year, from.month, from.day);
    final endExclusive = DateTime(to.year, to.month, to.day + 1);
    try {
      final cached =
          hive.HiveService.healthV2CacheBox.get(_rangeKey('nutrition'));
      if (cached != null) {
        return (cached['list'] as List)
            .map((e) =>
                NutritionRecord.fromJson(Map<String, dynamic>.from(e as Map)))
            .where((n) =>
                !n.date.isBefore(start) && n.date.isBefore(endExclusive))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  /// v2 L-064: tam liste okunur (pencereli okuma kayıt düşürüyordu).
  @override
  Future<void> saveNutritionRecord(NutritionRecord record) async {
    final existing = _allNutrition();
    existing.removeWhere((n) => n.id == record.id);
    existing.add(record);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('nutrition'),
      {'list': existing.map((n) => n.toJson()).toList()},
    );
  }

  @override
  Future<void> deleteNutritionRecord(String id) async {
    final existing = _allNutrition();
    existing.removeWhere((n) => n.id == id);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('nutrition'),
      {'list': existing.map((n) => n.toJson()).toList()},
    );
  }

  // ─── Blood Tests ───────────────────────────────────────────────────────────

  @override
  Future<List<BloodTestRecord>> getBloodTests() async {
    try {
      final cached =
          hive.HiveService.healthV2CacheBox.get(_rangeKey('bloodTests'));
      if (cached != null) {
        return (cached['list'] as List)
            .map((e) =>
                BloodTestRecord.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<void> saveBloodTest(BloodTestRecord record) async {
    final existing = await getBloodTests();
    existing.removeWhere((b) => b.id == record.id);
    existing.add(record);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('bloodTests'),
      {'list': existing.map((b) => b.toJson()).toList()},
    );
  }

  @override
  Future<void> deleteBloodTest(String id) async {
    final existing = await getBloodTests();
    existing.removeWhere((b) => b.id == id);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('bloodTests'),
      {'list': existing.map((b) => b.toJson()).toList()},
    );
  }

  // ─── Medical Documents ─────────────────────────────────────────────────────

  @override
  Future<List<MedicalDocument>> getMedicalDocuments() async {
    try {
      final cached =
          hive.HiveService.healthV2CacheBox.get(_rangeKey('medDocs'));
      if (cached != null) {
        return (cached['list'] as List)
            .map((e) =>
                MedicalDocument.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<void> saveMedicalDocument(MedicalDocument doc) async {
    final existing = await getMedicalDocuments();
    existing.removeWhere((d) => d.id == doc.id);
    existing.add(doc);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('medDocs'),
      {'list': existing.map((d) => d.toJson()).toList()},
    );
  }

  @override
  Future<void> deleteMedicalDocument(String id) async {
    final existing = await getMedicalDocuments();
    existing.removeWhere((d) => d.id == id);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('medDocs'),
      {'list': existing.map((d) => d.toJson()).toList()},
    );
  }

  // ─── Medications ───────────────────────────────────────────────────────────

  @override
  Future<List<MedicationRecord>> getMedications() async {
    try {
      final cached =
          hive.HiveService.healthV2CacheBox.get(_rangeKey('medications'));
      if (cached != null) {
        return (cached['list'] as List)
            .map((e) =>
                MedicationRecord.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<void> saveMedication(MedicationRecord record) async {
    final existing = await getMedications();
    existing.removeWhere((m) => m.id == record.id);
    existing.add(record);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('medications'),
      {'list': existing.map((m) => m.toJson()).toList()},
    );
  }

  @override
  Future<void> deleteMedication(String id) async {
    final existing = await getMedications();
    existing.removeWhere((m) => m.id == id);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('medications'),
      {'list': existing.map((m) => m.toJson()).toList()},
    );
  }

  // ─── Routine ───────────────────────────────────────────────────────────────

  @override
  Future<RoutineCompletionRecord?> getRoutineCompletion(DateTime date) async {
    final key = _key('routine', date);
    try {
      final cached = hive.HiveService.healthV2CacheBox.get(key);
      if (cached != null) {
        return RoutineCompletionRecord.fromJson(
            Map<String, dynamic>.from(cached));
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<List<RoutineCompletionRecord>> getRoutineRange(
      DateTime from, DateTime to) async {
    final records = <RoutineCompletionRecord>[];
    var current = from;
    while (!current.isAfter(to)) {
      final r = await getRoutineCompletion(current);
      if (r != null) records.add(r);
      current = current.add(const Duration(days: 1));
    }
    return records;
  }

  @override
  Future<void> saveRoutineCompletion(RoutineCompletionRecord record) async {
    final key = _key('routine', record.date);
    await hive.HiveService.healthV2CacheBox.put(key, record.toJson());
  }

  // ─── Body Measurements ─────────────────────────────────────────────────────

  @override
  Future<List<BodyMeasurementRecord>> getBodyMeasurements(
      DateTime from, DateTime to) async {
    try {
      final cached =
          hive.HiveService.healthV2CacheBox.get(_rangeKey('bodyMeasure'));
      if (cached != null) {
        return (cached['list'] as List)
            .map((e) => BodyMeasurementRecord.fromJson(
                Map<String, dynamic>.from(e as Map)))
            .where((b) =>
                !b.date.isBefore(from) &&
                b.date.isBefore(to.add(const Duration(days: 1))))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<void> saveBodyMeasurement(BodyMeasurementRecord record) async {
    final existing = await getBodyMeasurements(
        DateTime(2020), DateTime.now().add(const Duration(days: 1)));
    existing.removeWhere((b) => b.id == record.id);
    existing.add(record);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('bodyMeasure'),
      {'list': existing.map((b) => b.toJson()).toList()},
    );
  }

  // ─── Mood Records ──────────────────────────────────────────────────────────

  @override
  Future<List<MoodRecord>> getMoodRecords(DateTime from, DateTime to) async {
    try {
      final cached = hive.HiveService.healthV2CacheBox.get(_rangeKey('mood'));
      if (cached != null) {
        return (cached['list'] as List)
            .map(
                (e) => MoodRecord.fromJson(Map<String, dynamic>.from(e as Map)))
            .where((m) =>
                !m.date.isBefore(from) &&
                m.date.isBefore(to.add(const Duration(days: 1))))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<void> saveMoodRecord(MoodRecord record) async {
    final existing = await getMoodRecords(
        DateTime(2020), DateTime.now().add(const Duration(days: 1)));
    existing.removeWhere((m) => m.id == record.id);
    existing.add(record);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('mood'),
      {'list': existing.map((m) => m.toJson()).toList()},
    );
  }

  // ─── Biometrics ────────────────────────────────────────────────────────────

  @override
  Future<List<BiometricReading>> getBiometrics(
      String metricKey, DateTime from, DateTime to) async {
    final storageKey = '${_rangeKey('bio')}_$metricKey';
    try {
      final cached = hive.HiveService.healthV2CacheBox.get(storageKey);
      if (cached != null) {
        return (cached['list'] as List)
            .map((e) =>
                BiometricReading.fromJson(Map<String, dynamic>.from(e as Map)))
            .where((b) =>
                !b.timestamp.isBefore(from) &&
                b.timestamp.isBefore(to.add(const Duration(days: 1))))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<void> saveBiometric(BiometricReading reading) async {
    final storageKey = '${_rangeKey('bio')}_${reading.metricKey}';
    final existing = await getBiometrics(reading.metricKey, DateTime(2020),
        DateTime.now().add(const Duration(days: 1)));
    existing.removeWhere((b) => b.id == reading.id);
    existing.add(reading);
    await hive.HiveService.healthV2CacheBox.put(
      storageKey,
      {'list': existing.map((b) => b.toJson()).toList()},
    );
  }

  // ─── Health Snapshots ──────────────────────────────────────────────────────

  @override
  Future<List<DailyHealthSnapshot>> getHealthSnapshots(
      DateTime from, DateTime to) async {
    try {
      final cached =
          hive.HiveService.healthV2CacheBox.get(_rangeKey('snapshots'));
      if (cached != null) {
        return (cached['list'] as List)
            .map((e) => DailyHealthSnapshot.fromJson(
                Map<String, dynamic>.from(e as Map)))
            .where((s) =>
                !s.date.isBefore(from) &&
                s.date.isBefore(to.add(const Duration(days: 1))))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<void> saveHealthSnapshot(DailyHealthSnapshot snapshot) async {
    final existing = await getHealthSnapshots(
        DateTime(2020), DateTime.now().add(const Duration(days: 1)));
    existing.removeWhere((s) =>
        s.date.year == snapshot.date.year &&
        s.date.month == snapshot.date.month &&
        s.date.day == snapshot.date.day);
    existing.add(snapshot);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('snapshots'),
      {'list': existing.map((s) => s.toJson()).toList()},
    );
  }

}
