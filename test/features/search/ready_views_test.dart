// L2-094 — the ready views of the records tab: shown before anything is
// asked, one tap sets the filters. A view of an area that is off is not
// offered, a view never shows a deleted record or one of another owner, and
// an account switch leaves nothing chosen.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/search/records/ready_views.dart';
import 'package:lifeos/features/search/records/record_search_providers.dart';
import 'package:lifeos/features/search/records/record_search_views.dart';
import 'package:lifeos/features/search/search_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

late AppDatabase db;

String day(int ago) {
  final now = DateTime.now();
  return DateTime(
    now.year,
    now.month,
    now.day - ago,
  ).toIso8601String().substring(0, 10);
}

Future<void> put(
  String id,
  String kind,
  Map<String, Object?> payload, {
  int ago = 0,
  String owner = 'acct:a',
  int revision = 1,
  bool deleted = false,
}) => db
    .into(db.records)
    .insertOnConflictUpdate(
      RecordsCompanion.insert(
        id: id,
        ownerRef: Value(owner),
        sourceRef: 'new/$id',
        kind: kind,
        kindVersion: kind == 'memory' ? 1 : 2,
        occurredAt: 0,
        recordedAt: 1,
        localDay: day(ago),
        utcOffsetMinutes: 180,
        source: 'test',
        revision: Value(revision),
        deleted: Value(deleted),
        payload: jsonEncode(payload),
      ),
    );

const _spent = {
  'amountMinor': 4500,
  'currency': 'TRY',
  'direction': 'out',
  'category': 'Eczane',
};
const _pulse = {'metric': 'nabız', 'unit': 'bpm', 'value': 70};

void areas({bool finance = true, bool health = true}) =>
    SharedPreferences.setMockInitialValues({
      MemoryCategoryPreferences.key('health'): health,
      MemoryCategoryPreferences.key('finance'): finance,
      MemoryCategoryPreferences.key('relationships'): true,
    });

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 350));
  }
  await tester.pumpAndSettle();
}

Future<void> pumpApp(
  WidgetTester tester, {
  Locale locale = const Locale('tr'),
  ValueNotifier<bool>? open,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        searchDataProvider.overrideWith(
          (ref) async => const SearchData(categories: [], entries: []),
        ),
      ],
      child: MaterialApp.router(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: GoRouter(
          initialLocation: '/search',
          routes: [
            GoRoute(
              path: '/search',
              builder: (_, _) => open == null
                  ? const SearchScreen(recordSearch: true)
                  : ValueListenableBuilder(
                      valueListenable: open,
                      builder: (_, on, _) => on
                          ? const SearchScreen(recordSearch: true)
                          : const SizedBox(),
                    ),
            ),
          ],
        ),
      ),
    ),
  );
  await settle(tester);
}

Finder view(ReadyView v) => find.byKey(ValueKey('ready-view-${v.name}'));
Finder hit(String id) => find.byKey(ValueKey('record-hit-$id'));
final chips = find.byKey(const ValueKey('ready-views'));

Future<void> tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.tap(f);
  await settle(tester);
}

/// Back to the search field and the days above the list.
Future<void> toTop(WidgetTester tester) async {
  await tester.drag(find.byType(NestedScrollView), const Offset(0, 900));
  await settle(tester);
}

