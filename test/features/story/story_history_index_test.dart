// L2-080 — the history reads the entries the origin store kept, per scope,
// and gives them back unchanged (so a restart lists the same records).
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/features/story/story_history_index.dart';
import 'package:lifeos/features/story/story_origin_memory.dart';

void main() {
  final boxes = <String, Map<String, dynamic>>{};
  Map<String, dynamic> read({String? scope}) => {...?boxes[scope]};
  Future<void> write(Map<String, dynamic> data, {String? scope}) async =>
      (boxes[scope!] ??= {}).addAll(data);

  const ref = StoryOriginRef(
    inputId: 'in1',
    itemId: 'in1:0:4',
    kindId: 'measure',
    origin: RecordOrigin.said,
    story: 'dün 2 litre su içtim',
    start: 4,
    end: 11,
    recordId: 'measure:story:in1:in1:0:4:1',
  );

  setUp(boxes.clear);

  test(
    'lists what the origin store kept, only in the owner\'s scope',
    () async {
      final store = PersonalMetaOriginStore(
        read: read,
        write: write,
        isOpen: () => true,
      );
      await store.put('acct:a', 'j-1', ref);
      await store.put('acct:a', 'j-edit', ref);
      final index = PersonalMetaHistoryIndex(read: read);

      final a = await index.entriesOf('acct:a');
      expect(a.keys, unorderedEquals(['j-1', 'j-edit']));
      expect(a['j-1'], ref);
      expect(await index.entriesOf('acct:b'), isEmpty);
      expect(await index.entriesOf('guest'), isEmpty);
    },
  );

  test('broken or foreign values are passed over', () async {
    boxes['a'] = {
      storyOriginsKey: {
        's:in1': 'dün 2 litre su içtim',
        'r:j-ok': {...ref.toJson()..remove('story')},
        'r:j-nostory': {...ref.toJson()..remove('story'), 'input': 'gone'},
        'r:j-bad': {'input': 'in1'},
        'r:j-notmap': 'x',
        'other': 1,
      },
    };
    final index = PersonalMetaHistoryIndex(read: read);
    expect((await index.entriesOf('acct:a')).keys, ['j-ok']);
    boxes['a'] = {storyOriginsKey: 'not a map'};
    expect(await index.entriesOf('acct:a'), isEmpty);
  });
}
