// YENİ-20a: Ayarlar 5 grup (Hesap · Verilerim · Gizlilik ve rıza ·
// Görünüm ve dil · Abonelik). Satır silinmedi; yalnız yeri taşındı.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

import '../../helpers/provider_credential_test_fakes.dart';

const _tapRoutes = [
  '/settings/backup',
  '/settings/diagnostics',
  '/paywall',
  '/settings/profile',
  '/settings/your-data',
  '/settings/today-focus',
];

Future<AppLocalizations> _pump(
  WidgetTester tester, {
  required String lang,
  required bool aiOn,
  void Function(String)? onRoute,
}) async {
  tester.view.physicalSize = const Size(900, 7000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SettingsScreen()),
      for (final p in _tapRoutes)
        GoRoute(
          path: p,
          builder: (_, _) {
            onRoute?.call(p);
            return Scaffold(body: Text('ROUTE $p'));
          },
        ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        aiAvailableProvider.overrideWith((ref) async => aiOn),
        providerCredentialServiceProvider.overrideWithValue(
          CredentialFixture.onlineAccepted().service,
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(SettingsScreen)))!;
}

const _literalGroups = <String, List<String>>{
  'tr': [
    'Hesap',
    'Verilerim',
    'Gizlilik ve izinler',
    'Görünüm ve dil',
    'Abonelik',
  ],
  'en': [
    'Account',
    'My data',
    'Privacy and consent',
    'Appearance and language',
    'Subscription',
  ],
  'de': [
    'Konto',
    'Meine Daten',
    'Datenschutz und Einwilligung',
    'Darstellung und Sprache',
    'Abo',
  ],
};

/// Etiketler ARB değerlerinden (settingsGroup*) gelir; TR/EN/DE için ayrıca
/// sabit metinle karşılaştırılır.
List<String> _labels(BuildContext c, AppLocalizations l, String lang) {
  final names = [
    l.settingsGroupAccount,
    l.settingsGroupMyData,
    l.settingsGroupPrivacyConsent,
    l.settingsGroupAppearanceLanguage,
    l.settingsGroupSubscription,
  ];
  expect(names, _literalGroups[lang]);
  return [for (final n in names) LifeType.upperOf(c, n)];
}

/// Beklenen satır başlıkları, grup sırasıyla (varsayılan test ortamı: bulut
/// senkronu kapalı, MCP bayrağı kapalı).
List<List<String>> _expected(AppLocalizations l, {required bool aiOn}) => [
  [
    l.settingsRowIdentityTitle,
    l.settingsRowSignInTitle,
    l.providerKeysTitle,
    // L2-225: nobody is signed in here.
    l.guestEraseDialogTitle,
  ],
  [
    l.settingsRowRoutinesTitle,
    l.settingsRowInsightsTitle,
    l.settingsRowProgramsTitle,
    l.settingsRowCategoryRulesTitle,
    l.settingsRowSubscriptionsTitle,
    l.settingsRowCategoriesTitle,
    l.settingsRowArchivedCategoriesTitle,
    l.settingsRowTrackersTitle,
    l.settingsRowTemplateLibraryTitle,
    l.settingsRowExportTitle,
    l.settingsRowImportTitle,
    l.settingsRowDoctorReportTitle,
    l.xferFeatureName,
    l.settingsRowBackupTitle,
    l.settingsRowArchiveTitle,
    aiOn ? l.settingsRowAiMemoryTitle : l.settingsRowMemoryTitle,
    l.peopleTitle,
    l.settingsRowBrainSetupTitle,
    l.settingsRowBrainInsightsTitle,
    if (aiOn) l.settingsRowZReportTitle,
    l.settingsRowBrainSettingsTitle,
  ],
  [
    l.settingsRowYourDataTitle,
    l.settingsRowPrivacyTitle,
    l.settingsRowDiagnosticsTitle,
    l.settingsRowHealthLogsTitle,
    l.settingsRowPrivacyPolicyTitle,
    l.settingsRowTermsTitle,
  ],
  [
    aiOn ? l.settingsRowMentorPersonaTitle : l.settingsRowCoachingTitle,
    l.todayFocusTitle,
  ],
  [l.settingsRowPlansTitle],
];

