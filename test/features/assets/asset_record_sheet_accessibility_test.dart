import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/assets/domain/asset_finance_bridge.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/assets/screens/asset_detail_screen.dart';
import 'package:lifeos/features/assets/screens/assets_list_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';

Finder get _sheet => find.byType(BottomSheet);
Finder get _viewport =>
    find.descendant(of: _sheet, matching: find.byType(SingleChildScrollView));
Finder _text(String value) =>
    find.descendant(of: _sheet, matching: find.text(value));
String? _decorationLabel(InputDecoration? decoration) {
  final label = decoration?.label;
  return decoration?.labelText ?? (label is Text ? label.data : null);
}

Finder _field(String label) => find.descendant(
  of: _sheet,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is TextField && _decorationLabel(widget.decoration) == label,
  ),
);
Finder _date(String label) => find.descendant(
  of: _sheet,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is InputDecorator && widget.decoration.labelText == label,
  ),
);
Finder _button(String label) => find.descendant(
  of: _sheet,
  matching: find.byWidgetPredicate(
    (widget) => widget is LifeButton && widget.label == label,
  ),
);
Finder _chip(String label) => find.descendant(
  of: _sheet,
  matching: find.widgetWithText(ChoiceChip, label),
);
Finder get _finance =>
    find.descendant(of: _sheet, matching: find.byType(SwitchListTile));

class _Expense {
  const _Expense(this.amount, this.category, this.note, this.date);
  final double amount;
  final String category;
  final String note;
  final DateTime date;
}

class _Fixture {
  _Fixture(
    this.db,
    this.repo,
    this.container,
    this.router,
    this.media,
    this.id,
    this.expenses,
    this.links,
  );

  static const name = 'R60 sentetik araç';
  final AppDatabase db;
  final AssetsRepository repo;
  final ProviderContainer container;
  final GoRouter router;
  final ValueNotifier<MediaQueryData> media;
  final String id;
  final List<_Expense> expenses;
  final List<(String, String?)> links;

  static Future<_Fixture> mount(
    WidgetTester tester, {
    String language = 'en',
    Size size = const Size(390, 800),
    double scale = 1,
    EdgeInsets insets = EdgeInsets.zero,
    Completer<void>? expenseGate,
    String assetName = name,
    String kind = 'appliance',
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = ON');
    final repo = AssetsRepository(db);
    final id = await repo.upsertAsset(
      name: assetName,
      kind: kind,
      mileageKm: kind == 'vehicle' ? 50000 : null,
      fuelType: kind == 'vehicle' ? 'electric' : null,
    );
    final expenses = <_Expense>[];
    final links = <(String, String?)>[];
    // Real bridge/link ordering, but no user's Hive/finance/account surface.
    final bridge = AssetFinanceBridge(
      ({
        required amount,
        required category,
        required note,
        required date,
      }) async {
        expenses.add(_Expense(amount, category, note, date));
        final transactionId = 'r60-fixture-finance-${expenses.length}';
        if (expenseGate != null) await expenseGate.future;
        return transactionId;
      },
      ({required txId, required day}) async {
        fail('Adding/cancelling a record must not delete a finance entry');
      },
      (recordId, txId) async {
        links.add((recordId, txId));
        await repo.setRecordFinanceTx(recordId, txId);
      },
    );
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        assetFinanceBridgeProvider.overrideWithValue(bridge),
      ],
    );
    final router = GoRouter(
      initialLocation: '/assets',
      routes: [
        GoRoute(path: '/assets', builder: (_, _) => const AssetsListScreen()),
        GoRoute(
          path: '/assets/:id',
          builder: (_, state) =>
              AssetDetailScreen(id: state.pathParameters['id']!),
        ),
      ],
    );
    final media = ValueNotifier(
      MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(scale),
        padding: insets,
        viewPadding: insets,
      ),
    );
    final fixture = _Fixture(
      db,
      repo,
      container,
      router,
      media,
      id,
      expenses,
      links,
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      router.dispose();
      media.dispose();
      await db.close();
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: buildAppTheme(),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (_, child) => ValueListenableBuilder<MediaQueryData>(
            valueListenable: media,
            builder: (_, value, _) => MediaQuery(data: value, child: child!),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    router.push('/assets/$id');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return fixture;
  }

  AppLocalizations labels(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(AssetDetailScreen)))!;

  Future<void> open(WidgetTester tester) async {
    final add = find.byWidgetPredicate(
      (widget) =>
          widget is LifeButton &&
          widget.label == labels(tester).assetsRecordAdd,
    );
    // Unlike R53's long-name journey this fixture has a short, legal name.
    // Still use the real body action, not the private modal method.
    await tester.scrollUntilVisible(
      add,
      180,
      scrollable: find
          .descendant(
            of: find.byType(AssetDetailScreen),
            matching: find.byType(Scrollable),
          )
          .first,
      maxScrolls: 40,
    );
    await tester.pumpAndSettle();
    expect(add, findsOneWidget);
    expect(add.hitTestable(), findsOneWidget);
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(_sheet, findsOneWidget);
    // First RED checkpoint: actual layout, before requiring a scroll widget.
    expect(
      tester.takeException(),
      isNull,
      reason: 'Actual public record sheet must lay out without RenderFlex loss',
    );
  }
}

