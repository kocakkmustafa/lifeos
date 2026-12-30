// The circumflex is optional in Turkish ("Kâğıt" is "Kağıt"). Story and
// memory compare names and words through this one function; only the
// comparison reads them so, what is saved stays as written.

/// The combining circumflex, when a letter is written as two characters.
const _mark = '\u0302';

const _joined = {'â': 'a', 'Â': 'A', 'î': 'i', 'Î': 'İ', 'û': 'u', 'Û': 'U'};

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

/// [s] as it is spelled: a letter with the separate mark written as the
/// joined one, case (İ and I as i) and extra spaces aside. The circumflex and
/// the dotless ı stay.
String spelledKey(String s) => _joinedMarks(
  s,
).replaceAll('İ', 'i').toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');

String _joinedMarks(String s) {
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final two = i + 1 < s.length && s[i + 1] == _mark ? _composed[s[i]] : null;
    b.write(two ?? s[i]);
    if (two != null) i++;
  }
  return b.toString();
}

/// How near [written] is to the spelling of [name], for two texts that
/// compare equal: 0 as spelled, 1 with the same circumflexes but another
/// form of the letter i, 2 otherwise. A capital I is the capital of ı and of
/// i, so "IŞIL" is as near to "Işıl" as to "İşil".
int spellingRank(String written, String name) {
  String open(String s) =>
      spelledKey(_joinedMarks(s).replaceAll('I', _capitalI));
  final a = open(written), b = open(name);
  if (a.length != b.length) return 2;
  var rank = 0;
  for (var i = 0; i < a.length; i++) {
    if (a[i] == b[i]) continue;
    if (!_anyI.contains(a[i]) || !_anyI.contains(b[i])) return 2;
    if (a[i] != _capitalI && b[i] != _capitalI) rank = 1;
  }
  return rank;
}

const _capitalI = '\uE003';
const _anyI = 'iı$_capitalI';

/// Which of [places] in [words] (start, end) names [name]: the one spelled
/// nearest to it, the earliest of equals; null when none does. A place that
/// is another word ([isOtherWord]) or that one of [others] is spelled nearer
/// to does not name it.
(int, int)? placeNaming(
  String words,
  String name,
  Iterable<(int, int)> places, {
  Iterable<String> others = const [],
}) {
  (int, int)? best;
  var bestRank = 3;
  for (final at in places) {
    final written = words.substring(at.$1, at.$2);
    if (isOtherWord(written, name)) continue;
    final rank = spellingRank(written, name);
    if (rank >= bestRank) continue;
    if (others.any((o) => spellingRank(written, o) < rank)) continue;
    best = at;
    bestRank = rank;
  }
  return best;
}

/// Of [all], the ones [key] reads as [name], and of those only the ones
/// spelled nearest to it ([spellingRank]): two saved names that differ by a
/// mark or a dot are each met by their own spelling.
List<T> namedBy<T>(
  Iterable<T> all,
  String name, {
  required String Function(T) nameOf,
  required String Function(String) key,
}) {
  final wanted = key(name);
  var hits = <T>[], nearest = 3;
  for (final t in all) {
    if (key(nameOf(t)) != wanted) continue;
    final rank = spellingRank(name, nameOf(t));
    if (rank < nearest) (hits, nearest) = ([], rank);
    if (rank == nearest) hits.add(t);
  }
  return hits;
}

/// Whether a record now called [was] may not be renamed [name] beside the
/// records called [others]: one of them already has the new name, as [key]
/// reads it with the circumflex kept, or as it is spelled. A name that differs
/// from another only by the circumflex is free.
bool renameMeets(
  String name,
  String was,
  Iterable<String> others,
  String Function(String) key,
) {
  String keeping(String s) => key(_held(s));
  return [keeping, spelledKey].any(
    (same) =>
        same(name) != same(was) && others.any((o) => same(o) == same(name)),
  );
}

/// [s] spelled, with its circumflex letters as characters [withoutCircumflex]
/// and the name keys leave alone.
String _held(String s) => spelledKey(
  s,
).replaceAll('â', '\uE000').replaceAll('î', '\uE001').replaceAll('û', '\uE002');

/// Whether [written], a word of a sentence, is another word than [name]
/// though both compare equal: "hâlâ" (still) is not someone called Hala.
bool isOtherWord(String written, String name) =>
    spelledKey(written) == 'hâlâ' && spelledKey(name) != 'hâlâ';
