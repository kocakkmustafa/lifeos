// L2-195: in Polish and Japanese every row of the settings under privacy and
// permissions, and the privacy page behind it, is whole. The Polish rows and
// page keep to one form of address: no "proszę" beside the informal one.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../layout/layout_harness.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> open(WidgetTester tester, String lang, String path) async {
    // Tall, so that a lazy list builds every row.
    phone(tester, const Size(360, 20000));
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final router = buildAppRouter();
    addTearDown(router.dispose);
    router.go(path);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          healthPlatformServiceProvider.overrideWithValue(
            HealthPlatformServiceStub(),
          ),
        ],
        child: layoutApp(
          locale: Locale(lang),
          brightness: Brightness.light,
          router: router,
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void noPoliteForm(WidgetTester tester) {
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      expect(text.data?.toLowerCase() ?? '', isNot(contains('proszę')));
    }
  }

  for (final lang in const ['pl', 'ja']) {
    testWidgets('[$lang] the privacy rows of the settings', (tester) async {
      await open(tester, lang, '/settings');
      final l = lookupAppLocalizations(Locale(lang));
      for (final row in [
        l.settingsRowYourDataTitle,
        l.settingsRowYourDataSub,
        l.settingsRowPrivacyTitle,
        l.settingsRowPrivacySub,
        l.settingsRowDiagnosticsTitle,
        l.settingsRowDiagnosticsSub,
        l.settingsRowHealthLogsTitle,
        l.settingsRowHealthLogsSub,
        l.settingsRowPrivacyPolicyTitle,
        l.settingsRowPrivacyPolicySub,
        l.settingsRowTermsTitle,
        l.settingsRowTermsSub,
      ]) {
        expect(find.text(row), findsWidgets, reason: row);
        expect(
          cutText(tester).where((cut) => cut.contains(row)),
          isEmpty,
          reason: row,
        );
      }
      expect(thrown(tester), isEmpty);
      if (lang == 'pl') noPoliteForm(tester);
    });

    testWidgets('[$lang] the privacy page', (tester) async {
      await open(tester, lang, '/settings/privacy');
      final l = lookupAppLocalizations(Locale(lang));
      expect(find.text(l.privacyYourDataTitle), findsOneWidget);
      expect(find.text(l.privacyPolicyButton), findsOneWidget);
      expect(cutText(tester), isEmpty);
      expect(thrown(tester), isEmpty);
      if (lang == 'pl') noPoliteForm(tester);
    });
  }
}
