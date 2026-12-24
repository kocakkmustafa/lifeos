// L2-040 — a capture is written once per capture key: the old surfaces (the
// store that counts) first, then the candidate row; nothing is taken back.
// A cut between the steps is finished by the next commit of the same draft;
// the same draft confirmed twice gives one result.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';
import 'package:lifeos/features/nehir/nehir_yazim.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';

import '../../support/in_memory_capture_candidate_store.dart';

/// Keyed sinks with the contract of the production ones: one record per key
/// and step; every call is logged, every stored record kept per key.
class _KeyedSinks extends KeyedQuickCaptureSinks {
  final calls = <String>[];
  final stored = <String>{};
  final brainLedger = <String, double>{};
  String? failOn;

  void _maybeFail(String step) {
    if (failOn == step) throw StateError('cut at $step');
  }

  @override
  Future<void> addExpense(double amount, String? note, DateTime date) =>
      throw UnsupportedError('unkeyed expense');
  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? note,
    DateTime date,
  ) => throw UnsupportedError('unkeyed finance');
  @override
  Future<void> addHealthEntry(
    String trackerType,
    double value,
    String? unit,
    DateTime date,
  ) => throw UnsupportedError('unkeyed health');
  @override
  Future<void> setMood(int mood, DateTime date) async {
    _maybeFail('mood');
    calls.add('mood:$mood');
  }

  @override
  Future<void> brainIngest(
    CaptureType type,
    double amount,
    DateTime date,
  ) async {
    _maybeFail('brain:${type.name}');
    calls.add('brain:${type.name}:${amount.toInt()}');
  }

  /// Finance keys whose entry was erased since: the sink refuses them.
  final refused = <String>{};

  @override
  Future<bool> addExpenseOnce(
    double amount,
    String? note,
    DateTime date,
    String key,
  ) async {
    _maybeFail('expense');
    if (refused.contains(key)) return false;
    if (stored.add('expense:$key')) calls.add('expense:${amount.toInt()}');
    return true;
  }

  @override
  Future<bool> addFinanceOnce(
    String type,
    double amount,
    String? note,
    DateTime date,
    String key,
  ) async {
    _maybeFail(type);
    if (refused.contains(key)) return false;
    if (stored.add('$type:$key')) calls.add('$type:${amount.toInt()}');
    return true;
  }

  /// Hydration entries that stand (the day's quick-capture water entries).
  final water = <String, double>{};

  /// The water day cell (the sum of [water], kept by [waterCellOnce]).
  double waterCell = 0;

  @override
  Future<bool> addHealthEntryOnce(
    String trackerType,
    double value,
    String? unit,
    DateTime date,
    String key,
  ) async {
    _maybeFail('health');
    // As the real one: look, then write after an await (the box write).
    final had = stored.contains('health:$trackerType:$key');
    await Future<void>.delayed(Duration.zero);
    if (had) return false;
    stored.add('health:$trackerType:$key');
    if (trackerType == 'hydration_ml') water[key] = value;
    calls.add('health:$trackerType:${value.toInt()}');
    return true;
  }

  @override
  Future<void> waterCellOnce(
    double amount,
    DateTime date, {
    required bool fresh,
  }) async {
    _maybeFail('brain:water');
    final sum = water.values.fold<double>(0, (t, v) => t + v);
    if (sum == waterCell) return;
    waterCell = sum;
    calls.add('brain:water:${amount.toInt()}');
  }

  @override
  Future<void> sleepCellOnce(
    double hours,
    DateTime date, {
    required bool fresh,
  }) async {
    _maybeFail('brain:sleep');
    calls.add('brain:sleep:${hours.toInt()}:${fresh ? 'fresh' : 'again'}');
  }

  final moodKeys = <String>[];

  @override
  Future<void> setMoodOnce(int mood, DateTime date, String key) async {
    _maybeFail('mood');
    moodKeys.add(key);
    calls.add('mood:$mood');
  }

  @override
  Future<void> brainIngestOnce(
    CaptureType type,
    double amount,
    DateTime date,
    String key,
  ) async {
    _maybeFail('brain:${type.name}');
    if (brainLedger.containsKey(key)) return;
    brainLedger[key] = amount;
    calls.add('brain:${type.name}:${amount.toInt()}');
  }

  int count(String call) => calls.where((c) => c == call).length;
}

