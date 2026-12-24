// FK4 — "Geçen yıl bugün": yalnız o günün kendi kayıtları, kaynağı tarih.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/on_this_day.dart';
import 'package:lifeos/features/brain/domain/past_record_visibility.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/presentation/on_this_day_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  test('bir yıl önceki gün; 29 Şubat → 28 Şubat', () {
    expect(oneYearBefore(DateTime(2026, 11, 2, 9)), DateTime(2025, 11, 2));
    expect(oneYearBefore(DateTime(2028, 2, 29)), DateTime(2027, 2, 28));
    expect(oneYearBefore(DateTime(2027, 3, 1)), DateTime(2026, 3, 1));
  });

  test('o günün metrikleri ve kısaltılmış notları', () {
    final long = 'çok ' * 60;
    final r = onThisDay(
      today: DateTime(2026, 11, 2),
      byKindDay: {
        'sleep': {'2025-11-02': 7, '2025-11-03': 6},
        'mood': {'2025-11-02': 4},
        'steps': {'2025-11-01': 9000},
      },
      kindAreas: const {
        'sleep': {LifeDomain.health},
        'mood': {LifeDomain.health},
        'steps': {LifeDomain.health},
      },
      enabledSensitive: const {'health'},
      routineKinds: const {},
      journal: [
        (date: DateTime(2025, 11, 2, 21), content: 'Denizde yürüdük.'),
        (date: DateTime(2025, 11, 2, 22), content: long),
        (date: DateTime(2025, 11, 2, 23), content: 'üçüncü not'),
        (date: DateTime(2025, 11, 1), content: 'başka gün'),
      ],
    )!;
    expect(r.date, DateTime(2025, 11, 2));
    expect(r.metrics, {'sleep': 7.0});
    expect(r.feelings, {'mood': 4.0});
    expect(r.notes, hasLength(kOnThisDayMaxNotes));
    expect(r.notes.first, 'Denizde yürüdük.');
    expect(r.notes[1].length, lessThanOrEqualTo(kOnThisDayNoteLength + 1));
    expect(r.notes[1], endsWith('…'));
  });

  test('o gün kayıt yoksa yüzey yok', () {
    expect(
      onThisDay(
        today: DateTime(2026, 11, 2),
        byKindDay: {
          'sleep': {'2026-11-01': 7},
        },
        kindAreas: const {
          'sleep': {LifeDomain.health},
        },
        enabledSensitive: const {'health'},
        routineKinds: const {},
        journal: [(date: DateTime(2025, 11, 2), content: '   ')],
      ),
      isNull,
    );
  });

  testWidgets('kart: tarih, metrikler, not ve kaynak', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: OnThisDayCard(
            memory: OnThisDay(
              date: DateTime(2025, 11, 2),
              metrics: const {'sleep': 7},
              notes: const ['Denizde yürüdük.'],
            ),
            view: BrainInsightsView.empty,
          ),
        ),
      ),
    );
    expect(find.textContaining('GEÇEN YIL BUGÜN'), findsOneWidget);
    expect(find.textContaining('2025'), findsOneWidget);
    expect(find.textContaining('Uyku: 7'), findsOneWidget);
    expect(find.text('“Denizde yürüdük.”'), findsOneWidget);
    expect(find.text('Kaynak: o günkü onaylı kayıtların.'), findsOneWidget);
  });

  group('L2-097: health and finance only when the person turned them on', () {
    final today = DateTime(2026, 11, 2);
    const byKindDay = {
      'sleep': {'2025-11-02': 7.0},
      'spend': {'2025-11-02': 120.0},
      'reading': {'2025-11-02': 30.0},
      'mystery': {'2025-11-02': 5.0},
      'mixed': {'2025-11-02': 2.0},
      'mood': {'2025-11-02': 4.0},
    };
    const areas = {
      'sleep': {LifeDomain.health},
      'spend': {LifeDomain.finance},
      'reading': {LifeDomain.education},
      'mixed': {LifeDomain.life, LifeDomain.finance},
      'mood': {LifeDomain.health},
    };
    OnThisDay? run(
      Set<String> enabled, {
      List<({DateTime date, String content})> journal = const [],
    }) => onThisDay(
      today: today,
      byKindDay: byKindDay,
      kindAreas: areas,
      enabledSensitive: enabled,
      routineKinds: const {},
      journal: journal,
    );

    test('off by default: neither health nor finance nor feelings', () {
      final r = run(const {})!;
      expect(r.metrics, {'reading': 30.0});
      expect(r.feelings, isEmpty);
    });

    test('health on shows health and the feelings apart, not finance', () {
      final r = run(const {'health'})!;
      expect(r.metrics, {'reading': 30.0, 'sleep': 7.0});
      expect(r.feelings, {'mood': 4.0});
    });

    test('finance on shows finance and a kind of finance and life', () {
      final r = run(const {'finance'})!;
      expect(r.metrics, {'mixed': 2.0, 'reading': 30.0, 'spend': 120.0});
      expect(r.feelings, isEmpty);
    });

    test('a kind whose area is not known is never shown', () {
      final r = run(const {'health', 'finance', 'relationships'})!;
      expect(r.metrics.keys, isNot(contains('mystery')));
      expect(r.feelings.keys, isNot(contains('mystery')));
    });

    test('a health kind from a habit of the life area stays health', () {
      final r = onThisDay(
        today: today,
        byKindDay: const {
          'sleep': {'2025-11-02': 1.0},
          'weight': {'2025-11-02': 1.0},
          'mood': {'2025-11-02': 1.0},
          'reading': {'2025-11-02': 1.0},
        },
        kindAreas: const {
          'sleep': {LifeDomain.life},
          'weight': {LifeDomain.life},
          'mood': {LifeDomain.life},
          'reading': {LifeDomain.life},
        },
        enabledSensitive: const {},
        routineKinds: const {},
        journal: const [],
      )!;
      expect(r.metrics, {'reading': 1.0});
      expect(r.feelings, isEmpty);
    });

    test('a kind from a habit is health, also in the life area', () {
      OnThisDay? run(Set<String> enabled) => onThisDay(
        today: today,
        byKindDay: const {
          'routine_take_pills': {'2025-11-02': 1.0},
          'reading': {'2025-11-02': 1.0},
        },
        kindAreas: const {
          'routine_take_pills': {LifeDomain.life},
          'reading': {LifeDomain.education},
        },
        routineKinds: const {'routine_take_pills'},
        enabledSensitive: enabled,
        journal: const [],
      );
      expect(run(const {})!.metrics, {'reading': 1.0});
      expect(run(const {'health'})!.metrics, {
        'reading': 1.0,
        'routine_take_pills': 1.0,
      });
    });

    test('a health kind without cells is health, not unknown', () {
      final r = onThisDay(
        today: today,
        byKindDay: const {
          'sleep': {'2025-11-02': 6.0},
        },
        kindAreas: const {},
        enabledSensitive: const {'health'},
        routineKinds: const {},
        journal: const [],
      )!;
      expect(r.metrics, {'sleep': 6.0});
      expect(pastKindAreas('sleep', null, fromRoutine: false), {
        LifeDomain.health,
      });
      expect(
        pastKindAreas('routine_guitar', null, fromRoutine: false),
        isEmpty,
      );
    });

    test('a day with only hidden records gives no card', () {
      expect(
        onThisDay(
          today: today,
          byKindDay: const {
            'sleep': {'2025-11-02': 7.0},
          },
          kindAreas: const {
            'sleep': {LifeDomain.health},
          },
          enabledSensitive: const {},
          routineKinds: const {},
          journal: const [],
        ),
        isNull,
      );
    });

    test('a day with only a feeling gives a card that keeps it apart', () {
      final r = onThisDay(
        today: today,
        byKindDay: const {
          'mood': {'2025-11-02': 2.0},
        },
        kindAreas: const {
          'mood': {LifeDomain.health},
        },
        enabledSensitive: const {'health'},
        routineKinds: const {},
        journal: const [],
      )!;
      expect(r.metrics, isEmpty);
      expect(r.feelings, {'mood': 2.0});
    });
  });

  group('pastRecordVisible', () {
    test('every area must be visible; no area = not known = hidden', () {
      expect(pastRecordVisible(const {}, const {'health', 'finance'}), isFalse);
      expect(pastRecordVisible(const {LifeDomain.life}, const {}), isTrue);
      expect(pastRecordVisible(const {LifeDomain.health}, const {}), isFalse);
      expect(
        pastRecordVisible(const {LifeDomain.health}, const {'finance'}),
        isFalse,
      );
      expect(
        pastRecordVisible(
          const {LifeDomain.health, LifeDomain.vehicle},
          const {'health'},
        ),
        isTrue,
      );
    });

    test('related record sensitivity of areas', () {
      final none = relatedRecordSensitivityOf(const {LifeDomain.education});
      expect(none.known, isTrue);
      expect(none.categories, isEmpty);
      final both = relatedRecordSensitivityOf(const {
        LifeDomain.health,
        LifeDomain.finance,
        LifeDomain.life,
      });
      expect(both.categories, {'health', 'finance'});
      expect(both.allowedBy(const {'health'}), isFalse);
      expect(both.allowedBy(const {'health', 'finance'}), isTrue);
      expect(relatedRecordSensitivityOf(const {}).known, isFalse);
      expect(
        relatedRecordSensitivityOf(
          const {},
        ).allowedBy(const {'health', 'finance', 'relationships'}),
        isFalse,
      );
    });
  });

  testWidgets('L2-097: a feeling is shown only after one more tap', (
    tester,
  ) async {
    Widget card(OnThisDay m) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: OnThisDayCard(memory: m, view: BrainInsightsView.empty),
      ),
    );
    final first = OnThisDay(
      date: DateTime(2025, 11, 2),
      metrics: const {'sleep': 7},
      notes: const [],
      feelings: const {'mood': 4},
    );
    await tester.pumpWidget(card(first));
    expect(find.byKey(const ValueKey('on-this-day-feelings')), findsNothing);
    expect(find.textContaining('Mood'), findsNothing);
    expect(find.text('Show how I felt that day'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('on-this-day-show-feelings')));
    await tester.pump();
    expect(find.byKey(const ValueKey('on-this-day-feelings')), findsOneWidget);
    expect(find.text('Show how I felt that day'), findsNothing);

    // The same day with other feelings (the switch went off and on): the
    // person asks again.
    await tester.pumpWidget(
      card(
        OnThisDay(
          date: DateTime(2025, 11, 2),
          metrics: const {'sleep': 7},
          notes: const [],
        ),
      ),
    );
    expect(find.byKey(const ValueKey('on-this-day-feelings')), findsNothing);
    await tester.pumpWidget(card(first));
    expect(find.byKey(const ValueKey('on-this-day-feelings')), findsNothing);
    expect(
      find.byKey(const ValueKey('on-this-day-show-feelings')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('on-this-day-show-feelings')));
    await tester.pump();

    // Another day starts hidden again.
    await tester.pumpWidget(
      card(
        OnThisDay(
          date: DateTime(2025, 11, 3),
          metrics: const {},
          notes: const [],
          feelings: const {'mood': 2},
        ),
      ),
    );
    expect(find.byKey(const ValueKey('on-this-day-feelings')), findsNothing);
    expect(
      find.byKey(const ValueKey('on-this-day-show-feelings')),
      findsOneWidget,
    );
  });

  testWidgets('L2-097: no feeling, no second step', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: OnThisDayCard(
            memory: OnThisDay(
              date: DateTime(2025, 11, 2),
              metrics: const {'reading': 30},
              notes: const [],
            ),
            view: BrainInsightsView.empty,
          ),
        ),
      ),
    );
    expect(
      find.byKey(const ValueKey('on-this-day-show-feelings')),
      findsNothing,
    );
  });
}
