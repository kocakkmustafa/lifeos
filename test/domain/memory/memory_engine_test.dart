// LIFE-P0-05 — motor: durumlar, sınırlar, sıralama, gün sınırları, sahip
// kapsamı (servis üzerinden) ve onaysız aday savunması.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/application/memory/memory_query_service.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/memory/memory_engine.dart';
import 'package:lifeos/domain/memory/memory_query.dart';
import 'package:lifeos/domain/today/priority/today_priority_ranker.dart';

import '../../support/in_memory_capture_candidate_store.dart';

CaptureCandidate cand(
  CandidateKind kind,
  String raw,
  DateTime? date,
  String ref, {
  double? amount,
  String? unit,
  CandidateStatus status = CandidateStatus.confirmed,
  bool userConfirmed = true,
  bool withConfirmedAt = true,
}) => CaptureCandidate(
  kind: kind,
  raw: raw,
  amount: amount,
  unit: unit,
  date: date,
  status: status,
  provenance: SourceProvenance(
    source: CaptureSource.userManual,
    sourceRef: ref,
    createdAt: DateTime(2026, 10, 1),
    confidence: 1,
    userConfirmed: userConfirmed,
    confirmedAt: withConfirmedAt ? DateTime(2026, 10, 2, 9) : null,
  ),
);

MemoryQuery q(
  MemoryTopic t, [
  MemoryPeriod p = MemoryPeriod.all,
  MemoryIntent i = MemoryIntent.list,
]) => MemoryQuery(topic: t, period: p, intent: i);

List<String> raws(MemoryAnswer a) => [for (final i in a.items) i.raw];

class _ThrowingStore implements CaptureCandidateStore {
  var reads = 0;
  @override
  Future<List<CaptureCandidate>> confirmedFor(String ownerRef) async {
    reads++;
    throw StateError('sqlite: secret internals');
  }

  @override
  Future<void> remove(String id, {required String ownerRef}) async {}

  @override
  Future<CandidateWriteResult> write(
    CaptureCandidate candidate, {
    required String ownerRef,
    bool checkTwin = true,
    bool allowTwin = false,
  }) async => throw UnimplementedError();
}

