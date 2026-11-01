import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

String _digest(File file) => sha256.convert(file.readAsBytesSync()).toString();

Future<void> _zip(File archive, String inner, String value) async {
  final root = Directory(
    '${archive.parent.path}/${archive.uri.pathSegments.last}.root',
  );
  File('${root.path}/$inner')
    ..createSync(recursive: true)
    ..writeAsStringSync(value);
  final result = await Process.run('python3', [
    '-c',
    'import pathlib,sys,zipfile; r=pathlib.Path(sys.argv[1]); '
        'z=zipfile.ZipFile(sys.argv[2],"w",zipfile.ZIP_DEFLATED); '
        '[z.write(p,p.relative_to(r)) for p in r.rglob("*") if p.is_file()]; z.close()',
    root.path,
    archive.path,
  ]);
  expect(result.exitCode, 0);
}

void main() {
  test(
    'BYOK-RED-22 invalid evidence stops before signing; valid reaches spy',
    () async {
      final dir = await Directory.systemTemp.createTemp('lifeos-byok-release-');
      addTearDown(() => dir.delete(recursive: true));
      final android = File('${dir.path}/unsigned.aab');
      final ios = File('${dir.path}/unsigned.ipa');
      await _zip(android, 'assets/flutter_assets/kernel_blob.bin', 'clean-aab');
      await _zip(ios, 'Payload/Runner.app/App', 'clean-ipa');
      final inventory = File('${dir.path}/inventory.sha256');
      final scanRun = await Process.run(
        'bash',
        [
          'tool/provider_binary_secret_check.sh',
          '--inventory',
          inventory.path,
          android.path,
          ios.path,
        ],
        environment: {'BYOK_SCAN_ROOT': '${dir.path}/scan-root'},
      );
      expect(scanRun.exitCode, 0);
      final aHash = _digest(android);
      final iHash = _digest(ios);
      final rotation = File('${dir.path}/rotation.json')
        ..writeAsStringSync(
          jsonEncode({
            'schemaVersion': 1,
            'providers': [
              for (final provider in ['huggingFace', 'coinGecko', 'finnhub'])
                {
                  'provider': provider,
                  'actorRole': 'FOUNDER_ACCOUNT_HOLDER',
                  'confirmationReference':
                      'ROT-${provider.toUpperCase()}-20260830',
                  'revokedAt': '2026-08-30T09:00:00Z',
                  'replacementDisposition': 'NOT_CREATED',
                  'historicalCredentialRevoked': true,
                },
            ],
          }),
        );
      final scan = File('${dir.path}/scan.json')
        ..writeAsStringSync(
          jsonEncode({
            'scanVerdict': 'CLEAN',
            'inventoryPath': inventory.path,
            'inventorySha256': _digest(inventory),
            'requiredInnerPaths': [
              'extracted/$aHash/assets/flutter_assets/kernel_blob.bin',
              'extracted/$iHash/Payload/Runner.app/App',
            ],
            'artifacts': {android.path: aHash, ios.path: iHash},
          }),
        );
      const commit = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
      const tree = 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb';
      final privacy = File('${dir.path}/privacy.json')
        ..writeAsStringSync(
          jsonEncode({
            'verdict': 'PRIVACY_PARITY_ACCEPTED',
            'commit': commit,
            'providers': ['huggingFace', 'coinGecko', 'finnhub'],
            'dataSafety': 'DEVICE_LOCAL_BYOK_DIRECT_TO_SELECTED_PROVIDER',
          }),
        );
      final r2 = File('${dir.path}/r2.json')
        ..writeAsStringSync(
          jsonEncode({
            'verdict': 'ACCEPTED_PROVIDER_BYOK_LOCAL_R2',
            'commit': commit,
            'tree': tree,
            'manifestSha256': 'c' * 64,
          }),
        );
      final marker = File('${dir.path}/sign.marker');
      final spy = File('${dir.path}/spy.sh')
        ..writeAsStringSync(
          '#!/usr/bin/env bash\nset -euo pipefail\nprintf signed > "\$BYOK_SPY_MARKER"\n',
        );
      await Process.run('chmod', ['700', spy.path]);
      final environment = {
        'PROVIDER_ROTATION_RECEIPT': rotation.path,
        'PROVIDER_ROTATION_RECEIPT_SHA256': _digest(rotation),
        'PROVIDER_BINARY_SCAN_RECEIPT': scan.path,
        'PROVIDER_BINARY_SCAN_RECEIPT_SHA256': _digest(scan),
        'PROVIDER_PRIVACY_PARITY_RECEIPT': privacy.path,
        'PROVIDER_PRIVACY_PARITY_RECEIPT_SHA256': _digest(privacy),
        'PROVIDER_INDEPENDENT_R2_RECEIPT': r2.path,
        'PROVIDER_INDEPENDENT_R2_RECEIPT_SHA256': _digest(r2),
        'EXPECTED_CANDIDATE_COMMIT': commit,
        'EXPECTED_CANDIDATE_TREE': tree,
        'UNSIGNED_ANDROID_ARTIFACT': android.path,
        'UNSIGNED_IOS_ARTIFACT': ios.path,
        'BYOK_TEST_MODE': '1',
        'BYOK_SIGNING_SPY': spy.path,
        'BYOK_SPY_MARKER': marker.path,
      };
      final invalid = Map<String, String>.from(environment)
        ..['PROVIDER_ROTATION_RECEIPT_SHA256'] = '0' * 64;
      final rejected = await Process.run('bash', [
        'scripts/build_store.sh',
        'sign',
      ], environment: invalid);
      expect(rejected.exitCode, isNot(0));
      expect(marker.existsSync(), isFalse);

      final accepted = await Process.run('bash', [
        'scripts/build_store.sh',
        'sign',
      ], environment: environment);
      expect(
        accepted.exitCode,
        0,
        reason: '${accepted.stdout}${accepted.stderr}',
      );
      expect(marker.readAsStringSync(), 'signed');

      for (final buildIos in [false, true]) {
        if (marker.existsSync()) marker.deleteSync();
        final invalidDefault = Map<String, String>.from(environment)
          ..['PROVIDER_ROTATION_RECEIPT_SHA256'] = '0' * 64
          ..['BYOK_BUILD_SPY'] = spy.path;
        if (buildIos) invalidDefault['BUILD_IOS'] = '1';
        final rejectedDefault = await Process.run('bash', [
          'scripts/build_store.sh',
        ], environment: invalidDefault);
        expect(rejectedDefault.exitCode, isNot(0));
        expect(
          '${rejectedDefault.stdout}${rejectedDefault.stderr}',
          contains('provider release evidence rejected'),
        );
        expect(marker.existsSync(), isFalse);

        final validDefault = Map<String, String>.from(environment)
          ..['BYOK_BUILD_SPY'] = spy.path;
        if (buildIos) validDefault['BUILD_IOS'] = '1';
        final acceptedDefault = await Process.run('bash', [
          'scripts/build_store.sh',
        ], environment: validDefault);
        expect(
          acceptedDefault.exitCode,
          0,
          reason: '${acceptedDefault.stdout}${acceptedDefault.stderr}',
        );
        expect(marker.readAsStringSync(), 'signed');
      }

      // Valid evidence does not authorize resolving packages or rebuilding a
      // different binary. Exercise the real default branch, not the test spy.
      for (final buildIos in [false, true]) {
        marker.deleteSync();
        final realDefault = Map<String, String>.from(environment)
          ..['BYOK_TEST_MODE'] = '0'
          ..['BUILD_IOS'] = buildIos ? '1' : '0'
          ..['SENTRY_DSN'] = 'SENSITIVE_TEST_VALUE_NOT_FOR_OUTPUT';
        final stopped = await Process.run('bash', [
          'scripts/build_store.sh',
        ], environment: realDefault);
        expect(stopped.exitCode, 3);
        expect(
          '${stopped.stdout}${stopped.stderr}',
          contains('IMMUTABLE_ARTIFACT_SIGNING_REQUIRED'),
        );
        expect(
          '${stopped.stdout}${stopped.stderr}',
          isNot(contains('SENSITIVE_TEST_VALUE_NOT_FOR_OUTPUT')),
        );
        expect(marker.existsSync(), isFalse);
        // The next iteration starts from the same spy-marker precondition.
        marker.writeAsStringSync('not a signing receipt');
      }
    },
  );
}
