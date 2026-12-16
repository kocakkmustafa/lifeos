import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/daily_observation.dart';
import 'package:lifeos/domain/insights/smart_question.dart';

DailyObservation v(double x) => DailyObservation.value(x);
const DailyObservation nm = DailyObservation.notMentioned();
const DailyObservation dnh = DailyObservation.didNotHappen();

/// 7.0, 7.5, 8.0 tekrarı: median 7.5, MAD 0.5.
List<DailyObservation> pattern(int n) => [
  for (var i = 0; i < n; i++) v(const [7.0, 7.5, 8.0][i % 3]),
];

void main() {
  group('detectShift', () {
    test('yukarı olağandışı kayma bulunur, yön up', () {
      final c = detectShift('sleep', [...pattern(21), v(12)]);
      expect(c, isNotNull);
      expect(c!.kind, SmartQuestionKind.shift);
      expect(c.direction, ShiftDirection.up);
      expect(c.metricKey, 'sleep');
      // 0.6745 * 4.5 / 0.5
      expect(c.score, closeTo(6.0705, 1e-3));
    });

    test('aşağı kayma, yön down', () {
      final c = detectShift('sleep', [...pattern(21), v(3)]);
      expect(c?.direction, ShiftDirection.down);
    });

    test('olağan değer soru üretmez', () {
      expect(detectShift('sleep', [...pattern(21), v(8.5)]), isNull);
    });

    test('eşik 3.5: hemen altı yok, hemen üstü var', () {
      // x - 7.5 = 3.5 * 0.5 / 0.6745 = 2.5945
      expect(detectShift('m', [...pattern(21), v(10.09)]), isNull);
      expect(detectShift('m', [...pattern(21), v(10.11)]), isNotNull);
    });

    test('taban en az 14 gözlenen gün: 13 yetmez, 14 yeter', () {
      final thirteen = [...pattern(13), for (var i = 0; i < 15; i++) nm];
      expect(detectShift('m', [...thirteen, v(12)]), isNull);
      final fourteen = [...pattern(14), for (var i = 0; i < 14; i++) nm];
      expect(detectShift('m', [...fourteen, v(12)]), isNotNull);
    });

    test('bahsedilmedi günü tabana 0 olarak girmez', () {
      // notMentioned 0 sayılsaydı median düşer, 8.5 olağan sayılmazdı ya da
      // 14 gün eşiği geçilirdi; ikisi de olmamalı.
      final days = [
        for (var i = 0; i < 14; i++) ...[
          nm,
          v(const [7.0, 7.5, 8.0][i % 3]),
        ],
        v(8.5),
      ];
      expect(detectShift('m', days), isNull);
    });

    test('olmadı (didNotHappen) 0 olarak girer', () {
      // 21 gün olmadı (0) + bugün 0 → olağan; bugün 5 → sabit taban, soru yok.
      final zeros = [for (var i = 0; i < 21; i++) dnh];
      expect(detectShift('m', [...zeros, dnh]), isNull);
      // 11 sıfır + 10 bir: median 0, MAD 0 → meanAD yedeği; bugün 0 olağan.
      final mixed = [for (var i = 0; i < 21; i++) i.isEven ? dnh : v(1)];
      expect(detectShift('m', [...mixed, dnh]), isNull);
    });

    test('değerlendirilen gün bahsedilmediyse kayma sorusu yok', () {
      expect(detectShift('m', [...pattern(21), nm]), isNull);
    });

    test('MAD 0 iken ortalama mutlak sapma yedeği kullanılır', () {
      // 15 × 8 + 5 × 6: median 8, MAD 0, meanAD 0.5.
      final base = [for (var i = 0; i < 20; i++) v(i % 4 == 0 ? 6 : 8)];
      final c = detectShift('m', [...base, v(4)]);
      expect(c, isNotNull);
      expect(c!.direction, ShiftDirection.down);
      // (4 - 8) / (1.253314 * 0.5)
      expect(c.score, closeTo(6.3832, 1e-3));
      expect(detectShift('m', [...base, v(7.5)]), isNull);
    });

    test('tamamen sabit taban: soru yok (temkinli taraf)', () {
      final base = [for (var i = 0; i < 20; i++) v(8)];
      expect(detectShift('m', [...base, v(2)]), isNull);
    });

    test('yalnız önceki 28 gün taban olur', () {
      final old = [for (var i = 0; i < 30; i++) v(20)];
      final c = detectShift('m', [...old, ...pattern(28), v(12)]);
      expect(c?.direction, ShiftDirection.up);
    });
  });

  group('detectGap', () {
    test('düzenli kayıt + bugün bahsedilmedi → boşluk', () {
      final c = detectGap('water', [...pattern(14), nm]);
      expect(c, isNotNull);
      expect(c!.kind, SmartQuestionKind.gap);
      expect(c.direction, isNull);
      expect(c.score, closeTo(1.0, 1e-9));
    });

    test('14 günün 12si yeter, 11i yetmez', () {
      final twelve = [nm, nm, ...pattern(12)];
      expect(detectGap('m', [...twelve, nm])?.score, closeTo(12 / 14, 1e-9));
      final eleven = [nm, nm, nm, ...pattern(11)];
      expect(detectGap('m', [...eleven, nm]), isNull);
    });

    test('yalnız önceki 14 gün sayılır', () {
      final days = [...pattern(30), nm, nm, nm, ...pattern(11), nm];
      expect(detectGap('m', days), isNull);
    });

    test('olmadı beyanı kayıt sayılır', () {
      final days = [for (var i = 0; i < 14; i++) dnh, nm];
      expect(detectGap('m', days), isNotNull);
    });

    test('bugün kayıt varsa (olmadı dahil) boşluk yok', () {
      expect(detectGap('m', [...pattern(14), v(7)]), isNull);
      expect(detectGap('m', [...pattern(14), dnh]), isNull);
    });

    test('yeni ölçüm (14 günden az geçmiş) boşluk sayılmaz', () {
      expect(detectGap('m', [...pattern(11), nm]), isNull);
    });
  });

  group('selectSmartQuestion', () {
    final today = DateTime(2026, 12, 16, 21);
    final shifted = [...pattern(21), v(12)]; // |z| ≈ 6.07
    final shiftedMore = [...pattern(21), v(20)];
    final gapped = [...pattern(14), nm];

    test('aday yoksa null', () {
      expect(
        selectSmartQuestion(
          metrics: {'a': pattern(22)},
          today: today,
          asked: const [],
        ),
        isNull,
      );
    });

    test('günde en çok bir soru: bugün sorulduysa yeni soru yok', () {
      final asked = [
        AskedQuestion(
          'other',
          SmartQuestionKind.gap,
          DateTime(2026, 12, 16, 8),
        ),
      ];
      expect(
        selectSmartQuestion(
          metrics: {'a': shifted},
          today: today,
          asked: asked,
        ),
        isNull,
      );
    });

    test('aynı ölçüm + tür 7 gün içinde tekrar sorulmaz', () {
      final sixDaysAgo = [
        AskedQuestion('a', SmartQuestionKind.shift, DateTime(2026, 12, 10, 23)),
      ];
      expect(
        selectSmartQuestion(
          metrics: {'a': shifted},
          today: today,
          asked: sixDaysAgo,
        ),
        isNull,
      );
      final sevenDaysAgo = [
        AskedQuestion('a', SmartQuestionKind.shift, DateTime(2026, 12, 9, 1)),
      ];
      expect(
        selectSmartQuestion(
          metrics: {'a': shifted},
          today: today,
          asked: sevenDaysAgo,
        )?.metricKey,
        'a',
      );
    });

    test('aynı ölçümün başka türü sınırı tetiklemez', () {
      final asked = [
        AskedQuestion('a', SmartQuestionKind.gap, DateTime(2026, 12, 14)),
      ];
      expect(
        selectSmartQuestion(
          metrics: {'a': shifted},
          today: today,
          asked: asked,
        )?.kind,
        SmartQuestionKind.shift,
      );
    });

    test('bekleme süresindeki aday atlanır, sıradaki seçilir', () {
      final asked = [
        AskedQuestion('b', SmartQuestionKind.shift, DateTime(2026, 12, 12)),
      ];
      final c = selectSmartQuestion(
        metrics: {'a': shifted, 'b': shiftedMore},
        today: today,
        asked: asked,
      );
      expect(c?.metricKey, 'a');
    });

    test(
      'kayma boşluktan önce; kaymalar büyük |z| önce; eşitlikte anahtar',
      () {
        expect(
          selectSmartQuestion(
            metrics: {'g': gapped, 's': shifted},
            today: today,
            asked: const [],
          )?.metricKey,
          's',
        );
        expect(
          selectSmartQuestion(
            metrics: {'a': shifted, 'b': shiftedMore},
            today: today,
            asked: const [],
          )?.metricKey,
          'b',
        );
        expect(
          selectSmartQuestion(
            metrics: {'z': shifted, 'y': shifted},
            today: today,
            asked: const [],
          )?.metricKey,
          'y',
        );
      },
    );

    test('gün farkı yerel saatten bağımsız (yaz saati geçişi)', () {
      // 2026-03-29 Avrupa yaz saati geçişi: 7 takvim günü < 7×24 saat.
      final asked = [
        AskedQuestion('a', SmartQuestionKind.shift, DateTime(2026, 3, 22, 0)),
      ];
      expect(
        selectSmartQuestion(
          metrics: {'a': shifted},
          today: DateTime(2026, 3, 29, 0, 30),
          asked: asked,
        )?.metricKey,
        'a',
      );
    });

    test('parametreler değiştirilebilir', () {
      const p = SmartQuestionParams(cooldownDays: 1);
      final asked = [
        AskedQuestion('a', SmartQuestionKind.shift, DateTime(2026, 12, 15)),
      ];
      expect(
        selectSmartQuestion(
          metrics: {'a': shifted},
          today: today,
          asked: asked,
          params: p,
        )?.metricKey,
        'a',
      );
    });
  });
}
