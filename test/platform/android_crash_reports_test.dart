// L2-198 — the parts of Android's own error handler fit together: Dart, the
// activity and `CrashReports.kt` name the same channel, and the handler is set
// only after the text filter. What a report holds is tested with the real SDK
// in android/app/src/test (CrashReportsTest.kt, run by CI through Gradle).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';

const _app = 'android/app/src';
const _package = 'kotlin/com/mustafakaankocak/lifeos';

String _code(String path) =>
    File(path).readAsStringSync().replaceAll(RegExp(r'//[^\n]*'), '');

void main() {
  final reports = _code('$_app/main/$_package/CrashReports.kt');
  final activity = _code('$_app/main/$_package/MainActivity.kt');

  test('Dart and Android use the same channel', () {
    final name = CrashReportingRuntime.platformReports.name;
    expect(reports, contains('const val CHANNEL = "$name"'));
    final handler = activity.substring(
      activity.indexOf('CrashReports.CHANNEL'),
      activity.indexOf('lifeos.device.country'),
    );
    expect(handler, contains('call.method != "set"'));
    expect(handler, contains('call.argument<Boolean>("on") == true'));
    expect(handler, contains('CrashReports.turnOn()'));
    expect(handler, contains('CrashReports.turnOff()'));
  });

  test('Android starts the SDK itself, with the filter in its options', () {
    final configure = reports.substring(reports.indexOf('fun configure('));
    expect(
      reports,
      contains('SentryAndroid.init(context) { options -> configure('),
    );
    expect(configure.indexOf('setFilter(options)'), isNonNegative);
    expect(
      configure.indexOf('setFilter(options)'),
      lessThan(configure.indexOf('options.dsn = dsn')),
    );
    final start = activity.indexOf('CrashReports.start(');
    expect(start, isNonNegative);
    expect(activity.indexOf('CrashReports.turnOn()'), greaterThan(start));
    for (final name in ['dsn', 'environment']) {
      expect(activity, contains('call.argument<String>("$name")'));
    }
  });

  test('the filter is set before the handler', () {
    final filter = reports.indexOf('options.beforeSend =');
    final handler = reports.indexOf('.register(scopes, options)');
    expect(filter, isNonNegative);
    expect(handler, greaterThan(filter));
  });

  test('CI runs the Kotlin tests', () {
    expect(
      File('$_app/test/$_package/CrashReportsTest.kt').existsSync(),
      isTrue,
    );
    expect(
      File('.github/workflows/ci.yml').readAsStringSync(),
      contains(':app:testDebugUnitTest'),
    );
  });
}
