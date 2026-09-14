import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/legal/health_permissions_rationale.dart';
import 'package:lifeos/features/legal/legal_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  for (final locale in ['en', 'tr']) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          '$locale $brightness scale=$scale policy needs no app state',
          (tester) async {
            tester.view.physicalSize = const Size(360, 800);
            tester.view.devicePixelRatio = 1;
            tester.platformDispatcher.localesTestValue = [Locale(locale)];
            tester.platformDispatcher.platformBrightnessTestValue = brightness;
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            addTearDown(tester.platformDispatcher.clearLocalesTestValue);
            addTearDown(
              tester.platformDispatcher.clearPlatformBrightnessTestValue,
            );
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            final platformCalls = <MethodCall>[];
            tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
              SystemChannels.platform,
              (call) async {
                platformCalls.add(call);
                return null;
              },
            );
            addTearDown(
              () => tester.binding.defaultBinaryMessenger
                  .setMockMethodCallHandler(SystemChannels.platform, null),
            );

            // No Hive, Supabase, router or ProviderScope setup is provided.
            await tester.pumpWidget(const HealthPermissionsRationaleApp());
            await tester.pumpAndSettle();
            final context = tester.element(find.byType(Scaffold));
            final l10n = AppLocalizations.of(context)!;
            final doc = privacyDocument(l10n);
            expect(l10n.localeName, locale);
            expect(Theme.of(context).brightness, brightness);
            expect(find.text(doc.title), findsOneWidget);
            expect(
              find.text(l10n.legalLastUpdated(doc.lastUpdated)),
              findsOneWidget,
            );
            for (final section in doc.sections) {
              expect(find.text(section.heading), findsOneWidget);
              for (final paragraph in section.paragraphs) {
                expect(find.text(paragraph), findsOneWidget);
              }
            }
            await tester.ensureVisible(find.text(doc.contactNote));
            await tester.pumpAndSettle();
            expect(find.text(doc.contactNote).hitTestable(), findsOneWidget);
            expect(tester.takeException(), isNull);
            await tester.tap(find.byTooltip(l10n.close));
            await tester.pump();
            expect(
              platformCalls.where((c) => c.method == 'SystemNavigator.pop'),
              hasLength(1),
            );
          },
        );
      }
    }
  }

  test('retained Android entrypoint never calls private app bootstrap', () {
    final source = File('lib/main.dart').readAsStringSync();
    final entry = RegExp(
      r"@pragma\('vm:entry-point'\)\s*void healthPermissionsRationale\(\)\s*\{([^}]+)\}",
    ).firstMatch(source);
    expect(entry, isNotNull);
    final body = entry!.group(1)!;
    expect(body, contains('WidgetsFlutterBinding.ensureInitialized();'));
    expect(body, contains('runApp(const HealthPermissionsRationaleApp());'));
    expect(
      body.split(';').where((line) => line.trim().isNotEmpty),
      hasLength(2),
    );
  });
}
