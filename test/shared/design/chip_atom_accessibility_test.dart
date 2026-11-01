import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';

void main() {
  const label = 'Add task / template for a longer study session';
  for (final layout in ['bounded', 'wrap', 'horizontal-row']) {
    for (final leading in <IconData?>[null, Icons.add]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'ChipAtom $layout leading $leading scale $scale preserves text and tap',
          (tester) async {
            final semantics = tester.ensureSemantics();
            try {
              tester.view.physicalSize = const Size(320, 1000);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.reset);
              var taps = 0;
              final chip = ChipAtom(
                key: const ValueKey('subject-chip'),
                label: label,
                accent: true,
                leading: leading,
                onTap: () => taps++,
              );
              final Widget content = switch (layout) {
                'bounded' => SizedBox(
                  width: 280,
                  child: Align(alignment: Alignment.centerLeft, child: chip),
                ),
                'wrap' => SizedBox(
                  width: 280,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      chip,
                      const ChipAtom(label: 'Short'),
                    ],
                  ),
                ),
                _ => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      chip,
                      const ChipAtom(label: 'Short'),
                    ],
                  ),
                ),
              };
              await tester.pumpWidget(
                MaterialApp(
                  theme: buildAppTheme(),
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(scale)),
                    child: child!,
                  ),
                  home: Scaffold(
                    body: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: content,
                      ),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              final text = find.text(label);
              final subject = find.byKey(const ValueKey('subject-chip'));
              expect(text, findsOneWidget);
              expect(tester.widget<Text>(text).style!.fontSize, 13);
              expect(tester.widget<Text>(text).maxLines, isNull);
              final paragraph = tester.renderObject<RenderParagraph>(text);
              final painter = TextPainter(
                text: paragraph.text,
                textDirection: paragraph.textDirection,
                textScaler: paragraph.textScaler,
                textHeightBehavior: paragraph.textHeightBehavior,
              )..layout(maxWidth: paragraph.size.width);
              expect(paragraph.didExceedMaxLines, isFalse);
              expect(
                paragraph.size.height + .1,
                greaterThanOrEqualTo(painter.height),
              );
              for (final line in painter.computeLineMetrics()) {
                expect(
                  line.width,
                  lessThanOrEqualTo(paragraph.size.width + .1),
                );
              }
              painter.dispose();
              final chipRect = tester.getRect(subject);
              final textRect = tester.getRect(text);
              expect(textRect.left, greaterThanOrEqualTo(chipRect.left + 14));
              expect(
                textRect.right,
                lessThanOrEqualTo(chipRect.right - 14 + .1),
              );
              if (layout != 'horizontal-row') {
                expect(chipRect.width, lessThanOrEqualTo(280));
              }
              if (leading != null) {
                expect(
                  find.descendant(of: subject, matching: find.byIcon(leading)),
                  findsOneWidget,
                );
              }
              final node = tester.getSemantics(find.bySemanticsLabel(label));
              expect(node.label, label);
              expect(
                node.getSemanticsData().hasAction(SemanticsAction.tap),
                isTrue,
              );
              await tester.tapAt(
                layout == 'horizontal-row'
                    ? Offset(chipRect.left + 24, chipRect.center.dy)
                    : chipRect.center,
              );
              await tester.pump();
              expect(taps, 1);
              tester.binding.performSemanticsAction(
                SemanticsActionEvent(
                  viewId: tester.view.viewId,
                  nodeId: node.id,
                  type: SemanticsAction.tap,
                ),
              );
              await tester.pump();
              expect(taps, 2);
              expect(tester.takeException(), isNull);
            } finally {
              semantics.dispose();
            }
          },
        );
      }
    }
  }

  testWidgets(
    'noninteractive ChipAtom keeps its full label without a tap action',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: const Scaffold(
              body: Wrap(children: [ChipAtom(label: 'Capability')]),
            ),
          ),
        );
        final node = tester.getSemantics(find.bySemanticsLabel('Capability'));
        expect(node.label, 'Capability');
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    },
  );
}
