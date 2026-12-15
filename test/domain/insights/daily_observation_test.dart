import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/daily_observation.dart';

void main() {
  group('fromData', () {
    test(
      'sayı → value, absent:true → didNotHappen, ikisi yok → notMentioned',
      () {
        expect(DailyObservation.fromData({'value': 3}), isA<ValueDay>());
        expect(
          DailyObservation.fromData({'absent': true}),
          isA<DidNotHappenDay>(),
        );
        expect(DailyObservation.fromData({}), isA<NotMentionedDay>());
        // value öncelikli
        expect(
          DailyObservation.fromData({'value': 3, 'absent': true}),
          isA<ValueDay>(),
        );
        expect(
          DailyObservation.fromData({'absent': false}),
          isA<NotMentionedDay>(),
        );
      },
    );
  });

  group('summarizeObservations', () {
    final cases = <String, (List<DailyObservation>, double?, int, int)>{
      'notMentioned ortalamaya girmez': (
        [
          const DailyObservation.value(4),
          const DailyObservation.notMentioned(),
          const DailyObservation.value(2),
        ],
        3.0,
        2,
        3,
      ),
      'didNotHappen 0 olarak girer': (
        [
          const DailyObservation.value(4),
          const DailyObservation.didNotHappen(),
        ],
        2.0,
        2,
        2,
      ),
      'hepsi notMentioned → veri yok (null), 0 değil': (
        [
          const DailyObservation.notMentioned(),
          const DailyObservation.notMentioned(),
        ],
        null,
        0,
        2,
      ),
      'hepsi didNotHappen → 0 (gözlenmiş sıfır)': (
        [const DailyObservation.didNotHappen()],
        0.0,
        1,
        1,
      ),
    };
    cases.forEach((name, c) {
      test(name, () {
        final s = summarizeObservations(c.$1);
        expect(s.mean, c.$2);
        expect(s.observedDays, c.$3);
        expect(s.totalDays, c.$4);
      });
    });
  });

  test('observedSeries notMentioned günleri dışlar, didNotHappen 0 koyar', () {
    expect(
      observedSeries({
        '2026-05-01': const DailyObservation.value(2),
        '2026-05-02': const DailyObservation.notMentioned(),
        '2026-05-03': const DailyObservation.didNotHappen(),
      }),
      {'2026-05-01': 2.0, '2026-05-03': 0.0},
    );
  });
}
