// L2-101 through the real binding: the period card's AI part sends only the
// approved menu (no value, no record, no word of the person) through the
// app's AI gateway client, the model only picks, and every number shown is
// computed again from its records, with its sources one by one. What cannot
// be proved is not said.
import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/period_narrator_binding.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/sourced_answer.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/period_ai_switch.dart';
import 'package:lifeos/features/brain/domain/period_digest.dart';
import 'package:lifeos/features/brain/presentation/period_ai_summary.dart';
import 'package:lifeos/features/brain/presentation/period_summary_card.dart';
import 'package:lifeos/features/search/records/record_search_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';

final _now = DateTime(2026, 12, 24, 12);
const _metadata = {
  'policyVersion': '30000000-0000-4000-8000-000000000001',
  'provider': 'synthetic',
  'model': 'fixture',
  'consentVersion': 'ai-text-v2',
  'dailyRequests': 2,
  'maxInputBytes': 4000,
};

late AppDatabase db;
late SearchIndex index;
late List<http.Request> requests;

/// What the model answers for the menu it was sent.
late FutureOr<Object?> Function(String prompt) model;

/// When set, the fixture server answers the request with this status.
int? failWith;

/// When set, reading the areas fails (a broken store).
bool areasFail = false;

final _owner = StateProvider<String>((_) => 'acct:a');
final _mask = StateProvider<int>((_) => SearchSensitive.all);

Future<void> put(
  String id,
  Map<String, Object?> payload, {
  String kind = 'measurement',
  String owner = 'acct:a',
  String day = '2026-12-22',
  bool deleted = false,
}) => db
    .into(db.records)
    .insertOnConflictUpdate(
      RecordsCompanion.insert(
        id: id,
        ownerRef: Value(owner),
        sourceRef: 'new/$id',
        kind: kind,
        kindVersion: 2,
        occurredAt: 0,
        recordedAt: 1,
        localDay: day,
        utcOffsetMinutes: 180,
        source: 'test',
        deleted: Value(deleted),
        payload: jsonEncode(payload),
      ),
    );

Map<String, Object?> sleep(num hours) => {
  'metric': 'sleep',
  'unit': 'hours',
  'value': hours,
};

/// The id of the menu line of [op] in [prompt].
String idOf(String prompt, String op) => RegExp(
  '^(f\\d+): .*op=$op\\b',
  multiLine: true,
).firstMatch(prompt)!.group(1)!;

String pickOf(List<String> ids) => jsonEncode({'pick': ids});

AiGatewayClient gateway() => AiGatewayClient(
  enabled: true,
  endpoint: Uri.https('fixture.invalid', '/ai-gateway'),
  publishableKey: 'public-fixture',
  client: MockClient((request) async {
    requests.add(request);
    if (request.method == 'GET') {
      return http.Response(jsonEncode(_metadata), 200);
    }
    if (failWith case final int status) {
      return http.Response(jsonEncode({'error': 'unavailable'}), status);
    }
    final body = jsonDecode(request.body) as Map<String, Object?>;
    final result = await model(body['text']! as String);
    return http.Response(jsonEncode({'id': body['id'], 'result': result}), 200);
  }),
  session: () => const AiGatewaySession(
    '10000000-0000-4000-8000-000000000001',
    '20000000-0000-4000-8000-000000000001',
    'synthetic-access-token',
  ),
  epoch: () => 0,
  isWiping: () => false,
  consentAllows: (_, _) => true,
);

Future<void> pump(
  WidgetTester tester, {
  LifeDomain area = LifeDomain.health,
  SummaryPeriodKind period = SummaryPeriodKind.week,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        searchIndexProvider.overrideWithValue(index),
        searchOwnerProvider.overrideWith(
          (ref) => (owner: ref.watch(_owner), lifetime: 0),
        ),
        searchAreasOnProvider.overrideWith((ref) async {
          final mask = ref.watch(_mask);
          if (areasFail) throw StateError('store');
          return mask;
        }),
        periodSummaryNowProvider.overrideWithValue(() => _now),
        // The app's gateway client over a fixture server; the narrator is
        // the real binding (periodNarratorProvider is not overridden).
        aiGatewayClientProvider.overrideWithValue(gateway()),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: PeriodAiSummary(area: area, period: period),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

ProviderContainer container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(PeriodAiSummary)));

/// Lets the database, the index and the fixture server run (real time).
Future<void> settle(WidgetTester tester, [int rounds = 12]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}

Future<void> askAndConsent(WidgetTester tester, {bool consent = true}) async {
  await tester.tap(find.byKey(const ValueKey('period-ai-ask')));
  final button = find.text(consent ? 'I consent, send' : 'Cancel');
  for (var i = 0; i < 50 && button.evaluate().isEmpty; i++) {
    await settle(tester, 1);
  }
  await tester.tap(button);
  await settle(tester, 20);
  await tester.pumpAndSettle();
}

List<String> posted() => [
  for (final r in requests)
    if (r.method == 'POST')
      (jsonDecode(r.body) as Map<String, Object?>)['text']! as String,
];

