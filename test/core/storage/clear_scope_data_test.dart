// lifeos-02: per-scope Hive purge removes exactly one scope's keys and its
// app-meta slice; other scopes, unscoped rows and device-wide meta remain.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lifeos_scope_purge_');
    await HiveService.initForTesting(
      root.path,
      cipher: HiveAesCipher(List<int>.generate(32, (i) => 255 - i)),
    );
    for (final scope in ['scope-a', 'scope-b', null]) {
      ScopeService.setCurrentUserId(scope);
      await HiveService.writeTracker('tracker-${scope ?? 'guest'}', {
        'id': 'tracker-${scope ?? 'guest'}',
        'title': 'synthetic',
      });
    }
    await Hive.box<Map>('lifeos_categories').put('unscoped-legacy', {'v': 1});
    await HiveService.writeAppMeta({
      'deviceId': 'synthetic-device',
      'scopes': {
        'scope-a': {'locale': 'tr'},
        'scope-b': {'locale': 'de'},
      },
    });
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    await root.delete(recursive: true);
  });

  test('clears only the target scope and its meta slice', () async {
    final deleted = await HiveService.clearScopeData('scope-a');
    expect(deleted, 2, reason: 'one tracker key + one meta slice');
    ScopeService.setCurrentUserId('scope-a');
    expect(HiveService.readTrackers(), isEmpty);
    ScopeService.setCurrentUserId('scope-b');
    expect(HiveService.readTrackers().map((t) => t['id']), ['tracker-scope-b']);
    ScopeService.setCurrentUserId(null);
    expect(HiveService.readTrackers().map((t) => t['id']), ['tracker-guest']);
    expect(Hive.box<Map>('lifeos_categories').get('unscoped-legacy'), {'v': 1});
    final meta = HiveService.readAppMeta()!;
    expect(meta['deviceId'], 'synthetic-device');
    expect((meta['scopes'] as Map).keys, ['scope-b']);
    // Idempotent: a retry of an already-erased scope finds nothing.
    expect(await HiveService.clearScopeData('scope-a'), 0);
  });
}
