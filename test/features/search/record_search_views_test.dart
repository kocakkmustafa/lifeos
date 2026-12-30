// L2-093: the records tab of the search screen and the view a hit opens.
// A hit opens the real record, read again when it is opened; an area that is
// off shows nothing of its records (no hit, no chip, no word), also not in
// the opened view.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_switch.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/search/records/record_search_providers.dart';
import 'package:lifeos/features/search/records/record_search_views.dart';
import 'package:lifeos/features/search/search_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_varlik_a.dart';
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

void areas({bool relationships = true}) =>
    SharedPreferences.setMockInitialValues({
      MemoryCategoryPreferences.key('health'): true,
      MemoryCategoryPreferences.key('finance'): true,
      MemoryCategoryPreferences.key('relationships'): relationships,
    });

Future<void> pumpApp(
  WidgetTester tester, {
  bool records = true,
  String start = '/search',
  List<SearchHit>? hits,
}) async {
  final router = GoRouter(
    initialLocation: start,
    routes: [
      GoRoute(
        path: '/search',
        builder: (_, _) => SearchScreen(recordSearch: records),
      ),
      GoRoute(
        path: '/search/record/:id',
        builder: (_, s) => RecordSearchView(id: s.pathParameters['id']!),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        searchDataProvider.overrideWith(
          (ref) async => const SearchData(categories: [], entries: []),
        ),
        if (hits != null) recordHitsProvider.overrideWith((ref) async => hits),
      ],
      child: MaterialApp.router(
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    ),
  );
  await settle(tester);
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 350));
  }
  await tester.pumpAndSettle();
}

Future<void> type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField).first, text);
  await settle(tester);
}

Finder textContaining(String part) => find.byWidgetPredicate(
  (w) =>
      (w is Text && (w.data ?? '').contains(part)) ||
      (w is SelectableText && (w.data ?? '').contains(part)),
);

