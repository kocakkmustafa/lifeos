import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/categories/category_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/tokens.dart';

const _colors = {
  'Default': '#5B8DEF',
  'Blue': '#2D9CDB',
  'Green': '#4CAF50',
  'Orange': '#FF8C42',
  'Purple': '#9B51E0',
  'Red': '#EB5757',
  'Teal': '#2D9C8C',
};
const _icons = {
  'Category': Icons.category,
  'Fitness': Icons.fitness_center,
  'Food': Icons.restaurant,
  'Finance': Icons.account_balance_wallet,
  'Health': Icons.favorite,
  'Star': Icons.star,
};
// Expected visible copy is independent of the production localization helper.
const _turkishOptionLabels = {
  'Default': 'Varsayılan',
  'Blue': 'Mavi',
  'Green': 'Yeşil',
  'Orange': 'Turuncu',
  'Purple': 'Mor',
  'Red': 'Kırmızı',
  'Teal': 'Turkuaz',
  'Category': 'Kategori',
  'Fitness': 'Fitness',
  'Food': 'Yemek',
  'Finance': 'Finans',
  'Health': 'Sağlık',
  'Star': 'Yıldız',
};

String _optionLabel(String option, String language) =>
    language == 'tr' ? _turkishOptionLabels[option]! : option;

const _title = 'Original category sentinel';
const _unit = 'original-unit';

Finder get _screen => find.byType(CategoryDetailScreen);
Finder get _body =>
    find.descendant(of: _screen, matching: find.byType(ListView));
Finder _field(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is DropdownButtonFormField && widget.decoration.labelText == label,
);
Finder _textField(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);
Finder _button(Finder field) => find.descendant(
  of: field,
  matching: find.byWidgetPredicate((widget) => widget is DropdownButton),
);
Finder _expandedSemantics(Finder field) => find.descendant(
  of: field,
  matching: find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.expanded != null,
  ),
);

class _Fixture {
  _Fixture(
    this.id,
    this.otherId,
    this.container,
    this.before,
    this.protected,
    this.locale,
  );
  final String id;
  final String otherId;
  final ProviderContainer container;
  final Map<String, dynamic> before;
  final String protected;
  final ValueNotifier<Locale> locale;

