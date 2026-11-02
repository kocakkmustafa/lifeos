// FK7 — "anlat" kapısı Bugün'ün ilk ekranında. Bugün tembel bir ListView;
// ekranın altında kalan kayıt çubuğu hiç kurulmuyordu, bu yüzden "Anlat"
// widget'ı Bugün'ü açıyor ama mikrofonu başlatamıyordu.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/domain/today/entities/today_view_model.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/today/today_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  setUpAll(() {
    Hive.init(Directory.systemTemp.createTempSync('today_capture_').path);
  });

  testWidgets('kayıt çubuğu kaydırmadan kurulur ve ekranda görünür', (
    tester,
  ) async {
    // iPhone 18 Pro mantıksal boyutu.
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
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
        ],
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TodayScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    final bar = find.byKey(const ValueKey('today-capture'));
    expect(bar, findsOneWidget);
    expect(tester.getRect(bar).bottom, lessThan(874));
  });
}
