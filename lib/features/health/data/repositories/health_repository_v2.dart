import 'dart:math';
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
    return _mockWorkouts(from, to);
  }

  @override
  Future<void> saveWorkout(WorkoutRecord record) async {
    final existing = await getWorkouts(
      record.date.subtract(const Duration(days: 365)),
      record.date.add(const Duration(days: 365)),
    );
    existing.removeWhere((w) => w.id == record.id);
    existing.add(record);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('workouts'),
      {'list': existing.map((w) => w.toJson()).toList()},
    );
  }

  @override
  Future<void> deleteWorkout(String id) async {
    final existing = await getWorkouts(
      DateTime(2020),
      DateTime.now().add(const Duration(days: 1)),
    );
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
    return _mockCardio(from, to);
  }

  @override
  Future<void> saveCardioSession(CardioRecord record) async {
    final existing = await getCardioSessions(
        DateTime(2020), DateTime.now().add(const Duration(days: 1)));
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

  @override
  Future<List<NutritionRecord>> getNutritionRange(
      DateTime from, DateTime to) async {
    try {
      final cached =
          hive.HiveService.healthV2CacheBox.get(_rangeKey('nutrition'));
      if (cached != null) {
        return (cached['list'] as List)
            .map((e) =>
                NutritionRecord.fromJson(Map<String, dynamic>.from(e as Map)))
            .where((n) =>
                !n.date.isBefore(from) &&
                n.date.isBefore(to.add(const Duration(days: 1))))
            .toList();
      }
    } catch (_) {}
    return _mockNutrition(from);
  }

  @override
  Future<void> saveNutritionRecord(NutritionRecord record) async {
    final existing = await getNutritionRange(
        DateTime(2020), DateTime.now().add(const Duration(days: 1)));
    existing.removeWhere((n) => n.id == record.id);
    existing.add(record);
    await hive.HiveService.healthV2CacheBox.put(
      _rangeKey('nutrition'),
      {'list': existing.map((n) => n.toJson()).toList()},
    );
  }

  @override
  Future<void> deleteNutritionRecord(String id) async {
    final existing = await getNutritionRange(
        DateTime(2020), DateTime.now().add(const Duration(days: 1)));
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
    return _mockBloodTests();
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
    return _mockMedications();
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
    return _mockRoutine(date);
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
    return _mockMoodRecords(from, to);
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

  // ─── Mock Data Generators ──────────────────────────────────────────────────

  List<WorkoutRecord> _mockWorkouts(DateTime from, DateTime to) {
    final rng = Random(42);
    final workouts = <WorkoutRecord>[];
    var day = from;
    while (!day.isAfter(to)) {
      if (rng.nextInt(3) != 0) {
        workouts.add(WorkoutRecord(
          date: day,
          type: WorkoutType.strength,
          programName: 'PPL Program',
          sessionName: ['Push Day', 'Pull Day', 'Leg Day'][day.weekday % 3],
          durationMinutes: 55 + rng.nextInt(20),
          sets: [
            ExerciseSet(
                exerciseName: 'Bench Press',
                pattern: MovementPattern.push,
                setNumber: 1,
                reps: 8,
                weight: 80 + rng.nextDouble() * 10),
            ExerciseSet(
                exerciseName: 'Bench Press',
                pattern: MovementPattern.push,
                setNumber: 2,
                reps: 8,
                weight: 80 + rng.nextDouble() * 10),
            ExerciseSet(
                exerciseName: 'Squat',
                pattern: MovementPattern.squat,
                setNumber: 1,
                reps: 6,
                weight: 100 + rng.nextDouble() * 15),
            ExerciseSet(
                exerciseName: 'Rows',
                pattern: MovementPattern.pull,
                setNumber: 1,
                reps: 10,
                weight: 60 + rng.nextDouble() * 10),
          ],
          avgHeartRate: 125 + rng.nextInt(15),
          caloriesBurned: 350 + rng.nextInt(150),
        ));
      }
      day = day.add(const Duration(days: 1));
    }
    return workouts;
  }

  List<CardioRecord> _mockCardio(DateTime from, DateTime to) {
    final rng = Random(42);
    final sessions = <CardioRecord>[];
    var day = from;
    while (!day.isAfter(to)) {
      if (day.weekday == 2 || day.weekday == 5) {
        sessions.add(CardioRecord(
          date: day,
          activityName: 'Zone 2 Run',
          durationMinutes: 30 + rng.nextInt(15),
          distanceKm: 4.0 + rng.nextDouble() * 2,
          avgHeartRate: 135 + rng.nextInt(10),
          zoneMinutes: {
            CardioZone.zone1: 3,
            CardioZone.zone2: 25 + rng.nextInt(10),
            CardioZone.zone3: rng.nextInt(5),
          },
          caloriesBurned: 250 + rng.nextInt(100),
        ));
      }
      day = day.add(const Duration(days: 1));
    }
    return sessions;
  }

  List<NutritionRecord> _mockNutrition(DateTime date) {
    return [
      NutritionRecord(
        date: date,
        mealType: MealType.breakfast,
        mealName: 'Oats + Eggs',
        calories: 520,
        proteinG: 35,
        carbsG: 55,
        fatG: 18,
        fiberG: 8,
        mealTime: DateTime(date.year, date.month, date.day, 8, 0),
      ),
      NutritionRecord(
        date: date,
        mealType: MealType.lunch,
        mealName: 'Chicken + Rice',
        calories: 680,
        proteinG: 50,
        carbsG: 70,
        fatG: 20,
        fiberG: 5,
        magnesiumMg: 80,
        mealTime: DateTime(date.year, date.month, date.day, 13, 0),
      ),
      NutritionRecord(
        date: date,
        mealType: MealType.dinner,
        mealName: 'Salmon + Vegetables',
        calories: 600,
        proteinG: 45,
        carbsG: 30,
        fatG: 28,
        fiberG: 12,
        omega3G: 2.5,
        vitDIu: 600,
        mealTime: DateTime(date.year, date.month, date.day, 19, 30),
      ),
    ];
  }

  List<BloodTestRecord> _mockBloodTests() {
    return [
      BloodTestRecord(
        date: DateTime.now().subtract(const Duration(days: 60)),
        category: BloodTestCategory.metabolic,
        labName: 'LabCorp',
        markers: [
          const BloodTestMarker(
              name: 'HbA1c', value: 5.2, unit: '%', refLow: 4.0, refHigh: 5.6),
          const BloodTestMarker(
              name: 'Fasting Glucose',
              value: 88,
              unit: 'mg/dL',
              refLow: 70,
              refHigh: 100),
          const BloodTestMarker(
              name: 'Insulin',
              value: 6.5,
              unit: 'uIU/mL',
              refLow: 2.6,
              refHigh: 24.9),
        ],
      ),
      BloodTestRecord(
        date: DateTime.now().subtract(const Duration(days: 60)),
        category: BloodTestCategory.lipid,
        labName: 'LabCorp',
        markers: [
          const BloodTestMarker(
              name: 'Total Cholesterol',
              value: 195,
              unit: 'mg/dL',
              refLow: 125,
              refHigh: 200),
          const BloodTestMarker(
              name: 'HDL', value: 58, unit: 'mg/dL', refLow: 40, refHigh: 100),
          const BloodTestMarker(
              name: 'LDL', value: 115, unit: 'mg/dL', refLow: 0, refHigh: 130),
          const BloodTestMarker(
              name: 'Triglycerides',
              value: 110,
              unit: 'mg/dL',
              refLow: 0,
              refHigh: 150),
        ],
      ),
      BloodTestRecord(
        date: DateTime.now().subtract(const Duration(days: 60)),
        category: BloodTestCategory.vitamin,
        labName: 'LabCorp',
        markers: [
          const BloodTestMarker(
              name: 'Vitamin D',
              value: 42,
              unit: 'ng/mL',
              refLow: 30,
              refHigh: 100),
          const BloodTestMarker(
              name: 'Vitamin B12',
              value: 520,
              unit: 'pg/mL',
              refLow: 200,
              refHigh: 900),
          const BloodTestMarker(
              name: 'Iron', value: 95, unit: 'ug/dL', refLow: 60, refHigh: 170),
          const BloodTestMarker(
              name: 'Ferritin',
              value: 85,
              unit: 'ng/mL',
              refLow: 20,
              refHigh: 200),
        ],
      ),
    ];
  }

  List<MedicationRecord> _mockMedications() {
    return [
      MedicationRecord(
        name: 'Vitamin D3',
        dosage: '5000 IU',
        category: 'supplement',
        startDate: DateTime.now().subtract(const Duration(days: 180)),
        effectivenessRating: 4,
        monthlyCost: 12,
      ),
      MedicationRecord(
        name: 'Magnesium Glycinate',
        dosage: '400 mg',
        category: 'supplement',
        startDate: DateTime.now().subtract(const Duration(days: 90)),
        effectivenessRating: 5,
        monthlyCost: 15,
      ),
      MedicationRecord(
        name: 'Omega-3 Fish Oil',
        dosage: '2000 mg',
        category: 'supplement',
        startDate: DateTime.now().subtract(const Duration(days: 120)),
        effectivenessRating: 3,
        monthlyCost: 20,
      ),
      MedicationRecord(
        name: 'Creatine Monohydrate',
        dosage: '5 g',
        category: 'supplement',
        startDate: DateTime.now().subtract(const Duration(days: 60)),
        isCyclic: true,
        cycleDaysOn: 60,
        cycleDaysOff: 14,
        effectivenessRating: 5,
        monthlyCost: 10,
      ),
    ];
  }

  RoutineCompletionRecord _mockRoutine(DateTime date) {
    final rng = Random(date.day);
    return RoutineCompletionRecord(
      date: date,
      dailyItems: [
        RoutineItem(
            id: 'supplements',
            name: 'Supplements',
            icon: '💊',
            frequency: RoutineFrequency.daily,
            isCompleted: rng.nextBool(),
            currentStreak: 12,
            bestStreak: 30),
        RoutineItem(
            id: 'mobility',
            name: 'Mobility',
            icon: '🧘',
            frequency: RoutineFrequency.daily,
            isCompleted: rng.nextBool(),
            currentStreak: 5,
            bestStreak: 14),
        RoutineItem(
            id: 'stretching',
            name: 'Stretching',
            icon: '🤸',
            frequency: RoutineFrequency.daily,
            isCompleted: rng.nextBool(),
            currentStreak: 8,
            bestStreak: 21),
        RoutineItem(
            id: 'hydration',
            name: 'Hydration Goal',
            icon: '💧',
            frequency: RoutineFrequency.daily,
            isCompleted: rng.nextBool(),
            currentStreak: 15,
            bestStreak: 45),
        RoutineItem(
            id: 'steps',
            name: '10K Steps',
            icon: '🚶',
            frequency: RoutineFrequency.daily,
            isCompleted: rng.nextBool(),
            currentStreak: 3,
            bestStreak: 20),
        RoutineItem(
            id: 'sunlight',
            name: 'Sunlight',
            icon: '☀️',
            frequency: RoutineFrequency.daily,
            isCompleted: rng.nextBool(),
            currentStreak: 7,
            bestStreak: 18),
        RoutineItem(
            id: 'meditation',
            name: 'Meditation',
            icon: '🧠',
            frequency: RoutineFrequency.daily,
            isCompleted: rng.nextBool(),
            currentStreak: 2,
            bestStreak: 10),
        RoutineItem(
            id: 'breathwork',
            name: 'Breathwork',
            icon: '🌬️',
            frequency: RoutineFrequency.daily,
            isCompleted: rng.nextBool(),
            currentStreak: 4,
            bestStreak: 12),
        RoutineItem(
            id: 'cold_exposure',
            name: 'Cold Exposure',
            icon: '🧊',
            frequency: RoutineFrequency.daily,
            isCompleted: rng.nextInt(3) == 0,
            currentStreak: 1,
            bestStreak: 7),
      ],
      weeklyItems: [
        RoutineItem(
            id: 'strength',
            name: 'Strength (3x)',
            icon: '🏋️',
            frequency: RoutineFrequency.weekly,
            isCompleted: date.weekday >= 5,
            currentStreak: 8,
            bestStreak: 20),
        RoutineItem(
            id: 'zone2',
            name: 'Zone 2 Cardio (2x)',
            icon: '🏃',
            frequency: RoutineFrequency.weekly,
            isCompleted: date.weekday >= 4,
            currentStreak: 6,
            bestStreak: 15),
        RoutineItem(
            id: 'deload',
            name: 'Deload Check',
            icon: '📉',
            frequency: RoutineFrequency.weekly,
            isCompleted: date.weekday == 7,
            currentStreak: 4,
            bestStreak: 10),
        RoutineItem(
            id: 'grocery',
            name: 'Grocery Prep',
            icon: '🛒',
            frequency: RoutineFrequency.weekly,
            isCompleted: date.weekday >= 6,
            currentStreak: 10,
            bestStreak: 25),
        RoutineItem(
            id: 'body_measure',
            name: 'Body Measurement',
            icon: '📏',
            frequency: RoutineFrequency.weekly,
            isCompleted: date.weekday == 1,
            currentStreak: 3,
            bestStreak: 8),
        RoutineItem(
            id: 'bp_check',
            name: 'Blood Pressure',
            icon: '❤️',
            frequency: RoutineFrequency.weekly,
            isCompleted: date.weekday == 1,
            currentStreak: 5,
            bestStreak: 12),
        RoutineItem(
            id: 'recovery_day',
            name: 'Recovery Day',
            icon: '😴',
            frequency: RoutineFrequency.weekly,
            isCompleted: date.weekday == 7,
            currentStreak: 8,
            bestStreak: 20),
      ],
    );
  }

  List<MoodRecord> _mockMoodRecords(DateTime from, DateTime to) {
    final rng = Random(42);
    final records = <MoodRecord>[];
    var day = from;
    while (!day.isAfter(to)) {
      records.add(MoodRecord(
        date: day,
        mood: MoodLevel.values[2 + rng.nextInt(2)],
        anxietyScore: 2 + rng.nextInt(4),
        burnoutScore: 1 + rng.nextInt(3),
        mentalClarity: 5 + rng.nextInt(4),
        deepWorkHours: 2 + rng.nextDouble() * 4,
        screenTimeHours: 3 + rng.nextDouble() * 5,
        breathworkMinutes: rng.nextBool() ? 10 + rng.nextInt(10) : 0,
      ));
      day = day.add(const Duration(days: 1));
    }
    return records;
  }
}