void _inside(Rect child, Rect parent, {String? reason}) {
  // Selection boxes carry engine float precision: a -0.2 letter spacing
  // produces a leading half-space of -0.10000000149011612, not exact -0.1.
  // Normalize sub-micro-pixel representation only; keep the same .1px limit.
  double pixel(double value) => (value * 1000000).roundToDouble() / 1000000;
  expect(
    pixel(child.left),
    greaterThanOrEqualTo(pixel(parent.left - .1)),
    reason: reason,
  );
  expect(
    pixel(child.top),
    greaterThanOrEqualTo(pixel(parent.top - .1)),
    reason: reason,
  );
  expect(
    pixel(child.right),
    lessThanOrEqualTo(pixel(parent.right + .1)),
    reason: reason,
  );
  expect(
    pixel(child.bottom),
    lessThanOrEqualTo(pixel(parent.bottom + .1)),
    reason: reason,
  );
}

ScrollableState _scrollState(WidgetTester tester) =>
    tester.state<ScrollableState>(
      find.descendant(of: _viewport, matching: find.byType(Scrollable)).first,
    );

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  expect(finder, findsOneWidget);
  if (_viewport.evaluate().isEmpty) {
    // Baseline compact form actions are already usable without scrolling.
    // This permits true pre-fix Save/duplicate testing; off-screen targets
    // remain genuine failures rather than being moved programmatically.
    _inside(
      tester.getRect(finder),
      tester.getRect(_sheet),
      reason: 'Baseline non-scroll form cannot reveal an off-screen target',
    );
    expect(finder.hitTestable(), findsOneWidget);
    return;
  }
  expect(_viewport, findsOneWidget);
  for (var attempt = 0; attempt < 35; attempt++) {
    final viewport = tester.getRect(_viewport);
    final target = tester.getRect(finder);
    expect(viewport.height, greaterThan(0));
    if (target.top >= viewport.top - .1 &&
        target.bottom <= viewport.bottom + .1) {
      _inside(target, viewport, reason: 'Visible target: $target in $viewport');
      expect(finder.hitTestable(), findsOneWidget);
      return;
    }
    final direction = target.top < viewport.top ? 1.0 : -1.0;
    // Real drags consume the actual modal scroll position, not its parent list.
    final distance = math.min(
      viewport.height * .65,
      math.max(24.0, (target.center.dy - viewport.center.dy).abs()),
    );
    await tester.drag(_viewport, Offset(0, direction * distance));
    await tester.pumpAndSettle();
  }
  fail(
    'Target never became fully visible: ${tester.getRect(finder)}; '
    'viewport ${tester.getRect(_viewport)}; '
    'offset ${_scrollState(tester).position.pixels}',
  );
}

void _fullLabel(
  WidgetTester tester,
  String text, {
  Finder? target,
  Rect? viewport,
}) {
  final finder = target ?? _text(text);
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
        maxWidth:
            paragraph.softWrap || paragraph.overflow == TextOverflow.ellipsis
            ? paragraph.constraints.maxWidth
            : double.infinity,
      );
  final boxes = [
    for (final word in RegExp(r'\S+').allMatches(text))
      ...paragraph.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      ),
  ];
  final reason = jsonEncode({
    'label': text,
    'constraints': paragraph.constraints.toString(),
    'actual': [paragraph.size.width, paragraph.size.height],
    'natural': [painter.width, painter.height],
    'style': paragraph.text.style.toString(),
    'scaleAt10': paragraph.textScaler.scale(10),
    'softWrap': paragraph.softWrap,
    'maxLines': paragraph.maxLines,
    'overflow': paragraph.overflow.toString(),
    'strut': paragraph.strutStyle.toString(),
    'widthBasis': paragraph.textWidthBasis.toString(),
  });
  try {
    expect(paragraph.text.toPlainText(), text, reason: reason);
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
    expect(
      boxes.length,
      greaterThanOrEqualTo(RegExp(r'\S+').allMatches(text).length),
      reason: reason,
    );
    // Include the real paint transform of floating InputDecorator labels.
    // Font bearings may extend outside nominal line boxes; actual ancestor
    // clips and the currently visible viewport decide whether glyphs are lost.
    RenderObject child = paragraph;
    var parent = child.parent;
    while (parent != null) {
      final clip = parent.describeApproximatePaintClip(child);
      if (clip != null) {
        for (final box in boxes) {
          final glyph = MatrixUtils.transformRect(
            paragraph.getTransformTo(parent),
            box.toRect(),
          );
          _inside(glyph, clip, reason: '$reason; actual clip $clip');
        }
      }
      child = parent;
      parent = child.parent;
    }
    for (final box in boxes) {
      _inside(
        MatrixUtils.transformRect(paragraph.getTransformTo(null), box.toRect()),
        viewport ?? tester.getRect(_viewport),
        reason: reason,
      );
    }
    expect(
      tester.getSemantics(finder).getSemanticsData().label,
      contains(text),
      reason: 'Actual semantics must retain the whole label: $text',
    );
  } finally {
    painter.dispose();
  }
}

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final field = _field(label);
  await _reveal(tester, field);
  await tester.enterText(field, value);
  await tester.pump();
  tester.testTextInput.hide();
  await tester.pumpAndSettle();
}

