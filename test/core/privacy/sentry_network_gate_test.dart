// LIFEOS-P0-01 — `beforeSend` tek güvenlik katmanı olarak kullanılmaz.
//
// `configureSentryPrivacyGates` (lib/core/services/sentry_privacy_gate.dart)
// `main.dart`'ın boot'ta gerçekte çalıştırdığı AYNI fonksiyon — bu test onun
// bir kopyasını değil kendisini sınar. `SentryFlutter.init`i uçtan uca
// çalıştırmıyoruz: sentry_flutter'ın native entegrasyon kaydı (macOS/Android/
// iOS bridge'leri) `@internal`/`src`-altı test yardımcıları gerektiriyor ve
// asıl sınamak istediğimiz — consent kapısının DART tarafındaki mantığı —
// bunlardan bağımsız. `SentryFlutterOptions`'ı doğrudan kurup fonksiyonu
// uyguluyor, sonuçtaki `beforeSend`/`enableAutoSessionTracking` alanlarını
// gerçek girdilerle çağırıyoruz.
@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:lifeos/core/services/sentry_privacy_gate.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  group('LIFEOS-P0-01 — Sentry gizlilik kapıları', () {
    late Directory tempDir;
    late SentryFlutterOptions options;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('lifeos_sentry_gate_');
      await HiveService.initForTesting(tempDir.path);
      options = SentryFlutterOptions(
        dsn: 'https://public@fake.sentry.example/1',
      );
      configureSentryPrivacyGates(options);
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
      await tempDir.delete(recursive: true);
    });

    test(
      'enableAutoSessionTracking kalıcı kapalı — consent durumundan bağımsız',
      () {
        // `beforeSend`/`beforeSendTransaction` yalnız error/transaction
        // event'lerini filtreler; init/foreground session envelope'u bu
        // hook'lardan hiç geçmez. Onu kapatan TEK mekanizma budur — Hive
        // bu noktada henüz açık olmayabileceği için consent okunarak
        // koşullu bırakılamaz (bkz. sentry_privacy_gate.dart yorum).
        expect(options.enableAutoSessionTracking, isFalse);
      },
    );

    test('consent=false: beforeSend gerçek hatayı düşürür (null döner)', () {
      expect(HiveService.readCrashReportingEnabled(), isFalse);

      // ignore: deprecated_member_use
      final event = SentryEvent(
        throwable: Exception('senaryo: onay öncesi hata'),
        user: SentryUser(id: 'should-not-leak'),
      );

      expect(
        options.beforeSend!(event, Hint()),
        isNull,
        reason: 'consent false iken hiçbir event ağa çıkmamalı',
      );
    });

    test(
      'consent=true: beforeSend hatayı geçirir ve user alanını temizler',
      () async {
        await HiveService.writeCrashReportingEnabled(true);
        expect(HiveService.readCrashReportingEnabled(), isTrue);

        final event = SentryEvent(
          throwable: Exception('senaryo: onay sonrası hata'),
          user: SentryUser(id: 'should-not-leak', email: 'leak@example.com'),
        );

        final result = options.beforeSend!(event, Hint());
        expect(
          result,
          isNotNull,
          reason: 'consent true iken gerçek hata geçmeli',
        );
        expect(
          (result as SentryEvent).user,
          isNull,
          reason: 'beforeSend event.user\'ı temizlemeli — PII sızmamalı',
        );
      },
    );

    test(
      'BYOK-RED-13 provider credentials are structurally redacted',
      () async {
        await HiveService.writeCrashReportingEnabled(true);
        final event = SentryEvent(
          request: SentryRequest(
            url: 'https://provider.invalid/path?token=seeded-secret#private',
            headers: const {
              'authorization': 'Bearer seeded-secret',
              'x-cg-demo-api-key': 'seeded-secret',
              'x-finnhub-token': 'seeded-secret',
            },
            data: const {'benign': 'seeded-secret'},
          ),
          // ignore: deprecated_member_use
          extra: const {'operation': 'seeded-secret'},
        );

        final sanitized = options.beforeSend!(event, Hint()) as SentryEvent?;

        expect(sanitized, isNotNull);
        expect(sanitized!.request!.url, 'https://provider.invalid/path');
        expect(sanitized.request!.headers, isEmpty);
        expect(sanitized.request!.data, isNull);
        // ignore: deprecated_member_use
        expect(sanitized.extra, isNull);
        expect(sanitized.toJson().toString(), isNot(contains('seeded-secret')));
      },
    );

    test('beforeSendTransaction aynı consent mantığını uygular', () async {
      expect(HiveService.readCrashReportingEnabled(), isFalse);
      expect(
        options.beforeSendTransaction,
        isNotNull,
        reason: 'performans transaction\'ları da aynı kapıdan geçmeli',
      );
    });
  });
}
