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

  final reader = _code('TextReader.kt');
  final activity = _code('MainActivity.kt');

  test('the library is called only inside that service, never in the '
      'process of the app', () {
    expect(service, contains('TextReader(assets).lines('));
    for (final code in [bridge, photo, activity]) {
      expect(
        RegExp(r'TextReader|loadLibrary|TessBaseAPI').hasMatch(code),
        isFalse,
      );
    }
    expect(activity, contains('ImageTextBridge.photo(applicationContext'));
    expect(activity, isNot(contains('"lifeos.image.text"')));
  });

  test('the reader and its language data come with the app', () {
    final models = RegExp(
      r'"[a-z]{2}" to "([a-z]{3})"',
    ).allMatches(reader).map((m) => '${m.group(1)}.traineddata').toSet();
    expect(models, containsAll(['tur.traineddata', 'eng.traineddata']));
    final data = Directory('android/app/src/main/assets/tessdata')
        .listSync()
        .map((f) => f.uri.pathSegments.last)
        .where((name) => name.endsWith('.traineddata'));
    expect(data.toSet(), models);
    // Read from the package into memory, never unpacked to a file.
    expect(reader, contains(r'assets.open("tessdata/$model.traineddata")'));
    expect(reader, contains('ByteBuffer.allocateDirect('));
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
    expect(handedOver(service), [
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
    final native = File(
      'android/app/src/main/cpp/text_reader.c',
    ).readAsStringSync().replaceAll(RegExp(r'/\*[\s\S]*?\*/|//[^\n]*'), '');
    expect(
      RegExp(r'__android_log|f?printf|fopen|\bopen\(|fwrite').hasMatch(native),
      isFalse,
    );
    final leaks = RegExp(
      r'https?:|java\.net|okhttp|socket|outputstream|writer|appendText|'
      r'writeBytes|writeText|createTempFile|openFile|\.compress\(|'
      r'MediaStore|ContentResolver|\bLog\.|println|printStackTrace|decodeFile\(',
      caseSensitive: false,
    );
    for (final code in [service, bridge, photo, reader, native]) {
      expect(leaks.firstMatch(code)?.group(0), isNull);
    }
    // The photo is opened by this code itself: Android's opening by path
    // writes the path of a missing file to the system log.
    expect(photo, contains('FileInputStream(path).use'));
  });
}
