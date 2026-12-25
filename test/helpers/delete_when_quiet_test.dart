import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';

import 'delete_when_quiet.dart';

/// Writes files into [path] from another thread, as a closing database does.
void _write(String path) {
  final clock = Stopwatch()..start();
  for (var i = 0; clock.elapsedMilliseconds < 700; i++) {
    try {
      File('$path/late_$i').writeAsBytesSync(const [1]);
    } on FileSystemException {
      return; // The folder is gone: nothing is left to write into.
    }
  }
}

void main() {
  test('the folder goes although a writer is still at work', () async {
    final folder = Directory.systemTemp.createTempSync('delete_when_quiet_');
    final path = folder.path;
    final writer = Isolate.run(() => _write(path));
    while (folder.listSync().length < 50) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    await deleteWhenQuiet(folder);
    await writer;
    expect(folder.existsSync(), isFalse);
  });

  test('a folder that cannot be deleted is still reported', () async {
    final folder = Directory.systemTemp.createTempSync('delete_when_quiet_');
    final inner = Directory('${folder.path}/inner')..createSync();
    File('${inner.path}/kept').writeAsStringSync('x');
    Process.runSync('chmod', ['500', inner.path]);
    addTearDown(() {
      Process.runSync('chmod', ['700', inner.path]);
      folder.deleteSync(recursive: true);
    });
    await expectLater(
      deleteWhenQuiet(folder, limit: const Duration(milliseconds: 200)),
      throwsA(isA<FileSystemException>()),
    );
  });
}
