// Every night has a score of its own: one night is enough, other nights do
// not count in, and values that cannot be are left out.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/services/sleep_score_service.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/uhi_v2.dart';

void main() {
  int? night(double minutes, {double? inBed, double? percent}) =>
      SleepScoreService.scoreNight(
        asleepMinutes: minutes,
        inBedMinutes: inBed,
        efficiencyPercent: percent,
      );

  test('one night alone has a score', () {
    expect(night(8 * 60), 95);
    expect(night(7 * 60), 80);
    expect(night(6 * 60), 50);
    expect(night(3 * 60), lessThan(40));
  });

  test('a longer night up to nine hours never scores lower', () {
    var last = 0;
    for (var m = 60; m <= 9 * 60; m += 5) {
      final s = night(m.toDouble())!;
      expect(s, greaterThanOrEqualTo(last), reason: '$m min');
      expect(s, inInclusiveRange(0, 100));
      last = s;
    }
  });

  test('the share slept in bed counts when the night has it', () {
    expect(night(480, percent: 60), lessThan(night(480)!));
    expect(night(480, inBed: 800), night(480, percent: 60));
    expect(night(480, inBed: 800, percent: 95), night(480, percent: 95));
  });

  test('values that cannot be are left out, never guessed', () {
    expect(night(480, inBed: 400), night(480));
    expect(night(480, percent: 0), night(480));
    expect(night(480, percent: 140), night(480));
    expect(night(480, inBed: double.nan), night(480));
    expect(night(0), isNull);
    expect(night(-5), isNull);
    expect(night(25 * 60), isNull);
    expect(night(double.nan), isNull);
  });

  test('the health index shows its sleep part from one night', () {
    UHIv2Result index(List<double> hours) => UnifiedHealthIndexEngine.compute(
      profile: HealthGoalProfile.balanced,
      rawSubScores: [SleepScoreService.compute(sleepDurationsHours: hours)],
      rangeStart: DateTime(2026, 12, 24),
      rangeEnd: DateTime(2026, 12, 31),
    );
    expect(index([7.5]).scoreOf(HealthDimension.sleep), isNotNull);
    expect(index([]).scoreOf(HealthDimension.sleep), isNull);
  });
}