void main() {
  testWidgets('L2-055: the confirm switch stands under privacy, only while '
      'the chat saves through the strip', (tester) async {
    const row = ValueKey('confirm-switch-row');
    await _pump(tester, lang: 'en', aiOn: false);
    expect(find.byKey(row), findsNothing);
    StoryStripSources.debugKinds = StoryKinds.forTest([]);
    StoryStripSources.askFirst = (_) async => true;
    StoryStripSources.setAskFirst = (_, _) async {};
    addTearDown(() {
      StoryStripSources.debugKinds = null;
      StoryStripSources.clear();
    });
    await tester.pumpWidget(const SizedBox());
    final l10n = await _pump(tester, lang: 'en', aiOn: false);
    expect(tester.widget<SwitchListTile>(find.byKey(row)).value, isTrue);
    final labels = _labels(
      tester.element(find.byType(SettingsScreen)),
      l10n,
      'en',
    );
    double y(Finder f) => tester.getTopLeft(f).dy;
    expect(y(find.byKey(row)), greaterThan(y(find.text(labels[2]))));
    expect(y(find.byKey(row)), lessThan(y(find.text(labels[3]))));
  });

  for (final lang in ['tr', 'en']) {
    testWidgets('exactly 5 section labels in order ($lang)', (tester) async {
      final l = await _pump(tester, lang: lang, aiOn: true);
      final ctx = tester.element(find.byType(SettingsScreen));
      final labels = _labels(ctx, l, lang);
      final ys = <double>[];
      for (final t in labels) {
        expect(find.text(t), findsOneWidget, reason: t);
        ys.add(tester.getTopLeft(find.text(t)).dy);
      }
      for (var i = 1; i < ys.length; i++) {
        expect(ys[i], greaterThan(ys[i - 1]), reason: labels[i]);
      }
      // Eski bölüm adları kalmadı.
      for (final old in [
        'Veri',
        'Yapay zekâ',
        'Hesap işlemleri',
        'Gizlilik ve destek',
        'Koçluk ve hafıza',
        'Data',
        'AI',
        'Account actions',
        'Privacy and support',
      ]) {
        expect(find.text(LifeType.upperOf(ctx, old)), findsNothing);
      }
    });
  }

  testWidgets('section labels are localized, not English fallback (de)', (
    tester,
  ) async {
    final l = await _pump(tester, lang: 'de', aiOn: true);
    final ctx = tester.element(find.byType(SettingsScreen));
    final labels = _labels(ctx, l, 'de');
    final english = [
      for (final n in _literalGroups['en']!) LifeType.upperOf(ctx, n),
    ];
    final ys = <double>[];
    for (var i = 0; i < 5; i++) {
      expect(labels[i], isNot(english[i]));
      expect(find.text(labels[i]), findsOneWidget, reason: labels[i]);
      expect(find.text(english[i]), findsNothing, reason: english[i]);
      ys.add(tester.getTopLeft(find.text(labels[i])).dy);
    }
    for (var i = 1; i < ys.length; i++) {
      expect(ys[i], greaterThan(ys[i - 1]), reason: labels[i]);
    }
  });

  for (final lang in ['tr', 'en']) {
    for (final aiOn in [false, true]) {
      testWidgets('rows sit inside their group ($lang, aiOn=$aiOn)', (
        tester,
      ) async {
        final l = await _pump(tester, lang: lang, aiOn: aiOn);
        final ctx = tester.element(find.byType(SettingsScreen));
        final labels = _labels(ctx, l, lang);
        final bounds = [
          for (final t in labels) tester.getTopLeft(find.text(t)).dy,
          double.infinity,
        ];
        final expected = _expected(l, aiOn: aiOn);
        for (var g = 0; g < 5; g++) {
          for (final title in expected[g]) {
            expect(find.text(title), findsOneWidget, reason: title);
            final y = tester.getTopLeft(find.text(title)).dy;
            expect(y, greaterThan(bounds[g]), reason: '$title in group $g');
            expect(y, lessThan(bounds[g + 1]), reason: '$title in group $g');
          }
          // Grup içi sıra korunur.
          final ys = [
            for (final t in expected[g]) tester.getTopLeft(find.text(t)).dy,
          ];
          for (var i = 1; i < ys.length; i++) {
            expect(ys[i], greaterThan(ys[i - 1]), reason: expected[g][i]);
          }
        }
      });
    }
  }

  for (final aiOn in [false, true]) {
    testWidgets('visible row set unchanged (aiOn=$aiOn)', (tester) async {
      final l = await _pump(tester, lang: 'en', aiOn: aiOn);
      // Satır başlıkları: tüm grupların birleşimi bugünkü kümeyle aynı.
      final all = _expected(l, aiOn: aiOn).expand((e) => e).toList();
      expect(all.length, aiOn ? 34 : 33);
      expect(all.toSet().length, all.length);
      for (final t in all) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
      // Koşullu satırlar: aiOn'a göre Z raporu; kapalıyken "AI" demeyen ad.
      expect(
        find.text(l.settingsRowZReportTitle),
        aiOn ? findsOneWidget : findsNothing,
      );
      expect(
        find.text(l.settingsRowMentorPersonaTitle),
        aiOn ? findsOneWidget : findsNothing,
      );
      expect(
        find.text(l.settingsRowCoachingTitle),
        aiOn ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('taps reach the right routes', (tester) async {
    String? last;
    final l = await _pump(
      tester,
      lang: 'en',
      aiOn: false,
      onRoute: (p) => last = p,
    );
    final cases = <String, String>{
      l.settingsRowBackupTitle: '/settings/backup',
      l.settingsRowDiagnosticsTitle: '/settings/diagnostics',
      l.settingsRowPlansTitle: '/paywall',
      l.settingsRowIdentityTitle: '/settings/profile',
      l.settingsRowYourDataTitle: '/settings/your-data',
      l.todayFocusTitle: '/settings/today-focus',
    };
    for (final e in cases.entries) {
      last = null;
      await tester.tap(find.text(e.key));
      await tester.pumpAndSettle();
      expect(last, e.value, reason: e.key);
      final router = GoRouter.of(tester.element(find.text('ROUTE ${e.value}')));
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
    }
  });
}
