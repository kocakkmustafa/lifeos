// L2-080 — without any release switch, the chat's answer to a correction or
// deletion it can not do leads on with one tap: to the record itself when
// exactly one fits the words, to the list of its kind when several or none do.
// Another account's record is never opened. Invented values only.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/routes/finance_routes.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/bloodwork_entry_store.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/data/database/app_database.dart'
    show FinanceTransactionData;
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/finance_transactions_screen.dart';
import 'package:lifeos/features/finance/providers/finance_a_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/saved_mood_change.dart';
import 'package:lifeos/features/today/presentation/widgets/day_entry_open.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Days implements DailyEntryRepository {
  _Days(this.entries);
  final List<DailyEntry> entries;

  @override
  Future<Box<Map>> ensureBoxOpen() async =>
      Hive.box<Map>(OwnedRecordStores.habitsBox);

  @override
  List<DailyEntry> listEntriesByDateRange(
    DateTime start,
    DateTime end,
    String? trackerType,
  ) => [
    for (final e in entries)
      if (e.trackerType == trackerType &&
          !e.date.isBefore(start) &&
          !e.date.isAfter(end))
        e,
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The moods by day; only what the chat asks is here.
class _Moods implements SavedMoodChange {
  _Moods(this.days);
  final Map<String, ShownMood> days;

  @override
  Future<ShownMood?> on(String day) async => days[day];
  @override
  Future<String?> wordsOf(ShownMood mood) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final en = AppLocalizationsEn();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  String iso(DateTime d) => d.toIso8601String().substring(0, 10);
  final marker = kBloodMarkers.first;

  FinanceTransactionData tx(
    String id,
    String note, {
    String type = 'expense',
    DateTime? on,
  }) => FinanceTransactionData(
    id: id,
    ownerRef: 'guest',
    date: iso(on ?? yesterday),
    type: type,
    amount: 4,
    category: 'other',
    note: note,
    createdAt: now,
    updatedAt: now,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({
      'gratitude_${iso(today)}_l1': 'morning sun',
    });
    ScopeService.setCurrentUserId(null);
    for (final name in [
      OwnedRecordStores.habitsBox,
      OwnedRecordStores.habitLogsBox,
      OwnedRecordStores.quarterlyPlansBox,
      HealthRecordsStore.boxName,
      BloodworkEntryStore.boxName,
    ]) {
      await Hive.openBox<Map>(name, bytes: Uint8List(0));
    }
    final scope = ScopeService.currentScope();
    await OwnedRecordStores.habits
        .view(scope)
        .put('h1', Habit(id: 'h1', name: 'Reading', createdAt: now).toJson());
    await OwnedRecordStores.quarterlyPlans
        .view(scope)
        .put(
          'p1',
          QuarterlyPlan(
            id: 'p1',
            title: 'Quarter',
            startDate: now.subtract(const Duration(days: 10)),
            endDate: now.add(const Duration(days: 70)),
            goals: [
              QuarterlyGoal(
                id: 'g1',
                title: 'Pages',
                module: 'life',
                targetValue: 12,
              ),
            ],
          ).toJson(),
        );
    await HealthRecordsStore.store.put(scope, 'health_meds_management', {
      'list': [
        {
          'id': 'm1',
          'name': 'Omega',
          'type': 'supplement',
          'dose': '500 mg',
          'createdAt': now.toIso8601String(),
          'updatedAt': now.toIso8601String(),
        },
      ],
    });
    await BloodworkEntryStore.store.put(scope, 'l1', {
      'id': 'l1',
      'markerId': marker.id,
      'value': 90,
      'date': '${iso(today)}T00:00:00.000',
      'savedAt': now.toIso8601String(),
    });
  });
  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await Hive.close();
  });

  Future<void> chat(
    WidgetTester t, {
    List<FinanceTransactionData> txs = const [],
    List<DailyEntry> days = const [],
    Map<String, ShownMood> moods = const {},
    double width = 390,
    double scale = 1,
  }) async {
    t.view.physicalSize = Size(width, 1200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Object? held;
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const ChatPage()),
        GoRoute(
          path: '/:a/:b',
          builder: (_, state) => Scaffold(body: Text('at ${state.uri}')),
        ),
        GoRoute(
          path: '/:a/:b/:c',
          builder: (_, state) => Scaffold(body: Text('at ${state.uri}')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          aiAvailableProvider.overrideWith((ref) async => false),
          chatPendingStoreProvider.overrideWithValue(
            ChatPendingStore(
              read: (_) => held,
              write: (_, v) async => held = v,
            ),
          ),
          currencySymbolProvider.overrideWith((ref) async => '€'),
          currencyCodeProvider.overrideWith((ref) async => 'EUR'),
          budgetsProvider.overrideWith((ref) async => const []),
          dailyEntryRepositoryProvider.overrideWithValue(_Days(days)),
          savedMoodChangeProvider.overrideWithValue(_Moods(moods)),
          financeMonthTransactionsProvider.overrideWith(
            (ref, month) async => [
              for (final x in txs)
                if (DateTime.parse(x.date).month == month.month) x,
            ],
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAppTheme(brightness: Brightness.light),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> say(WidgetTester t, String text) async {
    await t.enterText(find.byKey(const ValueKey('chat-input')), text);
    await t.pump();
    await t.tap(find.byKey(const ValueKey('chat-send')));
    await t.pumpAndSettle();
  }

  Finder button(String kind) => find.byKey(ValueKey('chat-open-$kind'));

  Future<void> press(WidgetTester t, String kind) async {
    await t.ensureVisible(button(kind));
    await t.pumpAndSettle();
    await t.tap(button(kind));
    await t.pumpAndSettle();
  }

  Finder correct() => find.byKey(const Key('saved_record_correct'));

  testWidgets('one expense fits: the button opens that very record', (t) async {
    await chat(
      t,
      txs: [
        tx('a', 'coffee 4 euros'),
        tx('b', 'lunch 4 euros'),
        tx('c', 'coffee 4 euros', on: today),
      ],
    );
    await say(t, "make yesterday's coffee 3 euros");
    expect(find.text(en.routeChangeAsk), findsOneWidget);
    await press(t, 'expense');
    final page = t.widget<FinanceTransactionDetailScreen>(
      find.byType(FinanceTransactionDetailScreen),
    );
    expect(page.tx.id, 'a');
    expect(correct(), findsOneWidget);
    expect(find.byKey(const Key('saved_record_delete')), findsOneWidget);
  });

  ShownMood mood(DateTime day, int value) => (
    owner: 'guest',
    cell: Cell(
      id: 'mood:${iso(day)}',
      family: CellFamily.measurement,
      domain: LifeDomain.health,
      kind: 'mood',
      label: 'mood',
      occurredAt: day,
      recordedAt: now,
      provenance: Provenance.userStated,
      data: {'value': value},
    ),
  );

  for (final (words, day, name) in [
    ("change yesterday's mood to 2", yesterday, 'Good'),
    ("delete yesterday's mood", yesterday, 'Good'),
    ('change my mood to 5', today, 'Bad'),
  ]) {
    testWidgets('"$words" opens the mood of that day', (t) async {
      await chat(
        t,
        moods: {iso(yesterday): mood(yesterday, 4), iso(today): mood(today, 2)},
      );
      await say(t, words);
      await press(t, 'mood');
      expect(
        find.text('${dayEntryDate(t.element(correct()), day)} · $name'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('saved_record_delete')), findsOneWidget);
    });
  }

  testWidgets('no mood on that day: the mood screen', (t) async {
    await chat(t, moods: {iso(today): mood(today, 2)});
    await say(t, "delete yesterday's mood");
    await press(t, 'mood');
    expect(find.text('at /today/mood'), findsOneWidget);
  });

  testWidgets('a movement of a story opens while the story is off', (t) async {
    await chat(t, txs: [tx('stx-${iso(yesterday)}:k', 'coffee')]);
    await say(t, "make yesterday's coffee 3 euros");
    await press(t, 'expense');
    expect(correct(), findsOneWidget);
  });

  testWidgets('two expenses fit alike: the list, never one of them', (t) async {
    await chat(t, txs: [tx('a', 'coffee'), tx('b', 'coffee')]);
    await say(t, "make yesterday's coffee 3 euros");
    await press(t, 'expense');
    expect(find.text('at /finance/transactions'), findsOneWidget);
  });

  testWidgets('no expense fits: the list, not another expense', (t) async {
    await chat(t, txs: [tx('b', 'lunch 4 euros')]);
    await say(t, "make yesterday's coffee 3 euros");
    await press(t, 'expense');
    expect(find.text('at /finance/transactions'), findsOneWidget);
  });

  for (final (words, note) in [
    ('make the coffee 3 euros', 'Taxi to the airport'),
    ('change my lunch to 12 euros', 'Phone change fee'),
    ('make the coffee 3 euros', 'coffee machine repair and long warranty'),
  ]) {
    testWidgets('"$words" does not open "$note"', (t) async {
      await chat(t, txs: [tx('b', note)]);
      await say(t, words);
      await press(t, 'expense');
      expect(find.text('at /finance/transactions'), findsOneWidget);
    });
  }

  testWidgets('money is no habit of the same name', (t) async {
    await chat(t);
    await say(t, 'make the Reading club fee 30 euros');
    expect(button('expense'), findsOneWidget);
    expect(button('habit'), findsNothing);
  });

  testWidgets('"the last" with a name leads to the record it names', (t) async {
    await chat(t, txs: [tx('a', 'coffee')]);
    await say(t, 'delete the last coffee');
    await press(t, 'expense');
    expect(find.byType(FinanceTransactionDetailScreen), findsOneWidget);
  });

  testWidgets('two quick taps open one page', (t) async {
    await chat(t, txs: [tx('a', 'coffee')]);
    await say(t, "make yesterday's coffee 3 euros");
    // The second one comes before the store has answered the first.
    final tap = t
        .widget<InkWell>(
          find.descendant(
            of: button('expense'),
            matching: find.byType(InkWell),
          ),
        )
        .onTap!;
    tap();
    tap();
    await t.pumpAndSettle();
    expect(
      find.byType(FinanceTransactionDetailScreen, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('the released app has a page for the list of money', (t) async {
    expect(
      buildFinanceRoutes().whereType<GoRoute>().map((r) => r.path),
      contains('/finance/transactions'),
    );
  });

  for (final (words, kind, title) in [
    ('make the Omega dose 250 mg', 'med', 'Omega · 500 mg'),
    ('change the goal Pages to 20', 'goal', 'Pages'),
    ('change my habit Reading to 3', 'habit', 'Reading'),
    ('delete the habit Reading', 'habit', 'Reading'),
    ('change the lab ${marker.shortName} to 95', 'lab', marker.shortName),
  ]) {
    testWidgets('"$words" opens the record it names', (t) async {
      await chat(t);
      await say(t, words);
      await press(t, kind);
      expect(correct(), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.textContaining(title),
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('water: the only entry of the day opens, of two the list', (
    t,
  ) async {
    DailyEntry glass(double ml, DateTime d) =>
        DailyEntry(date: d, trackerType: TrackerTypes.hydrationMl, value: ml);
    await chat(
      t,
      days: [glass(300, yesterday), glass(200, today), glass(250, today)],
    );
    await say(t, "change yesterday's water to 500 ml");
    await press(t, 'water');
    expect(find.textContaining('300 ml'), findsOneWidget);
    expect(correct(), findsOneWidget);
    await t.tapAt(const Offset(10, 10));
    await t.pumpAndSettle();
    await say(t, 'change the water to 500 ml');
    await t.tap(button('water').last);
    await t.pumpAndSettle();
    expect(find.text('at /today/health/hydration'), findsOneWidget);
  });

  testWidgets('a kind with nothing saved leads to its list', (t) async {
    await chat(t);
    await say(t, 'change the sleep to 7 hours');
    await press(t, 'sleep');
    expect(find.text('at /today/health/sleep'), findsOneWidget);
  });

  testWidgets('no button where no list can help', (t) async {
    await chat(t);
    await say(t, 'delete the last record');
    expect(
      find.byWidgetPredicate((w) => w.key.toString().contains('chat-open-')),
      findsNothing,
    );
  });

  testWidgets('another account: its records are neither named nor opened', (
    t,
  ) async {
    ScopeService.setCurrentUserId('someone-else');
    await chat(t);
    await say(t, 'delete the habit Reading');
    await press(t, 'habit');
    expect(correct(), findsNothing);
    expect(find.text('at /life/habits'), findsOneWidget);
  });

  testWidgets('narrow screen, double text: the button fits', (t) async {
    await chat(t, width: 320, scale: 2);
    await say(t, 'change the goal Books to 20');
    expect(t.takeException(), isNull);
    await press(t, 'goal');
    expect(find.text('at /life/quarterly-plan'), findsOneWidget);
  });
}