void main() {
  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    ScopeService.setCurrentUserId('a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await put('spent', 'movement', _spent, ago: 20);
    await put('spent-old', 'movement', _spent, ago: 40);
    await put('pulse', 'measurement', _pulse, ago: 2);
    await put('pulse-old', 'measurement', _pulse, ago: 9);
    await put('note', 'memory', {'text': 'sahil'}, ago: 60);
    await put('theirs', 'movement', _spent, owner: 'acct:b');
  });

  tearDown(() async {
    await db.close();
    ScopeService.setCurrentUserId(null);
  });

  testWidgets('each view shows its own records; clearing brings the views '
      'back', (tester) async {
    areas();
    await pumpApp(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    expect(chips, findsOneWidget);
    for (final (v, shown) in [
      (ReadyView.week, {'pulse'}),
      (ReadyView.money, {'spent'}),
      (ReadyView.health, {'pulse'}),
      (ReadyView.memory, {'note'}),
    ]) {
      await tap(tester, view(v));
      expect(chips, findsNothing);
      for (final id in [
        'spent',
        'spent-old',
        'pulse',
        'pulse-old',
        'note',
        'theirs',
      ]) {
        expect(
          hit(id),
          shown.contains(id) ? findsOneWidget : findsNothing,
          reason: '${v.name}: $id',
        );
      }
      // The way back is the chips the person sees selected: tapped off.
      if (v.days != SearchDatePreset.all) {
        await toTop(tester);
        await tap(tester, find.text(l10n.searchFilterAll).first);
      }
      final chosen = find.descendant(
        of: find.byType(RecordSearchTab),
        matching: find.byWidgetPredicate((w) => w is LifeChip && w.selected),
      );
      if (v.area != 0 || v.memoryOnly) {
        expect(chosen, findsOneWidget);
        await tap(tester, chosen);
      }
      expect(chips, findsOneWidget, reason: 'nothing asked any more');
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('typing instead: the views make room for the hits', (
    tester,
  ) async {
    areas();
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField).first, 'sahil');
    await settle(tester);
    expect(chips, findsNothing);
    expect(hit('note'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a deleted record is in no view; taken back, it is there '
      'again', (tester) async {
    areas();
    await put('spent', 'movement', _spent, ago: 20, revision: 2, deleted: true);
    await pumpApp(tester);
    await tap(tester, view(ReadyView.money));
    expect(hit('spent'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await put('spent', 'movement', _spent, ago: 20, revision: 3);
    await pumpApp(tester);
    await tap(tester, view(ReadyView.money));
    expect(hit('spent'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an area that is off has no view, and the week does not show '
      'its records', (tester) async {
    areas(health: false);
    await put('today', 'movement', _spent);
    await pumpApp(tester);
    expect(view(ReadyView.health), findsNothing);
    expect(view(ReadyView.money), findsOneWidget);
    await tap(tester, view(ReadyView.week));
    expect(hit('pulse'), findsNothing);
    expect(hit('today'), findsOneWidget, reason: 'the week was asked');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('deleted while its hits are open: gone from the list, taken '
      'back: there again', (tester) async {
    areas();
    await pumpApp(tester);
    await tap(tester, view(ReadyView.money));
    expect(hit('spent'), findsOneWidget);
    await tester.runAsync(
      () =>
          put('spent', 'movement', _spent, ago: 20, revision: 2, deleted: true),
    );
    await settle(tester);
    expect(hit('spent'), findsNothing);
    await tester.runAsync(
      () => put('spent', 'movement', _spent, ago: 20, revision: 3),
    );
    await settle(tester);
    expect(hit('spent'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an area turned off while its view is open: area and days are '
      'let go together', (tester) async {
    areas();
    await pumpApp(tester);
    await tap(tester, view(ReadyView.money));
    final c = ProviderScope.containerOf(
      tester.element(find.byType(SearchScreen)),
    );
    await tester.runAsync(
      () => c
          .read(memoryCategoryPreferencesProvider.notifier)
          .setEnabled('finance', false),
    );
    await settle(tester);
    expect(c.read(searchFiltersProvider).preset, SearchDatePreset.all);
    expect(chips, findsOneWidget);
    expect(view(ReadyView.money), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a write while the list is open does not empty it', (
    tester,
  ) async {
    areas();
    await pumpApp(tester);
    await tap(tester, view(ReadyView.money));
    await tester.runAsync(() => put('new', 'movement', _spent, ago: 1));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 50));
      expect(hit('spent'), findsOneWidget);
    }
    await settle(tester);
    expect(hit('new'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('opened again: nothing of the last visit is asked, the views '
      'are there', (tester) async {
    areas();
    final open = ValueNotifier(true);
    addTearDown(open.dispose);
    await pumpApp(tester, open: open);
    await tester.enterText(find.byType(TextField).first, 'sahil');
    await settle(tester);
    expect(hit('note'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '');
    await settle(tester);
    await tap(tester, view(ReadyView.money));
    await toTop(tester);
    await tester.enterText(find.byType(TextField).first, 'eczane');
    await settle(tester);
    open.value = false;
    await settle(tester);
    open.value = true;
    await settle(tester);
    expect(chips, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('more than the list holds: it says so, not a number of '
      'results', (tester) async {
    areas();
    for (var i = 0; i < kSearchDefaultLimit + 5; i++) {
      await put('m$i', 'movement', _spent, ago: 1);
    }
    await pumpApp(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    await tap(tester, view(ReadyView.money));
    expect(
      find.text(l10n.searchShowingLatest(kSearchDefaultLimit)),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('another account on the same phone: the filters are empty and '
      'the view shows only its own', (tester) async {
    areas();
    await pumpApp(tester);
    await tap(tester, view(ReadyView.money));
    expect(hit('spent'), findsOneWidget);
    ScopeService.setCurrentUserId('b');
    await tester.runAsync(() => BackupLifecycle.wipe(() async {}));
    await settle(tester);
    final c = ProviderScope.containerOf(
      tester.element(find.byType(SearchScreen)),
    );
    expect(c.read(recordFiltersProvider).areas, 0);
    expect(c.read(searchFiltersProvider).preset, SearchDatePreset.all);
    expect(hit('spent'), findsNothing);
    expect(chips, findsOneWidget);
    await tap(tester, view(ReadyView.money));
    expect(hit('theirs'), findsOneWidget);
    expect(hit('spent'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  test('which views the areas give', () {
    expect(ReadyView.forAreas(0), [ReadyView.week]);
    expect(ReadyView.forAreas(SearchSensitive.finance), [
      ReadyView.week,
      ReadyView.money,
    ]);
    expect(ReadyView.forAreas(SearchSensitive.all), ReadyView.values);
  });

  testWidgets('the views fit a small screen with large letters, in the '
      'longest languages and right to left', (tester) async {
    areas();
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final l in const [Locale('de'), Locale('id'), Locale('ar')]) {
      await pumpApp(tester, locale: l);
      // The search field and the days fill such a screen: they scroll away.
      await tester.drag(find.byType(NestedScrollView), const Offset(0, -500));
      await settle(tester);
      await tester.scrollUntilVisible(
        chips,
        100,
        scrollable: find
            .descendant(
              of: find.byType(RecordSearchTab),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(tester.takeException(), isNull, reason: '$l');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
