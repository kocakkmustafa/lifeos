import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/domain/services/risk_trajectory_service.dart';
import 'package:lifeos/features/health/domain/services/system_strain_service.dart';
import 'package:lifeos/features/health/domain/services/cardiometabolic_risk_service.dart';
import 'package:lifeos/features/health/domain/services/inflammation_watch_service.dart';
import 'package:lifeos/features/health/domain/services/autonomic_balance_service.dart';
import 'package:lifeos/features/health/domain/services/preventive_screening_service.dart';
import 'package:lifeos/features/health/domain/services/health_insights_service.dart';

void main() {
  // English localization for the context-free insight/screening services
  // (their user-facing strings are localized; EN values equal the original
  // English text, so assertions on those strings remain valid).
  final l10n = lookupAppLocalizations(const Locale('en'));
  // ═══════════════════════════════════════════════════════════════════════════
  // 1. Risk Trajectory Projection Engine Tests
  // ═══════════════════════════════════════════════════════════════════════════
  group('RiskTrajectoryService', () {
    test('returns stable with zero data points', () {
      final result = RiskTrajectoryService.computeProjection(
        values: [],
        metricType: 'bp',
      );
      expect(result.direction, TrendDirection.stable);
      expect(result.confidence, 0);
      expect(result.dataPointCount, 0);
    });

    test('returns low confidence with few data points', () {
      final points = RiskTrajectoryService.toDataPoints([
        MapEntry(DateTime(2026, 1, 1), 120),
        MapEntry(DateTime(2026, 1, 15), 122),
        MapEntry(DateTime(2026, 2, 1), 125),
      ]);
      final result = RiskTrajectoryService.computeProjection(
        values: points,
        metricType: 'systolic_bp',
      );
      expect(result.dataPointCount, 3);
      expect(result.confidence, lessThan(0.4));
    });

    test(
      'detects worsening trend for increasing BP (higherIsBetter=false)',
      () {
        final points = RiskTrajectoryService.toDataPoints([
          MapEntry(DateTime(2025, 8, 1), 115),
          MapEntry(DateTime(2025, 9, 1), 118),
          MapEntry(DateTime(2025, 10, 1), 122),
          MapEntry(DateTime(2025, 11, 1), 126),
          MapEntry(DateTime(2025, 12, 1), 130),
          MapEntry(DateTime(2026, 1, 1), 134),
        ]);
        final result = RiskTrajectoryService.computeProjection(
          values: points,
          metricType: 'systolic_bp',
          higherIsBetter: false,
        );
        expect(result.direction, TrendDirection.worsening);
        expect(result.slope, greaterThan(0));
        expect(result.projection6Months, greaterThan(134));
      },
    );

    test(
      'detects improving trend for increasing fitness (higherIsBetter=true)',
      () {
        final points = RiskTrajectoryService.toDataPoints([
          MapEntry(DateTime(2025, 8, 1), 50),
          MapEntry(DateTime(2025, 9, 1), 55),
          MapEntry(DateTime(2025, 10, 1), 60),
          MapEntry(DateTime(2025, 11, 1), 65),
          MapEntry(DateTime(2025, 12, 1), 70),
          MapEntry(DateTime(2026, 1, 1), 75),
        ]);
        final result = RiskTrajectoryService.computeProjection(
          values: points,
          metricType: 'fitnessIndex',
          higherIsBetter: true,
        );
        expect(result.direction, TrendDirection.improving);
      },
    );

    test('projection includes disclaimer', () {
      final result = RiskTrajectoryService.computeProjection(
        values: [],
        metricType: 'test',
      );
      expect(result.disclaimer, contains('Not medical advice'));
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 2. System Strain Engine Tests
  // ═══════════════════════════════════════════════════════════════════════════
  group('SystemStrainService', () {
    test('low strain when all metrics normal', () {
      final result = SystemStrainService.compute(
        restingHRCurrent: 60,
        restingHRBaseline: 60,
        hrvCurrent: 60,
        hrvBaseline: 60,
        sleepDebtHours: 0,
        stressScoreInverse: 80,
        currentWeekLoad: 3000,
        previousWeekLoad: 3000,
      );
      expect(result.category, StrainCategory.low);
      expect(result.finalScore, lessThan(30));
    });

    test('high strain when all metrics elevated', () {
      final result = SystemStrainService.compute(
        restingHRCurrent: 75,
        restingHRBaseline: 60,
        hrvCurrent: 30,
        hrvBaseline: 60,
        sleepDebtHours: 10,
        stressScoreInverse: 15,
        currentWeekLoad: 6000,
        previousWeekLoad: 3000,
      );
      expect(result.category, StrainCategory.high);
      expect(result.finalScore, greaterThan(70));
    });

    test('normalizes each component to 0-100', () {
      final result = SystemStrainService.compute(
        restingHRCurrent: 60,
        restingHRBaseline: 60,
        hrvCurrent: 60,
        hrvBaseline: 60,
        sleepDebtHours: 5,
        stressScoreInverse: 50,
        currentWeekLoad: 3000,
        previousWeekLoad: 3000,
      );
      expect(result.restingHRTrend, greaterThanOrEqualTo(0));
      expect(result.restingHRTrend, lessThanOrEqualTo(100));
      expect(result.hrvDeviation, greaterThanOrEqualTo(0));
      expect(result.hrvDeviation, lessThanOrEqualTo(100));
      expect(result.sleepDebt, greaterThanOrEqualTo(0));
      expect(result.sleepDebt, lessThanOrEqualTo(100));
    });

    test('contributing factors populated for elevated metrics', () {
      final result = SystemStrainService.compute(
        restingHRCurrent: 72,
        restingHRBaseline: 60,
        hrvCurrent: 35,
        hrvBaseline: 60,
        sleepDebtHours: 8,
        stressScoreInverse: 20,
        currentWeekLoad: 5000,
        previousWeekLoad: 3000,
      );
      expect(result.contributingFactors, isNotEmpty);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 3. Cardiometabolic Risk Model Tests
  // ═══════════════════════════════════════════════════════════════════════════
  group('CardiometabolicRiskEngine', () {
    test('low risk for young healthy individual', () {
      final result = CardiometabolicRiskEngine.compute(
        age: 28,
        sex: 0,
        systolicBP: 115,
        hba1c: 5.0,
        smoker: false,
        totalCholesterol: 180,
        hdl: 65,
      );
      expect(result.category, CardiometabolicRiskCategory.low);
      expect(result.riskScore, lessThan(20));
      expect(result.confidence, greaterThan(0.8));
    });

    test('elevated risk with multiple risk factors', () {
      final result = CardiometabolicRiskEngine.compute(
        age: 60,
        sex: 1,
        systolicBP: 145,
        hba1c: 6.8,
        smoker: true,
        totalCholesterol: 250,
        hdl: 35,
      );
      expect(result.category, CardiometabolicRiskCategory.elevated);
      expect(result.riskScore, greaterThan(40));
    });

    test('reduced confidence when data is missing', () {
      final full = CardiometabolicRiskEngine.compute(
        age: 50,
        sex: 1,
        systolicBP: 130,
        hba1c: 5.8,
        smoker: false,
        totalCholesterol: 210,
        hdl: 50,
      );
      final partial = CardiometabolicRiskEngine.compute(
        age: 50,
        sex: 1,
        smoker: false,
      );
      expect(partial.confidence, lessThan(full.confidence));
    });

    test('HDL protective factor reduces score', () {
      final highHDL = CardiometabolicRiskEngine.compute(
        age: 40,
        sex: 0,
        hdl: 65,
        smoker: false,
      );
      final lowHDL = CardiometabolicRiskEngine.compute(
        age: 40,
        sex: 0,
        hdl: 35,
        smoker: false,
      );
      expect(highHDL.riskScore, lessThan(lowHDL.riskScore));
    });

    test('disclaimer is always present', () {
      final result = CardiometabolicRiskEngine.compute(age: 30, sex: 0);
      expect(result.disclaimer, contains('Not a clinical diagnosis'));
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 4. Inflammation Watch Tests
  // ═══════════════════════════════════════════════════════════════════════════
  group('InflammationWatchService', () {
    test('returns stable with no data', () {
      final result = InflammationWatchService.analyze(crpReadings: []);
      expect(result.spikeDetected, false);
      expect(result.trendDirection, TrendDirection.stable);
    });

    test('detects spike when CRP doubles from baseline', () {
      final readings = [
        CRPReading(date: DateTime(2025, 10, 1), valueMgL: 0.8),
        CRPReading(date: DateTime(2025, 11, 1), valueMgL: 0.9),
        CRPReading(date: DateTime(2025, 12, 1), valueMgL: 1.0),
        CRPReading(date: DateTime(2026, 1, 1), valueMgL: 5.0),
      ];
      final result = InflammationWatchService.analyze(crpReadings: readings);
      expect(result.spikeDetected, true);
      expect(result.interpretation, contains('spike'));
    });

    test('no spike for gradual increase within normal range', () {
      final readings = [
        CRPReading(date: DateTime(2025, 10, 1), valueMgL: 0.5),
        CRPReading(date: DateTime(2025, 11, 1), valueMgL: 0.6),
        CRPReading(date: DateTime(2025, 12, 1), valueMgL: 0.7),
        CRPReading(date: DateTime(2026, 1, 1), valueMgL: 0.8),
      ];
      final result = InflammationWatchService.analyze(crpReadings: readings);
      expect(result.spikeDetected, false);
    });

    test('correlates with training load spike', () {
      final readings = [
        CRPReading(date: DateTime(2025, 10, 1), valueMgL: 0.8),
        CRPReading(date: DateTime(2025, 11, 1), valueMgL: 0.9),
        CRPReading(date: DateTime(2025, 12, 1), valueMgL: 1.0),
        CRPReading(date: DateTime(2026, 1, 1), valueMgL: 4.0),
      ];
      final result = InflammationWatchService.analyze(
        crpReadings: readings,
        recentTrainingLoadSpike: true,
      );
      expect(result.possibleCorrelations, isNotEmpty);
      expect(
        result.possibleCorrelations.first,
        contains('Training load spike'),
      );
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 5. Autonomic Balance Detection Tests
  // ═══════════════════════════════════════════════════════════════════════════
  group('AutonomicBalanceService', () {
    test('detects sympathetic elevated state', () {
      final result = AutonomicBalanceService.detect(
        hrvValues: [65, 63, 60, 58, 55, 52, 48, 45, 42, 40, 38, 36, 34, 32],
        stressScore: 25,
        sleepAvgHours: 5.5,
      );
      expect(result.state, AutonomicState.sympatheticElevated);
    });

    test('detects recovery dominant state', () {
      final result = AutonomicBalanceService.detect(
        hrvValues: [40, 42, 44, 46, 48, 50, 52, 55, 58, 60, 62, 65, 68, 70],
        stressScore: 80,
        sleepAvgHours: 8.0,
      );
      expect(result.state, AutonomicState.recoveryDominant);
    });

    test('detects balanced state', () {
      final result = AutonomicBalanceService.detect(
        hrvValues: [55, 56, 54, 55, 56, 55, 54, 56, 55, 55, 54, 55, 56, 55],
        stressScore: 60,
        sleepAvgHours: 7.0,
      );
      expect(result.state, AutonomicState.balanced);
    });

    test('handles insufficient HRV data gracefully', () {
      final result = AutonomicBalanceService.detect(
        hrvValues: [55, 60],
        stressScore: 60,
        sleepAvgHours: 7.0,
      );
      expect(result.state, AutonomicState.balanced);
    });

    test('disclaimer is always present', () {
      final result = AutonomicBalanceService.detect(
        hrvValues: [55],
        stressScore: 50,
        sleepAvgHours: 7,
      );
      expect(result.disclaimer, contains('Behavioral insight'));
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 6. Preventive Screening Tests
  // ═══════════════════════════════════════════════════════════════════════════
  group('PreventiveScreeningService', () {
    test('generates base reminders for young adult', () {
      final reminders = PreventiveScreeningService.generateReminders(
        l10n: l10n,
        age: 25,
      );
      expect(reminders.length, greaterThan(4));
      expect(reminders.any((r) => r.type == ScreeningType.annualCheckup), true);
      expect(reminders.any((r) => r.type == ScreeningType.dental), true);
    });

    test('adds colon screening for adults 45+', () {
      final under45 = PreventiveScreeningService.generateReminders(
        l10n: l10n,
        age: 40,
      );
      final over45 = PreventiveScreeningService.generateReminders(
        l10n: l10n,
        age: 50,
      );
      final colonUnder = under45.any(
        (r) => r.type == ScreeningType.colonScreening,
      );
      final colonOver = over45.any(
        (r) => r.type == ScreeningType.colonScreening,
      );
      expect(colonUnder, false);
      expect(colonOver, true);
    });

    test('marks reminders as overdue when never completed', () {
      final reminders = PreventiveScreeningService.generateReminders(
        l10n: l10n,
        age: 30,
      );
      for (final r in reminders) {
        expect(r.isOverdue, true);
      }
    });

    test('marks recently completed screening as not overdue', () {
      final reminders = PreventiveScreeningService.generateReminders(
        l10n: l10n,
        age: 30,
        completedScreenings: {
          ScreeningType.dental: DateTime.now().subtract(
            const Duration(days: 30),
          ),
        },
      );
      final dental = reminders.firstWhere(
        (r) => r.type == ScreeningType.dental,
      );
      expect(dental.isOverdue, false);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 7. Advanced AI Insights Generation Tests
  // ═══════════════════════════════════════════════════════════════════════════
  group('HealthInsightsService.generateAdvanced', () {
    test('generates system strain insight when elevated', () {
      final strain = SystemStrainService.compute(
        restingHRCurrent: 72,
        restingHRBaseline: 60,
        hrvCurrent: 35,
        hrvBaseline: 60,
        sleepDebtHours: 8,
        stressScoreInverse: 20,
        currentWeekLoad: 6000,
        previousWeekLoad: 3000,
      );
      final insights = HealthInsightsService.generateAdvanced(
        l10n: l10n,
        systemStrain: strain,
      );
      expect(insights.any((i) => i.id == 'system_strain_elevated'), true);
    });

    test('generates autonomic insight for sympathetic elevated', () {
      final balance = AutonomicBalanceService.detect(
        hrvValues: [65, 63, 60, 58, 55, 52, 48, 45, 42, 40, 38, 36, 34, 32],
        stressScore: 25,
        sleepAvgHours: 5.5,
      );
      final insights = HealthInsightsService.generateAdvanced(
        l10n: l10n,
        autonomicBalance: balance,
      );
      expect(insights.any((i) => i.id == 'autonomic_sympathetic'), true);
    });

    test('generates cardiometabolic insight for elevated risk', () {
      final risk = CardiometabolicRiskEngine.compute(
        age: 60,
        sex: 1,
        systolicBP: 145,
        hba1c: 6.8,
        smoker: true,
        totalCholesterol: 250,
        hdl: 35,
      );
      final insights = HealthInsightsService.generateAdvanced(
        l10n: l10n,
        cardioRisk: risk,
      );
      expect(
        insights.any((i) => i.id == 'cardiometabolic_risk_elevated'),
        true,
      );
    });

    test('generates CRP spike insight', () {
      final trend = InflammationWatchService.analyze(
        crpReadings: [
          CRPReading(date: DateTime(2025, 10, 1), valueMgL: 0.8),
          CRPReading(date: DateTime(2025, 11, 1), valueMgL: 0.9),
          CRPReading(date: DateTime(2025, 12, 1), valueMgL: 1.0),
          CRPReading(date: DateTime(2026, 1, 1), valueMgL: 5.0),
        ],
      );
      final insights = HealthInsightsService.generateAdvanced(
        l10n: l10n,
        inflammationTrend: trend,
      );
      expect(insights.any((i) => i.id == 'crp_spike'), true);
    });

    test('generates screening reminder insight when overdue', () {
      final reminders = PreventiveScreeningService.generateReminders(
        l10n: l10n,
        age: 30,
      );
      final insights = HealthInsightsService.generateAdvanced(
        l10n: l10n,
        screeningReminders: reminders,
      );
      expect(insights.any((i) => i.id == 'screening_overdue'), true);
    });

    test('returns empty list when all metrics normal', () {
      final strain = SystemStrainService.compute(
        restingHRCurrent: 60,
        restingHRBaseline: 60,
        hrvCurrent: 60,
        hrvBaseline: 60,
        sleepDebtHours: 0,
        stressScoreInverse: 80,
        currentWeekLoad: 3000,
        previousWeekLoad: 3000,
      );
      final balance = AutonomicBalanceService.detect(
        hrvValues: [55, 56, 54, 55, 56, 55, 54, 56, 55, 55, 54, 55, 56, 55],
        stressScore: 70,
        sleepAvgHours: 7.5,
      );
      final risk = CardiometabolicRiskEngine.compute(
        age: 30,
        sex: 0,
        systolicBP: 115,
        hba1c: 5.0,
        smoker: false,
        totalCholesterol: 180,
        hdl: 65,
      );
      final insights = HealthInsightsService.generateAdvanced(
        l10n: l10n,
        systemStrain: strain,
        autonomicBalance: balance,
        cardioRisk: risk,
        screeningReminders: [],
      );
      expect(insights, isEmpty);
    });
  });
}
