import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/life_kit.dart';

void main() {
  const label = 'Save the weekly study plan and course allocations';
  const subjectKey = ValueKey('subject-button');

  for (final style in LifeButtonStyle.values) {
    for (final layout in ['bounded', 'wrap', 'expanded', 'horizontal-row']) {
      for (final icon in <IconData?>[null, Icons.check]) {
        for (final scale in [1.0, 2.0]) {
          testWidgets('$style $layout icon $icon scale $scale', (tester) async {
            final semantics = tester.ensureSemantics();
            try {
              tester.view.physicalSize = const Size(320, 1000);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.reset);
              var taps = 0;
              final button = LifeButton(
                key: subjectKey,
                label: label,
                onPressed: () => taps++,
                style: style,
                icon: icon,
              );
              final Widget content = switch (layout) {
                'bounded' => SizedBox(
                  width: 280,
                  child: Align(alignment: Alignment.centerLeft, child: button),
                ),
                'wrap' => SizedBox(
                  width: 280,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      button,
                      const LifeButton(label: 'Short', onPressed: null),
                    ],
                  ),
                ),
                'expanded' => SizedBox(
                  width: 280,
                  child: Row(
                    children: [
                      Expanded(child: button),
                      const SizedBox(width: 20),
                      const Icon(Icons.info_outline, size: 16),
                    ],
                  ),
                ),
                _ => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      button,
                      const LifeButton(label: 'Short', onPressed: null),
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
              final subject = find.byKey(subjectKey);
              final widget = tester.widget<Text>(text);
              expect(widget.style!.fontSize, 13);
              expect(widget.style!.fontWeight, FontWeight.w500);
              expect(widget.maxLines, isNull);
              expect(widget.overflow, isNull);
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
              final buttonRect = tester.getRect(subject);
              final textRect = tester.getRect(text);
              expect(textRect.left, greaterThanOrEqualTo(buttonRect.left + 18));
              expect(
                textRect.right,
                lessThanOrEqualTo(buttonRect.right - 18 + .1),
              );
              if (layout != 'horizontal-row') {
                expect(buttonRect.width, lessThanOrEqualTo(280));
              }
              if (icon != null) {
                final foundIcon = find.descendant(
                  of: subject,
                  matching: find.byIcon(icon),
                );
                expect(foundIcon, findsOneWidget);
                expect(tester.widget<Icon>(foundIcon).size, 16);
              }
              final node = tester.getSemantics(find.bySemanticsLabel(label));
              expect(node.label, label);
              expect(
                node.getSemanticsData().hasAction(SemanticsAction.tap),
                isTrue,
              );
              await tester.tapAt(
                layout == 'horizontal-row'
                    ? Offset(buttonRect.left + 24, buttonRect.center.dy)
                    : buttonRect.center,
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
          });
        }
      }
    }

    testWidgets('$style disabled full label has no tap action', (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: Scaffold(
              body: LifeButton(
                key: subjectKey,
                label: 'Save',
                onPressed: null,
                style: style,
              ),
            ),
          ),
        );
        final node = tester.getSemantics(find.bySemanticsLabel('Save'));
        expect(node.label, 'Save');
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
        expect(
          tester
              .widget<Opacity>(
                find.descendant(
                  of: find.byKey(subjectKey),
                  matching: find.byType(Opacity),
                ),
              )
              .opacity,
          .5,
        );
        await tester.tap(find.byKey(subjectKey));
        await tester.pump();
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('$style short label stays intrinsic within wide parent', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: SizedBox(
              width: 280,
              child: Align(
                alignment: Alignment.topLeft,
                child: LifeButton(
                  key: subjectKey,
                  label: 'Save',
                  onPressed: () {},
                  style: style,
                ),
              ),
            ),
          ),
        ),
      );
      final buttonRect = tester.getRect(find.byKey(subjectKey));
      final textRect = tester.getRect(find.text('Save'));
      // Existing padding 18 + border 1 on each side; no forced expansion.
      expect(buttonRect.width, closeTo(textRect.width + 38, .1));
      // LIFE-019: height never below the 48 dp touch target (kLifeTouchTarget);
      // taller labels keep padding 10 + border 1 above and below.
      expect(
        buttonRect.height,
        closeTo(math.max(kLifeTouchTarget, textRect.height + 22), .1),
      );
      expect(buttonRect.width, lessThan(280));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '$style short label at 2x keeps vertical padding 10 + border 1',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
            home: Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: LifeButton(
                  key: subjectKey,
                  label: 'Save',
                  onPressed: () {},
                  style: style,
                ),
              ),
            ),
          ),
        );
        final buttonRect = tester.getRect(find.byKey(subjectKey));
        final textRect = tester.getRect(find.text('Save'));
        // Text taller than the 48 dp floor: padding, not the floor, decides.
        expect(textRect.height + 22, greaterThan(kLifeTouchTarget));
        expect(buttonRect.height, closeTo(textRect.height + 22, .1));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
