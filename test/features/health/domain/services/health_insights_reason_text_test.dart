import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/services/cardiometabolic_score_service.dart';
import 'package:lifeos/features/health/domain/services/health_insights_service.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/unified_health_index_engine.dart';
import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// The health insight reasons are whole sentences of the app language: no
/// reason ends with a space (the empty `{detail}` is gone), and the
/// cardiometabolic warning names the measured value that is out of range,
/// with its number and unit in the format of the language.
UHIv2Result _score(Map<HealthDimension, SubScore> subs) {
  final now = DateTime(2026, 12, 25);
  return UnifiedHealthIndexEngine.compute(
    profile: HealthGoalProfile.balanced,
    rawSubScores: subs.values.toList(),
    rangeStart: now.subtract(const Duration(days: 7)),
    rangeEnd: now,
  );
}

List<HealthInsight> _insights(
  Object lang, {
  double? sbp,
  double? dbp,
  double? hba1c,
}) {
  final locale = lang is Locale ? lang : Locale(lang as String);
  Intl.defaultLocale = locale.toLanguageTag().replaceAll('-', '_');
  final cardio = CardiometabolicScoreService.compute(
    systolicBP: sbp,
    diastolicBP: dbp,
    bpMeasurementCount: sbp == null ? 0 : 4,
    hba1c: hba1c,
  )!;
  return HealthInsightsService.generate(
    l10n: lookupAppLocalizations(locale),
    uhi: _score({
      HealthDimension.cardiometabolic: cardio,
      HealthDimension.stress: const SubScore(
        dimension: HealthDimension.stress,
        value: 25,
        confidence: 0.6,
        explain: ['PSS-10: 30/40 (High stress)'],
      ),
      HealthDimension.sleep: const SubScore(
        dimension: HealthDimension.sleep,
        value: 30,
        confidence: 0.6,
        explain: ['Uyku: %62'],
      ),
      HealthDimension.fitness: const SubScore(
        dimension: HealthDimension.fitness,
        value: 50,
        confidence: 0.6,
        explain: ['Steps: 4000'],
      ),
    }),
  );
}

String _cardio(List<HealthInsight> list) =>
    list.firstWhere((i) => i.id == 'cardiometabolic_attention').reason;

void main() {
  tearDown(() => Intl.defaultLocale = null);

  test('no reason ends with a space or carries a code explain line', () {
    for (final lang in AppLocalizations.supportedLocales) {
      final tag = lang.toLanguageTag().replaceAll('-', '_');
      final list = _insights(lang, sbp: 150, dbp: 95, hba1c: 6.8);
      expect(list.length, greaterThanOrEqualTo(4), reason: tag);
      for (final i in list) {
        expect(i.reason, isNot(endsWith(' ')), reason: '$tag ${i.id}');
        expect(i.reason, i.reason.trim(), reason: '$tag ${i.id}');
        expect(i.reason, isNot(contains('{')), reason: '$tag ${i.id}');
        expect(i.reason, isNot(contains('PSS-10')), reason: '$tag ${i.id}');
        expect(i.reason, isNot(contains('Uyku')), reason: '$tag ${i.id}');
      }
    }
  });

  test('cardio reason names blood pressure and HbA1c in tr, en, ar', () {
    final tr = _cardio(_insights('tr', sbp: 150, dbp: 95, hba1c: 6.8));
    expect(tr, contains('150/95 mmHg'));
    expect(tr, contains('%6,8'));
    expect(tr, contains('tansiyon'));
    expect(tr, contains('HbA1c'));

    final en = _cardio(_insights('en', sbp: 150, dbp: 95, hba1c: 6.8));
    expect(en, contains('150/95 mmHg'));
    expect(en, contains('6.8%'));
    expect(en, contains('blood pressure'));

    final ar = _cardio(_insights('ar', sbp: 150, dbp: 95, hba1c: 6.8));
    expect(ar, contains('mmHg'));
    expect(ar, contains('HbA1c'));
    expect(
      ar,
      contains(Intl.withLocale('ar', () => NumberFormat('0').format(150))),
    );
    expect(ar, isNot(contains('Some cardiometabolic')));
  });

  test('only the value out of range is named', () {
    // HbA1c normal, blood pressure stage 2: score below 60.
    final bpOnly = _cardio(_insights('en', sbp: 160, dbp: 100, hba1c: 5.2));
    expect(bpOnly, contains('160/100 mmHg'));
    expect(bpOnly, isNot(contains('HbA1c')));

    // Only HbA1c measured, in the diabetes range.
    final a1cOnly = _cardio(_insights('tr', hba1c: 7.25));
    expect(a1cOnly, contains('%7,25'), reason: 'all measured digits kept');
    expect(a1cOnly, isNot(contains('mmHg')));
  });

  test('a saved score without measured values keeps the general sentence', () {
    Intl.defaultLocale = 'en';
    final cardio = SubScore.fromJson(const {
      'dimension': 'cardiometabolic',
      'value': 30,
      'confidence': 0.7,
    });
    final list = HealthInsightsService.generate(
      l10n: lookupAppLocalizations(const Locale('en')),
      uhi: _score({HealthDimension.cardiometabolic: cardio}),
    );
    expect(
      _cardio(list),
      'Some cardiometabolic indicators are outside the normal range.',
    );
  });

  test('L2-103: the stress warning is decided by the score it names', () {
    Intl.defaultLocale = 'en';
    final l10n = lookupAppLocalizations(const Locale('en'));
    var drawnOver = 0;
    var warned = 0;
    for (final confidence in [0.3, 0.45, 0.6, 0.8, 1.0]) {
      for (var value = 0.0; value <= 100; value++) {
        final uhi = _score({
          HealthDimension.stress: SubScore(
            dimension: HealthDimension.stress,
            value: value,
            confidence: confidence,
          ),
        });
        final shown = uhi.scoreOf(HealthDimension.stress);
        final warning = HealthInsightsService.generate(
          l10n: l10n,
          uhi: uhi,
        ).where((i) => i.id == 'stress_high').toList();
        final why = 'value $value, confidence $confidence, shown $shown';
        expect(
          warning.length,
          shown != null && shown < 50 ? 1 : 0,
          reason: why,
        );
        if (value < 50 && (shown ?? 0) >= 50) drawnOver++;
        if (warning.isEmpty) continue;
        warned++;
        expect(warning.single.reason, contains('$shown/100'), reason: why);
        expect(
          warning.single.severity,
          shown! < 30 ? InsightSeverity.alert : InsightSeverity.nudge,
          reason: why,
        );
      }
    }
    // Both sides were really seen: a low value shown as 50 or more, and a
    // warning.
    expect(drawnOver, greaterThan(0));
    expect(warned, greaterThan(0));
  });

  test('measured values survive the JSON round trip', () {
    final s = CardiometabolicScoreService.compute(
      systolicBP: 141,
      diastolicBP: 88,
      bpMeasurementCount: 3,
      hba1c: 6.1,
    )!;
    final back = SubScore.fromJson(s.toJson());
    expect(back.measured, {
      CardiometabolicScoreService.systolicKey: 141,
      CardiometabolicScoreService.diastolicKey: 88,
      CardiometabolicScoreService.hba1cKey: 6.1,
    });
  });
}