void main() {
  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    requests = [];
    failWith = null;
    areasFail = false;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    index = SearchIndex(DatabaseSearchRecordSource(db));
    await put('s1', sleep(6));
    await put('s2', sleep(8), day: '2026-12-23');
    await put('n1', {
      'title': 'gizli not',
      'note': 'kimse bilmesin',
    }, kind: 'event');
    model = (prompt) => pickOf([idOf(prompt, 'average')]);
  });

  tearDown(() async {
    index.dispose();
    await db.close();
  });

  test('the switch is off and the binding is the gateway', () {
    expect(kPeriodAiSummary, isFalse);
    final c = ProviderContainer(
      overrides: [aiGatewayClientProvider.overrideWithValue(gateway())],
    );
    addTearDown(c.dispose);
    expect(c.read(periodNarratorProvider), isA<GatewayPeriodNarrator>());
  });

  testWidgets('a picked figure, computed here, labelled, with sources', (
    tester,
  ) async {
    await tester.runAsync(() => pump(tester));
    await askAndConsent(tester);

    // Only the menu went out: no value, no record id, no word of the person.
    final sent = posted().single;
    expect(sent, contains('metric=sleep'));
    for (final secret in ['s1', 's2', 'n1', 'gizli', 'kimse', '6', '8', '7']) {
      expect(sent, isNot(contains(secret)), reason: secret);
    }

    expect(find.byKey(const ValueKey('period-ai-label')), findsOneWidget);
    expect(find.text('Sleep: 7 on average'), findsOneWidget);
    await tester.tap(find.text('Sleep: 7 on average'));
    await tester.pumpAndSettle();
    expect(find.text('Sources: 2 records'), findsOneWidget);
    expect(find.textContaining('· 6'), findsOneWidget);
    expect(find.textContaining('· 8'), findsOneWidget);
  });

  testWidgets('the model states a number of its own: nothing is said', (
    tester,
  ) async {
    model = (prompt) => 'You slept 9 hours on average. ${pickOf(['f1'])}';
    await tester.runAsync(() => pump(tester));
    await askAndConsent(tester);
    expect(find.byKey(const ValueKey('period-ai-nothing')), findsOneWidget);
    expect(find.textContaining('9'), findsNothing);
    expect(find.byKey(const ValueKey('period-ai-lines')), findsNothing);
  });

  testWidgets('a pick outside the menu: nothing is said', (tester) async {
    model = (prompt) => pickOf(['f77']);
    await tester.runAsync(() => pump(tester));
    await askAndConsent(tester);
    expect(find.byKey(const ValueKey('period-ai-nothing')), findsOneWidget);
  });

  testWidgets('a record changed while the model answered: nothing', (
    tester,
  ) async {
    model = (prompt) async {
      await put('s2', sleep(10), day: '2026-12-23');
      return pickOf([idOf(prompt, 'average')]);
    };
    await tester.runAsync(() => pump(tester));
    await askAndConsent(tester);
    expect(find.byKey(const ValueKey('period-ai-nothing')), findsOneWidget);
    expect(find.textContaining('on average'), findsNothing);
  });

  testWidgets('another account while the model answered: dropped', (
    tester,
  ) async {
    model = (prompt) {
      container(tester).read(_owner.notifier).state = 'acct:b';
      return pickOf([idOf(prompt, 'average')]);
    };
    await tester.runAsync(() => pump(tester));
    await askAndConsent(tester);
    expect(find.textContaining('on average'), findsNothing);
    expect(find.byKey(const ValueKey('period-ai-ask')), findsOneWidget);
  });

  testWidgets('the area turned off while the model answered: dropped', (
    tester,
  ) async {
    model = (prompt) {
      container(tester).read(_mask.notifier).state = SearchSensitive.finance;
      return pickOf([idOf(prompt, 'average')]);
    };
    await tester.runAsync(() => pump(tester));
    await askAndConsent(tester);
    expect(find.textContaining('on average'), findsNothing);
    expect(find.byKey(const ValueKey('period-ai-ask')), findsOneWidget);
  });

  for (final change in ['area off', 'another account']) {
    testWidgets('lines already shown go at once: $change', (tester) async {
      await tester.runAsync(() => pump(tester));
      await askAndConsent(tester);
      expect(find.text('Sleep: 7 on average'), findsOneWidget);
      final c = container(tester);
      if (change == 'area off') {
        c.read(_mask.notifier).state = SearchSensitive.finance;
      } else {
        c.read(_owner.notifier).state = 'acct:b';
      }
      await settle(tester, 4);
      expect(find.text('Sleep: 7 on average'), findsNothing);
      expect(find.byKey(const ValueKey('period-ai-label')), findsNothing);
    });
  }

  testWidgets('money: a sum with its currency, each source its amount', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await put('m1', {
        'amountMinor': 4500,
        'currency': 'TRY',
        'direction': 'out',
        'note': 'gizli not',
      }, kind: 'movement');
      await put('m2', {
        'amountMinor': 1250,
        'currency': 'TRY',
        'direction': 'out',
      }, kind: 'movement');
    });
    model = (prompt) => pickOf([idOf(prompt, 'sum'), idOf(prompt, 'count')]);
    await tester.runAsync(() => pump(tester, area: LifeDomain.finance));
    await askAndConsent(tester);
    final sent = posted().single;
    expect(sent, contains('currency=TRY'));
    for (final secret in ['4500', '1250', '57', 'gizli', 'm1', 'm2']) {
      expect(sent, isNot(contains(secret)), reason: secret);
    }
    final total = find.textContaining('57.50');
    expect(total, findsOneWidget);
    expect(find.textContaining('Expense'), findsNWidgets(2));
    expect(find.text('Expense, number of records: 2'), findsOneWidget);
    await tester.tap(total);
    await tester.pumpAndSettle();
    expect(find.textContaining('45.00'), findsOneWidget);
    expect(find.textContaining('12.50'), findsOneWidget);
    await tester.tap(find.text('Expense, number of records: 2'));
    await tester.pumpAndSettle();
    // The sources of a count are named in the app's words, never by the
    // words of the record.
    expect(find.textContaining('gizli'), findsNothing);
    expect(find.textContaining('· Expense'), findsNWidgets(2));
  });

  testWidgets('the gateway fails: its text, and asking again works', (
    tester,
  ) async {
    failWith = 503;
    await tester.runAsync(() => pump(tester));
    await askAndConsent(tester);
    expect(find.byKey(const ValueKey('period-ai-failed')), findsOneWidget);
    failWith = null;
    await askAndConsent(tester);
    expect(find.text('Sleep: 7 on average'), findsOneWidget);
  });

  testWidgets('a broken store: nothing is said, nothing sent', (tester) async {
    areasFail = true;
    await tester.runAsync(() => pump(tester));
    await tester.tap(find.byKey(const ValueKey('period-ai-ask')));
    await settle(tester, 20);
    expect(find.byKey(const ValueKey('period-ai-nothing')), findsOneWidget);
    expect(find.byKey(const ValueKey('period-ai-ask')), findsOneWidget);
    expect(requests, isEmpty);
  });

  testWidgets('a record saved anywhere: the lines go', (tester) async {
    await tester.runAsync(() => pump(tester));
    await askAndConsent(tester);
    expect(find.text('Sleep: 7 on average'), findsOneWidget);
    container(tester).read(appRefreshProvider.notifier).bump();
    await settle(tester, 4);
    expect(find.text('Sleep: 7 on average'), findsNothing);
  });

  group('words and days', () {
    test('money with the digits of its currency', () {
      ProvedFigure money(num v, String c) => ProvedFigure(
        op: AnswerOp.sum,
        value: v,
        refs: const ['x'],
        field: kMoneyField,
        currency: c,
      );
      expect(periodAiValue(money(5750, 'TRY'), 'en'), contains('57.50'));
      expect(periodAiValue(money(5750, 'JPY'), 'en'), contains('5,750'));
      expect(periodAiValue(money(5750, 'JPY'), 'en'), isNot(contains('.')));
      expect(periodAiValue(money(5750, 'KWD'), 'en'), contains('5.750'));
      expect(periodAiValue(money(5750, 'XQQ'), 'en'), isNull);
    });

    test('the week starts on Monday, the month on its first day', () {
      expect(periodAiDays(SummaryPeriodKind.week, DateTime(2026, 12, 21, 9)), (
        20261221,
        20261221,
      ));
      expect(periodAiDays(SummaryPeriodKind.week, DateTime(2026, 12, 27, 23)), (
        20261221,
        20261227,
      ));
      expect(
        periodAiDays(SummaryPeriodKind.month, DateTime(2026, 12, 1, 0, 5)),
        (20261201, 20261201),
      );
      expect(periodAiDays(SummaryPeriodKind.month, DateTime(2026, 12, 24)), (
        20261201,
        20261224,
      ));
    });
  });

  testWidgets('no consent: nothing is sent', (tester) async {
    await tester.runAsync(() => pump(tester));
    await askAndConsent(tester, consent: false);
    expect(posted(), isEmpty);
    expect(find.byKey(const ValueKey('period-ai-ask')), findsOneWidget);
  });

  testWidgets('another owner\'s records: nothing to send', (tester) async {
    await tester.runAsync(() async {
      // The same id under another owner is another record: the own ones go.
      await db.delete(db.records).go();
      await put('s1', sleep(6), owner: 'acct:b');
      await put('s2', sleep(8), owner: 'acct:b', day: '2026-12-23');
      await pump(tester);
    });
    await tester.tap(find.byKey(const ValueKey('period-ai-ask')));
    await settle(tester, 20);
    expect(find.byKey(const ValueKey('period-ai-nothing')), findsOneWidget);
    expect(requests, isEmpty);
  });

  testWidgets('an area the structure cannot tell has no AI part', (
    tester,
  ) async {
    await tester.runAsync(() => pump(tester, area: LifeDomain.life));
    expect(find.byKey(const ValueKey('period-ai-ask')), findsNothing);
  });
}
