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

  // YENİ-57 (karar 2026-12-11): Android'de ekran görüntüsü engellenmez.
  // L2-125: the one exception is a screen that shows a secret code; it asks
  // for the secure window over its own channel and gives it back on close.
  test('Android host does not block screenshots (FLAG_SECURE only on the '
      'secure window channel)', () {
    expect(activity, contains('super.onCreate(savedInstanceState)'));
    expect(activity, contains('pendingSharedText = sharedTextFrom(intent)'));
    final start = activity.indexOf('"lifeos.secure_window"');
    expect(start, greaterThan(0));
    final end = activity.indexOf('result.success(null)', start);
    expect(end, greaterThan(start));
    final channel = activity.substring(start, end);
    expect(
      channel,
      contains('if (call.argument<Boolean>("on") == true)'),
      reason: 'only an explicit yes sets the flag',
    );
    expect(
      channel,
      contains('window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)'),
    );
    expect(
      channel,
      contains('window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)'),
    );
    final rest = activity.replaceRange(start, end, '');
    expect(rest, isNot(contains('FLAG_SECURE')));
    expect(rest, isNot(contains('setFlags(')));
    expect(rest, isNot(contains('addFlags(')));
  });
}
