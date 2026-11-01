import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/life/life_dashboard_screen.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/lifecenter/data/models/lifecenter_models.dart';
import 'package:lifeos/features/lifecenter/data/repositories/lifecenter_repository.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/lifecenter/domain/services/alignment_compute_service.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

class _EmptyHabits extends HabitNotifier {
  @override
  HabitState build() => const HabitState(isLoading: false);
}

class _Snapshots implements LifeCenterRepository {
  _Snapshots(this.snapshots);
  final Map<DateTime, DailyAlignmentSnapshot> snapshots;

  @override
  DailyAlignmentSnapshot? getSnapshot(DateTime date) =>
      snapshots[DateTime(date.year, date.month, date.day)];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected repository call: ${invocation.memberName}');
}

// name, days-ago scores, weekly display, EN monthly title, TR title, arrow.
const _cases = <(String, Map<int, int>, List<String>, String, String, String)>[
  (
    'no history',
    {},
    ['—', '—', '—', '—'],
    'Not enough data yet',
    'Henüz yeterli veri yok',
    '—',
  ),
  (
    'only this week retains measured average',
    {0: 20, 6: 34, 28: 99},
    ['2.7', '—', '—', '—'],
    'Average 2.7 · Not enough data yet',
    'Ortalama 2.7 · Henüz yeterli veri yok',
    '—',
  ),
  (
    'only last week',
    {7: 40, 13: 50},
    ['—', '4.5', '—', '—'],
    'Average 4.5 · Not enough data yet',
    'Ortalama 4.5 · Henüz yeterli veri yok',
    '—',
  ),
  (
    'only older monthly history',
    {21: 36},
    ['—', '—', '—', '3.6'],
    'Average 3.6 · Not enough data yet',
    'Ortalama 3.6 · Henüz yeterli veri yok',
    '—',
  ),
  (
    'real zero without comparison remains measured',
    {0: 0},
    ['0.0', '—', '—', '—'],
    'Average 0.0 · Not enough data yet',
    'Ortalama 0.0 · Henüz yeterli veri yok',
    '—',
  ),
  (
    'rising retains existing comparison',
    {0: 70, 6: 90, 7: 40, 13: 40},
    ['8.0', '4.0', '—', '—'],
    'Average 6.0 · trend rising',
    'Ortalama 6.0 · trend yükseliş',
    '↗',
  ),
  (
    'falling retains existing comparison',
    {0: 20, 7: 60},
    ['2.0', '6.0', '—', '—'],
    'Average 4.0 · trend falling',
    'Ortalama 4.0 · trend düşüş',
    '↘',
  ),
  (
    'equal real zeros retain existing greater-or-equal direction',
    {0: 0, 7: 0},
    ['0.0', '0.0', '—', '—'],
    'Average 0.0 · trend rising',
    'Ortalama 0.0 · trend yükseliş',
    '↗',
  ),
];

Future<void> _pumpAlignment(
  WidgetTester tester,
  String locale,
  Map<int, int> scores,
) async {
  tester.view.physicalSize = const Size(390, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final today = DateTime(2026, 9, 8);
  final snapshots = <DateTime, DailyAlignmentSnapshot>{};
  for (final entry in scores.entries) {
    final date = today.subtract(Duration(days: entry.key));
    snapshots[date] = DailyAlignmentSnapshot(date: date, score: entry.value);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        todayDateProvider.overrideWith((ref) => today),
        habitProvider.overrideWith(_EmptyHabits.new),
        lifeCenterRepoProvider.overrideWithValue(_Snapshots(snapshots)),
        alignmentScoreProvider(today).overrideWithValue(
          const AlignmentResult(
            score: null,
            educationScore: 0,
            healthScore: 0,
            financeScore: 0,
            lifeCenterScore: 0,
            sleepScore: 0,
            suggestion: '',
            countedDomains: 0,
          ),
        ),
      ],
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const LifeDashboardScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(PillNav),
      matching: find.text(locale == 'en' ? 'Alignment' : 'Hizalama'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final locale in ['en', 'tr']) {
    for (final scenario in _cases) {
      testWidgets('alignment ${scenario.$1} $locale', (tester) async {
        await _pumpAlignment(tester, locale, scenario.$2);
        final rows = tester
            .widgetList<TimelineRow>(find.byType(TimelineRow))
            .toList();
        expect(rows, hasLength(5));
        expect(rows.take(4).map((row) => row.trailing).toList(), scenario.$3);
        expect(rows.last.time, locale == 'en' ? 'Monthly' : 'Aylık');
        final title = locale == 'en' ? scenario.$4 : scenario.$5;
        expect(rows.last.title, title);
        expect(rows.last.trailing, scenario.$6);
        expect(rows.last.showBottomBorder, isTrue);
        final monthlyRow = find.byWidget(rows.last);
        expect(
          find.descendant(of: monthlyRow, matching: find.text(title)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: monthlyRow, matching: find.text(scenario.$6)),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