Future<void> _charge(WidgetTester tester, AppLocalizations labels) async {
  await _reveal(tester, _chip(labels.assetsRecordTypeCharge));
  await tester.tap(_chip(labels.assetsRecordTypeCharge));
  await tester.pumpAndSettle();
  expect(
    tester.widget<ChoiceChip>(_chip(labels.assetsRecordTypeCharge)).selected,
    isTrue,
  );
  expect(_field(labels.assetsRecordFieldEnergy), findsOneWidget);
}

Future<void> _cancel(WidgetTester tester, _Fixture fixture) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
  expect(_sheet, findsNothing);
  expect(find.byType(AssetDetailScreen), findsOneWidget);
  expect(await fixture.repo.getRecords(fixture.id), isEmpty);
  expect((await fixture.repo.getAsset(fixture.id))!.mileageKm, isNull);
  expect(fixture.expenses, isEmpty);
  expect(fixture.links, isEmpty);
  expect(tester.takeException(), isNull);
}

Future<void> _save(WidgetTester tester, AppLocalizations labels) async {
  final save = _button(labels.assetsSave);
  await _reveal(tester, save);
  expect(tester.widget<LifeButton>(save).onPressed, isNotNull);
  await tester.tap(save);
  await tester.pumpAndSettle();
  expect(_sheet, findsNothing);
  expect(tester.takeException(), isNull);
}

