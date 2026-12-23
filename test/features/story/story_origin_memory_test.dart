// L2-063 — the sentence memory over the personal meta of each owner's scope.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/story_origin_memory.dart';

/// Personal meta per scope in memory.
class _Meta {
  final byScope = <String, Map<String, dynamic>>{};
  int writes = 0;
  bool failNext = false;

  Map<String, dynamic> read({String? scope}) => {...?byScope[scope]};

  Future<void> write(Map<String, dynamic> data, {String? scope}) async {
    await Future<void>.delayed(Duration.zero);
    if (failNext) {
      failNext = false;
      throw StateError('disk');
    }
    writes++;
    (byScope[scope!] ??= {}).addAll(data);
  }
}

StoryOriginRef ref(String words, {EntityRef? entity}) => StoryOriginRef(
  inputId: 'in1',
  itemId: 'in1:0:0',
  kindId: 'expense',
  origin: RecordOrigin.said,
  story: 'dün $words',
  start: 4,
  end: 4 + words.length,
  entity: entity,
);

void main() {
  late _Meta meta;
  late PersonalMetaOriginStore store;

  setUp(() {
    meta = _Meta();
    store = PersonalMetaOriginStore(read: meta.read, write: meta.write);
  });

  test('the key is a personal key of the encrypted box', () {
    expect(PersonalMetaBox.keys, contains(storyOriginsKey));
    expect(PersonalMetaBox.personalKeys, contains(storyOriginsKey));
  });

  test('put, of, forget per owner; another scope reads nothing', () async {
    const ali = EntityRef(kind: EntityKind.person, id: 'p2', label: 'Ali');
    await store.put('acct:a', 'j-1', ref('85 TL', entity: ali));
    await store.put('guest', 'j-1', ref('9 TL'));
    expect(meta.byScope.keys, {'a', 'guest'});
    expect((await store.of('acct:a', 'j-1'))!.words, '85 TL');
    expect((await store.of('acct:a', 'j-1'))!.entity, ali);
    expect((await store.of('guest', 'j-1'))!.words, '9 TL');
    expect(await store.of('acct:b', 'j-1'), isNull);
    await store.forget('acct:a', 'j-1');
    expect(await store.of('acct:a', 'j-1'), isNull);
    expect(await store.of('guest', 'j-1'), isNotNull);
  });

  test(
    'two quick puts keep both; the same entry again writes nothing',
    () async {
      await Future.wait([
        store.put('acct:a', 'j-1', ref('85 TL')),
        store.put('acct:a', 'j-2', ref('12 TL')),
      ]);
      expect((meta.byScope['a']![storyOriginsKey] as Map).keys, {'j-1', 'j-2'});
      final w = meta.writes;
      await store.put('acct:a', 'j-1', ref('85 TL'));
      await store.forget('acct:a', 'j-9');
      expect(meta.writes, w);
    },
  );

  test(
    'a failed write reaches the caller and the next one still runs',
    () async {
      meta.failNext = true;
      await expectLater(
        store.put('acct:a', 'j-1', ref('85 TL')),
        throwsStateError,
      );
      await store.put('acct:a', 'j-2', ref('12 TL'));
      expect(await store.of('acct:a', 'j-1'), isNull);
      expect(await store.of('acct:a', 'j-2'), isNotNull);
    },
  );

  test('a broken entry or a foreign value is no entry', () async {
    meta.byScope['a'] = {
      storyOriginsKey: {'j-1': 'x', 'j-2': ref('5 TL').toJson()},
    };
    expect(await store.of('acct:a', 'j-1'), isNull);
    expect(await store.of('acct:a', 'j-2'), isNotNull);
    meta.byScope['a'] = {storyOriginsKey: 'not a map'};
    expect(await store.of('acct:a', 'j-2'), isNull);
  });

  test('an owner key that is none is refused', () {
    expect(() => storyScopeOf(''), throwsArgumentError);
    expect(() => storyScopeOf('acct:'), throwsArgumentError);
    expect(storyScopeOf('acct:x'), 'x');
  });
}
