// The one rule of the protected copy over the ways a person really has
// (L2-045, LIFEOS-M18): told in the chat with its sentence, corrected and
// deleted in the list, taken back, erased from the chat, a found entry, the
// whole account. Nothing here is ever lost, so once the undo time is over and
// every clean-up has run the copy may hold nothing that the living records do
// not hold; and until then whatever can be taken back comes back. Random
// histories over the real screens' providers, stores and start; invented data.

import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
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
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/guest_legacy_rows.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'legacy_copy_living.dart';

const _a = 'acct-a';
const _b = 'acct-b';
const _seeds = int.fromEnvironment('HISTORIES', defaultValue: 12);
const _from = int.fromEnvironment('HISTORIES_FROM');
final _day = DateTime(2026, 12, 24);

class _Reminders extends Fake implements RoutineNotificationService {
  @override
  Future<bool> cancel(String routineId) async => true;
  @override
  Future<void> rehydrateAll() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256));
  late Directory dir;
  late AppDatabase db;
  late BrainDatabase brain;
  late BrainPersistenceOwner open;
  late ProviderContainer container;

  Future<void> start() async {
    WriteGateRuntime.resetForTest();
    BrainStore.bound = container.read(brainStoreProvider);
    await startWriteGateRuntime(db, diag: (_) {});
  }

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    SharedPreferences.setMockInitialValues({});
    WriteGateRuntime.resetForTest();
    dir = await Directory.systemTemp.createTemp('legacy_ways_');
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

  Future<void> use(String? user) async {
    ScopeService.setCurrentUserId(user);
    await container.read(accountRowsFollowProvider).run();
  }

  var told = 0;

  /// What Approve in the chat does; the written captures with their kind.
  Future<List<(String, CaptureRecordSpec)>> tell(
    EraseKind kind,
    int amount,
  ) async {
    final text = switch (kind) {
      EraseKind.water => '$amount ml su içtim',
      EraseKind.sleep => '$amount saat uyudum',
      EraseKind.mood => 'ruh halim $amount/5',
      EraseKind.income => 'maaşım $amount lira yattı',
      _ => 'markete $amount lira verdim',
    };
    final now = DateTime(2026, 12, 24, 9).add(Duration(seconds: told++));
    final owner = currentCaptureOwnerRef();
    final candidates = [
      for (final x in parseCaptureCandidates(text, now: now))
        x.canPersist ? x : x.confirm(now),
    ];
    final r = await container
        .read(captureCommitProvider)
        .commit(
          candidates,
          day: _day,
          ownerRef: owner,
          currencyCode: 'TRY',
          replaceMood: true,
        );
    expect(r.outcomes, [CandidateWriteOutcome.written], reason: text);
    return [
      (
        r.ids.single ?? '',
        CaptureRecordSpec(
          kind: kind,
          day: _day,
          amount: amount.toDouble(),
          raw: candidates.single.raw,
          candidateId: r.ids.single,
          ownerRef: owner,
        ),
      ),
    ];
  }

  List<DailyEntry> entries() =>
      container.read(dailyEntryRepositoryProvider).listEntriesByDate(_day);

  Future<List<FinanceTransactionData>> movements() async => [
    for (final t in await db.select(db.financeTransactions).get())
      if (t.deletedAt == null &&
          t.ownerRef == RecordErasureHook.currentOwnerRef())
        t,
  ];

  test('the sentence of each kind is really told and written', () async {
    await use(_a);
    for (final (kind, n) in [
      (EraseKind.water, 300),
      (EraseKind.sleep, 7),
      (EraseKind.expense, 85),
      (EraseKind.income, 30000),
      (EraseKind.mood, 4),
    ]) {
      await tell(kind, n);
    }
    expect(await db.select(db.captureCandidates).get(), hasLength(5));
    expect(await movements(), hasLength(2));
    expect(entries(), hasLength(2));
    expect(
      await container.read(savedMoodChangeProvider).on('2026-12-24'),
      isNotNull,
    );
  });

  for (var seed = _from; seed < _from + _seeds; seed++) {
    test('whatever the person tells, corrects, deletes and takes back, the '
        'copy ends with what stands: history $seed', () async {
      final r = Random(seed);
      final said = <String>[];
      final undos = <(String?, Future<RecordChange> Function())>[];
      final specs = <(String?, CaptureRecordSpec)>[];
      String? who = [null, _a, _b][r.nextInt(3)];
      await use(who);
      for (var n = 0; n < 45; n++) {
        final does = r.nextInt(20);
        final kind = EraseKind.values[r.nextInt(5)];
        switch (does) {
          case < 6:
            final amount = switch (kind) {
              EraseKind.sleep => 5 + r.nextInt(5),
              EraseKind.mood => 1 + r.nextInt(5),
              _ => 200 + r.nextInt(700),
            };
            said.add('tell ${kind.name} $amount of $who');
            for (final (_, spec) in await tell(kind, amount)) {
              specs.add((who, spec));
            }
          case < 11:
            final gone = does < 10;
            said.add('${gone ? 'delete' : 'correct'} ${kind.name} of $who');
            final a = await _change(
              container,
              kind,
              entries,
              movements,
              gone,
              r,
            );
            if (a?.undo case final undo?) undos.add((who, undo));
          case 11 || 12 when undos.isNotEmpty:
            final (by, undo) = undos.removeAt(r.nextInt(undos.length));
            if (by == who) said.add('undo of $who: ${await undo()}');
          case 13 || 14 when specs.isNotEmpty:
            final (by, spec) = specs[r.nextInt(specs.length)];
            if (by != who) break;
            final out = await container
                .read(captureRecordEraserProvider)
                .erase(spec);
            said.add('erase ${spec.kind.name} ${spec.amount} of $who: $out');
          case 15 || 16:
            said.add('copy');
            await copy();
          case 17:
            final d = [1, 13, 31][r.nextInt(3)];
            said.add('pass $d, start');
            await pastBy(db, Duration(days: d));
            await start();
          case 18 when n.isEven && who != null:
            final out = await container
                .read(guestMemoryMoveProvider)
                .accept(who);
            said.add('the guest\'s memory to $who: ${out.name}');
          case 18:
            said.add('start');
            await start();
          default:
            who = [null, _a, _b][r.nextInt(3)];
            said.add('use $who');
            await use(who);
        }
      }
      for (var n = 0; n < 2; n++) {
        await pastBy(db, const Duration(days: 31));
        await start();
      }
      expect(
        await strayCopies(db, open),
        isEmpty,
        reason: 'seed $seed\n${said.join('\n')}',
      );
      // The whole account: the two steps of its deletion that reach the copy.
      await use(_b);
      for (final k in [EraseKind.water, EraseKind.expense, EraseKind.mood]) {
        await tell(k, 4);
      }
      await copy();
      await use(_a);
      final others = (await heldValues(db))
        ..removeWhere((key, _) => key.startsWith('acct:$_b'));
      await BackupLifecycle.wipe(() async {
        await container.read(ownerTracesProvider).erase(_b);
        await OwnedRows.deleteOf(db, _b);
      });
      // What the account took over from the guest time goes with it.
      final stands = (await livingValues(db, open)).keys.toSet();
      final now = await heldValues(db);
      expect(now.keys.where((k) => k.startsWith('acct:$_b')), isEmpty);
      expect(
        {
          for (final k in others.keys)
            if (stands.contains(k)) k: others[k],
        },
        now,
        reason: 'seed $seed\n${said.join('\n')}',
      );
    });
  }
}

