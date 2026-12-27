// A box the app opens again while the test closes Hive must not stay open
// into the next test, whose folder is another one.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'delete_when_quiet.dart';

void main() {
  late Directory folder;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('lifeos_quiet_');
    Hive.init(folder.path);
  });
  tearDown(() => deleteWhenQuiet(folder));

  /// The box comes back in the moment it is taken off the list.
  Future<void> reopenWhenGone() async {
    while (Hive.isBoxOpen('late')) {
      await Future<void>.delayed(Duration.zero);
    }
    await Hive.openBox<dynamic>('late');
  }

  test('a box that comes back during the close is closed too', () async {
    await Hive.openBox<dynamic>('late');
    final late = reopenWhenGone();
    await closeHiveWhenQuiet();
    await late;
    expect(Hive.isBoxOpen('late'), isFalse);
  });

  test('a lock file that is gone is no error, a box is closed', () async {
    await Hive.openBox<dynamic>('late');
    File('${folder.path}/late.lock').deleteSync();
    await closeHiveWhenQuiet();
    expect(Hive.isBoxOpen('late'), isFalse);
  });

  test('a plain close ends with an error when the lock file is gone', () {
    return expectLater(() async {
      await Hive.openBox<dynamic>('late');
      File('${folder.path}/late.lock').deleteSync();
      await Hive.close();
    }(), throwsA(isA<PathNotFoundException>()));
  });

  test('two boxes: the one without its lock file does not keep the other '
      'open', () async {
    await Hive.openBox<dynamic>('late');
    final other = await Hive.openBox<dynamic>('other');
    File('${folder.path}/late.lock').deleteSync();
    await closeHiveWhenQuiet();
    expect(other.isOpen, isFalse);
    expect(File('${folder.path}/other.lock').existsSync(), isFalse);
  });
}
