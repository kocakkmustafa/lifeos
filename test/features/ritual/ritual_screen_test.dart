// L2-102 — the morning and evening ritual through the app's real router
// (buildAppRouter with the switch passed in), the real start of the write
// gate (StoryBindingHarness), the real confirm strip and the real ledger in
// the encrypted personal meta box. The clock is passed in: no test compares
// a fixed day with the real clock. Invented values only.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/story/story_origin_memory.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/brain/presentation/related_records_line.dart';
import 'package:lifeos/features/chat/chat_entry.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/ritual/ritual_providers.dart';
import 'package:lifeos/features/ritual/ritual_screen.dart';
import 'package:lifeos/features/story/confirm_strip_hook.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/di/story_binding_harness.dart';

const _a = storyBindingOwnerA;
const _spent = 'markette 250 dolar harcadım';

class _App {
  _App(this.container, this.router);
  final ProviderContainer container;
  final GoRouter router;
  String get top =>
      router.routerDelegate.currentConfiguration.last.matchedLocation;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late DateTime now;

  /// Whether [h] still has to be taken down after the test.
  var harnessUp = false;
  const ledger = PersonalMetaRitualLedger();

  setUp(() async {
    await h.setUp();
    harnessUp = true;
    // A set-up adult: the router's first-start gates pass.
    await HiveService.writeAgeDeclaration('adult');
    await HiveService.writeMedicalDisclaimerAccepted(true);
    await HiveService.writeOnboardingCompleted(true);
    PersonalMetaRitualLedger.debugReset();
    PersonalMetaOriginStore.debugReset();
    debugRitualOn = true;
    debugChatEntries = [];
  });

  tearDown(() async {
    debugRitualOn = false;
    debugChatEntries = null;
    PersonalMetaRitualLedger.debugReset();
    if (harnessUp) await h.tearDown();
    harnessUp = false;
  });

  /// A test on the real app: the tree and the providers end inside the
  /// test, so the due slot's timer does not outlive it.
  _App? current;
  void ritualTest(String name, Future<_App> Function(WidgetTester t) body) {
    testWidgets(name, (t) async {
      current = null;
      try {
        await body(t);
      } finally {
        // Also after a failed expectation: a timer or listener left alive
        // would hold the database open past the harness's tear-down.
        final app = current;
        current = null;
        if (app != null) {
          await t.pumpWidget(const SizedBox());
          app.container.dispose();
          app.router.dispose();
          await settle(t);
          // A box write or a database step begun on the test's fake clock
          // ends only while it is pumped: the harness is taken down here,
          // pumped, and has nothing left to wait for afterwards.
          var closed = false;
          harnessUp = false;
          unawaited(h.tearDown().then((_) => closed = true));
          for (var i = 0; i < 1000 && !closed; i++) {
            await t.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 10)),
            );
            await t.pump(const Duration(milliseconds: 50));
          }
          expect(closed, isTrue, reason: 'the harness is down');
        }
      }
      // A hang ends as a failure, not as a stalled run.
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  /// A read of the database or the box outside the fake clock of the test.
  /// The tree is pumped meanwhile: a box write begun on the fake clock ends
  /// only then, and a read that waits for it alone would wait for ever.
  Future<T> real<T>(WidgetTester t, Future<T> Function() read) async {
    ({T value})? out;
    Object? failed;
    await t.runAsync(() async {
      unawaited(
        read().then<void>(
          (v) => out = (value: v),
          onError: (Object e) => failed = e,
        ),
      );
    });
    await until(t, () => out != null || failed != null);
    if (failed case final e?) fail('the read failed: $e');
    expect(out, isNotNull, reason: 'the read ended');
    return out!.value;
  }

  Future<int> journalRows() async =>
      (await h.db.select(h.db.writeJournals).get()).length;

