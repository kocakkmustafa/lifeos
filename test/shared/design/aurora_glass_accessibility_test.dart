import 'dart:ui' show SemanticsAction, SemanticsActionEvent;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/tokens.dart';

void main() {
  testWidgets(
    'glass levels with blur become opaque together (card has no blur)',
    (tester) async {
      Future<void> render({bool reduced = false, bool contrast = false}) =>
          tester.pumpWidget(
            MaterialApp(
              theme: buildAppTheme(),
              home: MediaQuery(
                data: MediaQueryData(highContrast: contrast),
                child: AuroraSettings(
                  reduceGlass: reduced,
                  child: Scaffold(
                    body: Column(
                      children: [
                        for (final level in GlassLevel.values)
                          LifeGlass(level: level, child: Text(level.name)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
      await render();
      expect(
        find.byWidgetPredicate(
          (widget) => widget is BackdropFilter && widget.enabled,
        ),
        findsNWidgets(GlassLevel.values.where((l) => l.blur > 0).length),
      );
      await render(reduced: true);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is BackdropFilter && widget.enabled,
        ),
        findsNothing,
      );
      expect(find.text('card'), findsOneWidget);
      await render(contrast: true);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is BackdropFilter && widget.enabled,
        ),
        findsNothing,
      );
    },
  );

  testWidgets('four full tabs remain usable at 320px and 2x text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      String selected = 'today';
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: MediaQuery(
            data: const MediaQueryData(
              textScaler: TextScaler.linear(2),
              disableAnimations: true,
            ),
            child: AuroraSettings(
              reduceGlass: true,
              child: Scaffold(
                body: StatefulBuilder(
                  builder: (context, setState) => Align(
                    alignment: Alignment.bottomCenter,
                    child: LifeBottomTabBar(
                      selectedId: selected,
                      onChanged: (id) => setState(() => selected = id),
                      items: const [
                        BottomTabItem('today', 'Bugün'),
                        BottomTabItem('home', 'Alanlar'),
                        BottomTabItem('insights', 'İçgörü'),
                        BottomTabItem('me', 'Ben'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      for (final label in ['Bugün', 'Alanlar', 'İçgörü', 'Ben']) {
        expect(find.text(label), findsOneWidget);
        await tester.tap(find.text(label));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
      expect(selected, 'me');
      final todayNode = tester.getSemantics(find.bySemanticsLabel('Bugün'));
      expect(
        todayNode.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
      );
      tester.binding.performSemanticsAction(
        SemanticsActionEvent(
          viewId: tester.view.viewId,
          nodeId: todayNode.id,
          type: SemanticsAction.tap,
        ),
      );
      await tester.pump();
      expect(selected, 'today');
      expect(
        tester.widget<AnimatedAlign>(find.byType(AnimatedAlign)).duration,
        Duration.zero,
      );
    } finally {
      semantics.dispose();
    }
  });

  test('Aurora foregrounds are readable on opaque fallback', () {
    double ratio(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return (x > y ? x + .05 : y + .05) / (x > y ? y + .05 : x + .05);
    }

    for (final ink in [
      LifeTokens.inkPrimary,
      LifeTokens.inkSecondary,
      LifeTokens.inkTertiary,
    ]) {
      expect(ratio(ink, LifeTokens.bgElevated), greaterThanOrEqualTo(4.5));
    }
    expect(
      ratio(LifeTokens.onAccent, LifeTokens.accent),
      greaterThanOrEqualTo(4.5),
    );
  });
}
