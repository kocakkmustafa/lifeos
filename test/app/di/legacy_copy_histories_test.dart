// The one rule of the protected copy of the old store (L2-045, LIFEOS-M18),
// tried with generated histories: a copy goes only when the person erased the
// record for good, or when their own deletion of exactly this record is the
// newest thing known about it and its undo time, counted from that deletion,
// is over. A record that is merely missing keeps its copy.
//
// Every kind of record lives through random steps (write, delete, undo, write
// again, lose, erase for good, copy, restart, pause) as several records on
// one day, of two accounts and the guest. After each step the copy is
// compared with the few lines of [_Known], which know the rule and nothing of
// the code. Real gate, real stores, real copy; invented data only. A failure
// prints its seed and its steps.

import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Value, Variable, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/account_rows_follow.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/app/di/legacy_hold_erasure_binding.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/guest_legacy_rows.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/data/repositories/lifestyle_gate_writer.dart';
import 'package:lifeos/data/repositories/streak_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_plan_gate_writer.dart';
import 'package:lifeos/data/repositories/write/body_record_writes.dart';
import 'package:lifeos/data/repositories/write/finance_saved_movement_store.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/data/repositories/write/person_card_writes.dart';
import 'package:lifeos/data/repositories/write/vitals_record_writes.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mood_replacement.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'legacy_copy_living.dart';

const _a = 'acct-a';
const _b = 'acct-b';
final _day = DateTime(2026, 12, 1, 9);

class _Reminders extends Fake implements RoutineNotificationService {
  @override
  Future<bool> cancel(String routineId) async => true;
  @override
  Future<void> rehydrateAll() async {}
}

