// A circumflex letter may be written as two characters, the letter and the
// separate mark U+0302. The readers of typed words read it in one of two ways:
// without the mark, or with both written as the joined letter.

/// The combining circumflex.
const circumflexMark = '\u0302';

const _composed = {
  'a': 'â',
  'A': 'Â',
  'i': 'î',
  'I': 'Î',
  'u': 'û',
  'U': 'Û',
  'e': 'ê',
  'E': 'Ê',
  'o': 'ô',
  'O': 'Ô',
};

/// [s] with each letter and its separate mark written as the joined letter,
/// for a reader that tells the joined letters apart.
String joinedCircumflex(String s) {
  final out = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final two = i + 1 < s.length && s[i + 1] == circumflexMark
        ? _composed[s[i]]
        : null;
    out.write(two ?? s[i]);
    if (two != null) i++;
  }
  return out.toString();
}

/// [s] without the separate mark, on any letter: the word is met as typed
/// without it, whatever letter it stands on.
String withoutCircumflexMark(String s) => s.replaceAll(circumflexMark, '');

/// [read], words taken from the joined form of [typed], with the separate mark
/// back where the person typed it.
String circumflexAsTyped(String read, String typed) {
  if (!typed.contains(circumflexMark)) return read;
  var out = read;
  for (final m in _markedWord.allMatches(typed)) {
    out = out.replaceAll(joinedCircumflex(m[0]!), m[0]!);
  }
  return out;
}

final _markedWord = RegExp(
  '[\\p{L}\\p{M}]*$circumflexMark[\\p{L}\\p{M}]*',
  unicode: true,
);
