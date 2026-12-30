// L2-225: the undo data of records a guest made follows the records when they
// move to an account, and goes with that account. Real gate, real stores, the
// real moves and the real erase; invented data only.
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/account_rows_follow.dart';
import 'package:lifeos/app/di/guest_memory_move.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/guest_legacy_rows.dart';
import 'package:lifeos/core/storage/guest_memory_job.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/data/repositories/lifestyle_gate_writer.dart';
import 'package:lifeos/data/repositories/streak_gate_writer.dart';
import 'package:lifeos/data/repositories/write/body_record_writes.dart';
import 'package:lifeos/data/repositories/write/day_writes.dart';
import 'package:lifeos/data/repositories/write/education_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/person_card_writes.dart';
import 'package:lifeos/data/repositories/write/program_writes.dart';
import 'package:lifeos/data/repositories/write/vitals_record_writes.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

const _date = '2026-12-01';
const _mood = 'mood:$_date';
const _card = '0123456789abcdef0123456789abcdef';
final _now = DateTime(2026, 12, 1, 9);

class _Reminders extends Fake implements RoutineNotificationService {
  @override
  Future<bool> cancel(String routineId) async => true;
  @override
  Future<void> rehydrateAll() async {}
}

Cell _cell(String id, {int value = 3}) => Cell(
  id: id,
  family: CellFamily.event,
  domain: LifeDomain.life,
  kind: id.split(':').first,
  label: id,
  occurredAt: _now,
  recordedAt: _now,
  provenance: Provenance.userStated,
  data: {'value': value},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256));
  late Directory dir;
  late AppDatabase db;
  late BrainDatabase brain;
  late ProviderContainer container;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    WriteGateRuntime.resetForTest();
    dir = await Directory.systemTemp.createTemp('moved_records_');
    ScopeService.setCurrentUserId(null);
    BackupLifecycle.debugResetForTesting();
    FlutterSecureStorage.setMockInitialValues({'lifeos_device_id': 'fixture'});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    await EncryptionKeyManager.getOrGenerateKeyFromStorage();
    DeviceIdService.debugResetCacheForTesting();
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(dir.path, cipher: cipher);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    brain = BrainDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        ...persistentBrainOverrides(brain, mode: BrainStorageMode.encrypted),
        appDatabaseProvider.overrideWithValue(db),
        routineNotificationServiceProvider.overrideWithValue(_Reminders()),
      ],
    );
    container.read(brainStoreProvider);
    await startWriteGateRuntime(db, diag: (_) {});
    // The first start of the app, nobody signed in.
    await container.read(accountRowsFollowProvider).run();
  });

  tearDown(() async {
    container.dispose();
    WriteGateRuntime.resetForTest();
    await brain.close();
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    GuestLegacyRows.debugReset();
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    ScopeService.setCurrentUserId(null);
    await dir.delete(recursive: true);
  });

  /// Two moments never share a millisecond.
  Future<void> later() => Future<void>.delayed(const Duration(milliseconds: 5));

  Future<void> follow() => container.read(accountRowsFollowProvider).run();

  Future<void> use(String? user) async {
    await later();
    ScopeService.setCurrentUserId(user);
    await follow();
    await later();
  }

  Future<void> takeMemory(String user) async {
    expect(
      await container.read(guestMemoryMoveProvider).accept(user),
      GuestMemoryMoveResult.moved,
    );
    await later();
  }

  Future<void> eraseAccount(String user) async {
    ScopeService.setCurrentUserId(null);
    await container
        .read(accountDeletionServiceProvider)
        .purgeOwnerRecordsForTest('acct:$user');
  }

  Future<List<WriteJournalRow>> rows() => db.select(db.writeJournals).get();

  /// The kinds of the rows that still hold undo data.
  Future<Set<String>> undoKinds() async => {
    for (final r in await rows())
      if (r.inverseEnc.isNotEmpty) r.kind,
  };

  Future<Set<String>> undoIds() async => {
    for (final r in await rows())
      if (r.inverseEnc.isNotEmpty) r.journalId,
  };

  Future<void> putMood({int value = 3}) => container
      .read(brainStoreProvider)
      .session
      .repository
      .upsertCell(_cell(_mood, value: value));

  Future<void> putDays(OwnerAtWrite owner, {double score = 1}) async {
    final days = DayWrites(db);
    await days.upsertHealthDay(
      owner,
      _date,
      (saved) => HealthDailyLogsCompanion.insert(
        id: saved?.id ?? 'day-${owner.scope}',
        date: _date,
        caloriesConsumed: 0,
        protein: 0,
        carbs: 0,
        fats: 0,
        waterMl: 250,
        sleepHours: 0,
        workoutCompleted: false,
        cardioMinutes: 0,
        stretchCompleted: false,
        createdAt: _now,
        updatedAt: _now,
      ),
    );
    await days.upsertAlignment(owner, _date, score, _now);
  }

  Future<void> putJournal(String scope, String text) => JournalGateWriter.save(
    scope,
    (now) => [
      ...now,
      {'id': 'e-$text', 'content': text, 'date': _date},
    ],
  );

  Future<void> putWeight(
    String id, {
    double value = 70,
    WriteOp op = WriteOp.create,
  }) async {
    final r = await BodyRecordWrites().write(
      BodyRecordWrite(
        ownerRef: OwnerAtWrite.now().ownerRef,
        idempotencyKey: '$id-$op-$value-${ScopeService.currentScope()}',
        op: op,
        recordId: id,
        source: WriteSource.ui,
        occurredAt: _now,
        metric: 'weight',
        value: op == WriteOp.delete ? null : value,
        unit: 'kg',
        day: _date,
      ),
    );
    expect(r.ok, isTrue, reason: '${r.error}');
  }

  Future<void> putVitals(String id, String metric, List<double> values) async {
    final r = await VitalsRecordWrites().write(
      VitalsRecordWrite(
        ownerRef: OwnerAtWrite.now().ownerRef,
        idempotencyKey: '$id-$metric',
        op: WriteOp.create,
        recordId: id,
        source: WriteSource.ui,
        occurredAt: _now,
        metric: metric,
        values: values,
        day: _date,
      ),
    );
    expect(r.ok, isTrue, reason: '${r.error}');
  }

  /// One record of every kind that can move, through its own writer.
  Future<Set<String>> recordAsGuest() async {
    const guest = ScopeService.guestScope;
    final owner = OwnerAtWrite.now();
    expect(owner.scope, guest);
    await putMood();
    final session = container.read(brainStoreProvider).session;
    await session.index.put(_mood, [1, 0]);
    await session.repository.upsertCell(_cell('habit:1'));
    await session.repository.upsertEdge(
      const Edge(
        id: 'tmp:$_mood->habit:1',
        fromCellId: _mood,
        toCellId: 'habit:1',
        type: EdgeType.temporal,
        provenance: Provenance.deterministic,
      ),
    );
    await putJournal(guest, 'first');
    await StreakGateWriter.setDay(guest, _date, 'sick');
    final card = await PersonCardWrites().write(
      PersonCardWrite(
        ownerRef: owner.ownerRef,
        idempotencyKey: 'card-1',
        op: WriteOp.create,
        cardId: _card,
        source: WriteSource.ui,
        occurredAt: _now,
        card: const {'id': _card, 'name': 'Invented'},
      ),
    );
    expect(card.ok, isTrue, reason: '${card.error}');
    await putWeight('weight-1');
    await putVitals('pulse-1', kVitalsPulse, [60]);
    await putVitals('pressure-1', kVitalsPressure, [120, 80]);
    await putDays(owner);
    final days = DayWrites(db);
    await days.ensureDailyEntry(owner, _date, _now);
    expect(await days.closeDay(owner, _date, true, _now), isTrue);
    await db.customStatement('PRAGMA foreign_keys = OFF');
    await ProgramWrites(db).enroll(
      owner,
      'program-1',
      ProgramEnrollmentsCompanion.insert(
        id: 'run-1',
        programId: 'program-1',
        startDate: _date,
        ownerRef: Value(owner.rowOwner),
        createdAt: _now,
        updatedAt: _now,
      ),
    );
    final education = EducationWrites(db);
    await education.upsertCourse(
      owner,
      CoursesCompanion.insert(
        id: 'course-1',
        name: 'Invented',
        type: 'other',
        startDate: _date,
        ownerRef: Value(owner.rowOwner),
        createdAt: _now,
        updatedAt: _now,
      ),
    );
    await education.saveWeeklyPlan(owner, {'course-1': 60}, _now);
    await education.putEducationProfile(
      owner,
      EducationProfilesCompanion.insert(
        userId: 'local',
        primaryFocus: 'invented',
        weeklyTargetHours: 1,
        createdAt: _now,
        updatedAt: _now,
      ),
    );
    return undoKinds();
  }

  const kinds = {
    Kinds044.brainCell,
    Kinds044.brainEdge,
    Kinds044.brainVector,
    JournalGateWriter.kind,
    StreakGateWriter.kind,
    kPersonCardKind,
    kBodyRecordKind,
    kVitalsRecordKind,
    Kinds042.healthDay,
    Kinds044.dailyAlignment,
    Kinds044.dailyEntry,
    Kinds044.dailyStatus,
    Kinds042.programRuns,
    Kinds042.course,
    Kinds042.studyWeekPlan,
    Kinds042.educationProfile,
  };

  Future<int> movedAt(String user) async => GuestMemoryJob.read(
    HiveService.aiMemoryFactsBox()!,
    user,
  )!.at.millisecondsSinceEpoch;

  /// A row as a write of the guest leaves it.
  Future<void> row(
    String id, {
    required int ts,
    String kind = Kinds044.brainCell,
    String recordId = _mood,
    WriteOp op = WriteOp.update,
    String status = 'applied',
  }) => db
      .into(db.writeJournals)
      .insert(
        WriteJournalsCompanion.insert(
          journalId: id,
          ts: ts,
          source: 'ui',
          origin: 'confirmed',
          kind: kind,
          op: op.name,
          recordId: recordId,
          occurredAt: ts,
          status: status,
          stepCount: 1,
          schemaVersion: 1,
          inverseEnc: Uint8List.fromList([1, 2, 3]),
          ownerRef: const Value('guest'),
        ),
      );

  test('records of a guest that moved to an account: nothing of their undo '
      'data is left after that account is erased', () async {
    expect(await recordAsGuest(), kinds);
    await use('a');
    await takeMemory('a');
    await eraseAccount('a');
    expect(await undoKinds(), isEmpty);
  });

  test('it goes as soon as the records have moved', () async {
    await recordAsGuest();
    await use('a');
    expect(await undoKinds(), {
      Kinds044.brainCell,
      Kinds044.brainEdge,
      Kinds044.brainVector,
      kPersonCardKind,
    }, reason: 'the memory waits for the answer');
    await takeMemory('a');
    expect(await undoKinds(), isEmpty);
    expect((await rows()).map((r) => r.recordId).toSet(), {''});
  });

  test('a record the account deletes before it is erased itself', () async {
    await putMood();
    await use('a');
    await takeMemory('a');
    await container
        .read(brainStoreProvider)
        .session
        .repository
        .removeCell(_mood);
    await eraseAccount('a');
    expect(await undoKinds(), isEmpty);
  });

  test('a later guest with the same day: their undo data stays and works, '
      'also when they deleted the record', () async {
    await recordAsGuest();
    await use('a');
    await takeMemory('a');
    await use(null);
    expect(await undoIds(), isEmpty);
    const guest = ScopeService.guestScope;
    await putMood(value: 1);
    await putJournal(guest, 'later');
    await StreakGateWriter.setDay(guest, _date, 'resting');
    await StreakGateWriter.clearDay(guest, _date);
    await putDays(OwnerAtWrite.now(), score: 0.5);
    await putWeight('weight-2');
    await putVitals('pressure-2', kVitalsPressure, [121, 81]);
    final theirs = await undoIds();
    expect(theirs, hasLength(8));
    await use('b');
    await use('a');
    await use(null);
    await eraseAccount('a');
    expect(await undoIds(), theirs);

    final mood = (await rows()).singleWhere(
      (r) => r.kind == Kinds044.brainCell && r.inverseEnc.isNotEmpty,
    );
    final undone = await JournaledWriters.current!.undo(
      mood.journalId,
      ownerRef: 'guest',
    );
    expect(undone.status, UndoStatus.undone);
  });

  test('a mood the account already had: the guest keeps theirs, with its '
      'undo data', () async {
    await use('a');
    await putMood(value: 5);
    await use(null);
    await putMood(value: 1);
    await container
        .read(brainStoreProvider)
        .session
        .repository
        .upsertCell(_cell('habit:1'));
    await use('a');
    await takeMemory('a');
    await eraseAccount('a');
    final left = [
      for (final r in await rows())
        if (r.inverseEnc.isNotEmpty) (r.ownerRef, r.recordId),
    ];
    expect(left, [('guest', _mood)]);
  });

  test('a reading the account changed or deleted since: its undo data goes '
      'with the move and with the erase', () async {
    await putWeight('weight-1');
    await putWeight('weight-2');
    ScopeService.setCurrentUserId('a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    await putWeight('weight-1', op: WriteOp.delete);
    await putWeight('weight-2', value: 71, op: WriteOp.update);
    await eraseAccount('a');
    expect([
      for (final r in await rows())
        if (r.inverseEnc.isNotEmpty) r.ownerRef,
    ], isEmpty);
  });

  test('a reading the guest holds too, one they deleted, or a list that '
      'cannot be read: the guest keeps the undo data', () async {
    await putWeight('both');
    final box = HealthRecordsStore.store.openBox;
    final list = box.get('guest::$kBodyWeightList')!;
    await use('a');
    await box.put('guest::$kBodyWeightList', list);
    // Rows as they were before the move, so that the erase decides alone.
    await db.delete(db.writeJournals).go();
    final at = DateTime.now().millisecondsSinceEpoch;
    await row('both', ts: at, kind: kBodyRecordKind, recordId: 'both');
    await row('gone', ts: at, kind: kBodyRecordKind, recordId: 'gone');
    await eraseAccount('a');
    expect(await undoIds(), {'both', 'gone'});
    await box.put('guest::$kBodyWeightList', {'list': 'unreadable'});
    await eraseAccount('a');
    expect(await undoIds(), {'both', 'gone'});
    await box.delete('guest::$kBodyWeightList');
    await eraseAccount('a');
    expect(await undoIds(), {'gone'});
  });

  test('what never moves stays with the guest, also when the account has the '
      'same day', () async {
    await use('a');
    await LifestyleGateWriter.write('lf_$_date', {'v': 1});
    await use(null);
    await LifestyleGateWriter.write('lf_$_date', {'v': 2});
    await HiveService.deleteTrackerRecordInScope(
      'lifestyle',
      ScopeService.guestScope,
      'lf_$_date',
    );
    await use('a');
    await eraseAccount('a');
    expect(
      [
        for (final r in await rows())
          if (r.inverseEnc.isNotEmpty) r.ownerRef,
      ],
      ['guest'],
    );
  });

  group('rows left from an earlier move', () {
    setUp(() async {
      await putMood();
      await use('a');
      await takeMemory('a');
      expect(await undoIds(), isEmpty);
    });

    test('the next start takes them, by the time of the move', () async {
      await row('before', ts: await movedAt('a') - 1000);
      await follow();
      expect(await undoIds(), isEmpty);
    });

    test('the erase takes them', () async {
      await row('before', ts: await movedAt('a') - 1000);
      await eraseAccount('a');
      expect(await undoIds(), isEmpty);
    });

    test('a row from after the move stays', () async {
      await row('after', ts: await movedAt('a') + 1000);
      await follow();
      await eraseAccount('a');
      expect(await undoIds(), {'after'});
    });

    test('a record the guest changed before and after: it cannot be told, '
        'both stay', () async {
      final at = await movedAt('a');
      await row('before', ts: at - 1000);
      await row('after', ts: at + 1000);
      await eraseAccount('a');
      expect(await undoIds(), {'before', 'after'});
    });

    test('a record the guest had deleted did not move: it stays', () async {
      final at = await movedAt('a');
      await row('made', ts: at - 2000);
      await row('deleted', ts: at - 1000, op: WriteOp.delete);
      await eraseAccount('a');
      expect(await undoIds(), {'made', 'deleted'});
    });

    test('a write still under way is left alone until the erase', () async {
      await row('open', ts: await movedAt('a') - 1000, status: 'intent');
      await follow();
      expect(await undoIds(), {'open'});
      await eraseAccount('a');
      expect(await undoIds(), isEmpty);
    });

    test('an erase that is repeated finds nothing more', () async {
      await row('before', ts: await movedAt('a') - 1000);
      await eraseAccount('a');
      await eraseAccount('a');
      expect(await undoIds(), isEmpty);
    });
  });
}
