// Dürüstlük testleri — /health/score-detail (v2 L1.2/L1.3).
//
// T1 deseni: taze kurulumda (hiçbir alanda yeterli veri yok) ekran EmptyState
// gösterir — sabitten skor UYDURULMAZ. Veri varken gerçek motor çıktısı +
// "nasıl hesaplandı" şeffaflık bölümü render edilir.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/uhi_v2.dart';
import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/screens/health_score_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/widgets/health_ui04.dart';

UHIv2Result _result({
  required double total,
  required Map<HealthDimension, SubScore> subScores,
  required Map<HealthDimension, double> adjusted,
  required Map<HealthDimension, double> weights,
  required int activeDims,
  double confidence = 0.9,
  double strain = 0,
  Map<HealthDimension, String> missing = const {},
}) {
  final now = DateTime(2026, 7, 18);
  return UHIv2Result(
    computedAt: now,
    rangeStart: now.subtract(const Duration(days: 7)),
    rangeEnd: now,
    profile: HealthGoalProfile.balanced,
    totalScore: total,
    totalConfidence: confidence,
    subScores: subScores,
    adjustedSubScores: adjusted,
    appliedWeights: weights,
    strainModifier: strain,
    autonomicModifier: 0,
    explanation: UHIv2Explanation(
      totalScore: total,
      totalConfidence: confidence,
      profile: HealthGoalProfile.balanced,
      positiveContributors: const [],
      negativeContributors: const [],
      dataQuality: DataQualitySummary(
        activeDimensions: activeDims,
        totalDimensions: 6,
        averageConfidence: confidence,
        missingComponents: missing,
      ),
      trendNotes: const [],
      actionSuggestions: const [],
    ),
  );
}

Widget _harness(UHIv2Result result) => ProviderScope(
  overrides: [uhiV2Provider.overrideWith((ref) async => result)],
  child: const MaterialApp(
    locale: Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: HealthScoreDetailScreen(),
  ),
);

void main() {
  testWidgets(
    'fresh install: no active dimension → honest EmptyState, no score',
    (tester) async {
      final empty = _result(
        total: 70, // motorun nötr değeri bile olsa GÖSTERİLMEMELİ
        subScores: const {},
        adjusted: const {},
        weights: const {},
        activeDims: 0,
      );
      await tester.pumpWidget(_harness(empty));
      await tester.pumpAndSettle();

      expect(find.byType(HealthNote), findsOneWidget);
      expect(find.text('70'), findsNothing); // skor uydurulmadı
    },
  );

  testWidgets('with real data: score + window + how-it-is-calculated section', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final withData = _result(
      total: 78,
      subScores: const {
        HealthDimension.sleep: SubScore(
          dimension: HealthDimension.sleep,
          value: 80,
          confidence: 0.9,
          guidelineRef: 'AASM 2015',
        ),
      },
      adjusted: const {HealthDimension.sleep: 78},
      weights: const {HealthDimension.sleep: 1.0},
      activeDims: 1,
      strain: -1.2,
      missing: const {HealthDimension.nutrition: 'no data'},
    );
    await tester.pumpWidget(_harness(withData));
    await tester.pumpAndSettle();

    expect(find.text('78'), findsWidgets); // gerçek toplam skor
    expect(find.text('SKOR NASIL HESAPLANIYOR'), findsOneWidget);
    expect(find.text('AASM 2015'), findsOneWidget); // bilimsel referans
    expect(
      find.textContaining('SON 7 GÜN'),
      findsOneWidget,
    ); // pencere (kahraman etiketi büyük harf)
    expect(find.textContaining('Sistem yükü düzeltmesi'), findsOneWidget);
    expect(
      find.textContaining('Beslenme: dahil edilmedi'),
      findsOneWidget,
    ); // hariç tutulan dürüstçe listelenir
    expect(find.textContaining('Uyku'), findsWidgets); // alan kartı
  });
}
