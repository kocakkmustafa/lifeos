import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';

ProcessResult checkBackupContract({String? backup, String? extraction}) =>
    Process.runSync('python3', [
      'tool/provider_backup_contract_check.py',
      '--manifest',
      'android/app/src/main/AndroidManifest.xml',
      '--backup',
      backup ?? 'android/app/src/main/res/xml/backup_rules.xml',
      '--extraction',
      extraction ?? 'android/app/src/main/res/xml/data_extraction_rules.xml',
    ]);

void main() {
  test('BYOK-RED-19 provider credentials are device-only and excluded', () {
    final ios = FlutterSecureStorageDriver.iosOptions.toMap();
    expect(ios['accessibility'], 'first_unlock_this_device');
    expect(ios['synchronizable'], 'false');
    expect(ios, isNot(contains('groupId')));

    final android = FlutterSecureStorageDriver.androidOptions.toMap();
    expect(android['storageNamespace'], 'lifeos.provider_credential.v1');
    expect(android['resetOnError'], 'false');

    final structural = checkBackupContract();
    expect(
      structural.exitCode,
      0,
      reason: '${structural.stdout}${structural.stderr}',
    );
    expect(structural.stdout, contains('PROVIDER_BACKUP_CONTRACT_OK'));
  });

  test('iOS declares no shared Keychain access group', () {
    final entitlements = File(
      'ios/Runner/Runner.entitlements',
    ).readAsStringSync();
    final project = File(
      'ios/Runner.xcodeproj/project.pbxproj',
    ).readAsStringSync();
    expect(entitlements, isNot(contains('keychain-access-groups')));
    final assignments = RegExp(
      r'CODE_SIGN_ENTITLEMENTS = Runner/Runner\.entitlements;',
    ).allMatches(project).length;
    expect(assignments, greaterThan(0));
  });

  test('structural checker rejects comments and live include', () {
    final directory = Directory.systemTemp.createTempSync(
      'lifeos-backup-contract-',
    );
    addTearDown(() => directory.deleteSync(recursive: true));
    final unsafe = File('${directory.path}/unsafe-backup.xml')
      ..writeAsStringSync('''
<?xml version="1.0" encoding="utf-8"?>
<full-backup-content>
  <!-- <exclude domain="database" /> -->
  <include    domain='database' />
  <exclude domain="sharedpref" />
  <exclude domain="file" />
</full-backup-content>
''');
    final result = checkBackupContract(backup: unsafe.path);
    expect(result.exitCode, isNot(0));
    expect(result.stderr, contains('provider backup contract rejected'));
  });
}
