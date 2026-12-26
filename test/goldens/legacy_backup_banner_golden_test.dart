// L2-026 — the old-backups banner as a picture: top of a notched phone,
// the banner across the full width over the status bar inset, text below
// the notch. Normal and very large text, left-to-right and right-to-left.
// Runs on macOS only, like the other goldens (LIFEOS_GOLDEN=1 forces).
// Update: `flutter test --update-goldens test/goldens/legacy_backup_banner_golden_test.dart`.
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/shell/app_shell.dart';
import 'package:lifeos/core/storage/legacy_backup_cleanup.dart';
import 'package:lifeos/features/transfer/presentation/legacy_backup_notice.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../helpers/degisim_harness.dart';

String? _skip() {
  final env = Platform.environment['LIFEOS_GOLDEN'];
  final run = env == '1' ? true : (env == '0' ? false : Platform.isMacOS);
  return run ? null : 'goldens are made on macOS';
}

class _Two implements LegacyBackupGateway {
  @override
  Future<LegacyBackupSummary> scan() async =>
      const LegacyBackupSummary(fileCount: 2, bytes: 10);

  @override
  Future<void> deleteWithConsent(LegacyBackupDeletionConsent consent) async {}
}

void main() {
  setUpAll(() {
    final before = goldenFileComparator as LocalFileComparator;
    goldenFileComparator = ToleransliKarsilastirici(
      before.basedir.resolve('legacy_backup_banner_golden_test.dart'),
    );
  });

  for (final (language, scale) in [('en', 1.0), ('en', 2.0), ('ar', 1.0)]) {
    testWidgets(
      'banner on a notched phone, $language, text x$scale',
      skip: _skip() != null,
      (t) async {
        t.view
          ..physicalSize = const Size(430, 360)
          ..devicePixelRatio = 1
          ..padding = const FakeViewPadding(top: 59);
        t.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await t.pumpWidget(
          ProviderScope(
            overrides: [legacyBackupGatewayProvider.overrideWithValue(_Two())],
            child: RepaintBoundary(
              key: const ValueKey('banner-golden'),
              child: MaterialApp.router(
                debugShowCheckedModeBanner: false,
                routerConfig: GoRouter(
                  initialLocation: '/today',
                  routes: [
                    ShellRoute(
                      builder: (_, state, child) =>
                          AppShell(location: null, child: child),
                      routes: [
                        GoRoute(
                          path: '/today',
                          builder: (_, _) => Scaffold(
                            appBar: AppBar(title: const Text('Discover')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                theme: buildAppTheme(),
                locale: Locale(language),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
              ),
            ),
          ),
        );
        await cozumle(t);
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('legacy-backup-banner')), findsOne);
        await expectLater(
          find.byKey(const ValueKey('banner-golden')),
          matchesGoldenFile(
            'files/legacy_backup_banner_${language}_x${scale.toInt()}.png',
          ),
        );
      },
    );
  }
}