  /// Settles until the ritual has finished what it began: the due slot is
  /// read, the screen shows no spinner and its buttons are open again (they
  /// are closed while the ledger is written). A fixed wait was too short on
  /// a slow machine: the next tap met a closed button and did nothing.
  Future<void> quiet(WidgetTester t) async {
    await settle(t);
    await until(t, () {
      if (current!.container.read(ritualDueProvider).isLoading) return false;
      if (find.byType(CircularProgressIndicator).evaluate().isNotEmpty) {
        return false;
      }
      final send = find.byKey(const ValueKey('ritual-send')).evaluate();
      return send.isEmpty ||
          (send.first.widget as ButtonStyleButton).onPressed != null;
    });
    // What was read last is drawn.
    await settle(t);
  }

  Future<_App> pump(
    WidgetTester t, {
    Set<RitualArea> inUse = const {RitualArea.finance, RitualArea.life},
    bool healthAllowed = false,
    bool related = false,
    bool unreadable = false,
  }) async {
    t.view.physicalSize = const Size(900, 3200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final container = ProviderContainer(
      overrides: [
        ritualClockProvider.overrideWithValue(() => now),
        if (unreadable)
          ritualLedgerProvider.overrideWithValue(
            PersonalMetaRitualLedger(
              isOpen: () => false,
              ensureOpen: () async => false,
            ),
          ),
        relatedRecordsSwitchProvider.overrideWithValue(related),
        ritualAreasProvider.overrideWith((ref) async => inUse),
        ritualHealthAllowedProvider.overrideWithValue((_) => healthAllowed),
        ritualStripProvider.overrideWithValue(
          (owner, clock) => buildStoryStrip(
            activeOwner: owner,
            kinds: StoryKinds.forTest([ExpenseKind()]),
            isUndone: (j) async => (await h.db.select(h.db.writeJournals).get())
                .any((r) => r.undoOf == j && r.status == 'applied'),
            askFirst: (_) async => true,
            clock: clock,
          ),
        ),
        currencyCodeProvider.overrideWith((ref) async => 'USD'),
        aiAvailableProvider.overrideWith((ref) async => false),
        chatPendingStoreProvider.overrideWithValue(
          ChatPendingStore(read: (_) => null, write: (_, _) async {}),
        ),
        currencySymbolProvider.overrideWith((ref) async => r'$'),
        aiGatewayClientProvider.overrideWith(
          (ref) => throw StateError('no network in this test'),
        ),
        assetsListProvider.overrideWith((ref) async => const []),
        healthPlatformServiceProvider.overrideWithValue(
          HealthPlatformServiceStub(),
        ),
      ],
    );
    final router = buildAppRouter(ritualEnabled: true);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          theme: buildAppTheme(),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    final app = current = _App(container, router);
    router.go('/today');
    await quiet(t);
    return app;
  }

  final card = find.byKey(const ValueKey('ritual-today-card'));
  final input = find.byKey(const ValueKey('ritual-input'));

  Future<void> tap(WidgetTester t, Finder f) async {
    await until(t, () => f.evaluate().isNotEmpty);
    await t.ensureVisible(f);
    await t.tap(f);
    await quiet(t);
  }

  Future<void> answer(WidgetTester t, String text) async {
    await t.enterText(input, text);
    await tap(t, find.byKey(const ValueKey('ritual-send')));
  }

  Finder saveButton() => find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('strip-save-'),
  );

  /// Settles until the ritual screen has read its ledger (no spinner).
  Future<void> loaded(WidgetTester t) async {
    final spinner = find.byType(CircularProgressIndicator);
    await quiet(t);
    expect(spinner, findsNothing, reason: 'the ritual screen loaded');
  }

  /// Opens the ritual from the Today card, through the one action.
  Future<void> openFromCard(WidgetTester t, _App app) async {
    await tap(t, card);
    await loaded(t);
    expect(debugChatEntries!.last.origin, ChatEntryOrigin.ritual);
    expect(app.top, startsWith('/ritual/'));
  }

  Future<void> reread(WidgetTester t, _App app) async {
    app.container.invalidate(ritualDueProvider);
    await quiet(t);
  }

