import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/application/today/today_priority_service.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/today/priority/today_priority_card.dart';
import 'package:lifeos/domain/today/priority/today_priority_ranker.dart';

import '../../support/in_memory_capture_candidate_store.dart';

final _now = DateTime(2026, 11, 8, 12);

CaptureCandidate _cand(
  CandidateKind kind,
  int plusDays, {
  String raw = 'kayıt',
  CandidateStatus status = CandidateStatus.confirmed,
  bool userConfirmed = true,
  DateTime? confirmedAt,
  String? ref,
  DateTime? now,
}) {
  final n = now ?? _now;
  return CaptureCandidate(
    kind: kind,
    raw: raw,
    date: DateTime(n.year, n.month, n.day + plusDays),
    status: status,
    provenance: SourceProvenance(
      source: CaptureSource.userManual,
      sourceRef: ref,
      createdAt: DateTime(2026, 10, 1),
      confidence: 1,
      userConfirmed: userConfirmed,
      confirmedAt:
          confirmedAt ??
          (status == CandidateStatus.confirmed
              ? DateTime(2026, 10, 2) // eski: güncellik artısı yok
              : null),
    ),
  );
}

List<String> _ids(List<TodayPriorityCard> c) => [for (final x in c) x.sourceId];

void main() {
  group('sıra algoritması', () {
    test(
      'aynı girdi her zaman aynı sırayı verir (girdi sırasından bağımsız)',
      () {
        final list = [
          _cand(CandidateKind.bill, 3, raw: 'a', ref: 'r1'),
          _cand(CandidateKind.appointment, 1, raw: 'b', ref: 'r2'),
          _cand(CandidateKind.warranty, 10, raw: 'c', ref: 'r3'),
          _cand(CandidateKind.bill, -2, raw: 'd', ref: 'r4'),
          _cand(CandidateKind.bill, 3, raw: 'e', ref: 'r5'),
        ];
        final first = _ids(TodayPriorityRanker.rank(list, now: _now));
        for (var i = 0; i < 5; i++) {
          expect(_ids(TodayPriorityRanker.rank(list, now: _now)), first);
        }
        expect(_ids(TodayPriorityRanker.rank(list.reversed, now: _now)), first);
        final shuffled = [list[2], list[4], list[0], list[3], list[1]];
        expect(_ids(TodayPriorityRanker.rank(shuffled, now: _now)), first);
      },
    );

    test('tarihi yakın aday öne çıkar; gecikmiş olan bugünden de önce', () {
      final cards = TodayPriorityRanker.rank([
        _cand(CandidateKind.bill, 10, raw: 'uzak'),
        _cand(CandidateKind.bill, 1, raw: 'yarın'),
        _cand(CandidateKind.bill, 0, raw: 'bugün'),
        _cand(CandidateKind.bill, -3, raw: 'gecikmiş'),
      ], now: _now);
      expect(
        [for (final c in cards) c.candidate.raw],
        ['gecikmiş', 'bugün', 'yarın', 'uzak'],
      );
    });

    test('tür ağırlığı: aynı gün fatura > randevu > garanti', () {
      final cards = TodayPriorityRanker.rank([
        _cand(CandidateKind.warranty, 2),
        _cand(CandidateKind.appointment, 2),
        _cand(CandidateKind.bill, 2),
      ], now: _now);
      expect(
        [for (final c in cards) c.kind],
        [CandidateKind.bill, CandidateKind.appointment, CandidateKind.warranty],
      );
    });

    test('kullanıcının hedefi (odak türü) artı puan verir', () {
      final list = [
        _cand(CandidateKind.bill, 2),
        _cand(CandidateKind.appointment, 2),
      ];
      expect(
        TodayPriorityRanker.rank(list, now: _now).first.kind,
        CandidateKind.bill,
      );
      final boosted = TodayPriorityRanker.rank(
        list,
        now: _now,
        focusKinds: {CandidateKind.appointment},
      );
      expect(boosted.first.kind, CandidateKind.appointment);
      expect(
        boosted.first.score - boosted.last.score,
        TodayPriorityRanker.focusBoost -
            (TodayPriorityRanker.kindWeightBill -
                TodayPriorityRanker.kindWeightAppointment),
      );
    });

    test('güncellik: yeni onaylanan eşit koşulda öne geçer', () {
      final fresh = _cand(
        CandidateKind.bill,
        4,
        raw: 'taze',
        confirmedAt: _now.subtract(const Duration(hours: 3)),
      );
      final old = _cand(CandidateKind.bill, 4, raw: 'eski');
      final cards = TodayPriorityRanker.rank([old, fresh], now: _now);
      expect(cards.first.candidate.raw, 'taze');
      expect(
        cards.first.score - cards.last.score,
        TodayPriorityRanker.freshBonus,
      );
    });

    test('eşit skorda kararlı sıra: tarih, sonra kaynak kimliği', () {
      // Aynı tür + aynı gün: skor eşit, kaynak kimliği belirler.
      final a = _cand(CandidateKind.bill, 5, raw: 'x', ref: 'ref-a');
      final b = _cand(CandidateKind.bill, 5, raw: 'x', ref: 'ref-b');
      final c = _cand(CandidateKind.bill, 5, raw: 'x', ref: 'ref-c');
      final ids = _ids(TodayPriorityRanker.rank([c, a, b], now: _now));
      expect(ids, [
        TodayPriorityRanker.sourceIdOf(a),
        TodayPriorityRanker.sourceIdOf(b),
        TodayPriorityRanker.sourceIdOf(c),
      ]);
      // Farklı günlerde eşit skor: garanti +1 gün (107) = randevu +3 gün (107);
      // erken tarih önce.
      final w = _cand(CandidateKind.warranty, 1, ref: 'w');
      final ap = _cand(CandidateKind.appointment, 3, ref: 'a');
      final cards = TodayPriorityRanker.rank([ap, w], now: _now);
      expect(cards.first.score, cards.last.score);
      expect(cards.first.kind, CandidateKind.warranty);
      expect(_ids(TodayPriorityRanker.rank([w, ap], now: _now)), _ids(cards));
    });

    test('her kartın gerekçesi ve kaynağı var', () {
      final cards = TodayPriorityRanker.rank(
        [
          _cand(CandidateKind.bill, -2),
          _cand(CandidateKind.appointment, 0),
          _cand(CandidateKind.bill, 1),
          _cand(CandidateKind.appointment, 6),
          _cand(CandidateKind.warranty, 0),
          _cand(CandidateKind.warranty, 1),
        ],
        now: _now,
        limit: 10,
      );
      expect(cards, hasLength(6));
      for (final c in cards) {
        expect(c.sourceId, isNotEmpty);
        expect(c.candidate.provenance.confirmedAt, isNotNull);
        expect(c.reason.days, greaterThanOrEqualTo(0));
      }
      expect(
        [for (final c in cards) c.reason.code],
        containsAll([
          TodayPriorityReasonCode.overdue,
          TodayPriorityReasonCode.dueToday,
          TodayPriorityReasonCode.dueTomorrow,
          TodayPriorityReasonCode.dueInDays,
          TodayPriorityReasonCode.warrantyEndsToday,
          TodayPriorityReasonCode.warrantyEndsTomorrow,
        ]),
      );
      expect(
        cards
            .firstWhere((c) => c.reason.code == TodayPriorityReasonCode.overdue)
            .reason
            .days,
        2,
      );
    });

    test('kaynak kimliği kararlı ve adaya özgü', () {
      final a = _cand(CandidateKind.bill, 3, raw: 'i', ref: 'abc');
      final b = _cand(CandidateKind.bill, 3, raw: 'i', ref: 'xyz');
      expect(
        TodayPriorityRanker.sourceIdOf(a),
        TodayPriorityRanker.sourceIdOf(
          _cand(CandidateKind.bill, 3, ref: 'abc'),
        ),
      );
      expect(
        TodayPriorityRanker.sourceIdOf(a),
        isNot(TodayPriorityRanker.sourceIdOf(b)),
      );
    });
  });

  group('tarih penceresi', () {
    test('fatura: -7..+14 içi kart, dışı yok (sınırlar dahil)', () {
      for (final d in [-7, -1, 0, 1, 14]) {
        expect(
          TodayPriorityRanker.rank([_cand(CandidateKind.bill, d)], now: _now),
          hasLength(1),
          reason: 'fatura $d',
        );
      }
      for (final d in [-8, -30, 15, 60]) {
        expect(
          TodayPriorityRanker.rank([_cand(CandidateKind.bill, d)], now: _now),
          isEmpty,
          reason: 'fatura $d',
        );
      }
    });

    test('randevu: yalnız bugün..+14; geçmiş randevu kart vermez', () {
      for (final d in [0, 1, 14]) {
        expect(
          TodayPriorityRanker.rank([
            _cand(CandidateKind.appointment, d),
          ], now: _now),
          hasLength(1),
          reason: 'randevu $d',
        );
      }
      for (final d in [-1, -7, -8, 15, 60]) {
        expect(
          TodayPriorityRanker.rank([
            _cand(CandidateKind.appointment, d),
          ], now: _now),
          isEmpty,
          reason: 'randevu $d',
        );
      }
    });

    test(
      'garanti: bitişe 0..30 gün; bitmiş ya da uzak garanti kart vermez',
      () {
        for (final d in [0, 1, 30]) {
          expect(
            TodayPriorityRanker.rank([
              _cand(CandidateKind.warranty, d),
            ], now: _now),
            hasLength(1),
            reason: 'garanti $d',
          );
        }
        for (final d in [-1, -10, 31, 365]) {
          expect(
            TodayPriorityRanker.rank([
              _cand(CandidateKind.warranty, d),
            ], now: _now),
            isEmpty,
            reason: 'garanti $d',
          );
        }
      },
    );

    test(
      'gün farkı yerel takvim gününe göre (saat 23:59 da bugün sayılır)',
      () {
        final late = DateTime(2026, 11, 8, 23, 59);
        final card = TodayPriorityRanker.rank([
          _cand(CandidateKind.bill, 0, now: late),
        ], now: late).single;
        expect(card.dayOffset, 0);
        expect(card.reason.code, TodayPriorityReasonCode.dueToday);
      },
    );

    test('yaz saati geçişinde (DST) gün farkı kaymaz', () {
      final before = DateTime(2026, 3, 28, 12);
      final card = TodayPriorityRanker.rank([
        CaptureCandidate(
          kind: CandidateKind.bill,
          raw: 'dst',
          date: DateTime(2026, 3, 30),
          status: CandidateStatus.confirmed,
          provenance: SourceProvenance(
            source: CaptureSource.userManual,
            createdAt: before,
            confidence: 1,
            userConfirmed: true,
            confirmedAt: before,
          ),
        ),
      ], now: before).single;
      expect(card.dayOffset, 2);
    });

    test('en çok 5 kart', () {
      final many = [
        for (var i = 0; i < 9; i++) _cand(CandidateKind.bill, i, ref: 'r$i'),
      ];
      final cards = TodayPriorityRanker.rank(many, now: _now);
      expect(cards, hasLength(TodayPriorityRanker.maxCards));
      expect(cards.first.dayOffset, 0);
    });
  });

  group('boş ve olumsuz girdiler', () {
    test('boş girdi: boş liste', () {
      expect(TodayPriorityRanker.rank(const [], now: _now), isEmpty);
    });

    test('reddedilmiş ve onaysız aday kart üretmez', () {
      final rejected = _cand(
        CandidateKind.bill,
        1,
        status: CandidateStatus.rejected,
      );
      final pending = _cand(
        CandidateKind.bill,
        1,
        status: CandidateStatus.pending,
        userConfirmed: false,
      );
      final statusOnly = _cand(
        CandidateKind.bill,
        1,
        status: CandidateStatus.confirmed,
        userConfirmed: false,
      );
      expect(
        TodayPriorityRanker.rank([rejected, pending, statusOnly], now: _now),
        isEmpty,
      );
    });

    test('onay anı olmayan aday kart üretmez', () {
      final c = CaptureCandidate(
        kind: CandidateKind.bill,
        raw: 'x',
        date: DateTime(2026, 11, 9),
        status: CandidateStatus.confirmed,
        provenance: SourceProvenance(
          source: CaptureSource.userManual,
          createdAt: DateTime(2026, 10, 1),
          confidence: 1,
          userConfirmed: true,
        ),
      );
      expect(TodayPriorityRanker.rank([c], now: _now), isEmpty);
    });

    test('tarihsiz ve uygun olmayan türler (harcama, su...) kart üretmez', () {
      final noDate = CaptureCandidate(
        kind: CandidateKind.bill,
        raw: 'x',
        status: CandidateStatus.confirmed,
        provenance: SourceProvenance(
          source: CaptureSource.userManual,
          createdAt: DateTime(2026, 10, 1),
          confidence: 1,
          userConfirmed: true,
          confirmedAt: DateTime(2026, 10, 2),
        ),
      );
      final expense = _cand(CandidateKind.expense, 1);
      final water = _cand(CandidateKind.water, 0);
      expect(
        TodayPriorityRanker.rank([noDate, expense, water], now: _now),
        isEmpty,
      );
    });
  });

  group('servis (sahip kapsamı, hata dayanıklılığı)', () {
    test('başka sahibin adayı görünmez', () async {
      final store = InMemoryCaptureCandidateStore();
      final mine = _cand(CandidateKind.bill, 1, raw: 'benim', ref: 'm');
      final theirs = _cand(CandidateKind.bill, 1, raw: 'onun', ref: 't');
      await store.write(mine, ownerRef: 'guest');
      await store.write(theirs, ownerRef: 'acct:other');
      final cards = await TodayPriorityService(
        store,
      ).cardsFor(ownerRef: 'guest', now: _now);
      expect([for (final c in cards) c.candidate.raw], ['benim']);
      final none = await TodayPriorityService(
        store,
      ).cardsFor(ownerRef: 'acct:nobody', now: _now);
      expect(none, isEmpty);
    });

    test('aday yokken liste boş', () async {
      final cards = await TodayPriorityService(
        InMemoryCaptureCandidateStore(),
      ).cardsFor(ownerRef: 'guest', now: _now);
      expect(cards, isEmpty);
    });

    test(
      'depo okunamazsa (ör. izin/DB hatası) hata yutulur, liste boş',
      () async {
        final cards = await TodayPriorityService(
          _ThrowingStore(),
        ).cardsFor(ownerRef: 'guest', now: _now);
        expect(cards, isEmpty);
      },
    );
  });
}

class _ThrowingStore implements CaptureCandidateStore {
  @override
  Future<List<CaptureCandidate>> confirmedFor(String ownerRef) =>
      throw StateError('erişim reddedildi');

  @override
  Future<CandidateWriteResult> write(
    CaptureCandidate candidate, {
    required String ownerRef,
    bool checkTwin = true,
    bool allowTwin = false,
  }) => throw UnimplementedError();

  @override
  Future<void> remove(String id, {required String ownerRef}) =>
      throw UnimplementedError();
}
