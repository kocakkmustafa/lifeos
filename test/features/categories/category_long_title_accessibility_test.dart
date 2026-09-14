import 'dart:io';

import 'package:flutter/material.dart';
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
import 'package:lifeos/shared/design/atoms.dart';

final _longName =
    'BEGIN_NAME ${List.filled(200, 'Long category title').join(' ')} END_NAME';
Finder get _screen => find.byType(CategoryDetailScreen);
Finder get _body =>
    find.descendant(of: _screen, matching: find.byType(ListView));
Finder get _bar =>
    find.descendant(of: _screen, matching: find.byType(LifeTopBar));
Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

class _Fixture {
  _Fixture(this.id, this.otherId, this.container, this.navigator, this.media);
  final String id;
  final String otherId;
  final ProviderContainer container;
  final GlobalKey<NavigatorState> navigator;
  final ValueNotifier<MediaQueryData> media;

  static Future<_Fixture> mount(
    WidgetTester tester, {
    required String language,
    required Size size,
    required double scale,
    required String name,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    expect(SyncService.isEnabled, isFalse);
    final ids = (await tester.runAsync(
      () async => [
        await CategoryWriter.createCategory(
          title: name,
          unit: 'count',
          valueType: CategoryValueType.boolean,
        ),
        await CategoryWriter.createCategory(
          title: 'Protected category',
          unit: 'count',
          valueType: CategoryValueType.boolean,
        ),
      ],
    ))!;
    expect(HiveService.readTracker(ids.first)!['title'], name);
    final container = ProviderContainer();
    final navigator = GlobalKey<NavigatorState>();
    final media = ValueNotifier(
      MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
    );
    final fixture = _Fixture(ids.first, ids.last, container, navigator, media);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      media.dispose();
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: navigator,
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
    return fixture;
  }

  AppLocalizations labels(WidgetTester tester) =>
      AppLocalizations.of(tester.element(_screen))!;
  String get stored => HiveService.readTracker(id)!['title'] as String;
}

void _inside(Rect child, Rect parent) {
  expect(child.left, greaterThanOrEqualTo(parent.left - .1));
  expect(child.top, greaterThanOrEqualTo(parent.top - .1));
  expect(child.right, lessThanOrEqualTo(parent.right + .1));
  expect(child.bottom, lessThanOrEqualTo(parent.bottom + .1));
}

void _expectGeometry(WidgetTester tester) {
  final body = tester.getRect(_body);
  final bar = tester.getRect(_bar);
  expect(
    body.height,
    greaterThan(0),
    reason: 'Actual category body: $body; $bar',
  );
  expect(body.top, greaterThanOrEqualTo(bar.bottom - .1));
  final column = find.ancestor(of: _bar, matching: find.byType(Column)).first;
  final viewport = tester.getRect(column);
  _inside(bar, viewport);
  _inside(body, viewport);
  for (final icon in [
    Icons.arrow_back_ios_new,
    Icons.add,
    Icons.delete_outline,
  ]) {
    final control = find
        .ancestor(
          of: find.descendant(of: _bar, matching: find.byIcon(icon)),
          matching: find.byType(InkWell),
        )
        .first;
    _inside(tester.getRect(control), viewport);
    expect(control.hitTestable(), findsOneWidget);
  }
  expect(tester.takeException(), isNull);
}

Future<void> _readFullEditableName(
  WidgetTester tester,
  _Fixture fixture,
  String name,
) async {
  final field = _field(fixture.labels(tester).categoriesFieldTitle);
  expect(tester.widget<TextField>(field).controller!.text, name);
  final editable = find.descendant(
    of: field,
    matching: find.byType(EditableText),
  );
  expect(tester.widget<EditableText>(editable).maxLines, 1);
  await tester.tap(field);
  await tester.showKeyboard(field);
  for (final offset in [0, name.length]) {
    // This is the normal platform text-input selection channel, not a
    // production controller rewrite or a changed/truncated test value.
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: name,
        selection: TextSelection.collapsed(offset: offset),
      ),
    );
    await tester.pumpAndSettle();
    final render = tester.state<EditableTextState>(editable).renderEditable;
    final caret = render
        .getLocalRectForCaret(TextPosition(offset: offset))
        .shift(render.localToGlobal(Offset.zero));
    _inside(caret, tester.getRect(editable).inflate(2));
    final semantics = tester.ensureSemantics();
    try {
      await tester.pump();
      expect(tester.getSemantics(editable).getSemanticsData().value, name);
    } finally {
      semantics.dispose();
    }
  }
  FocusManager.instance.primaryFocus?.unfocus();
  tester.testTextInput.hide();
  await tester.pumpAndSettle();
  expect(fixture.stored, name);
  expect(tester.takeException(), isNull);
}

