// L2-053 — Nehir splits a mixed message at the router's borders: a question
// in the same sentence chain never drops the record, a plan's amount never
// becomes a record card, a day said in a question never moves a record.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/nehir/nehir_niyet.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';

final _now = DateTime(2026, 12, 23, 15);

/// As the Nehir screen does it: parse, then put the days on.
NehirAyrim _ayir(String text, {String dil = 'tr'}) => nehirAyir(
  text,
  _now,
  dil: dil,
  adayla: (metin, d) => nehirGunleri(
    parseCaptureCandidates(metin, now: _now, languageCode: d),
    seciliGun: _now,
    bugun: _now,
    languageCode: d,
    dayOf: (raw, {sleep = false}) =>
        captureDayOf(raw, now: _now, sleep: sleep, languageCode: d),
  ),
);

Iterable<CaptureCandidate> _kayitlar(NehirAyrim a) =>
    a.adaylar.where((c) => c.kind != CandidateKind.unknown);

void main() {
  test('a question after a full stop keeps the record and its day', () {
    final a = _ayir('Dün 300 lira harcadım. Bu ay ne kadar oldu?');
    final k = _kayitlar(a).toList();
    expect(k, hasLength(1), reason: '${a.adaylar}');
    expect(k.single.kind, CandidateKind.expense);
    expect(k.single.amount, 300);
    expect(k.single.date, DateTime(2026, 12, 22));
    expect(a.soru, isNotNull);
  });

  test('a question after "ama" keeps the record', () {
    final a = _ayir('dün 300 lira harcadım ama bu ay ne kadar oldu');
    expect(_kayitlar(a).map((c) => c.amount), [300]);
    expect(a.soru, isNotNull);
  });

  test('the amount of a plan part is no record card', () {
    final a = _ayir('kahve aldım ama yarın 200 lira harcayacağım');
    expect(_kayitlar(a).where((c) => c.amount == 200), isEmpty);
    final b = _ayir('Yarın markete gideceğim, 300 lira.');
    expect(_kayitlar(b).where((c) => c.amount == 300), isEmpty);
  });

  test('two record parts the parser joins stay one record', () {
    final a = _ayir('Markete gittim, 300 lira tuttu. Bu ay ne kadar oldu?');
    expect(_kayitlar(a).map((c) => c.amount), [300], reason: '${a.adaylar}');
  });

  test('a bill with its date part before it stays', () {
    final a = _ayir(
      '12 Kasım, internet faturası 312 TL. Bu ay ne kadar ödedim?',
    );
    expect(_kayitlar(a).map((c) => c.amount), [312], reason: '${a.adaylar}');
  });

  test('a day said in the question never moves the record', () {
    final a = _ayir('Dün, ne kadar harcadım? Kahveye 50 lira verdim.');
    final k = _kayitlar(a).toList();
    expect(k.map((c) => c.amount), [50]);
    expect(k.single.date, isNot(DateTime(2026, 12, 22)));
  });

  test('a day word or a short word of a question never drops the record', () {
    final a = _ayir(
      'Bugün markete 300 lira verdim. Bugün, toplam ne kadar harcadım?',
    );
    expect(_kayitlar(a).map((c) => c.amount), [300], reason: '${a.adaylar}');
    final b = _ayir('Bought cookies 5 dollars, ok?', dil: 'en');
    expect(_kayitlar(b).map((c) => c.amount), [5], reason: '${b.adaylar}');
  });

  group('the day of a record said in another part (router day)', () {
    test('a day sentence alone after the record dates it in Nehir too', () {
      final a = _ayir('300 lira harcadım. Dün. Bu ay ne kadar oldu?');
      final k = _kayitlar(a).single;
      expect(k.date, DateTime(2026, 12, 22));
    });
    test('a negation before the record gives its day in Nehir', () {
      final a = _ayir('Dün kahve içmedim ama çay aldım 20 lira.');
      final k = _kayitlar(a).single;
      expect(k.date, DateTime(2026, 12, 22));
    });
  });
}
