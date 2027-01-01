// The questions of the record search screen test (integration_test/), asked
// here of the search screen over the same invented records.
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/old_records_search_binding.dart';
import 'package:lifeos/app/di/search_language_provider.dart';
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

import '../../../integration_test/helpers/record_search_seed.dart';
import '../../../integration_test/helpers/record_search_steps.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    ScopeService.setCurrentUserId(null);
    SharedPreferences.setMockInitialValues({
      for (final c in MemoryCategoryPreferences.categories)
        MemoryCategoryPreferences.key(c): true,
    });
    await Hive.openBox<dynamic>('secure_settings', bytes: Uint8List(0));
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedSearchRecords(db, DateTime.now());
    bindOldRecordSearch();
  });

  tearDown(() async {
    unbindOldRecordSearch();
    await Hive.box<dynamic>('secure_settings').close();
    await db.close();
  });

  for (final language in recordSearchQuestions.keys) {
    testWidgets('$language: every question shows its records', (tester) async {
      // As on the simulator, where nothing stands in for the keyboard: a
      // field takes text only while it really holds the focus.
      tester.testTextInput.unregister();
      addTearDown(tester.testTextInput.register);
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
            searchLanguageProvider.overrideWithValue(language),
            searchDataProvider.overrideWith(
              (ref) async => const SearchData(categories: [], entries: []),
            ),
          ],
          child: MaterialApp.router(
            locale: Locale(language),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: router,
          ),
        ),
      );
      Future<void> settle() async {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 350));
      }

      await askRecordSearch(tester, language, settle: settle);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
