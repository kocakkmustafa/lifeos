import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/presentation/screens/pomodoro_screen.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/tokens.dart';

class _TextPreferences {
  const _TextPreferences({
    this.scale = 1,
    this.bold = false,
    this.letterSpacing,
  });
  final double scale;
  final bool bold;
  final double? letterSpacing;
}

class _Harness {
  _Harness(this.labels, this.preferences, this.serviceReads);
  final AppLocalizations labels;
  final ValueNotifier<_TextPreferences> preferences;
  final ValueNotifier<int> serviceReads;
}

Finder _ring() => find.byWidgetPredicate(
  (widget) =>
      widget is CustomPaint &&
      widget.painter.runtimeType.toString() == '_PomRingPainter',
);

void _fullText(WidgetTester tester, String text) {
  // Mode/context labels deliberately reuse some control copy (e.g. Break).
  // Inspect the explicitly styled timer Text, not the separate button label.
  final finder = find.byWidgetPredicate(
    (widget) => widget is Text && widget.data == text && widget.style != null,
  );
  expect(finder, findsOneWidget);
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  final painter =
      TextPainter(
        text: paragraph.text,
        textAlign: paragraph.textAlign,
        textDirection: paragraph.textDirection,
        textScaler: paragraph.textScaler,
        locale: paragraph.locale,
        strutStyle: paragraph.strutStyle,
        textWidthBasis: paragraph.textWidthBasis,
        textHeightBehavior: paragraph.textHeightBehavior,
      )..layout(
        minWidth: paragraph.constraints.minWidth,
        maxWidth: paragraph.constraints.maxWidth,
      );
  final boxes = [
    for (final word in RegExp(r'\S+').allMatches(text))
      ...paragraph.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      ),
  ];
  final reason = jsonEncode({
    'text': text,
    'constraints': paragraph.constraints.toString(),
    'size': [paragraph.size.width, paragraph.size.height],
    'natural': [painter.width, painter.height],
    'scaleAt10': paragraph.textScaler.scale(10),
    'style': paragraph.text.style.toString(),
    'boxes': [
      for (final b in boxes) [b.left, b.top, b.right, b.bottom],
    ],
  });
  try {
    expect(paragraph.maxLines, isNull, reason: reason);
    expect(paragraph.didExceedMaxLines, isFalse, reason: reason);
    expect(
      paragraph.size.height + .1,
      greaterThanOrEqualTo(painter.height),
      reason: reason,
    );
    expect(
      paragraph.size.width + .1,
      greaterThanOrEqualTo(painter.width),
      reason: reason,
    );
    for (final line in painter.computeLineMetrics()) {
      expect(
        line.width,
        lessThanOrEqualTo(paragraph.size.width + .1),
        reason: reason,
      );
    }
    expect(
      boxes.length,
      greaterThanOrEqualTo(RegExp(r'\S+').allMatches(text).length),
    );
    // Font bearings and half-letter spacing can extend past a paragraph's
    // nominal line box. RenderParagraph does not clip when its natural size
    // fits. Check every glyph against actual ancestor clips, not that box.
    // The scrolling viewport deliberately clips off-screen list content;
    // local layout must remain complete and horizontally within page padding.
    RenderObject child = paragraph;
    var parent = child.parent;
    while (parent != null && parent is! RenderViewport) {
      final clip = parent.describeApproximatePaintClip(child);
      if (clip != null) {
        for (final box in boxes) {
          final glyph = MatrixUtils.transformRect(
            paragraph.getTransformTo(parent),
            box.toRect(),
          );
          expect(
            clip.inflate(.1).contains(glyph.topLeft),
            isTrue,
            reason: reason,
          );
          expect(
            clip.inflate(.1).contains(glyph.bottomRight),
            isTrue,
            reason: reason,
          );
        }
      }
      child = parent;
      parent = child.parent;
    }
    for (final box in boxes) {
      final glyph = MatrixUtils.transformRect(
        paragraph.getTransformTo(null),
        box.toRect(),
      );
      expect(glyph.left, greaterThanOrEqualTo(20), reason: reason);
      expect(
        glyph.right,
        lessThanOrEqualTo(tester.view.physicalSize.width - 20),
        reason: reason,
      );
    }
    final rect = tester.getRect(finder);
    expect(rect.left, greaterThanOrEqualTo(20), reason: reason);
    expect(
      rect.right,
      lessThanOrEqualTo(tester.view.physicalSize.width - 20),
      reason: reason,
    );
  } finally {
    painter.dispose();
  }
}

