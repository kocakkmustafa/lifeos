// lifeos-12: critical finance/health outputs that used to be built as
// English outside ARB now render in each of the 14 product languages. Real
// l10n lookup and the real StressFrontScreen; synthetic values only.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/services/cardiometabolic_risk_service.dart';
import 'package:lifeos/features/health/domain/services/health_insights_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/presentation/screens/stress_front_screen.dart';
import 'package:lifeos/features/today/presentation/widgets/ai_confirmation_sheet.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _locales = <Locale>[
  Locale('en'),
  Locale('tr'),
  Locale('es', '419'),
  Locale('pt', 'BR'),
  Locale('de'),
  Locale('fr'),
  Locale('ja'),
  Locale('ar'),
  Locale('it'),
  Locale('ko'),
  Locale('id'),
  Locale('pl'),
  Locale('hi'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
];

/// English fragments that must not appear in a non-English rendering
/// ('protein'/'cardio' are omitted: they are also Turkish/Indonesian/Polish).
const _english = [
  'Health:',
  'water',
  ' sleep',
  'workout',
  'Study:',
  'Alignment:',
  'Not understood',
  'Investment',
  'HOW COMPUTED',
  'Raw:',
  'Normalized:',
  'Weight:',
  'Contribution:',
  'References',
  'avg:',
  'Hypertension',
  'Diabetes',
  'risk factor',
  'Systolic',
  'Age ',
];

AiAction _action(String type, Map<String, dynamic> data) =>
    AiAction(type: type, date: '2026-10-21', data: data);

void main() {
  for (final locale in _locales) {
    final tag = locale.toLanguageTag();
    final english = locale.languageCode == 'en';

    void expectLocalized(String text) {
      if (english) return;
      for (final fragment in _english) {
        expect(text, isNot(contains(fragment)), reason: '$tag: $text');
      }
    }

    test('$tag AI confirmation summaries are localized and use the profile '
        'currency', () {
      final l10n = lookupAppLocalizations(locale);
      final summaries = [
        aiActionSummary(
          l10n,
          _action('health_log', {
            'calories': 420,
            'protein_g': 30,
            'water_ml': 500,
            'sleep_hours': 7.5,
            'cardio_minutes': 25,
            'workout_completed': true,
          }),
        ),
        aiActionSummary(
          l10n,
          _action('finance_tx', {'tx_type': 'invest', 'amount': 1500.5}),
          currencySymbol: '₺',
        ),
        aiActionSummary(
          l10n,
          _action('education_log', {'minutes_studied': 40}),
        ),
        aiActionSummary(
          l10n,
          _action('life_alignment', {'alignment_score': 70}),
        ),
        aiActionSummary(l10n, _action('unknown', {'reason': 'x'})),
      ];
      for (final s in summaries) {
        expectLocalized(s);
        expect(s, isNot(contains(r'$')), reason: 'no assumed dollar');
      }
      expect(summaries[1], contains('₺1500.50'));
      expect(summaries[0], contains('420'));
      expect(summaries[3], contains('70/100'));
    });

    test('$tag stress average and cardiometabolic factor are localized', () {
      final l10n = lookupAppLocalizations(locale);
      expectLocalized(l10n.healthStressAverage('3.0'));
      expect(l10n.healthStressAverage('3.0'), contains('3.0'));
      final risk = CardiometabolicRiskEngine.compute(
        age: 70,
        sex: 1,
        systolicBP: 150,
        hba1c: 7,
        smoker: true,
        totalCholesterol: 260,
        hdl: 35,
      );
      final insight = HealthInsightsService.generateAdvanced(
        l10n: l10n,
        cardioRisk: risk,
      ).singleWhere((i) => i.id == 'cardiometabolic_risk_elevated');
      expectLocalized(insight.reason);
      expect(insight.reason, contains('≥65'));
      expect(insight.reason, contains(l10n.healthCardioFactorAge));
    });

    testWidgets('$tag stress "how computed" panel is localized', (
      tester,
    ) async {
      // Build the whole lazy list, including the panel below the fold.
      await tester.binding.setSurfaceSize(const Size(800, 6000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const StressFrontScreen(),
          ),
        ),
      );
      await tester.pump();
      final section = tester.widget<HowComputedSection>(
        find.byType(HowComputedSection),
      );
      final l10n = lookupAppLocalizations(locale);
      expect(
        section.explanation,
        startsWith(l10n.todayStressComputationHeader),
      );
      expectLocalized(section.explanation);
      expect(section.explanation, contains('NASA-TLX'));
      expect(tester.takeException(), isNull);
    });
  }
}
