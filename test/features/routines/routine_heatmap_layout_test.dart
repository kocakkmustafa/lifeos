import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/routines/widgets/routine_heatmap.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_rutin.dart';

void _monthTextFits(
  WidgetTester tester,
  Finder text,
  Rect frame,
  double gridTop,
) {
  final paragraph = tester.renderObject<RenderParagraph>(text);
  final painter = TextPainter(
    text: paragraph.text,
    textDirection: paragraph.textDirection,
    textAlign: paragraph.textAlign,
    textScaler: paragraph.textScaler,
    locale: paragraph.locale,
    textHeightBehavior: paragraph.textHeightBehavior,
  )..layout(maxWidth: paragraph.size.width);
  expect(paragraph.didExceedMaxLines, isFalse);
  expect(paragraph.size.height + 0.1, greaterThanOrEqualTo(painter.height));
  final rect = tester.getRect(text);
  expect(rect.left, greaterThanOrEqualTo(frame.left));
  expect(rect.right, lessThanOrEqualTo(frame.right));
  expect(rect.top, greaterThanOrEqualTo(frame.top));
  expect(rect.bottom, lessThanOrEqualTo(gridTop - 4 + 0.1));
  painter.dispose();
}

void main() {
  for (final locale in ['en', 'tr']) {
    for (final width in [320.0, 390.0, 402.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final populated in [false, true]) {
          testWidgets(
            '12-week heatmap fits $locale width=$width scale=$scale populated=$populated',
            (tester) async {
              tester.view.physicalSize = Size(width, 800);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.resetPhysicalSize);
              addTearDown(tester.view.resetDevicePixelRatio);
              await tester.pumpWidget(
                MaterialApp(
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(scale)),
                    child: child!,
                  ),
                  locale: Locale(locale),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: Scaffold(
                    body: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        RoutineHeatmap(
                          now: DateTime(2026, 9, 8),
                          completedDates: populated ? {'2026-09-07'} : {},
                          skippedDates: populated ? {'2026-09-06'} : {},
                        ),
                      ],
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();

              expect(tester.takeException(), isNull);
              final cells = find.byWidgetPredicate(
                (w) =>
                    w.key is ValueKey<String> &&
                    (w.key! as ValueKey<String>).value.startsWith(
                      'routine-heatmap-cell-',
                    ),
              );
              expect(cells, findsNWidgets(84));
              final frame = tester.getRect(find.byType(RoutineHeatmap));
              for (final cell in cells.evaluate()) {
                final rect = tester.getRect(find.byWidget(cell.widget));
                expect(rect.left, greaterThanOrEqualTo(frame.left));
                expect(rect.right, lessThanOrEqualTo(frame.right + 0.01));
                expect(rect.top, greaterThanOrEqualTo(frame.top));
                expect(rect.bottom, lessThanOrEqualTo(frame.bottom + 0.01));
              }
              final gridTop = tester.getRect(cells.first).top;
              final texts = find.descendant(
                of: find.byType(RoutineHeatmap),
                matching: find.byType(Text),
              );
              // Izgaranın üstündeki yazılar ay adlarıdır; altındakiler
              // gösterge ve özet cümlesi (taşmamalı).
              var months = 0;
              for (final label in texts.evaluate()) {
                final f = find.byWidget(label.widget);
                if (tester.getRect(f).top < gridTop) {
                  months++;
                  _monthTextFits(tester, f, frame, gridTop);
                } else {
                  final r = tester.getRect(f);
                  expect(r.left, greaterThanOrEqualTo(frame.left));
                  expect(r.right, lessThanOrEqualTo(frame.right + 0.01));
                }
              }
              expect(months, greaterThan(0));
              // Metin göstergesi ve özet: renk tek başına anlam taşımaz.
              final st = LifeStrings(locale == 'tr');
              expect(find.text(st.heatmapLegendDone), findsOneWidget);
              expect(find.text(st.heatmapLegendSkipped), findsOneWidget);
              expect(find.text(st.heatmapLegendNone), findsOneWidget);
              expect(
                find.text(
                  st.heatmapSummary(populated ? 1 : 0, populated ? 1 : 0),
                ),
                findsOneWidget,
              );
            },
          );
        }
      }
    }
  }
}
