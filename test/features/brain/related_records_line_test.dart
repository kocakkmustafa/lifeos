// L2-097 — the related past records under the day's journal field: shown
// from the owner's own journal and people, through the real stores, only as
// the memory categories that are on allow; another owner sees nothing of
// them; the switch off shows nothing. Invented words only.
import 'dart:async';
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

  Future<TextEditingController> pump(
    WidgetTester t, {
    bool on = true,
    PastJournalRead? read,
  }) async {
    final c = TextEditingController();
    addTearDown(c.dispose);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          relatedRecordsSwitchProvider.overrideWithValue(on),
          if (read != null) pastJournalReadProvider.overrideWithValue(read),
        ],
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
    // The screen stays open and nothing is typed: gone with the next frame.
    ScopeService.setCurrentUserId('user-b');
    await t.pump();
    expect(find.byKey(const ValueKey('related-records')), findsNothing);
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('related-records')), findsNothing);
  });

  for (final on in const [true, false]) {
    testWidgets('an unreadable people card stops nothing, switch '
        '${on ? 'on' : 'off'}', (t) async {
      SharedPreferences.setMockInitialValues(_allOn);
      await t.runAsync(
        () => Hive.box<dynamic>('lifeos').put(PeopleStore.keyOf('user-a'), [
          {'id': 'broken', 'name': 'Zeynep'},
        ]),
      );
      final c = await pump(t, on: on);
      await say(t, c, 'Bugün yine koşuya çıktım, Zeynep de geldi');
      expect(t.takeException(), isNull);
      expect(find.byType(ErrorWidget), findsNothing);
      expect(
        find.byKey(const ValueKey('related-entry-j1')),
        on ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('the journal is read once a pause: not for a moved caret, not '
      'for a redraw, not with an area off or the switch off', (t) async {
    SharedPreferences.setMockInitialValues(_allOn);
    var reads = 0;
    List<PastJournalEntry> read() {
      reads++;
      return [
        (
          id: 'j1',
          date: DateTime(2026, 12),
          title: 'Sabah koşusu',
          content: 'koşu',
        ),
      ];
    }

    final c = await pump(t, read: read);
    await say(t, c, 'yine koşuya çıktım');
    expect(find.byKey(const ValueKey('related-entry-j1')), findsOneWidget);
    expect(reads, 1);
    c.selection = const TextSelection.collapsed(offset: 3);
    await t.pump(const Duration(milliseconds: 400));
    t.element(find.byType(RelatedRecordsLine)).markNeedsBuild();
    await t.pumpAndSettle();
    expect(reads, 1);

    await t.pumpWidget(const SizedBox());
    final off = await pump(t, on: false, read: read);
    await say(t, off, 'yine koşuya çıktım');
    expect(reads, 1);

    await t.pumpWidget(const SizedBox());
    SharedPreferences.setMockInitialValues(const {
      'memory.sensitive.relationships': true,
    });
    final partly = await pump(t, read: read);
    await say(t, partly, 'yine koşuya çıktım, Zeynep geldi');
    expect(find.byKey(const ValueKey('related-entity-p1')), findsOneWidget);
    expect(reads, 1);
  });

  test('5,000 entries: split once, in slices that let other work run; a '
      'changed entry alone is split again', () async {
    PastJournalEntry entry(int i, [String more = '']) => (
      id: 'e$i',
      date: DateTime(2026).add(Duration(hours: i)),
      title: 'Gün $i',
      content: 'parkta yürüyüş ve uzun bir kahve molası $more' * 3,
    );
    final all = [for (var i = 0; i < 5000; i++) entry(i)];
    final words = RelatedJournalWords();
    var ticks = 0;
    final other = Timer.periodic(Duration.zero, (_) => ticks++);
    final first = await words.of(all, wanted: () => true);
    other.cancel();
    expect(first, hasLength(5000));
    expect(words.split, 5000);
    expect(ticks, greaterThan(10));
    await words.of([entry(0, 'deniz'), ...all.skip(1)], wanted: () => true);
    expect(words.split, 5001);
    // Given up in the middle: no answer.
    words.clear();
    expect(await words.of(all, wanted: () => false), isNull);
    expect(words.split, 5001 + RelatedJournalWords.slice);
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

  for (final (height, keyboard, scale) in const [
    (480.0, 0.0, 1.5),
    (568.0, 253.0, 1.0),
    (568.0, 253.0, 1.3),
    (800.0, 300.0, 2.0),
  ]) {
    testWidgets('the journal screen shows it under its field: height $height, '
        'keyboard $keyboard, text $scale', (t) async {
      SharedPreferences.setMockInitialValues(_allOn);
      t.view.physicalSize = Size(320, height);
      t.view.viewInsets = FakeViewPadding(bottom: keyboard);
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
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: const AiJournalEntryScreen(),
          ),
        ),
      );
      await t.pumpAndSettle();
      final before = t.getSize(find.byType(TextField)).height;
      await t.enterText(find.byType(TextField), 'koşuya çıktım, Zeynep geldi');
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('related-entry-j1')), findsOneWidget);
      // The field keeps its room; it gives only what it has beyond that.
      expect(
        t.getSize(find.byType(TextField)).height,
        greaterThanOrEqualTo(before < 90 ? before : 90),
      );
      expect(t.takeException(), isNull);
    });
  }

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