  static Future<_Fixture> mount(
    WidgetTester tester, {
    required String language,
    required double width,
    required double scale,
    bool seedRecords = false,
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    expect(SyncService.isEnabled, isFalse);
    final ids = (await tester.runAsync(() async {
      final ids = [
        await CategoryWriter.createCategory(
          title: _title,
          unit: _unit,
          valueType: CategoryValueType.boolean,
        ),
        await CategoryWriter.createCategory(
          title: 'Protected category',
          unit: 'protected-unit',
          valueType: CategoryValueType.numeric,
        ),
      ];
      if (seedRecords) {
        // The detail view defaults to a rolling 30-day filter. A fixed date
        // eventually hides these records; sample today once for both categories.
        final fixtureNow = DateTime.now();
        final fixtureEntryDate = DateTime(
          fixtureNow.year,
          fixtureNow.month,
          fixtureNow.day,
        );
        for (final id in ids) {
          await CategoryEntryWriter.addEntryWithId(
            categoryId: id,
            date: fixtureEntryDate,
            value: 7,
            note: 'Protected entry',
          );
          await CategoryPlanWriter.upsertPlan(
            categoryId: id,
            cadence: PlanCadence.weekly,
            title: 'Protected plan',
            body: 'Unchanged plan body',
          );
        }
      }
      return ids;
    }))!;
    final container = ProviderContainer();
    final locale = ValueNotifier(Locale(language));
    final fixture = _Fixture(
      ids.first,
      ids.last,
      container,
      Map<String, dynamic>.from(HiveService.readTracker(ids.first)!),
      jsonEncode([
        HiveService.readTracker(ids.last),
        HiveService.readTrackerEntries(),
        HiveService.readTrackerPlans(),
      ]),
      locale,
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      locale.dispose();
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: ValueListenableBuilder<Locale>(
          valueListenable: locale,
          builder: (_, currentLocale, _) => MaterialApp(
            theme: buildAppTheme(),
            locale: currentLocale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (_, child) => MediaQuery(
              data: MediaQueryData(
                size: Size(width, 800),
                textScaler: TextScaler.linear(scale),
              ),
              child: child!,
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) =>
                          CategoryDetailScreen(categoryId: ids.first),
                    ),
                  ),
                  child: const Text('Open fixture category'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open fixture category'));
    await tester.pumpAndSettle();
    return fixture;
  }

  AppLocalizations labels(WidgetTester tester) =>
      AppLocalizations.of(tester.element(_screen))!;

  void expectProtected() {
    expect(
      jsonEncode([
        HiveService.readTracker(otherId),
        HiveService.readTrackerEntries(),
        HiveService.readTrackerPlans(),
      ]),
      protected,
    );
  }
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      180,
      scrollable: find
          .descendant(of: _body, matching: find.byType(Scrollable))
          .first,
      maxScrolls: 30,
    );
  }
  await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
  await tester.pumpAndSettle();
}

void _fullText(WidgetTester tester, Finder finder, String text, double scale) {
  expect(finder, findsOneWidget);
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  expect(paragraph.text.toPlainText(), text);
  expect(paragraph.textScaler.scale(17), closeTo(17 * scale, .001));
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
    'scale': scale,
    'style': paragraph.text.style.toString(),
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
      reason: reason,
    );
    // Only actual paint clips matter; nominal font bearings need not stay
    // inside the paragraph box. The selected/menu item is fully revealed,
    // so viewport clips are checked too (not silently excluded).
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
          expect(
            clip.inflate(.1).contains(glyph.topLeft),
            isTrue,
            reason: '$reason; clip=$clip glyph=$glyph',
          );
          expect(
            clip.inflate(.1).contains(glyph.bottomRight),
            isTrue,
            reason: '$reason; clip=$clip glyph=$glyph',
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
      expect(glyph.left, greaterThanOrEqualTo(-.1), reason: reason);
      expect(
        glyph.right,
        lessThanOrEqualTo(tester.view.physicalSize.width + .1),
        reason: reason,
      );
      expect(glyph.top, greaterThanOrEqualTo(-.1), reason: reason);
      expect(glyph.bottom, lessThanOrEqualTo(800.1), reason: reason);
    }
  } finally {
    painter.dispose();
  }
}

void _closedSemantics(
  WidgetTester tester,
  Finder field,
  String label,
  String selected,
) {
  final data = tester
      .getSemantics(_expandedSemantics(field))
      .getSemanticsData();
  expect(data.flagsCollection.isExpanded, Tristate.isFalse);
  expect('${data.label}\n${data.value}', contains(label));
  expect('${data.label}\n${data.value}', contains(selected));
  expect(data.hasAction(SemanticsAction.tap), isTrue);
}

Future<void> _select(
  WidgetTester tester,
  String fieldLabel,
  String itemLabel,
  double scale, {
  Object? expectedValue,
  Color? swatch,
  IconData? icon,
}) async {
  final field = _field(fieldLabel);
  await _reveal(tester, field);
  final button = tester.widget<DropdownButton>(_button(field));
  final values = button.items!.map((item) => item.value).toList();
  await tester.tap(field);
  await tester.pumpAndSettle();
  // The underlying control is excluded by the modal popup's semantics.
  // Its public Semantics property retains expanded state; the visible menu
  // is independently checked through its real semantics node below.
  expect(
    tester.widget<Semantics>(_expandedSemantics(field)).properties.expanded,
    isTrue,
  );
  final menu = find.byType(Scrollable).last;
  final itemText = find.descendant(of: menu, matching: find.text(itemLabel));
  await tester.scrollUntilVisible(
    itemText,
    80,
    scrollable: menu,
    maxScrolls: 30,
  );
  await Scrollable.ensureVisible(tester.element(itemText), alignment: .5);
  await tester.pumpAndSettle();
  _fullText(tester, itemText, itemLabel, scale);
  final menuItem = find
      .ancestor(
        of: itemText,
        matching: find.byWidgetPredicate(
          (widget) => widget is DropdownMenuItem,
        ),
      )
      .first;
  final actualItem = tester.widget<DropdownMenuItem>(menuItem);
  expect(values, contains(actualItem.value));
  if (expectedValue != null) expect(actualItem.value, expectedValue);
  final menuData = tester.getSemantics(itemText).getSemanticsData();
  expect('${menuData.label}\n${menuData.value}', contains(itemLabel));
  if (swatch != null) {
    final avatar = tester.widget<CircleAvatar>(
      find.descendant(of: menuItem, matching: find.byType(CircleAvatar)),
    );
    expect(avatar.backgroundColor, swatch);
    expect(avatar.radius, 8);
  }
  if (icon != null) {
    expect(
      find.descendant(of: menuItem, matching: find.byIcon(icon)),
      findsOneWidget,
    );
  }
  await tester.tap(itemText);
  await tester.pumpAndSettle();
  await _reveal(tester, field);
  expect(tester.state<FormFieldState>(field).value, actualItem.value);
  final selectedText = find.descendant(
    of: field,
    matching: find.text(itemLabel),
  );
  _fullText(tester, selectedText, itemLabel, scale);
  _closedSemantics(tester, field, fieldLabel, itemLabel);
  if (swatch != null) {
    expect(
      tester
          .widget<CircleAvatar>(
            find.descendant(of: field, matching: find.byType(CircleAvatar)),
          )
          .backgroundColor,
      swatch,
    );
  }
  if (icon != null) {
    expect(
      find.descendant(of: field, matching: find.byIcon(icon)),
      findsOneWidget,
    );
  }
  expect(tester.takeException(), isNull);
}

