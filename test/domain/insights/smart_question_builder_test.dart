import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/daily_observation.dart';
import 'package:lifeos/domain/insights/smart_question.dart';
import 'package:lifeos/domain/insights/smart_question_builder.dart';

DailyObservation v(double x) => DailyObservation.value(x);
const DailyObservation nm = DailyObservation.notMentioned();
const DailyObservation dnh = DailyObservation.didNotHappen();

/// 7.0 ×5, 7.5 ×5, 8.0 ×4 (n=14): median 7.5, ortalama ≈ 7.464, MAD 0.5.
List<DailyObservation> pattern(int n) => [
  for (var i = 0; i < n; i++) v(const [7.0, 7.5, 8.0][i % 3]),
];

/// Taban penceresi 28 gün, içinde 14 gözlenen + 6 bahsedilmedi: gözlenen
/// taban günü 14, pencere uzunluğu 28 ve gün sayısı 20 hepsi farklı.
List<DailyObservation> shiftSeries(double today) => [
  nm,
  nm,
  nm,
  ...pattern(14),
  nm,
  nm,
  nm,
  v(today),
];

void main() {
  final today = DateTime(2026, 12, 16, 21);
  final all = {'a', 'b', 'g', 'm', 'sleep', 'water', 'blocked', 'ok'};

  group('buildSmartQuestion: kayma', () {
    test('ShiftQuestion: değer, median, gözlenen taban günü, yön up', () {
      final q = buildSmartQuestion(
        metrics: {'sleep': shiftSeries(12)},
        today: today,
        asked: const [],
        askableMetrics: all,
      );
      expect(q, isA<ShiftQuestion>());
      final s = q! as ShiftQuestion;
      expect(s.kind, SmartQuestionKind.shift);
      expect(s.metricKey, 'sleep');
      expect(s.direction, ShiftDirection.up);
      // Değer ile median asimetrik: 12 ≠ 7.5; ortalama 7.464 ≠ median.
      expect(s.value, 12.0);
      expect(s.baselineMedian, 7.5);
      // 14 gözlenen gün: pencere (28) ya da gün sayısı (20) değil.
      expect(s.baselineDays, 14);
      // 0.6745 * 4.5 / 0.5
      expect(s.score, closeTo(6.0705, 1e-3));
    });

    test('aşağı kayma: yön down, değer ve median yer değiştirmez', () {
      final q =
          buildSmartQuestion(
                metrics: {'sleep': shiftSeries(3)},
                today: today,
                asked: const [],
                askableMetrics: all,
              )!
              as ShiftQuestion;
      expect(q.direction, ShiftDirection.down);
      expect(q.value, 3.0);
      expect(q.baselineMedian, 7.5);
    });

    test('olmadı günü değeri 0 olarak taşınır', () {
      final q =
          buildSmartQuestion(
                metrics: {
                  'm': [...pattern(21), dnh],
                },
                today: today,
                asked: const [],
                askableMetrics: all,
              )!
              as ShiftQuestion;
      expect(q.value, 0.0);
      expect(q.direction, ShiftDirection.down);
    });
  });

  group('buildSmartQuestion: boşluk', () {
    test('GapQuestion: özel gapWindow ile gözlenen ve pencere günü', () {
      const p = SmartQuestionParams(gapWindow: 10, gapMinObserved: 8);
      // Önceki 10 gün: 2 bahsedilmedi + 8 kayıt; bugün bahsedilmedi.
      final days = [v(1), nm, nm, ...pattern(8), nm];
      final q = buildSmartQuestion(
        metrics: {'water': days},
        today: today,
        asked: const [],
        askableMetrics: all,
        params: p,
      );
      expect(q, isA<GapQuestion>());
      final g = q! as GapQuestion;
      expect(g.kind, SmartQuestionKind.gap);
      expect(g.metricKey, 'water');
      expect(g.observedDays, 8);
      expect(g.windowDays, 10);
    });
  });

  group('buildSmartQuestion: day', () {
    test('yerel takvim günü, tek haneli ay ve gün (9 Mart)', () {
      final q = buildSmartQuestion(
        metrics: {'sleep': shiftSeries(12)},
        today: DateTime(2026, 3, 9, 15),
        asked: const [],
        askableMetrics: all,
      )!;
      expect(q.day, DateTime.utc(2026, 3, 9));
    });

    test('UTC günü yerel günden farklı bir anda yerel gün alınır', () {
      // Yerel 9 Mart 00:30. İstanbul (UTC+3) ve Berlin (UTC+1) için UTC günü
      // 8 Mart'tır; UTC tarihinden türetilirse 8 Mart çıkardı. Gerçek sınama:
      // `TZ=Europe/Istanbul flutter test` (UTC bölgesinde iki gün aynı).
      final q = buildSmartQuestion(
        metrics: {'sleep': shiftSeries(12)},
        today: DateTime(2026, 3, 9, 0, 30),
        asked: const [],
        askableMetrics: all,
      )!;
      expect(q.day.year, 2026);
      expect(q.day.month, 3);
      expect(q.day.day, 9);
    });

    test('UTC saklanmış an yerel takvim gününe çevrilir', () {
      final instant = DateTime.utc(2026, 3, 8, 23, 30);
      final local = instant.toLocal();
      final q = buildSmartQuestion(
        metrics: {'sleep': shiftSeries(12)},
        today: instant,
        asked: const [],
        askableMetrics: all,
      )!;
      expect(q.day, DateTime.utc(local.year, local.month, local.day));
    });

    test('day UTC işaretli gece yarısıdır', () {
      final q = buildSmartQuestion(
        metrics: {'sleep': shiftSeries(12)},
        today: DateTime(2026, 3, 9, 0, 30),
        asked: const [],
        askableMetrics: all,
      )!;
      expect(q.day.isUtc, isTrue);
      expect(q.day.hour, 0);
      expect(q.day.minute, 0);
      expect(q.day.year, 2026);
      expect(q.day.month, 3);
      expect(q.day.day, 9);
    });
  });

  group('SmartQuestion.asked ve tekrar sınırı', () {
    final shifted = [...pattern(21), v(12)];
    final shiftedMore = [...pattern(21), v(20)];

    test('bugün soruldu sayılır: sonraki build null', () {
      final q = buildSmartQuestion(
        metrics: {'a': shifted},
        today: today,
        asked: const [],
        askableMetrics: all,
      )!;
      final again = buildSmartQuestion(
        metrics: {'b': shiftedMore},
        today: today,
        asked: [q.asked(DateTime(2026, 12, 16, 9))],
        askableMetrics: all,
      );
      expect(again, isNull);
    });

    test('6 gün önce aynı ölçüm + kayma: atlanır, diğer ölçüm seçilir', () {
      final q = buildSmartQuestion(
        metrics: {'b': shiftedMore},
        today: DateTime(2026, 12, 10, 12),
        asked: const [],
        askableMetrics: all,
      )!;
      final next = buildSmartQuestion(
        metrics: {'a': shifted, 'b': shiftedMore},
        today: today,
        asked: [q.asked(DateTime(2026, 12, 10, 12))],
        askableMetrics: all,
      );
      expect(next?.metricKey, 'a');
    });

    test('6 gün önce aynı ölçüm + boşluk: boşluk atlanır', () {
      final gapped = [...pattern(14), nm];
      final q = buildSmartQuestion(
        metrics: {'g': gapped},
        today: DateTime(2026, 12, 10, 12),
        asked: const [],
        askableMetrics: all,
      )!;
      expect(q, isA<GapQuestion>());
      expect(q.asked(DateTime(2026, 12, 10, 12)).kind, SmartQuestionKind.gap);
      final next = buildSmartQuestion(
        metrics: {'g': gapped},
        today: today,
        asked: [q.asked(DateTime(2026, 12, 10, 12))],
        askableMetrics: all,
      );
      expect(next, isNull);
    });

    test('asked() ölçüm, tür ve anı taşır', () {
      final at = DateTime(2026, 12, 16, 9);
      final s = ShiftQuestion(
        metricKey: 'a',
        day: DateTime.utc(2026, 12, 16),
        direction: ShiftDirection.up,
        value: 12,
        baselineMedian: 7.5,
        baselineDays: 14,
        score: 6,
      ).asked(at);
      expect(s.metricKey, 'a');
      expect(s.kind, SmartQuestionKind.shift);
      expect(s.askedAt, at);
      final g = GapQuestion(
        metricKey: 'g',
        day: DateTime.utc(2026, 12, 16),
        observedDays: 12,
        windowDays: 14,
      ).asked(at);
      expect(g.metricKey, 'g');
      expect(g.kind, SmartQuestionKind.gap);
      expect(g.askedAt, at);
    });
  });

  group('askableMetrics izin listesi', () {
    final shifted = [...pattern(21), v(12)];
    final shiftedMore = [...pattern(21), v(20)];

    test('en üst aday listede değilse sıradaki izinli ölçüm seçilir', () {
      final q = buildSmartQuestion(
        metrics: {'a': shifted, 'blocked': shiftedMore},
        today: today,
        asked: const [],
        askableMetrics: {'a'},
      );
      expect(q?.metricKey, 'a');
    });

    test('engelli ölçüm nitelikli, izinli yoksa null', () {
      final q = buildSmartQuestion(
        metrics: {'blocked': shifted, 'a': pattern(22)},
        today: today,
        asked: const [],
        askableMetrics: {'a'},
      );
      expect(q, isNull);
    });

    test('boş küme: soru yok', () {
      final q = buildSmartQuestion(
        metrics: {'a': shifted},
        today: today,
        asked: const [],
        askableMetrics: const {},
      );
      expect(q, isNull);
    });

    test('özel params iletilir (yalnız düşük eşik tetikler)', () {
      // bugün 8.2: z ≈ 0.94; varsayılan eşik 3.5'te soru yok.
      final quiet = [...pattern(21), v(8.2)];
      expect(
        buildSmartQuestion(
          metrics: {'a': quiet},
          today: today,
          asked: const [],
          askableMetrics: all,
        ),
        isNull,
      );
      final q = buildSmartQuestion(
        metrics: {'a': quiet},
        today: today,
        asked: const [],
        askableMetrics: all,
        params: const SmartQuestionParams(shiftThreshold: 0.5),
      );
      expect(q, isA<ShiftQuestion>());
    });
  });

  group('değer eşitliği', () {
    final day = DateTime.utc(2026, 12, 16);
    ShiftQuestion shift({
      String metricKey = 'a',
      DateTime? d,
      ShiftDirection direction = ShiftDirection.up,
      double value = 12,
      double baselineMedian = 7.5,
      int baselineDays = 14,
      double score = 6,
    }) => ShiftQuestion(
      metricKey: metricKey,
      day: d ?? day,
      direction: direction,
      value: value,
      baselineMedian: baselineMedian,
      baselineDays: baselineDays,
      score: score,
    );
    GapQuestion gap({
      String metricKey = 'a',
      DateTime? d,
      int observedDays = 12,
      int windowDays = 14,
    }) => GapQuestion(
      metricKey: metricKey,
      day: d ?? day,
      observedDays: observedDays,
      windowDays: windowDays,
    );

    test('ShiftQuestion: aynı alanlar eşit, aynı hashCode', () {
      expect(shift(), shift());
      expect(shift().hashCode, shift().hashCode);
    });

    test('ShiftQuestion: her alan farkı eşitsizlik üretir', () {
      expect(shift(), isNot(shift(metricKey: 'b')));
      expect(shift(), isNot(shift(d: DateTime.utc(2026, 12, 17))));
      expect(shift(), isNot(shift(direction: ShiftDirection.down)));
      expect(shift(), isNot(shift(value: 13)));
      expect(shift(), isNot(shift(baselineMedian: 7)));
      expect(shift(), isNot(shift(baselineDays: 13)));
      expect(shift(), isNot(shift(score: 5)));
    });

    test('GapQuestion: aynı alanlar eşit, her alan farkı eşitsiz', () {
      expect(gap(), gap());
      expect(gap().hashCode, gap().hashCode);
      expect(gap(), isNot(gap(metricKey: 'b')));
      expect(gap(), isNot(gap(d: DateTime.utc(2026, 12, 17))));
      expect(gap(), isNot(gap(observedDays: 13)));
      expect(gap(), isNot(gap(windowDays: 28)));
    });

    test('ShiftQuestion asla GapQuestion\'a eşit değildir (iki yönde)', () {
      final s = shift();
      final g = gap();
      expect(s == g, isFalse);
      expect(g == s, isFalse);
    });

    test('0.0 ve -0.0 eşit nesne, eşit hashCode', () {
      final a = shift(value: 0.0, baselineMedian: 0.0);
      final b = shift(value: -0.0, baselineMedian: -0.0);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });
}
