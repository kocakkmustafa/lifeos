import 'dart:io';

import 'package:hive_ce/hive.dart';

/// Deletes the temporary folder of a test that started real writers.
///
/// A database or box that was just closed can still finish a file on another
/// thread; a single recursive delete then ends with "Directory not empty".
/// This waits for them: it tries again until the folder is gone, and after
/// [limit] it reports the last error like a plain delete would.
Future<void> deleteWhenQuiet(
  Directory folder, {
  Duration limit = const Duration(seconds: 20),
}) async {
  final clock = Stopwatch()..start();
  while (folder.existsSync()) {
    try {
      folder.deleteSync(recursive: true);
    } on FileSystemException {
      if (clock.elapsed > limit) rethrow;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }
}

/// Closes Hive after a test that started the real app.
///
/// A reader of the app that is still under way opens a box again while it is
/// being closed: the first close then takes the lock file of the second box,
/// and the second box would stay open into the next test, over a folder that
/// is gone. This closes three times with a short pause ([quiet]), which takes
/// a box that came back meanwhile; one opened later than that is not seen.
/// Only a lock file that is already gone is no error.
Future<void> closeHiveWhenQuiet({
  Duration quiet = const Duration(milliseconds: 200),
}) async {
  for (var i = 0; i < 3; i++) {
    if (i > 0) await Future<void>.delayed(quiet);
    try {
      await Hive.close();
    } on PathNotFoundException catch (e) {
      if (!(e.path ?? '').endsWith('.lock')) rethrow;
    }
  }
}
