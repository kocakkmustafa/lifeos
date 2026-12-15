// LIFE-168 · K7 entegrasyon testi (cihazsız): ücretsiz profilde kayıt, arama,
// yedek ve dışa aktarma yolları PremiumFeatureGate/paywall'a takılmadan çalışır.
//
// Kapsam:
//   kayıt        — TAM: gerçek TrackerWriter/TrackerEntryWriter + Hive.
//   arama        — TAM: gerçek searchDataProvider + filteredEntriesProvider.
//   dışa aktarma — TAM: gerçek FullExportService.buildZip (/settings/export-all
//                  servisi) ve YourDataScreen satırları paywall'sız yönlenir.
//   yedek        — KISMİ: BackupRestoreScreen cihazsız koşturulmaz; YourDataScreen
//                  "Verini yedekle" satırı /settings/backup'a paywall'sız gider ve
//                  rota PremiumFeatureGate ile sarılı değil (kaynak denetimi).
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/settings/your_data_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory fixture;
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 7 + 3) % 256));

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async => 'synthetic-k7-device',
        );
    ScopeService.setCurrentUserId(null);
    fixture = await Directory.systemTemp.createTemp('lifeos_k7_free_');
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(fixture.path, cipher: cipher);
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    EncryptedBoxOpener.debugCipherProvider = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          null,
        );
  });

  test('profile is truly free (no entitlement)', () {
    const premium = PremiumService();
    expect(premium.isPremium, isFalse);
    expect(premium.currentTier, PremiumTier.free);
  });

  test('free profile: create record, then find it via search', () async {
    final trackerId = await TrackerWriter.createTracker(
      title: 'K7 serbest iz',
      unit: 'adet',
      valueType: TrackerValueType.numeric,
    );
    final entryId = await TrackerEntryWriter.addEntryWithId(
      trackerId: trackerId,
      occurredAt: DateTime(2026, 12, 1, 9),
      valueNum: 3,
      note: 'k7-benzersiz-not',
    );
    expect(entryId, isNotEmpty);
    expect(HiveService.readTrackerEntries().length, 1);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(searchQueryProvider.notifier).setQuery('k7-benzersiz');
    final data = await container.read(searchDataProvider.future);
    expect(data.entries.length, 1);
    final hits = container.read(filteredEntriesProvider);
    expect(hits.total, 1);
    expect(hits.items.single.entry.id, entryId);
    // Başlıkla da bulunur.
    container.read(searchQueryProvider.notifier).setQuery('k7 serbest');
    expect(container.read(filteredCategoriesProvider).total, 1);
  });

  test('free profile: full export builds a ZIP (no gate in service)', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final brain = BrainDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    addTearDown(brain.close);
    final zip = await FullExportService(
      databases: {'app_database': db, 'brain_database': brain},
      appVersion: '0.0.0-test',
    ).buildZip();
    expect(zip.length, greaterThan(100));
    expect(const PremiumService().isPremium, isFalse);
  });

  testWidgets(
    'free profile: your-data rows reach backup/export without paywall',
    (tester) async {
      tester.view.physicalSize = const Size(1170, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final router = GoRouter(
        initialLocation: '/settings/your-data',
        routes: [
          GoRoute(
            path: '/settings/your-data',
            builder: (_, _) => const YourDataScreen(),
          ),
          for (final p in [
            '/settings/backup',
            '/settings/export',
            '/settings/export-all',
          ])
            GoRoute(
              path: p,
              builder: (_, _) => Scaffold(body: Text('ROUTE $p')),
            ),
        ],
      );
      addTearDown(router.dispose);

      Future<void> pump() async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp.router(
              routerConfig: router,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pump();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(YourDataScreen)),
      )!;
      final cases = {
        l10n.yourDataBackupCta: '/settings/backup',
        l10n.settingsRowExportTitle: '/settings/export',
        l10n.fullExportRowTitle: '/settings/export-all',
      };
      for (final e in cases.entries) {
        await tester.tap(find.text(e.key));
        await tester.pumpAndSettle();
        expect(find.text('ROUTE ${e.value}'), findsOneWidget, reason: e.key);
        expect(find.byType(PaywallScreen), findsNothing, reason: e.key);
        router.pop();
        await tester.pumpAndSettle();
      }
    },
  );

  test('routes for backup/export/export-all are not wrapped in a gate', () {
    final src = File('lib/app/routes/settings_routes.dart').readAsStringSync();
    expect(src.contains('PremiumFeatureGate'), isFalse);
    expect(src.contains('showPaywall'), isFalse);
  });
}
