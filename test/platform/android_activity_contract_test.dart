import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final activity = File(
    'android/app/src/main/kotlin/com/mustafakaankocak/lifeos/MainActivity.kt',
  ).readAsStringSync().replaceAll(RegExp(r'//[^\n]*'), '');

  // This source contract catches an accidental template reset in Flutter CI.
  // A fresh Android build and native permission journey remain required.
  test('Health Connect host supports ComponentActivity permission results', () {
    expect(
      activity,
      contains('import io.flutter.embedding.android.FlutterFragmentActivity'),
    );
    expect(
      RegExp(
        r'class\s+MainActivity\s*:\s*FlutterFragmentActivity\(\)',
      ).hasMatch(activity),
      isTrue,
      reason:
          'health 13.3.1 casts its host to ComponentActivity when attaching.',
    );
  });

  test('changing the Android host retains release screenshot protection', () {
    expect(activity, contains('super.onCreate(savedInstanceState)'));
    expect(
      activity,
      contains('applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE'),
    );
    expect(
      RegExp(
        r'if\s*\(!isDebuggable\)\s*\{\s*window\.setFlags\(\s*'
        r'WindowManager\.LayoutParams\.FLAG_SECURE,\s*'
        r'WindowManager\.LayoutParams\.FLAG_SECURE\s*\)',
      ).hasMatch(activity),
      isTrue,
    );
  });
}
