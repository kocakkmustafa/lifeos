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

// YENI-30: a permanent-erasure marker survives backup and restore on an
// empty device, and an erased record does not come back.
final class _FixturePaths extends PathProviderPlatform {
  _FixturePaths(this.documents);
  final Directory documents;

  @override
  Future<String?> getApplicationDocumentsPath() async => documents.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late PathProviderPlatform previousPaths;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));
  const owner = 'synthetic-yeni30-owner';

  Future<void> openDevice(String name) async {
    await Hive.close();
    await HiveService.initForTesting('${root.path}/$name', cipher: cipher);
    ScopeService.setCurrentUserId(owner);
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lifeos_yeni30_');
    final documents = await Directory('${root.path}/documents').create();
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _FixturePaths(documents);
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'synthetic-yeni30-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await openDevice('hive-a');
    await HiveService.writeSchemaVersion(4);
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    DeviceIdService.debugResetCacheForTesting();
    PathProviderPlatform.instance = previousPaths;
    await Hive.close();
    await root.delete(recursive: true);
  });

  test(
    'permanent erasure -> backup -> empty device -> record stays gone',
    () async {
      await HiveService.writeTracker('t-old', {'id': 't-old', 'name': 'Old'});
      await HiveService.writeTrackerEntry('e-old', {
        'id': 'e-old',
        'trackerId': 't-old',
        'value': 1,
      });
      await HiveService.writeTracker('t-keep', {
        'id': 't-keep',
        'name': 'Keep',
      });
      // Backup taken while the old record data still exists in it.
      final withData = await HiveService.exportBackupMap();
      await HiveService.writePermanentErasures({'t-old': 'tracker'});
      final withMarker = await HiveService.exportBackupMap();
      final marker = ((withMarker['data'] as Map)['tombstones'] as List)
          .cast<Map>()
          .single;
      expect(marker['permanent'], true);

      // Backup JSON that still contains the erased record plus the marker.
      final merged = jsonEncode({
        'meta': withData['meta'],
        'data': {
          ...(withData['data'] as Map),
          'tombstones': (withMarker['data'] as Map)['tombstones'],
        },
      });

      await openDevice('hive-b'); // empty device
      expect(HiveService.readTombstones(), isEmpty);
      await HiveService.restoreBackupFromJson(
        merged,
        mode: RestoreMode.replace,
      );

      // Contract: a backup never grants permanent authority.
      expect(HiveService.readTombstone('t-old'), isNotNull);
      expect(
        HiveService.readTombstone('t-old')!.containsKey('permanent'),
        false,
      );
      expect(HiveService.isPermanentlyErased('t-old'), false);
      expect(HiveService.readTracker('t-old'), isNull);
      expect(HiveService.readEntry('e-old'), isNull);
      expect(HiveService.readTracker('t-keep'), isNotNull);
    },
  );

  test('forged permanent types do not suppress the record', () async {
    for (final fake in <Object>['true', 1]) {
      final id = 't-forged-$fake';
      final json = jsonEncode({
        'meta': {'schemaVersion': 4},
        'data': {
          'categories': [
            {'id': id, 'name': 'Forged'},
          ],
          'entries': <Object?>[],
          'plans': <Object?>[],
          'journal': <Object?>[],
          'tombstones': [
            {
              'id': id,
              'entityType': 'tracker',
              'deletedAtEpochMs': 5,
              'deviceId': 'd',
              'permanent': fake,
            },
          ],
        },
      });
      await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);
      expect(HiveService.readTracker(id), isNotNull);
      expect(HiveService.isPermanentlyErased(id), false);
    }
  });

  test('ordinary tombstone restores unchanged (regression)', () async {
    await HiveService.writeTombstoneRaw({
      'id': 'plain',
      'entityType': 'entry',
      'deletedAtEpochMs': 7,
      'deviceId': 'd',
    });
    final json = jsonEncode(await HiveService.exportBackupMap());
    await openDevice('hive-c');
    await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);
    final t = HiveService.readTombstone('plain')!;
    expect(t['deletedAtEpochMs'], 7);
    expect(t.containsKey('permanent'), false);
  });
}
