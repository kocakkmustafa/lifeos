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
}) async {
  tester.view.physicalSize = Size(width, 900);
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
          ).copyWith(textScaler: TextScaler.linear(scale)),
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
  return l10n;
}

Future<void> _show(WidgetTester tester, Finder target) async {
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
}

void _textFits(
  WidgetTester tester,
  Finder label,
  Rect frame, {
  bool singleLine = false,
}) {
  final text = tester.widget<Text>(label).data!;
  final paragraph = tester.renderObject<RenderParagraph>(label);
  final painter = TextPainter(
    text: paragraph.text,
    textAlign: paragraph.textAlign,
    textDirection: paragraph.textDirection,
    textScaler: paragraph.textScaler,
    locale: paragraph.locale,
    textHeightBehavior: paragraph.textHeightBehavior,
  )..layout(maxWidth: paragraph.size.width);
  try {
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(painter.height, lessThanOrEqualTo(paragraph.size.height + 0.1));
    final lines = painter.computeLineMetrics();
    if (singleLine) expect(lines, hasLength(1));
    for (final line in lines) {
      expect(line.width, lessThanOrEqualTo(paragraph.size.width + 0.1));
    }
    final rect = tester.getRect(label);
    expect(rect.left, greaterThanOrEqualTo(frame.left - 0.1));
    expect(rect.right, lessThanOrEqualTo(frame.right + 0.1));
    expect(rect.top, greaterThanOrEqualTo(frame.top - 0.1));
    expect(rect.bottom, lessThanOrEqualTo(frame.bottom + 0.1));
    expect(tester.getSemantics(label).label, contains(text));
  } finally {
    painter.dispose();
  }
}

Future<void> _expectFullDetail(
  WidgetTester tester,
  AppLocalizations l10n, {
  required String locale,
  required bool completed,
}) async {
  expect(tester.takeException(), isNull);
  final pills = find.byWidgetPredicate(
    (widget) => widget.runtimeType.toString() == '_Pill',
  );
  expect(pills, findsNWidgets(3));
  for (final element in pills.evaluate().toList()) {
    final pill = find.byWidget(element.widget);
    final label = find.descendant(of: pill, matching: find.byType(Text));
    expect(label, findsOneWidget);
    _textFits(tester, label, tester.getRect(pill));
  }
  final strength = find.byWidgetPredicate(
    (widget) => widget.runtimeType.toString() == '_StrengthBar',
  );
  await _show(tester, strength);
  final row = find.descendant(of: strength, matching: find.byType(Row)).first;
  final labels = find.descendant(of: row, matching: find.byType(Text));
  expect(labels, findsNWidgets(2));
  final title = labels.at(0);
  final percentage = labels.at(1);
  expect(tester.widget<Text>(title).data, l10n.routinesStrengthLabel);
  expect(
    tester.widget<Text>(percentage).data,
    matches(locale == 'en' ? r'^\d+%$' : r'^%\d+$'),
  );
  _textFits(tester, title, tester.getRect(row));
  _textFits(tester, percentage, tester.getRect(row), singleLine: true);
  expect(
    tester.getRect(percentage).left - tester.getRect(title).right,
    greaterThanOrEqualTo(8 - 0.1),
  );

  await _show(tester, find.byType(RoutineHeatmap));
  expect(
    find.descendant(
      of: find.byType(RoutineHeatmap),
      matching: find.byType(Tooltip),
    ),
    findsNWidgets(84),
  );
  if (completed) {
    await _show(tester, find.byType(LineChart));
    final chart = tester.widget<LineChart>(find.byType(LineChart)).data;
    expect(chart.minX, 0);
    expect(chart.maxX, 83);
    expect(chart.minY, 0);
    expect(chart.maxY, 100);
    expect(chart.lineBarsData, hasLength(1));
    final spots = chart.lineBarsData.single.spots;
    expect(spots, hasLength(84));
    for (var i = 0; i < 84; i++) {
      expect(spots[i].x, i.toDouble());
      expect(spots[i].y, closeTo(i == 83 ? 100 / 7 : 0, 0.000001));
    }
  } else {
    await _show(tester, find.text(l10n.routinesConsistencyChartEmpty));
    expect(find.byType(LineChart), findsNothing);
    expect(find.text(l10n.routinesConsistencyChartEmpty), findsOneWidget);
  }
  expect(tester.takeException(), isNull);
}

void main() {
  for (final locale in ['en', 'tr']) {
    for (final width in [320.0, 402.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets('public detail fits $locale width=$width scale=$scale', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          try {
            final l10n = await _pumpDetail(
              tester,
              locale: locale,
              width: width,
              scale: scale,
              completed: true,
            );
            await _expectFullDetail(
              tester,
              l10n,
              locale: locale,
              completed: true,
            );
          } finally {
            semantics.dispose();
          }
        });
      }
    }
    testWidgets('public detail empty fits $locale at 320px 2x', (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final l10n = await _pumpDetail(
          tester,
          locale: locale,
          width: 320,
          scale: 2,
          completed: false,
        );
        await _expectFullDetail(tester, l10n, locale: locale, completed: false);
      } finally {
        semantics.dispose();
      }
    });
  }
}