  testWidgets('the switch is off in the code, and so is the route', (t) async {
    expect(kRitual, isFalse);
    final router = buildAppRouter(ritualEnabled: false);
    addTearDown(router.dispose);
    expect(
      router.configuration.routes.whereType<GoRoute>().map((r) => r.path),
      isNot(contains('/ritual/:slot')),
    );
  });

  for (final on in const [true, false]) {
    ritualTest('L2-097: past records that share words stand under the answer '
        'field, switch ${on ? 'on' : 'off'}', (t) async {
      SharedPreferences.setMockInitialValues({
        for (final c in MemoryCategoryPreferences.categories)
          MemoryCategoryPreferences.key(c): true,
      });
      await t.runAsync(
        () => HiveService.writeJournalEntries([
          {
            'id': 'j1',
            'date': '2026-01-05T08:00:00.000',
            'title': 'Sabah koşusu',
            'content': 'Parkta koşu yaptım',
          },
        ]),
      );
      now = DateTime(2026, 3, 10, 7, 30);
      final app = await pump(t, related: on);
      await openFromCard(t, app);
      await t.enterText(input, 'yine koşuya çıkacağım');
      await t.pump(const Duration(milliseconds: 400));
      await quiet(t);
      expect(
        find.byKey(const ValueKey('related-entry-j1')),
        on ? findsOneWidget : findsNothing,
      );
      return app;
    });
  }

  ritualTest('morning with two areas: two questions, an answer is its own '
      'strip item, choose writes one journal row on that day, then nothing '
      'is offered again that date', (t) async {
    now = DateTime(2026, 12, 24, 8);
    final app = await pump(t);
    expect(card, findsOneWidget);
    expect(find.byKey(const ValueKey('ritual-card-start')), findsOneWidget);
    await openFromCard(t, app);
    expect(app.top, '/ritual/morning');
    expect(
      await real(
        t,
        () => ledger.status(_a, DateTime(2026, 12, 24), RitualSlot.morning),
      ),
      RitualDayStatus.started,
    );

    expect(find.byKey(const ValueKey('ritual-question-spend')), findsOneWidget);
    await answer(t, _spent);
    // The next question comes after the send, before the choose.
    await shown(t, find.byKey(const ValueKey('ritual-question-intention')));
    expect(
      find.byKey(const ValueKey('ritual-question-intention')),
      findsOneWidget,
    );
    expect(saveButton(), findsOneWidget);
    expect(
      await real(t, journalRows),
      0,
      reason: 'nothing written before a choose',
    );
    await tap(t, saveButton());
    expect(await real(t, journalRows), 1);
    final port = ExpenseMovementPorts.current!;
    expect(await real(t, () => port.spend(_a, '2026-12-24', TotalPeriod.day)), {
      'USD': 25000,
    });

    await tap(t, find.byKey(const ValueKey('ritual-skip')));
    await shown(t, find.byKey(const ValueKey('ritual-done')));
    expect(find.byKey(const ValueKey('ritual-done')), findsOneWidget);
    expect(await real(t, journalRows), 1, reason: 'a skip writes nothing');
    expect(
      await real(
        t,
        () => ledger.status(_a, DateTime(2026, 12, 24), RitualSlot.morning),
      ),
      RitualDayStatus.finished,
    );
    expect(await real(t, () => ledger.answered(_a, DateTime(2026, 12, 24))), {
      RitualQuestion.spend,
      RitualQuestion.intention,
    });

    // Back on Today: no card; the one action (an old notification's tap)
    // opens nothing more than Today.
    app.router.go('/today');
    await reread(t, app);
    expect(card, findsNothing);
    openChatEntry(
      app.container,
      app.router,
      const ChatEntryRequest(origin: ChatEntryOrigin.ritual, ritual: 'morning'),
      launch: true,
    );
    await settle(t);
    expect(app.top, '/today');

    // The evening of the same date leaves out what the morning asked.
    now = DateTime(2026, 12, 24, 18);
    await reread(t, app);
    expect(card, findsOneWidget);
    await openFromCard(t, app);
    expect(app.top, '/ritual/evening');
    expect(find.byKey(const ValueKey('ritual-question-done')), findsOneWidget);
    expect(find.text('Soru 1 / 1'), findsOneWidget);
    return app;
  });

