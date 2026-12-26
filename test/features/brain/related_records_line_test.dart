// L2-097 — the related past records under the day's journal field: shown
// from the owner's own journal and people, through the real stores, only as
// the memory categories that are on allow; another owner sees nothing of
// them; the switch off shows nothing. Invented words only.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/features/today/presentation/screens/ai_journal_entry_screen.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/related_records_for_draft.dart';
import 'package:lifeos/features/brain/presentation/related_records_line.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _allOn = {
  'memory.sensitive.health': true,
  'memory.sensitive.finance': true,
  'memory.sensitive.relationships': true,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  final now = DateTime(2026, 12, 24, 21);

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_related_');
    ScopeService.setCurrentUserId('user-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    await HiveService.writeJournalEntries([
      {
        'id': 'j1',
        'date': '2026-12-01T08:00:00.000',
        'title': 'Sabah koşusu',
        'content': 'Parkta koşu yaptım',
      },
    ], scope: 'user-a');
    await Hive.box<dynamic>('lifeos').put(PeopleStore.keyOf('user-a'), [
      {
        'id': 'p1',
        'name': 'Zeynep',
        'isRole': false,
        'createdAt': '2026-11-01T00:00:00.000Z',
        'mentions': <Object>[],
      },
    ]);
  });

  tearDown(() async {
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  Future<TextEditingController> pump(WidgetTester t, {bool on = true}) async {
    final c = TextEditingController();
    addTearDown(c.dispose);
    await t.pumpWidget(
      ProviderScope(
        overrides: [relatedRecordsSwitchProvider.overrideWithValue(on)],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Column(
              children: [
                TextField(controller: c),
                RelatedRecordsLine(draft: c, clock: () => now),
              ],
            ),
          ),
        ),
      ),
    );
    return c;
  }

  Future<void> say(WidgetTester t, TextEditingController c, String s) async {
    c.text = s;
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
  }

  testWidgets('every area on: the past run and the person are shown', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues(_allOn);
    final c = await pump(t);
    await say(t, c, 'Bugün yine koşuya çıktım, Zeynep de geldi');
    expect(find.text('Related records'), findsOneWidget);
    expect(find.byKey(const ValueKey('related-entry-j1')), findsOneWidget);
    expect(find.byKey(const ValueKey('related-entity-p1')), findsOneWidget);
  });

  testWidgets('relationships not answered: no person, no free words', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues(const {
      'memory.sensitive.health': true,
      'memory.sensitive.finance': true,
    });
    final c = await pump(t);
    await say(t, c, 'Bugün yine koşuya çıktım, Zeynep de geldi');
    expect(find.byKey(const ValueKey('related-records')), findsNothing);
  });

  testWidgets('another owner: nothing of A is shown', (t) async {
    SharedPreferences.setMockInitialValues(_allOn);
    final c = await pump(t);
    ScopeService.setCurrentUserId('user-b');
    await say(t, c, 'Bugün yine koşuya çıktım, Zeynep de geldi');
    expect(find.byKey(const ValueKey('related-records')), findsNothing);
    ScopeService.setCurrentUserId('user-a');
    await say(t, c, 'Bugün yine koşuya çıktım, Zeynep geldi');
    expect(find.byKey(const ValueKey('related-entry-j1')), findsOneWidget);
  });

  testWidgets('an entry whose erasure began is not shown', (t) async {
    SharedPreferences.setMockInitialValues(_allOn);
    await t.runAsync(
      () => const CaptureEraseIntents().begin(
        'user-a',
        const CaptureEraseIntent(
          kind: 'journal',
          day: '2026-12-01',
          entryId: 'j1',
        ),
      ),
    );
    final c = await pump(t);
    await say(t, c, 'Bugün yine koşuya çıktım, Zeynep de geldi');
    expect(find.byKey(const ValueKey('related-entry-j1')), findsNothing);
    expect(find.byKey(const ValueKey('related-entity-p1')), findsOneWidget);
  });

  testWidgets('the journal screen shows it under its field, on a small phone '
      'with large text', (t) async {
    SharedPreferences.setMockInitialValues(_allOn);
    t.view.physicalSize = const Size(320, 480);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          relatedRecordsSwitchProvider.overrideWithValue(true),
          aiAvailableProvider.overrideWith((_) async => false),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
          home: const AiJournalEntryScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'koşuya çıktım, Zeynep geldi');
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('related-entry-j1')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('the switch off shows nothing', (t) async {
    SharedPreferences.setMockInitialValues(_allOn);
    final c = await pump(t, on: false);
    await say(t, c, 'Bugün yine koşuya çıktım, Zeynep de geldi');
    expect(find.byKey(const ValueKey('related-records')), findsNothing);
  });

  test('a journal entry counts as every sensitive category', () {
    expect(journalEntrySensitivity().categories, {
      'health',
      'finance',
      'relationships',
    });
    expect(journalEntrySensitivity().allowedBy({'health', 'finance'}), isFalse);
  });
}
