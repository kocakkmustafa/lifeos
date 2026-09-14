import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/tokens.dart';

double ratio(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + .05 : y + .05) / (x > y ? y + .05 : x + .05);
}

void main() {
  test('light palette preserves accepted V6 constants', () {
    const p = LifePalette.light;
    expect(p.bgPrimary, LifeTokens.bgPrimary);
    expect(p.bgElevated, LifeTokens.bgElevated);
    expect(p.accent, LifeTokens.accent);
    expect(p.onAccent, LifeTokens.onAccent);
  });
  test('dark text, status and control roles have opaque contrast', () {
    const p = LifePalette.dark;
    for (final fill in [p.bgPrimary, p.bgElevated, p.glassHighlight]) {
      for (final ink in [p.inkPrimary, p.inkSecondary, p.inkTertiary]) {
        expect(ratio(ink, fill), greaterThanOrEqualTo(4.5));
      }
      for (final ink in p.chartSeries.followedBy([p.danger])) {
        expect(ratio(ink, fill), greaterThanOrEqualTo(3));
      }
      expect(ratio(p.outline, fill), greaterThanOrEqualTo(3));
    }
    expect(ratio(p.onAccent, p.accent), greaterThanOrEqualTo(4.5));
    for (final stop in p.primaryGradient) {
      expect(ratio(p.onAccent, stop), greaterThanOrEqualTo(4.5));
    }
    expect(p.bgElevated, const Color(0xFF202433));
  });
  test('palette interpolates without mutable global state', () {
    const light = LifePalette.light, dark = LifePalette.dark;
    expect(
      light.lerp(dark, .5).bgPrimary,
      Color.lerp(light.bgPrimary, dark.bgPrimary, .5),
    );
    expect(light.darkProgress, 0);
    expect(dark.darkProgress, 1);
  });
  testWidgets(
    'nested themes resolve independent colors and system typography',
    (tester) async {
      late Color outer, inner;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(brightness: Brightness.dark),
          home: Builder(
            builder: (context) {
              outer = LifePalette.of(context).bgPrimary;
              expect(LifeType.body(context).color, LifePalette.dark.inkPrimary);
              expect(
                LifeType.numLarge(context).fontFeatures,
                contains(const FontFeature.tabularFigures()),
              );
              return Theme(
                data: buildAppTheme(),
                child: Builder(
                  builder: (context) {
                    inner = LifePalette.of(context).bgPrimary;
                    return const Text('Nested theme');
                  },
                ),
              );
            },
          ),
        ),
      );
      expect(outer, LifePalette.dark.bgPrimary);
      expect(inner, LifePalette.light.bgPrimary);
      expect(tester.takeException(), isNull);
    },
  );
}
