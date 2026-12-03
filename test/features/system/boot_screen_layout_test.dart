import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _PendingBootPath extends PathProviderPlatform {
  final read = Completer<String?>();
  int calls = 0;

  @override
  Future<String?> getApplicationSupportPath() {
    calls++;
    return read.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final locale in ['tr', 'en']) {
    for (final brightness in Brightness.values) {
      for (final width in [320.0, 393.0]) {
        for (final scale in [1.0, 2.0]) {
          testWidgets('$locale ${brightness.name} width$width scale$scale '
              'boot status wraps while secure storage is pending', (
            tester,
          ) async {
            final previousPaths = PathProviderPlatform.instance;
            SharedPreferences.setMockInitialValues({
              'integrity_wipe_state': 'completed',
            });
            final paths = _PendingBootPath();
            PathProviderPlatform.instance = paths;
            var databaseReads = 0;
            tester.view.physicalSize = Size(width, 820);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);

            try {
              await tester.pumpWidget(
                ProviderScope(
                  overrides: [
                    transferBootGateProvider.overrideWithValue(
                      () async => TransferGateOutcome.proceed,
                    ),
                    appDatabaseProvider.overrideWith((ref) {
                      databaseReads++;
                      throw StateError('Boot must await storage first.');
                    }),
                  ],
                  child: MaterialApp(
                    locale: Locale(locale),
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    theme: buildAppTheme(brightness: brightness),
                    builder: (context, child) => MediaQuery(
                      data: MediaQuery.of(
                        context,
                      ).copyWith(textScaler: TextScaler.linear(scale)),
                      child: child!,
                    ),
                    home: const BootScreen(child: Text('boot-complete')),
                  ),
                ),
              );
              await tester.pump();
              expect(paths.calls, 1);
              expect(HiveService.isInitialized, isFalse);
              expect(databaseReads, 0);
              expect(find.text('boot-complete'), findsNothing);
              expect(tester.takeException(), isNull);

              final l10n = AppLocalizations.of(
                tester.element(find.byType(BootScreen)),
              )!;
              final hint = find.text(l10n.nightBootPreparing);
              final status = find.text(l10n.nightBootSecurity);
              final spinner = find.byType(CircularProgressIndicator);
              expect(hint.hitTestable(), findsOneWidget);
              expect(status.hitTestable(), findsOneWidget);
              expect(spinner, findsOneWidget);
              final textRect = tester.getRect(status);
              final spinnerRect = tester.getRect(spinner);
              expect(textRect.left, greaterThan(spinnerRect.right));
              expect(textRect.right, lessThanOrEqualTo(width - 32));
              expect(textRect.bottom, lessThanOrEqualTo(820));
              expect(
                MediaQuery.textScalerOf(tester.element(status)).scale(13),
                13 * scale,
              );
            } finally {
              await tester.pumpWidget(const SizedBox.shrink());
              // Terminate the held read only after unmount. Boot's existing
              // catch drains it without opening Hive or the database.
              paths.read.completeError(StateError('fixture complete'));
              await tester.pump();
              expect(databaseReads, 0);
              expect(HiveService.isInitialized, isFalse);
              SharedPreferences.setMockInitialValues({});
              PathProviderPlatform.instance = previousPaths;
            }
          });
        }
      }
    }
  }
}