void _expectInkHost(WidgetTester tester, Finder tile) {
  Material? closest;
  tester.element(tile).visitAncestorElements((element) {
    if (element.widget is Material) {
      closest = element.widget as Material;
      return false;
    }
    if (element.widget case DecoratedBox(
      decoration: BoxDecoration(color: final color?),
    )) {
      expect(
        color.a,
        0,
        reason: 'Opaque decoration before the nearest ink Material',
      );
    }
    return true;
  });
  expect(closest, isNotNull);
  expect(closest!.type, MaterialType.transparency);
  expect(closest!.color, isNull);
  expect(closest!.elevation, 0);
  expect(closest!.clipBehavior, Clip.none);
}

Future<void> _recordTiles(WidgetTester tester, AppLocalizations labels) async {
  for (final record in {
    'Protected entry': labels.categoriesEditEntry,
    'Protected plan': labels.categoriesEditPlan,
  }.entries) {
    final text = find.text(record.key);
    await _reveal(tester, text);
    _fullText(tester, text, record.key, 1);
    final tile = find.ancestor(of: text, matching: find.byType(ListTile)).first;
    _expectInkHost(tester, tile);
    expect(tile.hitTestable(), findsOneWidget);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.text(record.value), findsOneWidget);
    expect(find.text(labels.categoriesCancel).hitTestable(), findsOneWidget);
    await tester.tap(find.text(labels.categoriesCancel));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  }
}

Future<void> _toggle(WidgetTester tester, String label) async {
  final tile = find.byType(SwitchListTile);
  await _reveal(tester, tile);
  _expectInkHost(tester, tile);
  final widget = tester.widget<SwitchListTile>(tile);
  expect(widget.contentPadding, EdgeInsets.zero);
  expect(widget.activeThumbColor, LifePalette.of(tester.element(tile)).accent);
  void semantics(bool value) {
    final data = tester.getSemantics(tile).getSemanticsData();
    expect(data.label, label);
    expect(
      data.flagsCollection.isToggled,
      value ? Tristate.isTrue : Tristate.isFalse,
    );
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(find.bySemanticsLabel(label), findsOneWidget);
  }

  expect(widget.value, isTrue);
  semantics(true);
  await tester.tap(find.descendant(of: tile, matching: find.text(label)));
  await tester.pumpAndSettle();
  expect(tester.widget<SwitchListTile>(tile).value, isFalse);
  semantics(false);
  await tester.tap(find.descendant(of: tile, matching: find.byType(Switch)));
  await tester.pumpAndSettle();
  expect(tester.widget<SwitchListTile>(tile).value, isTrue);
  semantics(true);
  expect(tester.takeException(), isNull);
}

Future<void> _withSemantics(
  WidgetTester tester,
  Future<void> Function() body,
) async {
  final semantics = tester.ensureSemantics();
  try {
    await body();
  } finally {
    // Flutter checks active handles before addTearDown callbacks run.
    semantics.dispose();
  }
}

