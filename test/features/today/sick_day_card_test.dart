// L2-103 — the sick day card: a button until the day is marked, one question
// with ticks, two ways to answer; nothing is called without a tap. Read on a
// 320 px screen with double text in every language. Invented values only.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/sick_day.dart';
import 'package:lifeos/features/today/widgets/sick_day_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _Service implements SickDayService {
  SickDayState state = const SickDayState(sick: false);
  final calls = <String>[];
  bool moves = true, fails = false;
  Completer<void>? hold;

  static final plans = [
    for (final n in ['Run', 'Essay'])
      SickDayPlan(id: n, title: n, owner: 'a', putOff: () async => true),
  ];
  static final asking = SickDayState(sick: true, plans: plans);

  @override
  Future<SickDayState> read(DateTime day) async => state;

  @override
  Future<bool> mark(DateTime day, {required bool sick}) async {
    calls.add('mark $sick');
    if (fails) return false;
    state = sick ? asking : const SickDayState(sick: false);
    return true;
  }

  @override
  Future<void> keepAll(DateTime day) async {
    calls.add('keep');
    if (fails) throw StateError('no');
    state = const SickDayState(sick: true, answered: true);
  }

  @override
  Future<bool> putOff(DateTime day, List<SickDayPlan> chosen) async {
    calls.add('put off ${chosen.map((p) => p.id).join(',')}');
    await hold?.future;
    if (moves) {
      state = SickDayState(sick: true, answered: true, putOff: chosen.length);
    }
    return moves;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late _Service service;
  setUp(() => service = _Service());

  Finder key(String k) => find.byKey(Key(k));

  Future<void> show(
    WidgetTester t, {
    Locale locale = const Locale('en'),
    double width = 390,
    double scale = 1,
  }) async {
    t.view.physicalSize = Size(width, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          sickDayServiceProvider.overrideWithValue(service),
          todayDateProvider.overrideWithValue(DateTime(2026, 12, 31)),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(body: ListView(children: const [SickDayCard()])),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('not marked: one button; the mark asks and moves nothing', (
    t,
  ) async {
    await show(t);
    expect(key('sick_day_card'), findsNothing);
    await t.tap(key('sick_day_mark'));
    await t.pumpAndSettle();
    expect(key('sick_day_card'), findsOneWidget);
    expect(find.text('Run'), findsOneWidget);
    expect(find.text('Essay'), findsOneWidget);
    expect(service.calls, ['mark true']);
  });

  testWidgets('puts off only what is ticked, then asks no more', (t) async {
    service.state = _Service.asking;
    await show(t);
    await t.tap(key('sick_day_plan_Essay'));
    await t.pumpAndSettle();
    expect(service.calls, isEmpty);
    await t.tap(key('sick_day_put_off'));
    await t.pumpAndSettle();
    expect(service.calls, ['put off Run']);
    expect(key('sick_day_put_off'), findsNothing);
    expect(find.text('Put off today: 1'), findsOneWidget);
  });

  testWidgets('nothing ticked: there is nothing to put off', (t) async {
    service.state = _Service.asking;
    await show(t);
    for (final n in ['Run', 'Essay']) {
      await t.tap(key('sick_day_plan_$n'));
    }
    await t.pumpAndSettle();
    expect(t.widget<TextButton>(key('sick_day_put_off')).onPressed, isNull);
  });

  testWidgets('keep everything answers without a move', (t) async {
    service.state = _Service.asking;
    await show(t);
    await t.tap(key('sick_day_keep'));
    await t.pumpAndSettle();
    expect(service.calls, ['keep']);
    expect(key('sick_day_keep'), findsNothing);
    expect(key('sick_day_card'), findsOneWidget);
  });

  testWidgets('the mark can be taken back', (t) async {
    service.state = _Service.asking;
    await show(t);
    await t.tap(key('sick_day_unmark'));
    await t.pumpAndSettle();
    expect(service.calls, ['mark false']);
    expect(key('sick_day_mark'), findsOneWidget);
  });

  testWidgets('a second tap while it runs does nothing', (t) async {
    service
      ..state = _Service.asking
      ..hold = Completer<void>();
    await show(t);
    await t.tap(key('sick_day_put_off'));
    await t.pump();
    await t.tap(key('sick_day_put_off'), warnIfMissed: false);
    await t.tap(key('sick_day_keep'), warnIfMissed: false);
    service.hold!.complete();
    await t.pumpAndSettle();
    expect(service.calls, ['put off Run,Essay']);
  });

  testWidgets('what did not work is said, and the question stays', (t) async {
    service
      ..state = _Service.asking
      ..moves = false;
    await show(t);
    await t.tap(key('sick_day_put_off'));
    await t.pumpAndSettle();
    expect(find.textContaining('Not everything could be'), findsOneWidget);
    expect(key('sick_day_keep'), findsOneWidget);
  });

  testWidgets('an answer that was not saved is said', (t) async {
    service
      ..state = _Service.asking
      ..fails = true;
    await show(t);
    final l10n = AppLocalizations.of(t.element(find.byType(SickDayCard)))!;
    await t.tap(key('sick_day_keep'));
    await t.pumpAndSettle();
    expect(find.text(l10n.commonNotSavedSnack), findsOneWidget);
    expect(key('sick_day_keep'), findsOneWidget);
  });

  testWidgets('320 px, double text, every language: nothing runs over', (
    t,
  ) async {
    service.state = _Service.asking;
    for (final l in AppLocalizations.supportedLocales) {
      await show(t, locale: l, width: 320, scale: 2);
      expect(t.takeException(), isNull, reason: '$l');
      for (final b in ['put_off', 'keep', 'unmark']) {
        expect(
          t.getSize(key('sick_day_$b')).height,
          greaterThanOrEqualTo(44),
          reason: '$l $b',
        );
      }
    }
  });
}
