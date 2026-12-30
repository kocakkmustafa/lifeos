// The circumflex is optional in Turkish ("Kâğıt" is "Kağıt"). Story and
// memory compare names and words through this one function; only the
// comparison reads them so, what is saved stays as written.

/// The combining circumflex, when a letter is written as two characters.
const _mark = '\u0302';

const _joined = {'â': 'a', 'Â': 'A', 'î': 'i', 'Î': 'İ', 'û': 'u', 'Û': 'U'};

/// A letter followed by [_mark], read as the joined letter is read here. A
/// capital I with it is the dotted İ, as Î is.
const _marked = {
  'a': 'a',
  'A': 'A',
  'i': 'i',
  'I': 'İ',
  'u': 'u',
  'U': 'U',
  'e': 'ê',
  'E': 'Ê',
  'o': 'ô',
  'O': 'Ô',
};

/// [s] without its circumflexes, and for each place of the result (and its
/// end) the place in [s], for a caller that cuts words out of [s].
({String text, List<int> at}) circumflexFree(String s) {
  final out = StringBuffer();
  final at = <int>[];
  for (var i = 0; i < s.length; i++) {
    at.add(i);
    final two = i + 1 < s.length && s[i + 1] == _mark ? _marked[s[i]] : null;
    if (two != null) {
      out.write(two);
      i++;
    } else {
      out.write(_joined[s[i]] ?? s[i]);
    }
  }
  at.add(s.length);
  return (text: out.toString(), at: at);
}

/// [s] as compared: without its circumflexes.
String withoutCircumflex(String s) => circumflexFree(s).text;
