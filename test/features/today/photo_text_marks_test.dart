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