  ritualTest('skip and not today write nothing and mark the ledger; a '
      'second open the same date asks nothing; the hour going back changes '
      'nothing', (t) async {
    now = DateTime(2026, 12, 24, 17, 30);
    final app = await pump(t);
    await openFromCard(t, app);
    await tap(t, find.byKey(const ValueKey('ritual-skip')));
    await tap(t, find.byKey(const ValueKey('ritual-not-today')));
    await shown(t, find.byKey(const ValueKey('ritual-skipped')));
    expect(find.byKey(const ValueKey('ritual-skipped')), findsOneWidget);
    expect(await real(t, journalRows), 0);
    expect(
      await real(
        t,
        () => ledger.status(_a, DateTime(2026, 12, 24), RitualSlot.evening),
      ),
      RitualDayStatus.skipped,
    );
    // Only the skipped question counts as asked; nothing counts the skip.
    expect(await real(t, () => ledger.answered(_a, DateTime(2026, 12, 24))), {
      RitualQuestion.spend,
    });

    // The clocks go back one hour: 17:30 is 16:30, then 17:10 again.
    for (final at in [
      DateTime(2026, 12, 24, 16, 30),
      DateTime(2026, 12, 24, 17, 10),
    ]) {
      now = at;
      app.router.go('/today');
      await reread(t, app);
      expect(card, findsNothing, reason: '$at');
    }
    // Even the route itself asks nothing more this date.
    app.router.go('/ritual/evening');
    await settle(t);
    await loaded(t);
    await shown(t, find.byKey(const ValueKey('ritual-settled')));
    expect(find.byKey(const ValueKey('ritual-settled')), findsOneWidget);
    expect(input, findsNothing);
    // The next morning is a new date.
    now = DateTime(2026, 12, 25, 7);
    app.router.go('/today');
    await reread(t, app);
    expect(card, findsOneWidget);
    return app;
  });

  ritualTest('an answer after midnight goes to the ritual day and says so', (
    t,
  ) async {
    now = DateTime(2026, 12, 24, 23, 40);
    final app = await pump(t);
    await openFromCard(t, app);
    expect(find.byKey(const ValueKey('ritual-day-note')), findsNothing);
    now = DateTime(2026, 12, 25, 0, 20);
    await settle(t);
    await answer(t, _spent);
    await shown(t, find.byKey(const ValueKey('ritual-day-note')));
    expect(find.byKey(const ValueKey('ritual-day-note')), findsOneWidget);
    await tap(t, saveButton());
    final port = ExpenseMovementPorts.current!;
    expect(await real(t, () => port.spend(_a, '2026-12-24', TotalPeriod.day)), {
      'USD': 25000,
    });
    expect(
      await real(t, () => port.spend(_a, '2026-12-25', TotalPeriod.day)),
      isEmpty,
    );
    expect(await real(t, () => ledger.answered(_a, DateTime(2026, 12, 24))), {
      RitualQuestion.spend,
    });
    expect(
      await real(t, () => ledger.answered(_a, DateTime(2026, 12, 25))),
      isEmpty,
    );
    return app;
  });

