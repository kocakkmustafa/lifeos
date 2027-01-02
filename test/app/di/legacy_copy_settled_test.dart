// What has to hold before the copy of the old store may be switched on
// (L2-045, LIFEOS-M18): a deletion whose undo time is over, a money row that
// is only marked, an erasure that was cut, the deletion of a whole account,
// the sentence sweep and an old-form diary. Real gate, real boxes, the real
// moves and the real copy; two accounts and a guest; invented data only.

import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/account_rows_follow.dart';
import 'package:lifeos/app/di/guest_memory_move.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/app/di/legacy_hold_erasure_binding.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/guest_legacy_rows.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/storage/today_focus_box.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/drift_pending_draft_store.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/data/repositories/lifestyle_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_plan_gate_writer.dart';
import 'package:lifeos/data/repositories/write/finance_saved_movement_store.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/pending_draft_store.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/capture/surface_key.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mood_replacement.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/capture_sentences.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'legacy_copy_living.dart';

typedef _Do = Future<Object?> Function();

const _a = 'acct-a';
const _b = 'acct-b';
const _ownerA = 'acct:$_a';
const _ownerB = 'acct:$_b';
final _day = DateTime(2026, 12, 1, 9);

class _Reminders extends Fake implements RoutineNotificationService {
  @override
  Future<bool> cancel(String routineId) async => true;
  @override
  Future<void> rehydrateAll() async {}
}

