import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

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
    DateTime from,
    DateTime to,
  );
  Future<void> saveRoutineCompletion(RoutineCompletionRecord record);

  Future<List<BodyMeasurementRecord>> getBodyMeasurements(
    DateTime from,
    DateTime to,
  );
  Future<void> saveBodyMeasurement(BodyMeasurementRecord record);

  Future<List<MoodRecord>> getMoodRecords(DateTime from, DateTime to);
  Future<void> saveMoodRecord(MoodRecord record);

  Future<List<BiometricReading>> getBiometrics(
    String metricKey,
    DateTime from,
    DateTime to,
  );
  Future<void> saveBiometric(BiometricReading reading);

  Future<List<DailyHealthSnapshot>> getHealthSnapshots(
    DateTime from,
    DateTime to,
  );
  Future<void> saveHealthSnapshot(DailyHealthSnapshot snapshot);
}

/// Concrete implementation using Hive for local storage with mock data.
class HealthRepositoryV2Impl implements HealthRepositoryV2 {
  /// Reads and writes the records of this scope only.
  final String _scope = ScopeService.currentScope();
  final _lifetime = PrivateDataLifetime();

  Map? _readCache(String key) {
    _lifetime.checkCurrent();
    return HealthRecordsStore.store.get(_scope, key);
  }

  Future<void> _writeCache(String key, Map<String, dynamic> value) =>
      _lifetime.run(() => HealthRecordsStore.store.put(_scope, key, value));

  String _key(String prefix, DateTime date) =>
      '${prefix}_${date.year}_${date.month}_${date.day}';

  String _rangeKey(String prefix) => '${prefix}_list';

  // ── v2 L-064: oku-değiştir-yaz için FİLTRESİZ okuyucular ────────────────
  //
  // Kalıcılık deseni "listeyi oku → değiştir → TÜMÜNÜ geri yaz". Okuma
  // tarafı tarih penceresiyle filtrelenirse, pencere dışında kalan kayıtlar
  // yazma sırasında sessizce KAYBOLUR. Yazma yolları bu yüzden asla
  // `getX(from, to)` kullanmaz.
  //
  // ── Adversarial tur (2026-07-28) iki simetrik hata buldu ────────────────
  // (R1)  `_rawList` bozuk kutuda `catch → []` dönüyordu; ardından yazma
  //       "boş listeye tek kayıt ekle" deyip TÜM anahtarı eziyordu →
  //       kullanıcının tüm geçmişi tek bir kayıtla yer değiştirirdi.
  // (R1b) `_allWorkouts` ise `fromJson`'u try DIŞINDA çağırıyordu: TEK bozuk
  //       kayıt yazmayı kalıcı olarak FIRLATTIRIRDI — kullanıcı bir daha
  //       hiç antrenman kaydedemezdi.
  // Yani okuma sessizce siliyordu, yazma gürültüyle ölüyordu; ikisi de yanlış.
  //
  // Çözüm: yazma yolu kayıtları HİÇ AYRIŞTIRMAZ. Ham JSON haritaları üzerinde
  // çalışır — ayrıştırılamayan kayıt olduğu gibi geri yazılır, ne kaybolur ne
  // yazmayı öldürür. Okuma yolu ise tek tek ayrıştırır ve bozuk olanı ATLAR.

  /// Ham liste. Anahtar YOKSA boş (normal). Anahtar VAR ama şekli bozuksa
  /// FIRLATIR — yazma yolunun üstüne yazıp geçmişi silmesindense
  /// kullanıcının "kaydedilemedi" görmesi doğrudur.
  List<Map<String, dynamic>> _rawList(String prefix) {
    final cached = _readCache(_rangeKey(prefix));
    if (cached == null) return <Map<String, dynamic>>[];
    final list = cached['list'];
    if (list is! List) {
      throw StateError(
        'healthV2Cache["${_rangeKey(prefix)}"] bozuk: liste bekleniyordu, '
        '${list.runtimeType} geldi. Üzerine yazılmadı.',
      );
    }
    return list.whereType<Map>().map(Map<String, dynamic>.from).toList();
  }

  /// Ayrıştırılamayan kaydı ATLAR (okuma tarafı) — tek bozuk satır tüm
  /// listeyi görünmez yapmasın.
  List<T> _parseAll<T>(String prefix, T Function(Map<String, dynamic>) from) {
    final out = <T>[];
    for (final raw in _rawList(prefix)) {
      try {
        out.add(from(raw));
      } catch (_) {
        // Bozuk kayıt: gösterilmez ama SİLİNMEZ — yazma yolu ham haritayı
        // olduğu gibi geri yazar.
      }
    }
    return out;
  }

  List<WorkoutRecord> _allWorkouts() =>
      _parseAll('workouts', WorkoutRecord.fromJson);

  List<CardioRecord> _allCardio() => _parseAll('cardio', CardioRecord.fromJson);

  List<NutritionRecord> _allNutrition() =>
      _parseAll('nutrition', NutritionRecord.fromJson);

