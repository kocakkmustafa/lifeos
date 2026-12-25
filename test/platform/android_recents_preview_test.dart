// L2-027 — the Android recent-apps preview shows no content, with the app
// lock on or off, and the person's own screenshots stay allowed.
// Native files are read as text (no Android unit-test set in this app);
// the look on a device stands in ready.md under "Needs the desktop".
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _kt = 'android/app/src/main/kotlin/com/mustafakaankocak/lifeos';

String _code(String name) =>
    File('$_kt/$name').readAsStringSync().replaceAll(RegExp(r'//[^\n]*'), '');

String _body(String source, String signature) {
  final start = source.indexOf(signature);
  expect(start, isNonNegative, reason: signature);
  var depth = 0;
  for (var i = source.indexOf('{', start); i < source.length; i++) {
    if (source[i] == '{') depth++;
    if (source[i] == '}' && --depth == 0) {
      return source.substring(start, i + 1);
    }
  }
  fail('no end for $signature');
}

void main() {
  final activity = _code('MainActivity.kt');
  final guard = _code('RecentsPreviewGuard.kt');

  test('the activity hands its lifecycle to the preview guard', () {
    expect(activity, contains('RecentsPreviewGuard(this)'));
    final onCreate = _body(activity, 'override fun onCreate(');
    expect(
      onCreate.indexOf('recentsPreview.onCreate()'),
      greaterThan(onCreate.indexOf('super.onCreate(savedInstanceState)')),
      reason: 'the window exists only after super.onCreate',
    );
    expect(
      _body(activity, 'override fun onUserLeaveHint()'),
      contains('recentsPreview.onLeaving()'),
    );
    expect(
      _body(activity, 'override fun onResume()'),
      contains('recentsPreview.onBack()'),
    );
  });

  test('Android 13 and newer: the system draws no preview at all', () {
    final onCreate = _body(guard, 'fun onCreate()');
    expect(
      RegExp(
        r'if \(Build\.VERSION\.SDK_INT >= Build\.VERSION_CODES\.TIRAMISU\) \{\s*'
        r'activity\.setRecentsScreenshotEnabled\(false\)',
      ).hasMatch(onCreate),
      isTrue,
    );
    expect(guard, contains('const val SYSTEM_SWITCH_API = 33'));
    // Not tied to the lock setting: the guard never reads it.
    expect(guard, isNot(contains('appLock')));
  });

  test('below Android 13: a native cover on leaving, gone on return', () {
    final leaving = _body(guard, 'fun onLeaving()');
    expect(
      leaving,
      contains(
        'if (!coversOnLeave(Build.VERSION.SDK_INT, activity.isInMultiWindowMode)) return',
      ),
    );
    expect(leaving, contains('activity.addContentView('));
    expect(
      leaving,
      contains('MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT'),
    );
    expect(
      leaving,
      contains('IMPORTANT_FOR_ACCESSIBILITY_NO_HIDE_DESCENDANTS'),
    );
    expect(leaving, contains('if (cover != null) return'));
    final back = _body(guard, 'fun onBack()');
    expect(back, contains('removeView(view)'));
    expect(back, contains('cover = null'));
    expect(
      guard,
      contains(
        'fun coversOnLeave(sdkInt: Int, inMultiWindow: Boolean): Boolean =\n'
        '            !usesSystemSwitch(sdkInt) && !inMultiWindow',
      ),
    );
    expect(
      guard,
      contains(
        'fun usesSystemSwitch(sdkInt: Int): Boolean = sdkInt >= SYSTEM_SWITCH_API',
      ),
    );
  });

  test('a notification shade or a call (pause or focus loss only) does not '
      'blank the app', () {
    expect(activity, isNot(contains('override fun onPause(')));
    expect(activity, isNot(contains('onWindowFocusChanged')));
  });

  test('a screen LifeOS opens itself (picker, share sheet) is no leaving', () {
    final start = _body(
      activity,
      'override fun startActivityForResult(intent: Intent, requestCode: Int, '
      'options: Bundle?)',
    );
    expect(
      start.indexOf('recentsPreview.onOwnStart()'),
      lessThan(start.indexOf('super.startActivityForResult(')),
      reason: 'the flag must stand before the pause that brings the hint',
    );
    final leaving = _body(guard, 'fun onLeaving()');
    expect(
      leaving.indexOf('if (ownStart)'),
      lessThan(leaving.indexOf('addContentView')),
    );
    expect(leaving, contains('ownStart = false'));
    expect(_body(guard, 'fun onBack()'), contains('ownStart = false'));
    expect(start, contains('recentsPreview.onOwnStartFailed()'));
    expect(
      _body(guard, 'fun onOwnStartFailed()'),
      contains('ownStart = false'),
    );
  });

  test('the person can still take screenshots', () {
    // L2-125: only the secure window channel of the code screens sets the
    // flag (test/platform/android_activity_contract_test.dart holds it).
    final start = activity.indexOf('"lifeos.secure_window"');
    final end = activity.indexOf('result.success(null)', start);
    expect(start, greaterThan(0));
    final outside = activity.replaceRange(start, end, '');
    for (final source in [outside, guard]) {
      expect(source, isNot(contains('FLAG_SECURE')));
      expect(source, isNot(contains('setFlags(')));
      expect(source, isNot(contains('addFlags(')));
    }
  });
}
