import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/routine_health_sync.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/routine_brain_sync.dart';
import '../../helpers/health_value_gate_fake.dart';

/// A scripted [HealthPlatformService] so the routine-completion bridge can be
/// exercised end-to-end without a device. Only the read paths the sync touches
/// carry meaningful values.
class _FakeHealth implements HealthPlatformService {
  _FakeHealth({
    this.available = true,
    this.steps = 0,
    this.sleepMinutes = 0,
    this.workouts = const [],
  });

  final bool available;
  final int steps;
  final int sleepMinutes;
  final List<WorkoutRecord> workouts;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<int> fetchSteps(DateTime from, DateTime to) async => steps;

  @override
  Future<Map<String, int>> fetchSleepStages(DateTime date) async =>
      {'asleep': sleepMinutes};

  @override
  Future<List<WorkoutRecord>> fetchWorkouts(DateTime from, DateTime to) async =>
      workouts;

  @override
  Future<List<BiometricReading>> fetchBiometrics({
    required HealthDataType type,
    required DateTime from,
    required DateTime to,
  }) async =>
      const [];

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> requestPermissions(
    List<HealthDataType> types,
  ) async =>
      {for (final t in types) t: HealthPermissionStatus.authorized};

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> checkPermissions(
    List<HealthDataType> types,
  ) async =>
      {for (final t in types) t: HealthPermissionStatus.authorized};

  @override
  Future<List<DateTime>> fetchMenstruationDays(
    DateTime from,
    DateTime to,
  ) async =>
      const [];

  @override
  Future<bool> requestMenstruationPermission() async => false;
}

WorkoutRecord _oneWorkout() => WorkoutRecord(
      date: DateTime(2026, 5, 30),
      type: WorkoutType.cardio,
      durationMinutes: 30,
    );

void main() {
  late AppDatabase db;
  late RoutineRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = RoutineRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<bool> hasCompletion(String id) async {
    final logs = await repo.logsForRoutine(id);
    return logs.any((l) => l.completed);
  }

  test('steps routine auto-completes when the day target is met', () async {
    final id = await repo.createCustom(
      name: 'Günlük adım',
      moduleType: 'health',
      frequency: 'Her gün',
      metadata: {'healthSource': 'steps', 'stepTarget': 7000},
    );
    final sync = RoutineHealthSync(_FakeHealth(steps: 8200), repo);

    final completed = await sync.syncToday();

    expect(completed, 1);
    expect(await hasCompletion(id), isTrue);
  });

  test('steps routine is left alone below target', () async {
    final id = await repo.createCustom(
      name: 'Günlük adım',
      moduleType: 'health',
      frequency: 'Her gün',
      metadata: {'healthSource': 'steps', 'stepTarget': 7000},
    );
    final sync = RoutineHealthSync(_FakeHealth(steps: 3000), repo);

    expect(await sync.syncToday(), 0);
    expect(await hasCompletion(id), isFalse);
  });

  test('sleep + workout routines complete from their own signals', () async {
    final sleepId = await repo.createCustom(
      name: 'Uyku',
      moduleType: 'health',
      frequency: 'Her gün',
      metadata: {'healthSource': 'sleep', 'sleepMinTarget': 360},
    );
    final workoutId = await repo.createCustom(
      name: 'Antrenman',
      moduleType: 'health',
      frequency: 'Her gün',
      metadata: {'healthSource': 'workout'},
    );
    final sync = RoutineHealthSync(
      _FakeHealth(sleepMinutes: 430, workouts: [_oneWorkout()]),
      repo,
    );

    final completed = await sync.syncToday();

    expect(completed, 2);
    expect(await hasCompletion(sleepId), isTrue);
    expect(await hasCompletion(workoutId), isTrue);
  });

  test('sleep below target + no workout complete nothing', () async {
    final sleepId = await repo.createCustom(
      name: 'Uyku',
      moduleType: 'health',
      frequency: 'Her gün',
      metadata: {'healthSource': 'sleep', 'sleepMinTarget': 360},
    );
    final workoutId = await repo.createCustom(
      name: 'Antrenman',
      moduleType: 'health',
      frequency: 'Her gün',
      metadata: {'healthSource': 'workout'},
    );
    final sync = RoutineHealthSync(
      _FakeHealth(sleepMinutes: 200, workouts: const []),
      repo,
    );

    expect(await sync.syncToday(), 0);
    expect(await hasCompletion(sleepId), isFalse);
    expect(await hasCompletion(workoutId), isFalse);
  });

  test('routine without healthSource is ignored entirely', () async {
    final id = await repo.createCustom(
      name: 'Normal rutin',
      moduleType: 'life',
      frequency: 'Her gün',
    );
    final sync = RoutineHealthSync(_FakeHealth(steps: 99999), repo);

    expect(await sync.syncToday(), 0);
    expect(await hasCompletion(id), isFalse);
  });

  test('unavailable platform health is a safe no-op', () async {
    final id = await repo.createCustom(
      name: 'Adım',
      moduleType: 'health',
      frequency: 'Her gün',
      metadata: {'healthSource': 'steps'},
    );
    final sync = RoutineHealthSync(
      _FakeHealth(available: false, steps: 9999),
      repo,
    );

    expect(await sync.syncToday(), 0);
    expect(await hasCompletion(id), isFalse);
  });

  test('L2-173: what the health platform completed reaches the memory under '
      'the permission of the platform; a hand tick does not', () async {
    final id = await repo.createCustom(
      name: 'Günlük adım',
      moduleType: 'health',
      frequency: 'Her gün',
      metadata: {'healthSource': 'steps', 'stepTarget': 7000},
    );
    final session = BrainStore(
      repository: InMemoryBrainRepository(),
      index: InMemorySemanticIndex(),
      erase: () async {},
    ).session;
    final brain = RoutineBrainSync(
      brain: BrainService(repo: session.repository, index: session.index),
      lookupRoutine: repo.byId,
    );
    final gate = bindFakeHealthGate();
    await brain.ingestCompletion(routineId: id, date: DateTime(2026, 5, 29));
    expect(await session.repository.queryCells(), isEmpty);
    await RoutineHealthSync(
      _FakeHealth(steps: 8200),
      repo,
      brainSync: brain,
    ).syncToday();
    expect(await session.repository.queryCells(), hasLength(1));
    expect(gate.asked, isEmpty);
  });
}