  ritualTest('a time zone change back over midnight keeps the ritual day; '
      'after 6 hours nothing is taken', (t) async {
    // Years ahead of any wall clock: a check at save that read the wall
    // would take the ritual's day for a future one.
    now = DateTime(2030, 1, 1, 4, 30);
    final app = await pump(t);
    await openFromCard(t, app);
    expect(app.top, '/ritual/morning');
    // The phone moves west: its local time is the evening before.
    now = DateTime(2029, 12, 31, 23, 50);
    await settle(t);
    await answer(t, _spent);
    await tap(t, saveButton());
    final port = ExpenseMovementPorts.current!;
    expect(await real(t, () => port.spend(_a, '2030-01-01', TotalPeriod.day)), {
      'USD': 25000,
    });
    expect(
      await real(t, () => port.spend(_a, '2029-12-31', TotalPeriod.day)),
      isEmpty,
    );

    now = DateTime(2030, 1, 1, 10, 31);
    await answer(t, 'bugün kitap okumak');
    expect(find.byKey(const ValueKey('ritual-ended')), findsOneWidget);
    // Over is over: no switch brings the old day's questions back.
    expect(find.byKey(const ValueKey('ritual-switch')), findsNothing);
    expect(await real(t, journalRows), 1);
    expect(await real(t, () => ledger.answered(_a, DateTime(2030, 1, 1))), {
      RitualQuestion.spend,
    });
    return app;
  });

  ritualTest('another owner sees nothing of A, and an owner change while '
      'open saves nothing', (t) async {
    now = DateTime(2026, 12, 24, 8);
    final app = await pump(t);
    await openFromCard(t, app);
    await tap(t, find.byKey(const ValueKey('ritual-not-today')));
    app.router.go('/today');
    await reread(t, app);
    expect(card, findsNothing);

    ScopeService.setCurrentUserId('user-b');
    await reread(t, app);
    expect(card, findsOneWidget, reason: "B's own morning, not A's");
    await openFromCard(t, app);
    expect(find.byKey(const ValueKey('ritual-question-spend')), findsOneWidget);
    ScopeService.setCurrentUserId('user-a');
    await answer(t, _spent);
    await shown(t, find.byKey(const ValueKey('ritual-other-owner')));
    expect(find.byKey(const ValueKey('ritual-other-owner')), findsOneWidget);
    expect(saveButton(), findsNothing);
    expect(await real(t, journalRows), 0);
    expect(
      await real(
        t,
        () => ledger.answered('acct:user-b', DateTime(2026, 12, 24)),
      ),
      isEmpty,
    );
    return app;
  });

  ritualTest('the owner switches it off on the card and on again on the '
      'screen; off asks nothing', (t) async {
    now = DateTime(2026, 12, 24, 8);
    final app = await pump(t);
    await tap(t, find.byKey(const ValueKey('ritual-card-off')));
    await until(t, () => card.evaluate().isEmpty);
    expect(card, findsNothing);
    expect(await real(t, () => ledger.isOff(_a)), isTrue);
    app.router.go('/ritual/morning');
    await settle(t);
    await loaded(t);
    await shown(t, find.byKey(const ValueKey('ritual-off')));
    expect(find.byKey(const ValueKey('ritual-off')), findsOneWidget);
    expect(input, findsNothing);
    await tap(t, find.byKey(const ValueKey('ritual-switch')));
    await shown(t, input);
    expect(await real(t, () => ledger.isOff(_a)), isFalse);
    expect(input, findsOneWidget);
    app.router.go('/today');
    await reread(t, app);
    expect(card, findsOneWidget);
    expect(find.byKey(const ValueKey('ritual-card-continue')), findsOneWidget);
    return app;
  });

