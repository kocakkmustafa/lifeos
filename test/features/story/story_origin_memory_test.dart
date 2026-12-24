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
  bool open = true;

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

StoryOriginRef ref(String words, {EntityRef? entity, String? record}) =>
    StoryOriginRef(
      inputId: 'in-$words',
      itemId: 'in1:0:0',
      kindId: 'expense',
      origin: RecordOrigin.said,
      story: 'dün $words',
      start: 4,
      end: 4 + words.length,
      entity: entity,
      recordId: record,
    );

void main() {
  late _Meta meta;
  late PersonalMetaOriginStore store;

  setUp(() {
    meta = _Meta();
    store = PersonalMetaOriginStore(
      read: meta.read,
      write: meta.write,
      isOpen: () => meta.open,
    );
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
      expect((meta.byScope['a']![storyOriginsKey] as Map).keys, {
        's:in-85 TL',
        's:in-12 TL',
        'r:j-1',
        'r:j-2',
      });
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
      storyOriginsKey: {
        's:in-5 TL': 'dün 5 TL',
        's:in9': 3,
        'r:j-1': 'x',
        'r:j-2': ref('5 TL').toJson()..remove('story'),
        'r:j-3': {...ref('5 TL').toJson()..remove('story'), 'input': 'in9'},
        'r:j-4': {...ref('5 TL').toJson()..remove('story'), 'input': 'in7'},
        'j-5': ref('5 TL').toJson(),
      },
    };
    expect(await store.of('acct:a', 'j-1'), isNull);
    expect(await store.of('acct:a', 'j-2'), isNotNull);
    expect(await store.of('acct:a', 'j-3'), isNull);
    expect(await store.of('acct:a', 'j-4'), isNull);
    expect(await store.of('acct:a', 'j-5'), isNull);
    meta.byScope['a'] = {
      storyOriginsKey: {'s:x': 1, 'r:j-2': 'y'},
    };
    expect(await store.of('acct:a', 'j-2'), isNull);
    meta.byScope['a'] = {storyOriginsKey: 'not a map'};
    expect(await store.of('acct:a', 'j-2'), isNull);
  });

  test('an owner key that is none is refused', () {
    expect(() => storyScopeOf(''), throwsArgumentError);
    expect(() => storyScopeOf('acct:'), throwsArgumentError);
    expect(storyScopeOf('acct:x'), 'x');
  });

  test(
    'a story goes with its last entry; forgetRecord finds the record',
    () async {
      await store.put('acct:a', 'j-1', ref('85 TL', record: 'expense:k1'));
      await store.put('acct:a', 'j-2', ref('12 TL', record: 'expense:k2'));
      await store.forgetRecord('acct:a', 'expense:k1');
      expect(await store.of('acct:a', 'j-1'), isNull);
      expect((await store.of('acct:a', 'j-2'))!.recordId, 'expense:k2');
      final w = meta.writes;
      await store.forgetRecord('acct:a', 'expense:none');
      expect(meta.writes, w);
      await store.forget('acct:a', 'j-2');
      expect(meta.byScope['a']![storyOriginsKey], isEmpty);
    },
  );

  test('a closed box: no change runs, the entries stay', () async {
    await store.put('acct:a', 'j-1', ref('85 TL'));
    meta.open = false;
    await expectLater(
      store.put('acct:a', 'j-2', ref('9 TL')),
      throwsStateError,
    );
    await expectLater(store.forget('acct:a', 'j-1'), throwsStateError);
    meta.open = true;
    expect(await store.of('acct:a', 'j-1'), isNotNull);
    expect(await store.of('acct:a', 'j-2'), isNull);
  });

  test('two records of one story keep the story once', () async {
    const story = 'dün 85 TL kahve, 12 TL simit';
    StoryOriginRef part(int start, int end) => StoryOriginRef(
      inputId: 'in1',
      itemId: 'in1:0:$start',
      kindId: 'expense',
      origin: RecordOrigin.said,
      story: story,
      start: start,
      end: end,
    );
    await store.put('acct:a', 'j-1', part(4, 9));
    await store.put('acct:a', 'j-2', part(17, 22));
    final raw = meta.byScope['a']![storyOriginsKey] as Map;
    expect(raw['s:in1'], story);
    expect(raw.keys.where((k) => '$k'.startsWith('s:')), hasLength(1));
    expect(raw.values.any((r) => r is Map && r.containsKey('story')), isFalse);
    expect((await store.of('acct:a', 'j-2'))!.words, '12 TL');
    await store.forget('acct:a', 'j-1');
    expect((await store.of('acct:a', 'j-2'))!.story, story);
  });

  test('a guest claimed by an account: a join of both values keeps every '
      'entry of both', () async {
    await store.put('guest', 'j-1', ref('85 TL'));
    await store.put('acct:a', 'j-2', ref('12 TL'));
    // The box joins two owners' values key by key (OwnedJoin.values).
    meta.byScope['a'] = {
      storyOriginsKey: {
        ...meta.byScope['guest']![storyOriginsKey] as Map,
        ...meta.byScope['a']![storyOriginsKey] as Map,
      },
    };
    expect((await store.of('acct:a', 'j-1'))!.words, '85 TL');
    expect((await store.of('acct:a', 'j-2'))!.words, '12 TL');
  });

  test('a record without words never empties the story of its input', () async {
    await store.put('acct:a', 'j-1', ref('85 TL'));
    const source = StoryOriginRef(
      inputId: 'in-85 TL',
      itemId: 'src:health:1',
      kindId: 'measure',
      origin: RecordOrigin.fromSource,
      story: '',
      start: 0,
      end: 0,
    );
    await store.put('acct:a', 'j-2', source);
    expect((await store.of('acct:a', 'j-1'))!.words, '85 TL');
    expect((await store.of('acct:a', 'j-2'))!.words, '');
    final w = meta.writes;
    await store.put('acct:a', 'j-2', source);
    expect(meta.writes, w);
    await store.put('acct:b', 'j-3', source);
    expect((await store.of('acct:b', 'j-3'))!.story, '');
  });
}