void _clock(WidgetTester tester, String text, double scale) {
  _fullText(tester, text);
  final widget = tester.widget<Text>(find.text(text));
  expect(widget.data, text);
  expect(widget.style!.fontSize, 48);
  expect(widget.style!.height, 1);
  expect(
    widget.style!.fontFeatures,
    contains(const FontFeature.tabularFigures()),
  );
  expect(
    tester.renderObject<RenderParagraph>(find.text(text)).textScaler.scale(10),
    scale * 10,
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

void main() {
  Future<_Harness> pump(
    WidgetTester tester, {
    String language = 'en',
    double width = 320,
    double scale = 1,
    bool bold = false,
    double? letterSpacing,
  }) async {
    tester.view.physicalSize = Size(width, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final preferences = ValueNotifier(
      _TextPreferences(scale: scale, bold: bold, letterSpacing: letterSpacing),
    );
    final serviceReads = ValueNotifier(0);
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        coursesListProvider.overrideWith((_) async => []),
        todayStudyLogsProvider.overrideWith((_) async => []),
        studyLogServiceProvider.overrideWith((_) {
          serviceReads.value++;
          throw StateError('Presentation must not read a persistence service');
        }),
      ],
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      preferences.dispose();
      serviceReads.dispose();
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => ValueListenableBuilder<_TextPreferences>(
            valueListenable: preferences,
            builder: (context, p, _) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(
                    textScaler: TextScaler.linear(p.scale),
                    boldText: p.bold,
                  )
                  .applyTextStyleOverrides(
                    lineHeightScaleFactorOverride: null,
                    letterSpacingOverride: p.letterSpacing,
                    wordSpacingOverride: null,
                    paragraphSpacingOverride: null,
                  ),
              child: child!,
            ),
          ),
          home: const PomodoroScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return _Harness(
      AppLocalizations.of(tester.element(find.byType(PomodoroScreen)))!,
      preferences,
      serviceReads,
    );
  }

  for (final language in ['en', 'tr']) {
    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets(
          '$language full timer width$width scale$scale preserves clock and modes',
          (tester) async {
            final h = await pump(
              tester,
              language: language,
              width: width,
              scale: scale,
            );
            _clock(tester, '25:00', scale);
            _fullText(tester, h.labels.educationPomodoroFocusMode);
            _fullText(tester, h.labels.educationPomodoroFocusLabel);
            expect(tester.getSize(_ring()), const Size(240, 240));
            expect(tester.takeException(), isNull);
            await _tap(
              tester,
              find.widgetWithText(
                OutlinedButton,
                h.labels.educationPomodoroBreak,
              ),
            );
            _clock(tester, '05:00', scale);
            _fullText(tester, h.labels.educationPomodoroShortBreak);
            _fullText(tester, h.labels.educationPomodoroBreakLabel);
            await _tap(
              tester,
              find.widgetWithText(
                OutlinedButton,
                h.labels.educationPomodoroReset,
              ),
            );
            _clock(tester, '25:00', scale);
            expect(h.serviceReads.value, 0);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
    testWidgets(
      '$language same paused State adapts scale1 to2 to1 without reset',
      (tester) async {
        final h = await pump(tester, language: language);
        final state = tester.state(find.byType(PomodoroScreen));
        final ringBefore = tester.getRect(_ring());
        final clockBefore = tester.getRect(find.text('25:00'));
        final offsetBefore = clockBefore.center - ringBefore.center;
        _clock(tester, '25:00', 1);
        h.preferences.value = const _TextPreferences(scale: 2);
        await tester.pump();
        expect(tester.state(find.byType(PomodoroScreen)), same(state));
        _clock(tester, '25:00', 2);
        final lastText = tester.getRect(
          find.text(h.labels.educationPomodoroFocusLabel),
        );
        final ringExpanded = tester.getRect(_ring());
        expect(ringExpanded.top - lastText.bottom, greaterThanOrEqualTo(20));
        expect(tester.getSize(_ring()), const Size(240, 240));
        h.preferences.value = const _TextPreferences();
        await tester.pump();
        expect(tester.state(find.byType(PomodoroScreen)), same(state));
        _clock(tester, '25:00', 1);
        final ringAfter = tester.getRect(_ring());
        expect(ringAfter.size, ringBefore.size);
        expect(
          tester.getRect(find.text('25:00')).center - ringAfter.center,
          offsetBefore,
        );
        expect(h.serviceReads.value, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('normal compact clock stays centered within original240 circle', (
    tester,
  ) async {
    final h = await pump(tester, width: 390);
    final rect = tester.getRect(_ring());
    expect(rect.size, const Size(240, 240));
    final mode = tester.getRect(find.text(h.labels.educationPomodoroFocusMode));
    final clock = tester.getRect(find.text('25:00'));
    final context = tester.getRect(
      find.text(h.labels.educationPomodoroFocusLabel),
    );
    expect(clock.center.dx, rect.center.dx);
    expect((mode.top + context.bottom) / 2, closeTo(rect.center.dy, .1));
    expect(clock.top - mode.bottom, 8);
    expect(context.top - clock.bottom, 8);
    expect(mode.top, greaterThanOrEqualTo(rect.top));
    expect(context.bottom, lessThanOrEqualTo(rect.bottom));
    final element = tester.element(find.byType(PomodoroScreen));
    expect(
      tester.widget<Text>(find.text(h.labels.educationPomodoroFocusMode)).style,
      LifeType.sectionLabel(
        element,
      ).copyWith(fontSize: 11, letterSpacing: .12 * 11),
    );
    expect(
      tester.widget<Text>(find.text('25:00')).style,
      LifeType.numLarge(element).copyWith(fontSize: 48, height: 1),
    );
    expect(
      tester
          .widget<Text>(find.text(h.labels.educationPomodoroFocusLabel))
          .style,
      LifeType.aiVoice(element).copyWith(fontSize: 12),
    );
    _clock(tester, '25:00', 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('live ticks survive layout changes and Pause still pauses', (
    tester,
  ) async {
    final h = await pump(tester, width: 390);
    final state = tester.state(find.byType(PomodoroScreen));
    await _tap(
      tester,
      find.widgetWithText(FilledButton, h.labels.educationPomodoroResume),
    );
    await tester.pump(const Duration(seconds: 1));
    _clock(tester, '24:59', 1);
    h.preferences.value = const _TextPreferences(scale: 2);
    tester.view.physicalSize = const Size(320, 1800);
    await tester.pump();
    expect(tester.state(find.byType(PomodoroScreen)), same(state));
    await tester.pump(const Duration(seconds: 1));
    _clock(tester, '24:58', 2);
    await _tap(
      tester,
      find.widgetWithText(FilledButton, h.labels.educationPomodoroPause),
    );
    await tester.pump(const Duration(seconds: 1));
    _clock(tester, '24:58', 2);
    expect(h.serviceReads.value, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('four actual focus cycles keep existing long-break15 minutes', (
    tester,
  ) async {
    final h = await pump(tester, scale: 2);
    await _tap(
      tester,
      find.widgetWithText(FilledButton, h.labels.educationPomodoroResume),
    );
    for (var block = 0; block < 4; block++) {
      await tester.pump(const Duration(minutes: 25));
      if (block < 3) await tester.pump(const Duration(minutes: 5));
    }
    _clock(tester, '15:00', 2);
    _fullText(tester, h.labels.educationPomodoroLongBreak);
    _fullText(tester, h.labels.educationPomodoroBreakLabel);
    expect(h.serviceReads.value, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expanded clock semantics retain exact full string once', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await pump(tester, scale: 2);
      _clock(tester, '25:00', 2);
      // The existing ring's three Text nodes are merged into one list-item
      // semantic node. Preserve one complete clock line, not an artificial
      // unmerged node introduced only to satisfy the fixture.
      final clockSemantics = find.bySemanticsLabel(
        RegExp(r'(^|\n)25:00(\n|$)'),
      );
      final node = tester.getSemantics(clockSemantics);
      expect(
        node.label.split('\n').where((line) => line == '25:00'),
        hasLength(1),
      );
      expect(clockSemantics, findsOneWidget);
      expect(node.getSemanticsData().flagsCollection.isLiveRegion, isFalse);
      final custom = tester.widget<CustomPaint>(_ring());
      expect(custom.painter!.semanticsBuilder, isNull);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('bold text keeps actual scale and full visible clock', (
    tester,
  ) async {
    await pump(tester, scale: 1.3, bold: true);
    _clock(tester, '25:00', 1.3);
    expect(
      tester
          .renderObject<RenderParagraph>(find.text('25:00'))
          .text
          .style!
          .fontWeight,
      FontWeight.bold,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('explicit text spacing uses intrinsic layout without clipping', (
    tester,
  ) async {
    final h = await pump(tester, scale: 1.3, letterSpacing: 3);
    _clock(tester, '25:00', 1.3);
    final paragraph = tester.renderObject<RenderParagraph>(find.text('25:00'));
    expect(paragraph.text.style!.letterSpacing, 3);
    expect(
      tester.getRect(_ring()).top -
          tester
              .getRect(find.text(h.labels.educationPomodoroFocusLabel))
              .bottom,
      greaterThanOrEqualTo(20),
    );
    expect(tester.takeException(), isNull);
  });
}
