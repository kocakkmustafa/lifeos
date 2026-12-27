// L2-094 — only the words a photo gave, corrected or not, are the photo's.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/today/domain/photo_text_marks.dart';

void main() {
  PhotoTextMarks photo(String text, {String before = ''}) => PhotoTextMarks()
    ..edited('$before$text')
    ..addedAtEnd(text.length);

  /// [words] typed letter by letter into [text] at [at].
  void type(PhotoTextMarks m, String text, int at, String words) {
    for (var i = 1; i <= words.length; i++) {
      m.edited(text.replaceRange(at, at, words.substring(0, i)));
    }
  }

  test('typed letter by letter before and after it stays out', () {
    const text = 'Lake concert';
    final front = photo(text);
    type(front, text, 0, 'My 3 days ');
    expect(front.text, text);
    final end = photo(text);
    type(end, text, text.length, ' was my idea');
    expect(end.text, text);
  });

  /// A field with [text] of a photo, edited as a keyboard does it: what is
  /// selected goes, [typed] stands there, the caret behind it.
  (PhotoTextMarks, void Function(int, int, String)) fieldOf(String text) {
    final m = photo(text);
    var now = text;
    return (
      m,
      (from, to, typed) {
        m.edited(now, selected: (from, to));
        now = now.replaceRange(from, to, typed);
        final caret = from + typed.length;
        m.edited(now, selected: (caret, caret));
      },
    );
  }

  test('typed in front with the letter the photo text begins with', () {
    for (final whole in [true, false]) {
      final (m, put) = fieldOf('Spent 35');
      const own = 'Sunny day ';
      if (whole) {
        put(0, 0, own);
      } else {
        for (var i = 0; i < own.length; i++) {
          put(i, i, own[i]);
        }
      }
      expect(m.text, 'Spent 35');
    }
    // A letter doubled in front and taken back by the back key.
    final m = photo('Spent 35')
      ..edited('Spent 35', selected: (0, 0))
      ..edited('SSpent 35', selected: (1, 1))
      ..edited('Spent 35', selected: (0, 0))
      ..edited(' Spent 35', selected: (1, 1));
    expect(m.text, 'Spent 35');
  });

  test('pasted over all of it: none of it is left, also with the same '
      'letters', () {
    for (final (was, own) in [
      ('Meeting at school', 'My private talk at school'),
      ('The lake', 'The doctor called'),
    ]) {
      final (m, put) = fieldOf(was);
      put(0, was.length, own);
      expect(m.text, isNull, reason: own);
    }
  });

  test('taken back letter by letter and typed anew', () {
    final m = photo('Süt')
      ..edited('Süt', selected: (3, 3))
      ..edited('Sü', selected: (2, 2))
      ..edited('S', selected: (1, 1))
      ..edited('Su', selected: (2, 2))
      ..edited('Sut', selected: (3, 3));
    expect(m.text, 'Sut');
    final (n, put) = fieldOf('spent 35O USD');
    put(8, 9, '0');
    expect(n.text, 'spent 350 USD');
  });

  test('a short text corrected stays', () {
    expect((photo('5 km')..edited('6 km')).text, '6 km');
    expect((photo('Süt')..edited('Sut')).text, 'Sut');
  });

  test('a second photo after the first was cut is not taken twice', () {
    final m = photo('abc def')
      ..edited('abc ')
      ..edited('abc\nsecond')
      ..addedAtEnd('second'.length);
    expect(m.text, 'abc\nsecond');
    m.edited('abcxsecond');
    expect(m.text!.replaceAll('\n', ''), 'abcxsecond');
  });

  test('typed words alone are none', () {
    expect((PhotoTextMarks()..edited('my own words')).text, isNull);
  });

  test('words typed before and after the photo text stay out', () {
    final m = photo('Lake concert', before: 'my day\n');
    expect(m.text, 'Lake concert');
    m.edited('my good day\nLake concert');
    m.edited('my good day\nLake concert was nice');
    expect(m.text, 'Lake concert');
  });

  test('a correction inside belongs to it', () {
    final m = photo('spent 35O USD today', before: 'x ');
    m.edited('x spent 350 USD today');
    expect(m.text, 'spent 350 USD today');
  });

  test('a figure made whole at the end or at the front belongs to it', () {
    final m = photo('spent 35', before: 'x ');
    m.edited('x spent 350');
    expect(m.text, 'spent 350');
    m.edited('x spent 350 ');
    m.edited('x spent 350 a');
    expect(m.text, 'spent 350');
    final front = photo('50 USD');
    front.edited('350 USD');
    expect(front.text, '350 USD');
  });

  test('its first and its last words cut off', () {
    final m = photo('Lake concert today');
    m.edited('concert today');
    expect(m.text, 'concert today');
    m.edited('concert');
    expect(m.text, 'concert');
  });

  test('taken out beside typed words: what was typed is no photo text', () {
    final m = photo('Lake concert', before: 'a private thought\n');
    m.edited('a private thought');
    expect(m.text, isNull);
    m.edited('a private thought, longer');
    expect(m.text, isNull);
  });

  test('typed over in one go, also with a letter in common', () {
    final m = photo('Lake concert');
    m.edited('L');
    m.edited('Long private thought');
    expect(m.text, isNull);
  });

  test('taken away letter by letter', () {
    const text = 'Lake concert';
    final m = photo(text);
    for (var i = text.length - 1; i > 0; i--) {
      m.edited(text.substring(0, i));
    }
    m.edited('Lovely day of mine');
    expect(m.text, isNull);
  });

  test('two photos, typed words between them', () {
    final m = photo('first photo')
      ..edited('first photo\nmine')
      ..edited('first photo\nmine\nsecond photo')
      ..addedAtEnd('second photo'.length);
    expect(m.text, 'first photo\nsecond photo');
    m.edited('mine\nsecond photo');
    expect(m.text, 'second photo');
    m.edited('');
    expect(m.text, isNull);
  });
}
