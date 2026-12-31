// LIFE-P0-03 — onay → yazım: tek onaydan hem kalıcı aday deposu hem (ölçüm/finans
// türlerinde) mevcut yüzeyler; çift-yazma yazım anında; hata geri alınır.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';

import '../../support/in_memory_capture_candidate_store.dart';
import '../../helpers/health_value_gate_fake.dart';

class _Sinks implements QuickCaptureSinks {
  final calls = <String>[];
  Object? failOn;

  void _rec(String c) {
    if (failOn == c) throw StateError('sink down: $c');
    calls.add(c);
  }

  @override
  Future<void> addExpense(double amount, String? note, DateTime date) async =>
      _rec('expense:${amount.toInt()}');
  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? note,
    DateTime date,
  ) async => _rec('$type:${amount.toInt()}');
  @override
  Future<void> addHealthEntry(
    String trackerType,
    double value,
    String? unit,
    DateTime date,
  ) async => _rec('health:$trackerType:${value.toInt()}');
  @override
  Future<void> setMood(int mood, DateTime date) async => _rec('mood:$mood');
  @override
  Future<void> brainIngest(
    CaptureType type,
    double amount,
    DateTime date,
  ) async => _rec('brain:${type.name}:${amount.toInt()}');
}

final _now = DateTime(2026, 11, 8, 9);
final _day = DateTime(2026, 11, 8);

/// A telling at [at] (default [_now]). Two tellings of the same words are
/// two drafts only when they were made at different times (L2-040: the same
/// draft confirmed twice is one capture).
List<CaptureCandidate> _parseConfirmed(String text, {DateTime? at}) => [
  for (final c in parseCaptureCandidates(text, now: at ?? _now))
    if (c.missingFields.isEmpty) c.confirm(at ?? _now) else c,
];

final _later = _now.add(const Duration(minutes: 3));

CaptureCandidate _csvExpense(String ref) => CaptureCandidate(
  kind: CandidateKind.expense,
  raw: 'dekont 450 tl',
  amount: 450,
  unit: 'tl',
  provenance: SourceProvenance(
    source: CaptureSource.importCsv,
    sourceRef: ref,
    createdAt: _now,
    confidence: 1,
  ),
).confirm(_now);

