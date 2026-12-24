// L2-021 (YENI-66c): a half-done erase is finished after a REAL reopen.
//
// Production wiring only: Hive boxes, the Drift database and the brain database
// are files; "reopen" closes all of them, drops the provider container and
// opens them again. Three owners (acct-a, acct-b, guest) hold the same day, so
// their brain cells share the logical ids (`water:<day>`, `mood:<day>`; L2-003)
// and every case also proves that the other two owners stay byte-identical.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/app_health_logger.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

final _day = DateTime(2026, 11, 8);
const _dayKey = '2026-11-08';
const _limit = Duration(seconds: 20);
const _prefix = 'capture_erase_v1::';

/// Store write calls of one complete erase, per kind (as pinned in
/// capture_record_eraser_test.dart: 17 timeout cases in total).
const _writesOf = {
  'water': 3,
  'sleep': 3,
  'expense': 3,
  'expense-ledgersiz': 3,
  'income': 2,
  'mood': 2,
  'mood-changed': 2,
  'lab': 1,
};

class _Died implements Exception {
  const _Died();
}

/// Counts every durable step. At [dieAt] the "process" dies: that step and
/// everything after it never happens.
class _Life {
  int events = 0;
  int? dieAt;
  bool dead = false;

  void tick() {
    if (dead || events == dieAt) {
      dead = true;
      throw const _Died();
    }
    events++;
  }
}

class _Intents extends CaptureEraseIntents {
  const _Intents(this.life);
  final _Life life;
  @override
  Future<String> begin(String scope, CaptureEraseIntent intent) {
    life.tick();
    return super.begin(scope, intent);
  }

  @override
  Future<void> advance(String key, int step) {
    life.tick();
    return super.advance(key, step);
  }

  @override
  Future<void> clear(String key) {
    life.tick();
    return super.clear(key);
  }
}

/// The production stores plus faults: death before a (sub-)write, a write that
/// outlives the barrier timeout, a brain that refuses writes.
class _Faulty implements CaptureEraseStores {
  _Faulty(this._real, {this.life, this.onWrite, this.brainDown = false});
  final CaptureEraseStores _real;
  final _Life? life;
  final Future<void> Function(int write)? onWrite;
  final bool brainDown;
  int writes = 0;

  Future<void> _write(Future<void> Function() run, {bool brain = false}) async {
    if (brain && brainDown) throw StateError('brain down');
    life?.tick();
    // The real call starts first (it captures its account), then it is slow.
    final running = run();
    final slow = onWrite?.call(writes++);
    await running;
    await slow;
  }

  @override
  Future<void> deleteHealthEntry(String id, DateTime day) =>
      _write(() => _real.deleteHealthEntry(id, day));
  @override
  Future<void> deleteFinanceEntry(
    String id,
    DateTime day, {
    void Function()? beforeWrite,
  }) => _write(
    () => _real.deleteFinanceEntry(
      id,
      day,
      beforeWrite: () {
        beforeWrite?.call();
        life?.tick();
      },
    ),
  );
  @override
  Future<void> putBrainCell(Cell cell) =>
      _write(() => _real.putBrainCell(cell), brain: true);
  @override
  Future<void> removeBrainCell(String id) =>
      _write(() => _real.removeBrainCell(id), brain: true);
  @override
  Future<void> removeBrainCellLocked(String id) =>
      _write(() => _real.removeBrainCellLocked(id), brain: true);
  @override
  Future<void> removeCandidate(String id, String ownerRef) =>
      _write(() => _real.removeCandidate(id, ownerRef));
  @override
  Future<void> deleteBloodworkEntry(String id) =>
      _write(() => _real.deleteBloodworkEntry(id));

  @override
  Future<List<DailyEntry>> healthEntries(DateTime day) =>
      _real.healthEntries(day);
  @override
  Future<List<DailyFinanceEntry>> financeEntries(DateTime day) =>
      _real.financeEntries(day);
  @override
  Future<bool> journalHas(String id) => _real.journalHas(id);
  @override
  Future<double?> financeAmount(String id) => _real.financeAmount(id);
  @override
  String spendingCellId(DateTime day) => _real.spendingCellId(day);
  @override
  Future<Cell?> brainCell(String id) => _real.brainCell(id);
  @override
  Future<bool> bloodworkExists(String id) => _real.bloodworkExists(id);
}

