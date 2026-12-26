/// L2-105 — letters of every language of the app in the form the search
/// compares, on top of [searchFold] (which stays the shared rule with Rust):
/// the index and the question go through the same functions, and the text
/// shown to the person is never touched.
///
/// Dart only: an index built by Rust would need the same step before it.
library;

import 'package:lifeos/core/search/search_fold.dart';

const Map<String, String> _latin = {
  'a': 'àáâãåāăą',
  'ae': 'æä',
  'c': 'ćĉċč',
  'd': 'ďđð',
  'e': 'èéêëēĕėęě',
  'g': 'ĝġģ',
  'h': 'ĥħ',
  'i': 'ìíïĩīĭį',
  'j': 'ĵ',
  'k': 'ķ',
  'l': 'ĺļľŀł',
  'n': 'ñńņňŉ',
  'o': 'òóôõøōŏő',
  'oe': 'œ',
  'r': 'ŕŗř',
  's': 'śŝšș',
  'ss': 'ß',
  't': 'ţťŧț',
  'u': 'ùúũūŭůűų',
  'w': 'ŵ',
  'y': 'ýÿŷ',
  'z': 'źżž',
};

/// `ä` falls to `a` as `ö` and `ü` fall to `o` and `u` (the shared rule).
final Map<int, String> _plain = {
  for (final MapEntry(:key, :value) in _latin.entries)
    for (final rune in value.runes) rune: key,
  0xE4: 'a',
  // Arabic: the forms of alef, alef maksura and taa marbuta are typed one
  // for the other.
  0x0622: 'ا',
  0x0623: 'ا',
  0x0625: 'ا',
  0x0671: 'ا',
  0x0649: 'ي',
  0x0629: 'ه',
  0x0624: 'و',
  0x0626: 'ي',
  // Hindi: a letter with its dot below in one code.
  0x0929: 'न',
  0x0931: 'र',
  0x0934: 'ळ',
  0x0958: 'क',
  0x0959: 'ख',
  0x095A: 'ग',
  0x095B: 'ज',
  0x095C: 'ड',
  0x095D: 'ढ',
  0x095E: 'फ',
  0x095F: 'य',
};

/// Signs that are left out: Arabic vowel marks and the stretching line, the
/// dot below a Hindi letter, joiners.
bool _dropped(int r) =>
    (r >= 0x064B && r <= 0x065F) ||
    r == 0x0670 ||
    r == 0x0640 ||
    r == 0x093C ||
    r == 0x200C ||
    r == 0x200D;

/// The vowel signs of Hindi are marks, and the tokenizer of the index cuts
/// a word at a mark ("पानी" became "प" and "न"). Each is written as a letter
/// no text of the app uses (Yi syllables), so a word stays one word.
bool _hindiSign(int r) =>
    (r >= 0x0900 && r <= 0x0903) ||
    r == 0x093A ||
    r == 0x093B ||
    (r >= 0x093E && r <= 0x094F) ||
    (r >= 0x0955 && r <= 0x0957) ||
    r == 0x0962 ||
    r == 0x0963;

/// [input] folded, without accents, in one form per letter. Kana stay as
/// they are written ([indexLetters] joins them).
String plainLetters(String input) {
  final wide = StringBuffer();
  for (final r in input.runes) {
    // Full-width letters, digits and signs; the full-width space.
    if (r >= 0xFF01 && r <= 0xFF5E) {
      wide.writeCharCode(r - 0xFEE0);
    } else if (r == 0x3000) {
      wide.write(' ');
    } else {
      wide.writeCharCode(r);
    }
  }
  final out = StringBuffer();
  for (final r in searchFold(wide.toString()).runes) {
    if (_dropped(r)) continue;
    if (_plain[r] case final String p) {
      out.write(p);
    } else if (_hindiSign(r)) {
      // Candrabindu and anusvara are typed one for the other.
      out.writeCharCode(0xA000 + (r == 0x0901 ? 0x0902 : r) - 0x0900);
    } else if (r >= 0x0660 && r <= 0x0669) {
      out.writeCharCode(0x30 + r - 0x0660);
    } else if (r >= 0x0966 && r <= 0x096F) {
      out.writeCharCode(0x30 + r - 0x0966);
    } else {
      out.writeCharCode(r);
    }
  }
  return out.toString();
}

bool isHan(int r) =>
    (r >= 0x4E00 && r <= 0x9FFF) ||
    (r >= 0x3400 && r <= 0x4DBF) ||
    (r >= 0xF900 && r <= 0xFAFF) ||
    (r >= 0x20000 && r <= 0x3FFFF) ||
    r == 0x3005;

bool isHiragana(int r) => r >= 0x3041 && r <= 0x309F;
bool isKatakana(int r) => r >= 0x30A1 && r <= 0x30FF;
bool isHangul(int r) => r >= 0xAC00 && r <= 0xD7A3;

/// Scripts written without spaces between the words.
bool isUnspaced(int r) => isHan(r) || isHiragana(r) || isKatakana(r);

int _hiraganaOf(int r) => r >= 0x30A1 && r <= 0x30F6 ? r - 0x60 : r;

/// Runs of [text] that are unspaced writing, or not.
List<(String, bool)> scriptRuns(String text) {
  final out = <(String, bool)>[];
  final run = StringBuffer();
  bool? unspaced;
  for (final r in text.runes) {
    final is_ = isUnspaced(r);
    if (unspaced != null && is_ != unspaced) {
      out.add((run.toString(), unspaced));
      run.clear();
    }
    unspaced = is_;
    run.writeCharCode(r);
  }
  if (unspaced != null) out.add((run.toString(), unspaced));
  return out;
}

/// The pairs of neighbours of an unspaced run ("航空券" gives "航空", "空券");
/// with [last] the last character alone too, so that every character begins
/// one piece of the index. Katakana and hiragana are one.
List<String> unspacedPieces(String run, {bool last = false}) {
  final r = [for (final rune in run.runes) _hiraganaOf(rune)];
  return [
    for (var i = 0; i + 1 < r.length; i++)
      String.fromCharCodes([r[i], r[i + 1]]),
    if (r.isNotEmpty && (last || r.length == 1)) String.fromCharCode(r.last),
  ];
}

String _pieces(String text, {required bool last}) => [
  for (final (run, unspaced) in scriptRuns(plainLetters(text)))
    unspaced ? unspacedPieces(run, last: last).join(' ') : run,
].join(' ');

/// The words of a question as the index holds them.
String queryLetters(String text) => _pieces(text, last: false);

/// The words of a document as the index holds them: an Arabic word with the
/// article (and what is written onto it) is there without it too.
String indexLetters(String text) {
  final whole = _pieces(text, last: true);
  final bare = [for (final t in searchTokens(whole)) ?withoutArticle(t)];
  return bare.isEmpty ? whole : '$whole ${bare.join(' ')}';
}

final RegExp _article = RegExp(
  '^(?:[وف]?[بك]?ال|'
  '[وف]?لل)([ء-ي]{3,})\$',
);

/// The Arabic [token] without its article, or null when it carries none.
String? withoutArticle(String token) => _article.firstMatch(token)?.group(1);
