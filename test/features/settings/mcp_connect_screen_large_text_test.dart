// The connections screen at large text: the button that ends a connection
// stays inside its row in every language.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/features/settings/mcp_authorize_screen.dart';
import 'package:lifeos/features/settings/mcp_connect_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';

final _id = 'a' * 32;

Future<AppLocalizations> _open(
  WidgetTester tester,
  Locale locale, {
  required double textScale,
  required Size size,
}) async {
  SharedPreferences.setMockInitialValues({});
  await const McpTokenStore().saveAll([
    McpTokenRecord(
      tokenId: _id,
      label: 'Example app',
      categories: {McpCategory.life},
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(kMcpGrantLifetime),
      ownerId: 'owner-a',
    ),
  ]);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        mcpResourceProvider.overrideWithValue(
          'https://fixture.invalid/functions/v1/mcp',
        ),
        mcpConnectServiceProvider.overrideWithValue(
          McpConnectService(
            remote: const DisabledMcpRemote(),
            vault: const SecureMcpKeyVault(),
            consentGranted: () => true,
            isAdult: () => true,
            accountId: () => 'owner-a',
          ),
        ),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const McpConnectScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return lookupAppLocalizations(locale);
}

void main() {
  final row = find.byKey(ValueKey('mcp-token-$_id'));
  final button = find.descendant(of: row, matching: find.byType(TextButton));

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('$locale: 320x568 at 200% text, the button stays in its row', (
      tester,
    ) async {
      final l10n = await _open(
        tester,
        locale,
        textScale: 2,
        size: const Size(320, 568),
      );
      await tester.scrollUntilVisible(
        button,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.descendant(of: button, matching: find.text(l10n.mcpRevoke)),
        findsOneWidget,
      );
      final inside = tester.getRect(row);
      final rect = tester.getRect(button);
      expect(rect.left, greaterThanOrEqualTo(inside.left));
      expect(rect.right, lessThanOrEqualTo(inside.right));
      expect(rect.width, greaterThanOrEqualTo(kLifeTouchTarget));
      expect(rect.height, greaterThanOrEqualTo(kLifeTouchTarget));
    });
  }

  testWidgets('at normal text the button stays beside the connection', (
    tester,
  ) async {
    await _open(
      tester,
      const Locale('en'),
      textScale: 1,
      size: const Size(320, 568),
    );
    final title = tester.getRect(find.text('Example app'));
    final rect = tester.getRect(button);
    expect(rect.left, greaterThan(title.right));
    expect(rect.top, lessThan(title.bottom));
  });
}