void main() {
  final now = DateTime(2026, 11, 8, 10);

  group('durumlar ve sınırlar', () {
    test('found / none / noRecords / unsupported', () {
      final list = [
        cand(CandidateKind.bill, 'Elektrik', DateTime(2026, 10, 12), 'b1'),
      ];
      final found = MemoryEngine.answer(
        q(MemoryTopic.bill, const MemoryPeriod(MemoryPeriodKind.lastMonth)),
        list,
        now,
      );
      expect(found.status, MemoryAnswerStatus.found);
      expect(found.count, 1);

      final none = MemoryEngine.answer(
        q(MemoryTopic.bill, const MemoryPeriod(MemoryPeriodKind.today)),
        list,
        now,
      );
      expect(none.status, MemoryAnswerStatus.none);
      expect(none.items, isEmpty);

      final noRecords = MemoryEngine.answer(q(MemoryTopic.warranty), list, now);
      expect(noRecords.status, MemoryAnswerStatus.noRecords);

      final unsupported = MemoryEngine.answer(
        q(MemoryTopic.finance),
        list,
        now,
      );
      expect(unsupported.status, MemoryAnswerStatus.unsupported);
      expect(unsupported.items, isEmpty);
    });

    test('sınırlar: fatura daima ödeme durumu yok; garanti bitiş tarihi', () {
      final bill = MemoryEngine.answer(q(MemoryTopic.bill), const [], now);
      expect(bill.limits, contains(MemoryLimit.onlyConfirmed));
      // Fatura cevabında ödeme-durumu sınırı her durumda ve ilk sırada.
      expect(bill.limits.first, MemoryLimit.billNoPaymentStatus);
      for (final status in [MemoryAnswerStatus.noRecords]) {
        expect(bill.status, status);
      }
      final billFound = MemoryEngine.answer(
        const MemoryQuery(
          topic: MemoryTopic.bill,
          period: MemoryPeriod(MemoryPeriodKind.lastMonth),
          intent: MemoryIntent.exists,
        ),
        [cand(CandidateKind.bill, 'Elektrik', DateTime(2026, 10, 12), 'b1')],
        now,
      );
      expect(billFound.status, MemoryAnswerStatus.found);
      expect(billFound.limits.first, MemoryLimit.billNoPaymentStatus);
      final warranty = MemoryEngine.answer(
        q(MemoryTopic.warranty),
        const [],
        now,
      );
      expect(warranty.limits, contains(MemoryLimit.warrantyDateIsEnd));
      expect(warranty.limits, isNot(contains(MemoryLimit.billNoPaymentStatus)));
      final appt = MemoryEngine.answer(
        q(MemoryTopic.appointment),
        const [],
        now,
      );
      expect(appt.limits, [MemoryLimit.onlyConfirmed]);
    });

    test('madde alanları kayıttan birebir; tutar yuvarlanmaz', () {
      final c = cand(
        CandidateKind.bill,
        'Su',
        DateTime(2026, 11, 3),
        'b3',
        amount: 123.456,
        unit: 'TL',
      );
      final a = MemoryEngine.answer(q(MemoryTopic.bill), [c], now);
      final item = a.items.single;
      expect(item.amount, 123.456);
      expect(item.unit, 'TL');
      expect(item.date, c.date);
      expect(item.raw, 'Su');
      expect(item.sourceId, TodayPriorityRanker.sourceIdOf(c));
      expect(item.confirmedAt, c.provenance.confirmedAt);
    });

    test(
      'sıralama deterministik: tarih, sonra kaynak kimliği; girdi sırası etkisiz',
      () {
        final d = DateTime(2026, 11, 3);
        final a = cand(CandidateKind.bill, 'A', d, 'ref-a');
        final b = cand(CandidateKind.bill, 'B', d, 'ref-b');
        final c = cand(CandidateKind.bill, 'C', DateTime(2026, 10, 1), 'ref-c');
        final one = MemoryEngine.answer(q(MemoryTopic.bill), [b, a, c], now);
        final two = MemoryEngine.answer(q(MemoryTopic.bill), [c, a, b], now);
        expect(raws(one), ['C', 'A', 'B']);
        expect(raws(two), raws(one));
      },
    );
  });

  group('savunma: onaysız/reddedilmiş', () {
    test('reddedilmiş, onaysız ve onay anı olmayan aday cevaba girmez', () {
      final d = DateTime(2026, 11, 3);
      final list = [
        cand(CandidateKind.bill, 'ok', d, 'ok'),
        cand(
          CandidateKind.bill,
          'rejected',
          d,
          'r',
          status: CandidateStatus.rejected,
        ),
        cand(
          CandidateKind.bill,
          'pending',
          d,
          'p',
          status: CandidateStatus.pending,
        ),
        cand(CandidateKind.bill, 'noflag', d, 'n', userConfirmed: false),
        cand(CandidateKind.bill, 'noat', d, 't', withConfirmedAt: false),
      ];
      expect(raws(MemoryEngine.answer(q(MemoryTopic.bill), list, now)), ['ok']);
    });

    test('yalnız onaysızlar varsa noRecords (bilmiyorum)', () {
      final list = [
        cand(
          CandidateKind.bill,
          'pending',
          DateTime(2026, 11, 3),
          'p',
          status: CandidateStatus.pending,
        ),
      ];
      expect(
        MemoryEngine.answer(q(MemoryTopic.bill), list, now).status,
        MemoryAnswerStatus.noRecords,
      );
    });
  });

  group('gün sınırları', () {
    MemoryAnswer lastMonth(DateTime n, List<DateTime> dates) =>
        MemoryEngine.answer(
          q(MemoryTopic.bill, const MemoryPeriod(MemoryPeriodKind.lastMonth)),
          [
            for (var i = 0; i < dates.length; i++)
              cand(CandidateKind.bill, 'd$i', dates[i], 'x$i'),
          ],
          n,
        );

    test('geçen ay: Ocak → Aralık (yıl atlar)', () {
      final a = lastMonth(DateTime(2026, 1, 15), [
        DateTime(2025, 11, 30),
        DateTime(2025, 12, 1),
        DateTime(2025, 12, 31),
        DateTime(2026, 1, 1),
      ]);
      expect(raws(a), ['d1', 'd2']);
    });

    test('ay başı/sonu: 1 Mart’ta geçen ay = Şubat (28 gün)', () {
      final a = lastMonth(DateTime(2026, 3, 1, 0, 5), [
        DateTime(2026, 1, 31),
        DateTime(2026, 2, 1),
        DateTime(2026, 2, 28),
        DateTime(2026, 3, 1),
      ]);
      expect(raws(a), ['d1', 'd2']);
    });

    test('ay sonu: 31 Aralık gece yarısına yakın "bu ay" hâlâ Aralık', () {
      final a = MemoryEngine.answer(
        q(MemoryTopic.bill, const MemoryPeriod(MemoryPeriodKind.thisMonth)),
        [
          cand(CandidateKind.bill, 'dec', DateTime(2026, 12, 31), 'a'),
          cand(CandidateKind.bill, 'jan', DateTime(2027, 1, 1), 'b'),
        ],
        DateTime(2026, 12, 31, 23, 59),
      );
      expect(raws(a), ['dec']);
    });

    test('hafta pazartesi başlar; pazar günü "bu hafta" geriye 6 gün', () {
      // 8 Kasım 2026 Pazar → hafta 2..8 Kasım.
      final a = MemoryEngine.answer(
        q(
          MemoryTopic.appointment,
          const MemoryPeriod(MemoryPeriodKind.thisWeek),
        ),
        [
          cand(CandidateKind.appointment, 'sun1', DateTime(2026, 11, 1), 'a'),
          cand(CandidateKind.appointment, 'mon', DateTime(2026, 11, 2), 'b'),
          cand(CandidateKind.appointment, 'sun8', DateTime(2026, 11, 8), 'c'),
          cand(CandidateKind.appointment, 'mon9', DateTime(2026, 11, 9), 'd'),
        ],
        now,
      );
      expect(raws(a), ['mon', 'sun8']);
    });

    test('DST günü: yerel takvim günü; yarın = ertesi takvim günü', () {
      // Avrupa/ABD DST geçişlerine denk gelen günler; gün numarası y/m/d.
      for (final day in [
        DateTime(2026, 3, 29),
        DateTime(2026, 3, 8),
        DateTime(2026, 10, 25),
        DateTime(2026, 11, 1),
      ]) {
        final n = DateTime(day.year, day.month, day.day, 0, 30);
        final a = MemoryEngine.answer(
          q(
            MemoryTopic.appointment,
            const MemoryPeriod(MemoryPeriodKind.tomorrow),
          ),
          [
            cand(CandidateKind.appointment, 'today', day, 'a'),
            cand(
              CandidateKind.appointment,
              'tomorrow',
              DateTime(day.year, day.month, day.day + 1),
              'b',
            ),
            cand(
              CandidateKind.appointment,
              'after',
              DateTime(day.year, day.month, day.day + 2),
              'c',
            ),
          ],
          n,
        );
        expect(raws(a), ['tomorrow'], reason: '$day');
      }
    });

    test('nextDays = N gün (bugün dahil), lastDays = N gün (bugün dahil)', () {
      final list = [
        for (var i = -8; i <= 8; i++)
          cand(CandidateKind.bill, 'd$i', DateTime(2026, 11, 8 + i), 'k$i'),
      ];
      final next = MemoryEngine.answer(
        q(MemoryTopic.bill, const MemoryPeriod(MemoryPeriodKind.nextDays, 3)),
        list,
        now,
      );
      expect(raws(next), ['d0', 'd1', 'd2']);
      final last = MemoryEngine.answer(
        q(MemoryTopic.bill, const MemoryPeriod(MemoryPeriodKind.lastDays, 3)),
        list,
        now,
      );
      expect(raws(last), ['d-2', 'd-1', 'd0']);
    });
  });

  group('servis', () {
    final ownerA = 'acct:a';
    final ownerB = 'acct:b';

    test('başka sahibin adayı görünmez', () async {
      final store = InMemoryCaptureCandidateStore();
      await store.write(
        cand(CandidateKind.bill, 'A faturası', DateTime(2026, 10, 12), 'a1'),
        ownerRef: ownerA,
      );
      await store.write(
        cand(CandidateKind.bill, 'B faturası', DateTime(2026, 10, 13), 'b1'),
        ownerRef: ownerB,
      );
      final service = MemoryQueryService(store);
      final a = await service.ask(
        question: 'geçen ay faturalarım',
        ownerRef: ownerA,
        now: now,
      );
      expect(raws(a.answer!), ['A faturası']);
      final b = await service.ask(
        question: 'geçen ay faturalarım',
        ownerRef: ownerB,
        now: now,
      );
      expect(raws(b.answer!), ['B faturası']);
      final c = await service.ask(
        question: 'geçen ay faturalarım',
        ownerRef: 'acct:c',
        now: now,
      );
      expect(c.answer!.status, MemoryAnswerStatus.noRecords);
    });

    test('anlaşılmayan soru depoyu okumaz ve kayda dönüşmez', () async {
      final store = InMemoryCaptureCandidateStore();
      final service = MemoryQueryService(store);
      final r = await service.ask(
        question: 'hava nasıl',
        ownerRef: ownerA,
        now: now,
      );
      expect(r.kind, MemoryResultKind.notUnderstood);
      expect(store.length, 0);
    });

    test('depo hatası: unreadable, ham hata sızmaz', () async {
      final store = _ThrowingStore();
      final r = await MemoryQueryService(
        store,
      ).ask(question: 'faturalarım', ownerRef: ownerA, now: now);
      expect(r.kind, MemoryResultKind.unreadable);
      expect(r.answer, isNull);
      expect(store.reads, 1);
    });
  });
}
