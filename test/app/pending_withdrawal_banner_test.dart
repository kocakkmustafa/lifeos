import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/shell/app_shell.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/pending_withdrawal.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _Notice extends PendingWithdrawalNoticeNotifier {
  _Notice(this.initial);
  final PendingWithdrawalNotice initial;
  @override
  PendingWithdrawalNotice build() => initial;
}

Widget _app(PendingWithdrawalNotice initial) => ProviderScope(
  overrides: [
    pendingWithdrawalNoticeProvider.overrideWith(() => _Notice(initial)),
  ],
  child: MaterialApp.router(
    routerConfig: GoRouter(
      initialLocation: '/today',
      routes: [
        ShellRoute(
          builder: (_, state, child) => AppShell(location: null, child: child),
          routes: [
            GoRoute(
              path: '/today',
              builder: (_, _) => const Scaffold(body: Text('BUGUN')),
            ),
            GoRoute(
              path: '/settings/consent',
              builder: (_, _) => const Scaffold(body: Text('RIZA-MERKEZI')),
            ),
          ],
        ),
      ],
    ),
    theme: buildAppTheme(),
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
  ),
);

const _banner = ValueKey('pending-withdrawal-banner');

ProviderContainer _container(WidgetTester t) =>
    ProviderScope.containerOf(t.element(find.byType(AppShell)));

void main() {
  tearDown(PendingWithdrawalFlag.debugReset);

  testWidgets('durum none: afiş yok', (t) async {
    await t.pumpWidget(_app(PendingWithdrawalNotice.none));
    await t.pumpAndSettle();
    expect(find.byKey(_banner), findsNothing);
  });

  testWidgets('bildirim durumu: afiş, metin ve ekran okuyucu etiketi var', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(_app(PendingWithdrawalNotice.permissionsClosed));
    await t.pumpAndSettle();
    expect(find.byKey(_banner), findsOneWidget);
    expect(
      find.text('İzinlerin kapatıldı. İstediğin zaman yeniden açabilirsin.'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        RegExp('^Gizlilik bildirimi\\. İzinlerin kapatıldı'),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('döngü durdu durumu kendi metnini gösterir', (t) async {
    await t.pumpWidget(_app(PendingWithdrawalNotice.loopStopped));
    await t.pumpAndSettle();
    expect(find.textContaining('yeniden denemeyi durdurduk'), findsOneWidget);
  });

  testWidgets('"Tamam": afiş kaybolur, durum none, geri gelmez', (t) async {
    await t.pumpWidget(_app(PendingWithdrawalNotice.permissionsClosed));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('pending-withdrawal-ok')));
    await t.pumpAndSettle();
    expect(find.byKey(_banner), findsNothing);
    expect(
      _container(t).read(pendingWithdrawalNoticeProvider),
      PendingWithdrawalNotice.none,
    );
    expect(find.text('BUGUN'), findsOneWidget);
  });

  testWidgets('"İzinleri yeniden aç": rıza merkezine gider, durum none', (
    t,
  ) async {
    await t.pumpWidget(_app(PendingWithdrawalNotice.permissionsClosed));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('pending-withdrawal-reopen')));
    await t.pumpAndSettle();
    expect(find.text('RIZA-MERKEZI'), findsOneWidget);
    expect(find.byKey(_banner), findsNothing);
    expect(
      _container(t).read(pendingWithdrawalNoticeProvider),
      PendingWithdrawalNotice.none,
    );
  });
}
