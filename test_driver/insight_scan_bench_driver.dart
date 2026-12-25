// L2-222: host side of integration_test/insight_scan_bench_test.dart.
// Writes what the device measured to a file; the numbers are not judged here.
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

import 'insight_scan_bench_files.dart';

Future<void> main() async {
  final root =
      Platform.environment['LIFEOS_BENCH_OUT_DIR'] ??
      'build/insight-scan-bench';
  await integrationDriver(
    // Longer than the device test's own 20 minutes (debug runs are slow).
    timeout: const Duration(minutes: 30),
    responseDataCallback: (data) async {
      final written = await writeBenchFiles(data, Directory(root));
      for (final f in written) {
        stdout.writeln('written: ${f.path}');
      }
    },
  );
}