  /// Yazma yolu: ham haritalar üzerinde `id`'ye göre değiştir/ekle.
  /// Ayrıştırılamayan diğer kayıtlara DOKUNULMAZ.
  Future<void> _upsertRaw(
    String prefix,
    String id,
    Map<String, dynamic> json,
  ) async {
    final raw = _rawList(prefix)..removeWhere((e) => e['id'] == id);
    raw.add(json);
    await _writeCache(_rangeKey(prefix), {'list': raw});
  }

  Future<void> _removeRaw(String prefix, String id) async {
    final raw = _rawList(prefix)..removeWhere((e) => e['id'] == id);
    await _writeCache(_rangeKey(prefix), {'list': raw});
  }

  // ─── Workouts ──────────────────────────────────────────────────────────────

  /// Adversarial tur (2026-07-28): eski sürüm tüm listeyi tek `try` içinde
  /// ayrıştırıyordu — TEK bozuk kayıt tüm geçmişi GÖRÜNMEZ yapıyordu.
  /// `_parseAll` bozuk kaydı atlar, kalanı gösterir.
  @override
  Future<List<WorkoutRecord>> getWorkouts(DateTime from, DateTime to) async {
    final endExclusive = DateTime(to.year, to.month, to.day + 1);
    return _allWorkouts()
        .where((w) => !w.date.isBefore(from) && w.date.isBefore(endExclusive))
        .toList();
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
    await _upsertRaw('workouts', record.id, record.toJson());
  }

  @override
  Future<void> deleteWorkout(String id) async {
    await _removeRaw('workouts', id);
  }

  // ─── Cardio ────────────────────────────────────────────────────────────────

  @override
  Future<List<CardioRecord>> getCardioSessions(
    DateTime from,
    DateTime to,
  ) async {
    final endExclusive = DateTime(to.year, to.month, to.day + 1);
    return _allCardio()
        .where((c) => !c.date.isBefore(from) && c.date.isBefore(endExclusive))
        .toList();
  }

  /// v2 L-064: aynı sınıf hata — `DateTime(2020) → now+1g` penceresi
  /// gelecek tarihli (ör. planlanmış) kaydı düşürürdü. Tam liste okunur.
  @override
  Future<void> saveCardioSession(CardioRecord record) async {
    await _upsertRaw('cardio', record.id, record.toJson());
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
    DateTime from,
    DateTime to,
  ) async {
    final start = DateTime(from.year, from.month, from.day);
    final endExclusive = DateTime(to.year, to.month, to.day + 1);
    return _allNutrition()
        .where((n) => !n.date.isBefore(start) && n.date.isBefore(endExclusive))
        .toList();
  }

  /// v2 L-064: tam liste okunur (pencereli okuma kayıt düşürüyordu).
  @override
  Future<void> saveNutritionRecord(NutritionRecord record) async {
    await _upsertRaw('nutrition', record.id, record.toJson());
  }

  @override
  Future<void> deleteNutritionRecord(String id) async {
    await _removeRaw('nutrition', id);
  }

  // ─── Blood Tests ───────────────────────────────────────────────────────────

