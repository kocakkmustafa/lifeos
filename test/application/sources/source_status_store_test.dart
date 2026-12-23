// L2-151 — status rows in the personal meta of each owner's scope.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/domain/sources/source_types.dart';

void main() {
  final boxes = <String, Map<String, dynamic>>{};
  var fail = false;
  final store = PersonalMetaSourceStatusStore(
    read: ({String? scope}) => Map.of(boxes[scope] ?? const {}),
    write: (data, {String? scope}) async {
      if (fail) throw StateError('no data key');
      (boxes[scope!] ??= {}).addAll(data);
    },
  );
  setUp(() {
    boxes.clear();
    fail = false;
  });

  SourceStatus st(String id, int n) =>
      SourceStatus(sourceId: id, state: SourceState.ok, newCount: n);

  test('per owner scope; two sources of one owner kept side by side', () async {
    await Future.wait([
      store.put('acct:a', st('healthkit', 1)),
      store.put('acct:a', st('file:daylio', 2)),
      store.put('guest', st('healthkit', 3)),
    ]);
    expect((await store.get('acct:a', 'healthkit'))!.newCount, 1);
    expect((await store.get('acct:a', 'file:daylio'))!.newCount, 2);
    expect((await store.get('guest', 'healthkit'))!.newCount, 3);
    expect(await store.get('acct:b', 'healthkit'), isNull);
    expect(boxes.keys.toSet(), {'a', 'guest'});
    expect(boxes['a']!.keys, [sourceStatusKey]);
  });

  test('two updates at once of one row: each sees the other (one step '
      'each, a slow write in between)', () async {
    final slowBoxes = <String, Map<String, dynamic>>{};
    final slow = PersonalMetaSourceStatusStore(
      read: ({String? scope}) => Map.of(slowBoxes[scope] ?? const {}),
      write: (data, {String? scope}) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        (slowBoxes[scope!] ??= {}).addAll(data);
      },
    );
    SourceStatus add(SourceStatus? now, String k) => SourceStatus(
      sourceId: 'healthkit',
      state: SourceState.ok,
      kept: {...?now?.kept, k: 'v'},
    );
    await Future.wait([
      slow.update('acct:a', 'healthkit', (now) => add(now, 'x')),
      slow.update('acct:a', 'healthkit', (now) => add(now, 'y')),
    ]);
    expect((await slow.get('acct:a', 'healthkit'))!.kept.keys.toSet(), {
      'x',
      'y',
    });
  });

  test('forget removes only that source of that owner', () async {
    await store.put('acct:a', st('healthkit', 1));
    await store.put('acct:a', st('file:loop', 2));
    await store.forget('acct:a', 'healthkit');
    expect(await store.get('acct:a', 'healthkit'), isNull);
    expect(await store.get('acct:a', 'file:loop'), isNotNull);
  });

  test('a failed write fails its call and does not block the next', () async {
    fail = true;
    await expectLater(
      store.put('acct:a', st('healthkit', 1)),
      throwsStateError,
    );
    fail = false;
    await store.put('acct:a', st('healthkit', 2));
    expect((await store.get('acct:a', 'healthkit'))!.newCount, 2);
  });

  test(
    'a row this version cannot read is no row; no owner key, no scope',
    () async {
      boxes['a'] = {
        sourceStatusKey: {
          'healthkit': 'junk',
          'x': {'state': 'nope'},
        },
      };
      expect(await store.get('acct:a', 'healthkit'), isNull);
      expect(await store.get('acct:a', 'x'), isNull);
      expect(() => scopeOfSourceOwner(''), throwsArgumentError);
      expect(() => scopeOfSourceOwner('acct:'), throwsArgumentError);
    },
  );
}
