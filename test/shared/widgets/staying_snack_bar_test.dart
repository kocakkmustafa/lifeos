// A message that stays: readable on a small screen with large text, closed by
// its button or a swipe, never lined up behind itself, and used for the long
// messages of the app.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/features/settings/sync_failure_snack.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

Future<ScaffoldMessengerState> _screen(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: const Scaffold(body: SizedBox.expand()),
    ),
  );
  return tester.state(find.byType(ScaffoldMessenger));
}

final _close = find.byKey(const Key('stayingSnackBarClose'));

void main() {
  testWidgets('the longest text at 200 % on 320 x 568 can be read to its end '
      'and closed', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final locale = AppLocalizations.supportedLocales.reduce(
      (a, b) =>
          lookupAppLocalizations(a).settingsDeleteUnconfirmedSnack.length >=
              lookupAppLocalizations(b).settingsDeleteUnconfirmedSnack.length
          ? a
          : b,
    );
    final text = lookupAppLocalizations(locale).settingsDeleteUnconfirmedSnack;
    final messenger = await _screen(tester, locale: locale, textScale: 2);
    messenger.showSnackBar(stayingSnackBar(text));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final scroll = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scroll.position.maxScrollExtent, greaterThan(0));
    await tester.drag(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.byType(Scrollable),
      ),
      const Offset(0, -3000),
    );
    await tester.pumpAndSettle();
    expect(scroll.position.pixels, scroll.position.maxScrollExtent);
    expect(find.text(text), findsOneWidget, reason: 'scrolling keeps it');

    final close = _close;
    expect(close.hitTestable(), findsOneWidget);
    expect(tester.getBottomRight(close).dy, lessThanOrEqualTo(568));
    expect(tester.getTopLeft(find.byType(SnackBar)).dy, greaterThan(0));
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(find.text(text), findsNothing);
  });

  testWidgets('a swipe closes it', (tester) async {
    final messenger = await _screen(tester);
    messenger.showSnackBar(stayingSnackBar('Synthetic message'));
    await tester.pumpAndSettle();
    await tester.fling(
      find.text('Synthetic message'),
      const Offset(0, 200),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Synthetic message'), findsNothing);
  });

  testWidgets('shown again it does not appear twice, and the next message '
      'takes its place', (tester) async {
    final messenger = await _screen(tester);
    messenger.showInPlace(stayingSnackBar('Synthetic message'));
    await tester.pumpAndSettle();
    messenger.showInPlace(stayingSnackBar('Synthetic message'));
    await tester.pumpAndSettle();
    messenger.showInPlace(const SnackBar(content: Text('Done')));
    await tester.pumpAndSettle();
    expect(find.text('Synthetic message'), findsNothing);
    expect(find.text('Done'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a failure without details and a record too large for the '
      'server stay', (tester) async {
    final messenger = await _screen(tester);
    final context = tester.element(find.byType(Scaffold));
    for (final bar in [
      failureSnackBar(context, const NetworkUnavailableFailure()),
      syncFailureSnackBar(context, kSyncErrRecordTooLarge),
    ]) {
      messenger.showInPlace(bar);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(_close.hitTestable(), findsOneWidget);
    }
  });

  test('the other long messages are shown as messages that stay', () {
    const callers = {
      'lib/app/app.dart': ['authFailureMessage'],
      'lib/features/brain/presentation/brain_setup_screen.dart': [
        'l10n.brainSetupNeedAtLeastOne',
        'l10n.brainStorageFallbackWarning',
      ],
      'lib/features/brain/presentation/z_report_screen.dart': [
        'aiGatewayMessage',
      ],
      'lib/features/paywall/entitlement_repair_banner.dart': [
        'restoreRefusalText',
      ],
      'lib/features/paywall/paywall_screen.dart': ['l10n.restoreCompleted'],
      'lib/features/settings/mcp_connect_screen.dart': [
        'l10n.mcpRevokeWaiting',
      ],
      'lib/features/settings/settings_screen.dart': [
        'l10n.appLockUnavailable',
        'l10n.settingsSyncPausedSnack',
        'l10n.settingsSyncQuotaSnack',
        'l10n.settingsSyncResyncDone',
      ],
      'lib/features/settings/sync_backups_screen.dart': [
        'l10n.syncBackupsRestored',
      ],
    };
    for (final MapEntry(key: path, value: names) in callers.entries) {
      final source = File(path).readAsStringSync();
      for (final name in names) {
        expect(
          source,
          matches(RegExp('stayingSnackBar\\(\\s*${RegExp.escape(name)}')),
          reason: '$path: $name',
        );
      }
    }
  });
}
