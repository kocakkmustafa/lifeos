// The separate circumflex mark never takes a crisis phrase away: every phrase,
// composed or decomposed, with the mark after any or every letter, is met
// wherever the comparison without the mark reading met it.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/safety/crisis_signal.dart';

const _mark = '\u0302';

/// The comparison that reads no separate mark: what it meets is never lost.
bool _plainlyMet(String text) {
  const map = {
    'ı': 'i',
    'ş': 's',
    'ğ': 'g',
    'ü': 'u',
    'ö': 'o',
    'ç': 'c',
    'â': 'a',
    'î': 'i',
    'û': 'u',
  };
  final low = text
      .replaceAll('İ', 'i')
      .replaceAll('I', 'i')
      .toLowerCase()
      .replaceAll('\u0307', '');
  final t = [for (final c in low.split('')) map[c] ?? c].join().trim();
  return t.isNotEmpty && kCrisisPhrases.any(t.contains);
}

const _parts = {
  'ı': 'ı',
  'ş': 's\u0327',
  'ğ': 'g\u0306',
  'ü': 'u\u0308',
  'ö': 'o\u0308',
  'ç': 'c\u0327',
  'à': 'a\u0300',
  'í': 'i\u0301',
  'ó': 'o\u0301',
  'ć': 'c\u0301',
  'ę': 'e\u0328',
  'أ': 'ا\u0654',
};

/// [s] with its letters and its Korean syllables taken apart.
String _decomposed(String s) {
  final out = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    if (r >= 0xAC00 && r <= 0xD7A3) {
      final i = r - 0xAC00;
      out
        ..writeCharCode(0x1100 + i ~/ 588)
        ..writeCharCode(0x1161 + i % 588 ~/ 28);
      if (i % 28 != 0) out.writeCharCode(0x11A7 + i % 28);
    } else {
      out.write(_parts[c] ?? c);
    }
  }
  return out.toString();
}

/// [s] as it is, with the mark after each place, and after every place.
Iterable<String> _marked(String s) sync* {
  yield s;
  for (var i = 1; i <= s.length; i++) {
    yield s.substring(0, i) + _mark + s.substring(i);
  }
  yield [for (final c in s.split('')) '$c$_mark'].join();
}

void main() {
  test('nothing that was met is lost', () {
    final lost = <String>[];
    for (final phrase in kCrisisPhrases) {
      for (final written in [phrase, _decomposed(phrase)]) {
        for (final said in [written, written.toUpperCase()]) {
          for (final text in _marked(said)) {
            if (_plainlyMet(text) && !looksLikeCrisis(text)) lost.add(text);
          }
        }
      }
    }
    expect(lost, isEmpty);
  });

  test('a phrase is met with the mark on each of its letters', () {
    for (final phrase in kCrisisPhrases) {
      for (final text in _marked(phrase)) {
        expect(looksLikeCrisis(text), isTrue, reason: text);
      }
    }
  });
}
