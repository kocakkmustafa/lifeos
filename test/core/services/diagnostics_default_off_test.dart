// LIFEOS-P0-01 — crash-reporting (Sentry) varsayılanı YANLIŞTI.
//
// `HiveService.readCrashReportingEnabled()` hem "anahtar hiç yazılmamış"
// hem de "okuma istisnası" yollarında `true` (raporlama AÇIK) dönüyordu —
// kod yorumunun kendi ifadesiyle: "Default TRUE (reporting ON)". Privacy
// Center anlatısı ve roadmap kararı bunun tersini istiyor: kullanıcı açıkça
// onay VERENE kadar hiçbir crash/analytics trafiği çıkmamalı.
//
// Bu test dosyası temiz (hiç yazılmamış) bir Hive kutusunda hem storage
// katmanını hem Riverpod provider'ını `false` beklentisiyle kilitler.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/services/diagnostics_settings_provider.dart';
import 'package:lifeos/core/storage/hive_service.dart';

import '../../helpers/consent_fixtures.dart';

void main() {
  group('temiz Hive — hiç onay verilmemiş kurulum', () {
    late Directory tempDir;

    setUp(() async {
      useConsentOwner();
      tempDir = await Directory.systemTemp.createTemp('lifeos_diagnostics_');
      await HiveService.initForTesting(tempDir.path);
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
      await tempDir.delete(recursive: true);
    });

    test('readCrashReportingEnabled() varsayılan olarak false döner', () {
      expect(
        HiveService.readCrashReportingEnabled(),
        isFalse,
        reason:
            'kullanıcı açıkça onay vermeden crash/analytics trafiği '
            'çıkmamalı — anahtar hiç yazılmamışken "açık" varsaymak '
            'privacy-first anlatısıyla çelişir',
      );
    });

    test('crashReportingEnabledProvider ilk state\'i false', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(crashReportingEnabledProvider), isFalse);
    });

    test(
      'explicit setEnabled(true) sonrası storage VE provider true olur',
      () async {
        final container = ProviderContainer(
          overrides: [
            consentAccountIdProvider.overrideWithValue('fixture-user'),
          ],
        );
        addTearDown(container.dispose);

        // Onay öncesi ikisi de false olmalı (regresyon kontrolü).
        expect(container.read(crashReportingEnabledProvider), isFalse);
        expect(HiveService.readCrashReportingEnabled(), isFalse);

        await container
            .read(crashReportingEnabledProvider.notifier)
            .setEnabled(true);

        expect(container.read(crashReportingEnabledProvider), isTrue);
        expect(HiveService.readCrashReportingEnabled(), isTrue);
      },
    );

    test(
      'true\'ya çekilip tekrar false\'a döndürülebilir (round-trip)',
      () async {
        final container = ProviderContainer(
          overrides: [
            consentAccountIdProvider.overrideWithValue('fixture-user'),
          ],
        );
        addTearDown(container.dispose);

        await container
            .read(crashReportingEnabledProvider.notifier)
            .setEnabled(true);
        expect(HiveService.readCrashReportingEnabled(), isTrue);

        await container
            .read(crashReportingEnabledProvider.notifier)
            .setEnabled(false);
        expect(HiveService.readCrashReportingEnabled(), isFalse);
      },
    );
  });

  group('Hive hiç init edilmemiş — okuma istisnası yolu', () {
    // L-046 emsaliyle aynı desen: Hive KASITLI init edilmez, üretimde de
    // gerçekleşebilen "kutu henüz hazır değil" durumunu birebir taklit eder.
    // Eski davranış bu yolda da `true` (açık) dönüyordu — fail-open bir
    // privacy anahtarı, en riskli durumda (çok erken boot) en yanlış
    // varsayılanı seçiyordu.
    test('readCrashReportingEnabled() istisna yolunda da false döner', () {
      expect(
        HiveService.readCrashReportingEnabled(),
        isFalse,
        reason:
            'meta box açık değilken de "kapalı" varsayılmalı — erken '
            'boot penceresinde telemetry sızıntısını önler',
      );
    });
  });
}
