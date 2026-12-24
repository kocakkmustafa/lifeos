// K6-A ekranı: K3'te kapalı kategori seçilemez; sunucu yokken dürüst mesaj.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/domain/consent/data_destinations.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/shared/widgets/data_destination_text.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/features/settings/mcp_connect_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';

void main() {
  _l2177();
  testWidgets('kapalı hassas kategori seçilemez; sunucu yok mesajı', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      MemoryCategoryPreferences.key('health'): false,
    });
    tester.view.physicalSize = const Size(402, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // External access consent given: what is left is the missing server.
    await tester.pumpWidget(_app(consent: true));
    await tester.pumpAndSettle();

    final health = tester.widget<LifeChip>(
      find.byKey(const ValueKey('mcp-category-health')),
    );
    expect(health.onTap, isNull);
    expect(find.text('Mentör hafızasında kapalı'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('mcp-category-life')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('mcp-connect')));
    await tester.pumpAndSettle();
    expect(find.text('Bağlantı sunucusu henüz hazır değil.'), findsOneWidget);
    expect(find.byKey(const ValueKey('mcp-token-once')), findsNothing);
  });
}

McpConnectService _service({required bool consent}) => McpConnectService(
  remote: const DisabledMcpRemote(),
  vault: const SecureMcpKeyVault(),
  consentGranted: () => consent,
);

Widget _app({required bool consent}) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const McpConnectScreen()),
      GoRoute(
        path: consentCenterPath,
        builder: (_, _) => const Text('CONSENT CENTER'),
      ),
    ],
  );
  addTearDown(router.dispose);
  return ProviderScope(
    overrides: [
      mcpConnectServiceProvider.overrideWithValue(_service(consent: consent)),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void _l2177() {
  testWidgets('L2-177: the screen says where the summary goes from the one '
      'table; without the external access consent it leads to the consent '
      'center, not to "unavailable"', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(402, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final l = lookupAppLocalizations(const Locale('tr'));

    await tester.pumpWidget(_app(consent: false));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('mcp-destination'))).data,
      dataFlowLine(l, DataFlow.externalAccess),
    );

    await tester.tap(find.byKey(const ValueKey('mcp-category-life')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('mcp-connect')));
    await tester.tap(find.byKey(const ValueKey('mcp-connect')));
    await tester.pumpAndSettle();
    expect(find.text(l.mcpConsentNeeded), findsOneWidget);
    expect(find.text(l.mcpUnavailable), findsNothing);
    expect(find.byKey(const ValueKey('mcp-token-once')), findsNothing);
    await tester.tap(find.text(l.consentCardOpen));
    await tester.pumpAndSettle();
    expect(find.text('CONSENT CENTER'), findsOneWidget);
  });
}
