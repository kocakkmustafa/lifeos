// L2-103: the number a strain warning says stays in the band of its level.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/services/health_insights_service.dart';
import 'package:lifeos/features/health/domain/services/system_strain_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// A strain of (300 + [stress]) / 5 points: resting heart rate, variability
/// and sleep debt at their highest, the training load unchanged.
SystemStrainScore _strain(double stress) => SystemStrainService.compute(
  restingHRCurrent: 69,
  restingHRBaseline: 60,
  hrvCurrent: 35,
  hrvBaseline: 50,
  sleepDebtHours: 10,
  stressScoreInverse: 100 - stress,
  currentWeekLoad: 100,
  previousWeekLoad: 100,
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  HealthInsight warning(SystemStrainScore strain) =>
      HealthInsightsService.generateAdvanced(
        l10n: l10n,
        systemStrain: strain,
      ).single;

  // points of stress -> strain score, level, number said
  for (final (stress, score, severity, said) in [
    (73.0, 74.6, InsightSeverity.warning, 74),
    (74.0, 74.8, InsightSeverity.warning, 74),
    (71.0, 74.2, InsightSeverity.warning, 74),
    (76.0, 75.2, InsightSeverity.alert, 75),
  ]) {
    test('a strain of $score is said as $said', () {
      final strain = _strain(stress);
      expect(strain.finalScore, closeTo(score, 1e-9));
      final insight = warning(strain);
      expect(insight.severity, severity);
      expect(insight.reason, contains('$said/100'));
    });
  }
}
