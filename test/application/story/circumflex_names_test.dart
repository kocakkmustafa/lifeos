// The circumflex is optional in Turkish: "Kâğıt" and "Kağıt" are one name,
// also when the mark is written as its own character. Dotted and dotless i
// stay as each comparison had them.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/routine_reading.dart';
import 'package:lifeos/application/story/kinds/study_kind.dart';
import 'package:lifeos/application/story/kinds/task_reading.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/story/story_types.dart';

const _joined = 'Kâğıt';
const _plain = 'Kağıt';
const _marked = 'Ka\u0302ğıt';

EntityRef _thing(String label) =>
    EntityRef(kind: EntityKind.thing, id: 't1', label: label);

void main() {
  group('the shared function', () {
    test('joined and separate marks come off', () {
      expect(withoutCircumflex('Kâğıt Ka\u0302ğıt'), 'Kağıt Kağıt');
      expect(withoutCircumflex('ÂâÎîÛû'), 'AaİiUu');
      expect(withoutCircumflex('I\u0302 i\u0302 u\u0302'), 'İ i u');
    });

    test('dotted and dotless i stay different letters', () {
      expect(withoutCircumflex('ılık ilik IŞIK İş'), 'ılık ilik IŞIK İş');
    });

    test('other letters: the separate mark is read like the joined one', () {
      expect(withoutCircumflex('fe\u0302te ro\u0302le'), 'fête rôle');
    });

    test('a place in the result is a place in the words', () {
      final free = circumflexFree('a\u0302b c');
      expect(free.text, 'ab c');
      expect(free.at, [0, 2, 3, 4, 5]);
    });
  });

  test('every name key reads the three spellings as one name', () {
    for (final key in [
      assetNameKey,
      routineNameKey,
      studyNameKey,
      taskNameKey,
      trackerNameKey,
    ]) {
      expect(key(_joined), key(_plain));
      expect(key(_marked), key(_plain));
    }
  });

  group('a saved name is found in the words', () {
    for (final (label, words) in [
      (_plain, '$_joined aldım'),
      (_joined, '$_plain aldım'),
      (_plain, '$_marked aldım'),
      (_marked, '$_joined aldım'),
    ]) {
      test('$label in "$words"', () {
        final m = entityMentionIn(words, [_thing(label)])!;
        expect(words.substring(m.start, m.end), words.split(' ').first);
      });
    }

    test('a Turkish ending still counts, the place stays in the words', () {
      const words =
          'eski $_marked'
          'a baktım';
      final m = entityMentionIn(words, [_thing(_joined)])!;
      expect(words.substring(m.start, m.end), _marked);
    });
  });
}
