import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/assets/screens/asset_detail_screen.dart';
import 'package:lifeos/features/assets/screens/asset_form_screen.dart';
import 'package:lifeos/features/assets/screens/assets_list_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';

final _longName =
    'BEGIN_NAME ${List.filled(200, 'Long asset name').join(' ')} END_NAME';

Finder get _screen => find.byType(AssetDetailScreen);
Finder get _body =>
    find.descendant(of: _screen, matching: find.byType(ListView)).first;
Finder get _bar =>
    find.descendant(of: _screen, matching: find.byType(LifeTopBar));
Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

class _Fixture {
  _Fixture(this.db, this.repo, this.container, this.router, this.media);

  final AppDatabase db;
  final AssetsRepository repo;
  final ProviderContainer container;
  final GoRouter router;
  final ValueNotifier<MediaQueryData> media;

  static Future<_Fixture> mount(
    WidgetTester tester, {
    required String language,
    required Size size,
    required double scale,
    String? name,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = ON');
    final repo = AssetsRepository(db);
    final id = name == null
        ? null
        : await repo.upsertAsset(name: name, kind: 'appliance');
    if (id != null) expect((await repo.getAsset(id))!.name, name);
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    final router = GoRouter(
      initialLocation: '/assets',
      routes: [
        GoRoute(path: '/assets', builder: (_, _) => const AssetsListScreen()),
        GoRoute(
          path: '/assets/new',
          builder: (_, _) => const AssetFormScreen(),
        ),
        GoRoute(
          path: '/assets/:id',
          builder: (_, state) =>
              AssetDetailScreen(id: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/assets/:id/edit',
          builder: (_, state) =>
              AssetFormScreen(assetId: state.pathParameters['id']!),
        ),
      ],
    );
    final media = ValueNotifier(
      MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
    );
    final fixture = _Fixture(db, repo, container, router, media);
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
    if (id != null) {
      // A real pushed route retains a meaningful back action.
      router.push('/assets/$id');
      await tester.pumpAndSettle();
    }
    return fixture;
  }

  AppLocalizations labels(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(LifePageScaffold).last))!;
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
  // This is intentionally first: RED must demonstrate lost body geometry,
  // not merely disagree with the newly chosen navigation label.
  expect(
    body.height,
    greaterThan(0),
    reason: 'Actual detail body: $body; $bar',
  );
  expect(body.top, greaterThanOrEqualTo(bar.bottom - .1));
  final column = find.ancestor(of: _bar, matching: find.byType(Column)).first;
  final viewport = tester.getRect(column);
  _inside(bar, viewport);
  _inside(body, viewport);
  for (final icon in [
    Icons.arrow_back_ios_new,
    Icons.edit_outlined,
    Icons.delete_outline,
  ]) {
    final hit = find
        .ancestor(
          of: find.descendant(of: _bar, matching: find.byIcon(icon)),
          matching: find.byType(InkWell),
        )
        .first;
    _inside(tester.getRect(hit), viewport);
    expect(hit.hitTestable(), findsOneWidget);
  }
  expect(tester.takeException(), isNull);
}

Future<void> _readFullName(WidgetTester tester, String name) async {
  final textFinder = find.descendant(of: _body, matching: find.text(name));
  expect(textFinder, findsOneWidget);
  final text = tester.widget<Text>(textFinder);
  expect(text.maxLines, isNull);
  expect(text.overflow, isNot(TextOverflow.ellipsis));
  expect(text.style!.fontSize, 20);
  final paragraph = tester.renderObject<RenderParagraph>(textFinder);
  expect(paragraph.didExceedMaxLines, isFalse);
  // Flutter may merge the card's name and kind into one semantics node.
  // Require the complete contiguous name in the actual node, not a node
  // boundary that production never promised.
  final semantics = tester.ensureSemantics();
  try {
    await tester.pump();
    final semanticLabel = tester
        .getSemantics(textFinder)
        .getSemanticsData()
        .label;
    expect(semanticLabel, contains(name));
  } finally {
    semantics.dispose();
  }
  Rect word(int start, int end) => paragraph
      .getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: end))
      .last
      .toRect()
      .shift(paragraph.localToGlobal(Offset.zero));
  final viewport = tester.getRect(_body);
  _inside(word(0, 'BEGIN_NAME'.length), viewport);
  final maxDrags = (paragraph.size.height / (viewport.height * .7)).ceil() + 5;
  for (
    var i = 0;
    word(name.length - 8, name.length).bottom > viewport.bottom;
    i++
  ) {
    expect(
      i,
      lessThan(maxDrags),
      reason: 'The end of the name must be readable',
    );
    await tester.drag(_body, Offset(0, -math.max(20.0, viewport.height * .7)));
    await tester.pumpAndSettle();
  }
  _inside(word(name.length - 8, name.length), viewport);
  expect(tester.takeException(), isNull);
}