  ritualTest('off and on again after a skipped question asks only what is '
      'left, from its first; a second open of the one action stacks no '
      'second ritual', (t) async {
    now = DateTime(2026, 12, 24, 8);
    final app = await pump(t);
    await openFromCard(t, app);
    await tap(t, find.byKey(const ValueKey('ritual-skip')));
    await shown(t, find.byKey(const ValueKey('ritual-question-intention')));
    expect(
      find.byKey(const ValueKey('ritual-question-intention')),
      findsOneWidget,
    );
    await tap(t, find.byKey(const ValueKey('ritual-switch')));
    await shown(t, find.byKey(const ValueKey('ritual-off')));
    expect(find.byKey(const ValueKey('ritual-off')), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('ritual-switch')));
    await loaded(t);
    expect(t.takeException(), isNull);
    await shown(t, find.byKey(const ValueKey('ritual-question-intention')));
    expect(
      find.byKey(const ValueKey('ritual-question-intention')),
      findsOneWidget,
    );
    expect(find.text('Soru 1 / 1'), findsOneWidget);
    openChatEntry(
      app.container,
      app.router,
      const ChatEntryRequest(origin: ChatEntryOrigin.ritual, ritual: 'morning'),
      launch: false,
    );
    await settle(t);
    final stacked = app.router.routerDelegate.currentConfiguration.matches
        .where((m) => m.matchedLocation.startsWith('/ritual/'));
    expect(stacked, hasLength(1));
    return app;
  });

  ritualTest('after an owner change while open, skip, not today and the '
      'switch mark nothing of the first owner', (t) async {
    now = DateTime(2026, 12, 24, 8);
    final app = await pump(t);
    await openFromCard(t, app);
    ScopeService.setCurrentUserId('user-b');
    await tap(t, find.byKey(const ValueKey('ritual-skip')));
    await shown(t, find.byKey(const ValueKey('ritual-other-owner')));
    expect(find.byKey(const ValueKey('ritual-other-owner')), findsOneWidget);
    expect(
      await real(t, () => ledger.answered(_a, DateTime(2026, 12, 24))),
      isEmpty,
    );
    await shown(t, input);
    expect(await real(t, () => ledger.isOff(_a)), isFalse);
    ScopeService.setCurrentUserId('user-a');
    return app;
  });

  ritualTest('no area in use: one open question; health asked only with '
      'a yes', (t) async {
    now = DateTime(2026, 12, 24, 8);
    final app = await pump(t, inUse: const {});
    await openFromCard(t, app);
    expect(find.byKey(const ValueKey('ritual-question-open')), findsOneWidget);
    expect(find.text('Soru 1 / 1'), findsOneWidget);
    return app;
  });

  ritualTest('health in use with a yes asks about sleep first', (t) async {
    now = DateTime(2026, 12, 24, 8);
    final app = await pump(
      t,
      inUse: const {RitualArea.health},
      healthAllowed: true,
    );
    await openFromCard(t, app);
    expect(find.byKey(const ValueKey('ritual-question-sleep')), findsOneWidget);
    return app;
  });

  ritualTest('a ledger that cannot be read: no card, and the screen says so '
      'instead of asking or saying it is settled', (t) async {
    now = DateTime(2026, 12, 24, 8);
    final app = await pump(t, unreadable: true);
    expect(card, findsNothing);
    app.router.go('/ritual/morning');
    await settle(t);
    await loaded(t);
    await shown(t, find.byKey(const ValueKey('ritual-unreadable')));
    expect(find.byKey(const ValueKey('ritual-unreadable')), findsOneWidget);
    expect(find.byKey(const ValueKey('ritual-settled')), findsNothing);
    expect(find.byKey(const ValueKey('ritual-switch')), findsNothing);
    expect(input, findsNothing);
    return app;
  });

  ritualTest('outside the windows there is no card', (t) async {
    now = DateTime(2026, 12, 24, 13);
    final app = await pump(t);
    expect(card, findsNothing);
    return app;
  });
}

/// Settles until [ready] holds, for at most ten real seconds. The caller
/// still says what it expects: a state that never comes stays a failure.
Future<void> until(WidgetTester t, bool Function() ready) async {
  final spent = Stopwatch()..start();
  while (!ready() && spent.elapsed < const Duration(seconds: 10)) {
    await settle(t);
  }
}

/// Waits for [f] to come; the caller's own expectation follows.
Future<void> shown(WidgetTester t, Finder f) =>
    until(t, () => f.evaluate().isNotEmpty);

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 20; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await t.pump(const Duration(milliseconds: 100));
  }
}
