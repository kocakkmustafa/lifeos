import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/crash_reporting_gate.dart';
import 'package:lifeos/core/services/diagnostics_settings_provider.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';

import '../../helpers/consent_fixtures.dart';

void main() {
  late Directory tempDir;
  const store = SecureSettingsConsentStore();

  setUp(() async {
    useConsentOwner();
    tempDir = await Directory.systemTemp.createTemp('lifeos_crash_consent_');
    await HiveService.initForTesting(tempDir.path);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  test('çökme raporu yalnız bayrak VE R3 kaydı birlikte varken açık', () async {
    expect(crashReportingAllowed(), isFalse);

    await HiveService.writeCrashReportingEnabled(true);
    expect(
      crashReportingAllowed(),
      isFalse,
      reason: 'eski kullanıcı: bayrak açık ama R3 kaydı yok → KAPALI',
    );

    await store.write(consentFixture(granted: {ConsentPurpose.crashReport}));
    expect(crashReportingAllowed(), isTrue);

    await HiveService.writeCrashReportingEnabled(false);
    expect(crashReportingAllowed(), isFalse, reason: 'bayrak kapalı');
  });

  test('R3 metni değişince (eski kayıt) rapor kapanır', () async {
    await HiveService.writeCrashReportingEnabled(true);
    await store.write(
      ConsentSnapshot([
        ConsentEntry(
          purpose: ConsentPurpose.crashReport,
          granted: true,
          textVersion: 'crash-v0',
          scopeVersion: 1,
          decidedAt: DateTime.utc(2026, 1, 1),
          source: 'old',
        ),
      ]),
    );
    expect(crashReportingAllowed(), isFalse);
  });

  group('ayar anahtarı R3 rızasını yazar', () {
    ProviderContainer make() {
      final c = ProviderContainer(
        overrides: [consentAccountIdProvider.overrideWithValue('fixture-user')],
      );
      addTearDown(c.dispose);
      return c;
    }

    test(
      'AÇ: kayıt (metin sürümü, ekran) + bayrak; KAPAT: geri çekme kaydı',
      () async {
        final c = make();
        expect(c.read(crashReportingEnabledProvider), isFalse);

        await c.read(crashReportingEnabledProvider.notifier).setEnabled(true);
        expect(c.read(crashReportingEnabledProvider), isTrue);
        final e = store.read().entry(
          ConsentPurpose.crashReport,
          accountId: 'fixture-user',
        )!;
        expect(e.granted, isTrue);
        expect(e.textVersion, ConsentPurpose.crashReport.textVersion);
        expect(e.source, 'settings.privacy');
        expect(HiveService.readCrashReportingEnabled(), isTrue);
        expect(crashReportingAllowed(), isTrue);

        await c.read(crashReportingEnabledProvider.notifier).setEnabled(false);
        expect(c.read(crashReportingEnabledProvider), isFalse);
        expect(
          store
              .read()
              .entry(ConsentPurpose.crashReport, accountId: 'fixture-user')!
              .granted,
          isFalse,
        );
        expect(crashReportingAllowed(), isFalse);
        expect(HiveService.readCrashReportingEnabled(), isFalse);
      },
    );

    test('rıza kaydı saklanamazsa AÇILMAZ', () async {
      final failing = InMemoryConsentStore()..failWrites = true;
      final c = ProviderContainer(
        overrides: [
          consentAccountIdProvider.overrideWithValue(null),
          consentStoreProvider.overrideWithValue(failing),
        ],
      );
      addTearDown(c.dispose);
      await c.read(crashReportingEnabledProvider.notifier).setEnabled(true);
      expect(c.read(crashReportingEnabledProvider), isFalse);
      expect(HiveService.readCrashReportingEnabled(), isFalse);
    });

    test(
      'rıza servisi geri çekince ayar anahtarı da kapanır (tek durum)',
      () async {
        final c = make();
        await c.read(crashReportingEnabledProvider.notifier).setEnabled(true);
        await c
            .read(consentServiceProvider)
            .withdraw(ConsentPurpose.crashReport, source: 'consent.center');
        expect(c.read(crashReportingEnabledProvider), isFalse);
        expect(crashReportingAllowed(), isFalse);
      },
    );
  });
}
