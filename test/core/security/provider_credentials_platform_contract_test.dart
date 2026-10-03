import 'dart:convert';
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

const privateKeychainGroup =
    r'$(AppIdentifierPrefix)$(PRODUCT_BUNDLE_IDENTIFIER)';

Object? keychainAccessGroups(String entitlements) {
  final result = Process.runSync('python3', [
    '-c',
    'import json, plistlib, sys; '
        'print(json.dumps(plistlib.loads(sys.argv[1].encode())["keychain-access-groups"]))',
    entitlements,
  ]);
  expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
  return jsonDecode(result.stdout as String);
}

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

  test('iOS declares only its app-private Keychain access group', () {
    final entitlements = File(
      'ios/Runner/Runner.entitlements',
    ).readAsStringSync();
    final project = File(
      'ios/Runner.xcodeproj/project.pbxproj',
    ).readAsStringSync();
    expect(keychainAccessGroups(entitlements), [privateKeychainGroup]);
    final assignments = RegExp(
      r'CODE_SIGN_ENTITLEMENTS = Runner/Runner\.entitlements;',
    ).allMatches(project).length;
    expect(assignments, greaterThan(0));
  });

  test('Keychain contract rejects shared, foreign and duplicate groups', () {
    final entitlements = File(
      'ios/Runner/Runner.entitlements',
    ).readAsStringSync();
    final privateEntry = '<string>$privateKeychainGroup</string>';
    for (final replacement in [
      '<string>group.com.mustafakaankocak.lifeos</string>',
      r'<string>$(AppIdentifierPrefix)com.example.other</string>',
      '$privateEntry<string>group.com.mustafakaankocak.lifeos</string>',
      '$privateEntry$privateEntry',
      '<!-- $privateEntry --><string>group.shared</string>',
    ]) {
      expect(entitlements, contains(privateEntry));
      expect(
        keychainAccessGroups(
          entitlements.replaceFirst(privateEntry, replacement),
        ),
        isNot(equals([privateKeychainGroup])),
        reason: replacement,
      );
    }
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
