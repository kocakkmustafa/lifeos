// LIFEOS-P0-06 — one locale promise, measured at every local boundary.
//
// AppLocale exposes fourteen product choices. AppLocalizations adds the
// es/pt/zh aliases required by gen-l10n. Alias ARB content/metadata must exactly
// derive from es-419/pt-BR/zh-Hans; plist/completeLocales expose only the fourteen
// product locales. Structural parity is not linguistic or store acceptance.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/core/localization/app_locale.dart';

Set<String> _runtimeLocales() =>
    AppLocale.supported.map((locale) => locale.toLanguageTag()).toSet();

Set<String> _generatedLocales() => AppLocalizations.supportedLocales
    .map((locale) => locale.toLanguageTag())
    .toSet();

const _approvedLocales = <String>{
  'tr',
  'en',
  'es-419',
  'pt-BR',
  'de',
  'fr',
  'ja',
  'ar',
  'it',
  'ko',
  'id',
  'pl',
  'hi',
  'zh-Hans',
};

Set<String> _arbLocales() => Directory('lib/l10n')
    .listSync()
    .whereType<File>()
    .map((file) => file.uri.pathSegments.last)
    .where((name) => name.startsWith('app_') && name.endsWith('.arb'))
    .map((name) {
      final match = RegExp(
        r'^app_([a-z]{2})(?:_([A-Z][a-z]{3}))?(?:_([A-Z]{2}|[0-9]{3}))?\.arb$',
      ).firstMatch(name);
      expect(match, isNotNull, reason: 'Non-canonical ARB filename: $name');
      return [
        match!.group(1)!,
        if (match.group(2) != null) match.group(2)!,
        if (match.group(3) != null) match.group(3)!,
      ].join('-');
    })
    .where((tag) => tag != 'es' && tag != 'pt' && tag != 'zh')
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

// Synthetic test identities, never store readback or real release values.
const _fixtureVersion = '9.8.7';
const _fixtureBuildNumber = '123';
const _fixtureLocalTarget = <String, String>{
  'version': _fixtureVersion,
  'buildNumber': _fixtureBuildNumber,
};

Map<String, dynamic> _sealedClaims({
  DateTime? observedAt,
  List<String> storeLocalizations = const ['en', 'tr'],
  List<String> androidStoreLocalizations = const ['en', 'tr'],
  String version = _fixtureVersion,
  String buildNumber = _fixtureBuildNumber,
  int schemaVersion = 1,
  String receiptPath = 'store-readback-receipt.json',
}) {
  return <String, dynamic>{
    ..._storeClaims(),
    'schemaVersion': schemaVersion,
    'version': version,
    'buildNumber': buildNumber,
    'storeLocalizations': storeLocalizations,
    'androidStoreLocalizations': androidStoreLocalizations,
    // A synthetic en/tr binary, independent of the eight-language app tree.
    'completeLocales': ['en', 'tr'],
    'readback': <String, dynamic>{
      'source': 'app-store-connect-signed-in-readback',
      'observedAtUtc': (observedAt ?? DateTime.now().toUtc()).toIso8601String(),
      'receiptPath': receiptPath,
    },
  };
}

Map<String, dynamic> _receiptForClaims(
  Map<String, dynamic> claims, {
  Map<String, dynamic> overrides = const {},
}) {
  final readback = claims['readback'] as Map<String, dynamic>;
  return <String, dynamic>{
    'source': readback['source'],
    'version': claims['version'],
    'buildNumber': claims['buildNumber'],
    'storeLocalizations': claims['storeLocalizations'],
    'androidStoreLocalizations': claims['androidStoreLocalizations'],
    ...overrides,
  };
}

