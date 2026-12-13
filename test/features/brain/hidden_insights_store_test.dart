// Tests for the persistent "wrong · hide" store (v2 L1.7).
//
// The honesty-critical assertion: hiding a correlation the user marked WRONG
// is a REAL, persistent action — the key survives a box reopen (session
// boundary), so a rejected pattern does not silently come back.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import '../../helpers/test_box_cipher.dart';

import 'package:lifeos/features/brain/data/hidden_insights_store.dart';

void main() {
  late Directory dir;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('hidden_insights_test');
    Hive.init(dir.path);
    useTestBoxCipher();
  });
  tearDown(() async {
    clearTestBoxCipher();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test(
    'persisted keys survive a box close/reopen (session boundary)',
    () async {
      await persistHiddenInsightKey('sleep__mood');
      await persistHiddenInsightKey('steps__energy');

      // Simulate an app restart: close everything, re-init on the same path.
      await Hive.close();
      Hive.init(dir.path);

      final keys = await loadHiddenInsightKeys();
      expect(keys, containsAll(<String>{'sleep__mood', 'steps__energy'}));
    },
  );

  test('persist is idempotent — double-hide stores one key', () async {
    await persistHiddenInsightKey('sleep__mood');
    await persistHiddenInsightKey('sleep__mood');
    final keys = await loadHiddenInsightKeys();
    expect(keys, <String>{'sleep__mood'});
  });

  test('load on a fresh install returns empty, never throws', () async {
    final keys = await loadHiddenInsightKeys();
    expect(keys, isEmpty);
  });
}
