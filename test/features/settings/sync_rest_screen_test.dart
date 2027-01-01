// L2-228: the keys screen turns the encrypted sync off on this phone after a
// question, and on again. Driven through the real steps of the app, the real
// sync and real storage; one server in memory. Invented data.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lifeos/app/di/sync_keys_binding.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_actions.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/core/localization/app_locale.dart';

import '../../support/sync_devices_fixture.dart';

void main() {
  late SyncDevicesFixture f;

  /// Where real time passes: the storage is written there, as it is closed
  /// there.
  late Zone real;

  /// The phone syncs: its keys are set up and a recovery code is written.
  Future<void> start(WidgetTester tester) async {
    await tester.runAsync(() async {
      real = Zone.current;
      f = SyncDevicesFixture();
      await f.start('phone-a');
      final steps = (await syncKeysActionsFor(SyncService.clientForTesting!))!;
      await steps.writeCode(steps.makeCode()..confirmSeen());
    });
    addTearDown(() => tester.runAsync(() => f.stop()));
  }

  /// The steps of the app; turning off and on runs in [real].
  SyncKeysActions inRealTime(SyncKeysActions of) => SyncKeysActions(
    userId: of.userId,
    deviceLabel: of.deviceLabel,
    gate: of.gate,
    codes: of.codes,
    pairing: of.pairing,
    wrappers: of.wrappers,
    signIn: of.signIn,
    mayTurnOn: of.mayTurnOn,
    turnOn: of.turnOn,
    runState: of.runState,
    setResting: (rest) => real.run(() => of.setResting!(rest)),
  );

  /// Real work (storage, crypto) goes on until [finder] shows.
  Future<void> until(
    WidgetTester tester,
    Finder finder, {
    String? status,
  }) async {
    for (var i = 0; i < 300; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      if (finder.evaluate().isNotEmpty &&
          (status == null || f.status == status)) {
        return;
      }
    }
    final shown = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data);
    fail('not shown: $finder; ${f.status}; shown: ${shown.join(' | ')}');
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    // No settling: a spinner may turn while real work goes on.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<AppLocalizations> open(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    double scale = 1,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          syncKeysActionsProvider.overrideWith(
            (ref) async => inRealTime(
              (await syncKeysActionsFor(SyncService.clientForTesting!))!,
            ),
          ),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const SyncKeysScreen(),
        ),
      ),
    );
    await tester.pump();
    return AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;
  }

  testWidgets('off after the question and on again: the words follow, and the '
      'sync with them', (tester) async {
    await start(tester);
    var l = await open(tester);
    await until(tester, find.text(l.syncKeysTurnOff));
    expect(find.text(l.syncKeysReady), findsOneWidget);
    expect(find.text(l.syncKeysGoOn), findsNothing);

    await tap(tester, l.syncKeysTurnOff);
    expect(find.text(l.syncKeysTurnOffBody), findsOneWidget);
    await tap(tester, l.syncKeysCancel);
    expect(f.meta['syncEnabled'], isTrue, reason: 'the question was declined');

    await tap(tester, l.syncKeysTurnOff);
    await tap(tester, l.syncKeysTurnOffYes);
    await until(tester, find.text(l.syncKeysRests));
    expect(f.meta['syncEnabled'], isFalse);
    expect(f.meta['encryptedSyncEnabled'], isTrue);
    expect(find.text(l.syncKeysReady), findsNothing);
    expect(find.text(l.syncKeysTurnOff), findsNothing);
    expect(find.text(l.syncKeysNewCode), findsOneWidget);

    // Opened again, it still rests: looking turns nothing on.
    l = await open(tester);
    await until(tester, find.text(l.syncKeysRests));
    expect(f.meta['syncEnabled'], isFalse);

    // The run that goes on with it ends, and the screen says so.
    await tap(tester, l.syncKeysGoOn);
    await until(tester, find.text(l.syncKeysReady), status: 'success');
    expect(f.meta['syncEnabled'], isTrue);
    expect(find.text(l.syncKeysRests), findsNothing);
    expect(find.text(l.syncKeysTurnOff), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('without a connection the sync can be turned off as well, and it '
      'goes on once there is one', (tester) async {
    await start(tester);
    f.server.answer = (_) async => throw http.ClientException('offline');
    final l = await open(tester);
    await until(tester, find.text(l.syncKeysTryAgain));
    await tap(tester, l.syncKeysTurnOff);
    await tap(tester, l.syncKeysTurnOffYes);
    await until(tester, find.text(l.syncKeysRests));
    expect(f.meta['syncEnabled'], isFalse);
    expect(find.text(l.syncKeysTryAgain), findsOneWidget);
    f.server.answer = null;
    await tap(tester, l.syncKeysGoOn);
    await until(tester, find.text(l.syncKeysReady), status: 'success');
    expect(f.meta['syncEnabled'], isTrue);
    await tester.pumpWidget(const SizedBox());
    // The look that began without a connection tries a few more times.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 10));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
    }
  });

  testWidgets('a phone that waits for its approval can turn the sync off; the '
      'ways back stay', (tester) async {
    await start(tester);
    await tester.runAsync(() => f.use('phone-b', withKey: false));
    final l = await open(tester);
    await until(tester, find.text(l.syncNeedsPairing));
    await tap(tester, l.syncKeysTurnOff);
    await tap(tester, l.syncKeysTurnOffYes);
    await until(tester, find.text(l.syncKeysRests));
    expect(find.text(l.syncKeysPairThis), findsOneWidget);
    expect(f.meta['syncEnabled'], isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  for (final locale in AppLocale.supported) {
    testWidgets('very large text on a small phone ($locale): no overflow, every '
        'button can be reached', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await start(tester);
      final l = await open(tester, locale: locale, scale: 2);
      Future<void> reach(String text) async {
        final target = find.text(text).last;
        await tester.ensureVisible(target);
        await tester.pump();
        expect(target.hitTestable(), findsOneWidget, reason: text);
        expect(tester.takeException(), isNull, reason: text);
      }

      await until(tester, find.text(l.syncKeysTurnOff));
      await reach(l.syncKeysTurnOff);
      await tap(tester, l.syncKeysTurnOff);
      await reach(l.syncKeysTurnOffYes);
      await tap(tester, l.syncKeysTurnOffYes);
      await until(tester, find.text(l.syncKeysRests));
      await reach(l.syncKeysGoOn);

      // Measured on the whole screen: a scrolled one cuts buttons at its edge.
      tester.view.physicalSize = const Size(320, 4000);
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await tester.pumpWidget(const SizedBox());
    });
  }
}
