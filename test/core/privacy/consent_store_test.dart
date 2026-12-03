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
    useConsentOwner();
    tempDir = await Directory.systemTemp.createTemp('lifeos_consent_store_');
    await HiveService.initForTesting(tempDir.path);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  test('boş depo: hiçbir izin yok', () {
    expect(store.read(), ConsentSnapshot.empty);
    expect(store.readSyncedScope('user-a'), isNull);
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
    useConsentOwner('u1');
    expect(ConsentLocal.crashReportingConsented(), isTrue);
    useConsentOwner('baska-sahip');
    expect(
      ConsentLocal.crashReportingConsented(),
      isFalse,
      reason: 'sahip değişti: R3 kapalı, kayıt silinmedi',
    );
    expect(
      store.read().entry(ConsentPurpose.crashReport, accountId: 'u1')!.granted,
      isTrue,
    );
    useConsentOwner(null);
    expect(
      ConsentLocal.crashReportingConsented(),
      isFalse,
      reason: 'oturum yok',
    );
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
    expect(
      store
          .read()
          .entry(ConsentPurpose.crashReport, accountId: 'fixture-user')!
          .granted,
      isFalse,
    );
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

  test('son eşitlenen sunucu kapsamı hesap başına yazılır ve okunur', () async {
    expect(await store.writeSyncedScope('user-a', 'normal,health'), isTrue);
    expect(await store.writeSyncedScope('user-b', '?'), isTrue);
    expect(store.readSyncedScope('user-a'), 'normal,health');
    expect(store.readSyncedScope('user-b'), '?');
    expect(await store.writeSyncedScope('user-a', ''), isTrue);
    expect(store.readSyncedScope('user-a'), '');
    expect(store.readSyncedScope('user-b'), '?', reason: 'hesaplar bağımsız');
    expect(store.readSyncedScope('user-c'), isNull);
  });

  test('bozuk eşitleme kaydı boş sayılır, çökmez', () async {
    await HiveService.writeSecureSetting(
      SecureSettingsConsentStore.syncedKey,
      '{bozuk',
    );
    expect(store.readSyncedScope('user-a'), isNull);
    expect(await store.writeSyncedScope('user-a', 'normal'), isTrue);
    expect(store.readSyncedScope('user-a'), 'normal');
  });

  test(
    'okunamayan kayıt üstüne yazılmadan önce ham hâliyle yedeklenir',
    () async {
      await HiveService.writeSecureSetting(
        SecureSettingsConsentStore.recordsKey,
        '{bozuk',
      );
      expect(
        await store.write(consentFixture(granted: {ConsentPurpose.health})),
        isTrue,
      );
      expect(
        HiveService.readSecureSetting(SecureSettingsConsentStore.unreadableKey),
        '{bozuk',
      );
      expect(
        store.read().isGranted(
          ConsentPurpose.health,
          accountId: 'fixture-user',
        ),
        isTrue,
      );
    },
  );

  test(
    'purgeAccount: hesabın olayları ve eşleme kaydı gider, diğerleri kalır',
    () async {
      var s = ConsentSnapshot.empty;
      for (final a in ['u1', 'u2']) {
        s = s.withGrant(
          ConsentPurpose.crashReport,
          at: DateTime.utc(2026, 12, 3),
          source: 'x',
          accountId: a,
        );
      }
      await store.write(s);
      await store.writeSyncedScope('u1', 'normal');
      await store.writeSyncedScope('u2', 'normal');
      expect(await store.purgeAccount('u1'), isTrue);
      final after = store.read();
      expect(
        after.history(ConsentPurpose.crashReport, accountId: 'u1'),
        isEmpty,
      );
      expect(
        after.isGranted(ConsentPurpose.crashReport, accountId: 'u2'),
        isTrue,
      );
      expect(store.readSyncedScope('u1'), isNull);
      expect(store.readSyncedScope('u2'), 'normal');
      // Silinecek bir şey yoksa dokunmadan true.
      expect(await store.purgeAccount('yok'), isTrue);
    },
  );

  test(
    'purgeAccount: okunamayan ham kayıt ve yedek hesabın kimliğini taşıyorsa '
    'hesapla birlikte silinir; taşımıyorsa kalır',
    () async {
      await HiveService.writeSecureSetting(
        SecureSettingsConsentStore.recordsKey,
        '{"v":2,"log":[{"p":"crash_report","acct":"u1","bozuk":',
      );
      await HiveService.writeSecureSetting(
        SecureSettingsConsentStore.unreadableKey,
        '{"v":1,"entries":[{"acct":"u1"}]',
      );
      // Başka hesabın silinmesi okunamayan kayda dokunmaz.
      expect(await store.purgeAccount('u9'), isTrue);
      expect(
        HiveService.readSecureSetting(SecureSettingsConsentStore.recordsKey),
        isNotNull,
      );
      expect(await store.purgeAccount('u1'), isTrue);
      expect(
        HiveService.readSecureSetting(SecureSettingsConsentStore.recordsKey),
        isNull,
      );
      expect(
        HiveService.readSecureSetting(SecureSettingsConsentStore.unreadableKey),
        isNull,
      );
    },
  );

  test('purgeAccount: u1 silmek u10 kanıtını silmez; boş kimlik reddedilir; '
      'bilinmeyen şemalı geçerli kayıt korunur', () async {
    const key = SecureSettingsConsentStore.recordsKey;
    await HiveService.writeSecureSetting(
      key,
      '{"v":2,"log":[{"p":"crash_report","acct":"u10","bozuk":',
    );
    expect(await store.purgeAccount('u1'), isTrue);
    expect(HiveService.readSecureSetting(key), isNotNull);
    expect(await store.purgeAccount(''), isFalse);
    expect(HiveService.readSecureSetting(key), isNotNull);
    const future = '{"v":3,"log":[{"acct":"u1"}]}';
    await HiveService.writeSecureSetting(key, future);
    expect(await store.purgeAccount('u1'), isTrue);
    expect(HiveService.readSecureSetting(key), future);
  });

  test('purgeAccount: okunabilir kayıt varken ham metne dokunulmaz, yalnız '
      'hesabın olayları gider', () async {
    var s = ConsentSnapshot.empty;
    for (final a in ['u1', 'u2']) {
      s = s.withGrant(
        ConsentPurpose.crashReport,
        at: DateTime.utc(2026, 12, 3),
        source: 'x',
        accountId: a,
      );
    }
    await store.write(s);
    expect(await store.purgeAccount('u1'), isTrue);
    expect(
      store.read().isGranted(ConsentPurpose.crashReport, accountId: 'u2'),
      isTrue,
    );
    expect(
      HiveService.readSecureSetting(SecureSettingsConsentStore.recordsKey),
      isNot(contains('u1')),
    );
  });

  test('sağlam kayıt güncellenirken yedek oluşmaz', () async {
    await store.write(consentFixture(granted: {ConsentPurpose.health}));
    await store.write(consentFixture(granted: {ConsentPurpose.crashReport}));
    expect(
      HiveService.readSecureSetting(SecureSettingsConsentStore.unreadableKey),
      isNull,
    );
  });
}
