import 'dart:io';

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
