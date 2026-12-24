import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/migrations/migration_runner.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_migration_ahead_');
    FlutterSecureStorage.setMockInitialValues({});
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId('user-a');
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  List<String> messages() => HiveService.getRecentLogs(50)
      .where((row) => row['tag'] == 'migration')
      .map((row) => '${row['message']}')
      .toList();

  test(
    'data written by a newer app is left alone and the refusal is logged',
    () async {
      final ahead = MigrationRunner.currentSchemaVersion + 3;
      await HiveService.writeSchemaVersion(ahead);

      await MigrationRunner.ensureUpToDate();

      // Not lowered, no step run: the newer app's data stays as it was.
      expect(HiveService.readSchemaVersion(), ahead);
      expect(messages(), contains('schema_version_ahead'));
      expect(messages(), isNot(contains('migration_start')));
    },
  );

  test(
    'current data starts a normal run, so the check above is not vacuous',
    () async {
      await HiveService.writeSchemaVersion(
        MigrationRunner.currentSchemaVersion,
      );

      await MigrationRunner.ensureUpToDate();

      expect(
        HiveService.readSchemaVersion(),
        MigrationRunner.currentSchemaVersion,
      );
      expect(messages(), isNot(contains('schema_version_ahead')));
      expect(messages(), contains('migration_start'));
    },
  );
}
