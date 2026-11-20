import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';
import 'package:lifeos/features/routines/routine_analytics.dart';
import 'package:lifeos/features/routines/routine_detail_screen.dart';
import 'package:lifeos/features/routines/routine_insights_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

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

void main() {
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
      expect(find.text(locale == 'en' ? '75%' : '%75'), findsOneWidget);
      expect(find.text(locale == 'en' ? '%75' : '75%'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
