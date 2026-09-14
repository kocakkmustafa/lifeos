import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/ai_routine_suggester.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';
import 'package:lifeos/features/routines/routine_analytics.dart';
import 'package:lifeos/features/routines/routine_detail_screen.dart';
import 'package:lifeos/features/routines/routine_insights_screen.dart';
import 'package:lifeos/features/routines/smart_routine_builder_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _FixedSuggester implements AiRoutineSuggester {
  const _FixedSuggester(this.result);
  final RoutineSuggestion? result;

  @override
  RoutineSuggestion? suggest({
    required String name,
    required String moduleType,
    String? frequencyType,
  }) => result;
}

class _ReadOnlyRoutineRepository implements RoutineRepository {
  _ReadOnlyRoutineRepository(this.routine);
  final Routine routine;

  @override
  Future<Routine?> byId(String id) async => routine;

  @override
  Future<List<RoutineLog>> logsForRoutine(
    String routineId, {
    int days = 365,
  }) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError(
    'Unexpected repository operation: ${invocation.memberName}',
  );
}

Future<void> _show(WidgetTester tester, Finder target) async {
  final scrollable = find
      .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
      .first;
  await tester.scrollUntilVisible(
    target,
    160,
    scrollable: scrollable,
    maxScrolls: 40,
  );
  await tester.pump(const Duration(milliseconds: 50));
}

Widget _app(String locale, Widget screen, {double scale = 1}) => MaterialApp(
  locale: Locale(locale),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: screen,
);

void _viewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const _rules = [
  (
    'journal',
    'life',
    '07:00 — try the start of the day',
    'Try a quiet time that fits your morning.',
    'Saat 07:00 — günün başında dene',
    'Sabahına uyan sakin bir zaman dene.',
  ),
  (
    'sleep',
    'life',
    '22:00 — one hour before bedtime',
    'Choose a consistent time before bed that suits you.',
    'Saat 22:00 — yatış öncesi 1 saat',
    'Sana uyan, yatmadan önce düzenli bir zaman seç.',
  ),
  (
    'workout',
    'life',
    '17:30 — late afternoon',
    'Try this time and adjust it to your schedule.',
    'Saat 17:30 — geç öğleden sonra',
    'Bu saati dene ve programına göre ayarla.',
  ),
  (
    'water',
    'life',
    '08:00 — pair it with breakfast',
    'Use breakfast as a reminder for your routine.',
    'Saat 08:00 — kahvaltıya bağla',
    'Rutinini hatırlamak için kahvaltıyı bir işaret olarak kullan.',
  ),
  (
    'study',
    'life',
    '09:30 — a morning focus block',
    'Reserve a focus block that works for your day.',
    'Saat 09:30 — sabahın derin iş bloğu',
    'Gününe uyan bir odaklanma aralığı ayır.',
  ),
  (
    'budget',
    'life',
    'Sunday 20:00 — weekly review',
    'Set aside a weekly time to review your finances.',
    'Pazar 20:00 — haftalık değerlendirme',
    'Mali durumunu değerlendirmek için haftalık bir zaman ayır.',
  ),
  (
    'xyz',
    'health',
    'Try 07:30',
    'Pick a regular time that fits your day.',
    'Saat 07:30 önerisi',
    'Gününe uyan düzenli bir zaman seç.',
  ),
  (
    'xyz',
    'finance',
    'Consider a weekly review',
    'Try a weekly schedule and adjust it as needed.',
    'Haftalık değerlendirme düşün',
    'Haftalık bir program dene ve ihtiyacına göre ayarla.',
  ),
  (
    'xyz',
    'education',
    '09:00 — a morning focus window',
    'Choose a study time that suits your schedule.',
    'Saat 09:00 — sabah odak penceresi',
    'Programına uyan bir çalışma zamanı seç.',
  ),
];