Future<void> _actions(
  WidgetTester tester,
  _Fixture fixture,
  String name,
) async {
  final labels = fixture.labels(tester);
  final id = tester.widget<AssetDetailScreen>(_screen).id;
  final barBefore = tester.getRect(_bar);
  final add = find.text(labels.assetsRecordAdd);
  await tester.scrollUntilVisible(
    add,
    180,
    scrollable: find
        .descendant(of: _body, matching: find.byType(Scrollable))
        .first,
    maxScrolls: 100,
  );
  await tester.pumpAndSettle();
  expect(add.hitTestable(), findsOneWidget);
  expect(tester.getRect(_bar), barBefore);
  await tester.tap(find.byTooltip(labels.assetsEditButton));
  await tester.pumpAndSettle();
  expect(find.byType(AssetFormScreen), findsOneWidget);
  expect(
    tester.widget<TextField>(_field(labels.assetsFieldName)).controller!.text,
    name,
  );
  expect(tester.takeException(), isNull);
  await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
  await tester.pumpAndSettle();
  _expectGeometry(tester);
  await tester.tap(find.byTooltip(labels.assetsDeleteConfirmConfirm));
  await tester.pumpAndSettle();
  expect(find.text(labels.assetsDeleteConfirmTitle), findsOneWidget);
  await tester.tap(find.text(labels.assetsDeleteConfirmCancel));
  await tester.pumpAndSettle();
  expect((await fixture.repo.getAsset(id))!.name, name);
  expect(await fixture.repo.getRecords(id), isEmpty);
  await tester.tap(add);
  await tester.pumpAndSettle();
  expect(find.byType(BottomSheet), findsOneWidget);
  expect(find.text(labels.assetsRecordFieldAmount), findsOneWidget);
  expect(tester.takeException(), isNull);
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
  expect(find.byType(BottomSheet), findsNothing);
  expect(await fixture.repo.getRecords(id), isEmpty);
  await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
  await tester.pumpAndSettle();
  expect(find.byType(AssetsListScreen), findsOneWidget);
  expect(_screen, findsNothing);
  expect(tester.takeException(), isNull);
}

void main() {
  for (final language in ['en', 'tr']) {
    for (final size in [
      const Size(320, 800),
      const Size(390, 800),
      const Size(800, 300),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('asset long name $language $size scale $scale', (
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
            fixture.labels(tester).assetsTitle,
          );
          await _readFullName(tester, _longName);
          await _actions(tester, fixture, _longName);
        });
      }
    }

    testWidgets('asset real form saves full name and reopens $language', (
      tester,
    ) async {
      final fixture = await _Fixture.mount(
        tester,
        language: language,
        size: const Size(390, 800),
        scale: 1,
      );
      fixture.router.push('/assets/new');
      await tester.pumpAndSettle();
      final labels = fixture.labels(tester);
      await tester.enterText(_field(labels.assetsFieldName), _longName);
      await tester.tap(find.text(labels.assetsKindAppliance));
      await tester.pump();
      tester.testTextInput.hide();
      await tester.pump();
      await tester.scrollUntilVisible(
        find.text(labels.assetsSave),
        200,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 30,
      );
      await tester.tap(find.text(labels.assetsSave));
      await tester.pumpAndSettle();
      _expectGeometry(tester);
      final id = tester.widget<AssetDetailScreen>(_screen).id;
      expect((await fixture.repo.getAsset(id))!.name, _longName);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pumpAndSettle();
      fixture.router.push('/assets/$id');
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: _body, matching: find.text(_longName)),
        findsOneWidget,
      );
      expect((await fixture.repo.getAsset(id))!.name, _longName);
      _expectGeometry(tester);
    });

    testWidgets(
      'asset same screen survives scale viewport and keyboard $language',
      (tester) async {
        final fixture = await _Fixture.mount(
          tester,
          language: language,
          size: const Size(390, 800),
          scale: 1,
          name: _longName,
        );
        final element = tester.element(_screen);
        final id = tester.widget<AssetDetailScreen>(_screen).id;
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
          expect(tester.element(_screen), same(element));
          _expectGeometry(tester);
          expect((await fixture.repo.getAsset(id))!.name, _longName);
        }
      },
    );

    testWidgets(
      'asset short name stays complete with section header $language',
      (tester) async {
        final fixture = await _Fixture.mount(
          tester,
          language: language,
          size: const Size(390, 800),
          scale: 2,
          name: 'Travel laptop',
        );
        _expectGeometry(tester);
        expect(
          tester.widget<LifeTopBar>(_bar).leftLabel,
          fixture.labels(tester).assetsTitle,
        );
        expect(
          find.descendant(of: _body, matching: find.text('Travel laptop')),
          findsOneWidget,
        );
      },
    );
  }
}
