// L2-163 — Android widgets, tile and app icon shortcut: nothing private while
// the phone is locked, one link for all, nothing written by a surface itself.
// Native files are read as text; a device look stands in ready.md.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_launch.dart';

const _res = 'android/app/src/main/res';
const _kt = 'android/app/src/main/kotlin/com/mustafakaankocak/lifeos';

String _read(String path) => File(path).readAsStringSync();

String _attr(String xml, String name) {
  final m = RegExp('$name="([^"]*)"').firstMatch(xml);
  expect(m, isNotNull, reason: name);
  return m!.group(1)!;
}

void main() {
  group('widgets never go on the lock screen', () {
    for (final info in [
      'lifeos_today_widget_info',
      'lifeos_tell_widget_info',
    ]) {
      test('$info is a home screen widget only', () {
        final xml = _read('$_res/xml/$info.xml');
        expect(
          _attr(xml, 'android:widgetCategory'),
          'home_screen|not_keyguard',
        );
        expect(RegExp(r'[^_]keyguard').hasMatch(xml), isFalse);
      });
    }
  });

  test('the Today widget shows a summary and date only with the owner tag', () {
    final kt = _read('$_kt/TodayWidgetProvider.kt');
    final tag = kt.indexOf(
      'val tagged = widgetData.getString("${HomeWidgetService.ownerKey}", '
      'null) != null',
    );
    expect(tag, greaterThan(0));
    expect(
      kt,
      contains(
        'val summary = if (tagged) widgetData.getString("summary", null) '
        'else null',
      ),
    );
    expect(
      kt,
      contains(
        'val date = if (tagged) widgetData.getString("date", null) else null',
      ),
    );
    // No other read of the summary or the date.
    expect('getString("summary"'.allMatches(kt), hasLength(1));
    expect('getString("date"'.allMatches(kt), hasLength(1));
  });

  test('the tile unlocks the phone before it opens the app', () {
    final kt = _read('$_kt/TellTileService.kt');
    final click = kt.substring(kt.indexOf('override fun onClick()'));
    final body = click.substring(0, click.indexOf('\n    }\n'));
    expect(
      body,
      'override fun onClick() {\n'
      '        super.onClick()\n'
      '        // L2-163: on the lock screen the phone is unlocked first; the app never\n'
      '        // opens over the lock screen.\n'
      '        if (isLocked) {\n'
      '            unlockAndRun { open() }\n'
      '        } else {\n'
      '            open()\n'
      '        }',
    );
    // open() is called only from onClick, and only open() starts the app.
    expect('open()'.allMatches(kt), hasLength(3)); // two calls + the definition
    final start = kt.indexOf('private fun open()');
    expect(start, greaterThan(0));
    expect(kt.lastIndexOf('startActivity'), greaterThan(start));
    expect(kt.indexOf('startActivity'), greaterThan(start));
    expect(kt, isNot(contains('ShowWhenLocked')));
    expect(kt, isNot(contains('requestDismissKeyguard')));
  });

  test('a Tell launch opened again from recent apps is dropped first', () {
    final kt = _read('$_kt/MainActivity.kt');
    expect(
      kt,
      contains('import es.antonborri.home_widget.HomeWidgetLaunchIntent'),
    );
    final drop = kt.substring(kt.indexOf('private fun dropReplayedLink('));
    final body = drop.substring(0, drop.indexOf('\n    }\n'));
    expect(
      body,
      contains(
        'val isQuickLink = intent.action == '
        'HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION\n'
        '        if ((savedInstanceState != null || fromHistory) && '
        'isQuickLink) {\n'
        '            intent.action = Intent.ACTION_MAIN\n'
        '            intent.data = null\n'
        '        }',
      ),
    );
    // It runs before Flutter (and home_widget) reads the intent.
    expect(
      kt.indexOf('dropReplayedLink(savedInstanceState)'),
      lessThan(kt.indexOf('super.onCreate(savedInstanceState)')),
    );
  });

  group('app icon shortcut', () {
    final xml = _read('$_res/xml/lifeos_shortcuts.xml');

    test('one shortcut, the Tell link, to the app itself', () {
      expect(RegExp(r'<shortcut\b').allMatches(xml), hasLength(1));
      expect(_attr(xml, 'android:data'), kQuickCaptureUri);
      expect(
        _attr(xml, 'android:action'),
        'es.antonborri.home_widget.action.LAUNCH',
      );
      expect(
        _attr(xml, 'android:targetClass'),
        'com.mustafakaankocak.lifeos.MainActivity',
      );
      expect(
        _attr(xml, 'android:targetPackage'),
        'com.mustafakaankocak.lifeos',
      );
      expect(isVoiceCaptureUri(Uri.parse(_attr(xml, 'android:data'))), isTrue);
    });

    test('its words are fixed strings in every language, never a record', () {
      expect(
        _attr(xml, 'android:shortcutShortLabel'),
        '@string/lifeos_tell_widget_label',
      );
      expect(
        _attr(xml, 'android:shortcutLongLabel'),
        '@string/lifeos_tell_widget_name',
      );
      final dirs = Directory(_res).listSync().whereType<Directory>().where(
        (d) => File('${d.path}/strings_tell_widget.xml').existsSync(),
      );
      expect(dirs.length, greaterThanOrEqualTo(14));
      for (final d in dirs) {
        final s = _read('${d.path}/strings_tell_widget.xml');
        expect(s, contains('name="lifeos_tell_widget_label"'), reason: d.path);
        expect(s, contains('name="lifeos_tell_widget_name"'), reason: d.path);
      }
      // Dart never builds a shortcut with words of its own.
      final dart = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => f.readAsStringSync().contains('ShortcutManager'));
      expect(dart, isEmpty);
    });

    test('it is off by its release switch', () {
      expect(
        _attr(xml, 'android:enabled'),
        '@bool/lifeos_tell_shortcut_enabled',
      );
      final bools = Directory('android/app/src')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.xml'))
          .where(
            (f) => f.readAsStringSync().contains(
              'name="lifeos_tell_shortcut_enabled"',
            ),
          )
          .toList();
      expect(bools, hasLength(1), reason: 'one value, no override per folder');
      expect(
        bools.single.readAsStringSync(),
        contains('<bool name="lifeos_tell_shortcut_enabled">false</bool>'),
      );
    });

    test('the main activity declares it; no lifeos scheme is opened', () {
      final manifest = _read('android/app/src/main/AndroidManifest.xml');
      final main = manifest.substring(
        manifest.indexOf('android:name=".MainActivity"'),
      );
      final activity = main.substring(0, main.indexOf('</activity>'));
      expect(activity, contains('android:name="android.app.shortcuts"'));
      expect(activity, contains('android:resource="@xml/lifeos_shortcuts"'));
      expect(manifest, isNot(contains('android:scheme="lifeos"')));
      expect(manifest, isNot(contains('showWhenLocked')));
      expect(manifest, isNot(contains('showOnLockScreen')));
    });
  });
}
