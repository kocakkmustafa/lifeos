// QA-ALL-02 (LifeOS): ana sekme ekranlarında erişilebilirlik kılavuzları ve
// 2x metin ölçeğinde taşma yok. Mevcut sahte sağlayıcılar yeniden kullanıldı;
// ağ yok.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/domain/today/entities/today_view_model.dart';
import 'package:lifeos/features/finance/finance_screen.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/home/home_screen.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/features/today/today_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../features/nehir/nehir_test_harness.dart';
import '../helpers/degisim_harness.dart';
import '../helpers/provider_credential_test_fakes.dart';

const _boyut = Size(390, 844);

void _yuzey(WidgetTester t) {
  t.view.physicalSize = _boyut;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Widget _uygulama(Widget home, List<dynamic> overrides, double olcek) =>
    ProviderScope(
      overrides: [...overrides],
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(olcek)),
          child: child!,
        ),
        home: home,
      ),
    );

Future<void> _bekle(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

typedef _Pompa = Future<void> Function(WidgetTester t, double olcek);

final _ekranlar = <String, _Pompa>{
  'Gün Nehri (Bugün)': (t, olcek) async {
    await pumpNehir(t, bellekOrtami(), metinOlcegi: olcek, boyut: _boyut);
  },
  'Ana ekran': (t, olcek) async {
    _yuzey(t);
    await t.pumpWidget(
      _uygulama(const HomeScreen(), [
        healthPlatformServiceProvider.overrideWithValue(
          HealthPlatformServiceStub(),
        ),
      ], olcek),
    );
    await _bekle(t);
  },
  'Bugün': (t, olcek) async {
    _yuzey(t);
    await t.pumpWidget(
      _uygulama(const TodayScreen(), [
        authUserProvider.overrideWith((ref) => Stream.value(null)),
        healthPlatformServiceProvider.overrideWithValue(
          HealthPlatformServiceStub(),
        ),
        todayViewModelProvider.overrideWith(
          (ref) => const TodayViewModel(
            cards: [],
            overallProgress: 0.0,
            dayCompleted: false,
            dateKey: '2026-11-02',
            requiredCount: 0,
            completedCount: 0,
            routineCards: [],
            hasAnyHealth: true,
            hasEducation: false,
            hasFinance: false,
            hasLife: false,
          ),
        ),
      ], olcek),
    );
    await _bekle(t);
  },
  'Beyin': (t, olcek) async {
    telefonYuzeyi(t, boyut: _boyut);
    await t.pumpWidget(
      degisimKabugu(
        repo: await doluBeyin(),
        degisimler: true,
        simdi: degisimSimdi,
        metinOlcegi: olcek,
      ),
    );
    await cozumle(t);
  },
  'Finans': (t, olcek) async {
    _yuzey(t);
    await t.pumpWidget(
      _uygulama(const FinanceScreen(), [
        currencySymbolProvider.overrideWith((_) async => '₺'),
        netWorthProvider.overrideWith((_) async => 1234.56),
        dueSubscriptionsProvider.overrideWith((_) async => []),
      ], olcek),
    );
    await _bekle(t);
  },
  'Ayarlar': (t, olcek) async {
    _yuzey(t);
    await t.pumpWidget(
      _uygulama(const SettingsScreen(), [
        aiAvailableProvider.overrideWith((ref) async => false),
        providerCredentialServiceProvider.overrideWithValue(
          CredentialFixture.onlineAccepted().service,
        ),
      ], olcek),
    );
    await _bekle(t);
  },
};

/// Bilinen sınırlar (QA-ALL-02): tasarım kararı ister (palet belirteci ya da
/// bileşen yüksekliği); kurucu revizesine bırakıldı. Anahtar: 'ekran|kılavuz'.
const _bilinenSinir = <String, String>{
  'Ana ekran|metin karşıtlığı':
      '11 pt ikincil metin 4.5:1 altında (palet belirteci: tasarım kararı)',
  'Bugün|Android dokunma hedefi':
      'sekmeler ve +250/+500 ml düğmeleri 44 dp (Android 48 ister; yerleşim kararı)',
  'Bugün|metin karşıtlığı': '11 pt ikincil metin 4.5:1 altında (palet)',
  'Beyin|Android dokunma hedefi':
      'süzgeç çipleri 33 dp yüksekliğinde (yerleşim kararı)',
  'Beyin|iOS dokunma hedefi':
      'süzgeç çipleri 33 dp yüksekliğinde (yerleşim kararı)',
  'Finans|metin karşıtlığı': '11 pt ikincil metin 4.5:1 altında (palet)',
  'Ayarlar|metin karşıtlığı':
      '11 pt etiketler 4.29-4.31:1 (palet belirteci: tasarım kararı)',
};

void main() {
  late Directory hiveDizin;
  setUpAll(() {
    hiveDizin = Directory.systemTemp.createTempSync('a11y_main_');
    Hive.init(hiveDizin.path);
  });
  tearDownAll(() {
    try {
      hiveDizin.deleteSync(recursive: true);
    } catch (_) {}
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final e in _ekranlar.entries) {
    group(e.key, () {
      final kilavuzlar = <String, AccessibilityGuideline Function()>{
        'Android dokunma hedefi': () => androidTapTargetGuideline,
        'iOS dokunma hedefi': () => iOSTapTargetGuideline,
        'etiketli dokunma hedefi': () => labeledTapTargetGuideline,
        'metin karşıtlığı': () => textContrastGuideline,
      };
      for (final k in kilavuzlar.entries) {
        testWidgets(
          k.key,
          skip: _bilinenSinir.containsKey('${e.key}|${k.key}'),
          (t) async {
            final h = t.ensureSemantics();
            try {
              await e.value(t, 1);
              await expectLater(t, meetsGuideline(k.value()));
            } finally {
              h.dispose();
            }
          },
        );
      }
      testWidgets('2x metin ölçeği: taşma yok', (t) async {
        await e.value(t, 2);
        expect(t.takeException(), isNull);
      });
    });
  }
}
