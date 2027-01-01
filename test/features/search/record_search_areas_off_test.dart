// LIFEOS-M07: a record search that finds nothing says so when a memory
// category is off, with the way to the switches. The line depends on the
// switches alone, never on the words asked or on what a closed category holds.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/routes/settings_routes.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/search/records/record_search_views.dart';
import 'package:lifeos/features/search/search_screen.dart';
import 'package:lifeos/features/settings/memory_facts_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

late AppDatabase db;

Future<void> put(String id, String kind, Map<String, Object?> payload) => db
    .into(db.records)
    .insert(
      RecordsCompanion.insert(
        id: id,
        ownerRef: const Value('acct:a'),
        sourceRef: 'new/$id',
        kind: kind,
        kindVersion: kind == 'memory' ? 1 : 2,
        occurredAt: 0,
        recordedAt: 1,
        localDay: '2026-12-16',
        utcOffsetMinutes: 180,
        source: 'test',
        payload: jsonEncode(payload),
      ),
    );

/// The switches: true on, false off, null not answered.
void switches(List<bool?> state) => SharedPreferences.setMockInitialValues({
  for (var i = 0; i < state.length; i++)
    if (state[i] case final bool on)
      MemoryCategoryPreferences.key(MemoryCategoryPreferences.categories[i]):
          on,
});

/// Every state the three switches can be in.
final states = [
  for (final a in [true, false, null])
    for (final b in [true, false, null])
      for (final c in [true, false, null]) [a, b, c],
];

const note = ValueKey('record-areas-off');
const open = ValueKey('record-areas-off-open');

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 350));
  }
  await tester.pumpAndSettle();
}

Future<void> pumpApp(WidgetTester tester, Locale locale) async {
  final router = GoRouter(
    initialLocation: '/search',
    routes: [
      GoRoute(
        path: '/search',
        builder: (_, _) => const SearchScreen(recordSearch: true),
      ),
      // The app's own routes: the way offered must really be one of them.
      ...buildSettingsRoutes(),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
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
        routerConfig: router,
      ),
    ),
  );
  await settle(tester);
}

Future<void> type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField).first, text);
  await settle(tester);
}

List<String> shown(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(
      of: find.byType(RecordSearchTab),
      matching: find.byType(Text),
    ),
  ))
    text.data ?? '',
];

void main() {
  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    ScopeService.setCurrentUserId('a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await put('walk', 'memory', {'text': 'sahil'});
  });

  tearDown(() async {
    await db.close();
    ScopeService.setCurrentUserId(null);
  });

  testWidgets('nothing found: the line shows exactly while a category is '
      'not on', (tester) async {
    for (final state in states) {
      switches(state);
      await pumpApp(tester, const Locale('tr'));
      await type(tester, 'qqqq');
      final closed = state.any((on) => on != true);
      expect(
        find.byKey(note),
        closed ? findsOneWidget : findsNothing,
        reason: '$state',
      );
      expect(
        find.byKey(open),
        closed ? findsOneWidget : findsNothing,
        reason: '$state',
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('nothing asked and something found: no line', (tester) async {
    switches([null, null, null]);
    await pumpApp(tester, const Locale('tr'));
    expect(find.byKey(note), findsNothing);
    await type(tester, 'sahil');
    // Memory words may be of any category: found only while all are on.
    switches([true, true, true]);
    await pumpApp(tester, const Locale('tr'));
    await type(tester, 'sahil');
    expect(find.byKey(const ValueKey('record-hit-walk')), findsOneWidget);
    expect(find.byKey(note), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a record of a closed category changes nothing on the screen', (
    tester,
  ) async {
    Future<List<String>> ask() async {
      switches([true, false, true]);
      await pumpApp(tester, const Locale('tr'));
      await type(tester, 'eczane');
      final texts = shown(tester);
      await tester.pumpWidget(const SizedBox());
      return texts;
    }

    final without = await ask();
    await put('m1', 'movement', {
      'amountMinor': 4500,
      'currency': 'TRY',
      'direction': 'out',
      'category': 'Eczane',
    });
    expect(await ask(), without);
    expect(without, contains(isNotEmpty));
  });

  testWidgets('every language says it in its own words', (tester) async {
    final said = <String, List<String>>{};
    for (final locale in AppLocale.supported) {
      switches([null, null, null]);
      await pumpApp(tester, locale);
      await type(tester, 'qqqq');
      final l10n = await AppLocalizations.delegate.load(locale);
      final words = [l10n.searchAreasOffNote, l10n.searchAreasOffOpen];
      for (final line in words) {
        expect(find.text(line), findsOneWidget, reason: '$locale');
      }
      expect(find.text(l10n.searchNoResultsMessage), findsOneWidget);
      said['$locale'] = words;
      await tester.pumpWidget(const SizedBox());
    }
    final english = said['en']!;
    for (final entry in said.entries) {
      if (entry.key.startsWith('en')) continue;
      for (var i = 0; i < english.length; i++) {
        expect(entry.value[i], isNot(english[i]), reason: entry.key);
      }
    }
  });

  testWidgets('the way leads to the switches; turning them on there brings '
      'the record and takes the line away', (tester) async {
    switches([null, null, null]);
    await pumpApp(tester, const Locale('tr'));
    await type(tester, 'sahil');
    expect(find.byKey(const ValueKey('record-hit-walk')), findsNothing);
    await tester.tap(find.byKey(open));
    await settle(tester);
    expect(find.byType(MemoryFactsScreen), findsOneWidget);
    for (final category in MemoryCategoryPreferences.categories) {
      final tile = find.byKey(ValueKey('memory-category-$category'));
      await tester.scrollUntilVisible(
        tile,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      // Nothing was turned on by the search itself.
      expect(tester.widget<SwitchListTile>(tile).value, isFalse);
      await tester.tap(tile);
      await settle(tester);
    }
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await settle(tester);
    expect(find.byKey(const ValueKey('record-hit-walk')), findsOneWidget);
    expect(find.byKey(note), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
