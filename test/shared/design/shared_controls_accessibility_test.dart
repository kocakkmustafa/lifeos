import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/app_theme.dart';

// testWidgets owns and disposes its explicitly enabled semantics handle.
// A long pill can be wider than the scroll viewport: tap a real, visible part
// of its InkWell instead of the off-screen center of the full text paragraph.
Future<void> _tapVisiblePill(WidgetTester tester, Finder text) async {
  await tester.ensureVisible(text);
  await tester.pump();
  final control = find.ancestor(of: text, matching: find.byType(InkWell)).first;
  final target = tester.getRect(control);
  final viewport = tester.getRect(find.byType(SingleChildScrollView));
  final visible = target.intersect(viewport);
  expect(target.width, greaterThanOrEqualTo(48));
  expect(target.height, greaterThanOrEqualTo(48));
  expect(visible.width, greaterThanOrEqualTo(48));
  expect(visible.height, greaterThanOrEqualTo(48));
  await tester.tapAt(visible.center);
}

void main() {
  for (final direction in TextDirection.values) {
    for (final width in [320.0, 1024.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'PillNav $direction width $width scale $scale has selected labels and full targets',
          (tester) async {
            tester.view.physicalSize = Size(width, 1000);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            var selected = 0;
            final activations = <int>[];
            await tester.pumpWidget(
              MaterialApp(
                theme: buildAppTheme(),
                home: StatefulBuilder(
                  builder: (context, setState) => Directionality(
                    textDirection: direction,
                    child: MediaQuery(
                      data: MediaQuery.of(
                        context,
                      ).copyWith(textScaler: TextScaler.linear(scale)),
                      child: Scaffold(
                        body: Align(
                          alignment: AlignmentDirectional.topStart,
                          child: PillNav(
                            items: const [
                              'First',
                              'Longer second choice / الخيار الثاني الطويل',
                            ],
                            selectedIndex: selected,
                            onChanged: (value) => setState(() {
                              selected = value;
                              activations.add(value);
                            }),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            final first = find.bySemanticsLabel('First');
            expect(first, findsOneWidget);
            final data = tester.getSemantics(first).getSemanticsData();
            expect(data.flagsCollection.isButton, isTrue);
            expect(data.flagsCollection.isSelected.toBoolOrNull(), isTrue);
            expect(data.hasAction(SemanticsAction.tap), isTrue);
            final target = tester.getSize(
              find
                  .ancestor(
                    of: find.text('First'),
                    matching: find.byType(InkWell),
                  )
                  .first,
            );
            expect(target.width, greaterThanOrEqualTo(48));
            expect(target.height, greaterThanOrEqualTo(48));
            // The only focusable controls are these two InkWells. Keyboard
            // traversal must reach and activate the second choice without a tap.
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump();
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump();
            await tester.sendKeyEvent(LogicalKeyboardKey.enter);
            await tester.pump();
            expect(selected, 1);
            expect(activations, [1]);
            await _tapVisiblePill(tester, find.text('First'));
            await tester.pump();
            expect(selected, 0);
            final secondText = find.text(
              'Longer second choice / الخيار الثاني الطويل',
            );
            await _tapVisiblePill(tester, secondText);
            await tester.pump();
            expect(selected, 1);
            expect(
              tester
                  .getSemantics(
                    find.bySemanticsLabel(
                      'Longer second choice / الخيار الثاني الطويل',
                    ),
                  )
                  .getSemanticsData()
                  .flagsCollection
                  .isSelected
                  .toBoolOrNull(),
              isTrue,
            );
            expect(tester.takeException(), isNull);
          },
          semanticsEnabled: true,
        );
      }
    }

    testWidgets(
      'LifeTopBar $direction exposes localized48dp back and returns to source route',
      (tester) async {
        final navigator = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: navigator,
            theme: buildAppTheme(),
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const Scaffold(body: Text('Source route')),
          ),
        );
        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => Directionality(
              textDirection: direction,
              child: const Scaffold(
                appBar: LifeTopBar(leftLabel: 'Detail route'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final back = find.byTooltip('Back');
        expect(back, findsOneWidget);
        final size = tester.getSize(back);
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
        expect(
          tester.getSemantics(back).getSemanticsData().flagsCollection.isButton,
          isTrue,
        );
        await tester.tap(back);
        await tester.pumpAndSettle();
        expect(find.text('Source route'), findsOneWidget);
        expect(find.text('Detail route'), findsNothing);
        expect(tester.takeException(), isNull);
      },
      semanticsEnabled: true,
    );
  }
}
