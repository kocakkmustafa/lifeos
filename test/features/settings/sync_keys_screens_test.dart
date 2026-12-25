// L2-125: the screens of the encrypted sync keys, driven through the real
// root gate, recovery codes and pairing of two phones of one account; only
// the servers are in memory. A start over is told before any pairing, the loss
// of a start over is said in plain words, no key is taken before a code or a
// pairing was checked, and the screens hold with very large text.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/sync_keys_binding.dart';
import 'package:lifeos/app/routes/settings_routes.dart';
import 'package:lifeos/core/sync/sync_pairing.dart';
import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_actions.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_pairing_screens.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_screen.dart';
import 'package:lifeos/features/settings/sync_recovery_code_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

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
    );
  }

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
        l.pairingCompareBody(
          second.actions.deviceLabel,
          request.comparisonCode!,
        ),
      ),
      findsOneWidget,
      reason: 'both phones show the same code',
    );
    await _tap(tester, l.syncKeysNotSame);
    expect(find.text(l.pairingRefusedNotConfirmed), findsOneWidget);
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

  testWidgets('a phone that cannot take the account back is told so', (
    tester,
  ) async {
    await _firstCode(tester, first);
    await tester.runAsync(second.actions.startOver);
    final third = _Phone(account, 'phone-three-03');
    await tester.pumpWidget(
      _app(const SyncKeysScreen(), actions: third.actions),
    );
    final l = _l(tester);
    await _until(tester, find.text(l.syncKeysTakeBack));
    await _tap(tester, l.syncKeysTakeBack);
    await _until(tester, find.byType(AlertDialog));
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, l.syncKeysTakeBack),
      ),
    );
    await tester.pump();
    await _until(tester, find.text(l.syncKeysTakeBackNo));
    expect(account.roots.takeBacks, 0);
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

  test('the Settings row and the route: the row only while the encrypted '
      'sync is on, and the route leads to the screen', () {
    final settings = File(
      'lib/features/settings/settings_screen.dart',
    ).readAsStringSync();
    final guard = RegExp(
      r'if \(SyncService\.isEnabled && EncryptedSyncFlags\.isEnabled\)\s*_r\(\s*l10n\.syncKeysRowTitle,\s*l10n\.syncKeysRowSub,\s*\(\) => context\.push\(kSyncKeysPath\)',
    );
    expect(guard.hasMatch(settings), isTrue);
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
}