void main() {
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('lifeos_r59_category_');
    await HiveService.initForTesting(directory.path);
    HiveService.debugBackupExportDirectory = directory.path;
    expect(SyncService.isEnabled, isFalse);
  });
  tearDown(() async {
    await Hive.close();
    HiveService.debugBackupExportDirectory = null;
    await directory.delete(recursive: true);
  });
  for (final language in ['en', 'tr']) {
    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets(
          '$language width$width scale$scale all selected labels and menus are complete',
          (tester) => _withSemantics(tester, () async {
            final fixture = await _Fixture.mount(
              tester,
              language: language,
              width: width,
              scale: scale,
            );
            final labels = fixture.labels(tester);
            final state = tester.state(_screen);
            final typeField = _field(labels.categoriesFieldType);
            await _reveal(tester, typeField);
            _fullText(
              tester,
              find.descendant(
                of: typeField,
                matching: find.text(labels.categoriesTypeBoolean),
              ),
              labels.categoriesTypeBoolean,
              scale,
            );
            expect(
              tester
                  .widget<DropdownButton>(_button(typeField))
                  .items!
                  .map((item) => item.value),
              [
                CategoryValueType.boolean,
                CategoryValueType.numeric,
                CategoryValueType.text,
                CategoryValueType.scale,
              ],
            );
            for (final option in {
              labels.categoriesTypeBoolean: CategoryValueType.boolean,
              labels.categoriesTypeNumeric: CategoryValueType.numeric,
              labels.categoriesTypeText: CategoryValueType.text,
              labels.categoriesTypeScale: CategoryValueType.scale,
            }.entries) {
              await _select(
                tester,
                labels.categoriesFieldType,
                option.key,
                scale,
                expectedValue: option.value,
              );
            }
            final colorField = _field(labels.categoriesFieldColor);
            await _reveal(tester, colorField);
            expect(
              tester
                  .widget<DropdownButton>(_button(colorField))
                  .items!
                  .map((item) => item.value),
              _colors.values,
            );
            for (final option in _colors.entries) {
              await _select(
                tester,
                labels.categoriesFieldColor,
                _optionLabel(option.key, language),
                scale,
                expectedValue: option.value,
                swatch: Color(
                  int.parse('FF${option.value.substring(1)}', radix: 16),
                ),
              );
            }
            final iconField = _field(labels.categoriesFieldIcon);
            await _reveal(tester, iconField);
            expect(
              tester.widget<DropdownButton>(_button(iconField)).items,
              hasLength(_icons.length),
            );
            for (final option in _icons.entries) {
              await _select(
                tester,
                labels.categoriesFieldIcon,
                _optionLabel(option.key, language),
                scale,
                icon: option.value,
              );
            }
            await _toggle(tester, labels.categoriesActive);
            expect(tester.state(_screen), same(state));
            expect(HiveService.readTracker(fixture.id), fixture.before);
            fixture.expectProtected();
            expect(tester.takeException(), isNull);
          }),
        );
      }
    }
    testWidgets(
      '$language switch has visible ink host and one real toggle semantic',
      (tester) => _withSemantics(tester, () async {
        final fixture = await _Fixture.mount(
          tester,
          language: language,
          width: 390,
          scale: 1,
        );
        final state = tester.state(_screen);
        await _toggle(tester, fixture.labels(tester).categoriesActive);
        expect(tester.state(_screen), same(state));
        expect(HiveService.readTracker(fixture.id), fixture.before);
      }),
    );
    testWidgets(
      '$language public save and reopen preserves selected data and neighboring records',
      (tester) => _withSemantics(tester, () async {
        final fixture = await _Fixture.mount(
          tester,
          language: language,
          width: 390,
          scale: 1,
          seedRecords: true,
        );
        final labels = fixture.labels(tester);
        await _recordTiles(tester, labels);
        fixture.expectProtected();
        await _select(
          tester,
          labels.categoriesFieldType,
          labels.categoriesTypeNumeric,
          1,
          expectedValue: CategoryValueType.numeric,
        );
        await _select(
          tester,
          labels.categoriesFieldColor,
          _optionLabel('Green', language),
          1,
          expectedValue: '#4CAF50',
          swatch: const Color(0xFF4CAF50),
        );
        await _select(
          tester,
          labels.categoriesFieldIcon,
          _optionLabel('Food', language),
          1,
          icon: Icons.restaurant,
        );
        await _toggle(tester, labels.categoriesActive);
        expect(HiveService.readTracker(fixture.id), fixture.before);
        fixture.expectProtected();
        final save = find.text(labels.categoriesSave);
        await _reveal(tester, save);
        await tester.runAsync(() async {
          await tester.tap(save);
          for (
            var i = 0;
            i < 100 &&
                fixture.container
                        .read(categoryByIdProvider(fixture.id))!
                        .valueType !=
                    CategoryValueType.numeric;
            i++
          ) {
            await Future<void>.delayed(const Duration(milliseconds: 10));
          }
        });
        await tester.pumpAndSettle();
        final stored = HiveService.readTracker(fixture.id)!;
        expect(stored['id'], fixture.id);
        expect(stored['title'], _title);
        expect(stored['unit'], _unit);
        expect(stored['valueType'], 'numeric');
        expect(stored['colorHex'], '#4CAF50');
        expect(stored['icon'], Icons.restaurant.codePoint.toString());
        expect(stored['isArchived'], isFalse);
        expect(stored['createdAtEpochMs'], fixture.before['createdAtEpochMs']);
        for (final key in fixture.before.keys.where(
          (key) => !{
            'valueType',
            'colorHex',
            'icon',
            'updatedAtEpochMs',
          }.contains(key),
        )) {
          expect(stored[key], fixture.before[key], reason: key);
        }
        fixture.expectProtected();
        await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open fixture category'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<TextField>(_textField(labels.categoriesFieldTitle))
              .controller!
              .text,
          _title,
        );
        expect(
          tester
              .widget<TextField>(_textField(labels.categoriesFieldUnit))
              .controller!
              .text,
          _unit,
        );
        for (final item in {
          labels.categoriesFieldType: labels.categoriesTypeNumeric,
          labels.categoriesFieldColor: _optionLabel('Green', language),
          labels.categoriesFieldIcon: _optionLabel('Food', language),
        }.entries) {
          final field = _field(item.key);
          await _reveal(tester, field);
          _fullText(
            tester,
            find.descendant(of: field, matching: find.text(item.value)),
            item.value,
            1,
          );
          _closedSemantics(tester, field, item.key, item.value);
        }
        expect(
          tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
          isTrue,
        );
        fixture.expectProtected();
        expect(tester.takeException(), isNull);
      }),
    );

    testWidgets(
      '$language runtime locale preserves open menus, dirty draft and saved values',
      (tester) => _withSemantics(tester, () async {
        const scale = 2.0;
        const draftTitle = 'Locale draft title';
        const draftUnit = 'draft-unit';
        final fixture = await _Fixture.mount(
          tester,
          language: language,
          width: 320,
          scale: scale,
          seedRecords: true,
        );
        var labels = fixture.labels(tester);
        final screenState = tester.state(_screen);
        await _select(
          tester,
          labels.categoriesFieldType,
          labels.categoriesTypeNumeric,
          scale,
          expectedValue: CategoryValueType.numeric,
        );
        await _select(
          tester,
          labels.categoriesFieldColor,
          _optionLabel('Teal', language),
          scale,
          expectedValue: '#2D9C8C',
          swatch: const Color(0xFF2D9C8C),
        );
        await _select(
          tester,
          labels.categoriesFieldIcon,
          _optionLabel('Finance', language),
          scale,
          icon: Icons.account_balance_wallet,
        );
        for (final draft in {
          labels.categoriesFieldTitle: draftTitle,
          labels.categoriesFieldUnit: draftUnit,
        }.entries) {
          final field = _textField(draft.key);
          await _reveal(tester, field);
          await tester.enterText(field, draft.value);
        }
        tester.testTextInput.hide();
        await _reveal(tester, _field(labels.categoriesFieldType));
        await tester.tap(_field(labels.categoriesFieldType));
        await tester.pumpAndSettle();
        // Close the public type popup without altering its numeric value.
        final typeMenu = find.byType(Scrollable).last;
        final numeric = find.descendant(
          of: typeMenu,
          matching: find.text(labels.categoriesTypeNumeric),
        );
        await Scrollable.ensureVisible(tester.element(numeric), alignment: .5);
        await tester.pumpAndSettle();
        await tester.tap(numeric);
        await tester.pumpAndSettle();

        final titleController = tester
            .widget<TextField>(_textField(labels.categoriesFieldTitle))
            .controller!;
        final unitController = tester
            .widget<TextField>(_textField(labels.categoriesFieldUnit))
            .controller!;
        final titleDraft = titleController.value;
        final unitDraft = unitController.value;
        final typeState = tester.state<FormFieldState>(
          _field(labels.categoriesFieldType),
        );
        final colorState = tester.state<FormFieldState>(
          _field(labels.categoriesFieldColor),
        );
        final iconState = tester.state<FormFieldState>(
          _field(labels.categoriesFieldIcon),
        );
        final selectedIcon = iconState.value;
        final originalItems = <List<Object?>>[
          for (final fieldLabel in [
            labels.categoriesFieldType,
            labels.categoriesFieldColor,
            labels.categoriesFieldIcon,
          ])
            tester
                .widget<DropdownButton>(_button(_field(fieldLabel)))
                .items!
                .map<Object?>((item) => item.value)
                .toList(),
        ];

        void expectDraft() {
          labels = fixture.labels(tester);
          expect(tester.state(_screen), same(screenState));
          expect(
            tester.state<FormFieldState>(_field(labels.categoriesFieldType)),
            same(typeState),
          );
          expect(
            tester.state<FormFieldState>(_field(labels.categoriesFieldColor)),
            same(colorState),
          );
          expect(
            tester.state<FormFieldState>(_field(labels.categoriesFieldIcon)),
            same(iconState),
          );
          expect(typeState.value, CategoryValueType.numeric);
          expect(colorState.value, '#2D9C8C');
          expect(iconState.value, same(selectedIcon));
          final fieldLabels = [
            labels.categoriesFieldType,
            labels.categoriesFieldColor,
            labels.categoriesFieldIcon,
          ];
          for (var i = 0; i < fieldLabels.length; i++) {
            final current = tester
                .widget<DropdownButton>(_button(_field(fieldLabels[i])))
                .items!;
            expect(current, hasLength(originalItems[i].length));
            for (var j = 0; j < current.length; j++) {
              expect(current[j].value, same(originalItems[i][j]));
            }
          }
          expect(
            tester
                .widget<TextField>(_textField(labels.categoriesFieldTitle))
                .controller,
            same(titleController),
          );
          expect(
            tester
                .widget<TextField>(_textField(labels.categoriesFieldUnit))
                .controller,
            same(unitController),
          );
          expect(titleController.value, titleDraft);
          expect(unitController.value, unitDraft);
          expect(HiveService.readTracker(fixture.id), fixture.before);
          fixture.expectProtected();
        }

        Future<void> expectClosed(String currentLanguage) async {
          labels = fixture.labels(tester);
          for (final item in {
            labels.categoriesFieldType: labels.categoriesTypeNumeric,
            labels.categoriesFieldColor: _optionLabel('Teal', currentLanguage),
            labels.categoriesFieldIcon: _optionLabel(
              'Finance',
              currentLanguage,
            ),
          }.entries) {
            final field = _field(item.key);
            await _reveal(tester, field);
            _fullText(
              tester,
              find.descendant(of: field, matching: find.text(item.value)),
              item.value,
              scale,
            );
            _closedSemantics(tester, field, item.key, item.value);
          }
        }

        final otherLanguage = language == 'en' ? 'tr' : 'en';
        for (final currentLanguage in [otherLanguage, language]) {
          fixture.locale.value = Locale(currentLanguage);
          await tester.pumpAndSettle();
          expectDraft();
          await expectClosed(currentLanguage);
        }

        // Resolve every label in the live, already-open popup after locale
        // changes. Expected option copy never comes from an app getter.
        for (final colorMenu in [true, false]) {
          labels = fixture.labels(tester);
          final fieldLabel = colorMenu
              ? labels.categoriesFieldColor
              : labels.categoriesFieldIcon;
          final field = _field(fieldLabel);
          await _reveal(tester, field);
          await tester.tap(field);
          await tester.pumpAndSettle();
          for (final currentLanguage in [otherLanguage, language]) {
            fixture.locale.value = Locale(currentLanguage);
            await tester.pumpAndSettle();
            expectDraft();
            final menu = find.byType(Scrollable).last;
            final options = colorMenu ? _colors.keys : _icons.keys;
            var index = 0;
            for (final option in options) {
              final visible = _optionLabel(option, currentLanguage);
              final itemText = find.descendant(
                of: menu,
                matching: find.text(visible),
              );
              await tester.scrollUntilVisible(
                itemText,
                80,
                scrollable: menu,
                maxScrolls: 30,
              );
              await Scrollable.ensureVisible(
                tester.element(itemText),
                alignment: .5,
              );
              await tester.pumpAndSettle();
              _fullText(tester, itemText, visible, scale);
              final item = find
                  .ancestor(
                    of: itemText,
                    matching: find.byWidgetPredicate(
                      (widget) => widget is DropdownMenuItem,
                    ),
                  )
                  .first;
              expect(
                tester.widget<DropdownMenuItem>(item).value,
                same(originalItems[colorMenu ? 1 : 2][index]),
              );
              final data = tester.getSemantics(itemText).getSemanticsData();
              expect('${data.label}\n${data.value}', contains(visible));
              index++;
            }
            expect(index, colorMenu ? 7 : 6);
            final currentField = _field(
              colorMenu
                  ? fixture.labels(tester).categoriesFieldColor
                  : fixture.labels(tester).categoriesFieldIcon,
            );
            expect(
              tester
                  .widget<Semantics>(_expandedSemantics(currentField))
                  .properties
                  .expanded,
              isTrue,
            );
          }
          final menu = find.byType(Scrollable).last;
          final selected = find.descendant(
            of: menu,
            matching: find.text(
              _optionLabel(colorMenu ? 'Teal' : 'Finance', language),
            ),
          );
          await Scrollable.ensureVisible(
            tester.element(selected),
            alignment: .5,
          );
          await tester.pumpAndSettle();
          expect(selected.hitTestable(), findsOneWidget);
          await tester.tap(selected);
          await tester.pumpAndSettle();
          expectDraft();
          await expectClosed(language);
        }

        labels = fixture.labels(tester);
        final save = find.text(labels.categoriesSave);
        await _reveal(tester, save);
        expect(save.hitTestable(), findsOneWidget);
        await tester.runAsync(() async {
          await tester.tap(save);
          for (
            var i = 0;
            i < 100 &&
                fixture.container
                        .read(categoryByIdProvider(fixture.id))!
                        .title !=
                    draftTitle;
            i++
          ) {
            await Future<void>.delayed(const Duration(milliseconds: 10));
          }
        });
        await tester.pumpAndSettle();
        final stored = HiveService.readTracker(fixture.id)!;
        expect(stored['id'], fixture.id);
        expect(stored['title'], draftTitle);
        expect(stored['unit'], draftUnit);
        expect(stored['valueType'], 'numeric');
        expect(stored['colorHex'], '#2D9C8C');
        expect(
          stored['icon'],
          Icons.account_balance_wallet.codePoint.toString(),
        );
        expect(stored['isArchived'], isFalse);
        expect(stored['createdAtEpochMs'], fixture.before['createdAtEpochMs']);
        for (final key in fixture.before.keys.where(
          (key) => !{
            'title',
            'unit',
            'valueType',
            'colorHex',
            'icon',
            'updatedAtEpochMs',
          }.contains(key),
        )) {
          expect(stored[key], fixture.before[key], reason: key);
        }
        fixture.expectProtected();
        await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open fixture category'));
        await tester.pumpAndSettle();
        labels = fixture.labels(tester);
        expect(
          tester
              .widget<TextField>(_textField(labels.categoriesFieldTitle))
              .controller!
              .text,
          draftTitle,
        );
        expect(
          tester
              .widget<TextField>(_textField(labels.categoriesFieldUnit))
              .controller!
              .text,
          draftUnit,
        );
        await expectClosed(language);
        expect(
          tester
              .state<FormFieldState>(_field(labels.categoriesFieldIcon))
              .value,
          same(selectedIcon),
        );
        expect(
          tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
          isTrue,
        );
        fixture.expectProtected();
        expect(tester.takeException(), isNull);
      }),
    );
  }
}
