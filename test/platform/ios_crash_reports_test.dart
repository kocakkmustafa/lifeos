// L2-198 — the parts of the iOS crash reports fit together: Dart and
// `CrashReports` in AppDelegate.swift name the same channel, and the SDK starts
// with the text filter. What a report holds is tested with the real SDK in
// ios/RunnerTests and with a real crash by integration_test/ios_crash_trial.py
// (both in .github/workflows/ios-screen-tests.yml).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';

String _between(String text, String from, String to) {
  final start = text.indexOf(from);
  if (start < 0) throw StateError('not found: $from');
  final end = text.indexOf(to, start);
  if (end < 0) throw StateError('not found: $to');
  return text.substring(start, end);
}

void main() {
  final app = File(
    'ios/Runner/AppDelegate.swift',
  ).readAsStringSync().replaceAll(RegExp(r'//[^\n]*'), '');
  final bridge = _between(
    app,
    'private final class CrashReportsBridge',
    'enum CrashReports {',
  );
  final reports = _between(
    app,
    'enum CrashReports {',
    'enum CrashReportFilter {',
  );

  test('Dart and iOS use the same channel, and the app registers it', () {
    final name = CrashReportingRuntime.platformReports.name;
    expect(reports, contains('static let channel = "$name"'));
    expect(bridge, contains('name: CrashReports.channel'));
    expect(bridge, contains('call.method == "set"'));
    for (final key in ['on', 'dsn', 'environment']) {
      expect(bridge, contains('args?["$key"]'));
    }
    expect(bridge, contains('CrashReports.turnOn('));
    expect(bridge, contains('CrashReports.turnOff()'));
    expect(app, contains('CrashReportsBridge.register(with: registrar)'));
  });

  test('the app starts the SDK with the filter in its options', () {
    expect(app.split('SentrySDK.start'), hasLength(2), reason: 'one start');
    final start = _between(reports, 'SentrySDK.start {', 'static func turnOff');
    expect(start, contains('configure(options,'));
    final configure = reports.substring(
      reports.indexOf('static func configure('),
    );
    final filter = configure.indexOf('options.beforeSendWithHint =');
    expect(filter, isNonNegative);
    expect(configure, contains('CrashReportFilter.apply(event, hint: hint)'));
    expect(filter, lessThan(configure.indexOf('options.dsn = dsn')));
    expect(
      filter,
      lessThan(configure.indexOf('options.enableCrashHandler = true')),
    );
  });

  test('Dart leaves the start to the app on Android and iOS', () {
    final runtime = File(
      'lib/core/services/crash_reporting_runtime.dart',
    ).readAsStringSync();
    expect(runtime, contains('(Platform.isAndroid || Platform.isIOS)'));
    expect(
      runtime,
      contains('options.autoInitializeNativeSdk = !_hasPlatformReports'),
    );
  });
}