Cell _cell(String id, String label) => Cell(
  id: id,
  family: CellFamily.event,
  domain: LifeDomain.life,
  kind: id.split(':').first,
  label: label,
  occurredAt: _day,
  recordedAt: _day,
  provenance: Provenance.userStated,
  data: const {'value': 3},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256));
  late Directory dir;
  late AppDatabase db;
  late BrainDatabase brain;
  late BrainPersistenceOwner open;
  late ProviderContainer container;

  /// A start of the app.
  Future<void> startApp() async {
    WriteGateRuntime.resetForTest();
    container.read(brainStoreProvider);
    await startWriteGateRuntime(db, diag: (_) {});
  }

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    SharedPreferences.setMockInitialValues({});
    WriteGateRuntime.resetForTest();
    dir = await Directory.systemTemp.createTemp('legacy_settled_');
    ScopeService.setCurrentUserId(null);
    BackupLifecycle.debugResetForTesting();
    FlutterSecureStorage.setMockInitialValues({'lifeos_device_id': 'fixture'});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    await EncryptionKeyManager.getOrGenerateKeyFromStorage();
    DeviceIdService.debugResetCacheForTesting();
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(dir.path, cipher: cipher);
    await HiveService.writeAppMeta({'schemaVersion': 1});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    brain = BrainDatabase(NativeDatabase.memory());
    open = BrainPersistenceOwner(brain, BrainStorageMode.encrypted, null);
    LegacyLiveValues.brain = () => open;
    container = ProviderContainer(
      overrides: [
        ...persistentBrainOverrides(brain, mode: BrainStorageMode.encrypted),
        appDatabaseProvider.overrideWithValue(db),
        routineNotificationServiceProvider.overrideWithValue(_Reminders()),
      ],
    );
    await startApp();
  });

  tearDown(() async {
    LegacyLiveValues.brain = null;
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

  Future<void> copy() async => LegacyCopier(
    db,
    moneyOf: legacyCopyMoney,
  ).run(await legacyCopySources(db, brain: () => open));

  Future<Map<String, String>> held() async => {
    for (final r
        in await db
            .customSelect(
              'SELECT owner_ref, source_ref, payload FROM legacy_holds',
            )
            .get())
      '${r.read<String>('owner_ref')} ${r.read<String>('source_ref')}': r
          .read<String>('payload'),
  };

  Future<void> use(String? user) async {
    ScopeService.setCurrentUserId(user);
    await container.read(accountRowsFollowProvider).run();
  }

  Future<void> pass(Duration by) => pastBy(db, by);

  var keys = 0;
  var written = 0;
  String key() => 'key-${keys++}';
  String owner() => RecordErasureHook.currentOwnerRef();
  String scope() => ScopeService.currentScope();

  Future<void> loseOf(String box, String id) async {
    final b = Hive.box<Map>(box);
    await b.deleteAll([
      for (final k in b.keys)
        if (k == '${scope()}::$id') k,
    ]);
  }

  Map<dynamic, dynamic>? inBox(String box, String id) =>
      Hive.box<Map>(box).get('${scope()}::$id');

  /// An entry of a list of the main box.
  Future<void> loseEntry(String list, String id) async {
    final box = Hive.box<dynamic>('lifeos');
    final k = '${scope()}::$list';
    await box.put(k, [
      for (final e in box.get(k) as List? ?? const [])
        if ((e as Map)['id'] != id) e,
    ]);
  }

  Map<dynamic, dynamic>? entryOf(String list, String id) => [
    for (final e
        in Hive.box<dynamic>('lifeos').get('${scope()}::$list') as List? ??
            const [])
      if ((e as Map)['id'] == id) e,
  ].firstOrNull;

  void ok(WriteResult? r) => expect(r?.ok, isTrue, reason: '${r?.error}');

  Future<void> body(String id, double? kg, {required bool there}) async => ok(
    await BodyRecordWrites().write(
      BodyRecordWrite(
        ownerRef: owner(),
        idempotencyKey: key(),
        op: kg == null
            ? WriteOp.delete
            : there
            ? WriteOp.update
            : WriteOp.create,
        recordId: id,
        source: WriteSource.ui,
        occurredAt: _day,
        metric: 'weight',
        value: kg,
        unit: 'kg',
        day: kg == null ? null : '2026-12-01',
      ),
    ),
  );

  Future<void> pulse(String id, double? bpm, {required bool there}) async => ok(
    await VitalsRecordWrites().write(
      VitalsRecordWrite(
        ownerRef: owner(),
        idempotencyKey: key(),
        op: bpm == null
            ? WriteOp.delete
            : there
            ? WriteOp.update
            : WriteOp.create,
        recordId: id,
        source: WriteSource.ui,
        occurredAt: _day,
        metric: kVitalsPulse,
        values: [?bpm],
        day: bpm == null ? null : '2026-12-01',
      ),
    ),
  );

  Future<Map<dynamic, dynamic>?> inHealthList(String list, String id) async {
    final l = (await BodyRecordHiveExecutor.readList(scope(), list))?['list'];
    return [
      for (final e in l as List? ?? const [])
        if ((e as Map)['id'] == id) e,
    ].firstOrNull;
  }

  Future<void> loseInHealthList(String list, String id) async {
    final l = (await BodyRecordHiveExecutor.readList(scope(), list))?['list'];
    if (l is! List) return;
    await HealthRecordsStore.store.put(scope(), list, {
      'list': [
        for (final e in l)
          if ((e as Map)['id'] != id) e,
      ],
    });
  }

  /// The stored id of a cell of the active person.
  Future<String?> cellId(String id, {String? of}) async {
    for (final r
        in await brain
            .customSelect(
              'SELECT * FROM cells WHERE id = ? OR id LIKE ?',
              variables: [
                Variable.withString(id),
                Variable.withString('%:$id'),
              ],
            )
            .get()) {
      if ('${r.data}'.contains('"${of ?? owner()}"')) {
        return r.read<String>('id');
      }
    }
    return null;
  }

  Future<void> loseCell(String id) async => brain.customStatement(
    'DELETE FROM cells WHERE id = ?',
    [await cellId(id)],
  );

  Future<Map<dynamic, dynamic>?> cellRow(String id) async =>
      switch (await cellId(id)) {
        null => null,
        final c =>
          (await brain
                  .customSelect(
                    'SELECT * FROM cells WHERE id = ?',
                    variables: [Variable.withString(c)],
                  )
                  .getSingle())
              .data,
      };

  Future<Map<String, Object?>?> rowOf(String table, String id) async =>
      (await db
              .customSelect(
                'SELECT * FROM $table WHERE id = ?',
                variables: [Variable.withString(id)],
              )
              .getSingleOrNull())
          ?.data;

  /// The app's own erasure of a saved record.
  Future<void> eraseAs(
    EraseKind kind,
    String id, {
    double? amount,
    DateTime? day,
  }) async {
    final out = await container
        .read(captureRecordEraserProvider)
        .erase(
          CaptureRecordSpec(
            kind: kind,
            day: day ?? DateTime(2026, 12),
            amount: amount,
            entryId: kind == EraseKind.mood ? null : id,
            ownerRef: owner(),
          ),
        );
    expect(out, CaptureEraseOutcome.erased);
  }

  /// What a store holds and how it is written. `mark`: the value as the copy
  /// holds it, unique per write.
  final kinds = <String, _Kind>{
    'a day entry': _Kind(
      write: (id, n, there) async => ok(
        await HealthEntryWrites().write(
          HealthEntryWrite(
            ownerRef: owner(),
            idempotencyKey: key(),
            op: there ? WriteOp.update : WriteOp.create,
            recordId: id,
            source: WriteSource.ui,
            occurredAt: _day,
            entry: {
              'id': id,
              'date': '2026-12-01T00:00:00.000',
              'module': 'health',
              'trackerType': 'steps',
              'value': 5.0,
              'unit': 'w$n.',
            },
          ),
        ),
      ),
      delete: (id) async => ok(
        await HealthEntryWrites().write(
          HealthEntryWrite(
            ownerRef: owner(),
            idempotencyKey: key(),
            op: WriteOp.delete,
            recordId: id,
            source: WriteSource.ui,
            occurredAt: _day,
          ),
        ),
      ),
      erase: (id) => eraseAs(EraseKind.entry, id),
      lose: (id) => loseOf('health_daily_entries', id),
      now: (id) async => inBox('health_daily_entries', id),
    ),
    'a tracker plan': _Kind(
      // A deleted one comes back only by its undo.
      closed: (id) => HiveService.readTombstoneInScope(scope(), id) != null,
      write: (id, n, there) => TrackerPlanGateWriter.write(id, {
        'id': id,
        'trackerId': 't-1',
        'title': 'w$n.',
      }, op: there ? WriteOp.update : WriteOp.create),
      delete: TrackerPlanGateWriter.delete,
      lose: (id) => loseOf('lifeos_category_plans', id),
      now: (id) async => inBox('lifeos_category_plans', id),
    ),
    'a tracker': _Kind(
      write: (id, n, there) => TrackerGateWriter.write(id, {
        'id': id,
        'name': 'w$n.',
      }, op: there ? WriteOp.update : WriteOp.create),
      lose: (id) => loseOf('lifeos_categories', id),
      now: (id) async => inBox('lifeos_categories', id),
    ),
    'a tracker entry': _Kind(
      write: (id, n, there) => TrackerEntryGateWriter.write(id, {
        'id': id,
        'trackerId': 't-1',
        'note': 'w$n.',
      }, op: there ? WriteOp.update : WriteOp.create),
      lose: (id) => loseOf('lifeos_category_entries', id),
      now: (id) async => inBox('lifeos_category_entries', id),
    ),
    'a lifestyle record': _Kind(
      write: (id, n, there) =>
          LifestyleGateWriter.write(id, {'id': id, 'name': 'w$n.'}),
      erase: LifestyleGateWriter.erase,
      lose: (id) => loseOf('lifeos_lifestyle', id),
      now: (id) async => inBox('lifeos_lifestyle', id),
    ),
    'a day of a streak': _Kind(
      write: (id, n, there) => StreakGateWriter.setDay(scope(), id, 'w$n.'),
      delete: (id) => StreakGateWriter.clearDay(scope(), id),
      lose: (id) => loseOf('streak_day_statuses', id),
      now: (id) async => inBox('streak_day_statuses', id),
    ),
    'a diary entry': _Kind(
      listed: true,
      write: (id, n, there) async => ok(
        there
            ? await JournalGateWriter.changeKeyed(
                scope(),
                id,
                idempotencyKey: key(),
                edit: (e) => {...e, 'text': 'w$n.'},
              )
            : await JournalGateWriter.addKeyed(scope(), {
                'id': id,
                'text': 'w$n.',
              }, idempotencyKey: key()),
      ),
      delete: (id) async => ok(
        await JournalGateWriter.changeKeyed(scope(), id, idempotencyKey: key()),
      ),
      erase: (id) => JournalGateWriter.erase(scope(), (e) => e['id'] == id),
      lose: (id) => loseEntry('journal_entries', id),
      now: (id) async => entryOf('journal_entries', id),
      // The journal names the list: that a write which is taken back had made
      // this entry is not known to the copy, which then stays.
      undoneCreationIsKnown: false,
    ),
    'a person': _Kind(
      listed: true,
      write: (id, n, there) async => ok(
        await PersonCardWrites().write(
          PersonCardWrite(
            ownerRef: owner(),
            idempotencyKey: key(),
            op: there ? WriteOp.update : WriteOp.create,
            cardId: id,
            source: WriteSource.ui,
            occurredAt: _day,
            card: {
              'id': id,
              'name': 'w$n.',
              'createdAt': '2026-12-01T09:00:00Z',
            },
            prior: there
                ? entryOf('people_cards_v1', id)!.cast<String, Object?>()
                : null,
          ),
        ),
      ),
      delete: (id) async => ok(
        await PersonCardWrites().write(
          PersonCardWrite(
            ownerRef: owner(),
            idempotencyKey: key(),
            op: WriteOp.delete,
            cardId: id,
            source: WriteSource.ui,
            occurredAt: _day,
            prior: entryOf('people_cards_v1', id)!.cast<String, Object?>(),
          ),
        ),
      ),
      erase: const PeopleStore().remove,
      lose: (id) => loseEntry('people_cards_v1', id),
      now: (id) async => entryOf('people_cards_v1', id),
    ),
    'a body value': _Kind(
      listed: true,
      mark: (n) => '${_number(n)}',
      write: (id, n, there) => body(id, _number(n), there: there),
      delete: (id) => body(id, null, there: true),
      lose: (id) => loseInHealthList(kBodyWeightList, id),
      now: (id) => inHealthList(kBodyWeightList, id),
    ),
    'a pulse': _Kind(
      listed: true,
      mark: (n) => '${_number(n)}',
      write: (id, n, there) => pulse(id, _number(n), there: there),
      delete: (id) => pulse(id, null, there: true),
      lose: (id) => loseInHealthList(kVitalsPulseList, id),
      now: (id) => inHealthList(kVitalsPulseList, id),
    ),
    'a cell of the memory': _Kind(
      id: (i) => 'mood:2026-12-${'$i'.padLeft(2, '0')}',
      write: (id, n, there) async => ok(
        await container
            .read(brainStoreProvider)
            .session
            .upsertCellKeyed(
              id,
              (_) => _cell(id, 'w$n.'),
              idempotencyKey: key(),
            ),
      ),
      delete: (id) async => ok(
        await container
            .read(brainStoreProvider)
            .session
            .removeCellKeyed(
              id,
              (_) => (allowed: true, before: null),
              idempotencyKey: key(),
            ),
      ),
      erase: (id) =>
          container.read(brainStoreProvider).session.repository.removeCell(id),
      lose: loseCell,
      now: cellRow,
      keyOf: (who, id) => cellId(id, of: who == null ? 'guest' : 'acct:$who'),
    ),
    'a mood that took the place of an earlier one': _Kind(
      stacks: true,
      id: (i) =>
          'mood:${DateTime.utc(2026, 1, i).toIso8601String().substring(0, 10)}',
      mark: (n) => '${_told(n).millisecondsSinceEpoch}',
      write: (id, n, there) async => ok(
        await container
            .read(brainStoreProvider)
            .session
            .upsertCellKeyed(
              id,
              (now) => Cell(
                id: id,
                family: CellFamily.event,
                domain: LifeDomain.life,
                kind: 'mood',
                label: 'Mood',
                occurredAt: _day,
                recordedAt: _told(n),
                provenance: Provenance.userStated,
                data: moodDataReplacing(now, {
                  'value': 3,
                  'source': 'quick_capture',
                }),
              ),
              idempotencyKey: key(),
            ),
      ),
      delete: (id) async => ok(
        await container
            .read(brainStoreProvider)
            .session
            .removeCellKeyed(
              id,
              (_) => (allowed: true, before: null),
              idempotencyKey: key(),
            ),
      ),
      erase: (id) => eraseAs(
        EraseKind.mood,
        id,
        amount: 3,
        day: DateTime.parse(id.substring(5)),
      ),
      lose: loseCell,
      now: cellRow,
      keyOf: (who, id) => cellId(id, of: who == null ? 'guest' : 'acct:$who'),
    ),
    'a money row': _Kind(
      marks: true,
      marksKeepWords: false,
      // Written past the gate: known to nobody until a copy meets it.
      gated: false,
      write: (id, n, there) async {
        if (await rowOf('finance_transactions', id) != null) {
          return db.customStatement(
            'UPDATE finance_transactions SET note = ?, deleted_at = NULL '
            'WHERE id = ?',
            ['w$n.', id],
          );
        }
        await db
            .into(db.financeTransactions)
            .insert(
              FinanceTransactionsCompanion.insert(
                id: id,
                date: '2026-12-01',
                type: 'income',
                category: 'Invented shop',
                amount: 12.5,
                note: Value('w$n.'),
                ownerRef: Value(owner()),
                createdAt: _day,
                updatedAt: _day,
              ),
            );
      },
      delete: (id) async => ok(
        await FinanceSavedMovementStore(db).remove(
          JournaledWriters.current!,
          ownerRef: owner(),
          key: key(),
          id: id,
        ),
      ),
      erase: (id) => eraseAs(EraseKind.income, id),
      lose: (id) => db.customStatement(
        'DELETE FROM finance_transactions WHERE id = ?',
        [id],
      ),
      now: (id) async => switch (await rowOf('finance_transactions', id)) {
        final row? when row['deleted_at'] == null => row,
        _ => null,
      },
    ),
    'a row that is only marked': _Kind(
      marks: true,
      // Written again it has no mark, and the mark is all that tells of it.
      write: (id, n, there) => db.customStatement(
        'INSERT INTO routines (id, owner_ref, module_type, name, frequency, '
        "created_at, updated_at) VALUES (?, ?, 'life', ?, 'daily', "
        "'2026-12-01T09:00:00.000Z', '2026-12-01T09:00:00.000Z') "
        'ON CONFLICT (id) DO UPDATE SET name = excluded.name, '
        'deleted_at = NULL',
        [id, owner(), 'w$n.'],
      ),
      delete: (id) => db.customStatement(
        'UPDATE routines SET deleted_at = ? WHERE id = ?',
        [DateTime.now().toUtc().toIso8601String(), id],
      ),
      lose: (id) =>
          db.customStatement('DELETE FROM routines WHERE id = ?', [id]),
      now: (id) async => switch (await rowOf('routines', id)) {
        final row? when row['deleted_at'] == null => row,
        _ => null,
      },
    ),
    'a sentence': _Kind(
      gated: false,
      write: (id, n, there) => db.customStatement(
        'INSERT INTO capture_candidates (id, owner_ref, kind, raw_text, '
        'source, confidence, fingerprint, created_at, confirmed_at) '
        "VALUES (?, ?, 'expense', ?, 'user_manual', 1.0, ?, 1, 1) "
        'ON CONFLICT (id) DO UPDATE SET raw_text = excluded.raw_text',
        [id, owner(), 'w$n.', id],
      ),
      erase: (id) => container
          .read(captureEraseStoresProvider)
          .removeCandidate(id, owner()),
      lose: (id) => db.customStatement(
        'DELETE FROM capture_candidates WHERE id = ?',
        [id],
      ),
      now: (id) => rowOf('capture_candidates', id),
    ),
  };

  for (final MapEntry(key: name, value: kind) in kinds.entries) {
    test('$name: whatever its history, the copy goes only by the rule', () async {
      final lost = <String>{};
      for (var seed = _from; seed < _from + _seeds; seed++) {
        final r = Random(seed * 7919 + name.length);
        final said = <String>[];
        // The guest's stays the guest's: the account was there first.
        await use(_a);
        await pass(const Duration(days: 1));
        final records = [
          for (final who in [_a, _b, null])
            for (var i = 1; i <= 2; i++)
              _Known(
                who,
                kind.id?.call(seed * 2 + i) ??
                    'r-$seed-$i${who == null ? '-g' : '-$who'}',
              ),
        ];
        Future<Map<dynamic, dynamic>?> now(_Known k) => kind.now(k.id);
        Future<void> take(_Known x) async {
          final key = await kind.keyOf?.call(x.who, x.id);
          if (key != x.heldKey) x.elsewhere.addAll(x.held ?? const []);
          x.heldKey = key;
          x.held = x.stands;
          x.heldMarked = false;
          x.deletedAt = null;
        }

        void over() {
          final end = DateTime.now().subtract(const Duration(days: 30));
          for (final x in records) {
            if (x.deletedAt?.isBefore(end) ?? false) {
              if (x.stands == null) x.held = null;
              x.deletedAt = x.marked = null;
            }
          }
        }

        // A start; once a day it gives what is held the value of now, unless
        // that record can still be changed back.
        Future<void> start() async {
          final last = await db
              .customSelect(
                "SELECT finished_at FROM legacy_copy_runs WHERE run_id = 'follow'",
              )
              .getSingleOrNull();
          final due =
              (await held()).isNotEmpty &&
              (last == null ||
                  DateTime.now().millisecondsSinceEpoch -
                          last.read<int>('finished_at') >=
                      const Duration(days: 1).inMilliseconds);
          await startApp();
          if (!due) return;
          final lists = (await held()).keys;
          final open = {
            for (final row
                in await db
                    .customSelect(
                      'SELECT record_id FROM write_journals '
                      'WHERE length(inverse_enc) > 0',
                    )
                    .get())
              ...recordIdsOfJournal(row.read<String>('record_id')),
          };
          for (final x in records) {
            // A list is followed as a whole, also with what was added to it.
            final there =
                x.held != null ||
                kind.listed && lists.any((k) => k.contains(_keyStart(x.who)));
            if (!there || x.stands == null) continue;
            if (!kind.listed && open.contains(x.id)) continue;
            final key = await kind.keyOf?.call(x.who, x.id);
            if (key == x.heldKey) await take(x);
          }
        }

        Future<int> lastRow() async =>
            (await db
                    .customSelect(
                      'SELECT COALESCE(MAX(rowid), 0) AS n FROM write_journals',
                    )
                    .getSingle())
                .read<int>('n');
        for (var step = 0; step < 22; step++) {
          final k = records[r.nextInt(records.length)];
          await use(k.who);
          final there = await now(k) != null;
          // Two moments are never one.
          await Future<void>.delayed(const Duration(milliseconds: 2));
          final before = await lastRow();
          final what = _Step.values[r.nextInt(_Step.values.length)];
          var settled = false;
          said.add('${what.name} ${k.id} of ${k.who}');
          switch (what) {
            case _Step.write || _Step.writeMore:
              if (kind.closed?.call(k.id) ?? false) break;
              final text = written++;
              await kind.write(k.id, text, there);
              final was = k.stands;
              k.texts.add(kind.mark(text));
              k.stands = [k.texts.last, if (kind.stacks) ...?was];
              if (kind.gated) k.deletedAt = null;
              k.last = (await lastRow()) > before ? await lastRow() : null;
              k.before = was;
              k.marked = null;
            case _Step.delete:
              if (!there || kind.delete == null) break;
              await kind.delete!(k.id);
              k.before = k.marked = k.stands;
              k.deletedAt = DateTime.now();
              k.stands = null;
              k.last = (await lastRow()) > before ? await lastRow() : null;
            case _Step.undo:
              final row = k.last;
              k.last = null;
              if (row == null || there != (k.stands != null)) break;
              final j = await db
                  .customSelect(
                    'SELECT journal_id FROM write_journals WHERE rowid = $row',
                  )
                  .getSingle();
              final u = await JournaledWriters.current!.undo(
                j.read<String>('journal_id'),
                ownerRef: owner(),
              );
              said.last += ' ${u.status.name}';
              if (u.status != UndoStatus.undone) break;
              final text = k.before;
              expect(await now(k) != null, text != null, reason: '$said');
              k.stands = text;
              k.marked = null;
              k.deletedAt = text == null && kind.undoneCreationIsKnown
                  ? DateTime.now()
                  : null;
            case _Step.lose:
              if (!there) break;
              await kind.lose(k.id);
              k.marked = null;
              k.stands = null;
              k.last = null;
            case _Step.erase:
              if (!there || kind.erase == null) break;
              // Cut before the copy, or before its undo data went too; the next
              // start finishes it, whoever is there.
              final cut = r.nextInt(3);
              if (cut > 0) {
                said.last += ' cut $cut';
                RecordErasureHook.copyHandler = (_, _) async =>
                    throw StateError('cut');
              }
              if (cut > 1) {
                RecordErasureHook.ownedHandler = (_, _) async =>
                    throw StateError('cut');
              }
              await kind.erase!(k.id);
              if (cut > 0) {
                if (r.nextBool()) await use(k.who == _a ? _b : _a);
                await start();
                settled = true;
              }
              final rest = kind.stacks && k.stands!.length > 1
                  ? k.stands!.sublist(1)
                  : null;
              k
                ..stands = rest
                ..held = k.held == null ? null : rest
                ..deletedAt = null
                ..last = null;
            case _Step.copy:
              await copy();
              for (final x in records) {
                if (x.stands != null) {
                  await take(x);
                } else if (kind.marks &&
                    x.marked != null &&
                    (x.held == null || x.heldMarked)) {
                  // What was held before the mark stays as it was.
                  x.held = kind.marksKeepWords ? x.marked : null;
                  x.heldMarked = true;
                }
              }
            case _Step.pause:
              final by = Duration(days: const [1, 13, 31][r.nextInt(3)]);
              said.last = 'pause ${by.inDays}';
              await pass(by);
              for (final x in records) {
                x.deletedAt = x.deletedAt?.subtract(by);
              }
              await start();
            case _Step.start:
              await start();
          }
          if (what == _Step.pause || what == _Step.start || settled) {
            over();
          }
          final all = (await held()).values.join('\n');
          for (final x in records) {
            for (final text in x.texts) {
              expect(
                all.contains(text),
                (x.held?.contains(text) ?? false) || x.elsewhere.contains(text),
                reason:
                    'seed $seed, ${x.id} "$text", held: ${x.held}\n'
                    '${said.join('\n')}',
              );
            }
          }
        }
        // All undo time over, every clean-up run: what the copy has and the
        // stores do not is what was lost, and nothing else.
        for (var n = 0; n < 2; n++) {
          const by = Duration(days: 31);
          await pass(by);
          for (final x in records) {
            x.deletedAt = x.deletedAt?.subtract(by);
          }
          await start();
          over();
        }
        for (final x in records) {
          if (x.stands == null) lost.addAll(x.held ?? const []);
          lost.addAll(x.elsewhere);
        }
        for (final MapEntry(:key, :value) in (await strayCopies(
          db,
          open,
        )).entries) {
          expect(
            lost.any(value.contains),
            isTrue,
            reason: 'seed $seed, $key $value\n${said.join('\n')}',
          );
        }
      }
    }, timeout: const Timeout(Duration(minutes: 20)));
  }
}

String _keyStart(String? who) => 's:${who ?? 'guest'}::';

/// When the mood [n] was told: what tells it apart.
DateTime _told(int n) => _day.add(Duration(hours: 1, seconds: n));

/// A possible weight and pulse; none is a part of another.
double _number(int n) => (500001 + 10 * n) / 10000;

const _from = int.fromEnvironment('HISTORIES_FROM');
const _seeds = int.fromEnvironment('HISTORIES', defaultValue: 5);

enum _Step { write, writeMore, delete, undo, lose, erase, copy, pause, start }

class _Kind {
  _Kind({
    required this.write,
    required this.lose,
    required this.now,
    this.delete,
    this.erase,
    this.id,
    this.mark = _words,
    this.closed,
    this.keyOf,
    this.stacks = false,
    this.listed = false,
    this.gated = true,
    this.marks = false,
    this.marksKeepWords = true,
    this.undoneCreationIsKnown = true,
  });

  static String _words(int n) => 'w$n.';

  final Future<void> Function(String id, int n, bool there) write;

  /// The key its store has it under, where that can change.
  final Future<String?> Function(String? who, String id)? keyOf;

  /// No write is taken for it now.
  final bool Function(String id)? closed;
  final Future<void> Function(String id)? delete;
  final Future<void> Function(String id)? erase;

  /// Gone without anybody asking for it.
  final Future<void> Function(String id) lose;
  final Future<Map<dynamic, dynamic>?> Function(String id) now;
  final String Function(int i)? id;
  final String Function(int n) mark;

  /// A new one keeps the one before in it, and its erasure brings that back.
  final bool stacks;

  /// One of several records in a list under one key.
  final bool listed;

  /// Its writes leave a row in the journal.
  final bool gated;

  /// A deleted one stays in its table with a mark, and is copied so.
  final bool marks;

  /// A money row loses its note with the mark.
  final bool marksKeepWords;
  final bool undoneCreationIsKnown;
}

/// What is known of one record, and what the copy must hold of it then.
class _Known {
  _Known(this.who, this.id);
  final String? who;
  final String id;

  final texts = <String>[];

  /// What the store has now, the newest first; null: nothing.
  List<String>? stands;

  /// The copy. Where it goes, all of the record's goes.
  List<String>? get held => _held;
  set held(List<String>? now) {
    _held = now;
    if (now == null) elsewhere.clear();
  }

  List<String>? _held;

  /// The key the copy has it under, and what it still has under another: a
  /// lost cell of a day that somebody else wrote since comes back under a
  /// key of its person.
  String? heldKey;
  final elsewhere = <String>[];

  /// The person's deletion, while nothing newer is known.
  DateTime? deletedAt;

  /// The journal row of the last step, and what its undo brings back.
  int? last;
  List<String>? before;

  /// What the row that is only marked still has.
  List<String>? marked;

  /// The copy took the row with its mark.
  bool heldMarked = false;
}
