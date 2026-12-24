@Tags(['nested-flutter'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// DateTime.toLocal uses the process timezone. Run production calendar
// checks in fresh processes instead of faking timestamps or the conversion.
void main() {
  final config = File('.dart_tool/package_config.json').absolute;
  final packages =
      (jsonDecode(config.readAsStringSync())
              as Map<String, dynamic>)['packages']
          as List<dynamic>;
  final flutter = packages.cast<Map<String, dynamic>>().singleWhere(
    (entry) => entry['name'] == 'flutter',
  );
  final sdk = Directory.fromUri(
    config.uri.resolve(flutter['rootUri'] as String),
  ).parent.parent;
  final dart = '${sdk.path}/bin/cache/dart-sdk/bin/dart';
  final runner = '${sdk.path}/bin/cache/flutter_tools.snapshot';

  for (final zone in {
    'UTC': 0,
    'Etc/GMT-3': 3,
    'Etc/GMT+5': -5,
    'America/New_York': -5,
    'Europe/Berlin': 1,
  }.entries) {
    test('calendar DST child cases complete in ${zone.key}', () async {
      final runId = '$pid-${zone.key}-${DateTime.now().microsecondsSinceEpoch}';
      final process = await Process.start(
        'python3',
        [
          'test/fixtures/run_owned_timezone_case.py',
          dart,
          runner,
          'test',
          '--no-pub',
          '--concurrency=1',
          '--reporter=expanded',
          'test/fixtures/mood_calendar_dst_case.dart',
        ],
        environment: {'LIFEOS_TEST_RUN_ID': runId, 'TZ': zone.key},
      );
      final stdout = process.stdout.transform(utf8.decoder).join();
      final stderr = process.stderr.transform(utf8.decoder).join();
      final exit = process.exitCode;
      var terminal = false;
      try {
        // The live Python leader enforces the 90s bound and cleans its private
        // process group. Wait exit AND stream drain, including child output.
        final code = await exit;
        terminal = true;
        final output = '${await stdout}\n${await stderr}';
        // Preserve child output and cleanup receipt in the owning test log.
        // ignore: avoid_print
        print(output);
        expect(code, 0, reason: '${zone.key}:\n$output');
        final line = output
            .split('\n')
            .singleWhere((line) => line.startsWith('LIFEOS_GROUP_TERMINAL='));
        final receipt =
            jsonDecode(line.substring('LIFEOS_GROUP_TERMINAL='.length))
                as Map<String, dynamic>;
        expect(receipt['run_id'], runId);
        expect(receipt['leader'], process.pid);
        expect(receipt['pgid'], process.pid);
        expect(receipt['reason'], 'normal');
        expect(receipt['runner_exit'], 0);
        expect(receipt['live_members'], isEmpty);
        expect(output, contains('All tests passed!'));
        expect(output, contains('calendar slots preserve spring transition'));
        expect(output, contains('calendar slots preserve fall transition'));
        expect(
          RegExp(r'\+2(?:\s|:)').hasMatch(output),
          isTrue,
          reason: 'Both child tests must finish, not only a wrapper PASS',
        );
      } finally {
        try {
          if (!terminal) {
            // EOF requests cleanup from the still-owning leader. Do not signal
            // an unverified descendant or a possibly reused PID from Dart.
            await process.stdin.close();
          }
        } finally {
          await Future.wait<Object>([exit, stdout, stderr]);
        }
      }
    }, timeout: const Timeout(Duration(seconds: 110)));
  }
}
