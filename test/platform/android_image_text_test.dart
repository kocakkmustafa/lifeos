// L2-065 — on Android the text of a picked photo is read in a process that
// has no network, and only the pixels of the photo reach it.
// Native files are read as text: this guards how the parts are put together,
// not what the reader answers.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _kt = 'android/app/src/main/kotlin/com/mustafakaankocak/lifeos';

String _code(String name) => File(
  '$_kt/$name',
).readAsStringSync().replaceAll(RegExp(r'/\*[\s\S]*?\*/|//[^\n]*'), '');

void main() {
  final service = _code('ImageTextService.kt');
  final bridge = _code('ImageTextBridge.kt');
  final photo = _code('ImageTextPhoto.kt');

  test('the reading service runs isolated and is closed to other apps', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync().replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');
    final entries = RegExp(
      r'<service\b[^>]*>',
    ).allMatches(manifest).map((m) => m.group(0)!);
    final reading = entries
        .where((e) => e.contains('android:name=".ImageTextService"'))
        .toList();
    expect(reading, hasLength(1));
    expect(reading.single, contains('android:isolatedProcess="true"'));
    expect(reading.single, contains('android:exported="false"'));
    expect(reading.single, endsWith('/>'), reason: 'no intent filter');
  });

  test('the library is called only inside that service, never in the '
      'process of the app', () {
    expect(service, contains('TextRecognition.getClient('));
    for (final code in [bridge, photo]) {
      expect(
        RegExp(r'TextRecogni[tz]|InputImage|MlKit').hasMatch(code),
        isFalse,
      );
    }
    final activity = _code('MainActivity.kt');
    expect(activity, contains('ImageTextBridge(applicationContext'));
    // The only other caller is the receipt scan, which was there before.
    expect('TextRecognition.getClient('.allMatches(activity), hasLength(1));
    expect(activity, isNot(contains('"lifeos.image.text"')));
  });

  // What a Bundle, an Intent or a Message is given.
  List<String> handedOver(String code) => [
    for (final m in RegExp(
      r'\b(put[A-Z]\w*|set(?:Data|Action|Type)\w*|bundleOf|\w*\.obj\s*=|'
      r'\w*\.(?:action|type|clipData)\s*=)\s*\(?([^\n]*)',
    ).allMatches(code))
      '${m.group(1)}(${m.group(2)}',
  ];

  test('only the pixels go over, only the lines come back', () {
    final data = RegExp(r'\.data = ([^\n]*)');
    expect(data.allMatches(bridge).map((m) => m.group(1)), [
      'Bundle().apply {',
    ]);
    expect(handedOver(bridge), [
      'putParcelable(ImageTextService.PIXELS, pixels)',
    ]);
    final reader = service.substring(
      0,
      service.indexOf('private class InMemoryContext'),
    );
    expect(handedOver(reader), [
      'putStringArrayList(TEXT, ArrayList(lines)) }',
    ]);
  });

  test('the process ends with its last reading, and leaving the screen ends '
      'the reading', () {
    expect(bridge, contains('context.unbindService(this)'));
    final cancel = bridge.substring(bridge.indexOf('"cancel" ->'));
    expect(cancel.substring(0, cancel.indexOf('}')), contains('stopAll()'));
    final end = service.substring(
      service.indexOf('override fun onDestroy()'),
      service.indexOf('private inner class Requests'),
    );
    expect(end, contains('Process.killProcess(Process.myPid())'));
  });

  test('nothing is written, sent or logged on the way', () {
    final leaks = RegExp(
      r'https?:|java\.net|okhttp|socket|outputstream|writer|appendText|'
      r'writeBytes|writeText|createTempFile|openFile|\.compress\(|'
      r'MediaStore|ContentResolver|\bLog\.|println|printStackTrace|decodeFile\(',
      caseSensitive: false,
    );
    for (final code in [service, bridge, photo]) {
      expect(leaks.firstMatch(code)?.group(0), isNull);
    }
    // The photo is opened by this code itself: Android's opening by path
    // writes the path of a missing file to the system log.
    expect(photo, contains('FileInputStream(path).use'));
    // The library's own small store is in memory, never a file.
    expect(service, contains('MlKit.initialize(InMemoryContext(this))'));
    expect(service, contains('getApplicationContext(): Context = this'));
    expect(service, isNot(contains('super.getSharedPreferences')));
  });
}
