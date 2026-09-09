import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/categories/category_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

Finder get _screen => find.byType(CategoryDetailScreen);
Finder get _dialog => find.byType(AlertDialog);
Finder _text(String text) =>
    find.descendant(of: _dialog, matching: find.text(text));
Finder _field(String label) => find.descendant(
  of: _dialog,
  matching: find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.labelText == label,
  ),
);
String _iso(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

Future<void> _loadSdkRoboto() async {
  final configured = Platform.environment['FLUTTER_ROOT'];
  Directory? sdk;
  if (configured != null && configured.isNotEmpty) {
    sdk = Directory(configured);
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
    throw StateError('Cannot resolve actual Flutter SDK fonts');
  }
  final loader = FontLoader('Roboto');
  for (final name in [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
  ]) {
    final font = File('${sdk.path}/bin/cache/artifacts/material_fonts/$name');
    if (!font.existsSync()) throw StateError('Missing SDK font: $name');
    loader.addFont(font.readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
  debugPrint('R68: actual SDK Roboto fonts; widget, not native/iOS acceptance');
}

class _Fixture {
  _Fixture(this.id, this.otherId, this.type, this.container, this.media)
    : protected = _protected(id);
  final String id;
  final String otherId;
  final CategoryValueType type;
  final ProviderContainer container;
  final ValueNotifier<MediaQueryData> media;
  final String protected;

  static String _protected(String id) => jsonEncode([
    HiveService.readTrackers(),
    HiveService.readTrackerPlans(),
    HiveService.readTrackerEntries()
        .where((entry) => entry['trackerId'] != id)
        .toList(),
  ]);

  static Future<_Fixture> mount(
    WidgetTester tester, {
    required String language,
    required CategoryValueType type,
    Size size = const Size(320, 800),
    double scale = 2,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final ids = (await tester.runAsync(() async {
      expect(SyncService.isEnabled, isFalse);
      final id = await CategoryWriter.createCategory(
        title: 'R68 ${type.name} category',
        unit: type == CategoryValueType.boolean ? 'count' : 'unit',
        valueType: type,
        scaleMin: type == CategoryValueType.scale ? 2 : null,
        scaleMax: type == CategoryValueType.scale ? 8 : null,
      );
      final otherId = await CategoryWriter.createCategory(
        title: 'Protected category',
        unit: 'count',
      );
      await TrackerEntryWriter.addEntry(
        trackerId: otherId,
        occurredAt: DateTime(2026, 9, 1),
        valueBool: true,
        note: 'Protected entry',
      );
      await CategoryPlanWriter.upsertPlan(
        categoryId: id,
        cadence: PlanCadence.weekly,
        title: 'Protected plan',
      );
      return [id, otherId];
    }))!;
    final container = ProviderContainer();
    final media = ValueNotifier(
      MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
    );
    final fixture = _Fixture(ids.first, ids.last, type, container, media);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      media.dispose();
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => ValueListenableBuilder<MediaQueryData>(
            valueListenable: media,
            builder: (_, value, _) => MediaQuery(data: value, child: child!),
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => CategoryDetailScreen(categoryId: ids.first),
                  ),
                ),
                child: const Text('Open stored category'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open stored category'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_screen, findsOneWidget);
    return fixture;
  }

  AppLocalizations labels(WidgetTester tester) =>
      AppLocalizations.of(tester.element(_screen))!;
  List<Map<String, dynamic>> get entries => HiveService.readTrackerEntries()
      .where((entry) => entry['trackerId'] == id)
      .toList();
  void expectProtected() {
    expect(_protected(id), protected);
    expect(SyncService.isEnabled, isFalse);
  }

  Future<void> openEntry(WidgetTester tester) async {
    // The dialog Future continuation owns the later Hive write. Start the
    // public Add callback in the real IO zone, not only its eventual Save tap.
    await tester.runAsync(() => tester.tap(find.byIcon(Icons.add)));
    await tester.pumpAndSettle();
    expect(_text(labels(tester).categoriesNewEntry), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  Future<void> mediaChange(
    WidgetTester tester,
    Size size,
    double scale,
    double keyboard,
  ) async {
    tester.view.physicalSize = size;
    media.value = MediaQueryData(
      size: size,
      textScaler: TextScaler.linear(scale),
      viewInsets: EdgeInsets.only(bottom: keyboard),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      180,
      scrollable: find
          .descendant(
            of: find.descendant(of: _screen, matching: find.byType(ListView)),
            matching: find.byType(Scrollable),
          )
          .first,
      maxScrolls: 30,
    );
  }
  expect(finder, findsOneWidget);
  await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
  await tester.pumpAndSettle();
  expect(finder.hitTestable(), findsOneWidget);
}

void _inside(Rect item, Rect viewport) {
  expect(item.left, greaterThanOrEqualTo(viewport.left - .1));
  expect(item.top, greaterThanOrEqualTo(viewport.top - .1));
  expect(item.right, lessThanOrEqualTo(viewport.right + .1));
  expect(item.bottom, lessThanOrEqualTo(viewport.bottom + .1));
}

void _fullText(WidgetTester tester, Finder finder, String text, double scale) {
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  expect(paragraph.text.toPlainText(), text);
  expect(paragraph.textScaler.scale(17), closeTo(17 * scale, .001));
  expect(paragraph.didExceedMaxLines, isFalse);
  final painter =
      TextPainter(
        text: paragraph.text,
        textDirection: paragraph.textDirection,
        textAlign: paragraph.textAlign,
        textScaler: paragraph.textScaler,
        locale: paragraph.locale,
        strutStyle: paragraph.strutStyle,
        textWidthBasis: paragraph.textWidthBasis,
        textHeightBehavior: paragraph.textHeightBehavior,
      )..layout(
        minWidth: paragraph.constraints.minWidth,
        maxWidth: paragraph.constraints.maxWidth,
      );
  try {
    expect(paragraph.size.height + .1, greaterThanOrEqualTo(painter.height));
    for (final line in painter.computeLineMetrics()) {
      expect(line.width, lessThanOrEqualTo(paragraph.size.width + .1));
    }
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: text.length),
    );
    expect(boxes, isNotEmpty);
    RenderObject child = paragraph;
    var parent = child.parent;
    while (parent != null) {
      final clip = parent.describeApproximatePaintClip(child);
      if (clip != null) {
        for (final box in boxes) {
          _inside(
            MatrixUtils.transformRect(
              paragraph.getTransformTo(parent),
              box.toRect(),
            ),
            clip,
          );
        }
      }
      child = parent;
      parent = child.parent;
    }
  } finally {
    painter.dispose();
  }
  final semantics = tester.ensureSemantics();
  try {
    expect(
      tester.getSemantics(finder).getSemanticsData().label,
      contains(text),
    );
  } finally {
    semantics.dispose();
  }
}

Future<void> _actions(WidgetTester tester, _Fixture fixture) async {
  final labels = fixture.labels(tester);
  final visible = Rect.fromLTWH(
    0,
    0,
    fixture.media.value.size.width,
    fixture.media.value.size.height - fixture.media.value.viewInsets.bottom,
  );
  for (final label in [labels.categoriesCancel, labels.categoriesSave]) {
    final text = _text(label);
    final button = find
        .ancestor(
          of: text,
          matching: find.byWidgetPredicate(
            (widget) => widget is ButtonStyleButton,
          ),
        )
        .first;
    expect(button.hitTestable(), findsOneWidget);
    _inside(tester.getRect(button), visible);
    _fullText(tester, text, label, fixture.media.value.textScaler.scale(1));
  }
  expect(tester.takeException(), isNull);
}

Future<void> _enter(WidgetTester tester, Finder field, String value) async {
  await _reveal(tester, field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
  final label = tester.widget<TextField>(field).decoration!.labelText!;
  _fullText(
    tester,
    find.descendant(of: field, matching: find.text(label)),
    label,
    MediaQuery.textScalerOf(tester.element(field)).scale(1),
  );
  final editable = find.descendant(
    of: field,
    matching: find.byType(EditableText),
  );
  final state = tester.state<EditableTextState>(editable);
  expect(state.widget.controller.text, value);
  final caret = state.renderEditable
      .getLocalRectForCaret(TextPosition(offset: value.length))
      .shift(state.renderEditable.localToGlobal(Offset.zero));
  _inside(caret, tester.getRect(editable).inflate(2));
  final semantics = tester.ensureSemantics();
  try {
    await tester.pump();
    expect(tester.getSemantics(editable).getSemanticsData().value, value);
  } finally {
    semantics.dispose();
  }
  tester.testTextInput.hide();
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

Future<void> _pickDate(
  WidgetTester tester,
  _Fixture fixture,
  DateTime date, {
  required bool cancelFirst,
}) async {
  final labels = fixture.labels(tester);
  final button = _text(labels.categoriesPickDate);
  final previous = jsonEncode(fixture.entries);
  await _reveal(tester, button);
  _fullText(
    tester,
    button,
    labels.categoriesPickDate,
    fixture.media.value.textScaler.scale(1),
  );
  if (cancelFirst) {
    await tester.tap(button);
    await tester.pumpAndSettle();
    final picker = find.byType(DatePickerDialog);
    expect(picker, findsOneWidget);
    final material = MaterialLocalizations.of(tester.element(picker));
    await tester.tap(
      find.descendant(
        of: picker,
        matching: find.text(material.cancelButtonLabel),
      ),
    );
    await tester.pumpAndSettle();
    expect(picker, findsNothing);
    expect(jsonEncode(fixture.entries), previous);
  }
  await _reveal(tester, button);
  await tester.tap(button);
  await tester.pumpAndSettle();
  final picker = find.byType(DatePickerDialog);
  final material = MaterialLocalizations.of(tester.element(picker));
  await tester.tap(
    find.descendant(
      of: picker,
      matching: find.byTooltip(material.inputDateModeButtonLabel),
    ),
  );
  await tester.pumpAndSettle();
  await tester.enterText(
    find.descendant(of: picker, matching: find.byType(TextFormField)),
    material.formatCompactDate(date),
  );
  await tester.tap(
    find.descendant(of: picker, matching: find.text(material.okButtonLabel)),
  );
  await tester.pumpAndSettle();
  expect(picker, findsNothing);
  await _reveal(tester, _text(_iso(date)));
  _fullText(
    tester,
    _text(_iso(date)),
    _iso(date),
    fixture.media.value.textScaler.scale(1),
  );
  expect(jsonEncode(fixture.entries), previous);
  expect(tester.takeException(), isNull);
}

Future<void> _fill(
  WidgetTester tester,
  _Fixture fixture,
  DateTime date, {
  required bool cancelDateFirst,
}) async {
  final labels = fixture.labels(tester);
  await _reveal(tester, _text(labels.categoriesNewEntry));
  _fullText(
    tester,
    _text(labels.categoriesNewEntry),
    labels.categoriesNewEntry,
    fixture.media.value.textScaler.scale(1),
  );
  await _pickDate(tester, fixture, date, cancelFirst: cancelDateFirst);
  switch (fixture.type) {
    case CategoryValueType.boolean:
      final toggle = find.descendant(
        of: _dialog,
        matching: find.byType(SwitchListTile),
      );
      await _reveal(tester, toggle);
      _fullText(
        tester,
        _text(labels.categoriesCompleted),
        labels.categoriesCompleted,
        fixture.media.value.textScaler.scale(1),
      );
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
    case CategoryValueType.numeric:
      await _enter(
        tester,
        _field(labels.categoriesValueWithUnit('unit')),
        '12,5',
      );
    case CategoryValueType.text:
      await _enter(
        tester,
        _field(labels.categoriesTypeText),
        '  R68 focus text  ',
      );
    case CategoryValueType.scale:
      final slider = find.descendant(
        of: _dialog,
        matching: find.byType(Slider),
      );
      await _reveal(tester, slider);
      _fullText(
        tester,
        _text(labels.categoriesValueWithUnit('unit')),
        labels.categoriesValueWithUnit('unit'),
        fixture.media.value.textScaler.scale(1),
      );
      expect(tester.widget<Slider>(slider).min, 2);
      expect(tester.widget<Slider>(slider).max, 8);
      await tester.tap(slider);
      await tester.pumpAndSettle();
      expect(tester.widget<Slider>(slider).value, closeTo(5, .01));
  }
  await _enter(tester, _field(labels.categoriesFieldNote), 'R68 note sentinel');
  await _enter(
    tester,
    _field(labels.categoriesFieldSource),
    'R68 source sentinel',
  );
  await _actions(tester, fixture);
}

Future<void> _cancel(WidgetTester tester, _Fixture fixture) async {
  await tester.tap(_text(fixture.labels(tester).categoriesCancel));
  await tester.pumpAndSettle();
  expect(_dialog, findsNothing);
  fixture.expectProtected();
  expect(tester.takeException(), isNull);
}

Future<void> _save(WidgetTester tester, _Fixture fixture) async {
  final save = _text(fixture.labels(tester).categoriesSave);
  expect(save.hitTestable(), findsOneWidget);
  final refresh = fixture.container.read(appRefreshProvider);
  await tester.runAsync(() async {
    await tester.tap(save);
    for (
      var i = 0;
      i < 100 && fixture.container.read(appRefreshProvider) == refresh;
      i++
    ) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  });
  await tester.pumpAndSettle();
  expect(fixture.container.read(appRefreshProvider), greaterThan(refresh));
  expect(_dialog, findsNothing);
  expect(fixture.entries, hasLength(1));
  fixture.expectProtected();
  expect(tester.takeException(), isNull);
}

Future<void> _readSaved(
  WidgetTester tester,
  _Fixture fixture,
  DateTime date,
) async {
  final raw = fixture.entries.single;
  final saved = TrackerEntry.fromMap(raw);
  expect(saved.id, isNotEmpty);
  expect(saved.trackerId, fixture.id);
  expect(saved.entryDate, DateTime(date.year, date.month, date.day));
  expect(saved.isDeleted, isFalse);
  expect(saved.createdAtEpochMs, greaterThan(0));
  expect(saved.note, 'R68 note sentinel');
  expect(saved.meta, {'source': 'R68 source sentinel'});
  switch (fixture.type) {
    case CategoryValueType.boolean:
      expect(saved.valueBool, isTrue);
    case CategoryValueType.numeric:
      expect(saved.valueNum, 12.5);
    case CategoryValueType.text:
      expect(saved.valueText, 'R68 focus text');
    case CategoryValueType.scale:
      expect(saved.valueNum, closeTo(5, .01));
  }
  final edit = find.descendant(of: _screen, matching: find.byIcon(Icons.edit));
  await _reveal(tester, edit);
  await tester.runAsync(() => tester.tap(edit));
  await tester.pumpAndSettle();
  final labels = fixture.labels(tester);
  expect(_text(labels.categoriesEditEntry), findsOneWidget);
  expect(_text(_iso(date)), findsOneWidget);
  expect(
    tester
        .widget<TextField>(_field(labels.categoriesFieldNote))
        .controller!
        .text,
    saved.note,
  );
  expect(
    tester
        .widget<TextField>(_field(labels.categoriesFieldSource))
        .controller!
        .text,
    'R68 source sentinel',
  );
  switch (fixture.type) {
    case CategoryValueType.boolean:
      expect(
        tester
            .widget<SwitchListTile>(
              find.descendant(
                of: _dialog,
                matching: find.byType(SwitchListTile),
              ),
            )
            .value,
        isTrue,
      );
    case CategoryValueType.numeric:
      expect(
        tester
            .widget<TextField>(_field(labels.categoriesValueWithUnit('unit')))
            .controller!
            .text,
        '12.5',
      );
    case CategoryValueType.text:
      expect(
        tester
            .widget<TextField>(_field(labels.categoriesTypeText))
            .controller!
            .text,
        'R68 focus text',
      );
    case CategoryValueType.scale:
      expect(
        tester
            .widget<Slider>(
              find.descendant(of: _dialog, matching: find.byType(Slider)),
            )
            .value,
        closeTo(5, .01),
      );
  }
  final bytes = jsonEncode(raw);
  await _cancel(tester, fixture);
  expect(jsonEncode(fixture.entries.single), bytes);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadSdkRoboto);
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('lifeos_r68_entry_');
    await HiveService.initForTesting(directory.path);
    expect(SyncService.isEnabled, isFalse);
  });
  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });
  for (final language in ['en', 'tr']) {
    for (final type in CategoryValueType.values) {
      testWidgets('$language $type public entry cancel save and reopen', (
        tester,
      ) async {
        final fixture = await _Fixture.mount(
          tester,
          language: language,
          type: type,
        );
        final date = DateTime.now().subtract(const Duration(days: 1));
        final before = jsonEncode(HiveService.readTrackerEntries());
        await fixture.openEntry(tester);
        await _fill(tester, fixture, date, cancelDateFirst: true);
        await _cancel(tester, fixture);
        expect(jsonEncode(HiveService.readTrackerEntries()), before);
        await fixture.openEntry(tester);
        await _fill(tester, fixture, date, cancelDateFirst: false);
        await _save(tester, fixture);
        await _readSaved(tester, fixture, date);
      });
    }
    testWidgets('$language same entry draft survives keyboard and viewport', (
      tester,
    ) async {
      final fixture = await _Fixture.mount(
        tester,
        language: language,
        type: CategoryValueType.numeric,
        size: const Size(390, 800),
      );
      final date = DateTime.now().subtract(const Duration(days: 1));
      await fixture.openEntry(tester);
      await _fill(tester, fixture, date, cancelDateFirst: false);
      final labels = fixture.labels(tester);
      final screenState = tester.state(_screen);
      final fields = [
        _field(labels.categoriesValueWithUnit('unit')),
        _field(labels.categoriesFieldNote),
        _field(labels.categoriesFieldSource),
      ];
      final controllers = fields
          .map((field) => tester.widget<TextField>(field).controller!)
          .toList();
      final drafts = controllers.map((controller) => controller.value).toList();
      final stateful = find
          .ancestor(of: _dialog, matching: find.byType(StatefulBuilder))
          .first;
      final dialogState = tester.state(stateful);
      for (final view in [
        (const Size(390, 800), 2.0, 300.0),
        (const Size(800, 300), 1.0, 0.0),
        (const Size(390, 800), 2.0, 0.0),
      ]) {
        await fixture.mediaChange(tester, view.$1, view.$2, view.$3);
        expect(tester.state(_screen), same(screenState));
        expect(tester.state(stateful), same(dialogState));
        for (var i = 0; i < controllers.length; i++) {
          expect(
            tester.widget<TextField>(fields[i]).controller,
            same(controllers[i]),
          );
          expect(controllers[i].value, drafts[i]);
        }
        await _reveal(tester, _text(_iso(date)));
        _fullText(tester, _text(_iso(date)), _iso(date), view.$2);
        await _reveal(tester, _field(labels.categoriesFieldSource));
        await _actions(tester, fixture);
        fixture.expectProtected();
      }
      if (language == 'en') {
        await _cancel(tester, fixture);
        expect(fixture.entries, isEmpty);
      } else {
        await _save(tester, fixture);
        await _readSaved(tester, fixture, date);
      }
    });
    testWidgets('$language normal date row keeps leading trailing alignment', (
      tester,
    ) async {
      final fixture = await _Fixture.mount(
        tester,
        language: language,
        type: CategoryValueType.numeric,
        size: const Size(390, 800),
        scale: 1,
      );
      await fixture.openEntry(tester);
      final date = _text(_iso(DateTime.now()));
      final label = _text(fixture.labels(tester).categoriesPickDate);
      await _reveal(tester, date);
      final button = find
          .ancestor(of: label, matching: find.byType(TextButton))
          .first;
      // Observable alignment, independent of the proposed Wrap widget type.
      final content = tester.widget<AlertDialog>(_dialog).content!;
      final contentRect = tester.getRect(find.byWidget(content));
      expect(tester.getRect(date).left, closeTo(contentRect.left, .1));
      expect(tester.getRect(button).right, closeTo(contentRect.right, .1));
      expect(
        tester.getRect(date).center.dy,
        closeTo(tester.getRect(button).center.dy, .1),
      );
      _fullText(tester, date, _iso(DateTime.now()), 1);
      _fullText(tester, label, fixture.labels(tester).categoriesPickDate, 1);
      await _actions(tester, fixture);
      await _cancel(tester, fixture);
      expect(fixture.entries, isEmpty);
    });
  }
}