Directory _checkerFixture(
  Map<String, dynamic> claims, {
  Set<String> locales = const {'en', 'tr'},
  bool createReceipt = true,
  String? receiptSha256,
  Map<String, dynamic> receiptOverrides = const {},
}) {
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
    'lib/core/localization/app_locale.dart',
    'lib/app/app.dart',
    'lib/core/services/subscription_service.dart',
    'lib/features/paywall/paywall_screen.dart',
    'docs/store/review-notes-template.md',
  ];
  final generatedLocales = <String>{
    ...locales,
    if (locales.contains('es-419')) 'es',
    if (locales.contains('pt-BR')) 'pt',
    if (locales.contains('zh-Hans')) 'zh',
  };
  final arbFiles = generatedLocales.map(
    (tag) => File('lib/l10n/app_${tag.replaceAll('-', '_')}.arb'),
  );
  for (final source in <File>[...requiredFiles.map(File.new), ...arbFiles]) {
    final destination = File('${root.path}/${source.path}');
    destination.parent.createSync(recursive: true);
    source.copySync(destination.path);
  }
  // Seal fixtures describe their own synthetic binary. Do not derive them from
  // the current app's supportedLocales or silently change the historical seal.
  final generated = File('${root.path}/lib/l10n/app_localizations.dart');
  String constructors(Set<String> tags) => tags
      .map((tag) {
        final parts = tag.split('-');
        if (parts.length == 2 && parts[1] == 'Hans') {
          return "    Locale.fromSubtags(languageCode: '${parts[0]}', scriptCode: 'Hans'),";
        }
        return parts.length == 1
            ? "    Locale('${parts[0]}'),"
            : "    Locale('${parts[0]}', '${parts[1]}'),";
      })
      .join('\n');
  final localeConstructors = constructors(generatedLocales);
  final productLocaleFile = File(
    '${root.path}/lib/core/localization/app_locale.dart',
  );
  productLocaleFile.writeAsStringSync(
    productLocaleFile.readAsStringSync().replaceFirst(
      RegExp(r'static const supported\s*=\s*<Locale>\[[\s\S]*?\];'),
      'static const supported = <Locale>[\n${constructors(locales)}\n];',
    ),
  );
  generated.writeAsStringSync(
    generated.readAsStringSync().replaceFirst(
      RegExp(
        r'static const List<Locale> supportedLocales\s*=\s*<Locale>\[[\s\S]*?\];',
      ),
      'static const List<Locale> supportedLocales = <Locale>[\n'
      '$localeConstructors\n  ];',
    ),
  );
  final plist = File('${root.path}/ios/Runner/Info.plist');
  plist.writeAsStringSync(
    plist.readAsStringSync().replaceFirst(
      RegExp(r'<key>CFBundleLocalizations</key>\s*<array>[\s\S]*?</array>'),
      '<key>CFBundleLocalizations</key><array>'
      '${locales.map((tag) => '<string>$tag</string>').join()}'
      '</array>',
    ),
  );
  final fixturePubspec = File('${root.path}/pubspec.yaml');
  final pubspecSource = fixturePubspec.readAsStringSync();
  final versionLine = RegExp(r'^version:[^\r\n]*', multiLine: true);
  expect(versionLine.allMatches(pubspecSource), hasLength(1));
  fixturePubspec.writeAsStringSync(
    pubspecSource.replaceFirst(
      versionLine,
      'version: $_fixtureVersion+$_fixtureBuildNumber',
    ),
  );

  // These version/locale fixtures intentionally contain no provider scripts.
  Directory('${root.path}/scripts').createSync(recursive: true);
  File('${root.path}/test-shell-guards.sh').writeAsStringSync(
    'curl() { printf "%s\\n" "UNEXPECTED_TEST_NETWORK_ACCESS" >&2; return 97; }\n',
  );
  Directory(
    '${root.path}/android/app/src/main/res/values',
  ).createSync(recursive: true);

  final readback = claims['readback'] as Map<String, dynamic>;
  final receipt = File('${root.path}/${readback['receiptPath']}');
  if (createReceipt) {
    receipt.parent.createSync(recursive: true);
    receipt.writeAsStringSync(
      jsonEncode(_receiptForClaims(claims, overrides: receiptOverrides)),
    );
    readback['receiptSha256'] =
        receiptSha256 ?? sha256.convert(receipt.readAsBytesSync()).toString();
  } else {
    readback['receiptSha256'] =
        receiptSha256 ??
        'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
  }

  final claimsFile = File('${root.path}/claims.json');
  claimsFile.writeAsStringSync(jsonEncode(claims));
  return root;
}

Directory _localCheckerFixture({
  bool includeTarget = true,
  Object? target = _fixtureLocalTarget,
}) {
  final root = _checkerFixture(_sealedClaims(), locales: _approvedLocales);
  final claims = _storeClaims()
    ..remove('localReleaseTarget')
    ..['completeLocales'] = _approvedLocales.toList();
  if (includeTarget) claims['localReleaseTarget'] = target;
  File('${root.path}/tool/store_claims.json')
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(jsonEncode(claims));
  return root;
}

Future<ProcessResult> _runChecker(
  Directory fixture, {
  bool localFilesOnly = true,
  bool explicitClaims = true,
  String? claimsPath,
}) => Process.run(
  'bash',
  [
    'tool/store_metadata_check.sh',
    if (localFilesOnly) '--local-files-only',
    '--repo-root',
    fixture.path,
    if (explicitClaims) ...[
      '--claims-file',
      claimsPath ?? '${fixture.path}/claims.json',
    ],
  ],
  environment: {'BASH_ENV': '${fixture.path}/test-shell-guards.sh'},
);