void main() {
  for (final locale in ['en', 'tr']) {
    for (final c in _rules) {
      testWidgets('rule card localizes ${c.$1}/${c.$2} $locale', (
        tester,
      ) async {
        _viewport(tester);
        final suggestion = const RuleBasedRoutineSuggester().suggest(
          name: c.$1,
          moduleType: c.$2,
        )!;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              aiRoutineSuggesterProvider.overrideWithValue(
                _FixedSuggester(suggestion),
              ),
            ],
            child: _app(locale, const SmartRoutineBuilderScreen()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));
        final headline = locale == 'en' ? c.$3 : c.$5;
        final rationale = locale == 'en' ? c.$4 : c.$6;
        // Scroll to the existing card icon: the expected translated text
        // does not exist on RED and must not be the scroll sentinel.
        await _show(tester, find.byIcon(Icons.auto_awesome));
        expect(find.text(headline), findsOneWidget);
        expect(find.text(rationale), findsOneWidget);
        if (locale == 'en') {
          expect(find.text(suggestion.headline), findsNothing);
          expect(find.text(suggestion.rationale!), findsNothing);
        }
        expect(tester.takeException(), isNull);
      });
    }
    testWidgets('unannotated suggestion payload stays untouched $locale', (
      tester,
    ) async {
      _viewport(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            aiRoutineSuggesterProvider.overrideWithValue(
              const _FixedSuggester(
                RoutineSuggestion(
                  headline: 'Original external headline',
                  rationale: 'Original external rationale',
                  suggestedTime: '12:34',
                ),
              ),
            ),
          ],
          child: _app(locale, const SmartRoutineBuilderScreen()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await _show(tester, find.byIcon(Icons.auto_awesome));
      expect(find.text('Original external headline'), findsOneWidget);
      expect(find.text('Original external rationale'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('seven Turkish routine labels use Turkish terminology', () async {
    final tr = await AppLocalizations.delegate.load(const Locale('tr'));
    expect(tr.routinesGentleStreakTooltip, 'Esnek seri: 1 atlama serbest');
    expect(tr.routinesPillGentleStreak, 'Esnek seri');
    expect(tr.routinesPillStrictStreak, 'Kesintisiz seri');
    expect(tr.routinesGentleStreakLabel, 'Esnek seri');
    expect(
      tr.routinesGentleStreakSub,
      'Açık: 1 atlama serbest. Kapalı: bir günü kaçırmak seriyi sıfırlar.',
    );
    expect(
      tr.routinesNotifTrackerComingSoon,
      'Bildirim ve izleyici bağlantısı sonraki güncellemede gelecek.',
    );
    expect(tr.routinesTodayGentleStreakTooltip, 'Esnek seri');
  });

  for (final locale in ['en', 'tr']) {
    testWidgets('detail strength percent uses locale $locale', (tester) async {
      _viewport(tester);
      final now = DateTime.now();
      final routine = Routine(
        id: 'locale-routine',
        moduleType: 'life',
        name: 'Locale fixture',
        frequency: 'daily',
        frequencyType: 'daily',
        specificDays: '[]',
        critical: false,
        streakType: 'flexible',
        createdAt: now,
        updatedAt: now,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            routineRepositoryProvider.overrideWithValue(
              _ReadOnlyRoutineRepository(routine),
            ),
          ],
          child: _app(
            locale,
            const RoutineDetailScreen(routineId: 'locale-routine'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(RoutineDetailScreen)),
      )!;
      await _show(tester, find.text(l10n.routinesStrengthLabel));
      expect(find.text(locale == 'en' ? '0%' : '%0'), findsOneWidget);
      expect(find.text(locale == 'en' ? '%0' : '0%'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('insights consistency percent uses locale $locale', (
      tester,
    ) async {
      _viewport(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            routineAnalyticsProvider.overrideWith(
              (_) async => const RoutineAnalytics(
                activeRoutines: 1,
                totalCompletions: 23,
                last30Completions: 23,
                avgConsistency30d: 0.75,
                topRoutineName: null,
                topRoutineLast30: 0,
                strongestWeekday: null,
                completionsByModule: {},
              ),
            ),
          ],
          child: _app(locale, const RoutineInsightsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(RoutineInsightsScreen)),
      )!;
      await _show(tester, find.text(l10n.routinesStatConsistency));
      expect(find.text(locale == 'en' ? '75%' : '%75'), findsOneWidget);
      expect(find.text(locale == 'en' ? '%75' : '75%'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
