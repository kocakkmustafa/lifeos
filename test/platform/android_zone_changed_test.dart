// L2-104 — Android tells the closed app of a new time zone: the receiver
// stands in the manifest, asks no permission, and starts the Dart function
// that really exists. Native files are read as text (no Android unit-test set
// in this app); the look on a device stands in ready.md.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _kt = 'android/app/src/main/kotlin/com/mustafakaankocak/lifeos';

void main() {
  final manifest = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync();
  final receiver = File('$_kt/ZoneChangedReceiver.kt').readAsStringSync();
  final dart = File('lib/app/notices_zone_changed.dart').readAsStringSync();

  test('the receiver is declared for these two messages, closed to other '
      'apps', () {
    final block = RegExp(
      r'<receiver android:name="\.ZoneChangedReceiver"[\s\S]*?</receiver>',
    ).firstMatch(manifest)!.group(0)!;
    expect(block, contains('android:exported="false"'));
    expect(
      RegExp(
        '<action android:name="([^"]+)"',
      ).allMatches(block).map((m) => m.group(1)),
      [
        'android.intent.action.TIMEZONE_CHANGED',
        'android.intent.action.MY_PACKAGE_REPLACED',
      ],
    );
    expect(receiver, contains('Intent.ACTION_TIMEZONE_CHANGED'));
    expect(receiver, contains('Intent.ACTION_MY_PACKAGE_REPLACED'));
  });

  test('the names on both sides are the same', () {
    expect(
      receiver,
      contains('"package:lifeos/app/notices_zone_changed.dart"'),
    );
    expect(receiver, contains('"noticesAfterZoneChange"'));
    expect(
      dart,
      contains(
        "@pragma('vm:entry-point')\nFuture<void> noticesAfterZoneChange",
      ),
    );
    // Only what the start of the app reaches is in the release.
    expect(
      File('lib/app/notices_follow.dart').readAsStringSync(),
      contains("import 'package:lifeos/app/notices_zone_changed.dart';"),
    );
    for (final side in [receiver, dart]) {
      expect(side, contains('lifeos.notice.zone'));
    }
  });

  test('after an update the engine runs the other function', () {
    expect(
      receiver,
      contains(
        'if (updated) "noticesAfterUpdate" else "noticesAfterZoneChange"',
      ),
    );
    expect(
      dart,
      contains("@pragma('vm:entry-point')\nFuture<void> noticesAfterUpdate"),
    );
    expect(dart, contains('listenAfterUpdate()'));
  });

  test('the engine of its own ends in every case, and the open app is asked '
      'first', () {
    expect(receiver, contains('main.postDelayed({ end() }, 8000)'));
    expect(receiver, contains('pending.finish()'));
    expect(
      receiver.indexOf('openApp?.let'),
      lessThan(receiver.indexOf('goAsync()')),
    );
    final activity = File('$_kt/MainActivity.kt').readAsStringSync();
    expect(
      activity,
      contains('if (ZoneChangedReceiver.openApp === zoneChannel)'),
    );
    expect(
      activity.indexOf('ZoneChangedReceiver.endOwn?.invoke()'),
      allOf(isNonNegative, lessThan(activity.indexOf('super.onCreate('))),
      reason: 'the engine of its own is gone before the app has one',
    );
  });
}
