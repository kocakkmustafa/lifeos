// An erasure stopped before and after every write it makes (L2-045,
// LIFEOS-M18): the protected copy of the old store loses a record when the
// record is gone, at the next start also for somebody else, and keeps what
// stands. Kinds whose erasure leaves another value under the same key (an
// earlier mood, the rest of a day) are the point here. Real gate, boxes,
// brain and copy; invented data only.

import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/account_rows_follow.dart';
import 'package:lifeos/app/di/found_record_delete.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/app/di/legacy_hold_erasure_binding.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/app/di/search_language_provider.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/bloodwork_entry_store.dart';
import 'package:lifeos/core/storage/guest_legacy_rows.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_archive_stores.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mood_replacement.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _a = 'acct-a';
const _b = 'acct-b';
const _ownerA = 'acct:$_a';
final _day = DateTime(2026, 12, 1, 9);

class _Reminders extends Fake implements RoutineNotificationService {
  @override
  Future<bool> cancel(String routineId) async => true;
  @override
  Future<void> rehydrateAll() async {}
}

/// Whether [value] holds [marker]. A number counts only when it stands for
/// itself: the digits of a time the run wrote (`createdAt`, microseconds or an
/// epoch) are not it.
bool _holds(String value, String marker) => num.tryParse(marker) == null
    ? value.contains(marker)
    : RegExp('(?<![0-9.])${RegExp.escape(marker)}(?![0-9])').hasMatch(value);

Cell _cell(String id, String label) => Cell(
  id: id,
  family: CellFamily.measurement,
  domain: LifeDomain.life,
  kind: id.split(':').first,
  label: label,
  occurredAt: _day,
  recordedAt: _day,
  provenance: Provenance.userStated,
  data: const {'value': 3},
);

/// Every write of an erasure, in the order it happens; the app stops right
/// before or after step [stopAt].
class _Steps implements CaptureEraseStores {
  _Steps(this._s, this.stopAt);
  final CaptureEraseStores _s;
  final int? stopAt;
  int count = 0;
  bool stopped = false;

  Never _stop() {
    stopped = true;
    throw StateError('stopped');
  }

  /// The places where the app can stop.
  void place() {
    if (stopped || count++ == stopAt) _stop();
  }

  Future<void> _step(Future<void> Function() write) async {
    place();
    await write();
    place();
  }

