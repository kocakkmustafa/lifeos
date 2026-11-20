// LIFE-P0-05 — 30 sentetik soru (15 TR + 15 EN): beklenen durum + beklenen
// madde kimlikleri; DEĞİŞMEZ: cevaptaki her madde bir girdi adayına eşlenir ve
// her tarih/tutar o adayla birebir aynıdır → "uydurma tarih/tutar" sayısı 0.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/memory/memory_engine.dart';
import 'package:lifeos/domain/memory/memory_query.dart';
import 'package:lifeos/domain/memory/memory_question_parser.dart';
import 'package:lifeos/domain/today/priority/today_priority_ranker.dart';

// 2026-11-08 Pazar. lastMonth=Eki 1–31; thisMonth=Kas; thisWeek=Kas 2–8;
// upcoming=Kas 8–Ara 8; nextDays(7)=Kas 8–14; lastDays(30)=Eki 10–Kas 8.
final _now = DateTime(2026, 11, 8, 10);

CaptureCandidate _c(
  CandidateKind k,
  String ref,
  String raw,
  DateTime d, {
  double? amount,
  String? unit,
}) => CaptureCandidate(
  kind: k,
  raw: raw,
  amount: amount,
  unit: unit,
  date: d,
  status: CandidateStatus.confirmed,
  provenance: SourceProvenance(
    source: CaptureSource.userManual,
    sourceRef: ref,
    createdAt: DateTime(2026, 10, 1),
    confidence: 1,
    userConfirmed: true,
    confirmedAt: DateTime(2026, 10, 2, 9),
  ),
);

final _all = <CaptureCandidate>[
  _c(
    CandidateKind.bill,
    'b1',
    'Elektrik faturası',
    DateTime(2026, 10, 12),
    amount: 540.5,
    unit: 'TL',
  ),
  _c(
    CandidateKind.bill,
    'b2',
    'İnternet faturası',
    DateTime(2026, 10, 28),
    amount: 299,
    unit: 'TL',
  ),
  _c(CandidateKind.bill, 'b3', 'Su faturası', DateTime(2026, 11, 3)),
  _c(
    CandidateKind.bill,
    'b4',
    'Doğalgaz faturası',
    DateTime(2026, 11, 12),
    amount: 812.25,
    unit: 'TL',
  ),
  _c(CandidateKind.bill, 'b5', 'Telefon faturası', DateTime(2026, 12, 20)),
  _c(CandidateKind.appointment, 'a1', 'Diş randevusu', DateTime(2026, 11, 9)),
  _c(CandidateKind.appointment, 'a2', 'Doktor kontrolü', DateTime(2026, 11, 6)),
  _c(
    CandidateKind.appointment,
    'a3',
    'Muayene randevusu',
    DateTime(2026, 11, 20),
  ),
  _c(
    CandidateKind.warranty,
    'w1',
    'Buzdolabı garantisi',
    DateTime(2026, 11, 25),
  ),
  _c(CandidateKind.warranty, 'w2', 'Telefon garantisi', DateTime(2027, 3, 1)),
  _c(CandidateKind.warranty, 'w3', 'Laptop garantisi', DateTime(2026, 10, 31)),
];

final _noWarranty = [
  for (final c in _all)
    if (c.kind != CandidateKind.warranty) c,
];

class _Case {
  const _Case(this.q, this.expected, {this.noWarranty = false});

  final String q;

  /// null = anlaşılmaz (parser null); 'unsupported'; 'noRecords'; 'none';
  /// aksi hâlde beklenen kaynak başvuruları (sıralı).
  final Object? expected;
  final bool noWarranty;
}

const _tr = <_Case>[
  _Case('Geçen ay hangi faturaları ödedim?', ['b1', 'b2']),
  _Case('Garantisi yaklaşan cihazım var mı?', ['w1']),
  _Case('Bu hafta randevum var mı?', ['a2']),
  _Case('Yarın randevum var mı?', ['a1']),
  _Case('Bu ay kaç faturam var?', ['b3', 'b4']),
  _Case('Önümüzdeki 7 gün içinde faturam var mı?', ['b4']),
  _Case('Son 30 gün faturalarım', ['b1', 'b2', 'b3']),
  _Case('Bugün faturam var mı?', 'none'),
  _Case('Geçen hafta randevum var mı?', 'none'),
  _Case('Tüm garantilerimi listele', ['w3', 'w1', 'w2']),
  _Case('Garantilerim neler?', 'noRecords', noWarranty: true),
  _Case('Garantisi biten cihaz var mı?', null),
  _Case('Garantisi bitmiş / süresi dolan cihaz var mı?', null),
  _Case('Ödemediğim faturalar', null),
  _Case('Randevum yok mu?', null),
  _Case('Bu ay garanti var mı?', 'noRecords', noWarranty: true),
  _Case('Hava nasıl olacak?', null),
  _Case('Geçen ay ne kadar harcadım?', 'unsupported'),
  _Case('Faturalarım için gelecek ay ne yapmalıyım', null),
];

