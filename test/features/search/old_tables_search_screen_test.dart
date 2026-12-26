// L2-093 r6: the real search screen finds a subscription and a routine saved
// in the app's own tables, with the start's own binding line, and opens
// them; without that line they are not found. r7: a mood note typed into
// the brain likewise, and the opened record leads to where it stands; so does
// an activity of the lifestyle journal (the per-owner boxes) on the real
// screen.
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/old_records_search_binding.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/sources/old_boxes_search_source.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/search/records/record_search_views.dart';
import 'package:lifeos/features/search/search_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

late AppDatabase db;

final int _t = DateTime.utc(2026, 12, 1, 9).millisecondsSinceEpoch ~/ 1000;

Future<void> pumpApp(WidgetTester tester) async {
  final router = GoRouter(
    initialLocation: '/search',
    routes: [
      GoRoute(
        path: '/search',
        builder: (_, _) => const SearchScreen(recordSearch: true),
      ),
      GoRoute(
        path: '/search/record/:id',
        builder: (_, s) => RecordSearchView(id: s.pathParameters['id']!),
      ),
      // r7: the screens a found record stands on.
      for (final place in const [
        '/routines/:id',
        '/finance/subscriptions',
        '/today/mood',
        '/life/lifestyle',
      ])
        GoRoute(path: place, builder: (_, s) => Text('place ${s.uri.path}')),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        searchDataProvider.overrideWith(
          (ref) async => const SearchData(categories: [], entries: []),
        ),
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

void main() {
  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    ScopeService.setCurrentUserId('a');
    SharedPreferences.setMockInitialValues({
      for (final c in MemoryCategoryPreferences.categories)
        MemoryCategoryPreferences.key(c): true,
    });
    // The begun erasures are readable (the start opens this box); while they
    // are not, no old record is shown.
    await Hive.openBox<dynamic>('secure_settings', bytes: Uint8List(0));
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement(
      'INSERT INTO routines (owner_ref, id, module_type, name, frequency, '
      "created_at, updated_at) VALUES ('acct:a', 'r-1', 'health', "
      "'Sabah koşusu', 'daily', $_t, $_t)",
    );
    await db.customStatement(
      'INSERT INTO subscriptions (owner_ref, id, title, amount, currency, '
      "created_at, updated_at) VALUES ('acct:a', 's-1', 'Netflix', 199, "
      "'TRY', $_t, $_t)",
    );
  });

  tearDown(() async {
    unbindOldRecordSearch();
    await Hive.box<dynamic>('secure_settings').close();
    await db.close();
    ScopeService.setCurrentUserId(null);
  });

  testWidgets('with the start\'s binding the screen finds and opens a '
      'subscription and a routine', (tester) async {
    bindOldRecordSearch();
    await pumpApp(tester);
    await type(tester, 'koşusu');
    expect(
      find.byKey(const ValueKey('record-hit-table:routines:r-1')),
      findsOneWidget,
    );
    await type(tester, 'netflix');
    const hit = ValueKey('record-hit-table:subscriptions:s-1');
    expect(find.byKey(hit), findsOneWidget);
    await tester.tap(find.byKey(hit));
    await settle(tester);
    expect(find.byType(RecordSearchView), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is SelectableText && (w.data ?? '').contains('Netflix'),
      ),
      findsOneWidget,
    );
    // r7: the hit leads to the place where it stands.
    await tester.tap(find.byKey(const ValueKey('record-open-place')));
    await settle(tester);
    expect(find.text('place /finance/subscriptions'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('without it they are not found', (tester) async {
    unbindOldRecordSearch();
    await pumpApp(tester);
    await type(tester, 'netflix');
    expect(
      find.byKey(const ValueKey('record-hit-table:subscriptions:s-1')),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('r7: a mood note typed into the brain is found, opened, and '
      'leads to the mood screen', (tester) async {
    final brain = BrainDatabase(NativeDatabase.memory());
    BrainStore.bound = BrainStore(
      repository: DriftBrainRepository(brain),
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (o) => o,
    );
    addTearDown(() async {
      BrainStore.bound = null;
      await brain.close();
    });
    final day = DateTime(2026, 12, 2);
    await tester.runAsync(
      () => BrainStore.bound!.session.repository.upsertCell(
        Cell(
          id: 'mood:2026-12-02',
          family: CellFamily.measurement,
          domain: LifeDomain.health,
          kind: 'mood',
          label: 'Ruh hali',
          occurredAt: day,
          recordedAt: day,
          provenance: Provenance.userStated,
          data: const {'value': 4, 'note': 'sahilde uzun yürüyüş'},
        ),
      ),
    );
    bindOldRecordSearch();
    await pumpApp(tester);
    await type(tester, 'yürüyüş');
    const hit = ValueKey('record-hit-brain:mood:2026-12-02');
    expect(find.byKey(hit), findsOneWidget);
    await tester.tap(find.byKey(hit));
    await settle(tester);
    expect(
      find.byWidgetPredicate(
        (w) => w is SelectableText && (w.data ?? '').contains('yürüyüş'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('record-open-place')));
    await settle(tester);
    expect(find.text('place /today/mood'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('r7: an activity of the lifestyle journal is found, opened, and '
      'leads to the lifestyle screen', (tester) async {
    // The box reader of the start, fed by a lifestyle box of scope 'a'
    // (its real binding and box reads: old_boxes_search_binding_test).
    OldRecordSearch.reader = (db) => OldSourcesTogether([
      OldBoxesSearchSource(
        records: (_, _) => const {},
        erasing: (_) => const {},
        lifestyle: (scope) => [
          if (scope == 'a')
            {
              'id': 'act-1',
              'category': 'hobby',
              'title': 'Seramik atölyesi',
              'notes': 'ilk çanak',
              'createdAtEpochMs': DateTime(
                2026,
                12,
                7,
                15,
              ).millisecondsSinceEpoch,
            },
        ],
      ),
    ]);
    await pumpApp(tester);
    await type(tester, 'seramik');
    const hit = ValueKey('record-hit-box:lifestyle:act-1');
    expect(find.byKey(hit), findsOneWidget);
    await tester.tap(find.byKey(hit));
    await settle(tester);
    expect(
      find.byWidgetPredicate(
        (w) => w is SelectableText && (w.data ?? '').contains('Seramik'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('record-open-place')));
    await settle(tester);
    expect(find.text('place /life/lifestyle'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
