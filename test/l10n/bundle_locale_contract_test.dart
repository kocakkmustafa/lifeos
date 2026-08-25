// LIFEOS-P0-06 — one locale promise, measured at every local boundary.
//
// AppLocalizations controls the runtime picker, ARB files control generated
// translations, CFBundleLocalizations controls what the iOS binary advertises,
// and completeLocales is the reviewed product-language claim. A release is not
// locally store-truthful unless all four sets are identical.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Set<String> _runtimeLocales() => AppLocalizations.supportedLocales
    .map((locale) => locale.languageCode)
    .toSet();

Set<String> _arbLocales() => Directory('lib/l10n')
    .listSync()
    .whereType<File>()
    .map((file) => file.uri.pathSegments.last)
    .where((name) => RegExp(r'^app_[a-z]{2}\.arb$').hasMatch(name))
    .map((name) => name.substring(4, name.length - 4))
    .toSet();

Set<String> _bundleLocales() {
  final source = File('ios/Runner/Info.plist').readAsStringSync();
  final array = RegExp(
    r'<key>CFBundleLocalizations</key>\s*<array>([\s\S]*?)</array>',
  ).firstMatch(source);
  expect(
    array,
    isNotNull,
    reason: 'Info.plist must explicitly declare CFBundleLocalizations.',
  );
  return RegExp(
    r'<string>([^<]+)</string>',
  ).allMatches(array!.group(1)!).map((match) => match.group(1)!.trim()).toSet();
}