void main() {
  late _Sinks sinks;
  late InMemoryCaptureCandidateStore store;
  late CaptureCommitService service;

  setUp(() {
    sinks = _Sinks();
    store = InMemoryCaptureCandidateStore();
    service = CaptureCommitService(
      store: store,
      legacy: QuickCaptureApplyService(sinks),
    );
  });

  Future<CaptureCommitResult> commit(
    List<CaptureCandidate> cs, {
    String ownerRef = 'acct:A',
    String? currency = 'TRY',
    Set<int> allowTwinAt = const {},
  }) => service.commit(
    cs,
    day: _day,
    ownerRef: ownerRef,
    currencyCode: currency,
    allowTwinAt: allowTwinAt,
  );

  test(
    '§5.4/1: "Kahve 85, su 500, 12 Kasım fatura" → üç aday, tek onay',
    () async {
      final cs = _parseConfirmed('Kahve 85, su 500, 12 Kasım fatura');
      expect(cs.map((c) => c.kind), [
        CandidateKind.expense,
        CandidateKind.water,
        CandidateKind.bill,
      ]);
      // Onaydan ÖNCE hiçbir yerde kesin kayıt yok.
      expect(store.length, 0);
      expect(sinks.calls, isEmpty);

      final r = await commit(cs);
      expect(r.written, 3);
      expect(store.length, 3);
      // Ölçüm/finans mevcut yüzeye gider; fatura yalnız aday deposuna (finans
      // kaydı değildir).
      expect(sinks.calls, contains('expense:85'));
      expect(sinks.calls.any((c) => c.startsWith('health:')), isTrue);
      expect(sinks.calls.any((c) => c.contains('bill')), isFalse);
      expect(sinks.calls.length, 3); // expense, water health, water brain
    },
  );

  test('onaysız ya da eksik alanlı aday hiçbir yere yazılmaz', () async {
    final raw = parseCaptureCandidates('su faturası, kahve 3', now: _now);
    final r = await commit(raw); // hiçbiri confirm edilmedi
    expect(r.written, 0);
    expect(store.length, 0);
    expect(sinks.calls, isEmpty);
    expect(r.outcomes, [null, null]);
  });

  test(
    '§5.4/2: aynı kaynak iki kez → ikincisi reddedilir, bakiye bir kez',
    () async {
      final first = await commit([_csvExpense('sha:receipt-1')]);
      expect(first.written, 1);
      final second = await commit([_csvExpense('sha:receipt-1')]);
      expect(second.written, 0);
      expect(second.duplicates, 1);
      expect(sinks.calls.where((c) => c == 'expense:450').length, 1);
      expect(store.length, 1);
    },
  );

  test(
    'olası ikiz yazılmaz; kullanıcı karar verince bir kez eklenir',
    () async {
      final a = _parseConfirmed('elektrik faturası 450 tl 15 Kasım');
      final b = _parseConfirmed(
        'elektrik faturası 450 tl 15 Kasım',
        at: _later,
      );
      expect((await commit(a)).written, 1);

      final held = await commit(b);
      expect(held.written, 0);
      expect(held.heldTwins, [0]);
      expect(store.length, 1);

      final forced = await commit(b, allowTwinAt: {0});
      expect(forced.written, 1);
      expect(store.length, 2);
    },
  );

  test('ölçümler meşru biçimde tekrarlanır (ikiz sorulmaz)', () async {
    expect((await commit(_parseConfirmed('su 250'))).written, 1);
    final again = await commit(_parseConfirmed('su 250', at: _later));
    expect(again.written, 1);
    expect(again.heldTwins, isEmpty);
  });

  test(
    'aşağı akış yazımı patlarsa aday satırı yazılmaz; yeniden deneme temiz',
    () async {
      sinks.failOn = 'expense:85';
      final cs = _parseConfirmed('market 85 tl');
      await expectLater(commit(cs), throwsStateError);
      expect(store.length, 0);

      sinks.failOn = null;
      final retry = await commit(cs);
      expect(retry.written, 1);
      expect(store.length, 1);
      expect(sinks.calls.where((c) => c == 'expense:85').length, 1);
    },
  );

  test('para birimi profille çelişirse HİÇBİR satır yazılmaz', () async {
    final cs = _parseConfirmed('su 500, kahve 85 usd');
    await expectLater(commit(cs), throwsA(isA<CaptureCurrencyChanged>()));
    expect(store.length, 0);
    expect(sinks.calls, isEmpty);
  });

  test('açık para birimi eşleşirse yazılır (dönüştürme yok)', () async {
    final r = await commit(_parseConfirmed('market 85 tl'));
    expect(r.written, 1);
    expect(sinks.calls, contains('expense:85'));
  });

  test('farklı sahip aynı kaynağı yazabilir (hesap izolasyonu)', () async {
    expect((await commit([_csvExpense('row-1')])).written, 1);
    final other = await commit([_csvExpense('row-1')], ownerRef: 'acct:B');
    expect(other.written, 1);
  });

  test(
    'toplu girdide sourceRef parçalara ayrılır (kendi parçaları ikiz sayılmaz)',
    () async {
      final cs = [
        for (final c in parseCaptureCandidates(
          'su 500, kahve 3',
          now: _now,
          source: CaptureSource.importCsv,
          sourceRef: 'file-1',
        ))
          c.confirm(_now),
      ];
      expect(cs.map((c) => c.provenance.sourceRef), ['file-1#0', 'file-1#1']);
      final r = await commit(cs);
      expect(r.written, 2);
      expect(r.outcomes, everyElement(CandidateWriteOutcome.written));
    },
  );

  test(
    'para birimi yardımcıları: işaret yoksa profil geçerli; çelişki/desteksiz false',
    () {
      CaptureCandidate c(String t) =>
          parseCaptureCandidates(t, now: _now).first;
      expect(captureCandidateCurrencyMatches(c('kahve 85'), 'TRY'), isTrue);
      expect(captureCandidateCurrencyMatches(c('kahve 85 tl'), 'TRY'), isTrue);
      expect(
        captureCandidateCurrencyMatches(c('kahve 85 usd'), 'TRY'),
        isFalse,
      );
      expect(captureCandidateCurrencyMatches(c('kahve 85 usd'), null), isFalse);
      expect(
        captureCandidateCurrencyMatches(c('fatura 450 gbp 3 Aralık'), 'TRY'),
        isFalse,
      );
      expect(
        captureCandidateCurrencyMatches(
          c('elektrik faturası 450 usd 3 Aralık'),
          'USD',
        ),
        isTrue,
      );
      // Para birimi taşımayan türler etkilenmez.
      expect(captureCandidateCurrencyMatches(c('su 500'), null), isTrue);
      expect(captureCandidateNeedsCurrencyContext(c('market 85 tl')), isTrue);
      expect(captureCandidateNeedsCurrencyContext(c('su 500')), isFalse);
    },
  );

  test(
    'fiş taraması: aynı fişin ikinci taraması ikiz olarak tutulur (bakiye bir kez)',
    () async {
      CaptureCandidate scan([DateTime? at]) =>
          CaptureCandidate.fromCapturedEntry(
            const CapturedEntry(
              type: CaptureType.expense,
              raw: 'MIGROS 85.50',
              amount: 85.5,
              unit: 'tl',
            ),
            createdAt: at ?? _now,
            source: CaptureSource.photoOcr,
            date: DateTime(2026, 11, 7),
          ).confirm(_now);

      expect((await commit([scan()])).written, 1);
      final second = await commit([scan(_later)]);
      expect(second.written, 0);
      expect(second.heldTwins, [0]);
      expect(sinks.calls.where((c) => c == 'expense:85').length, 1);
    },
  );

  test(
    'mevcut yüzey değeri reddederse (>24 saat uyku) aday satırı da kalmaz',
    () async {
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
      expect(r.written, 0);
      expect(store.length, 0);
      expect(r.outcomes.single, CandidateWriteOutcome.notPersistable);
      expect(sinks.calls, isEmpty);
    },
  );

  test('L2-173: without the consent the health value of a telling is left '
      'out and said, the rest is written; a later yes writes it', () async {
    final asked = bindFakeHealthGate();
    final cs = _parseConfirmed('Kahve 85, su 500, 12 Kasım fatura');
    final r = await commit(cs);
    expect((r.written, r.healthRefused), (2, true));
    expect(r.outcomes[1], CandidateWriteOutcome.notPersistable);
    expect(sinks.calls, ['expense:85']);
    expect(store.length, 2);
    expect(asked.asked, hasLength(1));
    asked.yes = true;
    final again = await commit([cs[1]]);
    expect((again.written, again.healthRefused), (1, false));
    expect(sinks.calls.any((c) => c.startsWith('health:')), isTrue);
  });
}
