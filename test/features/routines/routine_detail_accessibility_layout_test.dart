import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';
import 'package:lifeos/features/routines/routine_detail_screen.dart';
import 'package:lifeos/features/routines/widgets/routine_heatmap.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_rutin.dart';

class _ReadOnlyRepository implements RoutineRepository {
  const _ReadOnlyRepository(this.routine, this.logs);

  final Routine routine;
  final List<RoutineLog> logs;

  @override
  Future<Routine?> byId(String id) async => routine;

  @override
  Future<List<RoutineLog>> logsForRoutine(
    String routineId, {
    int days = 365,
  }) async => logs;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected repository write: ${invocation.memberName}');
}

Future<LifeStrings> _pumpDetail(
  WidgetTester tester, {
  required String locale,
  required double width,
  required double scale,
  required bool completed,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final now = DateTime.now();
  final date =
      '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  final routine = Routine(
    id: 'detail-layout',
    moduleType: 'life',
    name: 'Morning routine with a rather long name for wrapping checks',
    frequency: 'daily',
    frequencyType: 'daily',
    specificDays: '[]',
    critical: true,
    streakType: 'flexible',
    createdAt: now,
    updatedAt: now,
  );
  final logs = completed
      ? [
          RoutineLog(
            id: 'today',
            routineId: routine.id,
            date: date,
            completed: true,
            note: 'Yoğun gün',
            createdAt: now,
            updatedAt: now,
          ),
        ]
      : <RoutineLog>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        routineRepositoryProvider.overrideWithValue(
          _ReadOnlyRepository(routine, logs),
        ),
      ],
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: RoutineDetailScreen(routineId: routine.id),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return LifeStrings(locale == 'tr');
}

Future<void> _show(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    160,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
    maxScrolls: 60,
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  for (final locale in ['en', 'tr']) {
    for (final width in [320.0, 402.0]) {
      for (final scale in [1.0, 2.0]) {
        for (final completed in [true, false]) {
          testWidgets(
            'detail fits $locale width=$width scale=$scale completed=$completed',
            (tester) async {
              final s = await _pumpDetail(
                tester,
                locale: locale,
                width: width,
                scale: scale,
                completed: completed,
              );
              expect(tester.takeException(), isNull);
              // Form kalktı: düzenle / sil yok; sohbette yalnız "sor".
              expect(find.byType(TextField), findsNothing);
              expect(find.byType(OutlinedButton), findsNothing);
              expect(find.byIcon(Icons.delete_outline), findsNothing);
              expect(find.byIcon(Icons.edit_outlined), findsNothing);
              expect(find.text(s.chatAdd), findsNothing);
              expect(find.text(s.chatFix), findsNothing);
              expect(find.text(s.chatReply), findsNothing);

              // Bugün durumu metinle yazılır; düğme 48 dp.
              await _show(
                tester,
                find.text(
                  completed ? s.routineDoneToday : s.routineWaitingToday,
                ),
              );
              final button = find.byType(FilledButton);
              expect(button, findsOneWidget);
              expect(
                tester.getSize(button).height,
                greaterThanOrEqualTo(kLifeTouchTarget - 0.1),
              );
              expect(
                tester.widget<FilledButton>(button).onPressed,
                completed ? isNull : isNotNull,
              );

              await _show(tester, find.byType(RoutineHeatmap));
              await _show(
                tester,
                completed
                    ? find.text(s.weeklySummary(1, 1))
                    : find.text(s.weeklyEmpty),
              );
              await _show(tester, find.text(s.chatAsk));
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
  }

  test('weeklyCompletionCounts counts Mon-Sun weeks ending this week', () {
    final now = DateTime(2026, 9, 9); // Çarşamba
    final counts = weeklyCompletionCounts({
      '2026-09-07', // bu hafta Pzt
      '2026-09-09', // bu hafta Çar
      '2026-09-10', // gelecek: sayılmaz
      '2026-09-06', // geçen hafta Paz
    }, now: now);
    expect(counts, hasLength(12));
    expect(counts.last, 2);
    expect(counts[10], 1);
    expect(counts.take(10).every((c) => c == 0), isTrue);
    expect(weeklyCompletionCounts(const {}, now: now, weeks: 0), isEmpty);
  });
}