Map<String, dynamic> _storeClaims() =>
    jsonDecode(File('tool/store_claims.json').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _completeClaimLocales() =>
    (_storeClaims()['completeLocales'] as List<dynamic>).cast<String>().toSet();

Set<String> _storeLocalizations() =>
    (_storeClaims()['storeLocalizations'] as List<dynamic>)
        .cast<String>()
        .toSet();

String _plistString(String key) {
  final source = File('ios/Runner/Info.plist').readAsStringSync();
  final value = RegExp(
    '<key>$key</key>\\s*<string>([^<]+)</string>',
  ).firstMatch(source);
  expect(value, isNotNull, reason: 'Info.plist must declare $key.');
  return value!.group(1)!.trim();
}

Map<String, dynamic> _sealedClaims({
  DateTime? observedAt,
  List<String> storeLocalizations = const ['en', 'tr'],
  List<String> androidStoreLocalizations = const ['en', 'tr'],
  String buildNumber = '19',
  int schemaVersion = 1,
  String receiptSha256 =
      'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
}) {
  return <String, dynamic>{
    ..._storeClaims(),
    'schemaVersion': schemaVersion,
    'buildNumber': buildNumber,
    'storeLocalizations': storeLocalizations,
    'androidStoreLocalizations': androidStoreLocalizations,
    'readback': <String, dynamic>{
      'source': 'app-store-connect-signed-in-readback',
      'observedAtUtc': (observedAt ?? DateTime.now().toUtc()).toIso8601String(),
      'receiptSha256': receiptSha256,
    },
  };
}

Directory _checkerFixture(Map<String, dynamic> claims) {
  final root = Directory.systemTemp.createTempSync(
    'lifeos-store-metadata-check-',
  );
  addTearDown(() => root.deleteSync(recursive: true));

  const requiredFiles = <String>[
    'pubspec.yaml',
    'ios/Runner.xcodeproj/project.pbxproj',
    'ios/Runner/Info.plist',
    'android/app/build.gradle.kts',
    'lib/l10n/app_localizations.dart',
  ];
  final arbFiles = Directory(
    'lib/l10n',
  ).listSync().whereType<File>().where((file) => file.path.endsWith('.arb'));

  for (final source in <File>[...requiredFiles.map(File.new), ...arbFiles]) {
    final destination = File('${root.path}/${source.path}');
    destination.parent.createSync(recursive: true);
    source.copySync(destination.path);
  }
  Directory(
    '${root.path}/android/app/src/main/res/values',
  ).createSync(recursive: true);
  final claimsFile = File('${root.path}/claims.json');
  claimsFile.writeAsStringSync(jsonEncode(claims));
  return root;
}

Future<ProcessResult> _runChecker(Directory fixture) => Process.run('bash', [
  'tool/store_metadata_check.sh',
  '--local-files-only',
  '--repo-root',
  fixture.path,
  '--claims-file',
  '${fixture.path}/claims.json',
]);

String _output(ProcessResult result) => '${result.stdout}\n${result.stderr}';

void main() {
  const expected = {'en', 'tr'};

  test('runtime, ARB and reviewed product claim are exactly en and tr', () {
    expect(_runtimeLocales(), expected);
    expect(_arbLocales(), expected);
    expect(_completeClaimLocales(), expected);
  });

  test('iOS bundle advertises exactly the runtime locale set', () {
    expect(
      _bundleLocales(),
      _runtimeLocales(),
      reason:
          'CFBundleLocalizations is store-visible binary metadata. It must '
          'not advertise a language absent from AppLocalizations.',
    );
  });

  test('all four local locale contracts have diff zero', () {
    final contracts = <String, Set<String>>{
      'runtime': _runtimeLocales(),
      'ARB': _arbLocales(),
      'Info.plist': _bundleLocales(),
      'completeLocales': _completeClaimLocales(),
    };
    for (final entry in contracts.entries) {
      expect(entry.value, expected, reason: '${entry.key} locale drift');
    }
  });

  test('checker accepts a current sealed en,tr readback fixture', () async {
    final fixture = _checkerFixture(_sealedClaims());
    final result = await _runChecker(fixture);

    expect(result.exitCode, 0, reason: _output(result));
    expect(_output(result), contains("storeLocalizations=['en', 'tr']"));
    expect(_output(result), contains('build 19'));
  });

  test('checker rejects locale drift using a negative fixture', () async {
    final fixture = _checkerFixture(
      _sealedClaims(storeLocalizations: const ['tr']),
    );
    final result = await _runChecker(fixture);

    expect(result.exitCode, isNonZero);
    expect(
      _output(result),
      contains("missing from sealed ASC storeLocalizations: ['en']"),
    );
  });

  test('checker rejects stale, future and schema-invalid claims', () async {
    final cases = <(Map<String, dynamic>, String)>[
      (
        _sealedClaims(
          observedAt: DateTime.now().toUtc().subtract(const Duration(days: 8)),
        ),
        'readback is stale',
      ),
      (
        _sealedClaims(
          observedAt: DateTime.now().toUtc().add(const Duration(days: 1)),
        ),
        'readback timestamp is in the future',
      ),
      (_sealedClaims(schemaVersion: 2), 'unsupported claims schemaVersion'),
      (
        _sealedClaims(receiptSha256: 'not-a-receipt-hash'),
        'readback receiptSha256 is invalid',
      ),
    ];

    for (final (claims, reason) in cases) {
      final fixture = _checkerFixture(claims);
      final result = await _runChecker(fixture);
      expect(result.exitCode, isNonZero, reason: reason);
      expect(_output(result), contains(reason));
    }
  });

  test('checker rejects store build and Android locale drift', () async {
    final cases = <(Map<String, dynamic>, String)>[
      (
        _sealedClaims(buildNumber: '18'),
        'build number 19 != sealed store build 18',
      ),
      (
        _sealedClaims(androidStoreLocalizations: const ['tr']),
        "missing from Android storeLocalizations: ['en']",
      ),
    ];

    for (final (claims, reason) in cases) {
      final fixture = _checkerFixture(claims);
      final result = await _runChecker(fixture);
      expect(result.exitCode, isNonZero, reason: reason);
      expect(_output(result), contains(reason));
    }
  });

  test(
    'checker scopes version checks to Runner and rejects target drift',
    () async {
      final fixture = _checkerFixture(_sealedClaims());
      final project = File(
        '${fixture.path}/ios/Runner.xcodeproj/project.pbxproj',
      );
      project.writeAsStringSync(
        project.readAsStringSync().replaceFirst(
          'CURRENT_PROJECT_VERSION = "\$(FLUTTER_BUILD_NUMBER)";',
          'CURRENT_PROJECT_VERSION = 18;',
        ),
      );

      final result = await _runChecker(fixture);
      expect(result.exitCode, isNonZero);
      expect(
        _output(result),
        contains(
          'Runner build configuration is not driven by Flutter version variables',
        ),
      );
    },
  );

  test('checker rejects unsupported native Android resource locales', () async {
    final fixture = _checkerFixture(_sealedClaims());
    File('${fixture.path}/android/app/src/main/res/values-es/strings.xml')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        '<resources><string name="app_name">LifeOS</string></resources>',
      );

    final result = await _runChecker(fixture);
    expect(result.exitCode, isNonZero);
    expect(
      _output(result),
      contains(
        "Android native resource locales absent from completeLocales: ['es']",
      ),
    );
  });

  test('frozen historical claims are not mistaken for current readback', () {
    expect(_storeLocalizations(), {'tr'});
    expect(_storeClaims().containsKey('readback'), isFalse);
  });

  test(
    'local-files-only validates local truth without blessing frozen ASC data',
    () async {
      final result = await Process.run('bash', [
        'tool/store_metadata_check.sh',
        '--local-files-only',
      ]);

      expect(result.exitCode, 0, reason: _output(result));
      expect(
        _output(result),
        contains('historical ASC snapshot is not current store proof'),
      );
      expect(_output(result), contains("completeLocales=['en', 'tr']"));
      expect(_output(result), contains('canonical local release claim'));
      expect(_output(result), isNot(contains('matches the sealed listing')));
    },
  );

  test('speech permission copy does not overclaim local-only processing', () {
    final voiceService = File(
      'lib/features/z_raporu/domain/services/voice_recording_service.dart',
    ).readAsStringSync();
    final forcesOnDevice = RegExp(
      r'SpeechListenOptions\([\s\S]*?onDevice:\s*true',
    ).hasMatch(voiceService);
    final permissionCopy = [
      _plistString('NSMicrophoneUsageDescription'),
      _plistString('NSSpeechRecognitionUsageDescription'),
    ].join(' ').toLowerCase();

    if (!forcesOnDevice) {
      expect(permissionCopy, isNot(contains('entirely on your device')));
      expect(permissionCopy, isNot(contains('never leaves')));
      expect(permissionCopy, isNot(contains('recordings on device')));
    }
  });

  test('permission copy avoids unproved absolute privacy claims', () {
    final localNetworkCopy = _plistString(
      'NSLocalNetworkUsageDescription',
    ).toLowerCase();

    expect(localNetworkCopy, isNot(contains('never leaves')));
    expect(localNetworkCopy, isNot(contains('entirely on your device')));
    expect(localNetworkCopy, isNot(contains('sqlcipher')));
    expect(localNetworkCopy, isNot(contains('aes-256')));
  });
}
