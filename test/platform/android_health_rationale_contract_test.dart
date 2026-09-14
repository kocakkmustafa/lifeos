import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync().replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');

  // Source regressions, not substitutes for merged-APK/native journey proof.
  test('Android 14 health privacy alias is permission protected', () {
    final alias = RegExp(r'<activity-alias\b[\s\S]*?</activity-alias>')
        .allMatches(manifest)
        .map((m) => m.group(0)!)
        .where(
          (a) => a.contains('android.intent.action.VIEW_PERMISSION_USAGE'),
        );
    expect(alias, hasLength(1));
    expect(
      alias.single,
      contains('android.intent.category.HEALTH_PERMISSIONS'),
    );
    expect(
      alias.single,
      contains('android.permission.START_VIEW_PERMISSION_USAGE'),
    );
    expect(
      alias.single,
      contains('android:targetActivity=".HealthPermissionsRationaleActivity"'),
    );
    expect(alias.single, contains('android:exported="true"'));
  });

  test('pre-14 health rationale uses its own read-only activity', () {
    final activities = RegExp(r'<activity\b[\s\S]*?</activity>')
        .allMatches(manifest)
        .map((m) => m.group(0)!)
        .where(
          (a) =>
              a.contains('androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE'),
        );
    expect(activities, hasLength(1));
    expect(
      activities.single,
      contains('android:name=".HealthPermissionsRationaleActivity"'),
    );
    expect(activities.single, isNot(contains('android.intent.action.MAIN')));
  });

  test('alias target does not depend on launch-theme metadata forwarding', () {
    final activity = RegExp(r'<activity\b[\s\S]*?</activity>')
        .allMatches(manifest)
        .map((m) => m.group(0)!)
        .singleWhere(
          (a) =>
              a.contains('android:name=".HealthPermissionsRationaleActivity"'),
        );
    expect(activity, contains('android:theme="@style/NormalTheme"'));
    expect(activity, isNot(contains('android:theme="@style/LaunchTheme"')));
  });

  test('rationale engine has a fixed entrypoint and no plugin registration', () {
    final file = File(
      'android/app/src/main/kotlin/com/mustafakaankocak/lifeos/HealthPermissionsRationaleActivity.kt',
    );
    expect(file.existsSync(), isTrue);
    final activity = file.readAsStringSync().replaceAll(
      RegExp(r'//[^\n]*'),
      '',
    );
    expect(
      activity,
      contains(
        'getDartEntrypointFunctionName(): String = "healthPermissionsRationale"',
      ),
    );
    expect(
      activity,
      contains(
        'override fun configureFlutterEngine(flutterEngine: FlutterEngine)',
      ),
    );
    expect(activity, isNot(contains('GeneratedPluginRegistrant')));
    expect(activity, isNot(contains('super.configureFlutterEngine')));
    expect(activity, contains('shouldHandleDeeplinking(): Boolean = false'));
    expect(activity, contains('getInitialRoute(): String = "/"'));
    expect(activity, contains('getCachedEngineId(): String? = null'));
    expect(activity, contains('getCachedEngineGroupId(): String? = null'));
    expect(activity, contains('getDartEntrypointArgs(): List<String>? = null'));
  });
}
