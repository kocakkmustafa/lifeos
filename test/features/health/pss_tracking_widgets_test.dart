// Real product screen/provider fixtures; no Hive/native/account access.
// New PSS-10 collection is removed: these cover read-only display of existing
// results only.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/data/repositories/pss10_repository.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/presentation/screens/pss10_screen.dart';
import 'package:lifeos/features/health/presentation/screens/stress_mind_screen.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/providers/health_viewmodels_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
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

void _expectNoCategory() {
  for (final label in const [
    'Low perceived stress',
    'Moderate perceived stress',
    'High perceived stress',
  ]) {
    expect(find.text(label), findsNothing);
  }
}

// LIFE-UI-08d: PSS-10 artık kalıcı depodan okunur (tek kaynak). Test deposu
// bellek içi sahte; Hive/hesap yok. Gerçek Hive turu: pss10_persistence_test.
class _MemPss extends Pss10Repository {
  List<PSS10Result> items = [];
  @override
  Future<List<PSS10Result>> getAll() async => items;
}

final _mem = _MemPss();
final _memOverride = pss10RepoProvider.overrideWithValue(_mem);

void main() {
  setUp(() => _mem.items = []);
  for (final total in [0, 13, 14, 26, 27, 40]) {
    testWidgets(
      'existing total $total is shown without a clinical band or recoloring',
      (tester) async {
        final previous = _result(total);
        final container = ProviderContainer(
          overrides: [
            _memOverride,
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
        expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
        expect(find.byIcon(Icons.edit_note), findsNothing);
        _expectNoCategory();
        expect(container.read(stressAnalyticsVMProvider).pss10, same(previous));
        expect(previous.toJson(), _result(total).toJson());
      },
    );

    testWidgets('history screen shows existing total $total read-only', (
      tester,
    ) async {
      final previous = _result(total);
      final container = ProviderContainer(overrides: [_memOverride]);
      addTearDown(container.dispose);
      _mem.items = [previous];
      await tester.pumpWidget(_harness(container, const PSS10Screen()));
      await tester.pump();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(PSS10Screen)),
      )!;
      expect(find.text('PSS-10 questionnaire'), findsOneWidget);
      expect(
        find.text(l10n.healthStressPss10LatestScore(total)),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
      expect(find.text(l10n.healthPss10Reference), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNothing);
      expect(
        find.descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(GestureDetector),
        ),
        findsNothing,
      );
      _expectNoCategory();
      expect(container.read(latestPSS10Provider), same(previous));
    });
  }

  testWidgets('no prior result remains an explanation, not a zero result', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        _memOverride,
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
      l10n.healthStressPss10Citation,
      'PSS-10 measures self-reported perceived stress. It does not provide a diagnosis or score cutoffs.',
    );
    expect(
      l10n.healthInsightStressActionStep1,
      'Review your recent stress records',
    );
    expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
    expect(find.text(l10n.healthStressPss10LatestScore(0)), findsNothing);
    expect(find.byIcon(Icons.edit_note), findsNothing);
    _expectNoCategory();
  });
}