void main() {
  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    ScopeService.setCurrentUserId('a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await put('walk', 'memory', {
      'text': 'Işıl ile sahilde yürüyüş',
      'relatedIds': ['p-isil'],
    });
    await put('other', 'memory', {
      'text': 'Işıl ile kahve',
      'relatedIds': ['p-isil'],
    });
    await put('alone', 'memory', {'text': 'Tek başıma sahil'});
  });

  tearDown(() async {
    await db.close();
    ScopeService.setCurrentUserId(null);
  });

  test('the switch is off', () => expect(kRecordSearch, isFalse));

  testWidgets('switch off: the search screen is the old one', (tester) async {
    areas();
    await pumpApp(tester, records: false);
    expect(find.byType(Tab), findsNWidgets(2));
    expect(find.byType(RecordSearchTab), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('ışıl finds Işıl; the hit opens the record; related records '
      'filter by the person', (tester) async {
    areas();
    await pumpApp(tester);
    expect(find.byType(Tab), findsNWidgets(3));
    await type(tester, 'ışıl');
    expect(find.byKey(const ValueKey('record-hit-walk')), findsOneWidget);
    expect(find.byKey(const ValueKey('record-hit-other')), findsOneWidget);
    expect(find.byKey(const ValueKey('record-hit-alone')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('record-hit-walk')));
    await settle(tester);
    expect(find.byType(RecordSearchView), findsOneWidget);
    expect(textContaining('sahilde'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('record-entity-person:p-isil')));
    await settle(tester);
    expect(find.byType(RecordSearchView), findsNothing);
    await type(tester, 'sahil');
    // Only the record that names the person, not the other "sahil".
    expect(find.byKey(const ValueKey('record-hit-walk')), findsOneWidget);
    expect(find.byKey(const ValueKey('record-hit-alone')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('L2-095: money of one kind shows its total, computed from '
      'the records shown', (tester) async {
    areas();
    Map<String, Object?> spent(int minor, String currency) => {
      'amountMinor': minor,
      'currency': currency,
      'direction': 'out',
      'category': 'Eczane',
    };
    await put('m1', 'movement', spent(4500, 'TRY'));
    await put('m2', 'movement', spent(1250, 'TRY'));
    await pumpApp(tester);
    await type(tester, 'eczane');
    expect(find.byKey(const ValueKey('record-hit-m1')), findsOneWidget);
    expect(find.byKey(const ValueKey('record-hit-m2')), findsOneWidget);
    expect(find.byKey(const ValueKey('record-answer-total')), findsOneWidget);
    expect(textContaining('57,50'), findsOneWidget);
    // Each source with its own amount.
    expect(
      find.byKey(const ValueKey('record-answer-source-m1')),
      findsOneWidget,
    );
    expect(textContaining('45,00'), findsOneWidget);
    expect(textContaining('12,50'), findsOneWidget);
    // L2-103: the rows and the sources say the app's words and the name as
    // written; never the stored direction or currency code.
    expect(find.text('Eczane · Gider'), findsNWidgets(2));
    expect(textContaining('45,00 · Eczane · Gider'), findsOneWidget);
    expect(textContaining('out'), findsNothing);
    expect(textContaining('TRY'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  test('L2-095: money with the digits of the app\'s currency table', () {
    expect(answerMoney(1500, 'JPY', 'en'), '¥1,500');
    expect(answerMoney(1500, 'IQD', 'en'), contains('1.500'));
    expect(answerMoney(1500, 'AFN', 'en'), contains('15.00'));
    expect(answerMoney(1500, 'XYZ', 'en'), isNull);
  });

  testWidgets('L2-095: two currencies give no total', (tester) async {
    areas();
    Map<String, Object?> spent(int minor, String currency) => {
      'amountMinor': minor,
      'currency': currency,
      'direction': 'out',
      'category': 'Eczane',
    };
    await put('m1', 'movement', spent(4500, 'TRY'));
    await put('m2', 'movement', spent(1250, 'EUR'));
    await pumpApp(tester);
    await type(tester, 'eczane');
    expect(find.byKey(const ValueKey('record-hit-m1')), findsOneWidget);
    expect(find.byKey(const ValueKey('record-answer-total')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hits that are only close stand apart under their own line and '
      'are not counted', (tester) async {
    areas();
    SearchHit hit(String ref, {bool byMeaning = false, bool near = false}) =>
        SearchHit(
          ref: ref,
          kind: 'memory',
          day: 20261216,
          areas: 0,
          body: ref,
          byMeaning: byMeaning,
          near: near,
        );
    await pumpApp(
      tester,
      hits: [
        hit('a'),
        hit('b'),
        hit('c', byMeaning: true),
        hit('d', near: true),
      ],
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    await type(tester, 'sahil');
    final s = LifeStrings.of(tester.element(find.byType(RecordSearchTab)));
    expect(find.text(l10n.searchTabRecords(2)), findsOneWidget);
    expect(find.text(s.searchResultCount(2)), findsOneWidget);
    expect(find.text(l10n.searchRecordRelated), findsOneWidget);
    double top(String key) => tester.getTopLeft(find.byKey(ValueKey(key))).dy;
    expect(top('record-hit-b'), lessThan(top('record-hits-related')));
    expect(top('record-hits-related'), lessThan(top('record-hit-c')));
    expect(top('record-hit-c'), lessThan(top('record-hit-d')));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a whole question finds only close hits: no count, no '
      '"nothing found"', (tester) async {
    areas();
    await pumpApp(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    await type(tester, 'when did I go to sahilde');
    final s = LifeStrings.of(tester.element(find.byType(RecordSearchTab)));
    expect(find.byKey(const ValueKey('record-hit-walk')), findsOneWidget);
    expect(find.byKey(const ValueKey('record-hits-related')), findsOneWidget);
    // On the tab and above the rows.
    expect(find.text(l10n.searchRecordRelated), findsNWidgets(2));
    expect(find.text(l10n.searchTabRecords(0)), findsNothing);
    for (final n in [0, 1, 2]) {
      expect(find.text(s.searchResultCount(n)), findsNothing);
    }
    expect(find.text(l10n.searchNoResultsMessage), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('relationships off: no hit, no chip, no word of it', (
    tester,
  ) async {
    areas(relationships: false);
    await pumpApp(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    await type(tester, 'ışıl');
    expect(find.byKey(const ValueKey('record-hit-walk')), findsNothing);
    expect(find.byKey(const ValueKey('record-hit-other')), findsNothing);
    expect(textContaining('Işıl'), findsNothing);
    expect(find.text(l10n.settingsMemoryCategoryRelationships), findsNothing);
    expect(find.text(l10n.lifeModuleHealth), findsOneWidget);
    // The tab counts only what is shown.
    expect(find.text(l10n.searchTabRecords(0)), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a record of an area that is off now opens as gone', (
    tester,
  ) async {
    areas(relationships: false);
    await pumpApp(tester, start: recordSearchPath('walk'));
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    expect(find.text(l10n.searchRecordGone), findsOneWidget);
    expect(textContaining('sahil'), findsNothing);
    expect(
      find.byKey(const ValueKey('record-entity-person:p-isil')),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a record that is gone or unknown opens as gone', (tester) async {
    areas();
    await pumpApp(tester, start: recordSearchPath('nothing-here'));
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    expect(find.text(l10n.searchRecordGone), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
