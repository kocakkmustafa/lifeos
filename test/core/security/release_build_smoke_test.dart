import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory root;
  late File calls;
  late File requestedFlutter;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lifeos-unsigned-smoke-');
    Directory('${root.path}/scripts').createSync();
    File('${root.path}/pubspec.lock').writeAsStringSync('synthetic-lock\n');
    Directory('${root.path}/bin').createSync();
    File(
      'scripts/release_build_smoke.sh',
    ).copySync('${root.path}/scripts/release_build_smoke.sh');
    calls = File('${root.path}/calls.log');
    requestedFlutter = File('${root.path}/bin/requested flutter')
      ..writeAsStringSync(r'''#!/usr/bin/env bash
set -euo pipefail
printf '%s|%s\n' "${LIFEOS_UNSIGNED_PREPARATION:-unset}" "$*" >> "$SMOKE_CALL_LOG"
if [[ "$*" == "--version --machine" ]]; then
  if [[ "${SMOKE_VERSION_MODE:-valid}" == "invalid" ]]; then
    printf 'invalid-json\n'
  else
    printf '{"frameworkVersion":"%s"}\n' "${SMOKE_FAKE_VERSION:-3.47.5}"
  fi
  exit "${SMOKE_VERSION_EXIT:-0}"
fi
if [[ "$*" == "pub get --enforce-lockfile" ]]; then
  exit "${SMOKE_PUB_EXIT:-0}"
fi
if [[ "${1:-}" == "build" ]]; then
  if [[ "${SMOKE_MUTATE_LOCK:-0}" == 1 ]]; then
    printf 'changed\n' >> pubspec.lock
  fi
  if [[ "${SMOKE_REMOVE_LOCK:-0}" == 1 ]]; then
    rm pubspec.lock
  fi
  exit "${SMOKE_BUILD_EXIT:-0}"
fi
exit 91
''');
    final fallback = File('${root.path}/bin/flutter')
      ..writeAsStringSync(r'''#!/usr/bin/env bash
printf 'PATH_FALLBACK\n' >> "$SMOKE_CALL_LOG"
exit 92
''');
    final chmod = await Process.run('chmod', [
      '700',
      requestedFlutter.path,
      fallback.path,
    ]);
    expect(chmod.exitCode, 0);
  });
  tearDown(() => root.delete(recursive: true));

  Future<ProcessResult> run({
    Map<String, String> environment = const {},
    List<String> arguments = const [],
  }) => Process.run(
    'bash',
    ['scripts/release_build_smoke.sh', ...arguments],
    workingDirectory: root.path,
    environment: {
      'PATH': '${root.path}/bin:${Platform.environment['PATH']}',
      'LIFEOS_FLUTTER_BIN': requestedFlutter.path,
      'BUILD_IOS': '0',
      'LIFEOS_UNSIGNED_PREPARATION': '0',
      'SMOKE_CALL_LOG': calls.path,
      'SMOKE_FAKE_VERSION': '3.47.5',
      'SMOKE_VERSION_MODE': 'valid',
      'SMOKE_VERSION_EXIT': '0',
      'SMOKE_PUB_EXIT': '0',
      'SMOKE_BUILD_EXIT': '0',
      ...environment,
    },
  );

  List<String> recordedCalls() =>
      calls.existsSync() ? calls.readAsLinesSync() : [];

  for (final ios in [false, true]) {
    test(
      'unsigned smoke uses requested Flutter and fixed commands: iOS=$ios',
      () async {
        Directory('${root.path}/android').createSync();
        File(
          '${root.path}/android/key.properties',
        ).writeAsStringSync('invalid test fixture; not a credential');
        final result = await run(environment: {'BUILD_IOS': ios ? '1' : '0'});
        expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
        expect(recordedCalls(), [
          '1|--version --machine',
          '1|pub get --enforce-lockfile',
          ios
              ? '1|build ios --release --no-codesign --dart-define=BUILD_ENV=smoke'
              : '1|build apk --release --dart-define=BUILD_ENV=smoke',
        ]);
        expect(
          result.stdout,
          contains('not a signed or submittable store artifact'),
        );
        expect(result.stdout, contains('provider/privacy/R2'));
      },
    );
  }

  for (final invalid in ['', 'flutter', '/nonexistent/lifeos-flutter']) {
    test('invalid Flutter path never falls back to PATH: $invalid', () async {
      final result = await run(environment: {'LIFEOS_FLUTTER_BIN': invalid});
      expect(result.exitCode, 2);
      expect(recordedCalls(), isEmpty);
    });
  }

  test('non-executable Flutter file is rejected before invocation', () async {
    final blocked = File('${root.path}/not-executable')
      ..writeAsStringSync('not executable');
    final result = await run(environment: {'LIFEOS_FLUTTER_BIN': blocked.path});
    expect(result.exitCode, 2);
    expect(recordedCalls(), isEmpty);
  });

  test('extra flags cannot request E2E or a signing build', () async {
    final result = await run(arguments: ['--dart-define=E2E=true']);
    expect(result.exitCode, 2);
    expect(recordedCalls(), isEmpty);
  });

  test('invalid BUILD_IOS fails before any Flutter invocation', () async {
    final result = await run(environment: {'BUILD_IOS': 'true'});
    expect(result.exitCode, 2);
    expect(recordedCalls(), isEmpty);
  });

  for (final environment in [
    {'SMOKE_FAKE_VERSION': '3.41.1'},
    {'SMOKE_VERSION_MODE': 'invalid'},
    {'SMOKE_VERSION_EXIT': '7'},
  ]) {
    test('unverified toolchain stops before pub get: $environment', () async {
      final result = await run(environment: environment);
      expect(result.exitCode, 2);
      expect(recordedCalls(), ['1|--version --machine']);
    });
  }

  test('pub get failure stops before build and propagates failure', () async {
    final result = await run(environment: {'SMOKE_PUB_EXIT': '17'});
    expect(result.exitCode, 17);
    expect(recordedCalls(), [
      '1|--version --machine',
      '1|pub get --enforce-lockfile',
    ]);
    expect(
      result.stdout,
      isNot(contains('Unsigned release compilation finished')),
    );
  });

  test('build failure cannot print success', () async {
    final result = await run(environment: {'SMOKE_BUILD_EXIT': '19'});
    expect(result.exitCode, 19);
    expect(
      result.stdout,
      isNot(contains('Unsigned release compilation finished')),
    );
  });

  for (final mutation in ['SMOKE_MUTATE_LOCK', 'SMOKE_REMOVE_LOCK']) {
    test(
      'normal plugin preparation cannot accept dependency drift: $mutation',
      () async {
        final result = await run(environment: {mutation: '1'});
        expect(result.exitCode, 2);
        expect(recordedCalls(), [
          '1|--version --machine',
          '1|pub get --enforce-lockfile',
          '1|build apk --release --dart-define=BUILD_ENV=smoke',
        ]);
        expect(
          result.stdout,
          isNot(contains('Unsigned release compilation finished')),
        );
        expect(result.stderr, contains('Dependency lock'));
      },
    );
  }

  test('the smoke version matches every current CI Flutter pin', () {
    final script = File('scripts/release_build_smoke.sh').readAsStringSync();
    final ci = File('.github/workflows/ci.yml').readAsStringSync();
    final version = RegExp(
      r'lifeos_expected_flutter_version="([^"]+)"',
    ).firstMatch(script)!.group(1)!;
    final pins = RegExp(
      r"flutter-version: '([^']+)'",
    ).allMatches(ci).map((match) => match.group(1));
    expect(pins, isNotEmpty);
    expect(pins, everyElement(version));
  });
}
