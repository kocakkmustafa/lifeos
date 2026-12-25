// L2-093 r6: the real search screen finds a subscription and a routine saved
// in the app's own tables, with the start's own binding line, and opens
// them; without that line they are not found.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/old_records_search_binding.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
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
}