/// What [then] does falls between the first read of a page and its write.
class _AfterRead implements LegacyCopySource {
  _AfterRead(this._s, this._then);
  final LegacyCopySource _s;
  Future<void> Function()? _then;
  @override
  String get store => _s.store;
  @override
  String get name => _s.name;
  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) async {
    final page = await _s.read(after: after, limit: limit);
    final then = _then;
    _then = null;
    if (then != null) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await then();
    }
    return page;
  }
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

  /// A start of the app, [later] than now.
  Future<void> start([Duration later = Duration.zero]) async {
    WriteGateRuntime.resetForTest();
    BrainStore.bound = container.read(brainStoreProvider);
    await startWriteGateRuntime(
      db,
      diag: (_) {},
      clock: () => DateTime.now().add(later),
    );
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
    await start();
  });

  tearDown(() async {
    LegacyLiveValues.brain = null;
    BrainStore.bound = null;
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

  Future<List<String>> carrying(String words) async => [
    for (final e in (await held()).entries)
      if (e.value.contains(words)) e.key,
  ];

  Future<void> use(String? user) async {
    ScopeService.setCurrentUserId(user);
    await container.read(accountRowsFollowProvider).run();
  }

  /// A day entry of the active person, written or ([note] null) deleted the
  /// ordinary way.
  var writes = 0;
  Future<void> entry(String id, String? note) async {
    final r = await HealthEntryWrites().write(
      HealthEntryWrite(
        ownerRef: RecordErasureHook.currentOwnerRef(),
        idempotencyKey: 'entry-${writes++}',
        op: note == null ? WriteOp.delete : WriteOp.create,
        recordId: id,
        source: WriteSource.ui,
        occurredAt: _day,
        entry: note == null ? null : {'id': id, 'note': note},
      ),
    );
    expect(r.ok, isTrue, reason: '${r.error}');
  }

  /// A plan never moves from the guest to an account.
  Future<void> plan(String id, String title) => HiveService.writeTrackerPlan(
    id,
    {'id': id, 'trackerId': 't-1', 'title': title},
  );

  Map<String, Object?>? stored(String id) => Hive.box<Map>(
    'health_daily_entries',
  ).get('$_a::$id')?.cast<String, Object?>();

  Future<String> lastDelete(String id) async =>
      (await db.select(db.writeJournals).get())
          .lastWhere((r) => r.recordId == id && r.op == 'delete')
          .journalId;

  const month = Duration(days: 31);

  Future<void> money(String id, String owner, String note) => db
      .into(db.financeTransactions)
      .insert(
        FinanceTransactionsCompanion.insert(
          id: id,
          date: '2026-12-01',
          type: 'expense',
          category: 'Invented shop $note',
          amount: 12.5,
          note: Value(note),
          ownerRef: Value(owner),
          createdAt: _day,
          updatedAt: _day,
        ),
      );

  group('1. deleted the ordinary way', () {
    test('the copy stays while the deletion can be undone and goes when the '
        'undo time is over; the other account keeps its own', () async {
      await use(_b);
      await entry('e-1', 'Words of b');
      await use(_a);
      await entry('e-1', 'Words of a');
      await entry('e-2', 'Standing words');
      await copy();
      final before = await held();
      await entry('e-1', null);
      await start(const Duration(days: 29));
      expect(await held(), before);
      await start(month);
      expect(await carrying('Words of a'), isEmpty);
      expect(await carrying('Words of b'), hasLength(1));
      expect(await carrying('Standing words'), hasLength(1));
    });

    test('deleted while a copy run holds the page it was read on: the copy '
        'goes with the undo time all the same', () async {
      await use(_a);
      await entry('e-1', 'Words of a');
      await entry('e-2', 'Standing words');
      final sources = await legacyCopySources(db, brain: () => open);
      await LegacyCopier(db, moneyOf: legacyCopyMoney).run([
        for (final s in sources)
          s.name == 'health_daily_entries'
              ? _AfterRead(s, () => entry('e-1', null))
              : s,
      ]);
      expect(stored('e-1'), isNull);
      await start(const Duration(days: 29));
      expect(await carrying('Words of a'), hasLength(1));
      await start(month);
      expect(await carrying('Words of a'), isEmpty);
      expect(await carrying('Standing words'), hasLength(1));
    });

    test('undone within its time the record is back exactly and its copy '
        'stays', () async {
      await use(_a);
      await entry('e-1', 'Words of a');
      await copy();
      final before = await held();
      final record = stored('e-1');
      expect(record, isNotNull);
      await entry('e-1', null);
      expect(stored('e-1'), isNull);
      final r = await JournaledWriters.current!.undo(
        await lastDelete('e-1'),
        ownerRef: _ownerA,
      );
      expect(r.status, UndoStatus.undone);
      expect(stored('e-1'), record);
      await start(month);
      expect(await held(), before);
    });

    test('written and deleted again: the copy waits for the last '
        'deletion', () async {
      await use(_a);
      await entry('e-1', 'Words of a');
      await copy();
      await entry('e-1', null);
      final first = await lastDelete('e-1');
      await db.customStatement('UPDATE write_journals SET ts = ts - ?', [
        const Duration(days: 20).inMilliseconds,
      ]);
      await entry('e-1', 'Words of a');
      await entry('e-1', null);
      expect(await lastDelete('e-1'), isNot(first));
      await start(const Duration(days: 15));
      expect(await carrying('Words of a'), isNotEmpty);
      await start(month);
      expect(await carrying('Words of a'), isEmpty);
    });

    test('a guest\'s own deletion', () async {
      await plan('p-1', 'Words of the guest');
      await copy();
      await TrackerPlanGateWriter.delete('p-1');
      await use(_a);
      expect(await carrying('Words of the guest'), hasLength(1));
      await start(month);
      expect(await carrying('Words of the guest'), isEmpty);
    });

    test('the words a record was told in go with it', () async {
      await use(_a);
      final id = surfaceKey(_ownerA, 'told-1');
      await entry(id, 'Words of a');
      for (final (row, ref) in [('s-1', 'told-1'), ('s-2', 'told-2')]) {
        await db.customStatement(
          'INSERT INTO capture_candidates (id, owner_ref, kind, raw_text, '
          'source, confidence, fingerprint, created_at, confirmed_at, '
          "source_ref) VALUES (?, ?, 'water', ?, 'user_manual', 1.0, ?, 1, 1, "
          '?)',
          [row, _ownerA, 'Sentence $ref', row, ref],
        );
      }
      await copy();
      await entry(id, null);
      await CaptureSentences(db).takeAfterDelete(_ownerA, id);
      await start(const Duration(days: 29));
      expect(await carrying('Sentence told-1'), hasLength(1));
      await start(month);
      expect(await carrying('Sentence told-1'), isEmpty);
      expect(await carrying('Sentence told-2'), hasLength(1));
    });

    test('a row another table only marks waits for the write that marked '
        'it, also when that names another record', () async {
      await use(_a);
      for (final id in ['r-1', 'r-2']) {
        await db.customStatement(
          'INSERT INTO routines (id, owner_ref, module_type, name, frequency, '
          "created_at, updated_at) VALUES (?, ?, 'life', ?, 'daily', "
          "'2026-12-01T09:00:00.000Z', '2026-12-01T09:00:00.000Z')",
          [id, _ownerA, 'Routine $id'],
        );
      }
      await copy();
      final now = DateTime.now();
      await db.customStatement(
        "UPDATE routines SET deleted_at = ? WHERE id = 'r-1'",
        [now.toUtc().toIso8601String()],
      );
      await db.customStatement(
        'INSERT INTO write_journals (journal_id, ts, source, origin, kind, '
        'op, record_id, occurred_at, status, step_count, schema_version, '
        "inverse_enc, owner_ref) VALUES ('j-x', ?, 'ui', 'manual', "
        "'parent', 'delete', 'p-1', 1, 'applied', 1, 1, x'01', ?)",
        [now.millisecondsSinceEpoch, _ownerA],
      );
      await start(const Duration(days: 29));
      await copy();
      expect(await carrying('Routine r-1'), hasLength(1));
      await start(month);
      await copy();
      expect(await carrying('Routine r-1'), isEmpty);
      expect(await carrying('Routine r-2'), hasLength(1));
    });

    test('the later mood of a day: its words go, the earlier mood stays as it '
        'stands', () async {
      await use(_a);
      final repo = container.read(brainStoreProvider).session.repository;
      await repo.upsertCell(
        _cell('mood:2026-12-01', 'Mood').copyWith(
          data: moodDataReplacing(
            _cell(
              'mood:2026-12-01',
              'Mood',
            ).copyWith(data: {'value': 2, 'note': 'Earlier words'}),
            {'value': 5, 'source': 'quick_capture', 'note': 'Later words'},
          ),
        ),
      );
      await copy();
      final change = container.read(savedMoodChangeProvider);
      final a = await change.delete((await change.on('2026-12-01'))!);
      expect(a.change, RecordChange.done);
      await start(const Duration(days: 29));
      expect(await carrying('Later words'), hasLength(1));
      await start(month);
      expect(await carrying('Later words'), isEmpty);
      expect(await carrying('Earlier words'), hasLength(1));
      expect(await strayCopies(db, open), isEmpty);
    });

    test('one of two waters: the sum of the day follows without a new '
        'copy', () async {
      await use(_a);
      for (final (id, value) in [('e-1', 200.0), ('e-2', 777.0)]) {
        await Hive.box<Map>('health_daily_entries').put('$_a::$id', {
          'id': id,
          'date': '2026-12-01T00:00:00.000',
          'module': 'health',
          'trackerType': TrackerTypes.hydrationMl,
          'value': value,
          'source': 'quick_capture',
          'createdAt': '2026-12-01T09:00:00.000',
        });
      }
      await container
          .read(brainStoreProvider)
          .session
          .repository
          .upsertCell(
            _cell(
              'water:2026-12-01',
              'Water',
            ).copyWith(data: {'value': 977.0, 'source': 'quick_capture'}),
          );
      await copy();
      final two =
          (await container
                  .read(captureEraseStoresProvider)
                  .healthEntries(DateTime(2026, 12)))
              .firstWhere((e) => e.id == 'e-2');
      final a = await container.read(savedDayEntryChangeProvider).delete(two);
      expect(a.change, RecordChange.done);
      await start(month);
      expect(await carrying('777'), isEmpty);
      expect(await carrying('977'), isEmpty);
      expect(await strayCopies(db, open), isEmpty);
    });

    // Stores that delete without the journal: (write, the person's deletion,
    // a value that is only missing).
    final past = <String, (_Do, _Do, _Do)>{
      'a habit': (
        () => OwnedRecordStores.habits.put(_a, 'h-1', {'name': 'Own words'}),
        () => OwnedRecordStores.habits.remove(_a, 'h-1'),
        () => OwnedRecordStores.habits.openBox.delete('$_a::h-1'),
      ),
      'a list of the personal box': (
        () => PersonalMetaBox.write({
          'weekly_goals': [
            {'id': 'g-1', 'title': 'Own words'},
          ],
        }),
        () => PersonalMetaBox.remove('weekly_goals'),
        () => PersonalMetaBox.store.openBox.delete('$_a::weekly_goals'),
      ),
      'the areas of the day': (
        () => TodayFocusBox.write(['Own words']),
        () => TodayFocusBox.write([]),
        () => Hive.box<dynamic>(TodayFocusBox.boxName).delete(_a),
      ),
      'a money rule': (
        () => HiveService.financeRulesBox()!.put('f-1', {
          'id': 'f-1',
          'name': 'Own words',
          '_financeOwnerV1': _ownerA,
        }),
        () => FinanceRulesService().delete('f-1'),
        () => HiveService.financeRulesBox()!.delete('f-1'),
      ),
      'the notes the chat keeps for later': (
        () => ChatPendingStore().save([
          ChatPendingNote(id: 'n-1', text: 'Own words', createdAt: _day),
        ]),
        () => ChatPendingStore().save([]),
        () => HiveService.writeSecureSetting(ChatPendingStore().key, null),
      ),
      'a draft of the chat': (
        () => DriftPendingDraftStore(db).save(
          PendingDraftRecord(
            id: 'd-1',
            sourceText: 'Own words',
            candidate: parseCaptureCandidates(
              '300 ml su içtim',
              now: _day,
            ).single,
            defaultDay: _day,
          ),
          ownerRef: _ownerA,
        ),
        () => DriftPendingDraftStore(db).remove('d-1', ownerRef: _ownerA),
        () => db.customStatement('DELETE FROM pending_capture_drafts'),
      ),
    };
    for (final MapEntry(key: name, value: (write, delete, lose))
        in past.entries) {
      test('$name, whose store keeps no journal: gone with the undo time, '
          'kept when written again or only missing', () async {
        await OwnedRecordStores.habits.open();
        await use(_a);
        await write();
        await copy();
        expect(await carrying('Own words'), hasLength(1));
        await delete();
        await write();
        await start(month);
        expect(await carrying('Own words'), hasLength(1));
        await lose();
        await start(month * 2);
        expect(await carrying('Own words'), hasLength(1));
        await write();
        await delete();
        await start(const Duration(days: 29));
        expect(await carrying('Own words'), hasLength(1));
        await start(month);
        expect(await carrying('Own words'), isEmpty);
      });
    }

    test('a diary only written to, and lost since, keeps its copy', () async {
      await use(_a);
      for (final n in ['one', 'two']) {
        await JournalGateWriter.addKeyed(_a, {
          'id': 'j-$n',
          'text': 'Diary $n',
        }, idempotencyKey: n);
      }
      await copy();
      await Hive.box<dynamic>('lifeos').delete('$_a::journal_entries');
      await start(month);
      expect(await carrying('Diary one'), hasLength(1));
      expect(await carrying('Diary two'), hasLength(1));
    });

    test('a diary entry taken out leaves after its undo time, also when the '
        'whole list was lost; the others and the other account stay', () async {
      for (final s in [_b, _a]) {
        await use(s);
        for (final n in ['one', 'two']) {
          await JournalGateWriter.addKeyed(s, {
            'id': 'j-$n',
            'text': 'Diary $n of $s',
          }, idempotencyKey: '$s$n');
        }
      }
      await copy();
      await JournalGateWriter.changeKeyed(_a, 'j-one', idempotencyKey: 'del');
      await Hive.box<dynamic>('lifeos').delete('$_a::journal_entries');
      await start(const Duration(days: 29));
      expect(await carrying('Diary one of $_a'), hasLength(1));
      await start(month);
      expect(await carrying('Diary one of $_a'), isEmpty);
      expect(await carrying('Diary two of $_a'), hasLength(1));
      expect(await carrying('Diary one of $_b'), hasLength(1));
    });

    test('deleted, written again, then lost: the copy stays', () async {
      await use(_a);
      await entry('e-1', 'Words of a');
      await entry('e-1', null);
      await entry('e-1', 'Words again');
      await copy();
      await Hive.box<Map>('health_daily_entries').clear();
      await start(month);
      expect(await carrying('Words again'), hasLength(1));
    });

    test('a record that is merely missing keeps its copy', () async {
      await use(_a);
      await entry('e-1', 'Words of a');
      await copy();
      await Hive.box<Map>('health_daily_entries').clear();
      await start(month);
      expect(await carrying('Words of a'), hasLength(1));
    });
  });

  group('2. a money row that is only marked', () {
    Future<String> remove(String id, String owner) async {
      final r = await FinanceSavedMovementStore(db).remove(
        JournaledWriters.current!,
        ownerRef: owner,
        key: 'delete-$id',
        id: id,
      );
      expect(r.ok, isTrue);
      return r.journalId!;
    }

    test('leaves the copy when its undo time is over, and the next copy does '
        'not take it again', () async {
      await use(_a);
      await money('m-1', _ownerA, 'one');
      await money('m-2', _ownerA, 'two');
      await money('m-3', _ownerB, 'three');
      await copy();
      await remove('m-1', _ownerA);
      await start(const Duration(days: 29));
      expect(await carrying('shop one'), hasLength(1));
      await copy();
      // The mark empties the note of the row, not of the copy.
      expect(await carrying('"one"'), hasLength(1));
      expect(await carrying('shop one'), hasLength(1));
      await start(month);
      expect(await carrying('shop one'), isEmpty);
      final r = await LegacyCopier(
        db,
        moneyOf: legacyCopyMoney,
      ).run(await legacyCopySources(db, brain: () => open));
      expect(r.equal, isTrue);
      expect(await carrying('shop one'), isEmpty);
      expect(await carrying('shop two'), hasLength(1));
      expect(await carrying('shop three'), hasLength(1));
    });

    test('undone within its time it is back exactly, and held', () async {
      await use(_a);
      await money('m-1', _ownerA, 'one');
      await copy();
      final before = await held();
      final row = await db.select(db.financeTransactions).getSingle();
      final r = await JournaledWriters.current!.undo(
        await remove('m-1', _ownerA),
        ownerRef: _ownerA,
      );
      expect(r.status, UndoStatus.undone);
      expect(await db.select(db.financeTransactions).getSingle(), row);
      await start(month);
      await copy();
      expect(await held(), before);
    });

    test('erased for good it leaves at once', () async {
      await use(_a);
      await money('m-1', _ownerA, 'one');
      await copy();
      await remove('m-1', _ownerA);
      await RecordErasureHook.erased('m-1');
      expect(await carrying('shop one'), isEmpty);
      await copy();
      expect(await carrying('shop one'), isEmpty);
    });
  });

  group('3. an erasure cut between the record and the copy', () {
    /// Runs [erase] and stops short of the copy; [trace]: also before the
    /// undo data went.
    Future<void> cut(Future<void> Function() erase, {required bool trace}) {
      if (trace) {
        RecordErasureHook.ownedHandler = (_, _) async =>
            throw StateError('cut');
      }
      RecordErasureHook.copyHandler = (_, _) async => throw StateError('cut');
      return erase();
    }

    /// Writes the record 'Gone words' and one that stays; answers its erasure.
    final kinds = <String, Future<Future<void> Function()> Function()>{
      'a lifestyle record': () async {
        await LifestyleGateWriter.write('w-1', {
          'id': 'w-1',
          'n': 'Gone words',
        });
        await LifestyleGateWriter.write('w-2', {
          'id': 'w-2',
          'n': 'Kept words',
        });
        return () => LifestyleGateWriter.erase('w-1');
      },
      'a journal entry': () async {
        await putJournalListInScope(_a, [
          {'id': 'j-1', 'text': 'Gone words'},
          {'id': 'j-2', 'text': 'Kept words'},
        ]);
        return () => JournalGateWriter.erase(_a, (e) => e['id'] == 'j-1');
      },
      'a person': () async {
        await Hive.box<dynamic>('lifeos').put(PeopleCardKeys.keyOf(_a), [
          for (final (id, name) in [
            ('c-1', 'Gone words'),
            ('c-2', 'Kept words'),
          ])
            {'id': id, 'name': name, 'createdAt': '2026-12-01T09:00:00Z'},
        ]);
        return () => const PeopleStore().remove('c-1');
      },
      'a brain cell and its relation': () async {
        final repo = container.read(brainStoreProvider).session.repository;
        await repo.upsertCell(_cell('mood:2026-12-01', 'Gone words'));
        await repo.upsertCell(_cell('mood:2026-12-02', 'Kept words'));
        await repo.upsertEdge(
          Edge(
            id: 'edge-1',
            fromCellId: 'mood:2026-12-01',
            toCellId: 'mood:2026-12-02',
            type: EdgeType.values.first,
            provenance: Provenance.userStated,
            validFrom: _day,
          ),
        );
        return () => repo.removeCell('mood:2026-12-01');
      },
      'the sentence of a record': () async {
        for (final (id, words) in [
          ('s-1', 'Gone words'),
          ('s-2', 'Kept words'),
        ]) {
          await db.customStatement(
            'INSERT INTO capture_candidates (id, owner_ref, kind, raw_text, '
            'source, confidence, fingerprint, created_at, confirmed_at) '
            "VALUES (?, ?, 'expense', ?, 'user_manual', 1.0, ?, 1, 1)",
            [id, _ownerA, words, id],
          );
        }
        return () => container
            .read(captureEraseStoresProvider)
            .removeCandidate('s-1', _ownerA);
      },
      'a memory fact whose time is over': () async {
        final facts = container.read(memoryFactsServiceProvider);
        final fact = await facts.add(content: 'Gone words');
        await facts.add(content: 'Kept words');
        final box = HiveService.aiMemoryFactsBox()!;
        final key = box.keys.singleWhere((k) => '$k'.contains(fact.id));
        await box.put(key, {
          ...box.get(key)!,
          'deleted': true,
          'deletedAt': DateTime.now()
              .subtract(const Duration(days: 60))
              .toIso8601String(),
        });
        return () => facts.purgeExpiredDeletions();
      },
      'a derived fact that only leaves its mark': () async {
        final facts = container.read(memoryFactsServiceProvider);
        final fact = await facts.add(content: 'Gone words');
        await facts.add(content: 'Kept words');
        final box = HiveService.aiMemoryFactsBox()!;
        final key = box.keys.singleWhere((k) => '$k'.contains(fact.id));
        await box.put(key, {
          ...box.get(key)!,
          'derivedKey': 'rest|mood',
          'deleted': true,
          'deletedAt': DateTime.now()
              .subtract(const Duration(days: 60))
              .toIso8601String(),
        });
        return () => facts.purgeExpiredDeletions();
      },
      'the later mood of a day': () async {
        await container
            .read(brainStoreProvider)
            .session
            .repository
            .upsertCell(
              _cell('mood:2026-12-01', 'Mood').copyWith(
                data: moodDataReplacing(
                  _cell(
                    'mood:2026-12-01',
                    'Mood',
                  ).copyWith(data: {'value': 2, 'said': 'Kept words'}),
                  {'value': 5, 'source': 'quick_capture', 'said': 'Gone words'},
                ),
              ),
            );
        return () => container
            .read(captureRecordEraserProvider)
            .erase(
              CaptureRecordSpec(
                kind: EraseKind.mood,
                day: DateTime(2026, 12),
                amount: 5,
                ownerRef: _ownerA,
              ),
            );
      },
    };

    for (final MapEntry(key: name, value: make) in kinds.entries) {
      for (final trace in [true, false]) {
        test('$name, cut ${trace ? 'right after the record' : 'after its undo '
                      'data'}: the next start finishes it, also for somebody '
            'else', () async {
          await use(_a);
          final erase = await make();
          await copy();
          expect(await carrying('Gone words'), hasLength(1));
          final edges = (await held()).keys.where((k) => k.contains('edge'));
          await cut(erase, trace: trace);
          expect(await carrying('Gone words'), hasLength(1));
          ScopeService.setCurrentUserId(_b);
          await start();
          expect(await carrying('Gone words'), isEmpty);
          expect(await carrying('Kept words'), hasLength(1));
          if (edges.isNotEmpty) {
            expect(
              (await held()).keys.where((k) => k.contains('edge')),
              isEmpty,
            );
          }
        });
      }
    }

    Future<int> owed() async =>
        (await db
                .customSelect(
                  "SELECT id FROM legacy_copy_runs WHERE run_id = 'erasure'",
                )
                .get())
            .length;

    test(
      'cut before the record went: it stands, and so does its copy',
      () async {
        await use(_a);
        await entry('e-1', 'Kept words');
        await copy();
        final before = await held();
        await RecordErasureHook.erasing(['e-1']);
        expect(await owed(), 1);
        await start();
        expect(await held(), before);
        expect(await owed(), 0);
      },
    );

    test('an erasure that did not happen, then an ordinary deletion: the copy '
        'waits for the undo time', () async {
      await use(_a);
      await entry('e-1', 'Words of a');
      await copy();
      await RecordErasureHook.erasing(['e-1']);
      await entry('e-1', null);
      await start(const Duration(days: 29));
      expect(await carrying('Words of a'), hasLength(1));
      await start(month);
      expect(await carrying('Words of a'), isEmpty);
    });

    test('the later mood of a day erased, then the earlier one deleted the '
        'ordinary way: the copy waits for the undo time', () async {
      await use(_a);
      final session = container.read(brainStoreProvider).session;
      await session.repository.upsertCell(
        _cell('mood:2026-12-01', 'Mood words').copyWith(
          data: {
            'value': 5,
            'source': 'quick_capture',
            'replaced': {
              'recordedAt': _day.millisecondsSinceEpoch,
              'data': {'value': 3, 'note': 'Earlier words'},
            },
          },
        ),
      );
      await copy();
      expect(
        await container
            .read(captureRecordEraserProvider)
            .erase(
              CaptureRecordSpec(
                kind: EraseKind.mood,
                day: DateTime(2026, 12),
                amount: 5,
                ownerRef: _ownerA,
              ),
            ),
        CaptureEraseOutcome.erased,
      );
      expect(await owed(), 0);
      final r = await session.removeCellKeyed(
        'mood:2026-12-01',
        (_) => (allowed: true, before: null),
        idempotencyKey: 'del-mood',
      );
      expect(r?.ok, isTrue);
      await start(const Duration(days: 29));
      expect(await carrying('Earlier words'), hasLength(1));
      await start(month);
      expect(await carrying('Earlier words'), isEmpty);
    });

    test(
      'a brain that cannot be read: asked again at the next start',
      () async {
        await use(_a);
        final erase = await kinds['a brain cell and its relation']!();
        await copy();
        LegacyLiveValues.brain = null;
        await erase();
        expect(await carrying('Gone words'), hasLength(1));
        await start();
        expect(await carrying('Gone words'), hasLength(1));
        LegacyLiveValues.brain = () => open;
        await start();
        expect(await carrying('Gone words'), isEmpty);
        expect(await carrying('Kept words'), hasLength(1));
        expect(await owed(), 0);
      },
    );

    test('nothing is written down while there never was a copy', () async {
      await use(_a);
      await (await kinds['a lifestyle record']!())();
      await entry('e-1', 'Words of a');
      await entry('e-1', null);
      await start(const Duration(days: 31));
      expect(
        await db.customSelect('SELECT 1 FROM legacy_copy_runs').get(),
        isEmpty,
      );
    });

    test('with a copy an ended erasure leaves nothing written down', () async {
      for (final MapEntry(key: name, value: make) in kinds.entries) {
        await use(_a);
        final erase = await make();
        await copy();
        await erase();
        expect(await carrying('Gone words'), isEmpty, reason: name);
        expect(await owed(), 0, reason: name);
      }
    });
  });

  group('4. the deletion of a whole account', () {
    /// The two steps of the real deletion that reach the copy, in its order:
    /// the traces, then the rows that name the account.
    Future<void> delete(String owner) => BackupLifecycle.wipe(() async {
      await container.read(ownerTracesProvider).erase(owner);
      await OwnedRows.deleteOf(db, owner);
    });

    test('takes the copies of its records from the guest time; what the '
        'guest and the other account have stays', () async {
      final health = Hive.box<Map>('health_daily_entries');
      final personal = Hive.box<dynamic>('app_meta_personal');
      final repo = container.read(brainStoreProvider);
      // As a guest.
      await health.put('guest::u-1', {'id': 'u-1', 'note': 'Early water'});
      await personal.put('guest::reminders', [
        {'id': 'rem-1', 'title': 'Early reminder'},
      ]);
      await putJournalListInScope('guest', [
        {'id': 'j-1', 'text': 'Early diary'},
      ]);
      await plan('p-1', 'Guest plan words');
      await db.customStatement(
        'INSERT INTO routines (id, owner_ref, module_type, name, frequency, '
        "created_at, updated_at) VALUES ('r-1', '', 'life', 'Early routine', "
        "'daily', '2026-12-01T09:00:00.000Z', '2026-12-01T09:00:00.000Z')",
      );
      final facts = container.read(memoryFactsServiceProvider);
      await facts.add(content: 'Early fact');
      await Hive.box<dynamic>('lifeos').put(PeopleCardKeys.keyOf('guest'), [
        {'id': 'c-1', 'name': 'Early person', 'createdAt': '2026-12-01'},
      ]);
      await repo.session.repository.upsertCell(
        _cell('mood:2026-12-01', 'Early mood'),
      );
      await copy();
      const early = [
        'Early water',
        'Early reminder',
        'Early diary',
        'Early routine',
        'Early fact',
        'Early person',
        'Early mood',
      ];
      for (final words in early) {
        expect(await carrying(words), hasLength(1), reason: words);
      }

      await use(_a);
      expect(
        await container.read(guestMemoryMoveProvider).accept(_a),
        GuestMemoryMoveResult.moved,
      );
      // The guest goes on with records of their own.
      await use(null);
      await health.put('guest::u-2', {'id': 'u-2', 'note': 'Later water'});
      await putJournalListInScope('guest', [
        {'id': 'j-2', 'text': 'Later diary'},
      ]);
      await use(_b);
      await plan('p-1', 'Words of b');
      await putJournalListInScope(_b, [
        {'id': 'j-3', 'text': 'Diary of b'},
      ]);
      await copy();

      await delete(_a);
      for (final words in early) {
        expect(
          [
            for (final k in await carrying(words))
              if (!k.startsWith(_ownerA)) k,
          ],
          isEmpty,
          reason: words,
        );
      }
      for (final words in [
        'Later water',
        'Later diary',
        'Guest plan words',
        'Words of b',
        'Diary of b',
      ]) {
        expect(await carrying(words), hasLength(1), reason: words);
      }
    });

    test('a list the guest deleted themselves, a day the guest wrote anew and '
        'a person the account took out since', () async {
      final personal = Hive.box<dynamic>('app_meta_personal');
      final health = Hive.box<Map>('health_daily_entries');
      final main = Hive.box<dynamic>('lifeos');
      await health.put('guest::d-1', {'id': 'd-1', 'note': 'Moved day'});
      await personal.put('guest::reminders', [
        {'id': 'rem-1', 'title': 'Moved reminder'},
      ]);
      await main.put(PeopleCardKeys.keyOf('guest'), [
        for (final (id, name) in [('c-1', 'Moved person'), ('c-2', 'My own')])
          {'id': id, 'name': name, 'createdAt': '2026-12-01'},
      ]);
      await copy();
      await use(_a);
      // One of the two cards went with the account, the other stayed.
      await main.put(PeopleCardKeys.keyOf(_a), [
        {'id': 'c-1', 'name': 'Moved person', 'createdAt': '2026-12-01'},
      ]);
      await main.put(PeopleCardKeys.keyOf('guest'), [
        {'id': 'c-2', 'name': 'My own', 'createdAt': '2026-12-01'},
      ]);
      await use(null);
      await health.put('guest::d-1', {'id': 'd-1', 'note': 'New day'});
      // Another account has a record under the same fixed key.
      await personal.put('$_b::reminders', [
        {'id': 'rem-9', 'title': 'Reminder of b'},
      ]);
      await delete(_a);
      expect(await carrying('Moved day'), isEmpty);
      expect(await carrying('New day'), hasLength(1));
      expect(await carrying('Moved reminder'), isEmpty);
      expect(await carrying('Moved person'), isEmpty);
      expect(await carrying('My own'), hasLength(1));
    });

    test('old records that named nobody go with the account that took them; '
        'unclaimed money stays', () async {
      await db.customStatement(
        'INSERT INTO routines (id, owner_ref, module_type, name, frequency, '
        "created_at, updated_at) VALUES ('r-1', '', 'life', 'Old routine', "
        "'daily', '2026-12-01T09:00:00.000Z', '2026-12-01T09:00:00.000Z')",
      );
      await money('m-0', '', 'unclaimed');
      await Hive.box<Map>('app_meta').put('odd', {'w': 'Device words'});
      await copy();
      await use(_a);
      await use(_b);
      final before = await held();
      // The second account took nothing.
      await delete(_b);
      expect(await held(), before);
      await use(_a);
      await delete(_a);
      expect(await carrying('Old routine'), isEmpty);
      expect(await carrying('shop unclaimed'), hasLength(1));
      expect(await carrying('Device words'), hasLength(1));
    });

    test('an account nothing moved to takes nothing of the guest', () async {
      await use(_a);
      await use(null);
      final health = Hive.box<Map>('health_daily_entries');
      await health.put('guest::u-1', {'id': 'u-1', 'note': 'Guest water'});
      await use(_b);
      await health.put('$_b::u-1', {'id': 'u-1', 'note': 'Water of b'});
      await copy();
      await health.delete('guest::u-1');
      // Its own goes with its rows, and nothing else.
      final before = await held()
        ..removeWhere((k, _) => k.startsWith('$_ownerB '));
      expect(before, isNotEmpty);
      await delete(_b);
      expect(await held(), before);
    });

    test('a record the guest deleted before the move was never the '
        'account\'s: its copy waits for its own undo time', () async {
      final health = Hive.box<Map>('health_daily_entries');
      await health.put('guest::u-1', {'id': 'u-1', 'note': 'Guest water'});
      await health.put('guest::u-2', {'id': 'u-2', 'note': 'Moved water'});
      await copy();
      await health.delete('guest::u-1');
      await use(_a);
      await delete(_a);
      expect(await carrying('Guest water'), hasLength(1));
      expect(await carrying('Moved water'), isEmpty);
    });

    test('a record the account deleted since goes too', () async {
      final health = Hive.box<Map>('health_daily_entries');
      await health.put('guest::u-1', {'id': 'u-1', 'note': 'Moved water'});
      await copy();
      await use(_a);
      await db.customStatement(
        'INSERT INTO write_journals (journal_id, ts, source, origin, kind, '
        'op, record_id, occurred_at, status, step_count, schema_version, '
        "inverse_enc, owner_ref) VALUES ('j-x', 1, 'ui', 'manual', "
        "'health_entry', 'delete', 'u-1', 1, 'applied', 1, 1, x'01', ?)",
        [_ownerA],
      );
      await health.delete('$_a::u-1');
      await delete(_a);
      expect(await carrying('Moved water'), isEmpty);
    });
  });

  test('5. the sweep of sentences tells the copy', () async {
    await use(_a);
    final key = surfaceKey(_ownerA, 'told-1');
    for (final (id, ref, words) in [
      ('s-1', 'told-1', 'Told words'),
      ('s-2', 'told-2', 'Standing sentence'),
    ]) {
      await db.customStatement(
        'INSERT INTO capture_candidates (id, owner_ref, kind, raw_text, '
        'source, confidence, fingerprint, created_at, confirmed_at, '
        "source_ref) VALUES (?, ?, 'expense', ?, 'user_manual', 1.0, ?, 1, 1, "
        '?)',
        [id, _ownerA, words, id, ref],
      );
    }
    await money(key, _ownerA, 'one');
    await copy();
    await db.customStatement(
      "UPDATE finance_transactions SET deleted_at = '2026-12-02' WHERE id = ?",
      [key],
    );
    expect(await CaptureSentences(db).sweep(), 1);
    expect(await carrying('Told words'), isEmpty);
    expect(await carrying('Standing sentence'), hasLength(1));
  });

  test('6. an old-form diary held under its bare key: erasing one entry '
      'leaves the copies of the others', () async {
    final box = Hive.box<dynamic>('lifeos');
    final list = [
      {'id': 'j-1', 'text': 'Gone words'},
      {'id': 'j-2', 'text': 'Kept words'},
      {'id': 'j-3', 'text': 'Other kept words'},
    ];
    await box.put('journal_entries', list);
    await copy();
    expect(await carrying('Gone words'), [' hive/lifeos/s:journal_entries']);
    // Moved at a later start.
    await box.delete('journal_entries');
    await putJournalListInScope('guest', list);
    await JournalGateWriter.erase('guest', (e) => e['id'] == 'j-1');
    expect(await carrying('Gone words'), isEmpty);
    expect(await carrying('"Kept words"'), hasLength(1));
    expect(await carrying('Other kept words'), hasLength(1));
  });
}