/// The in-memory store with a cut before its write, and a count of removes.
class _CutStore extends InMemoryCaptureCandidateStore {
  bool cutNextWrite = false;
  var removes = 0;

  @override
  Future<CandidateWriteResult> write(
    CaptureCandidate candidate, {
    required String ownerRef,
    bool checkTwin = true,
    bool allowTwin = false,
  }) {
    if (cutNextWrite) {
      cutNextWrite = false;
      throw StateError('cut before the row');
    }
    return super.write(
      candidate,
      ownerRef: ownerRef,
      checkTwin: checkTwin,
      allowTwin: allowTwin,
    );
  }

  @override
  Future<void> remove(String id, {required String ownerRef}) {
    removes++;
    return super.remove(id, ownerRef: ownerRef);
  }
}

final _now = DateTime(2026, 11, 8, 9, 0, 0, 417);
final _day = DateTime(2026, 11, 8);

List<CaptureCandidate> _told(String text, {DateTime? at}) => [
  for (final c in parseCaptureCandidates(text, now: at ?? _now))
    c.confirm(at ?? _now),
];

void main() {
  late _KeyedSinks sinks;
  late _CutStore store;
  late CaptureCommitService service;

  setUp(() {
    sinks = _KeyedSinks();
    store = _CutStore();
    service = CaptureCommitService(
      store: store,
      legacy: QuickCaptureApplyService(sinks),
    );
  });

  Future<CaptureCommitResult> commit(
    List<CaptureCandidate> cs, {
    String ownerRef = 'acct:A',
  }) => service.commit(cs, day: _day, ownerRef: ownerRef, currencyCode: 'TRY');

  test('cut between the old surface and the row: the retry writes the row, '
      'the surface stays one', () async {
    final story = _told('market 85 tl, su 500');
    store.cutNextWrite = true;
    await expectLater(commit(story), throwsStateError);
    // The old store (the one that counts) has the expense; no row yet.
    expect(sinks.count('expense:85'), 1);
    expect(store.length, 0);

    final retry = await commit(story);
    expect(retry.written, 2);
    expect(store.length, 2);
    expect(sinks.count('expense:85'), 1);
    expect(sinks.count('health:hydration_ml:500'), 1);
    expect(sinks.count('brain:water:500'), 1);
    expect(store.removes, 0);
  });

  test('cut inside the old surface (entry written, brain cell not): the '
      'retry leaves one entry', () async {
    final story = _told('su 500');
    sinks.failOn = 'brain:water';
    await expectLater(commit(story), throwsStateError);
    expect(sinks.count('health:hydration_ml:500'), 1);
    expect(store.length, 0);

    sinks.failOn = null;
    final retry = await commit(story);
    expect(retry.written, 1);
    expect(sinks.count('health:hydration_ml:500'), 1);
    // The cell is finished by the retry: the amount is not lost from it.
    expect(sinks.waterCell, 500);
    expect(store.length, 1);
    expect(store.removes, 0);
  });

  test('a failing surface leaves no row and takes nothing back', () async {
    final story = _told('market 85 tl');
    sinks.failOn = 'expense';
    await expectLater(commit(story), throwsStateError);
    expect(store.length, 0);
    expect(store.removes, 0);

    sinks.failOn = null;
    expect((await commit(story)).written, 1);
    expect(sinks.count('expense:85'), 1);
  });

  test('the same story told twice gives one result', () async {
    final story = _told('market 85 tl, su 500, kahve 2 fincan');
    final first = await commit(story);
    expect(first.written, 3);
    final callsAfterFirst = List.of(sinks.calls);

    final second = await commit(story);
    expect(second.written, 0);
    expect(second.duplicates, 3);
    expect(sinks.calls, callsAfterFirst);
    expect(store.length, 3);
  });

  test('the same draft restored with whole seconds (draft store) is the same '
      'capture', () async {
    final story = _told('market 85 tl');
    store.cutNextWrite = true;
    await expectLater(commit(story), throwsStateError);

    final c = story.single;
    final p = c.provenance;
    DateTime seconds(DateTime t) => DateTime.fromMillisecondsSinceEpoch(
      t.millisecondsSinceEpoch ~/ 1000 * 1000,
    );
    final restored = CaptureCandidate(
      kind: c.kind,
      raw: c.raw,
      amount: c.amount,
      unit: c.unit,
      date: c.date,
      status: c.status,
      provenance: SourceProvenance(
        source: p.source,
        createdAt: seconds(p.createdAt),
        confidence: p.confidence,
        userConfirmed: true,
        confirmedAt: seconds(p.confirmedAt!),
      ),
    );
    expect((await commit([restored])).written, 1);
    expect(sinks.count('expense:85'), 1);
    expect(store.length, 1);
  });

  test('two tellings at different times are two records', () async {
    expect((await commit(_told('su 250'))).written, 1);
    final later = _now.add(const Duration(minutes: 2));
    expect((await commit(_told('su 250', at: later))).written, 1);
    expect(sinks.count('health:hydration_ml:250'), 2);
    expect(store.length, 2);
  });

  test('two equal lines of one message stay two records, and a retry of '
      'that message adds none', () async {
    final story = _told('su 250, su 250');
    expect(story, hasLength(2));
    expect((await commit(story)).written, 2);
    expect(sinks.count('health:hydration_ml:250'), 2);
    final again = await commit(story);
    expect(again.written, 0);
    expect(sinks.count('health:hydration_ml:250'), 2);
    expect(store.length, 2);
  });

  test('a brain-only kind (caffeine) is keyed too', () async {
    final story = _told('kahve 2 fincan');
    store.cutNextWrite = true;
    await expectLater(commit(story), throwsStateError);
    expect((await commit(story)).written, 1);
    expect(sinks.count('brain:caffeine:2'), 1);
  });

  test('the key binds the owner: the same draft of another owner is its own '
      'capture', () async {
    final story = _told('market 85 tl');
    expect((await commit(story)).written, 1);
    expect((await commit(story, ownerRef: 'acct:B')).written, 1);
    expect(sinks.count('expense:85'), 2);
    expect(
      surfaceKey('acct:A', 'capture:x'),
      isNot(surfaceKey('acct:B', 'capture:x')),
    );
  });

  test('a capture with its own source reference keeps it; the row of a '
      'draft carries the capture key', () async {
    final story = _told('su 500');
    await commit(story);
    final row = (await store.confirmedFor('acct:A')).single;
    expect(row.provenance.sourceRef, startsWith(captureKeyPrefix));
    expect(
      row.provenance.sourceRef,
      captureKey(story.single, ownerRef: 'acct:A'),
    );

    final withRef = CaptureCandidate(
      kind: CandidateKind.expense,
      raw: 'dekont 450 tl',
      amount: 450,
      unit: 'tl',
      provenance: SourceProvenance(
        source: CaptureSource.importCsv,
        sourceRef: 'sha:r-1',
        createdAt: _now,
        confidence: 1,
      ),
    ).confirm(_now);
    expect(withCaptureKey(withRef, ownerRef: 'acct:A'), same(withRef));
  });

  test('a value the surface refuses writes nothing anywhere', () async {
    final sleep = CaptureCandidate(
      kind: CandidateKind.sleep,
      raw: 'uyku 30 saat',
      amount: 30,
      unit: 'saat',
      provenance: SourceProvenance(
        source: CaptureSource.userManual,
        createdAt: _now,
        confidence: 1,
      ),
    ).confirm(_now);
    final r = await commit([sleep]);
    expect(r.outcomes.single, CandidateWriteOutcome.notPersistable);
    expect(r.written, 0);
    expect(sinks.calls, isEmpty);
    expect(store.length, 0);
    expect(store.removes, 0);
  });

  group('review round 1', () {
    NehirTaslak draft(CaptureCandidate c, int n) => NehirTaslak(
      id: n,
      metin: 'su 250, su 250',
      aday: c,
      varsayilanGun: _day,
      kontrolEdildi: true,
      kaliciId: 'draft-$n',
    );

    Future<NehirYazimSonucu> nehir(NehirTaslak t) => nehirYaz(
      commit: service,
      ownerRef: 'acct:A',
      paraBirimi: () async => 'TRY',
      taslak: t,
      simdi: _now,
    );

    test('Nehir: two equal lines of one message (each draft committed alone) '
        'are both kept; the same draft again adds none', () async {
      final lines = parseCaptureCandidates('su 250, su 250', now: _now);
      expect(lines, hasLength(2));
      final a = draft(lines[0], 1);
      final b = draft(lines[1], 2);
      expect(await nehir(a), NehirYazimSonucu.yazildi);
      expect(await nehir(b), NehirYazimSonucu.yazildi);
      expect(sinks.count('health:hydration_ml:250'), 2);
      expect(sinks.waterCell, 500);
      expect(store.length, 2);
      expect(await nehir(b), NehirYazimSonucu.tekrar);
      expect(sinks.count('health:hydration_ml:250'), 2);
      expect(store.length, 2);
    });

    test(
      'an account switch between the tap and the commit writes nothing',
      () async {
        var current = 'acct:A';
        final guarded = CaptureCommitService(
          store: store,
          legacy: QuickCaptureApplyService(sinks),
          currentOwner: () => current,
        );
        current = 'acct:B';
        await expectLater(
          guarded.commit(
            _told('market 85 tl, su 500'),
            day: _day,
            ownerRef: 'acct:A',
            currencyCode: 'TRY',
          ),
          throwsA(isA<BackupOperationCancelled>()),
        );
        expect(sinks.calls, isEmpty);
        expect(store.length, 0);
        current = 'acct:A';
        expect(
          (await guarded.commit(
            _told('market 85 tl'),
            day: _day,
            ownerRef: 'acct:A',
            currencyCode: 'TRY',
          )).written,
          1,
        );
      },
    );

    test('two concurrent commits of the same draft give one record and one '
        'water amount', () async {
      final story = _told('su 500');
      final both = await Future.wait([commit(story), commit(story)]);
      expect(both.map((r) => r.written).fold<int>(0, (a, b) => a + b), 1);
      expect(both.map((r) => r.duplicates).fold<int>(0, (a, b) => a + b), 1);
      expect(sinks.count('health:hydration_ml:500'), 1);
      expect(sinks.waterCell, 500);
      expect(store.length, 1);
    });

    test(
      'a finance entry the surface refuses (erased since) writes no row',
      () async {
        final story = _told('market 85 tl');
        final key = surfaceKey(
          'acct:A',
          captureKey(story.single, ownerRef: 'acct:A'),
        );
        sinks.refused.add(key);
        final r = await commit(story);
        expect(r.written, 0);
        expect(r.outcomes.single, CandidateWriteOutcome.notPersistable);
        expect(store.length, 0);
      },
    );

    test('a mood is set with its capture key (the controller skips a key it '
        'already holds)', () async {
      final story = _told('ruh halim 4');
      store.cutNextWrite = true;
      await expectLater(commit(story), throwsStateError);
      expect((await commit(story)).written, 1);
      expect(sinks.moodKeys, hasLength(2));
      expect(sinks.moodKeys.toSet(), hasLength(1));
      expect(
        sinks.moodKeys.first,
        surfaceKey('acct:A', captureKey(story.single, ownerRef: 'acct:A')),
      );
    });
  });
}