/// Changes or deletes one record of [kind] the way its own list does.
Future<RecordChangeAnswer?> _change(
  ProviderContainer c,
  EraseKind kind,
  List<DailyEntry> Function() entries,
  Future<List<FinanceTransactionData>> Function() movements,
  bool gone,
  Random r,
) async {
  T? any<T>(List<T> l) => l.isEmpty ? null : l[r.nextInt(l.length)];
  switch (kind) {
    case EraseKind.water || EraseKind.sleep:
      final type = kind == EraseKind.water
          ? TrackerTypes.hydrationMl
          : TrackerTypes.sleepTstMin;
      final e = any(entries().where((e) => e.trackerType == type).toList());
      final change = c.read(savedDayEntryChangeProvider);
      if (e == null) return null;
      return gone ? change.delete(e) : change.correct(e, 60.0 + r.nextInt(400));
    case EraseKind.mood:
      final change = c.read(savedMoodChangeProvider);
      final m = await change.on('2026-12-24');
      if (m == null) return null;
      return gone ? change.delete(m) : change.correct(m, 1.0 + r.nextInt(5));
    default:
      final type = kind == EraseKind.income ? 'income' : 'expense';
      final t = any((await movements()).where((t) => t.type == type).toList());
      final change = c.read(savedMoneyChangeProvider);
      if (t == null) return null;
      return gone
          ? change.delete(t.id)
          : change.correct(t.id, 60.0 + r.nextInt(400));
  }
}