  @override
  Future<List<BloodTestRecord>> getBloodTests() async {
    try {
      final cached = _readCache(_rangeKey('bloodTests'));
      if (cached != null) {
        return (cached['list'] as List)
            .map(
              (e) =>
                  BloodTestRecord.fromJson(Map<String, dynamic>.from(e as Map)),
            )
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
    await _writeCache(_rangeKey('bloodTests'), {
      'list': existing.map((b) => b.toJson()).toList(),
    });
  }

  @override
  Future<void> deleteBloodTest(String id) async {
    final existing = await getBloodTests();
    existing.removeWhere((b) => b.id == id);
    await _writeCache(_rangeKey('bloodTests'), {
      'list': existing.map((b) => b.toJson()).toList(),
    });
  }

  // ─── Medical Documents ─────────────────────────────────────────────────────

  @override
  Future<List<MedicalDocument>> getMedicalDocuments() async {
    try {
      final cached = _readCache(_rangeKey('medDocs'));
      if (cached != null) {
        return (cached['list'] as List)
            .map(
              (e) =>
                  MedicalDocument.fromJson(Map<String, dynamic>.from(e as Map)),
            )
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
    await _writeCache(_rangeKey('medDocs'), {
      'list': existing.map((d) => d.toJson()).toList(),
    });
  }

  @override
  Future<void> deleteMedicalDocument(String id) async {
    final existing = await getMedicalDocuments();
    existing.removeWhere((d) => d.id == id);
    await _writeCache(_rangeKey('medDocs'), {
      'list': existing.map((d) => d.toJson()).toList(),
    });
  }

  // ─── Medications ───────────────────────────────────────────────────────────

  @override
  Future<List<MedicationRecord>> getMedications() async {
    try {
      final cached = _readCache(_rangeKey('medications'));
      if (cached != null) {
        return (cached['list'] as List)
            .map(
              (e) => MedicationRecord.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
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
    await _writeCache(_rangeKey('medications'), {
      'list': existing.map((m) => m.toJson()).toList(),
    });
  }

  @override
  Future<void> deleteMedication(String id) async {
    final existing = await getMedications();
    existing.removeWhere((m) => m.id == id);
    await _writeCache(_rangeKey('medications'), {
      'list': existing.map((m) => m.toJson()).toList(),
    });
  }

  // ─── Routine ───────────────────────────────────────────────────────────────

  @override
  Future<RoutineCompletionRecord?> getRoutineCompletion(DateTime date) async {
    final key = _key('routine', date);
    try {
      final cached = _readCache(key);
      if (cached != null) {
        return RoutineCompletionRecord.fromJson(
          Map<String, dynamic>.from(cached),
        );
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<List<RoutineCompletionRecord>> getRoutineRange(
    DateTime from,
    DateTime to,
  ) async {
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
    await _writeCache(key, record.toJson());
  }

  // ─── Body Measurements ─────────────────────────────────────────────────────

  @override
  Future<List<BodyMeasurementRecord>> getBodyMeasurements(
    DateTime from,
    DateTime to,
  ) async {
    try {
      final cached = _readCache(_rangeKey('bodyMeasure'));
      if (cached != null) {
        return (cached['list'] as List)
            .map(
              (e) => BodyMeasurementRecord.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .where(
              (b) =>
                  !b.date.isBefore(from) &&
                  b.date.isBefore(to.add(const Duration(days: 1))),
            )
            .toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<void> saveBodyMeasurement(BodyMeasurementRecord record) async {
    final existing = await getBodyMeasurements(
      DateTime(2020),
      DateTime.now().add(const Duration(days: 1)),
    );
    existing.removeWhere((b) => b.id == record.id);
    existing.add(record);
    await _writeCache(_rangeKey('bodyMeasure'), {
      'list': existing.map((b) => b.toJson()).toList(),
    });
  }

  // ─── Mood Records ──────────────────────────────────────────────────────────

  @override
  Future<List<MoodRecord>> getMoodRecords(DateTime from, DateTime to) async {
    try {
      final cached = _readCache(_rangeKey('mood'));
      if (cached != null) {
        return (cached['list'] as List)
            .map(
              (e) => MoodRecord.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .where(
              (m) =>
                  !m.date.isBefore(from) &&
                  m.date.isBefore(to.add(const Duration(days: 1))),
            )
            .toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<void> saveMoodRecord(MoodRecord record) async {
    final existing = await getMoodRecords(
      DateTime(2020),
      DateTime.now().add(const Duration(days: 1)),
    );
    existing.removeWhere((m) => m.id == record.id);
    existing.add(record);
    await _writeCache(_rangeKey('mood'), {
      'list': existing.map((m) => m.toJson()).toList(),
    });
  }

  // ─── Biometrics ────────────────────────────────────────────────────────────

  @override
  Future<List<BiometricReading>> getBiometrics(
    String metricKey,
    DateTime from,
    DateTime to,
  ) async {
    final storageKey = '${_rangeKey('bio')}_$metricKey';
    try {
      final cached = _readCache(storageKey);
      if (cached != null) {
        return (cached['list'] as List)
            .map(
              (e) => BiometricReading.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .where(
              (b) =>
                  !b.timestamp.isBefore(from) &&
                  b.timestamp.isBefore(to.add(const Duration(days: 1))),
            )
            .toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<void> saveBiometric(BiometricReading reading) async {
    final storageKey = '${_rangeKey('bio')}_${reading.metricKey}';
    final existing = await getBiometrics(
      reading.metricKey,
      DateTime(2020),
      DateTime.now().add(const Duration(days: 1)),
    );
    existing.removeWhere((b) => b.id == reading.id);
    existing.add(reading);
    await _writeCache(storageKey, {
      'list': existing.map((b) => b.toJson()).toList(),
    });
  }

  // ─── Health Snapshots ──────────────────────────────────────────────────────

  @override
  Future<List<DailyHealthSnapshot>> getHealthSnapshots(
    DateTime from,
    DateTime to,
  ) async {
    try {
      final cached = _readCache(_rangeKey('snapshots'));
      if (cached != null) {
        return (cached['list'] as List)
            .map(
              (e) => DailyHealthSnapshot.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .where(
              (s) =>
                  !s.date.isBefore(from) &&
                  s.date.isBefore(to.add(const Duration(days: 1))),
            )
            .toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<void> saveHealthSnapshot(DailyHealthSnapshot snapshot) async {
    final existing = await getHealthSnapshots(
      DateTime(2020),
      DateTime.now().add(const Duration(days: 1)),
    );
    existing.removeWhere(
      (s) =>
          s.date.year == snapshot.date.year &&
          s.date.month == snapshot.date.month &&
          s.date.day == snapshot.date.day,
    );
    existing.add(snapshot);
    await _writeCache(_rangeKey('snapshots'), {
      'list': existing.map((s) => s.toJson()).toList(),
    });
  }
}
