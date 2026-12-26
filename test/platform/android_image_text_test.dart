// L2-065 — on Android the text of a picked photo is read in a process that
// has no network, and the photo reaches it only as an open file.
// Native files are read as text (no Android unit-test set in this app); that
// the reading works in that process is a look on a device.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _kt = 'android/app/src/main/kotlin/com/mustafakaankocak/lifeos';

String _code(String name) => File(
  '$_kt/$name',
).readAsStringSync().replaceAll(RegExp(r'/\*[\s\S]*?\*/|//[^\n]*'), '');

void main() {
  final service = _code('ImageTextService.kt');
  final bridge = _code('ImageTextBridge.kt');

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
    expect(
      RegExp(r'TextRecognition|InputImage|MlKit').hasMatch(bridge),
      isFalse,
    );
    final activity = _code('MainActivity.kt');
    expect(activity, contains('ImageTextBridge(applicationContext'));
    // The only other caller is the receipt scan, which was there before.
    expect('TextRecognition.getClient('.allMatches(activity), hasLength(1));
    expect(activity, isNot(contains('"lifeos.image.text"')));
  });

  test('only the open photo goes over and only lines come back; the process '
      'ends with its last reading', () {
    expect(bridge, contains('ParcelFileDescriptor.MODE_READ_ONLY'));
    expect(
      RegExp(r'putString\(|putParcelable\(').allMatches(bridge),
      hasLength(1),
      reason: 'the open file, no path',
    );
    expect(bridge, contains('context.unbindService(this)'));
    expect(bridge, contains('photo.close()'));
    final end = service.substring(
      service.indexOf('override fun onDestroy()'),
      service.indexOf('private inner class Requests'),
    );
    expect(end, contains('Process.killProcess(Process.myPid())'));
    for (final code in [service, bridge]) {
      expect(
        RegExp(
          r'HttpURLConnection|OkHttp|Socket|writeBytes|outputStream|'
          r'MediaStore|SharedPreferences|\bLog\.',
        ).hasMatch(code),
        isFalse,
        reason: 'nothing written, sent or logged',
      );
    }
  });
}
