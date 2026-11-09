// LIFE-P0-06 PR-B — bozuk yedek geri yüklemesi mevcut veriye dokunmaz.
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
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

final class _FixturePaths extends PathProviderPlatform {
  _FixturePaths(this.documents);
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
  const owner = 'synthetic-corrupt-owner';

  Future<Map<String, Object?>> snapshot() async => {
    'data': (await HiveService.exportBackupMap())['data'],
    'schemaVersion': HiveService.readSchemaVersion(),
  };

  Future<void> reopen() async {
    await Hive.close();
    await HiveService.initForTesting('${root.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId(owner);
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lifeos_p006b_corrupt_');
    documents = await Directory('${root.path}/documents').create();
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _FixturePaths(documents);
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'synthetic-corrupt-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${root.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId(owner);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = 'ios';
    HiveService.debugBackupHomeDirectory = root.path;
    await HiveService.writeSchemaVersion(4);
    await HiveService.writeTracker('original-tracker', {
      'id': 'original-tracker',
      'name': 'Synthetic original tracker',
    });
    await HiveService.writeTrackerEntry('original-entry', {
      'id': 'original-entry',
      'trackerId': 'original-tracker',
      'value': 17,
    });
    await HiveService.writeBox('journal_entries', [
      {
        'id': 'original-journal',
        'date': '2026-10-19T00:00:00.000Z',
        'content': 'Synthetic original journal',
      },
    ]);
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    HiveService.debugBackupOperatingSystem = null;
    HiveService.debugBackupHomeDirectory = null;
    EncryptedBoxOpener.debugCipherProvider = null;
    DeviceIdService.debugResetCacheForTesting();
    PathProviderPlatform.instance = previousPaths;
    await Hive.close();
    await root.delete(recursive: true);
  });

  Future<int> safetyExports() async {
    final dir = Directory('${documents.path}/lifeos_backups');
    if (!await dir.exists()) return 0;
    return (await dir.list(recursive: true, followLinks: false).toList())
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .length;
  }

  Future<void> expectRejectedUntouched(String json) async {
    final before = await snapshot();
    expect(await safetyExports(), 0, reason: 'ön koşul: yedek dosyası yok');
    // Ön koşul: korunacak veri gerçekten var.
    expect((before['data'] as Map)['categories'], isNotEmpty);
    expect((before['data'] as Map)['journal'], isNotEmpty);
    Object? error;
    try {
      await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);
    } catch (caught) {
      error = caught;
    }
    expect(error, isA<FormatException>());
    expect(
      await safetyExports(),
      0,
      reason: 'ret, güvenlik yedeğinden ÖNCE olmalı',
    );
    await reopen();
    expect(await snapshot(), before);
  }

  test('kesik JSON reddedilir, kutular ve schemaVersion aynı kalır', () async {
    final valid = jsonEncode({
      'meta': {'schemaVersion': 9},
      'data': {
        'categories': [
          {'id': 'imported', 'name': 'X'},
        ],
      },
    });
    await expectRejectedUntouched(valid.substring(0, valid.length - 7));
  });

  test('kök Map değil (List / String) reddedilir, veri aynı kalır', () async {
    await expectRejectedUntouched(jsonEncode(<Object?>[1, 2]));
    await expectRejectedUntouched(jsonEncode('bozuk'));
  });

  test('BULGU: data bölümü Map değil (List) -> ret YOK; güvenlik yedeği '
      'yazılır, kutular dokunulmaz, meta.schemaVersion yazılır', () async {
    const reason =
        'BULGU sabitlemesi bozuldu: restore data=List durumunu artık farklı '
        'işliyor (LIFE-P0-06 bulgusu düzeldiyse bu testi reddetme '
        'beklentisine çevir)';
    final before = await snapshot();
    expect((before['data'] as Map)['categories'], isNotEmpty);
    expect(await safetyExports(), 0);
    final json = jsonEncode({
      'meta': {'schemaVersion': 9},
      'data': ['not', 'a', 'map'],
    });
    // Bugünkü davranış: hata fırlatmaz (restoreBackupFromJson'da
    // `map['data'] is Map ? ... : {}`); güvenlik yedeği yazılır
    // (hive_service.dart ~2103), hiçbir bölüm "geri yüklenebilir" sayılmadığı
    // için kutular temizlenmez; şema numarası ise 4 -> 9 olur.
    try {
      await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);
    } on FormatException catch (e) {
      fail('$reason (FormatException: $e)');
    }
    await reopen();
    final after = await snapshot();
    expect(after['data'], before['data'], reason: reason);
    expect(after['schemaVersion'], 9, reason: reason);
    expect(await safetyExports(), 1, reason: reason);
  });

  test('bir bölümde yanlış tip (entries: String) yalnız o bölümü atlar; '
      'geçerli kardeş bölüm uygulanır, atlanan bölüm korunur', () async {
    final before = (await snapshot())['data'] as Map;
    expect(before['entries'], isNotEmpty);
    final json = jsonEncode({
      'data': {
        'categories': [
          {'id': 'imported', 'name': 'Y'},
        ],
        'entries': 'not a list',
      },
    });
    await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);
    await reopen();
    final after = (await snapshot())['data'] as Map;
    expect(after['entries'], before['entries']);
    expect((after['categories'] as List).single['id'], 'imported');
  });
}
