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

  test('data anahtarı Map değil (List / String / sayı) reddedilir; veri, '
      'schemaVersion ve güvenlik yedeği dokunulmaz', () async {
    for (final bad in <Object>[
      ['not', 'a', 'map'],
      'bozuk',
      42,
    ]) {
      await expectRejectedUntouched(
        jsonEncode({
          'meta': {'schemaVersion': 9},
          'data': bad,
        }),
      );
    }
  });

  // LIFE-230 birleşmesi (sınıflama: YENİDEN YAZILDI, silinmedi). Eski davranış
  // (`data` yoksa boş "replace" gibi koş, düz güvenlik yedeği yaz, yalnız
  // schemaVersion'ı yaz) 1.6.x'te kalktı: düz yedek yazıcısı gitti (LIFE-142
  // PR3; geri yükleme öncesi koruma şifreli `restore_intent_v1` anlık görüntüsü
  // ve `recoverInterruptedRestore` geri almasıdır) ve `data` bölümü olmayan
  // dosya yıkıcı adımdan ÖNCE reddedilir. Koruma niyeti aynı: veriye dokunulmaz.
  test('data anahtarı yok ya da null: yıkıcı adımdan ÖNCE reddedilir '
      '(FormatException); veri ve schemaVersion dokunulmaz, düz güvenlik '
      'yedeği YAZILMAZ', () async {
    for (final doc in <Map<String, Object?>>[
      {
        'meta': {'schemaVersion': 9},
      },
      {
        'meta': {'schemaVersion': 9},
        'data': null,
      },
    ]) {
      await expectRejectedUntouched(jsonEncode(doc));
      expect(HiveService.readSchemaVersion(), 4);
    }
    Object? error;
    try {
      await HiveService.restoreBackupFromJson(
        jsonEncode({
          'meta': {'schemaVersion': 9},
        }),
        mode: RestoreMode.replace,
      );
    } catch (caught) {
      error = caught;
    }
    expect(
      error,
      isA<FormatException>().having(
        (e) => e.message,
        'message',
        'Backup has no data section',
      ),
    );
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
