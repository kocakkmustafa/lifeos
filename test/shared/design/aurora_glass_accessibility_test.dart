import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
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
