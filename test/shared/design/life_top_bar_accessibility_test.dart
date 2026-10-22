import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';

const _barKey = ValueKey('top-bar-under-test');
const _bodyKey = ValueKey('body-below-top-bar');
const _trailingKey = ValueKey('top-bar-trailing');

class _Page extends StatefulWidget {
  const _Page({this.title, this.trailing, this.sync});

  final String? title;
  final List<Widget>? trailing;
  final SyncStatus? sync;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  @override
  Widget build(BuildContext context) => LifePageScaffold(
    topBar: LifeTopBar(
      key: _barKey,
      leftLabel: widget.title,
      trailing: widget.trailing,
      sync: widget.sync,
    ),
    child: const SizedBox.expand(key: _bodyKey, child: Text('Page body')),
  );
}

class _Observer extends NavigatorObserver {
  int pops = 0;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pops++;
    super.didPop(route, previousRoute);
  }
}

class _Harness {
  _Harness(this.scale, this.title, this.observer, this.trailingTaps);

  final ValueNotifier<double> scale;
  final String? title;
  final _Observer observer;
  final ValueNotifier<int> trailingTaps;
}

void _expectTitleFits(WidgetTester tester, String title) {
  final text = find.text(title);
  final paragraph = tester.renderObject<RenderParagraph>(text);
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
  // Letter spacing is split around each glyph, so selection boxes may sit
  // up to half the spacing past the paragraph edge while the line itself
  // (checked against line metrics below) still fits.
  final edge = (paragraph.text.style?.letterSpacing ?? 0).abs() / 2 + .1;
  final boxes = [
    for (final word in RegExp(r'\S+').allMatches(title))
      ...paragraph.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      ),
  ];
  final reason = jsonEncode({
    'text': title,
    'constraints': paragraph.constraints.toString(),
    'rendered': [paragraph.size.width, paragraph.size.height],
    'natural': [painter.width, painter.height],
    'scaleAt10': paragraph.textScaler.scale(10),
    'style': paragraph.text.style.toString(),
    'strut': paragraph.strutStyle.toString(),
    'maxLines': paragraph.maxLines,
    'softWrap': paragraph.softWrap,
    'widthBasis': paragraph.textWidthBasis.name,
    'overflow': paragraph.overflow.name,
    'glyphBoxes': [
      for (final b in boxes) [b.left, b.top, b.right, b.bottom],
    ],
  });
  try {
    expect(tester.widget<Text>(text).style!.fontSize, 12);
    expect(paragraph.maxLines, isNull, reason: reason);
    expect(paragraph.overflow, isNot(TextOverflow.ellipsis), reason: reason);
    expect(paragraph.didExceedMaxLines, isFalse, reason: reason);
    expect(
      paragraph.size.height + .1,
      greaterThanOrEqualTo(painter.height),
      reason: reason,
    );
    for (final line in painter.computeLineMetrics()) {
      expect(
        line.width,
        lessThanOrEqualTo(paragraph.size.width + .1),
        reason: reason,
      );
    }
    for (final box in boxes) {
      expect(box.left, greaterThanOrEqualTo(-edge), reason: reason);
      expect(box.top, greaterThanOrEqualTo(-.1), reason: reason);
      expect(
        box.right,
        lessThanOrEqualTo(paragraph.size.width + edge),
        reason: reason,
      );
      expect(
        box.bottom,
        lessThanOrEqualTo(paragraph.size.height + .1),
        reason: reason,
      );
    }
    final barRect = tester.getRect(find.byKey(_barKey));
    final textRect = tester.getRect(text);
    expect(textRect.top, greaterThanOrEqualTo(barRect.top), reason: reason);
    expect(
      textRect.bottom,
      lessThanOrEqualTo(barRect.bottom + .1),
      reason: reason,
    );
  } finally {
    painter.dispose();
  }
}

void _expectBodyBelowBar(WidgetTester tester) {
  final bar = tester.getRect(find.byKey(_barKey));
  final body = tester.getRect(find.byKey(_bodyKey));
  expect(body.top, greaterThanOrEqualTo(bar.bottom));
  expect(body.height, greaterThan(0));
}