const _en = <_Case>[
  _Case('Which bills did I pay last month?', ['b1', 'b2']),
  _Case('Any upcoming warranties?', ['w1']),
  _Case('Is there an appointment today?', 'none'),
  _Case('How many bills this month?', ['b3', 'b4']),
  _Case('Show appointments this week', ['a2']),
  _Case('appointments tomorrow', ['a1']),
  _Case('What appointments do I have in the next 14 days?', ['a1', 'a3']),
  _Case('Bills over the last 7 days', ['b3']),
  _Case('Warranties last month', ['w3']),
  _Case('List all my invoices', ['b1', 'b2', 'b3', 'b4', 'b5']),
  _Case('Any warranties?', 'noRecords', noWarranty: true),
  _Case(
    'Do I have a warranty ending this month?',
    'noRecords',
    noWarranty: true,
  ),
  _Case('How many warranties are upcoming?', 'noRecords', noWarranty: true),
  _Case("What's the weather?", null),
  _Case('Show unpaid bills', null),
  _Case('Bills for next year', null),
  _Case('Appointments in the last 2 weeks', null),
  _Case('Warranties that have expired', null),
  _Case('Have I paid any bills last month?', ['b1', 'b2']),
  _Case('How much did I spend on bills last month?', 'unsupported'),
];

void main() {
  test('30 sentetik soru: durum + kimlikler + uydurma tarih/tutar = 0', () {
    final cases = [..._tr, ..._en];
    expect(cases, hasLength(greaterThanOrEqualTo(30)));
    expect(cases, hasLength(39));
    final byRef = {for (final c in _all) c.provenance.sourceRef!: c};

    var fabricatedDatesOrAmounts = 0;
    var unmatchedItems = 0;
    var notUnderstood = 0;
    var unsupported = 0;
    var noRecords = 0;
    var answeredItems = 0;

    for (final t in cases) {
      final input = t.noWarranty ? _noWarranty : _all;
      final query = MemoryQuestionParser.parse(t.q, _now);
      if (t.expected == null) {
        expect(query, isNull, reason: t.q);
        notUnderstood++;
        continue;
      }
      expect(query, isNotNull, reason: t.q);
      final answer = MemoryEngine.answer(query!, input, _now);

      switch (t.expected) {
        case 'unsupported':
          expect(answer.status, MemoryAnswerStatus.unsupported, reason: t.q);
          expect(answer.items, isEmpty, reason: t.q);
          unsupported++;
        case 'noRecords':
          expect(answer.status, MemoryAnswerStatus.noRecords, reason: t.q);
          expect(answer.items, isEmpty, reason: t.q);
          noRecords++;
        case 'none':
          expect(answer.status, MemoryAnswerStatus.none, reason: t.q);
          expect(answer.items, isEmpty, reason: t.q);
        case final List<String> refs:
          expect(answer.status, MemoryAnswerStatus.found, reason: t.q);
          expect(
            [for (final i in answer.items) i.sourceId],
            [for (final r in refs) TodayPriorityRanker.sourceIdOf(byRef[r]!)],
            reason: t.q,
          );
          expect(answer.count, refs.length, reason: t.q);
      }

      // DEĞİŞMEZ: her madde bir girdi adayına eşlenir, alanlar birebir aynı.
      final inputById = {
        for (final c in input) TodayPriorityRanker.sourceIdOf(c): c,
      };
      final inputDates = {for (final c in input) c.date};
      final inputAmounts = {for (final c in input) c.amount};
      for (final item in answer.items) {
        answeredItems++;
        final src = inputById[item.sourceId];
        if (src == null) {
          unmatchedItems++;
          continue;
        }
        if (item.date != src.date || !inputDates.contains(item.date)) {
          fabricatedDatesOrAmounts++;
        }
        if (item.amount != src.amount ||
            item.unit != src.unit ||
            !inputAmounts.contains(item.amount)) {
          fabricatedDatesOrAmounts++;
        }
        if (item.raw != src.raw) fabricatedDatesOrAmounts++;
      }
    }

    // Beklenenler sabit sayı (motor çıktısından kopyalanmaz).
    expect(notUnderstood, 11);
    expect(unsupported, 2);
    expect(noRecords, 5);
    expect(answeredItems, greaterThan(0));
    expect(unmatchedItems, 0, reason: 'girdide olmayan madde');
    // Uydurma tarih/tutar sayacı açıkça 0.
    expect(fabricatedDatesOrAmounts, 0, reason: 'uydurma tarih/tutar sayısı');
  });
}
