import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final root =
      Platform.environment['LIFEOS_MANUAL_EVIDENCE_DIR'] ??
      'build/manual-native-evidence';
  await integrationDriver(
    writeResponseOnFailure: true,
    onScreenshot:
        (String name, List<int> bytes, [Map<String, Object?>? args]) async {
          if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(name)) return false;
          final target = File('$root/native-screenshots/$name.png');
          await target.parent.create(recursive: true);
          await target.writeAsBytes(bytes);
          return bytes.length > 8;
        },
    responseDataCallback: (data) => writeResponseData(
      data,
      destinationDirectory: root,
      testOutputFilename: 'native-integration-response',
    ),
  );
}
