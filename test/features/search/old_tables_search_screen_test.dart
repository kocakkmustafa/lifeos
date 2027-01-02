// L2-093 r6: the real search screen finds a subscription and a routine saved
// in the app's own tables, with the start's own binding line, and opens
// them; without that line they are not found. r7: a mood note typed into
// the brain and an activity of the lifestyle journal (the per-owner boxes)
// likewise. The opened record is deleted there after a question, and leads
// only to a screen that lists it.
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/found_record_delete.dart';
import 'package:lifeos/app/di/old_records_search_binding.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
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

Future<void> pumpApp(
  WidgetTester tester, {
  List<Override> more = const [],
}) async {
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
      // The one place a found memory fact is listed and changed.
      GoRoute(
        path: '/settings/ai-memory',
        builder: (_, s) => Text('place ${s.uri.path}'),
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
        ...more,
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

/// Answers as after the delete of a study session: it can be taken back.
class _Undoable extends FoundRecordDelete {
  _Undoable(super._ref);
  bool back = true;

  /// Whether an undo asked again may still run.
  bool again = true;
  final undone = <(String, String)>[];
  @override
  bool undoable(SearchHit hit) => undone.isEmpty || again;
  @override
  Future<FoundDeleteResult> delete(
    SearchHit hit, {
    required String owner,
  }) async => FoundDeleteResult.deleted;
  @override
  Future<bool> undo(SearchHit hit, {required String owner}) async {
    undone.add((hit.ref, owner));
    return back;
  }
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
    // No screen lists it with a way to change it: it is deleted here. A "no"
    // to the question leaves everything as it is.
    expect(find.byKey(const ValueKey('record-open-place')), findsNothing);
    Future<int> live() async =>
        (await db
                .customSelect(
                  'SELECT COUNT(*) AS n FROM subscriptions '
                  'WHERE deleted_at IS NULL',
                )
                .getSingle())
            .read<int>('n');
    final delete = find.byKey(const ValueKey('record-delete'));
    await tester.tap(delete);
    await settle(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('İptal'));
    await settle(tester);
    expect(await tester.runAsync(live), 1);
    expect(find.byType(RecordSearchView), findsOneWidget);

    await tester.tap(delete);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('record-delete-yes')));
    await settle(tester);
    expect(await tester.runAsync(live), 0);
    // Back at the hits, asked again: it is not among them.
    expect(find.byType(RecordSearchView), findsNothing);
    expect(find.byKey(hit), findsNothing);
    expect(find.text('Silindi.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the question before a course is deleted names its study '
      'records and its weekly goal; another record has its own', (
    tester,
  ) async {
    await db.customStatement(
      'INSERT INTO courses (owner_ref, id, name, type, start_date, '
      'created_at, updated_at) '
      "VALUES ('acct:a', 'c-1', 'Fizik', 'school', '2026-12-01', $_t, $_t)",
    );
    bindOldRecordSearch();
    await pumpApp(tester);
    const also = 'Bu, çalışma kayıtlarını ve haftalık hedefi de siler.';
    for (final (word, ref, says) in [
      ('fizik', 'table:courses:c-1', findsOneWidget),
      ('netflix', 'table:subscriptions:s-1', findsNothing),
    ]) {
      await type(tester, word);
      await tester.tap(find.byKey(ValueKey('record-hit-$ref')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('record-delete')));
      await settle(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.textContaining(also), says);
      expect(find.textContaining(RegExp('[Gg]eri alınamaz')), findsOneWidget);
      await tester.tap(find.text('İptal'));
      await settle(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
    }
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

  testWidgets('r7: a mood note typed into the brain is found and opened, and '
      'leads to no empty form', (tester) async {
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
          label: 'Ruh hâli',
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
    expect(find.byKey(const ValueKey('record-open-place')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('r7: an activity of the lifestyle journal is found and opened, '
      'and leads to no empty form', (tester) async {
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
    expect(find.byKey(const ValueKey('record-open-place')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a subscription deleted elsewhere while its view is open: the '
      'delete says it is gone', (tester) async {
    bindOldRecordSearch();
    await pumpApp(tester);
    await type(tester, 'netflix');
    await tester.tap(
      find.byKey(const ValueKey('record-hit-table:subscriptions:s-1')),
    );
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('record-delete')));
    await settle(tester);
    await tester.runAsync(
      () => db.customStatement(
        "UPDATE subscriptions SET deleted_at = $_t WHERE id = 's-1'",
      ),
    );
    await tester.tap(find.byKey(const ValueKey('record-delete-yes')));
    await settle(tester);
    expect(find.text('Silindi.'), findsNothing);
    expect(find.text('Bu kayıt artık gösterilemiyor.'), findsWidgets);
    expect(find.byKey(const ValueKey('record-delete')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the records are read again while the question is open: the '
      'answer still deletes the one it was asked about', (tester) async {
    bindOldRecordSearch();
    await pumpApp(tester);
    await type(tester, 'netflix');
    const hit = ValueKey('record-hit-table:subscriptions:s-1');
    await tester.tap(find.byKey(hit));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('record-delete')));
    await settle(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(RecordSearchView, skipOffstage: false)),
    );
    container.read(appRefreshProvider.notifier).bump();
    // The view is built without the record while it is read.
    await tester.pump();
    expect(
      find.byKey(const ValueKey('record-delete'), skipOffstage: false),
      findsNothing,
    );
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('record-delete-yes')));
    await settle(tester);
    expect(find.text('Silindi.'), findsOneWidget);
    // Back at the hits, without it.
    expect(find.byType(RecordSearchView), findsNothing);
    expect(find.byKey(hit), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an undo that can never run is said once and not offered '
      'again', (tester) async {
    bindOldRecordSearch();
    late _Undoable deletes;
    await pumpApp(
      tester,
      more: [
        foundRecordDeleteProvider.overrideWith(
          (ref) => deletes = _Undoable(ref)
            ..back = false
            ..again = false,
        ),
      ],
    );
    await type(tester, 'netflix');
    await tester.tap(
      find.byKey(const ValueKey('record-hit-table:subscriptions:s-1')),
    );
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('record-delete')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('record-delete-yes')));
    await settle(tester);
    await tester.tap(find.text('Geri al'));
    await settle(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    expect(deletes.undone, hasLength(1));
    expect(find.text(l10n.storyHistoryNotDone), findsOneWidget);
    expect(find.text('Geri al'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a delete that can be taken back offers it: a tap brings the '
      'record back, a second answer says when it could not', (tester) async {
    bindOldRecordSearch();
    late _Undoable deletes;
    await pumpApp(
      tester,
      more: [
        foundRecordDeleteProvider.overrideWith(
          (ref) => deletes = _Undoable(ref),
        ),
      ],
    );
    const hit = ValueKey('record-hit-table:subscriptions:s-1');
    for (final back in [true, false]) {
      await type(tester, 'netflix');
      await tester.tap(find.byKey(hit));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('record-delete')));
      await settle(tester);
      deletes.back = back;
      await tester.tap(find.byKey(const ValueKey('record-delete-yes')));
      await settle(tester);
      await tester.tap(find.text('Geri al'));
      await settle(tester);
      expect(deletes.undone, [('table:subscriptions:s-1', 'acct:a')]);
      deletes.undone.clear();
      expect(find.text('Geri alındı'), back ? findsOneWidget : findsNothing);
      // Refused: offered again, and a tap asks again.
      expect(find.text('Geri al'), back ? findsNothing : findsOneWidget);
      if (!back) {
        deletes.back = true;
        await tester.tap(find.text('Geri al'));
        await settle(tester);
        expect(deletes.undone, hasLength(1));
        deletes.undone.clear();
        expect(find.text('Geri alındı'), findsOneWidget);
        expect(find.text('Geri al'), findsNothing);
      }
      ScaffoldMessenger.of(
        tester.element(find.byType(Scaffold).first),
      ).clearSnackBars();
      await settle(tester);
    }
    // The offer goes by itself.
    await type(tester, 'netflix');
    await tester.tap(find.byKey(hit));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('record-delete')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('record-delete-yes')));
    await settle(tester);
    expect(find.text('Geri al'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Geri al'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a memory fact opens where it is listed; deleted in the '
      'meantime, it says so and no screen opens', (tester) async {
    final facts = _Facts();
    OldRecordSearch.reader = (db) => facts;
    await pumpApp(tester);
    await type(tester, 'seramik');
    const hit = ValueKey('record-hit-memory:f-1');
    final place = find.byKey(const ValueKey('record-open-place'));
    await tester.tap(find.byKey(hit));
    await settle(tester);
    await tester.tap(place);
    await settle(tester);
    expect(find.text('place /settings/ai-memory'), findsOneWidget);
    GoRouter.of(tester.element(find.text('place /settings/ai-memory'))).pop();
    await settle(tester);

    // Deleted at its place: back here the view says so by itself.
    await tester.tap(place);
    await settle(tester);
    facts.there = false;
    GoRouter.of(tester.element(find.text('place /settings/ai-memory'))).pop();
    await settle(tester);
    expect(find.text('Bu kayıt artık gösterilemiyor.'), findsOneWidget);
    expect(place, findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a memory fact deleted while its view is open: no screen '
      'opens', (tester) async {
    final facts = _Facts();
    OldRecordSearch.reader = (db) => facts;
    await pumpApp(tester);
    await type(tester, 'seramik');
    final place = find.byKey(const ValueKey('record-open-place'));
    await tester.tap(find.byKey(const ValueKey('record-hit-memory:f-1')));
    await settle(tester);
    facts.there = false;
    await tester.tap(place);
    await settle(tester);
    expect(find.text('place /settings/ai-memory'), findsNothing);
    expect(find.text('Bu kayıt artık gösterilemiyor.'), findsOneWidget);
    expect(place, findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}

/// The one memory fact of scope 'a', until it is deleted.
class _Facts implements SearchRecordSource {
  bool there = true;

  @override
  Future<List<RecordRow>> recordsOf(String owner) async => [
    if (there && owner == 'acct:a')
      const RecordRow(
        id: 'memory:f-1',
        ownerRef: 'acct:a',
        sourceRef: 'memory/f-1',
        kind: 'memory',
        kindVersion: 1,
        occurredAt: 0,
        recordedAt: 0,
        localDay: '2026-12-07',
        utcOffsetMinutes: 0,
        source: 'userStated',
        revision: 1,
        deleted: false,
        payload: '{"text":"Seramik seviyor"}',
      ),
  ];

  @override
  Future<String> stampOf(String owner) async => '$there|$owner';
}
