// A circumflex letter may be written as two characters, the letter and the
// separate mark U+0302. The readers of typed words read both as one.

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
/// and for each place of the result (and its end) the place in [s], for a
/// caller that cuts words out of [s].
({String text, List<int> at}) joinedCircumflex(String s) {
  final out = StringBuffer();
  final at = <int>[];
  for (var i = 0; i < s.length; i++) {
    at.add(i);
    final two = i + 1 < s.length && s[i + 1] == circumflexMark
        ? _composed[s[i]]
        : null;
    out.write(two ?? s[i]);
    if (two != null) i++;
  }
  at.add(s.length);
  return (text: out.toString(), at: at);
}
