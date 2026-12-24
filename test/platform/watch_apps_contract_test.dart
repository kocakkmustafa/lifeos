// L2-165 — the two watch apps and the phone's Android side, read as text
// (their builds and logic tests run in CI: `watch_ios`, and the Wear step
// of `apk_smoke`). The watch only asks: nothing of the phone, no health
// data, no key on it; one library on Wear OS, pinned; the watchOS app is
// not embedded in the iPhone app before its signing step.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _kt = 'android/app/src/main/kotlin/com/mustafakaankocak/lifeos';
const _wear = 'android/wear';
const _wearKt = '$_wear/src/main/kotlin/com/mustafakaankocak/lifeos/wear';
const _watch = 'ios/LifeOSWatch';

String _read(String path) => File(path).readAsStringSync();

String _code(String path) => _read(path).replaceAll(RegExp(r'//[^\n]*'), '');

const _languages = {
  'en': 'values',
  'tr': 'values-tr',
  'de': 'values-de',
  'fr': 'values-fr',
  'it': 'values-it',
  'es-419': 'values-b+es+419',
  'pt-BR': 'values-b+pt+BR',
  'pl': 'values-pl',
  'id': 'values-b+id',
  'ar': 'values-ar',
  'hi': 'values-hi',
  'ja': 'values-ja',
  'ko': 'values-ko',
  'zh-Hans': 'values-b+zh+Hans',
};