void main() {
  late Directory temp;
  late AppDatabase db;
  late BrainDatabase brainDb;
  late ProviderContainer c;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));
  final controls = <String, String>{};

  // A real file; only the per-statement disk sync is off (test speed).
  NativeDatabase file(String name) => NativeDatabase(
    File('${temp.path}/$name'),
    setup: (raw) => raw.execute('PRAGMA synchronous = OFF'),
  );

  Future<void> open() async {
    await HiveService.initForTesting(temp.path, cipher: cipher);
    db = AppDatabase.forTesting(file('main.db'));
    brainDb = BrainDatabase(file('brain.db'));
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        ...persistentBrainOverrides(brainDb),
      ],
    );
    RecordErasureHook.locker = recordEraseLocker;
  }

  Future<void> close() async {
    c.dispose();
    await db.close();
    await brainDb.close();
    await Hive.close();
    AccountSwitchBarrier.debugReset();
  }

  /// Process restart: every store closed and opened from disk, [user] signed in.
  Future<void> reopen(String? user) async {
    await close();
    ScopeService.setCurrentUserId(user);
    await open();
  }

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('lifeos_l2_021_');
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    ScopeService.setCurrentUserId(null);
    await open();
  });

  tearDown(() async {
    await close();
    RecordErasureHook.locker = null;
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  // Each call is its own telling, one second after the one before (L2-040:
  // the same draft confirmed twice is one capture; two tellings are two).
  var tellings = 0;
  Future<List<CaptureRecordSpec>> write(String text) async {
    final now = DateTime(2026, 11, 8, 9).add(Duration(seconds: tellings++));
    final cands = [
      for (final x in parseCaptureCandidates(text, now: now))
        x.canPersist ? x : x.confirm(now),
    ];
    final owner = currentCaptureOwnerRef();
    final r = await c
        .read(captureCommitProvider)
        .commit(
          cands,
          day: _day,
          ownerRef: owner,
          currencyCode: 'TRY',
          replaceMood: true, // the second yes for a day that has a mood
        );
    return [
      for (var i = 0; i < cands.length; i++)
        if (r.outcomes[i] == CandidateWriteOutcome.written)
          CaptureRecordSpec(
            kind: eraseKindOf(cands[i].kind)!,
            day: _day,
            amount: cands[i].amount,
            raw: cands[i].raw,
            candidateId: r.ids[i],
            ownerRef: owner,
          ),
    ];
  }

  Future<Cell?> cell(String id) =>
      c.read(brainServiceProvider).repo.cellById(id);
  String spendingId() =>
      c.read(captureEraseStoresProvider).spendingCellId(_day);

  /// The user's own mood of that day, with text and factors.
  Future<void> checkIn() => c
      .read(moodBrainControllerProvider)
      .submit(
        MoodEntry(
          mood: 4,
          energy: 3,
          date: _day,
          factors: const ['iş'],
          note: 'iyi gündü',
        ),
      );
  Future<Map<String, Object?>?> moodData() async =>
      (await cell('mood:$_dayKey'))?.data;

  /// The record to erase plus one more of the same kind for the current owner.
  Future<CaptureRecordSpec> seed(String kind) async {
    switch (kind) {
      case 'water':
        final s = (await write('250 ml su içtim')).single;
        await write('500 ml su içtim');
        return s;
      case 'sleep':
        return (await write('7 saat uyudum')).single;
      case 'expense' || 'expense-ledgersiz':
        final s = (await write('market 450 ₺ harcadım')).single;
        await write('taksi 120 ₺ harcadım');
        if (kind == 'expense-ledgersiz') {
          final x = (await cell(spendingId()))!;
          await c
              .read(brainServiceProvider)
              .repo
              .upsertCell(
                x.copyWith(
                  data: {
                    for (final e in x.data.entries)
                      if (e.key != 'contributions' && e.key != 'base')
                        e.key: e.value,
                  },
                ),
              );
        }
        return s;
      case 'income':
        return (await write('maaş 30000 ₺ yattı')).single;
      case 'mood':
        return (await write('ruh halim 4')).single;
      case 'mood-changed':
        await checkIn();
        return (await write('ruh halim 2')).single;
      default:
        await c.read(healthWriteRepositoryProvider).saveBloodworkEntry({
          'id': 'lab-1',
          'markerId': 'hb',
          'value': 13.5,
        });
        return CaptureRecordSpec(
          kind: EraseKind.lab,
          day: _day,
          labId: 'lab-1',
        );
    }
  }

  /// Everything [user] can read of that day, plus the raw rows behind it.
  /// Ids are random per run: contributions are listed by amount.
  Future<String> snapshot(String? user) async {
    final before = ScopeService.currentUserId();
    ScopeService.setCurrentUserId(user);
    final owner = currentCaptureOwnerRef();
    final s = c.read(captureEraseStoresProvider);
    final health = await s.healthEntries(_day);
    final fin = await s.financeEntries(_day);
    final cells = <String>[];
    for (final id in [
      'water:$_dayKey',
      'sleep:$_dayKey',
      'mood:$_dayKey',
      spendingId(),
    ]) {
      final x = await cell(id);
      if (x == null) continue;
      final ledger = x.data['contributions'];
      cells.add(
        '$id value=${x.data['value']} base=${x.data['base']} '
        'ledger=${ledger is Map ? (ledger.values.toList()..sort()) : null} '
        'settled=${(x.data['settledErasures'] as List?)?.length} '
        'source=${x.data['source']} note=${x.data['note']} '
        'factors=${x.data['factors']} replaced=${x.data['replaced'] != null}',
      );
    }
    final tx = await (db.select(
      db.financeTransactions,
    )..where((t) => t.ownerRef.equals(owner) & t.deletedAt.isNull())).get();
    var journal = 0;
    for (final row in await db.select(db.financeTransactions).get()) {
      final j = await FinanceBridgeJournal().row(row.id);
      if (j != null && j['_financeOwnerV1'] == owner) journal++;
    }
    final cand = await c
        .read(captureCandidateStoreProvider)
        .confirmedFor(owner);
    final out = [
      'health=${[for (final e in health) '${e.trackerType}:${e.value}']..sort()}',
      'fin=${[for (final e in fin) '${e.type}:${e.amount}']..sort()}',
      'drift=${[for (final t in tx) '${t.type}:${t.amount}']..sort()}',
      'journal=$journal',
      'cand=${cand.length}',
      'cells=$cells',
      'lab=${await s.bloodworkExists('lab-1')}',
    ].join('\n');
    ScopeService.setCurrentUserId(before);
    return out;
  }

  List<String> records() => [
    for (final k in Hive.box<dynamic>('secure_settings').keys)
      if ('$k'.startsWith(_prefix)) '$k',
  ];

  /// Seeds all three owners, returns the spec of [user] and the state each
  /// owner must have once [user]'s record is erased for good.
  Future<({CaptureRecordSpec spec, Map<String?, String> want, String full})>
  world(String kind, String? user) async {
    const all = ['acct-a', 'acct-b', null];
    // Control (once per kind and owner): the same data, erased with no fault,
    // in stores of its own.
    var erased = controls['$kind $user'];
    if (erased == null) {
      ScopeService.setCurrentUserId(user);
      final control = await seed(kind);
      expect(
        await c.read(captureRecordEraserProvider).erase(control),
        CaptureEraseOutcome.erased,
      );
      expect(records(), isEmpty, reason: 'a complete erase leaves no record');
      erased = controls['$kind $user'] = await snapshot(user);
      await close();
      await temp.delete(recursive: true);
      await temp.create();
      await open();
    }

    CaptureRecordSpec? spec;
    for (final u in all) {
      ScopeService.setCurrentUserId(u);
      if (kind == 'lab' && u != user) continue; // bloodwork has no owner
      final s = await seed(kind);
      if (u == user) spec = s;
    }
    final want = {
      for (final u in all) u: u == user ? erased : await snapshot(u),
    };
    if (kind == 'lab') {
      for (final u in all) {
        want[u] = want[u]!.replaceAll('lab=true', 'lab=false');
      }
    }
    final full = await snapshot(user);
    expect(full, isNot(erased));
    ScopeService.setCurrentUserId(user);
    return (spec: spec!, want: want, full: full);
  }

  Future<void> expectWorld(Map<String?, String> want) async {
    for (final e in want.entries) {
      expect(await snapshot(e.key), e.value, reason: 'owner ${e.key}');
    }
  }

  Future<void> start() =>
      c.read(captureEraseRecoveryProvider).start().timeout(_limit);

  for (final (from, to) in const [
    ('acct-a', 'acct-b'),
    ('acct-a', null),
    (null, 'acct-a'),
  ]) {
    for (final kind in _writesOf.keys) {
      for (var k = 0; k < _writesOf[kind]!; k++) {
        test('timeout in write $k of $kind, ${from ?? 'guest'} -> '
            '${to ?? 'guest'}: complete after reopening', () async {
          final w = await world(kind, from);
          AccountSwitchBarrier.timeout = const Duration(milliseconds: 1);
          FutureOr<void> applied;
          final stores = _Faulty(
            c.read(captureEraseStoresProvider),
            onWrite: (n) async {
              if (n != k) return;
              Zone.root.run(() => applied = AccountSwitchBarrier.switchTo(to));
              // The write stays in flight until the timeout has really fired.
              while (AccountSwitchBarrier.timeoutCount == 0) {
                await Future<void>.delayed(const Duration(milliseconds: 5));
              }
            },
          );
          CaptureEraseOutcome? out;
          try {
            out = await CaptureRecordEraser(
              stores,
              intents: const CaptureEraseIntents(),
            ).erase(w.spec).timeout(_limit);
          } on Exception catch (_) {
            // A revoked brain session reports the switch as cancelled.
          }
          await applied;
          expect(out, isNot(CaptureEraseOutcome.erased));
          expect(AccountSwitchBarrier.timeoutCount, 1);
          expect(ScopeService.currentUserId(), to);
          expect(records(), hasLength(1), reason: 'the record is durable');

          // Next start, still in the new account: its data and the third
          // owner's are untouched, the old account's record waits.
          await reopen(to);
          expect(records(), hasLength(1));
          await start();
          expect(records(), hasLength(1));
          for (final u in w.want.keys.where((u) => u != from)) {
            if (kind == 'lab') continue;
            expect(await snapshot(u), w.want[u], reason: 'owner $u');
          }

          // Back in the old account: the switch itself starts the work and
          // does not wait for it.
          expect(
            AccountSwitchBarrier.switchTo(from),
            isNot(isA<Future<void>>()),
          );
          await c.read(captureEraseRecoveryProvider).idle.timeout(_limit);
          expect(records(), isEmpty);
          await expectWorld(w.want);

          // Twice gives the same result.
          await reopen(from);
          await start();
          await expectWorld(w.want);
        });
      }
    }
  }

  for (final kind in _writesOf.keys) {
    test('crash at every step boundary of $kind: the next start finishes it, '
        'a second crash during that start too', () async {
      // How many durable steps one erase has.
      var w = await world(kind, 'acct-a');
      final probe = _Life();
      expect(
        await CaptureRecordEraser(
          _Faulty(c.read(captureEraseStoresProvider), life: probe),
          intents: _Intents(probe),
        ).erase(w.spec),
        CaptureEraseOutcome.erased,
      );
      expect(probe.events, greaterThan(_writesOf[kind]!));

      for (var n = 0; n < probe.events; n++) {
        await close();
        await temp.delete(recursive: true);
        await temp.create();
        ScopeService.setCurrentUserId(null);
        await open();
        w = await world(kind, 'acct-a');
        final life = _Life()..dieAt = n;
        try {
          await CaptureRecordEraser(
            _Faulty(c.read(captureEraseStoresProvider), life: life),
            intents: _Intents(life),
          ).erase(w.spec).timeout(_limit);
        } on _Died catch (_) {}
        expect(life.dead, isTrue, reason: 'step $n reached');

        await reopen('acct-a');
        if (n == 0) {
          // Died before the record: nothing was deleted at all.
          expect(records(), isEmpty);
          expect(await snapshot('acct-a'), w.full);
          continue;
        }
        // The start itself dies at a step that moves with n.
        final again = _Life()..dieAt = n % 4;
        await CaptureRecordEraser(
          _Faulty(c.read(captureEraseStoresProvider), life: again),
          intents: _Intents(again),
        ).recover().timeout(_limit);
        await reopen('acct-a');
        await start();
        expect(records(), isEmpty, reason: 'crash at step $n');
        await expectWorld(w.want);
      }
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  /// Leaves [kind] of acct-a dead at durable step [n], reopened as acct-a.
  Future<({CaptureRecordSpec spec, Map<String?, String> want, String full})>
  crashed(String kind, int n) async {
    final w = await world(kind, 'acct-a');
    final life = _Life()..dieAt = n;
    await expectLater(
      CaptureRecordEraser(
        _Faulty(c.read(captureEraseStoresProvider), life: life),
        intents: _Intents(life),
      ).erase(w.spec),
      throwsA(isA<_Died>()),
    );
    await reopen('acct-a');
    expect(records(), hasLength(1));
    return w;
  }

  test('the record holds ids, kind, day and progress, no content', () async {
    final w = await crashed('expense', 1);
    final raw = Hive.box<dynamic>('secure_settings').get(records().single);
    expect((raw as Map).keys.toSet(), {
      'v',
      'kind',
      'day',
      'entry',
      'cand',
      'rev',
      'ledger',
      'step',
    });
    expect('$raw', isNot(contains('market')));
    expect(raw.values, isNot(contains(450)));
    expect(raw['cand'], w.spec.candidateId);
  });

  final broken = <String, Object?>{
    'not a map': 'x',
    'empty': <String, Object?>{},
    'half written': {'v': 1, 'kind': 'water'},
    'unknown version': {
      'v': 2,
      'kind': 'water',
      'day': _dayKey,
      'entry': 'h',
      'ledger': false,
      'step': 0,
    },
    'unknown kind': {
      'v': 1,
      'kind': 'future',
      'day': _dayKey,
      'entry': 'h',
      'ledger': false,
      'step': 0,
    },
    'finance without id': {
      'v': 1,
      'kind': 'expense',
      'day': _dayKey,
      'ledger': true,
      'step': 0,
    },
  };
  for (final e in broken.entries) {
    test('record "${e.key}": nothing is deleted by guess, it is logged and '
        'stays; a sound record next to it still completes', () async {
      final w = await crashed('water', 1);
      const bad = '${_prefix}acct-a::0-bad';
      await Hive.box<dynamic>('secure_settings').put(bad, e.value);
      await reopen('acct-a');
      await start();
      expect(records(), [bad]);
      await expectWorld(w.want);
      final log = c.read(appHealthLoggerProvider).entries;
      expect(log.where((x) => x.tag == 'capture_erase_recovery'), hasLength(1));
      await reopen('acct-a');
      await start();
      expect(records(), [bad], reason: 'tried again, still kept');
      await expectWorld(w.want);
    });
  }

  test('record storage locked: the erase does not begin', () async {
    final w = await world('water', 'acct-a');
    await Hive.box<dynamic>('secure_settings').close();
    EncryptedBoxOpener.debugCipherProvider = () async => null;
    await expectLater(
      c.read(captureRecordEraserProvider).erase(w.spec),
      throwsA(isA<EncryptedBoxKeyUnavailableException>()),
    );
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    expect(await snapshot('acct-a'), w.full);
  });

  test(
    'expense, brain down during the start: the entry goes first (not listed '
    'any more), its share of the day total waits for the next start',
    () async {
      final w = await crashed('expense', 1);
      final stores = c.read(captureEraseStoresProvider);
      expect(await stores.financeEntries(_day), hasLength(2));
      final report = await CaptureRecordEraser(
        _Faulty(stores, brainDown: true),
        intents: const CaptureEraseIntents(),
      ).recover();
      expect(report.left, ['StateError']);
      expect(await stores.financeEntries(_day), hasLength(1));
      expect(records(), hasLength(1));
      await reopen('acct-a');
      await start();
      expect(records(), isEmpty);
      await expectWorld(w.want);
    },
  );

  test('brain down during the start: entry and candidate go, the day total '
      'waits for the next start', () async {
    final w = await crashed('water', 1);
    // Still pending: hidden from lists, although the row is on disk.
    final box = Hive.box<Map>('health_daily_entries');
    int onDisk() => box.keys.where((k) => '$k'.startsWith('acct-a::')).length;
    final repo = c.read(dailyEntryRepositoryProvider);
    expect(onDisk(), 2);
    expect(repo.listEntriesByDate(_day), hasLength(1));
    final inner = ProviderContainer(
      overrides: [
        captureRecordEraserProvider.overrideWithValue(
          CaptureRecordEraser(
            _Faulty(c.read(captureEraseStoresProvider), brainDown: true),
            intents: const CaptureEraseIntents(),
          ),
        ),
      ],
    );
    await inner.read(captureEraseRecoveryProvider).start().timeout(_limit);
    final log = inner.read(appHealthLoggerProvider).entries;
    expect(log.single.tag, 'capture_erase_recovery');
    expect(log.single.data, {
      'left': 1,
      'causes': ['StateError'],
    });
    expect(records(), hasLength(1));
    expect(onDisk(), 1, reason: 'the entry went although the brain is down');
    expect(repo.listEntriesByDate(_day), hasLength(1));
    await reopen('acct-a');
    await start();
    expect(records(), isEmpty);
    await expectWorld(w.want);
  });

  test('a recovery that hangs does not hold the start', () async {
    await crashed('water', 1);
    AccountSwitchBarrier.timeout = const Duration(milliseconds: 20);
    final never = Completer<void>();
    final inner = ProviderContainer(
      overrides: [
        captureRecordEraserProvider.overrideWithValue(
          CaptureRecordEraser(
            _Faulty(
              c.read(captureEraseStoresProvider),
              onWrite: (_) => never.future,
            ),
            intents: const CaptureEraseIntents(),
          ),
        ),
      ],
    );
    await inner.read(captureEraseRecoveryProvider).start().timeout(_limit);
    expect(records(), hasLength(1));
    expect(
      inner.read(appHealthLoggerProvider).entries.single.message,
      'timeout',
    );
    never.complete();
    await pumpEventQueue();
  });

  test(
    'mood said again after the crash is a new statement and stays',
    () async {
      await crashed('mood', 1);
      await write('ruh halim 2');
      await start();
      expect((await cell('mood:$_dayKey'))!.data['value'], 2);
      expect(records(), isEmpty);
    },
  );

  test('erase of a changed past mood, stopped before or after the write: the '
      'old mood is back with its text, and only once', () async {
    for (final n in [1, 2, 3]) {
      final w = await crashed('mood-changed', n);
      await start();
      final data = (await moodData())!;
      expect(data['value'], 4, reason: 'step $n');
      expect(data['note'], 'iyi gündü');
      expect(data['factors'], ['iş']);
      expect(data['source'], 'mood_checkin');
      expect(data.containsKey('replaced'), isFalse);
      // The card is tapped again: the old mood is not taken for the erased one.
      expect(
        await c.read(captureRecordEraserProvider).erase(w.spec),
        CaptureEraseOutcome.erased,
      );
      expect((await moodData())!['value'], 4);
      await close();
      await temp.delete(recursive: true);
      await temp.create();
      await open();
    }
  });

  test('changed twice, the last change is erased and stopped: the change '
      'before it is back and can still be undone', () async {
    ScopeService.setCurrentUserId('acct-a');
    await checkIn();
    final first = (await write('ruh halim 2')).single;
    final second = (await write('ruh halim 5')).single;
    final life = _Life()..dieAt = 1;
    await expectLater(
      CaptureRecordEraser(
        _Faulty(c.read(captureEraseStoresProvider), life: life),
        intents: _Intents(life),
      ).erase(second),
      throwsA(isA<_Died>()),
    );
    await reopen('acct-a');
    await start();
    expect((await moodData())!['value'], 2);
    expect(records(), isEmpty);
    final eraser = c.read(captureRecordEraserProvider);
    expect(await eraser.erase(first), CaptureEraseOutcome.erased);
    expect((await moodData())!['value'], 4);
    expect((await moodData())!['note'], 'iyi gündü');
  });

  for (final n in [1, 2]) {
    test('a change under a newer one is erased and stopped at step $n: the '
        'newer mood stays, undoing it brings the first one back', () async {
      ScopeService.setCurrentUserId('acct-a');
      await checkIn();
      final under = (await write('ruh halim 2')).single;
      final top = (await write('ruh halim 5')).single;
      final life = _Life()..dieAt = n;
      await expectLater(
        CaptureRecordEraser(
          _Faulty(c.read(captureEraseStoresProvider), life: life),
          intents: _Intents(life),
        ).erase(under),
        throwsA(isA<_Died>()),
      );
      await reopen('acct-a');
      await start();
      expect((await moodData())!['value'], 5);
      expect(records(), isEmpty);
      await c.read(captureRecordEraserProvider).erase(top);
      expect((await moodData())!['value'], 4, reason: '2 was erased for good');
    });
  }

  test('an erased mood does not come back when the one said after the crash '
      'is undone', () async {
    await crashed('mood', 1);
    final again = (await write('ruh halim 2')).single;
    await start();
    expect((await moodData())!['value'], 2);
    await c.read(captureRecordEraserProvider).erase(again);
    expect(await moodData(), isNull);
  });

  // Steps of an erase without a ledger: record, call, Drift, Hive, journal,
  // progress, then the total (6), progress (7).
  for (final (n, state) in const [(6, 'not subtracted'), (7, 'subtracted')]) {
    test('total without a ledger, rewritten since the crash ($state): the '
        'entries that are left prove the right total', () async {
      await crashed('expense-ledgersiz', n);
      await write('kahve 30 ₺ harcadım');
      await start();
      expect((await cell(spendingId()))!.data['value'], 150);
      expect(records(), isEmpty);
      await reopen('acct-a');
      await start();
      expect((await cell(spendingId()))!.data['value'], 150);
      // Later erases of that day still end at the right total.
      final tea = (await write('çay 20 ₺ harcadım')).single;
      await c.read(captureRecordEraserProvider).erase(tea);
      expect((await cell(spendingId()))!.data['value'], 150);
    });
  }

  test('total without a ledger that the entries do not explain: not guessed, '
      'the record stays', () async {
    await crashed('expense-ledgersiz', 6);
    await write('kahve 30 ₺ harcadım');
    final x = (await cell(spendingId()))!;
    await c
        .read(brainServiceProvider)
        .repo
        .upsertCell(
          x.copyWith(
            data: {
              ...x.data,
              'base': (x.data['base']! as num) + 77,
              'value': (x.data['value']! as num) + 77,
            },
          ),
        );
    await start();
    expect((await cell(spendingId()))!.data['value'], 677);
    expect(records(), hasLength(1));
  });

  test('progress was saved but the row came back (power loss): deleted again '
      'before the record is cleared', () async {
    final w = await world('water', 'acct-a');
    final box = Hive.box<Map>('health_daily_entries');
    final before = {for (final k in box.keys) k: box.get(k)!};
    final life = _Life()..dieAt = 3; // record, delete, progress 1
    await expectLater(
      CaptureRecordEraser(
        _Faulty(c.read(captureEraseStoresProvider), life: life),
        intents: _Intents(life),
      ).erase(w.spec),
      throwsA(isA<_Died>()),
    );
    final lost = before.keys.toSet().difference(box.keys.toSet()).single;
    await box.put(lost, before[lost]!);
    await reopen('acct-a');
    await start();
    expect(records(), isEmpty);
    expect(Hive.box<Map>('health_daily_entries').containsKey(lost), isFalse);
    await expectWorld(w.want);
  });

  const twins = {
    'water': '250 ml su içtim',
    'sleep': '7 saat uyudum',
    'expense': 'market 450 ₺ harcadım',
  };
  for (final kind in twins.keys) {
    for (final viaRecovery in [false, true]) {
      test(
        'two equal records of $kind, the erase of the first fails at every '
        'step, ${viaRecovery ? 'is finished in the background and' : ''} '
        'tapped again: the second record stays, its own erase works',
        () async {
          Future<(CaptureRecordSpec, CaptureRecordSpec)> two() async {
            await close();
            await temp.delete(recursive: true);
            await temp.create();
            ScopeService.setCurrentUserId('acct-a');
            await open();
            final a = (await write(twins[kind]!)).single;
            final b = (await write(twins[kind]!)).single;
            expect(a.candidateId, isNot(b.candidateId));
            return (a, b);
          }

          var (first, second) = await two();
          final probe = _Life();
          await CaptureRecordEraser(
            _Faulty(c.read(captureEraseStoresProvider), life: probe),
            intents: _Intents(probe),
          ).erase(first);
          final one = await snapshot('acct-a');

          for (var n = 1; n < probe.events - 1; n++) {
            (first, second) = await two();
            final life = _Life()..dieAt = n;
            await expectLater(
              CaptureRecordEraser(
                _Faulty(c.read(captureEraseStoresProvider), life: life),
                intents: _Intents(life),
              ).erase(first),
              throwsA(isA<_Died>()),
            );
            final eraser = c.read(captureRecordEraserProvider);
            if (viaRecovery) expect((await eraser.recover()).completed, 1);
            expect(
              await eraser.erase(first),
              CaptureEraseOutcome.erased,
              reason: 'step $n',
            );
            expect(await snapshot('acct-a'), one, reason: 'step $n');
            await reopen('acct-a');
            await start();
            expect(await snapshot('acct-a'), one, reason: 'step $n, reopened');
            expect(
              await c.read(captureRecordEraserProvider).erase(second),
              CaptureEraseOutcome.erased,
            );
            final s = c.read(captureEraseStoresProvider);
            expect(await s.healthEntries(_day), isEmpty);
            expect(await s.financeEntries(_day), isEmpty);
            expect(records(), isEmpty);
          }
        },
        timeout: const Timeout(Duration(minutes: 3)),
      );
    }
  }

  for (final (kind, text) in const [
    ('expense', 'market 450 ₺ harcadım'),
    ('income', 'maaş 30000 ₺ yattı'),
  ]) {
    test('two equal records of $kind: the first erase fails and stays '
        'pending, the second card takes its own record, the retry of the '
        'first ends with nothing left', () async {
      ScopeService.setCurrentUserId('acct-a');
      final first = (await write(text)).single;
      final second = (await write(text)).single;
      final life = _Life()..dieAt = 1;
      await expectLater(
        CaptureRecordEraser(
          _Faulty(c.read(captureEraseStoresProvider), life: life),
          intents: _Intents(life),
        ).erase(first),
        throwsA(isA<_Died>()),
      );
      final eraser = c.read(captureRecordEraserProvider);
      final s = c.read(captureEraseStoresProvider);
      expect(await eraser.erase(second), CaptureEraseOutcome.erased);
      expect(records(), hasLength(1), reason: 'the first is still pending');
      expect(await s.financeEntries(_day), hasLength(1));
      expect(await eraser.erase(first), CaptureEraseOutcome.erased);
      expect(await s.financeEntries(_day), isEmpty);
      expect(await cell(spendingId()), isNull);
      expect(records(), isEmpty);
    });
  }

  test('total without a ledger: an entry outside the total with exactly the '
      'erased amount is no proof; not guessed, the record stays', () async {
    await crashed('expense-ledgersiz', 7); // already subtracted
    await write('kahve 30 ₺ harcadım');
    await c
        .read(financeRepoProvider)
        .addEntry(DailyFinanceEntry(date: _day, type: 'expense', amount: 450));
    final x = (await cell(spendingId()))!;
    await c
        .read(brainServiceProvider)
        .repo
        .upsertCell(
          x.copyWith(data: {...x.data, 'base': 570.0, 'value': 600.0}),
        );
    await start();
    expect((await cell(spendingId()))!.data['value'], 600);
    expect(records(), hasLength(1));
  });

  test('progress of a record never goes backwards', () async {
    const store = CaptureEraseIntents();
    final key = await store.begin(
      'acct-a',
      const CaptureEraseIntent(kind: 'water', day: _dayKey, entryId: 'h'),
    );
    await store.advance(key, 2);
    await store.advance(key, 1);
    expect((await store.read(key))!.step, 2);
  });

  // Guest -> first account of the device: the REAL adoption runs.
  Future<void> adopt() =>
      HiveService.adoptLegacyProfileAndStreakForCurrentScope();
  Future<List<double>> healthOf(String? user) async {
    final before = ScopeService.currentUserId();
    ScopeService.setCurrentUserId(user);
    final all = await c.read(captureEraseStoresProvider).healthEntries(_day);
    ScopeService.setCurrentUserId(before);
    return [for (final e in all) e.value]..sort();
  }

  for (final sameSession in [true, false]) {
    for (final (kind, text, n) in const [
      ('water', '250 ml su içtim', 1),
      ('water', '250 ml su içtim', 2),
      ('sleep', '7 saat uyudum', 1),
      ('sleep', '7 saat uyudum', 2),
    ]) {
      test(
        'guest erase of $kind died at step $n, first sign-in '
        '${sameSession ? 'in the same session' : 'at the next start'}: the '
        'entry does not come back in the account, the guest day is right',
        () async {
          await write(kind == 'water' ? '500 ml su içtim' : '6 saat uyudum');
          final spec = (await write(text)).single;
          final life = _Life()..dieAt = n;
          await expectLater(
            CaptureRecordEraser(
              _Faulty(c.read(captureEraseStoresProvider), life: life),
              intents: _Intents(life),
            ).erase(spec),
            throwsA(isA<_Died>()),
          );
          final kept = kind == 'water' ? 500.0 : 360.0;
          if (sameSession) {
            ScopeService.setCurrentUserId('acct-a');
          } else {
            await reopen('acct-a');
          }
          await adopt();
          await start();
          expect(await healthOf('acct-a'), [kept]);
          expect(
            Hive.box<Map>(
              'health_daily_entries',
            ).values.where((v) => v['value'] == (kind == 'water' ? 250 : 420)),
            isEmpty,
            reason: 'gone from the disk although the guest never came back',
          );
          ScopeService.setCurrentUserId(null);
          await start();
          expect(records(), isEmpty);
          expect(
            (await cell('$kind:$_dayKey'))!.data['value'],
            kind == 'water' ? 500 : 6,
          );
          final box = Hive.box<Map>('health_daily_entries');
          expect(
            box.values.where(
              (v) => v['value'] == (kind == 'water' ? 250 : 420),
            ),
            isEmpty,
          );
          await reopen('acct-a');
          await adopt();
          expect(await healthOf('acct-a'), [kept]);
        },
      );
    }
  }

  test('guest erase of an expense is pending at the first sign-in: water and '
      'sleep of that day move, nothing stays in both places', () async {
    await write('500 ml su içtim');
    await write('7 saat uyudum');
    final spec = (await write('market 450 ₺ harcadım')).single;
    final life = _Life()..dieAt = 1;
    await expectLater(
      CaptureRecordEraser(
        _Faulty(c.read(captureEraseStoresProvider), life: life),
        intents: _Intents(life),
      ).erase(spec),
      throwsA(isA<_Died>()),
    );
    ScopeService.setCurrentUserId('acct-a');
    await adopt();
    expect(await healthOf('acct-a'), [420.0, 500.0]);
    expect(await healthOf(null), isEmpty);
  });

  test('guest erase of water is pending at the first sign-in: sleep of that '
      'day moves', () async {
    await write('500 ml su içtim');
    await write('7 saat uyudum');
    final spec = (await write('250 ml su içtim')).single;
    final life = _Life()..dieAt = 1;
    await expectLater(
      CaptureRecordEraser(
        _Faulty(c.read(captureEraseStoresProvider), life: life),
        intents: _Intents(life),
      ).erase(spec),
      throwsA(isA<_Died>()),
    );
    ScopeService.setCurrentUserId('acct-a');
    await adopt();
    expect(await healthOf('acct-a'), [420.0, 500.0]);
    expect(await healthOf(null), [500.0]);
  });

  test('guest adoption killed at every marker write: the erased entry never '
      'reaches the account, the other one arrives once', () async {
    for (var die = 0; die < 3; die++) {
      await close();
      await temp.delete(recursive: true);
      await temp.create();
      ScopeService.setCurrentUserId(null);
      await open();
      await write('500 ml su içtim');
      final spec = (await write('250 ml su içtim')).single;
      final life = _Life()..dieAt = 1;
      await expectLater(
        CaptureRecordEraser(
          _Faulty(c.read(captureEraseStoresProvider), life: life),
          intents: _Intents(life),
        ).erase(spec),
        throwsA(isA<_Died>()),
      );
      ScopeService.setCurrentUserId('acct-a');
      var marks = 0;
      Future<void> claim(Future<void> Function(Map<String, dynamic>) save) =>
          GuestDataClaim.claim(
            scope: 'acct-a',
            unit: GuestDataClaim.healthUnit,
            boxes: [Hive.box<Map>('health_daily_entries')],
            decideWith: [Hive.box<Map>('health_daily_entries')],
            readMeta: HiveService.readAppMeta,
            writeMeta: save,
          );
      await expectLater(
        claim((m) async {
          if (marks++ == die) throw const _Died();
          await HiveService.writeAppMeta(m);
        }),
        throwsA(isA<_Died>()),
      );
      await reopen('acct-a');
      await claim(HiveService.writeAppMeta);
      await start();
      expect(await healthOf('acct-a'), [500.0], reason: 'killed at $die');
      ScopeService.setCurrentUserId(null);
      await start();
      expect((await cell('water:$_dayKey'))!.data['value'], 500);
      expect(records(), isEmpty);
    }
  });

  test('a hung recovery does not block the next one', () async {
    await crashed('water', 1);
    await Hive.box<dynamic>('secure_settings').put('${_prefix}guest::1-0', {
      'v': 1,
      'kind': 'water',
      'day': _dayKey,
      'entry': 'gone',
      'ledger': false,
      'step': 0,
    });
    AccountSwitchBarrier.timeout = const Duration(milliseconds: 20);
    final never = Completer<void>();
    final inner = ProviderContainer(
      overrides: [
        captureRecordEraserProvider.overrideWithValue(
          CaptureRecordEraser(
            _Faulty(
              c.read(captureEraseStoresProvider),
              onWrite: (n) => n == 0 ? never.future : Future<void>.value(),
            ),
            intents: const CaptureEraseIntents(),
          ),
        ),
      ],
    );
    await inner.read(captureEraseRecoveryProvider).start().timeout(_limit);
    AccountSwitchBarrier.switchTo(null);
    for (var i = 0; i < 100 && records().length > 1; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(records().single, startsWith('${_prefix}acct-a::'));
    never.complete();
    await pumpEventQueue();
  });

  test('deleting the account drops its records only', () async {
    final box = Hive.box<dynamic>('secure_settings');
    for (final s in ['acct-a', 'acct-ab', 'guest']) {
      await box.put('$_prefix$s::1-0', {'v': 1});
    }
    await HiveService.clearScopeData('acct-a');
    expect(records()..sort(), [
      '${_prefix}acct-ab::1-0',
      '${_prefix}guest::1-0',
    ]);
  });
}
