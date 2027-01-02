// L2-125: the screens of the encrypted sync keys, driven through the real
// root gate, recovery codes and pairing of two phones of one account; only
// the servers are in memory. A start over is told before any pairing, the loss
// of a start over is said in plain words, no key is taken before a code or a
// pairing was checked, and the screens hold with very large text.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/sync_keys_binding.dart';
import 'package:lifeos/app/routes/settings_routes.dart';
import 'package:lifeos/core/services/secure_window.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/sync/sync_pairing.dart';
import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_actions.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_pairing_screens.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_screen.dart';
import 'package:lifeos/features/settings/sync_recovery_code_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Session, User;

import '../../support/sync_pairing_fakes.dart';
import '../../support/sync_root_versions_fakes.dart';

const _user = 'a1250000-0000-4000-8000-0000000000d1';

/// The wrapper rows of the account, with the rule of the next generation.
class _Wrappers implements SyncRecoveryWrapperServer {
  final List<SyncRecoveryWrapperRow> rows = [];

  @override
  Future<SyncRecoveryWrapperHead?> readNewest(String userId) async {
    if (rows.isEmpty) return null;
    final n = rows.reduce((a, b) => a.generation > b.generation ? a : b);
    return SyncRecoveryWrapperHead(n.generation, n.locator, n.keyVersion);
  }

  @override
  Future<List<SyncRecoveryWrapperRow>> readAll(String userId) async =>
      [...rows]..sort((a, b) => b.generation - a.generation);

  @override
  Future<void> insert(SyncRecoveryWrapperRow row) async {
    final newest = rows.isEmpty
        ? 0
        : rows.map((r) => r.generation).reduce((a, b) => a > b ? a : b);
    if (row.generation != newest + 1) throw const SyncRecoveryCodeRaced();
    rows.add(row);
  }

  @override
  Future<void> deleteBelow(String userId, int generation) async {}
}

class _Marks implements SyncRecoveryCodeMarks {
  SyncRecoveryWrapperHead? written;
  int? owed;

  @override
  Future<SyncRecoveryWrapperHead?> readWritten(String userId) async => written;

  @override
  Future<void> writeWritten(
    String userId,
    SyncRecoveryWrapperHead head,
  ) async => written = head;

  @override
  Future<int?> readOwed(String userId) async => owed;

  @override
  Future<void> writeOwed(String userId, int? version) async => owed = version;
}

/// One account on the server side.
class _Account {
  final roots = VersionedRootServer();
  final wrappers = _Wrappers();
  final pairingServer = FakePairingServer(DateTime.now, caller: _user);
}

/// One phone of the account: its own key store and marks.
class _Phone {
  _Phone(this.account, String id, {this.signIn = SyncKeysSignIn.password}) {
    final gate = SyncRootGate(server: account.roots, store: store);
    actions = SyncKeysActions(
      userId: _user,
      deviceLabel: SyncKeysActions.labelOf(id, TargetPlatform.iOS),
      gate: gate,
      codes: SyncRecoveryCodes(
        gate: gate,
        server: account.wrappers,
        deviceId: id,
        marks: marks,
      ),
      pairing: SyncPairing(
        server: account.pairingServer,
        rootServer: account.roots,
        store: store,
        checkCurrent: () {},
      ),
      wrappers: account.wrappers,
      signIn: signIn,
      mayTurnOn: () => syncOff,
      turnOn: () async {
        turnedOn++;
        syncOff = false;
      },
    );
  }

  /// The sync of this phone is not on yet.
  bool syncOff = true;

  /// How often the keys of this phone were seen as set up.
  int turnedOn = 0;

  final _Account account;
  final store = VersionedKeyStore();
  final marks = _Marks();
  final SyncKeysSignIn signIn;
  late final SyncKeysActions actions;
}

Widget _app(Widget home, {SyncKeysActions? actions, double scale = 1}) =>
    ProviderScope(
      key: UniqueKey(),
      overrides: [syncKeysActionsProvider.overrideWith((ref) async => actions)],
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
        home: home,
      ),
    );

final _android = TargetPlatformVariant.only(TargetPlatform.android);

AppLocalizations _l(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;

/// Runs real async work (crypto) and pumps until [finder] shows.
Future<void> _until(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 200; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
  final shown = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data)
      .join(' | ');
  fail('not shown: $finder; shown: $shown');
}

Future<void> _tap(WidgetTester tester, String text) async {
  final f = find.text(text);
  await tester.ensureVisible(f.last);
  await tester.pump();
  await tester.tap(f.last);
  await tester.pump();
}

/// The first phone makes the first root and its code, through the screens.
Future<String> _firstCode(WidgetTester tester, _Phone phone) async {
  await tester.pumpWidget(_app(const SyncKeysScreen(), actions: phone.actions));
  final l = _l(tester);
  await _until(tester, find.byKey(const ValueKey('sync-keys-needs-code')));
  expect(find.text(l.syncKeysNoCode), findsOneWidget);
  await _tap(tester, l.syncKeysNewCode);
  await _until(tester, find.byType(SyncRecoveryCodeScreen));
  final code = tester
      .widget<SyncRecoveryCodeScreen>(find.byType(SyncRecoveryCodeScreen))
      .code
      .text;
  await _tap(tester, l.rk1WroteDown);
  await tester.enterText(
    find.byKey(const ValueKey('recovery-code-typed')),
    code,
  );
  await _tap(tester, l.rk1Check);
  await _until(tester, find.text(l.syncKeysReady));
  await tester.pumpAndSettle();
  return code;
}

