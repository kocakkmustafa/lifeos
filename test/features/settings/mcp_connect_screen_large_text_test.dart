// The connections screen at every text size: the button that ends a connection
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

const _short = 'Example app';
const _long =
    'Example assistant application on the shared family computer upstairs';

/// The narrowest supported screen and a wide one.
const _sizes = [Size(320, 568), Size(1024, 768)];

/// 1.00, 1.05 ... 3.20, and the system step 1.29 that falls between them.
final _scales = [for (var i = 20; i <= 64; i++) i / 20, 1.29]..sort();

Future<AppLocalizations> _open(
  WidgetTester tester,
  Locale locale, {
  required double textScale,
  required Size size,
  String label = _short,
}) async {
  SharedPreferences.setMockInitialValues({});
  await const McpTokenStore().saveAll([
    McpTokenRecord(
      tokenId: _id,
      label: label,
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
    for (final size in _sizes) {
      for (final label in [_short, _long]) {
        final name = label == _short ? 'short' : 'long';
        testWidgets('$locale, ${size.width.toInt()} wide, $name name: the '
            'button stays in its row at every text size', (tester) async {
          final l10n = await _open(
            tester,
            locale,
            textScale: 1,
            size: size,
            label: label,
          );
          final faults = <String>[];
          for (final scale in _scales) {
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            await tester.pumpAndSettle();
            await tester.scrollUntilVisible(
              button,
              100,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.pumpAndSettle();

            final error = tester.takeException();
            if (error != null) {
              faults.add('$scale: ${'$error'.split('\n').first}');
              continue;
            }
            expect(
              find.descendant(of: button, matching: find.text(l10n.mcpRevoke)),
              findsOneWidget,
            );
            final inside = tester.getRect(row);
            final rect = tester.getRect(button);
            final title = tester.getRect(find.text(label));
            if (rect.left < inside.left || rect.right > inside.right) {
              faults.add('$scale: button leaves the row');
            }
            if (rect.overlaps(title)) faults.add('$scale: covers the name');
            if (rect.width < kLifeTouchTarget ||
                rect.height < kLifeTouchTarget) {
              faults.add('$scale: button smaller than the touch target');
            }
          }
          expect(faults, isEmpty);
        });
      }
    }
  }

  testWidgets('with room the button stays beside the connection', (
    tester,
  ) async {
    await _open(
      tester,
      const Locale('en'),
      textScale: 1,
      size: const Size(320, 568),
    );
    final title = tester.getRect(find.text(_short));
    final rect = tester.getRect(button);
    expect(rect.left, greaterThan(title.right));
    expect(rect.top, lessThan(title.bottom));
  });
}
