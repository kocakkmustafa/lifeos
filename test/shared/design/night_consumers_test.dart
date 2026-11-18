import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'shared defaults follow $brightness without changing overrides',
      (tester) async {
        final p = brightness == Brightness.dark
            ? LifePalette.dark
            : LifePalette.light;
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(brightness: brightness),
            home: const Scaffold(
              body: Column(
                children: [
                  GlassCard(child: Text('Default card')),
                  GlassCard(
                    baseColor: Colors.orange,
                    child: Text('Custom card'),
                  ),
                  ProgressLine(label: 'Progress', progress: .5),
                  DomainDot(domain: LifeDomain.health),
                ],
              ),
            ),
          ),
        );
        final boxes = tester
            .widgetList<Container>(find.byType(Container))
            .map((w) => w.decoration)
            .whereType<BoxDecoration>()
            .toList();
        expect(boxes.any((d) => d.color == p.bgElevated), isTrue);
        expect(boxes.any((d) => d.color == Colors.orange), isTrue);
        expect(boxes.any((d) => d.color == p.domainHealth), isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
