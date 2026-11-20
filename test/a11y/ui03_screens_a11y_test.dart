// LIFE-UI-03: Bugün, Keşfet ve İçgörü (Beyin) Gümüş Erik ekranları — açık ve
// koyu temada dokunma hedefi (48 dp), etiket, metin karşıtlığı; 2x metin
// ölçeğinde taşma yok.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/domain/today/entities/today_view_model.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/home/home_screen.dart';
import 'package:lifeos/features/today/today_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../helpers/degisim_harness.dart';

const _boyut = Size(390, 844);

Widget _uygulama(Widget home, Brightness b, double olcek) => ProviderScope(
  overrides: [
    authUserProvider.overrideWith((ref) => Stream.value(null)),
    healthPlatformServiceProvider.overrideWithValue(
      HealthPlatformServiceStub(),
    ),
    todayViewModelProvider.overrideWith(
      (ref) => const TodayViewModel(
        cards: [],
        overallProgress: 0.0,
        dayCompleted: false,
        dateKey: '2026-11-18',
        requiredCount: 0,
        completedCount: 0,
        routineCards: [],
        hasAnyHealth: true,
        hasEducation: false,
        hasFinance: false,
        hasLife: false,
      ),
    ),
  ],
  child: MaterialApp(
    theme: buildAppTheme(brightness: b),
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

Future<void> _bosalt(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 500));
  }
}

typedef _Pompa = Future<void> Function(WidgetTester t, Brightness b, double o);

final _ekranlar = <String, _Pompa>{
  'Bugün': (t, b, o) async {
    t.view.physicalSize = _boyut;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_uygulama(const TodayScreen(), b, o));
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
  },
  'Keşfet': (t, b, o) async {
    t.view.physicalSize = _boyut;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_uygulama(const HomeScreen(), b, o));
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
  },
  'İçgörü': (t, b, o) async {
    telefonYuzeyi(t, boyut: _boyut);
    await t.pumpWidget(
      degisimKabugu(
        repo: await doluBeyin(),
        degisimler: false,
        simdi: degisimSimdi,
        parlaklik: b,
        metinOlcegi: o,
      ),
    );
    await cozumle(t);
  },
};

void main() {
  setUpAll(
    () => Hive.init(Directory.systemTemp.createTempSync('ui03_a11y_').path),
  );
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final e in _ekranlar.entries) {
    for (final b in Brightness.values) {
      group('${e.key} · ${b.name}', () {
        final kilavuzlar = <String, AccessibilityGuideline Function()>{
          'Android dokunma hedefi': () => androidTapTargetGuideline,
          'iOS dokunma hedefi': () => iOSTapTargetGuideline,
          'etiketli dokunma hedefi': () => labeledTapTargetGuideline,
          'metin karşıtlığı': () => textContrastGuideline,
        };
        for (final k in kilavuzlar.entries) {
          testWidgets(k.key, (t) async {
            final h = t.ensureSemantics();
            try {
              await e.value(t, b, 1);
              await expectLater(t, meetsGuideline(k.value()));
            } finally {
              await _bosalt(t);
              h.dispose();
            }
          });
        }
        testWidgets('2x metin ölçeği: taşma yok', (t) async {
          await e.value(t, b, 2);
          expect(t.takeException(), isNull);
          await _bosalt(t);
        });
      });
    }
  }
}
