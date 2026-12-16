// LIFE-119a: gecikmeli kart tekilleştirmesi. Yalnız güven kapısından geçen
// (confidenceWeight != null) lag 0/1 kartı, aynı çiftin lag >= 2 kartını
// bastırır; belirsiz bir lag 0/1 kartı kapıdan geçmiş gecikmeli kartı silmez.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';

CrossMetricInsight _card(
  String a,
  String b,
  int lag,
  InsightConfidence level, {
  double q = 0.01,
  double r = 0.7,
}) => CrossMetricInsight(
  metricA: a,
  metricB: b,
  r: r,
  n: 60,
  verdict: CorrelationVerdict.strong,
  note: '',
  lagDays: lag,
  confidence: LagTestResult(
    n: 60,
    lag: lag,
    status: LagTestStatus.ok,
    q: q,
    level: level,
  ),
);

void main() {
  test('belirsiz lag 0 kartı, kapıdan geçen lag 3 kartını bastırmaz', () {
    final cards = [
      _card('x', 'y', 0, InsightConfidence.uncertain, q: 0.4),
      _card('x', 'y', 3, InsightConfidence.high, q: 0.001),
    ];
    BrainInsightService.dedupeLateLags(cards);
    expect(cards.map((c) => c.lagDays), containsAll([0, 3]));
  });

  test(
    'kapıdan geçen lag 1 kartı aynı çiftin lag >= 2 kartlarını bastırır',
    () {
      final cards = [
        _card('y', 'x', 1, InsightConfidence.medium),
        _card('x', 'y', 3, InsightConfidence.high, q: 0.001),
        _card('y', 'x', 6, InsightConfidence.high, q: 0.002),
      ];
      BrainInsightService.dedupeLateLags(cards);
      expect(cards.map((c) => c.lagDays), [1]);
    },
  );

  test('erken kart yoksa çift başına en düşük q’lu tek lag >= 2 kartı', () {
    final cards = [
      _card('x', 'y', 3, InsightConfidence.medium, q: 0.03),
      _card('y', 'x', 5, InsightConfidence.high, q: 0.002),
      _card('x', 'z', 7, InsightConfidence.low, q: 0.04),
    ];
    BrainInsightService.dedupeLateLags(cards);
    expect(cards.map((c) => '${c.metricA}${c.metricB}${c.lagDays}').toList(), [
      'yx5',
      'xz7',
    ]);
  });
}
