// LIFE-P0-06 PR-A: yedek/dışa aktarma ve geri yükleme başka sahibin verisini
// taşımaz ve değiştirmez. Gerçek şifreli Hive; her kayıt sentetiktir.
// Aday izolasyonunun gerçek kanıtı: drift_capture_candidate_store_test (sahip
// izolasyonu) ve clear_scope_data_test (hesap silme). Yedek Drift'e bağlı
// DEĞİLDİR (exportBackupMap sabit 5 Hive bölümü); bu dosya yalnız Hive
// meta/odak/yetki/tracker sızıntısını sınar. Mevcut davranışı sabitler (kod değişmez).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/hive_today_focus_store.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

final class _Paths extends PathProviderPlatform {
  _Paths(this.documents);
  final Directory documents;
  @override
  Future<String?> getApplicationDocumentsPath() async => documents.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late Directory documents;
  late PathProviderPlatform previousPaths;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));
  const focus = HiveTodayFocusStore();
  const a = 'synthetic-owner-a';
  const b = 'synthetic-owner-b';

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lifeos_p006a_backup_');
    documents = await Directory('${root.path}/documents').create();
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(documents);
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'synthetic-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${root.path}/hive', cipher: cipher);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = 'ios';
    HiveService.debugBackupHomeDirectory = root.path;
    await HiveService.writeSchemaVersion(4);
    await HiveService.writeAppMeta({
      ...?HiveService.readAppMeta(),
      'deviceId': 'synthetic-meta-device',
    });

    ScopeService.setCurrentUserId(b);
    await HiveService.writeTracker('b-tracker', {
      'id': 'b-tracker',
      'name': 'B-PRIVATE-TRACKER',
    });
    await focus.write({TodayFocusArea.bills, TodayFocusArea.warranties});
    await HiveService.writeEntitlement({'tier': 'b-private-tier'});

    ScopeService.setCurrentUserId(a);
    await HiveService.writeTracker('a-tracker', {
      'id': 'a-tracker',
      'name': 'A-OWN-TRACKER',
    });
    await focus.write({TodayFocusArea.appointments});
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = null;
    HiveService.debugBackupHomeDirectory = null;
    EncryptedBoxOpener.debugCipherProvider = null;
    DeviceIdService.debugResetCacheForTesting();
    PathProviderPlatform.instance = previousPaths;
    await Hive.close();
    await root.delete(recursive: true);
  });

  void expectNoOtherOwnerTrace(String text) {
    for (final marker in [
      'B-PRIVATE-TRACKER',
      'b-private-tier',
      'synthetic-owner-b',
      'todayFocusAreas',
      'entitlement',
      'capture_candidates',
    ]) {
      expect(text, isNot(contains(marker)), reason: marker);
    }
  }

  // LIFE-230: "dosya" kolu kalktı. Düz yedek dosyası yazımı 1.6.x'te kalktı
  // (LIFE-142 PR3); dosya yalnız exportBackupJson çıktısının kopyasıydı, o
  // yüzden aynı yalıtım denetimi harita ve JSON üzerinde sürüyor.
  test('A export (map and JSON) carries none of B tracker, focus, '
      'entitlement or meta', () async {
    // Ön koşul: B'nin verisi gerçekten var; A'nın verisi dışa aktarılıyor.
    ScopeService.setCurrentUserId(b);
    expect(await focus.read(), hasLength(2));
    expect(HiveService.readEntitlement(), isNotNull);
    ScopeService.setCurrentUserId(a);
    expect(await focus.read(), {TodayFocusArea.appointments});

    final map = await HiveService.exportBackupMap();
    final json = await HiveService.exportBackupJson();

    expect(jsonEncode(map['data']), contains('A-OWN-TRACKER'));
    expect(json, contains('A-OWN-TRACKER'));
    for (final text in [jsonEncode(map), json]) {
      expectNoOtherOwnerTrace(text);
    }
    // Yapısal: yedek Drift içermez (ADR-0002 sınırı); yalnız 5 Hive bölümü.
    expect(
      (map['data'] as Map).keys,
      unorderedEquals([
        'categories',
        'entries',
        'plans',
        'journal',
        'tombstones',
      ]),
    );
  });

  test('restore as A leaves B meta slice, entitlement and tracker '
      'untouched, even when the file carries meta of its own', () async {
    ScopeService.setCurrentUserId(b);
    final bMetaBefore = jsonEncode(HiveService.readScopedMeta());
    // Dilim 5: odak artık şifreli kutuda (meta diliminde değil).
    expect(bMetaBefore, isNot(contains('todayFocusAreas')));
    expect(bMetaBefore, contains('b-private-tier'));
    final bFocusBefore = await focus.read();
    ScopeService.setCurrentUserId(a);
    final aMetaBefore = jsonEncode(HiveService.readScopedMeta());
    final deviceMetaBefore = HiveService.readAppMeta()!['deviceId'];
    expect(deviceMetaBefore, 'synthetic-meta-device');

    // Yedek dosyası kendi meta/odak/yetki içeriğini taşımaya çalışıyor.
    final json = jsonEncode({
      'meta': {
        'schemaVersion': 4,
        'todayFocusAreas': ['bills'],
        'entitlement': {'tier': 'injected'},
        'scopes': {
          b: {
            'todayFocusAreas': ['appointments'],
            'entitlement': {'tier': 'injected'},
          },
        },
      },
      'data': {
        'categories': [
          {'id': 'imported-tracker', 'name': 'Synthetic imported tracker'},
        ],
        'entries': <Object?>[],
        'plans': <Object?>[],
        'journal': <Object?>[],
        'tombstones': <Object?>[],
        'scopes': {
          b: {
            'todayFocusAreas': ['appointments'],
          },
        },
      },
    });
    await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);

    // Geri yükleme gerçekten çalıştı (A'nın tracker'ı yedekten geldi).
    expect(HiveService.readTrackers().map((t) => t['id']), [
      'imported-tracker',
    ]);
    expect(jsonEncode(HiveService.readScopedMeta()), aMetaBefore);
    expect(await focus.read(), {TodayFocusArea.appointments});
    expect(HiveService.readAppMeta()!['deviceId'], deviceMetaBefore);

    ScopeService.setCurrentUserId(b);
    expect(jsonEncode(HiveService.readScopedMeta()), bMetaBefore);
    expect(await focus.read(), bFocusBefore);
    expect(HiveService.readEntitlement(), {'tier': 'b-private-tier'});
    expect(HiveService.readTrackers().map((t) => t['id']), ['b-tracker']);
    expect(jsonEncode(HiveService.readAppMeta()), isNot(contains('injected')));
  });
}
