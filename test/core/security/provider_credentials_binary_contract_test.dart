import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('scanner fails closed when its scan engine is unavailable', () async {
    final dir = await Directory.systemTemp.createTemp(
      'lifeos-byok-scan-engine-',
    );
    addTearDown(() => dir.delete(recursive: true));
    const secret = 'hf_UnavailableEngineSecret123';
    final dirty = File('${dir.path}/dirty.bin')..writeAsStringSync(secret);
    final inventory = File('${dir.path}/inventory.sha256');
    final result = await Process.run(
      'bash',
      [
        'tool/provider_binary_secret_check.sh',
        '--inventory',
        inventory.path,
        dirty.path,
      ],
      environment: {
        'BYOK_SCAN_ROOT': '${dir.path}/scan-root',
        'BYOK_SCAN_ENGINE': '${dir.path}/missing-python',
      },
    );

    expect(result.exitCode, 2);
    expect(
      '${result.stdout}${result.stderr}',
      contains('scan engine unavailable'),
    );
    expect('${result.stdout}${result.stderr}', isNot(contains(secret)));
  });

  test(
    'executable engine runtime errors reject dirty and clean inputs before spies',
    () async {
      final dir = await Directory.systemTemp.createTemp(
        'lifeos-byok-scan-runtime-error-',
      );
      addTearDown(() => dir.delete(recursive: true));
      const secret = 'hf_RuntimeFailureSecret123';
      final dirty = File('${dir.path}/dirty.bin')..writeAsStringSync(secret);
      final clean = File('${dir.path}/clean.bin')..writeAsStringSync('clean');
      final engine = File('${dir.path}/runtime-error-engine.sh')
        ..writeAsStringSync('#!/usr/bin/env bash\nexit 2\n');
      final buildMarker = File('${dir.path}/build-called');
      final signMarker = File('${dir.path}/sign-called');
      final buildSpy = File('${dir.path}/build-spy.sh')
        ..writeAsStringSync(
          '#!/usr/bin/env bash\ntouch "${buildMarker.path}"\n',
        );
      final signSpy = File(
        '${dir.path}/sign-spy.sh',
      )..writeAsStringSync('#!/usr/bin/env bash\ntouch "${signMarker.path}"\n');
      for (final executable in [engine, buildSpy, signSpy]) {
        final chmod = await Process.run('chmod', ['700', executable.path]);
        expect(chmod.exitCode, 0);
      }

      for (final input in [dirty, clean]) {
        final inventory = File('${input.path}.sha256');
        final result = await Process.run(
          'bash',
          [
            '-c',
            r'tool/provider_binary_secret_check.sh "$@" && '
                r'"$BYOK_BUILD_SPY" && "$BYOK_SIGNING_SPY"',
            'scanner-gate',
            '--inventory',
            inventory.path,
            input.path,
          ],
          environment: {
            'BYOK_SCAN_ROOT': '${dir.path}/scan-${input.uri.pathSegments.last}',
            'BYOK_SCAN_ENGINE': engine.path,
            'BYOK_BUILD_SPY': buildSpy.path,
            'BYOK_SIGNING_SPY': signSpy.path,
          },
        );

        expect(result.exitCode, 2);
        expect(buildMarker.existsSync(), isFalse);
        expect(signMarker.existsSync(), isFalse);
        expect('${result.stdout}${result.stderr}', isNot(contains(secret)));
      }
    },
  );

  test('BYOK-RED-02 scanner is SIGPIPE-safe and redacts matches', () async {
    final dir = await Directory.systemTemp.createTemp('lifeos-byok-scan-');
    addTearDown(() => dir.delete(recursive: true));
    const secret = 'hf_SeededSecret123456789';
    final dirty = File('${dir.path}/dirty-large.bin')
      ..writeAsBytesSync([
        ...utf8.encode(secret),
        0,
        ...List<int>.filled(8 * 1024 * 1024, 65),
      ]);
    final clean = File('${dir.path}/clean-large.bin')
      ..writeAsBytesSync(List<int>.filled(8 * 1024 * 1024, 66));
    for (final entry in [(dirty, 1), (clean, 0)]) {
      final inventory = File('${entry.$1.path}.sha256');
      final result = await Process.run(
        'bash',
        [
          'tool/provider_binary_secret_check.sh',
          '--inventory',
          inventory.path,
          entry.$1.path,
        ],
        environment: {'BYOK_SCAN_ROOT': '${dir.path}/scan-${entry.$2}'},
      );
      expect(result.exitCode, entry.$2);
      expect('${result.stdout}${result.stderr}', isNot(contains(secret)));
      expect(inventory.readAsLinesSync(), hasLength(1));
      expect(
        inventory.readAsStringSync(),
        contains(sha256.convert(entry.$1.readAsBytesSync()).toString()),
      );
    }
  });

  test(
    'scanner recursively inventories and rejects AAB and IPA payloads',
    () async {
      final dir = await Directory.systemTemp.createTemp('lifeos-byok-zip-');
      addTearDown(() => dir.delete(recursive: true));
      for (final extension in ['aab', 'ipa']) {
        final root = Directory('${dir.path}/root-$extension');
        final inner = extension == 'aab'
            ? 'assets/flutter_assets/kernel_blob.bin'
            : 'Payload/Runner.app/Frameworks/App.framework/App';
        File('${root.path}/$inner')
          ..createSync(recursive: true)
          ..writeAsStringSync('hf_CompressedSecret123456789');
        final archive = File('${dir.path}/fixture.$extension');
        final zip = await Process.run('python3', [
          '-c',
          'import pathlib,sys,zipfile; r=pathlib.Path(sys.argv[1]); '
              'z=zipfile.ZipFile(sys.argv[2],"w",zipfile.ZIP_DEFLATED); '
              '[z.write(p,p.relative_to(r)) for p in r.rglob("*") if p.is_file()]; z.close()',
          root.path,
          archive.path,
        ]);
        expect(zip.exitCode, 0);
        final inventory = File('${archive.path}.sha256');
        final result = await Process.run(
          'bash',
          [
            'tool/provider_binary_secret_check.sh',
            '--inventory',
            inventory.path,
            archive.path,
          ],
          environment: {'BYOK_SCAN_ROOT': '${dir.path}/scan-$extension'},
        );
        expect(result.exitCode, 1);
        expect(inventory.readAsLinesSync(), hasLength(2));
        expect(
          '${result.stdout}${result.stderr}',
          isNot(contains('CompressedSecret')),
        );
      }
    },
  );
}