String _output(ProcessResult result) => '${result.stdout}\n${result.stderr}';

Object? _canonicalJson(Object? value) {
  if (value is Map<String, dynamic>) {
    final keys = value.keys.toList()..sort();
    return <String, dynamic>{
      for (final key in keys) key: _canonicalJson(value[key]),
    };
  }
  if (value is List) return value.map(_canonicalJson).toList();
  return value;
}

void main() {
  const expected = _approvedLocales;

  test(
    'runtime, canonical ARB and local product claim preserve fourteen tags',
    () {
      expect(_runtimeLocales(), expected);
      expect(_arbLocales(), expected);
      expect(_completeClaimLocales(), expected);
      expect(_generatedLocales(), {...expected, 'es', 'pt', 'zh'});
    },
  );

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

  test('checker accepts a synthetic sealed en,tr readback fixture', () async {
    final fixture = _checkerFixture(_sealedClaims());
    final result = await _runChecker(fixture);

    expect(result.exitCode, 0, reason: _output(result));
    expect(_output(result), contains("storeLocalizations=['en', 'tr']"));
    expect(_output(result), contains('build $_fixtureBuildNumber'));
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
    ];

    for (final (claims, reason) in cases) {
      final fixture = _checkerFixture(claims);
      final result = await _runChecker(fixture);
      expect(result.exitCode, isNonZero, reason: reason);
      expect(_output(result), contains(reason));
    }

    final invalidReceiptHash = _checkerFixture(
      _sealedClaims(),
      receiptSha256: 'not-a-receipt-hash',
    );
    final invalidReceiptHashResult = await _runChecker(invalidReceiptHash);
    expect(invalidReceiptHashResult.exitCode, isNonZero);
    expect(
      _output(invalidReceiptHashResult),
      contains('readback receiptSha256 is invalid'),
    );
  });

  test('checker rejects a missing named readback receipt', () async {
    final fixture = _checkerFixture(_sealedClaims(), createReceipt: false);
    final result = await _runChecker(fixture);

    expect(result.exitCode, isNonZero);
    expect(_output(result), contains('readback receipt is missing'));
  });

  test(
    'checker rejects an arbitrary hash not matching receipt bytes',
    () async {
      final fixture = _checkerFixture(
        _sealedClaims(),
        receiptSha256:
            'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
      );
      final result = await _runChecker(fixture);

      expect(result.exitCode, isNonZero);
      expect(_output(result), contains('readback receipt SHA-256 mismatch'));
    },
  );

  test('checker rejects an unrelated receipt with a valid hash', () async {
    final fixture = _checkerFixture(
      _sealedClaims(),
      receiptOverrides: const {'version': '9.9.9'},
    );
    final result = await _runChecker(fixture);

    expect(result.exitCode, isNonZero);
    expect(_output(result), contains('readback receipt version mismatch'));
  });

  test('checker rejects receipt field mismatches', () async {
    final cases = <(Map<String, dynamic>, String)>[
      (
        const {'source': 'untrusted-export'},
        'readback receipt source mismatch',
      ),
      (const {'buildNumber': '18'}, 'readback receipt buildNumber mismatch'),
      (
        const {
          'storeLocalizations': ['tr'],
        },
        'readback receipt storeLocalizations mismatch',
      ),
      (
        const {
          'androidStoreLocalizations': ['tr'],
        },
        'readback receipt androidStoreLocalizations mismatch',
      ),
    ];

    for (final (overrides, reason) in cases) {
      final fixture = _checkerFixture(
        _sealedClaims(),
        receiptOverrides: overrides,
      );
      final result = await _runChecker(fixture);
      expect(result.exitCode, isNonZero, reason: reason);
      expect(_output(result), contains(reason));
    }
  });

  test(
    'checker rejects store version/build and Android locale drift',
    () async {
      final cases = <(Map<String, dynamic>, String)>[
        (
          _sealedClaims(version: '9.8.6'),
          'pubspec version $_fixtureVersion != store listing version 9.8.6',
        ),
        (
          _sealedClaims(buildNumber: '122'),
          'build number $_fixtureBuildNumber != sealed store build 122',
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
    },
  );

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

  test('checker rejects ARB key, argument, metadata and ICU drift', () async {
    final cases = <(String, void Function(Map<String, dynamic>), String)>[
      (
        'key',
        (arb) => arb['fixtureUnexpectedKey'] = 'extra',
        'ARB key parity failed',
      ),
      (
        'argument',
        (arb) => arb['homeMetricHabits'] = 'no argument',
        'argument names differ',
      ),
      (
        'metadata',
        (arb) => arb['@homeMetricHabits'] = {
          'placeholders': {
            'count': {'type': 'String'},
          },
        },
        'placeholder metadata contract differs',
      ),
      (
        'ICU',
        (arb) => arb['homeMetricHabits'] = '{count, plural, one{one}}',
        'missing other',
      ),
    ];
    for (final (label, mutate, expectedError) in cases) {
      final fixture = _checkerFixture(_sealedClaims());
      final arb = File('${fixture.path}/lib/l10n/app_tr.arb');
      final content =
          jsonDecode(arb.readAsStringSync()) as Map<String, dynamic>;
      mutate(content);
      arb.writeAsStringSync(jsonEncode(content));
      final result = await _runChecker(fixture);
      expect(result.exitCode, isNonZero, reason: label);
      expect(_output(result), contains(expectedError));
      expect(
        _output(result),
        isNot(contains('UNEXPECTED_TEST_NETWORK_ACCESS')),
      );
    }
  });

  test(
    'local fixture preserves regional tags and rejects language collapse',
    () async {
      final fixture = _localCheckerFixture();
      final positive = await _runChecker(fixture, explicitClaims: false);
      expect(positive.exitCode, 0, reason: _output(positive));
      expect(_output(positive), contains('es-419'));
      expect(_output(positive), contains('pt-BR'));
      final generated = File('${fixture.path}/lib/l10n/app_localizations.dart');
      generated.writeAsStringSync(
        generated.readAsStringSync().replaceFirst(
          "Locale('es', '419')",
          "Locale('es')",
        ),
      );
      final collapsed = await _runChecker(fixture, explicitClaims: false);
      expect(collapsed.exitCode, isNonZero);
      expect(
        _output(collapsed),
        contains('generated AppLocalizations.supportedLocales='),
      );
      expect(_output(collapsed), contains('!= product+aliases='));
    },
  );

  test('frozen historical claims are not mistaken for current readback', () {
    final claims = _storeClaims();
    expect(claims['version'], '1.6.0');
    expect(_storeLocalizations(), {'tr'});
    expect(claims.containsKey('readback'), isFalse);
    // Preserve the original live snapshot hash. Current local languages and
    // later dated draft observations are separate evidence, not live updates.
    final historical =
        <String, dynamic>{
            ...claims,
            'completeLocales': const ['en', 'tr'],
          }
          ..remove('localReleaseTarget')
          ..remove('_draftVersionUrlReadback')
          ..remove('_draftBuildReadback20261017');
    final historicalHash = sha256
        .convert(utf8.encode(jsonEncode(_canonicalJson(historical))))
        .toString();
    expect(
      historicalHash,
      '1b4b3b8a5bcf10bfda226b9ae155bb906ca177ff7f78f45e84a12897f963065f',
    );
  });

  test(
    'local target matches a synthetic binary without claiming store proof',
    () async {
      final fixture = _localCheckerFixture();
      final result = await _runChecker(fixture, explicitClaims: false);
      expect(result.exitCode, 0, reason: _output(result));
      expect(
        _output(result),
        contains(
          'version $_fixtureVersion matches the canonical local release claim',
        ),
      );
      expect(
        _output(result),
        contains(
          'build $_fixtureBuildNumber matches the canonical local release claim',
        ),
      );
      expect(
        _output(result),
        contains('historical ASC snapshot is not current store proof'),
      );
      expect(_output(result), isNot(contains('matches the sealed listing')));
      expect(
        _output(result),
        isNot(contains('UNEXPECTED_TEST_NETWORK_ACCESS')),
      );
    },
  );

  test(
    'local target is required and strictly typed with no fallback',
    () async {
      const shapeError = 'local claims schema invalid: localReleaseTarget';
      const versionError =
          'local claims schema invalid: localReleaseTarget.version';
      const buildError =
          'local claims schema invalid: localReleaseTarget.buildNumber';
      final cases = <(bool, Object?, String)>[
        (false, null, shapeError),
        (true, null, shapeError),
        (true, <Object?>[], shapeError),
        (true, <String, Object?>{}, shapeError),
        (true, {'version': _fixtureVersion}, shapeError),
        (
          true,
          {..._fixtureLocalTarget, 'readback': <String, Object?>{}},
          shapeError,
        ),
        (true, {'version': 987, 'buildNumber': '123'}, versionError),
        (true, {'version': '9.8', 'buildNumber': '123'}, versionError),
        (true, {'version': '', 'buildNumber': '123'}, versionError),
        (true, {'version': _fixtureVersion, 'buildNumber': 123}, buildError),
        (true, {'version': _fixtureVersion, 'buildNumber': ''}, buildError),
        (true, {'version': _fixtureVersion, 'buildNumber': '12x'}, buildError),
      ];
      for (final (includeTarget, target, reason) in cases) {
        final fixture = _localCheckerFixture(
          includeTarget: includeTarget,
          target: target,
        );
        final result = await _runChecker(fixture, explicitClaims: false);
        expect(result.exitCode, isNonZero, reason: reason);
        expect(_output(result), contains(reason));
        expect(
          _output(result),
          isNot(contains('UNEXPECTED_TEST_NETWORK_ACCESS')),
        );
      }
    },
  );

  test(
    'local target version and build drift are rejected independently',
    () async {
      final cases = <(Map<String, String>, String)>[
        (
          {'version': '9.8.6', 'buildNumber': _fixtureBuildNumber},
          'pubspec version $_fixtureVersion != local release target version 9.8.6',
        ),
        (
          {'version': _fixtureVersion, 'buildNumber': '122'},
          'build number $_fixtureBuildNumber != local release target build 122',
        ),
      ];
      for (final (target, reason) in cases) {
        final fixture = _localCheckerFixture(target: target);
        final result = await _runChecker(fixture, explicitClaims: false);
        expect(result.exitCode, isNonZero, reason: reason);
        expect(_output(result), contains(reason));
        expect(
          _output(result),
          isNot(contains('UNEXPECTED_TEST_NETWORK_ACCESS')),
        );
      }
    },
  );

  test(
    'a local target cannot bypass explicit or default sealed readback',
    () async {
      for (final explicit in [true, false]) {
        final fixture = _localCheckerFixture();
        final historicalFile = File('${fixture.path}/tool/store_claims.json');
        final historical =
            jsonDecode(historicalFile.readAsStringSync())
                as Map<String, dynamic>;
        // Test-only: pass the schema header so missing authenticity is the cause.
        // The fixture has a matching local target but no sealed readback.
        historical['schemaVersion'] = 1;
        historicalFile.writeAsStringSync(jsonEncode(historical));
        final result = await _runChecker(
          fixture,
          localFilesOnly: explicit,
          explicitClaims: explicit,
          claimsPath: historicalFile.path,
        );
        expect(result.exitCode, isNonZero);
        expect(
          _output(result),
          contains('readback authenticity metadata is missing'),
        );
        expect(
          _output(result),
          isNot(contains('UNEXPECTED_TEST_NETWORK_ACCESS')),
        );
        expect(
          _output(result),
          isNot(contains('matches the canonical local release claim')),
        );
      }
    },
  );

  test(
    'sealed fixture validation ignores unrelated local target metadata',
    () async {
      final claims = _sealedClaims()..['localReleaseTarget'] = null;
      final fixture = _checkerFixture(claims);
      final result = await _runChecker(fixture);
      expect(result.exitCode, 0, reason: _output(result));
      expect(_output(result), contains('matches the sealed listing'));
      expect(
        _output(result),
        isNot(contains('UNEXPECTED_TEST_NETWORK_ACCESS')),
      );
    },
  );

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
      expect(
        _output(result),
        contains(
          "completeLocales=['ar', 'de', 'en', 'es-419', 'fr', 'hi', 'id', 'it', 'ja', 'ko', 'pl', 'pt-BR', 'tr', 'zh-Hans']",
        ),
      );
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
    // L2-197: no code talks to the local network, so the app must not ask for
    // it; health records can be synced, so no text may promise device-only or
    // encrypted storage.
    final files = [
      File('ios/Runner/Info.plist'),
      ...Directory('ios/Runner')
          .listSync()
          .whereType<Directory>()
          .map((d) => File('${d.path}/InfoPlist.strings'))
          .where((f) => f.existsSync()),
    ];
    expect(files.length, greaterThanOrEqualTo(15));
    final claim = RegExp(
      'never leaves your|entirely on your device|sqlcipher|aes-256|'
      'encrypt|verschlüssel|مشف|enkripsi|cifrad|chiffr|szyfrow|crittograf|'
      'एन्क्रिप्ट|暗号|암호|加密|criptograf|şifre',
      caseSensitive: false,
    );
    for (final file in files) {
      final source = file.readAsStringSync();
      expect(source, isNot(contains('NSLocalNetworkUsageDescription')));
      final texts = source
          .split('\n')
          .where((l) => l.contains('"NS') || l.contains('<string>LifeOS'));
      expect(texts, isNotEmpty, reason: file.path);
      for (final text in texts) {
        expect(text, isNot(matches(claim)), reason: file.path);
      }
    }
  });
}
