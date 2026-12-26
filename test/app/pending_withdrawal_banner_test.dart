import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/app/shell/app_shell.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/services/connectivity_service.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/consent_fixtures.dart';
import 'package:lifeos/core/privacy/pending_withdrawal.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _Notice extends PendingWithdrawalNoticeNotifier {
  _Notice(this.initial);
  final PendingWithdrawalNotice initial;
  @override
  PendingWithdrawalNotice build() => initial;
}

/// [initial] null: sağlayıcı geçersiz KILINMAZ (gerçek statik bayrak okunur).
Widget _app(PendingWithdrawalNotice? initial, {bool offline = false}) =>
    ProviderScope(
      overrides: [
        if (initial != null)
          pendingWithdrawalNoticeProvider.overrideWith(() => _Notice(initial)),
        if (offline)
          connectivityProvider.overrideWith(
            (ref) => Stream.value(ConnectivityState.offline),
          ),
      ],
      child: MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: '/today',
          routes: [
            ShellRoute(
              builder: (_, state, child) =>
                  AppShell(location: null, child: child),
              routes: [
                GoRoute(
                  path: '/today',
                  builder: (_, _) => const Scaffold(body: Text('BUGUN')),
                ),
                GoRoute(
                  path: consentCenterPath,
                  builder: (_, _) => const Scaffold(body: Text('RIZA')),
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

  testWidgets('gerçek statik bayrak: afiş görünür, Tamam statiği temizler', (
    t,
  ) async {
    // Override YOK: bayrak yükleme yolu (açılış) → bildirim durumu → afiş.
    SharedPreferences.setMockInitialValues({
      PendingWithdrawalFlag.key: 'v2:1:0',
    });
    await PendingWithdrawalFlag.load();
    PendingWithdrawalFlag.closeCarriedOver(
      consentFixture(granted: {ConsentPurpose.aiTransfer}),
    );
    expect(
      PendingWithdrawalFlag.notice,
      PendingWithdrawalNotice.permissionsClosed,
    );
    await t.pumpWidget(_app(null));
    await t.pumpAndSettle();
    expect(find.byKey(_banner), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('pending-withdrawal-ok')));
    await t.pumpAndSettle();
    expect(find.byKey(_banner), findsNothing);
    expect(PendingWithdrawalFlag.notice, PendingWithdrawalNotice.none);
    // Aynı oturumda yeniden kurulumda geri gelmez.
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(_app(null));
    await t.pumpAndSettle();
    expect(find.byKey(_banner), findsNothing);
  });

  testWidgets(
    'çevrimdışı şerit + afiş: üst üste binmez, içerik afişin altında',
    (t) async {
      await t.pumpWidget(
        _app(PendingWithdrawalNotice.permissionsClosed, offline: true),
      );
      await t.pumpAndSettle();
      final strip = t.getRect(find.byIcon(Icons.cloud_off));
      final banner = t.getRect(find.byKey(_banner));
      final content = t.getRect(find.text('BUGUN'));
      expect(strip.bottom, lessThanOrEqualTo(banner.top + 1));
      expect(banner.bottom, lessThanOrEqualTo(content.top + 1));
    },
  );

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
      find.text('Bazı izinler güvenliğin için kapatıldı.'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        RegExp('^Gizlilik bildirimi\\. Bazı izinler güvenliğin için kapatıldı'),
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

  testWidgets('afiş metni yeniden açma sözü vermez; iki düğme var', (t) async {
    await t.pumpWidget(_app(PendingWithdrawalNotice.permissionsClosed));
    await t.pumpAndSettle();
    expect(find.byType(TextButton), findsNWidgets(2));
    expect(find.textContaining('yeniden açabilirsin'), findsNothing);
    expect(find.text('İzinleri yeniden aç'), findsOneWidget);
  });

  testWidgets('"İzinleri yeniden aç": rıza merkezine gider, afiş kaybolur, '
      'yeniden açılışta görünmez, izin durumu değişmez', (t) async {
    SharedPreferences.setMockInitialValues({
      PendingWithdrawalFlag.key: 'v2:1:0',
    });
    await PendingWithdrawalFlag.load();
    PendingWithdrawalFlag.closeCarriedOver(
      consentFixture(granted: {ConsentPurpose.aiTransfer}),
    );
    await t.pumpWidget(_app(null));
    await t.pumpAndSettle();
    expect(find.byKey(_banner), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('pending-withdrawal-reopen')));
    await t.pumpAndSettle();
    expect(find.text('RIZA'), findsOneWidget);
    expect(find.text('BUGUN'), findsNothing);
    expect(find.byKey(_banner), findsNothing);
    expect(
      _container(t).read(pendingWithdrawalNoticeProvider),
      PendingWithdrawalNotice.none,
    );
    expect(PendingWithdrawalFlag.notice, PendingWithdrawalNotice.none);
    // Yeniden kurulumda geri gelmez.
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(_app(null));
    await t.pumpAndSettle();
    expect(find.byKey(_banner), findsNothing);
  });

  testWidgets('"İzinleri yeniden aç" izin durumunu değiştirmez', (t) async {
    await t.pumpWidget(_app(PendingWithdrawalNotice.permissionsClosed));
    await t.pumpAndSettle();
    final c = _container(t);
    final before = c.read(consentSnapshotProvider);
    await t.tap(find.byKey(const ValueKey('pending-withdrawal-reopen')));
    await t.pumpAndSettle();
    expect(identical(c.read(consentSnapshotProvider), before), isTrue);
  });

  test('14 dilde "İzinleri yeniden aç" anahtarı boş değil', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = await AppLocalizations.delegate.load(locale);
      expect(
        l10n.pendingWithdrawalBannerReopen.trim(),
        isNotEmpty,
        reason: locale.toString(),
      );
    }
  });

  // L2-026 dönüşü: kabuğun üst şeritleri çentikli telefonda tam genişlikte,
  // çentik payını kendi renginde boyar ve durum çubuğu simgeleri okunur.
  for (final offline in [false, true]) {
    testWidgets('çentikli iPhone, büyük yazı, çevrimdışı=$offline: şeritler '
        'tam genişlik, ilk şerit en üstte', (t) async {
      t.view
        ..physicalSize = const Size(430, 932) * 3
        ..devicePixelRatio = 3
        ..padding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpWidget(
        _app(PendingWithdrawalNotice.permissionsClosed, offline: offline),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      final strips = [if (offline) const ValueKey('offline-strip'), _banner];
      var top = 0.0;
      for (final key in strips) {
        final rect = t.getRect(find.byKey(key));
        expect(rect.left, 0, reason: '$key');
        expect(rect.width, 430, reason: '$key');
        expect(rect.top, top, reason: '$key');
        top = rect.bottom;
        final region = t.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find
              .ancestor(
                of: find.byKey(key),
                matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
              )
              .first,
        );
        final color = t.widget<Material>(find.byKey(key)).color!;
        final dark =
            ThemeData.estimateBrightnessForColor(color) == Brightness.dark;
        expect(
          region.value.statusBarIconBrightness,
          dark ? Brightness.light : Brightness.dark,
          reason: '$key',
        );
      }
      // Yazı çentiğin altında başlar.
      final first = find.descendant(
        of: find.byKey(strips.first),
        matching: find.byType(Text),
      );
      expect(t.getRect(first.first).top, greaterThanOrEqualTo(59));
      expect(t.getRect(find.text('BUGUN')).top, greaterThanOrEqualTo(top));
    });
  }
}