void main() {
  group('the phone side on Android', () {
    final bridge = _code('$_kt/WearIntentBridge.kt');
    final activity = _code('$_kt/MainActivity.kt');

    test('same channel as the iPhone side; only `owner` starts anything', () {
      expect(bridge, contains('MethodChannel(messenger, "lifeos.watch")'));
      expect(bridge, contains('call.method != "owner"'));
      final push = bridge.substring(bridge.indexOf('private fun pushOwner'));
      expect(push, contains('addListener(this)'));
      expect(
        bridge.indexOf('addListener(this)'),
        greaterThan(bridge.indexOf('private fun pushOwner')),
        reason: 'no listener before Dart sent the owner tag',
      );
    });

    test('a watch message goes to Dart; no answer means later', () {
      expect(bridge, contains('channel.invokeMethod('));
      expect(bridge, contains('"intent"'));
      expect(bridge, contains('answer ?: "later"'));
      expect(bridge, contains('event.sourceNodeId'));
    });

    test('a closed app answers later, so the watch keeps the words', () {
      final later = _code('$_kt/WearLaterService.kt');
      expect(
        later,
        contains(
          'if (event.path != WearIntentBridge.INTENT_PATH || '
          'WearIntentBridge.listening) return',
        ),
      );
      expect(later, contains('.put("result", "later")'));
      expect(later, isNot(contains('"text"')));
      final manifest = _read('android/app/src/main/AndroidManifest.xml');
      expect(manifest, contains('android:name=".WearLaterService"'));
      expect(manifest, contains('android:pathPrefix="/lifeos/intent"'));
    });

    test('bound with the engine and released with it', () {
      expect(
        activity,
        contains(
          'wearBridge = WearIntentBridge(applicationContext, '
          'flutterEngine.dartExecutor.binaryMessenger)',
        ),
      );
      expect(activity, contains('wearBridge?.detach()'));
    });

    test('the paths are the same on the phone and the watch', () {
      final wear = _code('$_wearKt/TellActivity.kt');
      for (final path in [
        'OWNER_PATH = "/lifeos/owner"',
        'INTENT_PATH = "/lifeos/intent"',
        'RESULT_PATH = "/lifeos/result"',
      ]) {
        expect(bridge, contains(path));
        expect(wear, contains(path));
      }
    });
  });

  group('Wear OS module', () {
    test('built only on request, so the Flutter build is unchanged', () {
      final settings = _code('android/settings.gradle.kts');
      expect(
        settings,
        contains(
          'if (providers.gradleProperty("lifeos.wear").orNull == "1") {\n'
          '    include(":wear")',
        ),
      );
    });

    test('one library, Google\'s data layer, pinned and recorded', () {
      final gradle = _code('$_wear/build.gradle.kts');
      final shipped = RegExp(
        r'^\s*implementation\("([^"]+)"\)',
        multiLine: true,
      ).allMatches(gradle).map((m) => m.group(1)).toList();
      expect(shipped, ['com.google.android.gms:play-services-wearable:20.0.1']);
      expect(
        _code('android/app/build.gradle.kts'),
        contains(
          'implementation("com.google.android.gms:play-services-wearable:20.0.1")',
        ),
      );
      final gradleRecords =
          (jsonDecode(_read('tool/policy/components.json'))
                  as Map<String, Object?>)['gradle']!
              as Map<String, Object?>;
      final record =
          gradleRecords['com.google.android.gms:play-services-wearable']!
              as Map<String, Object?>;
      expect(record['licence'], 'Android-SDK');
      expect(record['used_by'], contains('20.0.1'));
    });

    test('same application id as the phone app (the data layer needs it), '
        'out of backups, not standalone', () {
      expect(
        _code('$_wear/build.gradle.kts'),
        contains('applicationId = "com.mustafakaankocak.lifeos"'),
      );
      final manifest = _read('$_wear/src/main/AndroidManifest.xml');
      expect(manifest, contains('android:allowBackup="false"'));
      expect(
        manifest,
        contains('android:dataExtractionRules="@xml/wear_data_rules"'),
      );
      final rules = _read('$_wear/src/main/res/xml/wear_data_rules.xml');
      expect(rules, contains('<device-transfer>'));
      expect(rules, contains('<cloud-backup>'));
      expect(manifest, contains('android.hardware.type.watch'));
      expect(manifest, isNot(contains('uses-permission')));
      expect(
        RegExp(
          r'com\.google\.android\.wearable\.standalone"\s*android:value="false"',
        ).hasMatch(manifest),
        isTrue,
      );
    });
  });

  group('watchOS app', () {
    final project = _read('$_watch/LifeOSWatch.xcodeproj/project.pbxproj');

    test('its own project, a watch app of the iPhone app', () {
      expect(
        project,
        contains(
          'PRODUCT_BUNDLE_IDENTIFIER = com.mustafakaankocak.lifeos.watchkitapp;',
        ),
      );
      expect(project, contains('SDKROOT = watchos;'));
      final plist = _read('$_watch/Info.plist');
      expect(
        plist,
        contains(
          '<key>WKCompanionAppBundleIdentifier</key>\n'
          '\t<string>com.mustafakaankocak.lifeos</string>',
        ),
      );
    });

    test('not embedded in the iPhone app before its signing step', () {
      // An embedded watch app needs its own profile; without it a signed
      // iPhone build fails. The step is in the release steps.
      final runner = _read('ios/Runner.xcodeproj/project.pbxproj');
      expect(runner, isNot(contains('LifeOSWatch')));
      expect(runner, isNot(contains('watchkitapp')));
    });
  });

  group('the watch only asks', () {
    final sources = {
      'TellActivity.kt': _code('$_wearKt/TellActivity.kt'),
      'QuickIntentOutbox.kt': _code('$_wearKt/QuickIntentOutbox.kt'),
      'LifeOSWatchApp.swift': _code('$_watch/LifeOSWatch/LifeOSWatchApp.swift'),
      'QuickIntentOutbox.swift': _code(
        '$_watch/LifeOSWatch/QuickIntentOutbox.swift',
      ),
    };

    test('no health data, no key store, no network of its own', () {
      for (final MapEntry(:key, :value) in sources.entries) {
        for (final banned in [
          'HealthKit',
          'HKHealthStore',
          'health.connect',
          'SensorManager',
          'Keychain',
          'SecItem',
          'KeyStore',
          'URLSession',
          'HttpURLConnection',
          'supabase',
        ]) {
          expect(value, isNot(contains(banned)), reason: '$key: $banned');
        }
      }
    });

    test('an intent carries only id, words and owner tag', () {
      final swift = sources['LifeOSWatchApp.swift']!;
      expect(
        swift,
        contains(
          '["id": intent.id, "text": intent.text, "owner": intent.owner]',
        ),
      );
      final kt = sources['TellActivity.kt']!;
      expect(
        RegExp(r'\.put\("(\w+)"')
            .allMatches(
              kt.substring(kt.indexOf('val bytes'), kt.indexOf('var left')),
            )
            .map((m) => m.group(1)),
        ['id', 'text', 'owner'],
      );
    });

    test('the watch keeps the phone\'s owner tag only; it reads nothing '
        'else from the phone', () {
      final swift = sources['LifeOSWatchApp.swift']!;
      expect(
        RegExp(r'context\["(\w+)"\]').allMatches(swift).map((m) => m.group(1)),
        everyElement('owner'),
      );
      expect(swift, contains('reply["result"]'));
      final kt = sources['TellActivity.kt']!;
      expect(
        RegExp(
          r'dataMap\.getString\((\w+)\)',
        ).allMatches(kt).map((m) => m.group(1)),
        everyElement('KEY_OWNER'),
      );
    });
  });

  group('watch texts in 14 languages, fixed words only', () {
    const wearKeys = [
      'wear_no_owner',
      'wear_prompt',
      'wear_tell',
      'wear_waiting',
      'wear_sent',
      'wear_not_taken',
    ];
    const watchKeys = [
      'watch.noOwner',
      'watch.prompt',
      'watch.tell',
      'watch.waiting %lld',
      'watch.sent',
      'watch.notTaken',
    ];

    for (final MapEntry(key: lang, value: dir) in _languages.entries) {
      test(lang, () {
        final xml = _read('$_wear/src/main/res/$dir/strings.xml');
        for (final k in wearKeys) {
          expect(xml, contains('name="$k"'), reason: '$lang $k');
        }
        expect(
          RegExp(r'name="wear_waiting">[^<]*%d').hasMatch(xml),
          isTrue,
          reason: '$lang count',
        );
        final strings = _read(
          '$_watch/LifeOSWatch/$lang.lproj/Localizable.strings',
        );
        for (final k in watchKeys) {
          expect(strings, contains('"$k" = "'), reason: '$lang $k');
        }
        expect(
          RegExp(r'"watch\.waiting %lld" = "[^"]*%lld').hasMatch(strings),
          isTrue,
          reason: '$lang count',
        );
      });
    }
  });
}
