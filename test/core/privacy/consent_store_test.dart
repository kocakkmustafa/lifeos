import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';

import '../../helpers/consent_fixtures.dart';

void main() {
  late Directory tempDir;
  const store = SecureSettingsConsentStore();

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_consent_store_');
    await HiveService.initForTesting(tempDir.path);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  test('boş depo: hiçbir izin yok', () {
    expect(store.read(), ConsentSnapshot.empty);
    expect(store.readPendingSync(), isNull);
    expect(ConsentLocal.crashReportingConsented(), isFalse);
  });

  test('yaz → geri oku: tüm alanlar korunur ve yazma doğrulanır', () async {
    final snap = consentFixture(
      granted: {
        ConsentPurpose.aiTransfer,
        ConsentPurpose.health,
        ConsentPurpose.crashReport,
      },
      accountId: 'u1',
      aiScope: {AiDataClass.finance},
    );
    expect(await store.write(snap), isTrue);
    expect(store.read(), snap);
    expect(ConsentLocal.crashReportingConsented(), isTrue);
  });

  test('kayıt şifreli kutuda TEK anahtar altında durur (içerik yok)', () async {
    await store.write(consentFixture(granted: {ConsentPurpose.health}));
    final raw = HiveService.readSecureSetting(
      SecureSettingsConsentStore.recordsKey,
    );
    expect(raw, isA<String>());
    expect(raw as String, isNot(contains('merhaba')));
    expect(raw, contains('"p":"health"'));
  });

  test('geri çekme kaydı kalıcıdır ve izni kapatır', () async {
    var snap = consentFixture(granted: {ConsentPurpose.crashReport});
    await store.write(snap);
    snap = snap.withWithdrawal(
      ConsentPurpose.crashReport,
      at: DateTime.utc(2026, 12, 4),
      source: 'x',
    );
    await store.write(snap);
    expect(ConsentLocal.crashReportingConsented(), isFalse);
    expect(store.read().entry(ConsentPurpose.crashReport)!.granted, isFalse);
  });

  test('bozuk değer okunursa izin yok (kapalı-başarısız)', () async {
    await HiveService.writeSecureSetting(
      SecureSettingsConsentStore.recordsKey,
      '{bozuk',
    );
    expect(store.read(), ConsentSnapshot.empty);
    expect(ConsentLocal.crashReportingConsented(), isFalse);
  });

  test(
    'kutu açık değilken (erken açılış) okuma izin yok der, yazma başarısız',
    () async {
      await Hive.close();
      expect(store.read(), ConsentSnapshot.empty);
      expect(ConsentLocal.crashReportingConsented(), isFalse);
      expect(
        await store.write(
          consentFixture(granted: {ConsentPurpose.crashReport}),
        ),
        isFalse,
        reason: 'saklanamayan kayıt başarılı sayılmaz',
      );
    },
  );

  test('bekleyen sunucu eşleme işareti yazılır, okunur, silinir', () async {
    expect(await store.writePendingSync('user-a'), isTrue);
    expect(store.readPendingSync(), 'user-a');
    expect(await store.writePendingSync(null), isTrue);
    expect(store.readPendingSync(), isNull);
  });
}
