import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// L2-195: with Korean, the texts the phone itself shows are Korean: the
/// widget for telling a story (Android) and the microphone question (iPhone).
/// Read from the resources that are packed into the app.
final _hangul = RegExp(r'[\uAC00-\uD7A3]');

Map<String, String> _android(String folder) => {
  for (final m in RegExp(r'<string name="([^"]+)">([^<]*)</string>').allMatches(
    File('android/app/src/main/res/$folder/strings_tell_widget.xml')
        .readAsStringSync(),
  ))
    m[1]!: m[2]!,
};

void main() {
  test('the Android widget for telling a story is in Korean', () {
    final english = _android('values');
    final korean = _android('values-ko');
    expect(english, isNotEmpty);
    expect(korean.keys.toSet(), english.keys.toSet());
    for (final entry in korean.entries) {
      expect(entry.value, matches(_hangul), reason: entry.key);
      expect(entry.value, isNot(english[entry.key]), reason: entry.key);
    }
  });

  test('the iPhone microphone question is in Korean', () {
    final text = File('ios/Runner/ko.lproj/InfoPlist.strings')
        .readAsStringSync();
    final question = RegExp(r'"NSMicrophoneUsageDescription"\s*=\s*"([^"]+)"')
        .firstMatch(text)
        ?.group(1);
    expect(question, isNotNull);
    expect(question, matches(_hangul));
  });
}