String _iso(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

Future<void> _loadSdkRoboto() async {
  final environmentRoot = Platform.environment['FLUTTER_ROOT'];
  Directory? sdk;
  if (environmentRoot != null && environmentRoot.isNotEmpty) {
    sdk = Directory(environmentRoot);
  } else {
    var ancestor = File(Platform.resolvedExecutable).parent;
    for (var i = 0; i < 12; i++) {
      if (Directory('${ancestor.path}/packages/flutter').existsSync() &&
          Directory(
            '${ancestor.path}/bin/cache/artifacts/material_fonts',
          ).existsSync()) {
        sdk = ancestor;
        break;
      }
      if (ancestor.parent.path == ancestor.path) break;
      ancestor = ancestor.parent;
    }
  }
  if (sdk == null || !Directory('${sdk.path}/packages/flutter').existsSync()) {
    throw StateError('Cannot resolve the actual Flutter SDK for Roboto fonts');
  }
  final loader = FontLoader('Roboto');
  for (final name in [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
  ]) {
    final file = File('${sdk.path}/bin/cache/artifacts/material_fonts/$name');
    if (!file.existsSync()) {
      throw StateError('Required SDK font missing: $name');
    }
    loader.addFont(file.readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
  debugPrint(
    'R60_FONTS real SDK Roboto Regular/Medium/Bold loaded; '
    'Android typography widget evidence, not iOS/native acceptance',
  );
}

Future<void> _vehicleGeometry(
  WidgetTester tester,
  _Fixture fixture, {
  required bool normal,
}) async {
  final labels = fixture.labels(tester);
  final screen = find.byType(AssetDetailScreen);
  final body = find
      .descendant(of: screen, matching: find.byType(ListView))
      .first;
  final mileage = find.descendant(of: screen, matching: find.text('50000 km'));
  final update = find.descendant(
    of: screen,
    matching: find.text(labels.assetsMileageUpdate),
  );
  final ink = find.ancestor(of: update, matching: find.byType(InkWell)).first;
  final valueRect = tester.getRect(mileage);
  final actionRect = tester.getRect(ink);
  debugPrint(
    'R60_VEHICLE_GEOMETRY ${jsonEncode({'locale': labels.localeName, 'normal': normal, 'value': valueRect.toString(), 'action': actionRect.toString(), 'body': tester.getRect(body).toString()})}',
  );
  final semantics = tester.ensureSemantics();
  try {
    await tester.pump();
    _fullLabel(
      tester,
      '50000 km',
      target: mileage,
      viewport: tester.getRect(body),
    );
    _fullLabel(
      tester,
      labels.assetsMileageUpdate,
      target: update,
      viewport: tester.getRect(body),
    );
  } finally {
    semantics.dispose();
  }
  expect(tester.widget<Text>(mileage).style!.fontSize, 15);
  expect(tester.widget<Text>(update).style!.fontSize, 13);
  // Actual header card: outer 20 + existing 16 padding + 1 border.
  expect(valueRect.left, closeTo(37, .1));
  if (normal) {
    expect(actionRect.right, closeTo(fixture.media.value.size.width - 37, .1));
    expect(valueRect.center.dy, closeTo(actionRect.center.dy, .1));
  }
  expect(ink.hitTestable(), findsOneWidget);
  await tester.tap(ink);
  await tester.pumpAndSettle();
  expect(find.byType(AlertDialog), findsOneWidget);
  final input = find.descendant(
    of: find.byType(AlertDialog),
    matching: find.byType(TextField),
  );
  expect(tester.widget<TextField>(input).controller!.text, '50000');
  await tester.tap(
    find.widgetWithText(TextButton, labels.assetsDeleteConfirmCancel),
  );
  await tester.pumpAndSettle();
  expect(find.byType(AlertDialog), findsNothing);
  expect((await fixture.repo.getAsset(fixture.id))!.mileageKm, 50000);
  expect(tester.takeException(), isNull);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadSdkRoboto);
  testWidgets('record sheet R53 TR390 scale2 Add hit-target diagnostic', (
    tester,
  ) async {
    final name =
        'BEGIN_NAME ${List.filled(200, 'Long asset name').join(' ')} END_NAME';
    final fixture = await _Fixture.mount(
      tester,
      language: 'tr',
      scale: 2,
      assetName: name,
      kind: 'appliance',
    );
    final labels = fixture.labels(tester);
    final body = find
        .descendant(
          of: find.byType(AssetDetailScreen),
          matching: find.byType(ListView),
        )
        .first;
    final bodyScrollable = find
        .descendant(of: body, matching: find.byType(Scrollable))
        .first;
    final nameFinder = find.descendant(of: body, matching: find.text(name));
    final paragraph = tester.renderObject<RenderParagraph>(nameFinder);
    Rect endWord() => paragraph
        .getBoxesForSelection(
          TextSelection(baseOffset: name.length - 8, extentOffset: name.length),
        )
        .last
        .toRect()
        .shift(paragraph.localToGlobal(Offset.zero));
    final bodyRect = tester.getRect(body);
    final maxDrags =
        (paragraph.size.height / (bodyRect.height * .7)).ceil() + 5;
    // Repeat R53's actual full-name scroll endpoint before its exact Add step.
    for (var i = 0; endWord().bottom > bodyRect.bottom; i++) {
      expect(i, lessThan(maxDrags));
      await tester.drag(body, Offset(0, -math.max(20.0, bodyRect.height * .7)));
      await tester.pumpAndSettle();
    }
    _inside(endWord(), bodyRect);
    final addText = find.text(labels.assetsRecordAdd);
    final addButton = find.ancestor(
      of: addText,
      matching: find.byType(LifeButton),
    );
    final addInk = find
        .ancestor(of: addText, matching: find.byType(InkWell))
        .first;
    void metrics(String stage) {
      final state = tester.state<ScrollableState>(bodyScrollable);
      List<double> rect(Finder finder) {
        final value = tester.getRect(finder);
        return [value.left, value.top, value.right, value.bottom];
      }

      debugPrint(
        'R60_ADD_TARGET ${jsonEncode({'stage': stage, 'body': rect(body), 'addText': rect(addText), 'lifeButton': rect(addButton), 'inkWell': rect(addInk), 'offset': state.position.pixels, 'maxExtent': state.position.maxScrollExtent, 'textHitCount': addText.hitTestable().evaluate().length, 'buttonHitCount': addButton.hitTestable().evaluate().length, 'inkHitCount': addInk.hitTestable().evaluate().length})}',
      );
    }

    await tester.scrollUntilVisible(
      addText,
      180,
      scrollable: bodyScrollable,
      maxScrolls: 100,
    );
    metrics('after exact R53 scrollUntilVisible');
    // SDK dragUntilVisible ends with ensureVisible and no final frame pump.
    // Distinguish stale render geometry from a genuinely required extra drag.
    await tester.pumpAndSettle();
    metrics('after settle only, no additional gesture');
    for (
      var attempt = 0;
      addText.hitTestable().evaluate().isEmpty && attempt < 3;
      attempt++
    ) {
      final target = tester.getRect(addText);
      final bodyNow = tester.getRect(body);
      final delta = (bodyNow.center.dy - target.center.dy)
          .clamp(-bodyNow.height * .6, bodyNow.height * .6)
          .toDouble();
      await tester.drag(body, Offset(0, delta));
      await tester.pumpAndSettle();
      metrics('after actual extra drag ${attempt + 1}');
    }
    expect(
      addText.hitTestable(),
      findsOneWidget,
      reason: 'Classify using recorded geometry, never assume harness/product',
    );
    await tester.tap(addText);
    await tester.pumpAndSettle();
    expect(_sheet, findsOneWidget);
    expect(_field(labels.assetsRecordFieldAmount), findsOneWidget);
    debugPrint(
      'R60_ADD_TARGET ${jsonEncode({'stage': 'actual public sheet opened', 'sheetRect': tester.getRect(_sheet).toString(), 'scrollViewCount': _viewport.evaluate().length})}',
    );
    expect(
      tester.takeException(),
      isNull,
      reason: 'Once reachable, record the actual sheet layout independently',
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(await fixture.repo.getRecords(fixture.id), isEmpty);
    expect(fixture.expenses, isEmpty);
  });

  for (final language in ['en', 'tr']) {
    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'odometer full label states $language width $width scale $scale',
          (tester) async {
            final fixture = await _Fixture.mount(
              tester,
              language: language,
              size: Size(width, 800),
              scale: scale,
            );
            final labels = fixture.labels(tester);
            await fixture.open(tester);
            await _charge(tester, labels);
            for (final (fieldLabel, enteredValue) in [
              (labels.assetsRecordFieldOdometer, '51001,5'),
              (labels.assetsRecordFieldEnergy, '7,25'),
            ]) {
              final field = _field(fieldLabel);
              final editableFinder = find.descendant(
                of: field,
                matching: find.byType(EditableText),
              );
              final semantics = tester.ensureSemantics();
              try {
                for (final state in [
                  'idle',
                  'focused empty',
                  'entered',
                  'blurred',
                ]) {
                  await _reveal(tester, field);
                  if (state == 'focused empty') {
                    await tester.showKeyboard(field);
                  }
                  if (state == 'entered') {
                    await tester.enterText(field, enteredValue);
                  }
                  if (state == 'blurred') {
                    await tester.testTextInput.receiveAction(
                      TextInputAction.done,
                    );
                    tester.testTextInput.hide();
                  }
                  await tester.pumpAndSettle();
                  await _reveal(tester, field);
                  _fullLabel(tester, fieldLabel);
                  final paragraph = tester.renderObject<RenderParagraph>(
                    _text(fieldLabel),
                  );
                  final renderEditable = tester
                      .state<EditableTextState>(editableFinder)
                      .renderEditable;
                  final controller = tester
                      .widget<TextField>(field)
                      .controller!;
                  final focus = tester
                      .widget<EditableText>(editableFinder)
                      .focusNode;
                  final boxes = paragraph.getBoxesForSelection(
                    TextSelection(
                      baseOffset: 0,
                      extentOffset: fieldLabel.length,
                    ),
                  );
                  final glyphs = [
                    for (final box in boxes)
                      MatrixUtils.transformRect(
                        paragraph.getTransformTo(null),
                        box.toRect(),
                      ),
                  ];
                  for (final glyph in glyphs) {
                    _inside(
                      glyph,
                      tester.getRect(field),
                      reason: '$language $width $scale $state label in control',
                    );
                  }
                  expect(
                    focus.hasFocus,
                    state == 'focused empty' || state == 'entered',
                  );
                  if (state != 'idle') {
                    final caret = MatrixUtils.transformRect(
                      renderEditable.getTransformTo(null),
                      renderEditable.getLocalRectForCaret(
                        TextPosition(offset: controller.text.length),
                      ),
                    );
                    for (final glyph in glyphs) {
                      expect(
                        glyph.bottom,
                        lessThanOrEqualTo(caret.top + .1),
                        reason:
                            '$language $width $scale $state label/caret overlap: $glyph / $caret',
                      );
                    }
                    for (final box in renderEditable.getBoxesForSelection(
                      TextSelection(
                        baseOffset: 0,
                        extentOffset: controller.text.length,
                      ),
                    )) {
                      final inputGlyph = MatrixUtils.transformRect(
                        renderEditable.getTransformTo(null),
                        box.toRect(),
                      );
                      for (final glyph in glyphs) {
                        expect(
                          glyph.bottom,
                          lessThanOrEqualTo(inputGlyph.top + .1),
                          reason:
                              '$language $width $scale $state label/value overlap',
                        );
                      }
                    }
                  }
                  expect(
                    controller.text,
                    state == 'entered' || state == 'blurred'
                        ? enteredValue
                        : '',
                  );
                  final fieldSemantics = tester
                      .getSemantics(_text(fieldLabel))
                      .getSemanticsData();
                  expect(fieldSemantics.label, contains(fieldLabel));
                  expect(fieldSemantics.flagsCollection.isTextField, isTrue);
                  expect(fieldSemantics.value, controller.text);
                  expect(tester.takeException(), isNull);
                }
              } finally {
                semantics.dispose();
              }
            }
            await _cancel(tester, fixture);
          },
        );
      }
    }
    testWidgets('vehicle normal left value and right action $language', (
      tester,
    ) async {
      final fixture = await _Fixture.mount(
        tester,
        language: language,
        kind: 'vehicle',
      );
      await _vehicleGeometry(tester, fixture, normal: true);
    });
    for (final width in [320.0, 390.0]) {
      testWidgets(
        'vehicle detail before sheet $language width $width scale 2',
        (tester) async {
          final previous = FlutterError.onError;
          FlutterError.onError = (details) {
            debugPrint('R60_VEHICLE_DETAIL ${details.toString()}');
            previous!(details);
          };
          try {
            final fixture = await _Fixture.mount(
              tester,
              language: language,
              size: Size(width, 800),
              scale: 2,
              kind: 'vehicle',
            );
            await _vehicleGeometry(tester, fixture, normal: false);
            expect(tester.takeException(), isNull);
          } finally {
            FlutterError.onError = previous;
          }
        },
      );
    }
    for (final size in [
      const Size(320, 800),
      const Size(390, 800),
      const Size(800, 300),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('record sheet public fields $language $size scale $scale', (
          tester,
        ) async {
          final fixture = await _Fixture.mount(
            tester,
            language: language,
            size: size,
            scale: scale,
          );
          final labels = fixture.labels(tester);
          final semantics = tester.ensureSemantics();
          try {
            await fixture.open(tester);
            final viewport = tester.getRect(_viewport);
            _inside(viewport, Offset.zero & size);
            await _reveal(tester, _text(labels.assetsRecordAdd));
            _fullLabel(tester, labels.assetsRecordAdd);
            for (final label in [
              labels.assetsRecordTypeService,
              labels.assetsRecordTypeFuel,
              labels.assetsRecordTypeCharge,
              labels.assetsRecordTypeInsurance,
              labels.assetsRecordTypeTax,
              labels.assetsRecordTypeRepair,
              labels.assetsRecordTypeInspection,
              labels.assetsRecordTypeOther,
            ]) {
              await _reveal(tester, _chip(label));
              _fullLabel(tester, label);
            }
            await _charge(tester, labels);
            for (final (control, label) in [
              (
                _date(labels.assetsRecordFieldDate),
                labels.assetsRecordFieldDate,
              ),
              (
                _field(labels.assetsRecordFieldAmount),
                labels.assetsRecordFieldAmount,
              ),
              (_finance, labels.assetsRecordFinanceToggle),
              (
                _field(labels.assetsRecordFieldOdometer),
                labels.assetsRecordFieldOdometer,
              ),
              (
                _field(labels.assetsRecordFieldEnergy),
                labels.assetsRecordFieldEnergy,
              ),
              (
                _field(labels.assetsRecordFieldNote),
                labels.assetsRecordFieldNote,
              ),
              (_button(labels.assetsSave), labels.assetsSave),
            ]) {
              // Floating decoration labels intentionally ignore pointer hits;
              // require hits on their real control, full glyphs on the label.
              await _reveal(tester, control);
              _fullLabel(tester, label);
            }
            final state = _scrollState(tester);
            if (size.height == 300 || scale == 2) {
              expect(state.position.maxScrollExtent, greaterThan(0));
              expect(state.position.pixels, greaterThan(0));
            }
            expect(tester.widget<SwitchListTile>(_finance).onChanged, isNull);
            expect(tester.widget<SwitchListTile>(_finance).value, isFalse);
            await _cancel(tester, fixture);
          } finally {
            semantics.dispose();
          }
        });
      }
    }

    testWidgets('record sheet same state scale and keyboard $language', (
      tester,
    ) async {
      final fixture = await _Fixture.mount(tester, language: language);
      final labels = fixture.labels(tester);
      await fixture.open(tester);
      final element = tester.element(_sheet);
      await _charge(tester, labels);
      await _enter(tester, labels.assetsRecordFieldAmount, '120,50');
      await _enter(tester, labels.assetsRecordFieldOdometer, '51001,5');
      await _enter(tester, labels.assetsRecordFieldEnergy, '7,25');
      await _enter(tester, labels.assetsRecordFieldNote, '  İstanbul şarjı  ');
      final noteController = tester
          .widget<TextField>(_field(labels.assetsRecordFieldNote))
          .controller;
      for (final (scale, keyboard) in [(2.0, 300.0), (1.0, 0.0)]) {
        fixture.media.value = fixture.media.value.copyWith(
          textScaler: TextScaler.linear(scale),
          viewInsets: EdgeInsets.only(bottom: keyboard),
        );
        await tester.pumpAndSettle();
        expect(tester.element(_sheet), same(element));
        expect(
          tester
              .widget<TextField>(_field(labels.assetsRecordFieldNote))
              .controller,
          same(noteController),
        );
        expect(noteController!.text, '  İstanbul şarjı  ');
        expect(
          tester
              .widget<TextField>(_field(labels.assetsRecordFieldAmount))
              .controller!
              .text,
          '120,50',
        );
        expect(
          tester
              .widget<TextField>(_field(labels.assetsRecordFieldOdometer))
              .controller!
              .text,
          '51001,5',
        );
        expect(
          tester
              .widget<TextField>(_field(labels.assetsRecordFieldEnergy))
              .controller!
              .text,
          '7,25',
        );
        expect(
          tester
              .widget<ChoiceChip>(_chip(labels.assetsRecordTypeCharge))
              .selected,
          isTrue,
        );
        expect(tester.widget<SwitchListTile>(_finance).value, isTrue);
        await _reveal(tester, _field(labels.assetsRecordFieldNote));
        await tester.showKeyboard(_field(labels.assetsRecordFieldNote));
        await tester.pump();
        expect(
          tester
              .widget<EditableText>(
                find.descendant(
                  of: _field(labels.assetsRecordFieldNote),
                  matching: find.byType(EditableText),
                ),
              )
              .focusNode
              .hasFocus,
          isTrue,
        );
        await _reveal(tester, _button(labels.assetsSave));
        expect(
          tester.getRect(_button(labels.assetsSave)).bottom,
          lessThanOrEqualTo(800 - keyboard - 20 + .1),
        );
        expect(
          tester.getRect(_viewport).bottom,
          closeTo(800 - keyboard - 20, .1),
        );
        final semantics = tester.ensureSemantics();
        try {
          await tester.pump();
          _fullLabel(tester, labels.assetsSave);
        } finally {
          semantics.dispose();
        }
        expect(tester.takeException(), isNull);
      }
      tester.testTextInput.hide();
      await tester.pump();
      await _cancel(tester, fixture);
    });

    testWidgets('record sheet respects top and side safe area $language', (
      tester,
    ) async {
      const size = Size(390, 800);
      const safe = EdgeInsets.only(top: 44, left: 24, right: 24);
      final fixture = await _Fixture.mount(
        tester,
        language: language,
        size: size,
        scale: 2,
        insets: safe,
      );
      final labels = fixture.labels(tester);
      await fixture.open(tester);
      final viewport = tester.getRect(_viewport);
      _inside(viewport, const Rect.fromLTRB(24, 44, 366, 800));
      expect(viewport.left, closeTo(44, .1));
      expect(viewport.right, closeTo(346, .1));
      final semantics = tester.ensureSemantics();
      try {
        await tester.pump();
        await _reveal(tester, _text(labels.assetsRecordAdd));
        _fullLabel(tester, labels.assetsRecordAdd);
        await _reveal(tester, _button(labels.assetsSave));
        _fullLabel(tester, labels.assetsSave);
      } finally {
        semantics.dispose();
      }
      await _cancel(tester, fixture);
    });

    testWidgets('record sheet public date and persisted charge Save $language', (
      tester,
    ) async {
      // Vehicle's separate large-scale header failure remains covered below.
      // Exercise its real mileage write at the currently usable normal scale.
      final fixture = await _Fixture.mount(
        tester,
        language: language,
        kind: 'vehicle',
      );
      final labels = fixture.labels(tester);
      await fixture.open(tester);
      await _reveal(tester, _date(labels.assetsRecordFieldDate));
      final before = DateTime.now();
      final chosen = DateTime(
        before.year,
        before.month,
        before.day == 1 ? 2 : 1,
      );
      await tester.tap(_date(labels.assetsRecordFieldDate));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(
        find
            .descendant(
              of: find.byType(CalendarDatePicker),
              matching: find.text('${chosen.day}'),
            )
            .first,
      );
      final material = MaterialLocalizations.of(
        tester.element(find.byType(DatePickerDialog)),
      );
      await tester.tap(find.widgetWithText(TextButton, material.okButtonLabel));
      await tester.pumpAndSettle();
      expect(_text(_iso(chosen)), findsOneWidget);
      await _charge(tester, labels);
      await _enter(tester, labels.assetsRecordFieldAmount, '120,50');
      expect(tester.widget<SwitchListTile>(_finance).value, isTrue);
      await _enter(tester, labels.assetsRecordFieldOdometer, '51001,5');
      await _enter(tester, labels.assetsRecordFieldEnergy, '7,25');
      await _enter(tester, labels.assetsRecordFieldNote, '  İstanbul şarjı  ');
      await _save(tester, labels);
      // Fresh repository instance, same isolated database; not a disk relaunch.
      final reopenedRepo = AssetsRepository(fixture.db);
      final records = await reopenedRepo.getRecords(fixture.id);
      expect(records, hasLength(1));
      final record = records.single;
      expect(
        record.id,
        matches(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      );
      expect(record.assetId, fixture.id);
      expect(record.type, 'charge');
      expect(record.date, _iso(chosen));
      expect(record.amount, 120.5);
      expect(record.odometerKm, 51001.5);
      expect(record.energyKwh, 7.25);
      expect(record.note, 'İstanbul şarjı');
      expect(record.financeTxId, 'r60-fixture-finance-1');
      expect((await reopenedRepo.getAsset(fixture.id))!.mileageKm, 51001.5);
      expect(fixture.expenses, hasLength(1));
      expect(fixture.expenses.single.amount, 120.5);
      expect(fixture.expenses.single.category, labels.assetsKindVehicle);
      expect(fixture.expenses.single.note, '${_Fixture.name} — charge');
      expect(_iso(fixture.expenses.single.date), _iso(chosen));
      expect(fixture.links, [(record.id, record.financeTxId)]);
      fixture.router.pop();
      await tester.pumpAndSettle();
      fixture.router.push('/assets/${fixture.id}');
      await tester.pumpAndSettle();
      expect(await reopenedRepo.getRecords(fixture.id), hasLength(1));
      expect(find.byType(AssetDetailScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'record sheet finance off writes only fixture record $language',
      (tester) async {
        final fixture = await _Fixture.mount(
          tester,
          language: language,
          scale: 2,
        );
        final labels = fixture.labels(tester);
        await fixture.open(tester);
        await _enter(tester, labels.assetsRecordFieldAmount, '99,5');
        await _reveal(tester, _finance);
        expect(tester.widget<SwitchListTile>(_finance).value, isTrue);
        await tester.tap(_finance);
        await tester.pumpAndSettle();
        expect(tester.widget<SwitchListTile>(_finance).value, isFalse);
        await _save(tester, labels);
        final record = (await fixture.repo.getRecords(fixture.id)).single;
        expect(record.amount, 99.5);
        expect(record.type, 'service');
        expect(record.financeTxId, isNull);
        expect(record.energyKwh, isNull);
        expect(fixture.expenses, isEmpty);
        expect(fixture.links, isEmpty);
      },
    );

    testWidgets(
      'record sheet invalid and zero amount keep existing policy $language',
      (tester) async {
        final fixture = await _Fixture.mount(tester, language: language);
        final labels = fixture.labels(tester);
        for (final (input, expected) in [('invalid', null), ('0', 0.0)]) {
          await fixture.open(tester);
          await _enter(tester, labels.assetsRecordFieldAmount, input);
          expect(tester.widget<SwitchListTile>(_finance).value, isFalse);
          expect(tester.widget<SwitchListTile>(_finance).onChanged, isNull);
          await _save(tester, labels);
          expect(
            (await fixture.repo.getRecords(
              fixture.id,
            )).where((record) => record.amount == expected),
            hasLength(1),
          );
        }
        expect(await fixture.repo.getRecords(fixture.id), hasLength(2));
        expect(fixture.expenses, isEmpty);
        expect(fixture.links, isEmpty);
      },
    );

    testWidgets('record sheet edited draft cancel has no writes $language', (
      tester,
    ) async {
      final fixture = await _Fixture.mount(
        tester,
        language: language,
        scale: 2,
      );
      final labels = fixture.labels(tester);
      await fixture.open(tester);
      await _charge(tester, labels);
      await _enter(tester, labels.assetsRecordFieldAmount, '120,50');
      await _enter(tester, labels.assetsRecordFieldOdometer, '51001,5');
      await _enter(tester, labels.assetsRecordFieldEnergy, '7,25');
      await _enter(tester, labels.assetsRecordFieldNote, 'İptal edilen taslak');
      await _cancel(tester, fixture);
    });
  }

  testWidgets(
    'record sheet compact layout keeps intrinsic height and 20px padding',
    (tester) async {
      final fixture = await _Fixture.mount(tester, size: const Size(390, 1600));
      final labels = fixture.labels(tester);
      await fixture.open(tester);
      final viewport = tester.getRect(_viewport);
      final column = find
          .descendant(of: _viewport, matching: find.byType(Column))
          .first;
      final content = tester.getRect(column);
      final sheet = tester.getRect(_sheet);
      expect(_scrollState(tester).position.maxScrollExtent, 0);
      expect(viewport.height, closeTo(content.height, .1));
      expect(sheet.height, closeTo(content.height + 40, .1));
      expect(viewport.left, closeTo(20, .1));
      expect(viewport.right, closeTo(370, .1));
      expect(viewport.top, closeTo(sheet.top + 20, .1));
      expect(viewport.bottom, closeTo(sheet.bottom - 20, .1));
      expect(tester.widget<Column>(column).mainAxisSize, MainAxisSize.min);
      expect(
        tester.widget<Column>(column).crossAxisAlignment,
        CrossAxisAlignment.stretch,
      );
      expect(
        tester.widget<Text>(_text(labels.assetsRecordAdd)).style!.fontSize,
        20,
      );
      expect(
        tester.getRect(_text(labels.assetsRecordAdd)).top,
        closeTo(viewport.top, .1),
      );
      await _cancel(tester, fixture);
    },
  );

  for (final beforeFrame in [false, true]) {
    testWidgets(
      'record sheet duplicate Save negative beforeFrame=$beforeFrame',
      (tester) async {
        final gate = Completer<void>();
        final fixture = await _Fixture.mount(
          tester,
          size: const Size(390, 1600),
          expenseGate: gate,
        );
        final labels = fixture.labels(tester);
        await fixture.open(tester);
        await _enter(tester, labels.assetsRecordFieldAmount, '42');
        final save = _button(labels.assetsSave);
        await _reveal(tester, save);
        try {
          await tester.tap(save);
          if (!beforeFrame) await tester.pump();
          // A second real gesture, never a direct invocation of onPressed.
          await tester.tap(save);
          await tester.pumpAndSettle();
          expect(tester.widget<LifeButton>(save).onPressed, isNull);
          expect(
            await fixture.repo.getRecords(fixture.id),
            hasLength(1),
            reason: 'One in-flight public Save must create only one record',
          );
          expect(fixture.expenses, hasLength(1));
          expect(fixture.links, isEmpty);
        } finally {
          gate.complete();
          await tester.pumpAndSettle();
        }
        expect(_sheet, findsNothing);
        expect(fixture.links, hasLength(1));
        expect(await fixture.repo.getRecords(fixture.id), hasLength(1));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