Future<void> _actions(
  WidgetTester tester,
  _Fixture fixture,
  String name,
) async {
  final labels = fixture.labels(tester);
  final before = tester.getRect(_bar);
  final save = find.text(labels.categoriesSave);
  await tester.scrollUntilVisible(
    save,
    180,
    scrollable: find
        .descendant(of: _body, matching: find.byType(Scrollable))
        .first,
    maxScrolls: 30,
  );
  await tester.pumpAndSettle();
  expect(save.hitTestable(), findsOneWidget);
  await tester.scrollUntilVisible(
    find.text(labels.categoriesSectionPlans.toUpperCase()),
    180,
    scrollable: find
        .descendant(of: _body, matching: find.byType(Scrollable))
        .first,
    maxScrolls: 30,
  );
  await tester.pumpAndSettle();
  expect(
    find.text(labels.categoriesSectionPlans.toUpperCase()).hitTestable(),
    findsOneWidget,
  );
  expect(tester.getRect(_bar), before);
  await tester.tap(find.descendant(of: _bar, matching: find.byIcon(Icons.add)));
  await tester.pumpAndSettle();
  expect(find.text(labels.categoriesNewEntry), findsOneWidget);
  await tester.tap(find.text(labels.categoriesCancel));
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(of: _bar, matching: find.byIcon(Icons.delete_outline)),
  );
  await tester.pumpAndSettle();
  expect(find.text(labels.categoriesDeleteConfirmTitle), findsOneWidget);
  await tester.tap(find.text(labels.categoriesCancel));
  await tester.pumpAndSettle();
  expect(fixture.stored, name);
  expect(
    HiveService.readTracker(fixture.otherId)!['title'],
    'Protected category',
  );
  expect(fixture.container.read(categoryEntriesProvider), isEmpty);
  await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
  await tester.pumpAndSettle();
  expect(_screen, findsNothing);
  expect(find.text('Open stored category'), findsOneWidget);
  expect(tester.takeException(), isNull);
}

void main() {
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('lifeos_r53_category_');
    await HiveService.initForTesting(directory.path);
    expect(SyncService.isEnabled, isFalse);
  });
  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });
  for (final language in ['en', 'tr']) {
    for (final size in [
      const Size(320, 800),
      const Size(390, 800),
      const Size(800, 300),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('category long name $language $size scale $scale', (
          tester,
        ) async {
          final fixture = await _Fixture.mount(
            tester,
            language: language,
            size: size,
            scale: scale,
            name: _longName,
          );
          _expectGeometry(tester);
          expect(
            tester.widget<LifeTopBar>(_bar).leftLabel,
            fixture.labels(tester).categoriesDetailFallback,
          );
          await _readFullEditableName(tester, fixture, _longName);
          await _actions(tester, fixture, _longName);
        });
      }
    }

    testWidgets(
      'category public save and reopen preserves full name $language',
      (tester) async {
        final fixture = await _Fixture.mount(
          tester,
          language: language,
          size: const Size(390, 800),
          scale: 1,
          name: 'Short category',
        );
        final labels = fixture.labels(tester);
        await tester.enterText(_field(labels.categoriesFieldTitle), _longName);
        FocusManager.instance.primaryFocus?.unfocus();
        tester.testTextInput.hide();
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(labels.categoriesSave),
          180,
          scrollable: find
              .descendant(of: _body, matching: find.byType(Scrollable))
              .first,
          maxScrolls: 30,
        );
        await tester.runAsync(() async {
          // Let the public tap's real Hive write finish in the real IO zone;
          // leaving its file futures in FakeAsync can strand Hive.close().
          await tester.tap(find.text(labels.categoriesSave));
          for (
            var i = 0;
            i < 100 &&
                fixture.container
                        .read(categoryByIdProvider(fixture.id))!
                        .title !=
                    _longName;
            i++
          ) {
            await Future<void>.delayed(const Duration(milliseconds: 10));
          }
        });
        await tester.pumpAndSettle();
        expect(fixture.stored, _longName);
        expect(
          fixture.container.read(categoryByIdProvider(fixture.id))!.title,
          _longName,
        );
        expect(
          HiveService.readTracker(fixture.otherId)!['title'],
          'Protected category',
        );
        _expectGeometry(tester);
        await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open stored category'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<TextField>(_field(labels.categoriesFieldTitle))
              .controller!
              .text,
          _longName,
        );
        _expectGeometry(tester);
      },
    );

    testWidgets(
      'category unsaved draft keeps State through viewport changes $language',
      (tester) async {
        final fixture = await _Fixture.mount(
          tester,
          language: language,
          size: const Size(390, 800),
          scale: 1,
          name: _longName,
        );
        final state = tester.state(_screen);
        final field = _field(fixture.labels(tester).categoriesFieldTitle);
        final draft = 'Unsaved draft $_longName';
        await tester.enterText(field, draft);
        FocusManager.instance.primaryFocus?.unfocus();
        tester.testTextInput.hide();
        await tester.pumpAndSettle();
        final selection = tester.widget<TextField>(field).controller!.selection;
        for (final data in [
          const MediaQueryData(
            size: Size(390, 800),
            padding: EdgeInsets.fromLTRB(0, 24, 0, 16),
            viewPadding: EdgeInsets.fromLTRB(0, 24, 0, 16),
            viewInsets: EdgeInsets.only(bottom: 300),
            textScaler: TextScaler.linear(2),
          ),
          const MediaQueryData(
            size: Size(800, 300),
            textScaler: TextScaler.linear(2),
          ),
          const MediaQueryData(size: Size(390, 800)),
        ]) {
          tester.view.physicalSize = data.size;
          fixture.media.value = data;
          await tester.pumpAndSettle();
          expect(tester.state(_screen), same(state));
          expect(tester.widget<TextField>(field).controller!.text, draft);
          expect(
            tester.widget<TextField>(field).controller!.selection,
            selection,
          );
          expect(fixture.stored, _longName);
          _expectGeometry(tester);
        }
      },
    );

    testWidgets('category short name remains editable $language', (
      tester,
    ) async {
      final fixture = await _Fixture.mount(
        tester,
        language: language,
        size: const Size(390, 800),
        scale: 2,
        name: 'Short category',
      );
      _expectGeometry(tester);
      expect(
        tester.widget<LifeTopBar>(_bar).leftLabel,
        fixture.labels(tester).categoriesDetailFallback,
      );
      expect(
        tester
            .widget<TextField>(
              _field(fixture.labels(tester).categoriesFieldTitle),
            )
            .controller!
            .text,
        'Short category',
      );
    });
  }
}
