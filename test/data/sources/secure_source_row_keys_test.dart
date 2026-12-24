// L2-151 — one random key per owner for file row ids, in the secure store.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/sources/secure_source_row_keys.dart';
import 'package:lifeos/domain/sources/source_types.dart';

class _Store implements SourceKeyStore {
  final values = <String, String>{};
  int writes = 0;
  bool dropWrites = false;
  bool readFails = false;

  @override
  Future<String?> read(String name) async {
    if (readFails) throw StateError('store locked');
    return values[name];
  }

  @override
  Future<void> write(String name, String value) async {
    writes++;
    if (!dropWrites) values[name] = value;
  }
}

void main() {
  test(
    'a key is made once per owner, kept, and the same on the next call',
    () async {
      final store = _Store();
      final keys = SecureSourceRowKeys(store: store, random: Random(1));
      final a1 = await keys.keyFor('acct:a');
      final a2 = await SecureSourceRowKeys(store: store).keyFor('acct:a');
      expect(a1, hasLength(32));
      expect(a2, a1);
      expect(store.writes, 1);
      expect(store.values.keys.single, sourceRowKeyName('acct:a'));
    },
  );

  test('two owners have two keys: the same row gives other ids', () async {
    final keys = SecureSourceRowKeys(store: _Store());
    final a = await keys.keyFor('acct:a');
    final b = await keys.keyFor('acct:b');
    expect(a, isNot(b));
    final row = [
      ['2026-12-01', 45.0],
    ];
    expect(fileRowIds(row, key: a), isNot(fileRowIds(row, key: b)));
  });

  test('two calls at once make one key', () async {
    final store = _Store();
    final keys = SecureSourceRowKeys(store: store);
    final both = await Future.wait([
      keys.keyFor('acct:a'),
      keys.keyFor('acct:a'),
    ]);
    expect(both[0], both[1]);
    expect(store.writes, 1);
  });

  test('a key the store did not keep is never used', () async {
    final store = _Store()..dropWrites = true;
    await expectLater(
      SecureSourceRowKeys(store: store).keyFor('acct:a'),
      throwsStateError,
    );
  });

  test('a damaged key counts as lost: a new one is made', () async {
    final store = _Store();
    store.values[sourceRowKeyName('acct:a')] = 'not base64 !';
    final k = await SecureSourceRowKeys(store: store).keyFor('acct:a');
    expect(k, hasLength(32));
    expect(base64.decode(store.values[sourceRowKeyName('acct:a')]!), k);
  });

  test('a read error of the store fails, and never writes a new key', () async {
    final store = _Store()..readFails = true;
    await expectLater(
      SecureSourceRowKeys(store: store).keyFor('acct:a'),
      throwsStateError,
    );
    expect(store.writes, 0);
  });

  test('no owner, no key', () async {
    await expectLater(
      SecureSourceRowKeys(store: _Store()).keyFor(''),
      throwsArgumentError,
    );
  });

  test('the key name carries no plain owner text that could collide', () {
    expect(sourceRowKeyName('acct:a'), isNot(sourceRowKeyName('acct:b')));
    expect(sourceRowKeyName('acct:a'), startsWith('lifeos_source_row_key.'));
  });

  test('erased with the account: the wipe empties the whole secure store, '
      'with no list of keys it keeps', () {
    final wipe = File(
      'lib/core/integrity/secure_wipe_service.dart',
    ).readAsStringSync();
    expect(wipe, contains('await storage.deleteAll();'));
    expect(wipe, contains('(await storage.readAll()).isNotEmpty'));
    expect(wipe, isNot(contains('lifeos_source_row_key')));
  });
}
