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
