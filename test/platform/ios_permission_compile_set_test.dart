// Which permission code of permission_handler reaches the iOS binary.
//
// iOS plugins are built with Swift Package Manager. There the plugin's own
// manifest compiles a permission in only when its purpose key is in the app's
// Info.plist (notifications and critical alerts, which have no key, are on by
// default). Podfile `PERMISSION_*` macros have no effect in that build, so no
// claim may rest on them. These checks keep the facts that make the compiled
// set equal to the purpose keys: SwiftPM on, no plugin left in CocoaPods, no
// per-flavor file or override that could add a permission, and no purpose key
// for a permission the app does not use.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Purpose keys the app needs, each with code that uses it
/// (tool/policy/device_access.json holds the code evidence).
const _purposeKeys = {
  'NSFaceIDUsageDescription',
  'NSCameraUsageDescription',
  'NSMicrophoneUsageDescription',
  'NSPhotoLibraryUsageDescription',
  'NSSpeechRecognitionUsageDescription',
  'NSHealthShareUsageDescription',
  'NSHealthUpdateUsageDescription',
};

void main() {
  test('iOS plugins come from Swift Package Manager, not CocoaPods', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(
      RegExp(
        r'^  config:\s*\n(?:\s*#[^\n]*\n)*\s+enable-swift-package-manager: true',
        multiLine: true,
      ).hasMatch(pubspec),
      isTrue,
    );
    final lock = File('ios/Podfile.lock').readAsStringSync();
    final pods = RegExp(
      r'^  - ([A-Za-z0-9_]+)',
      multiLine: true,
    ).allMatches(lock.split('DEPENDENCIES:').first).map((m) => m.group(1));
    expect(pods.toSet(), {'Flutter'});
  });

  test('nothing widens the compiled permission set', () {
    expect(File('permission_handler.yaml').existsSync(), isFalse);
    expect(File('ios/Flutter/permission_handler.resolved.json').existsSync(),
        isFalse);
    for (final path in [
      'ios/Flutter/Debug.xcconfig',
      'ios/Flutter/Release.xcconfig',
      'ios/Runner.xcodeproj/project.pbxproj',
    ]) {
      final file = File(path);
      if (!file.existsSync()) continue;
      expect(file.readAsStringSync(), isNot(contains('PERMISSION_')));
    }
  });

  test('Info.plist holds only the purpose keys the app uses', () {
    final plist = File('ios/Runner/Info.plist')
        .readAsStringSync()
        .replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');
    final keys = RegExp(r'<key>(NS[A-Za-z]+UsageDescription)</key>')
        .allMatches(plist)
        .map((m) => m.group(1)!)
        .toSet();
    expect(keys, _purposeKeys);
  });

  test('the only permission_handler permission in Dart is the microphone', () {
    final used = <String>{};
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      used.addAll(
        RegExp(r'\bPermission\.([a-zA-Z]+)\b')
            .allMatches(f.readAsStringSync())
            .map((m) => m.group(1)!),
      );
    }
    expect(used, {'microphone'});
  });
}
