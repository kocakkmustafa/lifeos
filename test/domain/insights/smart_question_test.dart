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
      // Araya serpilmiş 14 bahsedilmedi günü: dışlanırsa taban 7/7.5/8
      // (median 7.5, MAD 0.5) ve 12 kaymadır. 0 sayılsaydı median 3.5,
      // MAD 3.5, z(12) ≈ 1.64 → soru çıkmazdı.
      final days = [
        for (var i = 0; i < 14; i++) ...[
          nm,
          v(const [7.0, 7.5, 8.0][i % 3]),
        ],
        v(12),
      ];
      expect(detectShift('m', days)?.direction, ShiftDirection.up);
    });

    test('olmadı (didNotHappen) 0 olarak girer', () {
      // Taban 0/1/2 (olmadı = 0): median 1, MAD 1. Bugün 5 → z ≈ 2.70, soru
      // yok; bugün 7 → z ≈ 4.05, kayma. "Olmadı" dışlansaydı taban 1/2
      // (median 1.5, MAD 0.5) ve 5 bile kayma sayılırdı.
      final base = [
        for (var i = 0; i < 21; i++) i % 3 == 0 ? dnh : v(i % 3 == 1 ? 1 : 2),
      ];
      expect(detectShift('m', [...base, v(5)]), isNull);
      expect(detectShift('m', [...base, v(7)])?.direction, ShiftDirection.up);
    });

    test('sonlu olmayan değer (NaN, sonsuz) gözlenmemiş sayılır', () {
      expect(detectShift('m', [...pattern(21), v(double.nan)]), isNull);
      expect(detectShift('m', [...pattern(21), v(double.infinity)]), isNull);
      expect(
        detectShift('m', [...pattern(21), v(double.negativeInfinity)]),
        isNull,
      );
      final dirty = [...pattern(20), v(double.nan), v(double.infinity)];
      expect(detectShift('m', [...dirty, v(8.5)]), isNull);
      expect(detectShift('m', [...dirty, v(12)])?.direction, ShiftDirection.up);
    });

    test('minBaselineDays 0 verilse de boş taban hata atmaz', () {
      const p = SmartQuestionParams(minBaselineDays: 0);
      expect(detectShift('m', [nm, nm, v(5)], params: p), isNull);
    });

    test('değerlendirilen gün bahsedilmediyse kayma sorusu yok', () {
      expect(detectShift('m', [...pattern(21), nm]), isNull);
    });

    test('MAD 0 (yarıdan çoğu aynı değer) iken soru yok', () {
      // 15 × 8 + 5 × 6: median 8, MAD 0. Ortalama mutlak sapma yedeği 4'ü
      // z ≈ 6.4 sayardı; temkinli taraf: sağlam ölçek yoksa sorma.
      final base = [for (var i = 0; i < 20; i++) v(i % 4 == 0 ? 6 : 8)];
      expect(detectShift('m', [...base, v(4)]), isNull);
      // İkili / sıfır ağırlıklı: 18 × olmadı + 2 × 1, bugün 1.
      final binary = [for (var i = 0; i < 20; i++) i < 18 ? dnh : v(1)];
      expect(detectShift('m', [...binary, v(1)]), isNull);
      // Neredeyse sabit: 27 × 8.0 + 8.1, bugün 8.5.
      final flat = [for (var i = 0; i < 28; i++) v(i == 5 ? 8.1 : 8.0)];
      expect(detectShift('m', [...flat, v(8.5)]), isNull);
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

    test('pencere sınırı tam 28: 28. gün içeride, 29. gün dışarıda', () {
      // 13 gözlenen gün + 14 bahsedilmedi, pencerenin içinde (27 gün).
      final inner = [...pattern(13), for (var i = 0; i < 14; i++) nm];
      // 28 gün önceki değer tabana girer → 14 gün, kayma bulunur.
      expect(detectShift('m', [v(7.5), ...inner, v(12)]), isNotNull);
      // 29 gün önceki değer girmez → 13 gün, soru yok.
      expect(detectShift('m', [v(7.5), nm, ...inner, v(12)]), isNull);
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

    test('gün farkı takvim günüdür (yaz saati geçişi)', () {
      // 2026-03-29 Avrupa yaz saati geçişi: 22 Mart 12:00 → 29 Mart 11:00
      // yaz saatli bölgede 6 gün 22 saattir (naif inDays = 6) ama 7 takvim
      // günüdür. Yaz saati olmayan bölgede (UTC, İstanbul) iki hesap aynı;
      // gerçek sınama için `TZ=Europe/Berlin flutter test` ile koşulur.
      final asked = [
        AskedQuestion('a', SmartQuestionKind.shift, DateTime(2026, 3, 22, 12)),
      ];
      expect(
        selectSmartQuestion(
          metrics: {'a': shifted},
          today: DateTime(2026, 3, 29, 11),
          asked: asked,
        )?.metricKey,
        'a',
      );
    });

    test('UTC saklanmış an yerel takvim gününe çevrilir', () {
      // Aynı an: yerel 16 Aralık 00:30. UTC+ bölgede UTC günü 15'tir; yerel
      // güne çevrilmezse "bugün soruldu" kaçardı. (UTC bölgesinde iki hesap
      // aynı; gerçek sınama için `TZ=Europe/Istanbul flutter test`.)
      final asked = [
        AskedQuestion(
          'other',
          SmartQuestionKind.gap,
          DateTime(2026, 12, 16, 0, 30).toUtc(),
        ),
      ];
      expect(
        selectSmartQuestion(
          metrics: {'a': shifted},
          today: DateTime(2026, 12, 16, 1),
          asked: asked,
        ),
        isNull,
      );
    });

    test('gelecek tarihli kayıt (saat sapması) yok sayılır', () {
      final asked = [
        AskedQuestion('a', SmartQuestionKind.shift, DateTime(2027, 6, 1)),
        AskedQuestion('b', SmartQuestionKind.gap, DateTime(2026, 12, 17, 9)),
      ];
      expect(
        selectSmartQuestion(
          metrics: {'a': shifted},
          today: today,
          asked: asked,
        )?.metricKey,
        'a',
      );
    });

    test(
      'tür sırası skordan önce gelir (düşük eşikte kayma < boşluk skoru)',
      () {
        const p = SmartQuestionParams(shiftThreshold: 0.5);
        // s: bugün 8.0 → z ≈ 0.67 (skor 0.67); g: boşluk skoru 1.0.
        final c = selectSmartQuestion(
          metrics: {
            'g': gapped,
            's': [...pattern(21), v(8)],
          },
          today: today,
          asked: const [],
          params: p,
        );
        expect(c?.metricKey, 's');
        expect(c?.score, lessThan(1.0));
      },
    );

    test('gapWindow 0 verilse de NaN skor üretmez', () {
      const p = SmartQuestionParams(gapWindow: 0, gapMinObserved: 0);
      expect(detectGap('m', [...pattern(14), nm], params: p), isNull);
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