  @override
  Future<List<DailyEntry>> healthEntries(DateTime day) => _s.healthEntries(day);
  @override
  Future<void> deleteHealthEntry(String id, DateTime day) =>
      _step(() => _s.deleteHealthEntry(id, day));
  @override
  Future<List<DailyFinanceEntry>> financeEntries(DateTime day) =>
      _s.financeEntries(day);
  @override
  Future<void> deleteFinanceEntry(
    String id,
    DateTime day, {
    void Function()? beforeWrite,
  }) => _step(
    () => _s.deleteFinanceEntry(
      id,
      day,
      beforeWrite: () {
        beforeWrite?.call();
        place();
      },
    ),
  );
  @override
  Future<bool> journalHas(String id) => _s.journalHas(id);
  @override
  Future<double?> financeAmount(String id) => _s.financeAmount(id);
  @override
  String spendingCellId(DateTime day) => _s.spendingCellId(day);
  @override
  Future<Cell?> brainCell(String id) => _s.brainCell(id);
  @override
  Future<void> putBrainCell(Cell cell) => _step(() => _s.putBrainCell(cell));
  @override
  Future<void> removeBrainCell(String id) =>
      _step(() => _s.removeBrainCell(id));
  @override
  Future<void> removeBrainCellLocked(String id) =>
      _step(() => _s.removeBrainCellLocked(id));
  @override
  Future<void> removeCandidate(String id, String ownerRef) =>
      _step(() => _s.removeCandidate(id, ownerRef));
  @override
  Future<bool> bloodworkExists(String id) => _s.bloodworkExists(id);
  @override
  Future<void> deleteBloodworkEntry(String id) =>
      _step(() => _s.deleteBloodworkEntry(id));
}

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
    container.read(brainStoreProvider);
    await startWriteGateRuntime(
      db,
      diag: (_) {},
      clock: () => DateTime.now().add(later),
    );
  }

  /// The app; [stores]: what its erasures write to, else the real ones.
  ProviderContainer app([CaptureEraseStores? stores]) => ProviderContainer(
    overrides: [
      ...persistentBrainOverrides(brain, mode: BrainStorageMode.encrypted),
      appDatabaseProvider.overrideWithValue(db),
      searchLanguageProvider.overrideWithValue('tr'),
      routineNotificationServiceProvider.overrideWithValue(_Reminders()),
      if (stores != null) captureEraseStoresProvider.overrideWithValue(stores),
    ],
  );

  /// One more of them; its end would close the brain of all.
  final others = <ProviderContainer>[];
  ProviderContainer more([CaptureEraseStores? stores]) {
    others.add(app(stores));
    return others.last;
  }

  Future<void> openAll() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    SharedPreferences.setMockInitialValues({
      for (final c in MemoryCategoryPreferences.categories)
        MemoryCategoryPreferences.key(c): true,
    });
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
    // The search reads them all before a found record is deleted.
    for (final store in [
      HealthRecordsStore.store,
      BloodworkEntryStore.store,
      OwnedRecordStores.habits,
      OwnedRecordStores.habitLogs,
      OwnedRecordStores.lifeCenterEntries,
      OwnedRecordStores.educationTasks,
      OwnedRecordStores.educationTrackers,
      OwnedRecordStores.educationAssignments,
      OwnedRecordStores.quarterlyPlans,
      OwnedRecordStores.routineTemplates,
      OwnedRecordStores.educationPlans,
      OwnedArchiveStores.meals,
      OwnedArchiveStores.vehicles,
      OwnedArchiveStores.legacyDaily,
      OwnedArchiveStores.events,
      OwnedArchiveStores.snapshots,
      PersonalMetaBox.store,
    ]) {
      await store.open();
    }
    container = app();
    await start();
  }

  Future<void> close() async {
    LegacyLiveValues.brain = null;
    for (final c in [...others, container]) {
      c.dispose();
    }
    others.clear();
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
  }

  setUp(openAll);
  tearDown(close);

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

  /// A day entry as it is stored; [n] names it and orders it.
  Future<void> dayEntry(String tracker, int n, double value) =>
      Hive.box<Map>(
        'health_daily_entries',
      ).put('${ScopeService.currentScope()}::e-$n', {
        'id': 'e-$n',
        'date': '2026-12-01T00:00:00.000',
        'module': 'health',
        'trackerType': tracker,
        'value': value,
        'source': 'quick_capture',
        'note': n == 2 ? 'Gone words' : 'Kept words',
        'createdAt': '2026-12-01T09:0$n:00.000',
      });

  Future<void> dayCell(String id, Map<String, Object?> data) => container
      .read(brainStoreProvider)
      .session
      .repository
      .upsertCell(_cell(id, 'Day').copyWith(data: data));

  Future<void> money(int n, String type) async {
    await container
        .read(financeRepoProvider)
        .addEntry(
          DailyFinanceEntry(
            id: 'm-$n',
            date: DateTime(2026, 12),
            type: type,
            amount: n == 2 ? 777 : 30,
            note: n == 2 ? 'Gone words' : 'Kept words',
          ),
        );
    await db
        .into(db.financeTransactions)
        .insert(
          FinanceTransactionsCompanion.insert(
            id: 'm-$n',
            date: '2026-12-01',
            type: type,
            category: 'Invented shop',
            amount: n == 2 ? 777 : 30,
            note: Value(n == 2 ? 'Gone words' : 'Kept words'),
            ownerRef: const Value(_ownerA),
            createdAt: _day,
            updatedAt: _day,
          ),
        );
  }

  Future<void> sentence() => db.customStatement(
    'INSERT INTO capture_candidates (id, owner_ref, kind, raw_text, '
    'source, confidence, fingerprint, created_at, confirmed_at) '
    "VALUES ('s-1', ?, 'expense', 'Gone words', 'user_manual', 1.0, 's-1', "
    '1, 1)',
    [_ownerA],
  );

  Future<void> Function(ProviderContainer) eraser(
    EraseKind kind, {
    String? id,
    double? amount,
  }) =>
      (app) => app
          .read(captureRecordEraserProvider)
          .erase(
            CaptureRecordSpec(
              kind: kind,
              day: DateTime(2026, 12),
              amount: amount,
              entryId: id,
              candidateId: 's-1',
              ownerRef: _ownerA,
            ),
          );

  /// The mood of the day, told after [earlier] if there was one.
  Future<void> mood({required bool earlier, required String source}) async {
    // The person's own words on a mood are the found record's to take.
    final words = source == 'quick_capture' ? 'said' : 'note';
    final first = _cell(
      'mood:2026-12-01',
      'Mood',
    ).copyWith(data: {'value': 2, 'source': source, 'note': 'Kept words'});
    await dayCell(
      first.id,
      moodDataReplacing(earlier ? first : null, {
        'value': 5,
        'source': source,
        words: 'Gone words',
      }),
    );
  }

  const days = 'health_daily_entries';

  /// Writes what is there and answers the erasure; `gone`: what no copy may
  /// say after it, beside the words themselves.
  final erasures =
      <
        String,
        ({
          Future<void> Function() write,
          Future<void> Function(ProviderContainer app) erase,
          List<String> gone,
        })
      >{
        'an entry of a day': (
          write: () async {
            await dayEntry('steps', 1, 10);
            await dayEntry('steps', 2, 777);
          },
          erase: eraser(EraseKind.entry, id: 'e-2'),
          gone: [],
        ),
        'one of two waters of a day': (
          write: () async {
            await dayEntry(TrackerTypes.hydrationMl, 1, 200);
            await dayEntry(TrackerTypes.hydrationMl, 2, 777);
            await dayCell('water:2026-12-01', {
              'value': 977.0,
              'source': 'quick_capture',
            });
          },
          erase: eraser(EraseKind.water, id: 'e-2'),
          gone: ['977'],
        ),
        'the only water of a day': (
          write: () async {
            await dayEntry(TrackerTypes.hydrationMl, 2, 777);
            await dayCell('water:2026-12-01', {
              'value': 777.0,
              'source': 'quick_capture',
            });
          },
          erase: eraser(EraseKind.water, id: 'e-2'),
          gone: ['777'],
        ),
        'the later sleep of a day': (
          write: () async {
            await dayEntry(TrackerTypes.sleepTstMin, 1, 420);
            await dayEntry(TrackerTypes.sleepTstMin, 2, 333);
            await dayCell('sleep:2026-12-01', {
              'value': 5.55,
              'source': 'quick_capture',
            });
          },
          erase: eraser(EraseKind.sleep, id: 'e-2'),
          gone: ['5.55'],
        ),
        'an income': (
          write: () async {
            await money(1, 'income');
            await money(2, 'income');
          },
          erase: eraser(EraseKind.income, id: 'm-2'),
          gone: [],
        ),
        'an expense that counts in its day': (
          write: () async {
            await money(1, 'expense');
            await money(2, 'expense');
            await dayCell('spending:$_ownerA:2026-12-01', {
              'value': 807.0,
              'base': 0.0,
              'contributions': {'m-1': 30.0, 'm-2': 777.0},
              'source': 'quick_capture',
            });
          },
          erase: eraser(EraseKind.expense, id: 'm-2'),
          gone: ['807'],
        ),
        'the only mood of a day': (
          write: () => mood(earlier: false, source: 'quick_capture'),
          erase: eraser(EraseKind.mood, amount: 5),
          gone: [],
        ),
        'the later mood of a day': (
          write: () => mood(earlier: true, source: 'quick_capture'),
          erase: eraser(EraseKind.mood, amount: 5),
          gone: [],
        ),
        'the later mood of a day, as a found record': (
          write: () => mood(earlier: true, source: 'mood_checkin'),
          erase: (app) async {
            BrainStore.bound = app.read(brainStoreProvider);
            app.read(searchIndexProvider);
            await app.read(memoryCategoryPreferencesProvider.future);
            final hit = await app
                .read(searchIndexProvider)
                .open(
                  'brain:mood:2026-12-01',
                  owner: _ownerA,
                  enabledMask: SearchSensitive.all,
                );
            await app
                .read(foundRecordDeleteProvider)
                .delete(hit!, owner: _ownerA);
          },
          gone: [],
        ),
      };

  /// What the copy holds of records that stand, and of those that do not.
  Future<List<String>> wrong(List<String> gone) async => [
    for (final e in (await held()).entries)
      if (['Gone words', ...gone].any((m) => _holds(e.value, m))) e.key,
  ];

  test('an erased number is found where it stands, not inside a time', () {
    const kept = '{"amount":{"\$dbl":"30.0"},';
    for (final time in [
      '"createdAt":"2027-01-02T00:09:28.071807"}',
      '"createdAt":"2027-01-02T00:09:28.807"}',
      'created_at: 1798848807123}',
    ]) {
      expect(_holds('$kept$time', '807'), isFalse, reason: time);
    }
    for (final held in [
      '{"amount":{"\$dbl":"807.0"}}',
      '{value: 807.0, base: 0.0}',
      '{"value":807}',
      'spent 807 today',
    ]) {
      expect(_holds(held, '807'), isTrue, reason: held);
    }
    expect(_holds('"at":"2026-12-01T09:00:15.551000"', '5.55'), isFalse);
    expect(_holds('{value: 5.55}', '5.55'), isTrue);
  });

  for (final MapEntry(key: name, value: (:write, :erase, :gone))
      in erasures.entries) {
    test('$name: stopped at any step, the copy loses it with the record and '
        'keeps the rest', () async {
      var at = 0;
      for (var through = false; !through; at++) {
        if (at > 0) {
          await close();
          await openAll();
        }
        await use(_a);
        await write();
        if (name != 'the later mood of a day, as a found record') {
          await sentence();
        }
        await copy();
        final before = await held();
        expect(await wrong(gone), isNotEmpty);

        final steps = _Steps(container.read(captureEraseStoresProvider), at);
        final running = more(steps);
        for (final (get, set) in [
          (
            () => RecordErasureHook.ownedHandler,
            (RecordOwnedErasureHandler h) => RecordErasureHook.ownedHandler = h,
          ),
          (
            () => RecordErasureHook.copyHandler,
            (RecordOwnedErasureHandler h) => RecordErasureHook.copyHandler = h,
          ),
        ]) {
          final real = get()!;
          set((id, owner) async {
            steps.place();
            await real(id, owner);
            steps.place();
          });
        }
        try {
          await erase(running);
        } catch (e) {
          expect(steps.stopped, isTrue, reason: '$e');
        }
        through = !steps.stopped;

        // Somebody else starts the app first: a record that is gone leaves
        // the copy then, one that stands keeps it.
        ScopeService.setCurrentUserId(_b);
        await start();
        final box = Hive.box<Map>(days);
        final holds = await held();
        for (final key in before.keys) {
          if (!key.contains('/$days/')) continue;
          final n = key.contains('e-2') ? 'e-2' : 'e-1';
          expect(
            holds.containsKey(key),
            box.containsKey('$_a::$n'),
            reason: '$name, step $at: $key',
          );
        }
        final cells = {
          for (final r in await brain.customSelect('SELECT * FROM cells').get())
            r.read<String>('id'): '${r.data}',
        };
        for (final MapEntry(:key, :value) in holds.entries) {
          if (!key.contains(' brain/cells/')) continue;
          final live = cells.entries.where(
            (c) => key.endsWith(c.key.split(RegExp(r'acct-a:')).last),
          );
          for (final word in ['Gone words', ...gone]) {
            if (!_holds(value, word)) continue;
            expect(
              live.any((c) => _holds(c.value, word)),
              isTrue,
              reason: '$name, step $at: $key',
            );
          }
        }
        // Then the person: what was begun is finished.
        await use(_a);
        await start();
        await container.read(captureRecordEraserProvider).recover();
        final left = await wrong(gone);
        if (left.isNotEmpty) {
          // Nothing was begun, or the found mood stands to be deleted again.
          await erase(more());
        }
        expect(await wrong(gone), isEmpty, reason: '$name, step $at');
        final after = await held();
        await copy();
        final anew = await held();
        for (final MapEntry(:key, :value) in after.entries) {
          expect(value, anew[key], reason: '$name, step $at: $key');
        }
        expect(await wrong(gone), isEmpty, reason: '$name, step $at');
      }
      expect(at, greaterThan(4), reason: 'steps of $name');
    });
  }
}
