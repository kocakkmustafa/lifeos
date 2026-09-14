import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';
import 'package:lifeos/features/routines/routine_detail_screen.dart';
import 'package:lifeos/features/routines/widgets/routine_heatmap.dart';
import 'package:lifeos/l10n/app_localizations.dart';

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

Future<AppLocalizations> _pumpDetail(
  WidgetTester tester, {
  required String locale,
  required double width,
  required double scale,
  required bool completed,
  ValueNotifier<double>? scaleChanges,
}) async {
  // Resolve the real private chart through the public route at a normal size.
  // The scale/width matrix below isolates this chart from unrelated detail pills.
  tester.view.physicalSize = const Size(402, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final now = DateTime.now();
  final date =
      '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  final routine = Routine(
    id: 'consistency-layout',
    moduleType: 'life',
    name: 'Morning',
    frequency: 'daily',
    frequencyType: 'daily',
    specificDays: '[]',
    critical: false,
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
          ).copyWith(textScaler: TextScaler.noScaling),
          child: child!,
        ),
        home: RoutineDetailScreen(routineId: routine.id),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final l10n = AppLocalizations.of(
    tester.element(find.byType(RoutineDetailScreen)),
  )!;
  final target = completed
      ? find.byType(LineChart)
      : find.text(l10n.routinesConsistencyChartEmpty);
  await tester.scrollUntilVisible(
    target,
    120,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
    maxScrolls: 40,
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  final chart = tester.widget(
    find.byWidgetPredicate(
      (widget) => widget.runtimeType.toString() == '_ConsistencyChart',
    ),
  );
  final heading = tester.widget<Text>(
    find.text(l10n.routinesConsistencySectionLabel),
  );
  final heatmap = tester.widget<RoutineHeatmap>(find.byType(RoutineHeatmap));
  tester.view.physicalSize = Size(width, 900);
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        if (scaleChanges == null) {
          return MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          );
        }
        return ValueListenableBuilder<double>(
          valueListenable: scaleChanges,
          child: child,
          builder: (context, value, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(value)),
            child: child!,
          ),
        );
      },
      home: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            heatmap,
            const SizedBox(height: 24),
            heading,
            const SizedBox(height: 8),
            chart,
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return l10n;
}

void _expectSingleLineInside(
  WidgetTester tester,
  Finder label,
  Rect chartRect,
  Rect headingRect,
  double reservedSize,
) {
  final paragraph = tester.renderObject<RenderParagraph>(label);
  final painter = TextPainter(
    text: paragraph.text,
    textAlign: paragraph.textAlign,
    textDirection: paragraph.textDirection,
    textScaler: paragraph.textScaler,
    locale: paragraph.locale,
    textHeightBehavior: paragraph.textHeightBehavior,
  );
  try {
    painter.layout(maxWidth: paragraph.size.width);
    expect(painter.computeLineMetrics(), hasLength(1));
    expect(paragraph.didExceedMaxLines, isFalse);
    painter.layout();
    expect(painter.width, lessThanOrEqualTo(paragraph.size.width + 0.1));
    expect(painter.height, lessThanOrEqualTo(paragraph.size.height + 0.1));
    final rect = tester.getRect(label);
    expect(rect.left, greaterThanOrEqualTo(chartRect.left - 0.1));
    expect(
      rect.right,
      lessThanOrEqualTo(chartRect.left + reservedSize - 8 + 0.1),
    );
    expect(rect.top, greaterThanOrEqualTo(chartRect.top - 0.1));
    expect(rect.bottom, lessThanOrEqualTo(chartRect.bottom + 0.1));
    expect(rect.top, greaterThanOrEqualTo(headingRect.bottom + 8 - 0.1));
  } finally {
    painter.dispose();
  }
}

void main() {
  for (final locale in ['en', 'tr']) {
    for (final width in [320.0, 402.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets(
          'consistency labels fit $locale width=$width scale=$scale',
          (tester) async {
            final l10n = await _pumpDetail(
              tester,
              locale: locale,
              width: width,
              scale: scale,
              completed: true,
            );
            expect(tester.takeException(), isNull);
            final chartFinder = find.byType(LineChart);
            expect(chartFinder, findsOneWidget);
            final data = tester.widget<LineChart>(chartFinder).data;
            expect(data.minX, 0);
            expect(data.maxX, 83);
            expect(data.minY, 0);
            expect(data.maxY, 100);
            expect(data.titlesData.leftTitles.sideTitles.interval, 50);
            expect(data.gridData.horizontalInterval, 25);
            expect(data.lineBarsData, hasLength(1));
            final spots = data.lineBarsData.single.spots;
            expect(spots, hasLength(84));
            for (var i = 0; i < 84; i++) {
              expect(spots[i].x, i.toDouble());
              expect(spots[i].y, closeTo(i == 83 ? 100 / 7 : 0, 0.000001));
            }
            expect(
              find.descendant(
                of: find.byType(RoutineHeatmap),
                matching: find.byType(Tooltip),
              ),
              findsNWidgets(84),
            );
            final chartRect = tester.getRect(chartFinder);
            expect(chartRect.height, closeTo(140, 0.000001));
            final headingRect = tester.getRect(
              find.text(l10n.routinesConsistencySectionLabel),
            );
            for (final value in ['100', '50', '0']) {
              final label = find.descendant(
                of: chartFinder,
                matching: find.text(value),
              );
              expect(label, findsOneWidget);
              _expectSingleLineInside(
                tester,
                label,
                chartRect,
                headingRect,
                data.titlesData.leftTitles.sideTitles.reservedSize,
              );
            }
          },
        );
      }
      testWidgets(
        'consistency labels fit live scale changes $locale width=$width',
        (tester) async {
          final scaleChanges = ValueNotifier<double>(1);
          addTearDown(scaleChanges.dispose);
          final l10n = await _pumpDetail(
            tester,
            locale: locale,
            width: width,
            scale: 1,
            completed: true,
            scaleChanges: scaleChanges,
          );
          final chartFinder = find.byType(LineChart);
          final chartState = tester.state(chartFinder);
          for (final scale in [1.0, 1.3, 2.0, 1.0]) {
            scaleChanges.value = scale;
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(
              identical(tester.state(chartFinder), chartState),
              isTrue,
              reason: 'The same LineChart must remain mounted at scale=$scale',
            );
            final data = tester.widget<LineChart>(chartFinder).data;
            final chartRect = tester.getRect(chartFinder);
            final headingRect = tester.getRect(
              find.text(l10n.routinesConsistencySectionLabel),
            );
            for (final value in ['100', '50', '0']) {
              final label = find.descendant(
                of: chartFinder,
                matching: find.text(value),
              );
              expect(label, findsOneWidget);
              _expectSingleLineInside(
                tester,
                label,
                chartRect,
                headingRect,
                data.titlesData.leftTitles.sideTitles.reservedSize,
              );
            }
          }
        },
      );
    }
    testWidgets('empty consistency branch stays local $locale', (tester) async {
      final l10n = await _pumpDetail(
        tester,
        locale: locale,
        width: 320,
        scale: 2,
        completed: false,
      );
      expect(find.byType(LineChart), findsNothing);
      expect(find.text(l10n.routinesConsistencyChartEmpty), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(RoutineHeatmap),
          matching: find.byType(Tooltip),
        ),
        findsNWidgets(84),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
