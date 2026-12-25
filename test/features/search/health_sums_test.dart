// L2-103: health sums of the record search. Arithmetic over the person's own
// health records only, through the real index, the real answer provider and
// proveAnswer: one kind, one metric, one unit, or nothing is said. No score,
// no judgement; the card says it is not a medical assessment.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/safety/mentor_limits_switch.dart';
import 'package:lifeos/core/search/health_sums.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/sourced_answer.dart';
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

Future<void> put(String id, String kind, Map<String, Object?> payload) => db
    .into(db.records)
    .insert(
      RecordsCompanion.insert(
        id: id,
        ownerRef: const Value('acct:a'),
        sourceRef: 'new/$id',
        kind: kind,
        kindVersion: 2,
        occurredAt: 0,
        recordedAt: 1,
        localDay: '2026-12-16',
        utcOffsetMinutes: 180,
        source: 'test',
        payload: jsonEncode(payload),
      ),
    );

Map<String, Object?> reading(String metric, num value, String? unit) => {
  'metric': metric,
  'value': value,
  'unit': ?unit,
};

Future<void> pumpApp(WidgetTester tester, {required bool limits}) async {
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
        mentorLimitsOnProvider.overrideWithValue(limits),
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

Finder textContaining(String part) =>
    find.byWidgetPredicate((w) => w is Text && (w.data ?? '').contains(part));

const _card = ValueKey('record-answer-health');

OpenedRecord opened(
  String ref,
  Map<String, Object?> payload, {
  int areas = SearchSensitive.health,
  String kind = 'measurement',
}) => OpenedRecord(
  SearchHit(ref: ref, kind: kind, day: 20261216, areas: areas, body: ref),
  payload,
);

void main() {
  group('with the app', () {
    setUp(() async {
      BackupLifecycle.debugResetForTesting();
      ScopeService.setCurrentUserId('a');
      db = AppDatabase.forTesting(NativeDatabase.memory());
      SharedPreferences.setMockInitialValues({
        MemoryCategoryPreferences.key('health'): true,
        MemoryCategoryPreferences.key('finance'): true,
        MemoryCategoryPreferences.key('relationships'): true,
      });
    });

    tearDown(() async {
      await db.close();
      ScopeService.setCurrentUserId(null);
    });

    test('the switch is off', () => expect(kMentorLimits, isFalse));

    testWidgets('readings of one metric and unit: average, lowest, highest, '
        'each source, and the note; no total for a reading', (tester) async {
      await put('w1', 'measurement', reading('weight', 72.5, 'kg'));
      await put('w2', 'measurement', reading('weight', 70, 'kg'));
      await put('w3', 'measurement', reading('weight', 74, 'kg'));
      await pumpApp(tester, limits: true);
      await type(tester, 'weight');
      expect(find.byKey(_card), findsOneWidget);
      expect(textContaining('Ortalama: 72,2 kg · kayıt: 3'), findsOneWidget);
      expect(
        textContaining('En düşük: 70 kg · en yüksek: 74 kg'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('record-answer-health-total')),
        findsNothing,
      );
      for (final id in ['w1', 'w2', 'w3']) {
        expect(
          find.byKey(ValueKey('record-answer-health-source-$id')),
          findsOneWidget,
        );
      }
      expect(
        find.byKey(const ValueKey('record-answer-health-note')),
        findsOneWidget,
      );
      expect(
        textContaining('tıbbi bir değerlendirme değildir'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('L2-103: the card, the rows and the opened record say the '
        'app\'s words, never a stored id', (tester) async {
      await put('s1', 'measurement', reading('sleep_hours', 7, 'h'));
      await put('s2', 'measurement', reading('sleep_hours', 8.5, 'h'));
      await pumpApp(tester, limits: true);
      await type(tester, 'sleep');
      expect(find.byKey(_card), findsOneWidget);
      expect(textContaining('Ortalama: 7,8 sa · kayıt: 2'), findsOneWidget);
      // Row and source line: "Uyku · 7 sa", in the language's form.
      expect(find.text('Uyku · 7 sa'), findsNWidgets(2));
      expect(find.text('Uyku · 8,5 sa'), findsNWidgets(2));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('record-answer-health-source-s2')),
          matching: find.text('Uyku · 8,5 sa'),
        ),
        findsOneWidget,
      );
      expect(textContaining('sleep'), findsNothing);
      expect(textContaining('_'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('L2-103: a value the app does not know is a plain word, also '
        'in the opened record; a unit without a word is left out', (
      tester,
    ) async {
      await put('g1', 'measurement', {
        ...reading('blood_glucose', 90, 'mg/dL'),
        'note': 'aç karnına',
      });
      await pumpApp(tester, limits: true);
      await type(tester, 'glucose');
      expect(find.text('Diğer · 90 · aç karnına'), findsOneWidget);
      expect(textContaining('glucose'), findsNothing);
      expect(textContaining('mg/dL'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('record-hit-g1')));
      await settle(tester);
      final opened = find.byWidgetPredicate(
        (w) => w is SelectableText && w.data == 'Diğer · 90 · aç karnına',
      );
      expect(opened, findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is SelectableText && (w.data ?? '').contains('glucose'),
        ),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('switch off: the same records show no health sums', (
      tester,
    ) async {
      await put('w1', 'measurement', reading('weight', 72.5, 'kg'));
      await put('w2', 'measurement', reading('weight', 70, 'kg'));
      await pumpApp(tester, limits: false);
      await type(tester, 'weight');
      expect(find.byKey(const ValueKey('record-hit-w1')), findsOneWidget);
      expect(find.byKey(_card), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('two units are never put together', (tester) async {
      await put('w1', 'measurement', reading('weight', 72.5, 'kg'));
      await put('w2', 'measurement', reading('weight', 160, 'lb'));
      await pumpApp(tester, limits: true);
      await type(tester, 'weight');
      expect(find.byKey(const ValueKey('record-hit-w2')), findsOneWidget);
      expect(find.byKey(_card), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a reading without a unit (a score) is not summed', (
      tester,
    ) async {
      await put('s1', 'measurement', reading('stress', 21, null));
      await put('s2', 'measurement', reading('stress', 14, null));
      await pumpApp(tester, limits: true);
      await type(tester, 'stress');
      expect(find.byKey(const ValueKey('record-hit-s1')), findsOneWidget);
      expect(find.byKey(_card), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('the draft and its proof', () {
    test('an old day log with several fields and zeros is never summed', () {
      // Water entered on two days; sleep and calories stand as placeholders.
      Map<String, Object?> day(int water) => {
        'waterMl': water,
        'sleepHours': 0,
        'caloriesConsumed': 0,
      };
      expect(
        proveHealthSums([opened('a', day(250)), opened('b', day(500))]),
        isNull,
      );
      // One field, but a zero in it: a placeholder, not a reading.
      expect(
        proveHealthSums([
          opened('a', {'sleepHours': 7}),
          opened('b', {'sleepHours': 0}),
        ]),
        isNull,
      );
    });

    test('a plan is not a reading; a scale unit is a score', () {
      expect(
        proveHealthSums([
          opened('a', {'durationMinutes': 30}, kind: 'intent'),
          opened('b', {'durationMinutes': 60}, kind: 'intent'),
        ]),
        isNull,
      );
      expect(
        proveHealthSums([
          opened('a', reading('energy', 6, '/10')),
          opened('b', reading('energy', 8, '/10')),
        ]),
        isNull,
      );
      expect(
        proveHealthSums([
          opened('a', reading('spo2', 96, '%')),
          opened('b', reading('spo2', 98, '%')),
        ]),
        isNull,
      );
      // L2-103: a score or a count has no unit the app can say.
      for (final unit in ['score5', 'count', 'points']) {
        expect(
          proveHealthSums([
            opened('a', reading('mood_score', 3, unit)),
            opened('b', reading('mood_score', 4, unit)),
          ]),
          isNull,
          reason: unit,
        );
      }
    });

    test('water adds up: total with its unit', () {
      final records = [
        opened('a', {'waterMl': 250}),
        opened('b', {'waterMl': 500}),
      ];
      final proved = proveHealthSums(records)!;
      final sum = proved.figures.singleWhere((f) => f.op == AnswerOp.sum);
      expect(sum.value, 750);
      expect(healthUnitOf(sum), 'ml');
      final avg = proved.figures.singleWhere((f) => f.op == AnswerOp.average);
      expect(avg.value, 375);
      expect(avg.values, [250, 500]);
    });

    test('a record that also touches money or people is not summed', () {
      expect(
        proveHealthSums([
          opened('a', {'waterMl': 250}),
          opened('b', {
            'waterMl': 500,
          }, areas: SearchSensitive.health | SearchSensitive.finance),
        ]),
        isNull,
      );
      expect(
        proveHealthSums([
          opened('a', {'waterMl': 250}, areas: SearchSensitive.all),
          opened('b', {'waterMl': 500}, areas: SearchSensitive.all),
        ]),
        isNull,
      );
    });

    test('one record, two kinds, two metrics, or a memory fact: silent', () {
      expect(
        proveHealthSums([
          opened('a', {'waterMl': 250}),
        ]),
        isNull,
      );
      expect(
        proveHealthSums([
          opened('a', {'waterMl': 250}),
          opened('b', {'waterMl': 500}, kind: 'event'),
        ]),
        isNull,
      );
      expect(
        proveHealthSums([
          opened('a', reading('weight', 70, 'kg')),
          opened('b', reading('waist', 80, 'kg')),
        ]),
        isNull,
      );
      expect(
        proveHealthSums([
          opened('a', {'waterMl': 250}),
          const OpenedRecord(
            SearchHit(
              ref: 'memory:f',
              kind: 'memory',
              day: 20261216,
              areas: SearchSensitive.health,
              body: 'f',
            ),
            null,
          ),
        ]),
        isNull,
      );
    });

    test('a number without a known field or with a field nobody may read '
        'is silent', () {
      expect(
        proveHealthSums([
          opened('a', {'score': 3}),
          opened('b', {'score': 4}),
        ]),
        isNull,
      );
      expect(
        proveHealthSums([
          opened('a', {'value': 3, 'unit': ' '}),
          opened('b', {'value': 4, 'unit': ' '}),
        ]),
        isNull,
      );
    });
  });
}