void main() {
  Future<_Harness> pumpBar(
    WidgetTester tester, {
    String language = 'en',
    double width = 320,
    double scale = 1,
    bool longTitle = true,
    bool shortTitle = false,
    bool noTitle = false,
    bool pushed = true,
    bool withTrailing = false,
    SyncStatus? sync,
  }) async {
    tester.view.physicalSize = Size(width, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final scaleNotifier = ValueNotifier(scale);
    final taps = ValueNotifier(0);
    final observer = _Observer();
    String? title;
    Widget page(BuildContext context) {
      final labels = AppLocalizations.of(context)!;
      title = noTitle
          ? null
          : shortTitle
          ? 'QA'
          : longTitle
          ? '${labels.educationWeeklyPlanAppBar} — ${labels.educationWeeklyPlanGoalLabel}'
          : labels.educationWeeklyPlanAppBar;
      return _Page(
        title: title,
        sync: sync,
        trailing: withTrailing
            ? [
                IconButton(
                  key: _trailingKey,
                  onPressed: () => taps.value++,
                  icon: const Icon(Icons.more_horiz, size: 24),
                ),
              ]
            : null,
      );
    }

    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      scaleNotifier.dispose();
      taps.dispose();
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorObservers: [observer],
        builder: (context, child) => ValueListenableBuilder<double>(
          valueListenable: scaleNotifier,
          builder: (context, scale, _) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
        ),
        home: Builder(
          builder: (context) => pushed
              ? Scaffold(
                  body: TextButton(
                    onPressed: () => Navigator.of(
                      context,
                    ).push<void>(MaterialPageRoute(builder: page)),
                    child: const Text('Open page'),
                  ),
                )
              : page(context),
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (pushed) {
      await tester.tap(find.text('Open page'));
      await tester.pumpAndSettle();
    }
    return _Harness(scaleNotifier, title, observer, taps);
  }

  for (final language in ['en', 'tr']) {
    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final trailing in [false, true]) {
          testWidgets(
            '$language width$width scale$scale trailing$trailing full title',
            (tester) async {
              final h = await pumpBar(
                tester,
                language: language,
                width: width,
                scale: scale,
                withTrailing: trailing,
              );
              _expectTitleFits(tester, h.title!);
              _expectBodyBelowBar(tester);
              expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
              final paragraph = tester.renderObject<RenderParagraph>(
                find.text(h.title!),
              );
              expect(paragraph.textScaler.scale(10), scale * 10);
              if (trailing) {
                final action = find.byKey(_trailingKey);
                final rect = tester.getRect(action);
                final bar = tester.getRect(find.byKey(_barKey));
                expect(rect.top, greaterThanOrEqualTo(bar.top));
                expect(rect.bottom, lessThanOrEqualTo(bar.bottom));
                expect(rect.right, lessThanOrEqualTo(bar.right - 20));
                expect(
                  tester.widget<Icon>(find.byIcon(Icons.more_horiz)).size,
                  24,
                );
                await tester.tap(action);
                await tester.pump();
                expect(h.trailingTaps.value, 1);
              }
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
    testWidgets('$language same page grows and shrinks with text scale', (
      tester,
    ) async {
      final h = await pumpBar(tester, language: language, longTitle: false);
      final state = tester.state(find.byType(_Page));
      final initialHeight = tester.getSize(find.byKey(_barKey)).height;
      _expectTitleFits(tester, h.title!);
      h.scale.value = 2;
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(_Page)), same(state));
      _expectTitleFits(tester, h.title!);
      _expectBodyBelowBar(tester);
      expect(
        tester.getSize(find.byKey(_barKey)).height,
        greaterThan(initialHeight),
      );
      h.scale.value = 1;
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(_Page)), same(state));
      expect(tester.getSize(find.byKey(_barKey)).height, initialHeight);
      _expectTitleFits(tester, h.title!);
      _expectBodyBelowBar(tester);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('actual back control pops once to the existing home', (
    tester,
  ) async {
    final h = await pumpBar(tester, shortTitle: true);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();
    expect(find.text('Open page'), findsOneWidget);
    expect(find.byType(_Page), findsNothing);
    expect(h.observer.pops, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('short root title keeps minimum54 and preferredSize54', (
    tester,
  ) async {
    final h = await pumpBar(tester, shortTitle: true, pushed: false);
    expect(tester.getSize(find.byKey(_barKey)).height, 54);
    expect(
      tester.widget<LifeTopBar>(find.byKey(_barKey)).preferredSize.height,
      54,
    );
    expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);
    _expectTitleFits(tester, h.title!);
    _expectBodyBelowBar(tester);
    h.scale.value = 2;
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(_barKey)).height, 72);
    expect(
      tester.widget<LifeTopBar>(find.byKey(_barKey)).preferredSize.height,
      54,
    );
    _expectTitleFits(tester, h.title!);
    _expectBodyBelowBar(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no title retains sync and actionable trailing control', (
    tester,
  ) async {
    final h = await pumpBar(
      tester,
      noTitle: true,
      pushed: false,
      withTrailing: true,
      sync: SyncStatus.synced,
    );
    expect(
      tester.widget<SyncBadge>(find.byType(SyncBadge)).status,
      SyncStatus.synced,
    );
    expect(tester.getSize(find.byKey(_barKey)).height, 54);
    await tester.tap(find.byKey(_trailingKey));
    await tester.pump();
    expect(h.trailingTaps.value, 1);
    _expectBodyBelowBar(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('long title with back sync and trailing remains fully visible', (
    tester,
  ) async {
    final h = await pumpBar(
      tester,
      scale: 2,
      withTrailing: true,
      sync: SyncStatus.synced,
    );
    expect(
      tester.widget<SyncBadge>(find.byType(SyncBadge)).status,
      SyncStatus.synced,
    );
    expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
    _expectTitleFits(tester, h.title!);
    _expectBodyBelowBar(tester);
    await tester.tap(find.byKey(_trailingKey));
    await tester.pump();
    expect(h.trailingTaps.value, 1);
    expect(tester.takeException(), isNull);
  });
}