void main() {
  late _Account account;
  late _Phone first;
  late _Phone second;

  setUp(() {
    account = _Account();
    first = _Phone(account, 'phone-one-0001');
    second = _Phone(account, 'phone-two-0002');
  });

  testWidgets('switched off (the binding gives nothing): the screen offers '
      'nothing', (tester) async {
    await tester.pumpWidget(_app(const SyncKeysScreen()));
    await tester.pumpAndSettle();
    final l = _l(tester);
    expect(find.text(l.syncKeysSignedOut), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);
  });

  testWidgets('the first phone: a code is asked for first, then the root and '
      'the code are on the server and the phone syncs', (tester) async {
    final code = await _firstCode(tester, first);
    expect(account.roots.claims.keys, [1]);
    expect(account.wrappers.rows, hasLength(1));
    expect(code, isNotEmpty);
    expect(find.text(_l(tester).syncKeysSignInNeeded), findsOneWidget);
  });

  testWidgets('a phone without the root opens with the code; nothing is kept '
      'before the code was checked', (tester) async {
    final code = await _firstCode(tester, first);
    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: second.actions),
    );
    final l = _l(tester);
    await _until(tester, find.text(l.syncNeedsPairing));
    await _tap(tester, l.syncKeysEnterCode);
    await _until(tester, find.byType(SyncKeysOpenScreen));
    final field = find.byKey(const ValueKey('sync-keys-code-field'));
    await tester.enterText(field, 'not-a-code');
    await _tap(tester, l.syncKeysOpen);
    expect(find.text(l.rk1Invalid), findsOneWidget);
    final wrong = SyncRecoveryCodes.makeForTest().text;
    await tester.enterText(field, wrong);
    await _tap(tester, l.syncKeysOpen);
    await _until(tester, find.text(l.syncKeysCodeNoMatch));
    expect(second.store.keys, isEmpty, reason: 'a wrong code keeps nothing');
    expect(second.store.pendings, isEmpty);
    await tester.enterText(field, code);
    await _tap(tester, l.syncKeysOpen);
    await _until(tester, find.text(l.syncKeysOpened));
    expect(second.store.keys.keys, [1]);
  });

  testWidgets('the screen says that the sync is not on yet, on the first '
      'phone and on the next one, and no more once it is', (tester) async {
    final off = find.byKey(const ValueKey('sync-keys-starts-here'));
    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: first.actions),
    );
    await _until(tester, find.byKey(const ValueKey('sync-keys-needs-code')));
    expect(tester.widget<Text>(off).data, _l(tester).syncKeysStartsWithCode);
    await _firstCode(tester, first);
    expect(off, findsNothing);

    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: second.actions),
    );
    await _until(tester, find.text(_l(tester).syncNeedsPairing));
    expect(tester.widget<Text>(off).data, _l(tester).syncKeysStartsWithPairing);

    second.syncOff = false;
    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: second.actions),
    );
    await _until(tester, find.text(_l(tester).syncNeedsPairing));
    expect(off, findsNothing);
  });

  testWidgets('the sync starts on a phone only once its keys are set up: '
      'after the first code, and on the next phone after the code opened '
      'it', (tester) async {
    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: first.actions),
    );
    final l = _l(tester);
    await _until(tester, find.text(l.syncKeysNewCode));
    expect(first.turnedOn, 0);
    final code = await _firstCode(tester, first);
    expect(first.turnedOn, greaterThan(0));

    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: second.actions),
    );
    await _until(tester, find.text(l.syncNeedsPairing));
    expect(second.turnedOn, 0);
    await _tap(tester, l.syncKeysEnterCode);
    await _until(tester, find.byType(SyncKeysOpenScreen));
    await tester.enterText(
      find.byKey(const ValueKey('sync-keys-code-field')),
      code,
    );
    await _tap(tester, l.syncKeysOpen);
    await _until(tester, find.text(l.syncKeysOpened));
    if (find.byType(SyncKeysOpenScreen).evaluate().isNotEmpty) {
      await tester.pageBack();
    }
    await _until(tester, find.text(l.syncKeysSignInNeeded));
    expect(second.turnedOn, greaterThan(0));
  });

  testWidgets('the new phone shows the code only once both keys are known, '
      'and holds the root only after the yes on the old phone', (tester) async {
    await _firstCode(tester, first);
    await tester.pumpWidget(
      _app(
        SyncKeysPairThisScreen(
          actions: second.actions,
          poll: const Duration(milliseconds: 20),
        ),
      ),
    );
    final l = _l(tester);
    await _until(tester, find.text(l.syncKeysPairWaiting));
    expect(find.byKey(const ValueKey('pairing-code')), findsNothing);
    late List<PairingSessionRow> asking;
    await tester.runAsync(() async {
      asking = await first.actions.openRequests();
    });
    expect(asking, hasLength(1));
    late PairingOffer offer;
    await tester.runAsync(() async {
      offer = await first.actions.answer(asking.single.id);
    });
    await _until(tester, find.byKey(const ValueKey('pairing-code')));
    await tester.runAsync(() async {
      expect(await first.actions.lookAt(offer), isTrue);
    });
    final shown = tester.widget<Semantics>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('pairing-code')),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(
      shown.properties.label,
      offer.comparisonCode!.replaceAll(' ', '').split('').join(' '),
    );
    expect(find.text(offer.comparisonCode!), findsOneWidget);
    expect(second.store.keys, isEmpty, reason: 'no key before the yes');
    await tester.runAsync(
      () => first.actions.approve(offer, offer.comparisonCode!),
    );
    await _until(tester, find.text(l.syncKeysPaired));
    expect(second.store.keys.keys, [1]);
  });

  testWidgets('the old phone shows who asks and the same code, and sends '
      'nothing when the codes differ', (tester) async {
    await _firstCode(tester, first);
    late PairingRequest request;
    await tester.runAsync(() async {
      request = await second.actions.request();
    });
    await tester.pumpWidget(
      _app(
        SyncKeysAddPhoneScreen(
          actions: first.actions,
          poll: const Duration(milliseconds: 20),
        ),
      ),
    );
    final l = _l(tester);
    await _until(tester, find.text(l.syncKeysAddWho));
    expect(find.text(second.actions.deviceLabel), findsOneWidget);
    await _tap(tester, second.actions.deviceLabel);
    await _until(tester, find.text(l.syncKeysAddWaiting));
    await tester.runAsync(() async {
      expect(await second.actions.complete(request), PairingProgress.compare);
    });
    await _until(tester, find.text(l.syncKeysSameCode));
    expect(
      find.text(
        l.syncKeysCompareBody(
          request.comparisonCode!,
          second.actions.deviceLabel,
        ),
      ),
      findsOneWidget,
      reason: 'both phones show the same code',
    );
    // Both places by the words around them: a name is letters, a code digits.
    final asks = '“${second.actions.deviceLabel}” asks to open';
    final same = 'shows the same code: ${request.comparisonCode!}';
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            (widget.data ?? '').startsWith(asks) &&
            widget.data!.endsWith(same),
      ),
      findsOneWidget,
      reason: 'the phone is named as the one that asks, the code as the code',
    );
    final spoken = request.comparisonCode!.replaceAll(' ', '').split('');
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            (widget.properties.label ?? '').startsWith(asks) &&
            widget.properties.label!.endsWith('code: ${spoken.join(' ')}'),
      ),
      findsOneWidget,
      reason: 'read out the same way, the code digit by digit',
    );
    await _tap(tester, l.syncKeysNotSame);
    expect(
      find.text('${l.pairingRefusedNotConfirmed} ${l.syncKeysNotSameNext}'),
      findsOneWidget,
    );
    await tester.runAsync(() async {
      expect(await second.actions.complete(request), PairingProgress.compare);
    });
    expect(second.store.keys, isEmpty, reason: 'nothing was sent');
  });

  testWidgets('the old phone adds the new one after the yes', (tester) async {
    await _firstCode(tester, first);
    late PairingRequest request;
    await tester.runAsync(() async {
      request = await second.actions.request();
    });
    await tester.pumpWidget(
      _app(
        SyncKeysAddPhoneScreen(
          actions: first.actions,
          poll: const Duration(milliseconds: 20),
        ),
      ),
    );
    final l = _l(tester);
    await _until(tester, find.text(second.actions.deviceLabel));
    await _tap(tester, second.actions.deviceLabel);
    await tester.runAsync(() => second.actions.complete(request));
    await _until(tester, find.text(l.syncKeysSameCode));
    await _tap(tester, l.syncKeysSameCode);
    await _until(tester, find.text(l.syncKeysAdded));
    await tester.runAsync(() async {
      expect(await second.actions.complete(request), PairingProgress.paired);
    });
    expect(second.store.keys.keys, [1]);
  });

  testWidgets('start over: the code is offered first, the loss is said in '
      'plain words, and nothing happens before the person agreed', (
    tester,
  ) async {
    await _firstCode(tester, first);
    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: second.actions),
    );
    final l = _l(tester);
    await _until(tester, find.text(l.syncKeysStartOver));
    await _tap(tester, l.syncKeysStartOver);
    await _until(tester, find.byType(SyncKeysStartOverScreen));
    await tester.pumpAndSettle();
    expect(find.text(l.syncKeysStartOverFirst), findsOneWidget);
    expect(find.text(l.syncKeysStartOverBody), findsOneWidget);
    final firstY = tester
        .getTopLeft(
          find.widgetWithText(OutlinedButton, l.syncKeysEnterCode).last,
        )
        .dy;
    final lossY = tester
        .getTopLeft(find.byKey(const ValueKey('sync-keys-loss')))
        .dy;
    expect(firstY, lessThan(lossY), reason: 'the code comes before the loss');
    final go = find.widgetWithText(FilledButton, l.syncKeysStartOver);
    expect(tester.widget<FilledButton>(go).onPressed, isNull);
    await tester.tap(go, warnIfMissed: false);
    await tester.pump();
    expect(account.roots.startOvers, 0);
    final agree = find.byKey(const ValueKey('sync-keys-agree'));
    await tester.ensureVisible(agree);
    await tester.pumpAndSettle();
    await tester.tap(agree);
    await tester.pump();
    expect(tester.widget<FilledButton>(go).onPressed, isNotNull);
    await tester.ensureVisible(go);
    await tester.pumpAndSettle();
    await tester.tap(go);
    await tester.pump();
    await _until(tester, find.text(l.syncKeysStartedOverDone));
    expect(account.roots.startOvers, 1);
    expect(second.marks.owed, 2, reason: 'a new code is owed');
  });

  testWidgets('after a start over elsewhere the notice comes before any '
      'pairing, and the phone with the older root takes the account back', (
    tester,
  ) async {
    await _firstCode(tester, first);
    await tester.runAsync(second.actions.startOver);
    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: first.actions),
    );
    final l = _l(tester);
    final notice = find.byKey(const ValueKey('sync-keys-started-over'));
    await _until(tester, notice);
    final noticeY = tester.getTopLeft(notice).dy;
    final pairY = tester.getTopLeft(find.text(l.syncKeysPairThis)).dy;
    expect(noticeY, lessThan(pairY));
    expect(find.text(l.syncKeysTakeBack), findsOneWidget);
    await _tap(tester, l.syncKeysTakeBack);
    await _until(tester, find.byType(AlertDialog));
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, l.syncKeysTakeBack),
      ),
    );
    await tester.pump();
    await _until(tester, find.byType(SyncRecoveryCodeScreen));
    expect(account.roots.takeBacks, 1);
    expect(first.store.marker, 3);
  });

  testWidgets('a phone that held no key before the start over is not '
      'offered the take-back, here or on the start over screen', (
    tester,
  ) async {
    await _firstCode(tester, first);
    await tester.runAsync(second.actions.startOver);
    final third = _Phone(account, 'phone-three-03');
    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: third.actions),
    );
    final l = _l(tester);
    await _until(tester, find.byKey(const ValueKey('sync-keys-started-over')));
    await _until(tester, find.text(l.syncKeysStartOver));
    expect(find.text(l.syncKeysTakeBack), findsNothing);
    await _tap(tester, l.syncKeysStartOver);
    await _until(tester, find.byType(SyncKeysStartOverScreen));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('sync-keys-start-over-take-back')),
      findsNothing,
    );
    expect(find.text(l.syncKeysStartOverBody), findsOneWidget);
    expect(account.roots.takeBacks, 0);
  });

  testWidgets('the start over screen leads to the code or the pairing and '
      'the hub shows the new state afterwards; after a start over the new '
      'code comes at once', (tester) async {
    await _firstCode(tester, first);
    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: second.actions),
    );
    final l = _l(tester);
    await _until(tester, find.text(l.syncKeysStartOver));
    await _tap(tester, l.syncKeysStartOver);
    await _until(tester, find.byType(SyncKeysStartOverScreen));
    await tester.pumpAndSettle();
    await _tap(tester, l.syncKeysEnterCode);
    await tester.pumpAndSettle();
    expect(find.byType(SyncKeysOpenScreen), findsOneWidget);
    expect(find.byType(SyncKeysStartOverScreen), findsNothing);
    Navigator.of(tester.element(find.byType(SyncKeysOpenScreen))).pop();
    await tester.pumpAndSettle();
    await _until(tester, find.text(l.syncKeysStartOver));
    await _tap(tester, l.syncKeysStartOver);
    await _until(tester, find.byType(SyncKeysStartOverScreen));
    await tester.pumpAndSettle();
    final pair = find.widgetWithText(OutlinedButton, l.syncKeysPairThis);
    expect(pair, findsOneWidget);
    final pairY = tester.getTopLeft(pair).dy;
    final lossY = tester
        .getTopLeft(find.byKey(const ValueKey('sync-keys-loss')))
        .dy;
    expect(pairY, lessThan(lossY));
    final agree = find.byKey(const ValueKey('sync-keys-agree'));
    await tester.ensureVisible(agree);
    await tester.pumpAndSettle();
    await tester.tap(agree);
    await tester.pump();
    final go = find.widgetWithText(FilledButton, l.syncKeysStartOver);
    await tester.ensureVisible(go);
    await tester.pumpAndSettle();
    await tester.tap(go);
    await tester.pump();
    final next = find.byKey(const ValueKey('sync-keys-started-over-new-code'));
    await _until(tester, next);
    await tester.tap(next);
    await tester.pump();
    await _until(tester, find.byType(SyncRecoveryCodeScreen));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SyncKeysStartOverScreen), findsNothing);
  });

  testWidgets('remove other phones: a new root after the yes, then a new '
      'code is asked for', (tester) async {
    await _firstCode(tester, first);
    final l = _l(tester);
    await _tap(tester, l.syncKeysRemoveOthers);
    await _until(tester, find.byType(AlertDialog));
    expect(
      find.text('${l.syncKeysRemoveOthersBody}\n\n${l.syncKeysOlderStays}'),
      findsOneWidget,
    );
    await tester.tap(find.text(l.syncKeysRemoveOthersYes));
    await tester.pump();
    await _until(tester, find.byType(SyncRecoveryCodeScreen));
    expect(account.roots.claims.keys, containsAll([1, 2]));
    expect(first.marks.owed, 2);
  });

  testWidgets('a code somebody saw: a new root first, then the new code', (
    tester,
  ) async {
    await _firstCode(tester, first);
    final l = _l(tester);
    await _tap(tester, l.syncKeysCodeSeen);
    await _until(tester, find.text(l.rk1Seen));
    final code = tester
        .widget<SyncRecoveryCodeScreen>(find.byType(SyncRecoveryCodeScreen))
        .code
        .text;
    await _tap(tester, l.rk1WroteDown);
    await tester.enterText(
      find.byKey(const ValueKey('recovery-code-typed')),
      code,
    );
    await _tap(tester, l.rk1Check);
    await _until(tester, find.text(l.syncKeysReady));
    expect(account.roots.claims.keys, containsAll([1, 2]));
    expect(account.wrappers.rows.last.keyVersion, 2);
  });

  testWidgets('a newer root without its code is asked for also on a phone '
      'that lost its own mark (a reinstall)', (tester) async {
    await tester.runAsync(() async {
      await first.actions.writeCode(first.actions.makeCode()..confirmSeen());
      await first.actions.removeOtherDevices();
    });
    first.marks.owed = null;
    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: first.actions),
    );
    final l = _l(tester);
    await _until(tester, find.byKey(const ValueKey('sync-keys-needs-code')));
    expect(find.text(l.syncKeysReady), findsNothing);
  });

  testWidgets('an account without a password: its Apple sign-in is named', (
    tester,
  ) async {
    final apple = _Phone(
      account,
      'phone-four-04',
      signIn: SyncKeysSignIn.apple,
    );
    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: apple.actions),
    );
    final l = _l(tester);
    await _until(tester, find.text(l.syncKeysSignInApple));
    expect(find.text(l.syncKeysSignInNeeded), findsNothing);
  });

  test('the sign-in is read from the providers of the account', () {
    expect(
      SyncKeysActions.signInOf({
        'providers': ['apple'],
      }),
      SyncKeysSignIn.apple,
    );
    expect(
      SyncKeysActions.signInOf({'provider': 'google'}),
      SyncKeysSignIn.google,
    );
    expect(
      SyncKeysActions.signInOf({
        'providers': ['google', 'email'],
      }),
      SyncKeysSignIn.password,
    );
    expect(SyncKeysActions.signInOf({}), SyncKeysSignIn.other);
    expect(
      SyncKeysActions.labelOf('ab-12-cd', TargetPlatform.android),
      'Android-ab12cd',
    );
    expect(SyncKeysActions.labelOf('', TargetPlatform.iOS), 'iPhone');
  });

  for (final situation in ['needs pairing', 'start over']) {
    testWidgets('very large text on a small phone ($situation): no overflow, '
        'every button can be reached', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await first.actions.writeCode(first.actions.makeCode()..confirmSeen());
      });
      await tester.pumpWidget(
        _app(
          situation == 'start over'
              ? SyncKeysStartOverScreen(actions: second.actions)
              : const SyncKeysScreen(),
          actions: second.actions,
          scale: 2,
        ),
      );
      final l = _l(tester);
      await _until(tester, find.text(l.syncKeysStartOver));
      expect(tester.takeException(), isNull);
      final last = find.text(l.syncKeysStartOver).last;
      await tester.ensureVisible(last);
      await tester.pump();
      expect(last.hitTestable(), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }

  for (final screen in [
    'hub holding the root',
    'remove dialog',
    'open with code',
    'approve this phone',
    'add a phone',
    'add a phone, compare',
    'start over, older root',
  ]) {
    testWidgets('very large text on a small phone ($screen): no overflow, '
        'the last button can be reached', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await first.actions.writeCode(first.actions.makeCode()..confirmSeen());
        if (screen == 'start over, older root') {
          await second.actions.startOver();
        }
      });
      final phone = screen == 'approve this phone' ? second : first;
      final Widget home = switch (screen) {
        'open with code' => SyncKeysOpenScreen(actions: second.actions),
        'approve this phone' => SyncKeysPairThisScreen(
          actions: second.actions,
          poll: const Duration(milliseconds: 20),
        ),
        'add a phone' || 'add a phone, compare' => SyncKeysAddPhoneScreen(
          actions: first.actions,
          poll: const Duration(milliseconds: 20),
        ),
        'start over, older root' => SyncKeysStartOverScreen(
          actions: first.actions,
          holdsOlderRoot: true,
          onTakeBack: () {},
        ),
        _ => const SyncKeysScreen(),
      };
      await tester.pumpWidget(_app(home, actions: phone.actions, scale: 2));
      final l = _l(tester);
      final last = switch (screen) {
        'hub holding the root' || 'remove dialog' => l.syncKeysRemoveOthers,
        'open with code' => l.syncKeysOpen,
        'approve this phone' => l.syncKeysPairWaiting,
        'add a phone' => l.syncKeysLookAgain,
        'add a phone, compare' => l.syncKeysLookAgain,
        _ => l.syncKeysStartOver,
      };
      await _until(tester, find.text(last));
      if (screen == 'approve this phone') {
        late List<PairingSessionRow> asking;
        await tester.runAsync(() async {
          asking = await first.actions.openRequests();
        });
        await tester.runAsync(() => first.actions.answer(asking.single.id));
        await _until(tester, find.text(l.syncKeysStartAgain));
      }
      if (screen == 'add a phone, compare') {
        late PairingRequest request;
        await tester.runAsync(() async {
          request = await second.actions.request();
        });
        await _tap(tester, l.syncKeysLookAgain);
        await _until(tester, find.text(second.actions.deviceLabel));
        await _tap(tester, second.actions.deviceLabel);
        await tester.runAsync(() => second.actions.complete(request));
        await _until(tester, find.text(l.syncKeysNotSame));
      }
      if (screen == 'remove dialog') {
        await _tap(tester, l.syncKeysRemoveOthers);
        await _until(tester, find.byType(AlertDialog));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
      final target = switch (screen) {
        'remove dialog' => find.text(l.syncKeysRemoveOthersYes),
        'approve this phone' => find.text(l.syncKeysStartAgain),
        'add a phone, compare' => find.text(l.syncKeysNotSame),
        _ => find.text(last).last,
      };
      await tester.ensureVisible(target);
      await tester.pump();
      expect(target.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });
  }

  // The row itself: sync_start_row_test.dart.
  test('the route of the Settings row leads to the screen', () {
    final routes = buildSettingsRoutes().whereType<GoRoute>();
    expect(routes.where((r) => r.path == kSyncKeysPath), hasLength(1));
  });

  test('the screens write nothing of a code to a log, a report or the '
      'clipboard', () {
    for (final path in [
      'lib/features/settings/sync_keys/sync_keys_screen.dart',
      'lib/features/settings/sync_keys/sync_keys_pairing_screens.dart',
      'lib/features/settings/sync_keys/sync_keys_actions.dart',
      'lib/app/di/sync_keys_binding.dart',
    ]) {
      final source = File(path).readAsStringSync();
      for (final call in [
        'print(',
        'debugPrint(',
        'log(',
        'Clipboard',
        'Sentry',
        'reportError',
        'appendLog',
        r'$error',
        'error.toString',
        'SelectableText',
        'SelectionArea',
      ]) {
        final found = RegExp(
          r'(^|[^A-Za-z_])' + RegExp.escape(call),
        ).hasMatch(source);
        expect(found, isFalse, reason: '$path: $call');
      }
    }
  });

  testWidgets('what is typed on the open screen: paste only, and keyboard '
      'copy does nothing', (tester) async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method.startsWith('Clipboard.')) calls.add(call);
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.pumpWidget(_app(SyncKeysOpenScreen(actions: second.actions)));
    await tester.pumpAndSettle();
    final field = find.byKey(const ValueKey('sync-keys-code-field'));
    await tester.enterText(field, 'ABCD-EFGH');
    final state = tester.state<EditableTextState>(find.byType(EditableText));
    state.userUpdateTextEditingValue(
      state.textEditingValue.copyWith(
        selection: const TextSelection(baseOffset: 0, extentOffset: 9),
      ),
      SelectionChangedCause.keyboard,
    );
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(calls.where((c) => c.method == 'Clipboard.setData'), isEmpty);
    state.showToolbar();
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsNothing);
    expect(find.text('Cut'), findsNothing);
  });

  testWidgets('the open screen hides what was typed in the background', (
    tester,
  ) async {
    await tester.pumpWidget(_app(SyncKeysOpenScreen(actions: second.actions)));
    await tester.pumpAndSettle();
    final l = _l(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text(l.rk1Hidden), findsOneWidget);
    expect(find.byKey(const ValueKey('sync-keys-code-field')), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.byKey(const ValueKey('sync-keys-code-field')), findsOneWidget);
  });

  testWidgets('a step after the account is gone or while data is erased '
      'stops the pairing before any key is written', (tester) async {
    await tester.runAsync(() async {
      await first.actions.writeCode(first.actions.makeCode()..confirmSeen());
    });
    var current = true;
    final store = VersionedKeyStore();
    final pairing = SyncPairing(
      server: account.pairingServer,
      rootServer: account.roots,
      store: store,
      checkCurrent: () {
        if (!current) throw StateError('gone');
      },
    );
    late PairingRequest request;
    late PairingOffer offer;
    await tester.runAsync(() async {
      request = await pairing.request(userId: _user, deviceId: 'gone-phone');
      offer = await first.actions.answer(request.sessionId);
      expect(await pairing.complete(request), PairingProgress.compare);
      expect(await first.actions.lookAt(offer), isTrue);
      await first.actions.approve(offer, offer.comparisonCode!);
      current = false;
      await expectLater(pairing.complete(request), throwsA(anything));
    });
    expect(store.keys, isEmpty);
    expect(store.marker, isNull);
  });

  // ---- round 1 points of the screens ----

  test('the binding keeps a session through a token refresh, not through a '
      'new sign-in', () {
    String token(String? sessionId) {
      String part(Object value) =>
          base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
      return '${part({'alg': 'none'})}.'
          '${part({'sub': _user, 'session_id': ?sessionId})}.sig';
    }

    const user = User(
      id: _user,
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: '2026-12-25T00:00:00Z',
    );
    Session session(String token) =>
        Session(accessToken: token, tokenType: 'bearer', user: user);
    final start = session(token('s-1'));
    expect(sessionIdOf(token('s-1')), 's-1');
    expect(sessionIdOf('not-a-token'), isNull);
    expect(sameSyncSession(start, start), isTrue);
    expect(
      sameSyncSession(start, session(token('s-1'))),
      isTrue,
      reason: 'a refreshed token is the same sign-in',
    );
    expect(sameSyncSession(start, session(token('s-2'))), isFalse);
    expect(sameSyncSession(start, null), isFalse);
    expect(
      sameSyncSession(session(token(null)), session(token(null))),
      isFalse,
      reason: 'without a session id only the same session counts',
    );
  });

  test('the marks of the codes are written only while the account is the '
      'one signed in, inside the step that a wipe waits for', () async {
    final inner = _Marks();
    var current = true;
    var runs = 0;
    final marks = CheckedSyncRecoveryCodeMarks(
      inner,
      checkCurrent: () {
        if (!current) throw StateError('gone');
      },
      runWrite: <T>(Future<T> Function() write) async {
        runs++;
        if (!current) throw StateError('gone');
        return write();
      },
    );
    await marks.writeOwed(_user, 3);
    await marks.writeWritten(_user, const SyncRecoveryWrapperHead(1, 'l', 3));
    expect(runs, 2);
    expect(inner.owed, 3);
    expect(await marks.readOwed(_user), 3);
    current = false;
    await expectLater(marks.writeOwed(_user, null), throwsStateError);
    await expectLater(
      marks.writeWritten(_user, const SyncRecoveryWrapperHead(2, 'm', 4)),
      throwsStateError,
    );
    await expectLater(marks.readOwed(_user), throwsStateError);
    expect(inner.owed, 3);
    expect(inner.written!.generation, 1);
    final binding = File(
      'lib/app/di/sync_keys_binding.dart',
    ).readAsStringSync();
    expect(binding, contains('marks: CheckedSyncRecoveryCodeMarks('));
    expect(
      binding,
      contains('!sameSyncSession(session, client.auth.currentSession)'),
      reason: 'the check of every step uses the session id',
    );
    expect(binding, isNot(contains('identical(client.auth.currentSession')));
    expect(
      RegExp(
        r'SyncPairing\([^;]*runWrite: runWrite',
        dotAll: true,
      ).hasMatch(binding),
      isTrue,
    );
  });

  testWidgets('the key a pairing brings is written inside the step a wipe '
      'waits for', (tester) async {
    await tester.runAsync(() async {
      await first.actions.writeCode(first.actions.makeCode()..confirmSeen());
    });
    var inStep = 0;
    var writesInStep = 0;
    var writesOutside = 0;
    var serverInStep = 0;
    account.pairingServer.onWrite = (_) => inStep > 0 ? serverInStep++ : null;
    final store = VersionedKeyStore();
    final pairing = SyncPairing(
      server: account.pairingServer,
      rootServer: account.roots,
      store: store,
      checkCurrent: () => inStep > 0 ? writesInStep++ : writesOutside++,
      runWrite: <T>(Future<T> Function() write) async {
        inStep++;
        try {
          return await write();
        } finally {
          inStep--;
        }
      },
    );
    await tester.runAsync(() async {
      final request = await pairing.request(userId: _user, deviceId: 'p-5');
      final offer = await first.actions.answer(request.sessionId);
      expect(await pairing.complete(request), PairingProgress.compare);
      expect(await first.actions.lookAt(offer), isTrue);
      await first.actions.approve(offer, offer.comparisonCode!);
      expect(await pairing.complete(request), PairingProgress.paired);
    });
    expect(store.keys.keys, [1]);
    expect(writesInStep, greaterThanOrEqualTo(3));
    expect(writesOutside, 0, reason: 'no key write outside the step');
    expect(serverInStep, 0, reason: 'a wipe never waits for the network');
  });

  testWidgets('after a sub-screen the steps are built again for the account '
      'signed in now', (tester) async {
    await tester.runAsync(() async {
      await first.actions.writeCode(first.actions.makeCode()..confirmSeen());
    });
    var builds = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          syncKeysActionsProvider.overrideWith((ref) async {
            builds++;
            return second.actions;
          }),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SyncKeysScreen(),
        ),
      ),
    );
    final l = _l(tester);
    await _until(tester, find.text(l.syncKeysEnterCode));
    expect(builds, 1);
    await _tap(tester, l.syncKeysEnterCode);
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(SyncKeysOpenScreen))).pop();
    await tester.pumpAndSettle();
    await _until(tester, find.text(l.syncKeysEnterCode));
    expect(builds, 2);
  });

  testWidgets('a start over that cannot go through says why in its own '
      'sentence', (tester) async {
    await tester.pumpWidget(_app(const SizedBox()));
    final l = AppLocalizations.of(tester.element(find.byType(SizedBox)))!;
    expect(
      syncKeysStartOverProblem(
        l,
        const SyncRootStartOverNotAllowed(holdsRoot: true),
      ),
      l.syncKeysStartOverNotNeeded,
    );
    expect(
      syncKeysStartOverProblem(
        l,
        const SyncRootStartOverNotAllowed(holdsRoot: false),
      ),
      l.syncKeysStartOverNothing,
    );
    expect(
      syncKeysStartOverProblem(l, const SyncRootConflict()),
      l.syncRootConflict,
    );
    expect(
      syncKeysStartOverProblem(l, const SyncRootNeedsPairing()),
      l.syncKeysStartOverRaced,
    );
    expect(
      syncKeysStartOverProblem(l, SyncServerRefused('LS401')),
      l.syncKeysSignInAgain,
    );
    expect(
      syncKeysProblem(l, const BackupOperationCancelled()),
      l.syncKeysChanged,
    );
    expect({
      l.syncKeysStartOverNotNeeded,
      l.syncKeysStartOverNothing,
      l.syncKeysStartOverRaced,
    }, isNot(contains(l.syncKeysFailed)));
    // On the screen: the phone that already holds the root is told so.
    await _firstCode(tester, first);
    await tester.pumpWidget(
      _app(SyncKeysStartOverScreen(actions: first.actions)),
    );
    await tester.pumpAndSettle();
    final agree = find.byKey(const ValueKey('sync-keys-agree'));
    await tester.ensureVisible(agree);
    await tester.tap(agree);
    await tester.pump();
    final go = find.widgetWithText(FilledButton, l.syncKeysStartOver);
    await tester.ensureVisible(go);
    await tester.tap(go);
    await _until(tester, find.text(l.syncKeysStartOverNotNeeded));
    expect(account.roots.startOvers, 0);
  });

  testWidgets('a phone with an older root: the start over says what stays '
      'open here and offers the take-back first', (tester) async {
    await _firstCode(tester, first);
    await tester.runAsync(second.actions.startOver);
    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: first.actions),
    );
    final l = _l(tester);
    await _until(tester, find.text(l.syncKeysStartOver));
    await _tap(tester, l.syncKeysStartOver);
    await _until(tester, find.byType(SyncKeysStartOverScreen));
    await tester.pumpAndSettle();
    expect(find.text(l.syncKeysStartOverOlderBody), findsOneWidget);
    expect(find.text(l.syncKeysStartOverBody), findsNothing);
    expect(find.text(l.syncKeysStartOverOlderAgree), findsOneWidget);
    final takeBack = find.byKey(
      const ValueKey('sync-keys-start-over-take-back'),
    );
    final lossY = tester
        .getTopLeft(find.byKey(const ValueKey('sync-keys-loss')))
        .dy;
    expect(tester.getTopLeft(takeBack).dy, lessThan(lossY));
    await tester.ensureVisible(takeBack);
    await tester.pumpAndSettle();
    await tester.tap(takeBack);
    await tester.pump();
    await _until(tester, find.byType(AlertDialog));
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, l.syncKeysTakeBack),
      ),
    );
    await tester.pump();
    await _until(tester, find.byType(SyncRecoveryCodeScreen));
    expect(account.roots.takeBacks, 1);
    expect(account.roots.startOvers, 1, reason: 'only the one of the other');
  });

  testWidgets('a phone without any root keeps the plain loss words', (
    tester,
  ) async {
    await _firstCode(tester, first);
    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: second.actions),
    );
    final l = _l(tester);
    await _until(tester, find.text(l.syncKeysStartOver));
    expect(find.text(l.syncKeysTakeBack), findsNothing);
    await _tap(tester, l.syncKeysStartOver);
    await _until(tester, find.byType(SyncKeysStartOverScreen));
    await tester.pumpAndSettle();
    expect(find.text(l.syncKeysStartOverBody), findsOneWidget);
    expect(
      find.byKey(const ValueKey('sync-keys-start-over-take-back')),
      findsNothing,
    );
  });

  testWidgets('codes differ: the old phone can look again and tells what to '
      'do on the new one, and the new one can start again', (tester) async {
    await _firstCode(tester, first);
    late PairingRequest request;
    await tester.runAsync(() async {
      request = await second.actions.request();
    });
    await tester.pumpWidget(
      _app(
        SyncKeysAddPhoneScreen(
          actions: first.actions,
          poll: const Duration(milliseconds: 20),
        ),
      ),
    );
    final l = _l(tester);
    await _until(tester, find.text(second.actions.deviceLabel));
    await _tap(tester, second.actions.deviceLabel);
    await tester.runAsync(() => second.actions.complete(request));
    await _until(tester, find.text(l.syncKeysNotSame));
    expect(
      find.text(
        l.syncKeysCompareBody(
          request.comparisonCode!,
          second.actions.deviceLabel,
        ),
      ),
      findsOneWidget,
    );
    await _tap(tester, l.syncKeysNotSame);
    expect(
      find.text('${l.pairingRefusedNotConfirmed} ${l.syncKeysNotSameNext}'),
      findsOneWidget,
    );
    expect(second.store.keys, isEmpty);
    // The new phone starts again: a new request, listed on the old phone.
    late PairingRequest again;
    await tester.runAsync(() async {
      again = await second.actions.request();
    });
    await _tap(tester, l.syncKeysLookAgain);
    await _until(tester, find.text(second.actions.deviceLabel));
    expect(find.text(second.actions.deviceLabel), findsOneWidget);
    await _tap(tester, second.actions.deviceLabel);
    await tester.runAsync(() => second.actions.complete(again));
    await _until(tester, find.text(l.syncKeysSameCode));
    await _tap(tester, l.syncKeysSameCode);
    await _until(tester, find.text(l.syncKeysAdded));
    await tester.runAsync(() async {
      expect(await second.actions.complete(again), PairingProgress.paired);
    });
    expect(second.store.keys.keys, [1]);

    // The new phone offers to start again while it shows its code.
    final third = _Phone(account, 'phone-three-03');
    await tester.pumpWidget(
      _app(
        SyncKeysPairThisScreen(
          actions: third.actions,
          poll: const Duration(milliseconds: 20),
        ),
      ),
    );
    await _until(tester, find.text(l.syncKeysPairWaiting));
    late List<PairingSessionRow> asking;
    await tester.runAsync(() async {
      asking = await first.actions.openRequests();
    });
    final answered = asking.single.id;
    await tester.runAsync(() => first.actions.answer(answered));
    await _until(tester, find.byKey(const ValueKey('pairing-start-again')));
    expect(find.text(l.syncKeysPairDiffer), findsOneWidget);
    await _tap(tester, l.syncKeysStartAgain);
    await _until(tester, find.text(l.syncKeysPairWaiting));
    await tester.runAsync(() async {
      asking = await first.actions.openRequests();
    });
    expect(asking, hasLength(1), reason: 'the new request, once');
    expect(
      asking.single.id,
      isNot(answered),
      reason: 'a new request, not the answered one',
    );
  });

  for (final failures in [3, 4]) {
    testWidgets('pairing: $failures failed polls in a row '
        '${failures == 3 ? 'are retried quietly' : 'are told'}', (
      tester,
    ) async {
      await _firstCode(tester, first);
      await tester.pumpWidget(
        _app(
          SyncKeysPairThisScreen(
            actions: second.actions,
            poll: const Duration(milliseconds: 20),
          ),
        ),
      );
      final l = _l(tester);
      await _until(tester, find.text(l.syncKeysPairWaiting));
      var left = failures;
      account.pairingServer.onRead = (row) {
        if (left > 0) {
          left--;
          throw const SocketException('offline');
        }
        return row;
      };
      if (failures == 3) {
        for (var i = 0; i < 40 && left > 0; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
          await tester.pump(const Duration(milliseconds: 25));
        }
        expect(left, 0);
        expect(find.byKey(const ValueKey('pairing-problem')), findsNothing);
        late List<PairingSessionRow> asking;
        await tester.runAsync(() async {
          asking = await first.actions.openRequests();
        });
        await tester.runAsync(() => first.actions.answer(asking.single.id));
        await _until(tester, find.byKey(const ValueKey('pairing-code')));
      } else {
        await _until(tester, find.byKey(const ValueKey('pairing-problem')));
        expect(find.text(l.syncKeysFailed), findsOneWidget);
      }
    });
  }

  testWidgets('a refused pairing is told at once, without retries', (
    tester,
  ) async {
    await _firstCode(tester, first);
    await tester.pumpWidget(
      _app(
        SyncKeysPairThisScreen(
          actions: second.actions,
          poll: const Duration(milliseconds: 20),
        ),
      ),
    );
    final l = _l(tester);
    await _until(tester, find.text(l.syncKeysPairWaiting));
    var reads = 0;
    account.pairingServer.onRead = (row) {
      reads++;
      return {...row, 'consumed_at': DateTime.now().toUtc().toIso8601String()};
    };
    await _until(tester, find.byKey(const ValueKey('pairing-problem')));
    expect(reads, 1);
  });

  test('the old phone lists no request under its own name, and of one name '
      'only the newest', () async {
    await first.actions.writeCode(first.actions.makeCode()..confirmSeen());
    // A request under the name of the old phone itself (a phone that was
    // set up again keeps its id).
    final own = await SyncPairing(
      server: account.pairingServer,
      rootServer: account.roots,
      store: VersionedKeyStore(),
      checkCurrent: () {},
    ).request(userId: _user, deviceId: first.actions.deviceLabel);
    await second.actions.request();
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final newer = await second.actions.request();
    final rows = await first.actions.openRequests();
    expect(rows.map((r) => r.requesterDeviceId), [second.actions.deviceLabel]);
    expect(rows.single.id, newer.sessionId);
    expect(rows.map((r) => r.id), isNot(contains(own.sessionId)));
  });

  testWidgets('the words name the sign-in of the account: no password for an '
      'Apple account, and the code seen sentence asks for no password', (
    tester,
  ) async {
    final apple = _Phone(
      account,
      'phone-four-04',
      signIn: SyncKeysSignIn.apple,
    );
    await tester.runAsync(() async {
      await apple.actions.writeCode(apple.actions.makeCode()..confirmSeen());
      await second.actions.startOver();
    });
    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: apple.actions),
    );
    final l = _l(tester);
    final notice = find.byKey(const ValueKey('sync-keys-started-over'));
    await _until(tester, notice);
    final text = tester
        .widget<Text>(find.descendant(of: notice, matching: find.byType(Text)))
        .data!;
    expect(text, contains(l.syncKeysNotYouApple));
    expect(text, isNot(contains(l.syncKeysNotYouPassword)));
    for (final words in [l.rk1Seen, l.syncKeysStartedOver('1 May')]) {
      expect(words.toLowerCase(), isNot(contains('password')));
    }
    expect(
      {for (final s in SyncKeysSignIn.values) syncKeysNotYouWords(l, s)}.length,
      SyncKeysSignIn.values.length,
    );
  });

  testWidgets('waiting is named for a screen reader and the pairing code is '
      'read out when it comes', (tester) async {
    final semantics = tester.ensureSemantics();
    await _firstCode(tester, first);
    await tester.pumpWidget(
      _app(
        SyncKeysPairThisScreen(
          actions: second.actions,
          poll: const Duration(milliseconds: 20),
        ),
      ),
    );
    final l = _l(tester);
    await _until(tester, find.text(l.syncKeysPairWaiting));
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .semanticsLabel,
      l.loading,
    );
    late List<PairingSessionRow> asking;
    await tester.runAsync(() async {
      asking = await first.actions.openRequests();
    });
    await tester.runAsync(() => first.actions.answer(asking.single.id));
    await _until(tester, find.byKey(const ValueKey('pairing-code')));
    final live = tester
        .widgetList<Semantics>(
          find.ancestor(
            of: find.byKey(const ValueKey('pairing-code')),
            matching: find.byType(Semantics),
          ),
        )
        .where((s) => s.properties.liveRegion == true)
        .toList();
    expect(live, hasLength(1), reason: 'read out once, with its words');
    expect(live.single.container, isTrue);
    expect(
      find.descendant(
        of: find.byWidget(live.single),
        matching: find.text(l.syncKeysPairCompare),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  group('secure window', () {
    late List<bool> sent;

    setUp(() {
      SecureWindow.debugReset();
      sent = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SecureWindow.channel, (call) async {
            expect(call.method, 'set');
            sent.add((call.arguments as Map)['on'] as bool);
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SecureWindow.channel, null);
      SecureWindow.debugReset();
    });

    Future<void> settle(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }

    final screens = <String, Widget Function(_Phone phone)>{
      'recovery code': (phone) => SyncRecoveryCodeScreen(
        code: SyncRecoveryCodes.makeForTest(),
        write: (_) async {},
        onDone: () {},
      ),
      'open with code': (phone) => SyncKeysOpenScreen(actions: phone.actions),
      'approve this phone': (phone) => SyncKeysPairThisScreen(
        actions: phone.actions,
        poll: const Duration(hours: 1),
      ),
      'add a phone': (phone) => SyncKeysAddPhoneScreen(
        actions: phone.actions,
        poll: const Duration(hours: 1),
      ),
    };
    for (final entry in screens.entries) {
      testWidgets(
        '${entry.key}: asks for it while open and gives it back '
        'when it closes',
        variant: _android,
        (tester) async {
          await tester.pumpWidget(_app(entry.value(second)));
          await settle(tester);
          expect(sent, [true]);
          expect(SecureWindow.holds, 1);
          await tester.pumpWidget(_app(const SizedBox()));
          await settle(tester);
          expect(sent, [true, false]);
          expect(SecureWindow.holds, 0);
        },
      );
    }

    testWidgets(
      'the hub itself does not ask for it; two code screens on top '
      'of each other give it back only when the last closes',
      variant: _android,
      (tester) async {
        await tester.pumpWidget(
          _app(const SyncKeysScreen(), actions: second.actions),
        );
        await settle(tester);
        expect(sent, isEmpty);
        SecureWindow.hold();
        SecureWindow.hold();
        SecureWindow.release();
        await settle(tester);
        expect(sent, [true]);
        SecureWindow.release();
        SecureWindow.release();
        await settle(tester);
        expect(sent, [true, false]);
      },
    );

    testWidgets(
      'nothing is sent off Android',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        await tester.pumpWidget(
          _app(SyncKeysOpenScreen(actions: second.actions)),
        );
        await settle(tester);
        await tester.pumpWidget(_app(const SizedBox()));
        await settle(tester);
        expect(sent, isEmpty);
        expect(SecureWindow.holds, 0);
      },
    );
  });
}
