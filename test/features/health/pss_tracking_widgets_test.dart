// Real product screen/provider fixtures; no Hive/native/account access. UNRUN.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/presentation/screens/pss10_screen.dart';
import 'package:lifeos/features/health/presentation/screens/stress_mind_screen.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/providers/health_viewmodels_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/presentation/pss10_collection_policy.dart';
import 'package:lifeos/shared/design/tokens.dart';

List<int> _responsesForTotal(int total) {
  var remaining = total;
  return List<int>.generate(10, (index) {
    final points = remaining > 4 ? 4 : remaining;
    remaining -= points;
    return {3, 4, 6, 7}.contains(index) ? 4 - points : points;
  });
}

PSS10Result _result(int total) => PSS10Result(
  id: 'existing-$total',
  date: DateTime(2026, 10, 19),
  responses: _responsesForTotal(total),
  totalScore: total,
);

Widget _harness(ProviderContainer container, Widget home) =>
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

void _expectNoCategory(WidgetTester tester, AppLocalizations l10n) {
  for (final label in [
    l10n.healthPss10InterpretLow,
    l10n.healthPss10InterpretModerate,
    l10n.healthPss10InterpretHigh,
    l10n.healthStressPss10InterpretLow,
    l10n.healthStressPss10InterpretModerate,
    l10n.healthStressPss10InterpretHigh,
  ].toSet()) {
    expect(find.text(label), findsNothing);
  }
}

Future<void> _answer(WidgetTester tester, List<int> responses) async {
  // The real ten question cards each have a Wrap of five tappable responses.
  // We exercise the screen's actual submit path rather than setting its state.
  for (var index = 0; index < responses.length; index++) {
    final option = find
        .descendant(
          of: find.byType(Wrap).at(index),
          matching: find.byType(GestureDetector),
        )
        .at(responses[index]);
    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pump();
  }
}

void main() {
  for (final total in [0, 13, 14, 26, 27, 40]) {
    testWidgets(
      'submitted total $total is neutral and preserves actual responses',
      (tester) async {
        final container = ProviderContainer(
          overrides: [pss10CollectionEnabledProvider.overrideWithValue(true)],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(_harness(container, const PSS10Screen()));
        final context = tester.element(find.byType(PSS10Screen));
        final l10n = AppLocalizations.of(context)!;
        final responses = _responsesForTotal(total);
        await _answer(tester, responses);
        final submit = find.text(l10n.healthPss10Submit);
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pump();

        final saved = container.read(latestPSS10Provider);
        expect(saved, isNotNull);
        expect(saved!.id, isNotEmpty);
        expect(saved.totalScore, total);
        expect(saved.responses, responses);
        expect(find.text('$total / 40'), findsOneWidget);
        final displayed = tester.widget<Text>(find.text('$total / 40'));
        expect(displayed.style!.color, LifePalette.of(context).accent);
        _expectNoCategory(tester, l10n);
        expect(find.text(l10n.healthPss10ResultDisclaimer), findsOneWidget);
        expect(
          find.byType(Wrap),
          findsNothing,
        ); // completion, not another question run
      },
    );

    testWidgets(
      'existing total $total is shown without a clinical band or recoloring',
      (tester) async {
        final previous = _result(total);
        final container = ProviderContainer(
          overrides: [
            pss10CollectionEnabledProvider.overrideWithValue(true),
            stressAnalyticsVMProvider.overrideWith(
              (ref) => StressAnalyticsVM(
                pss10: previous,
                dailyStressHistory: const [],
                averageStressText: '',
                breathworkSessions: 0,
              ),
            ),
            moodRecordsProvider.overrideWith((ref) async => []),
          ],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(_harness(container, const StressMindScreen()));
        await tester.pump();
        final context = tester.element(find.byType(StressMindScreen));
        final l10n = AppLocalizations.of(context)!;
        final scoreLabel = l10n.healthStressPss10LatestScore(total);
        expect(find.text(scoreLabel), findsOneWidget);
        expect(
          tester.widget<Text>(find.text(scoreLabel)).style!.color,
          LifePalette.of(context).inkPrimary,
        );
        expect(
          find.text(l10n.healthStressPss10Completed('19/10/2026')),
          findsOneWidget,
        );
        expect(find.text(l10n.healthPss10ResultDisclaimer), findsOneWidget);
        _expectNoCategory(tester, l10n);
        expect(container.read(stressAnalyticsVMProvider).pss10, same(previous));
        expect(previous.toJson(), _result(total).toJson());
      },
    );
  }

  testWidgets(
    'incomplete questionnaire does not overwrite the previous result',
    (tester) async {
      final container = ProviderContainer(
        overrides: [pss10CollectionEnabledProvider.overrideWithValue(true)],
      );
      addTearDown(container.dispose);
      final previous = _result(20);
      container.read(latestPSS10Provider.notifier).state = previous;
      await tester.pumpWidget(_harness(container, const PSS10Screen()));
      final l10n = AppLocalizations.of(
        tester.element(find.byType(PSS10Screen)),
      )!;
      expect(find.text('PSS-10 questionnaire'), findsOneWidget);
      expect(find.text(l10n.healthPss10AnsweredCount(0)), findsOneWidget);
      final button = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, l10n.healthPss10AnsweredCount(0)),
      );
      expect(button.onPressed, isNull);
      expect(container.read(latestPSS10Provider), same(previous));
      expect(find.text(l10n.healthPss10Submit), findsNothing);
    },
  );

  testWidgets('no prior questionnaire remains an empty state, not a zero result', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        pss10CollectionEnabledProvider.overrideWithValue(true),
        stressAnalyticsVMProvider.overrideWith(
          (ref) => const StressAnalyticsVM(
            dailyStressHistory: [],
            averageStressText: '',
            breathworkSessions: 0,
          ),
        ),
        moodRecordsProvider.overrideWith((ref) async => []),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(_harness(container, const StressMindScreen()));
    await tester.pump();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(StressMindScreen)),
    )!;
    expect(find.text('PSS-10 perceived stress questionnaire'), findsOneWidget);
    expect(
      l10n.healthStressPss10NotTaken,
      'No PSS-10 questionnaire recorded yet. You can use it to track perceived stress over time.',
    );
    expect(
      l10n.healthStressPss10Citation,
      'PSS-10 measures self-reported perceived stress. It does not provide a diagnosis or score cutoffs.',
    );
    expect(
      l10n.healthInsightStressActionStep1,
      'Review your recent stress records',
    );
    expect(find.text(l10n.healthStressPss10NotTaken), findsOneWidget);
    expect(find.text(l10n.healthStressPss10LatestScore(0)), findsNothing);
    _expectNoCategory(tester, l10n);
  });
}
