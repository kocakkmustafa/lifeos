/// Turkish-aware search folding, the Dart side of `rust/crate/src/search/fold.rs`.
///
/// Indexed text and query text go through the same function. Both sides pass
/// the shared vectors in `test/fixtures/search/vectors.json`.
///
/// Rule: `İ I ı i` all become `i`; `ş ç ğ ü ö â î û` (and capitals) fall to
/// their ASCII letter; combining marks (U+0300..U+036F) are dropped; every
/// other character is lower-cased on its own.
library;

/// Raise together with `SEARCH_FOLD_VERSION` in Rust when the rule changes.
const int kSearchFoldVersion = 1;

const Map<String, String> _turkish = {
  'İ': 'i',
  'I': 'i',
  'ı': 'i',
  'i': 'i',
  'Ş': 's',
  'ş': 's',
  'Ç': 'c',
  'ç': 'c',
  'Ğ': 'g',
  'ğ': 'g',
  'Ü': 'u',
  'ü': 'u',
  'Û': 'u',
  'û': 'u',
  'Ö': 'o',
  'ö': 'o',
  'Â': 'a',
  'â': 'a',
  'Î': 'i',
  'î': 'i',
};

/// Folded text for search.
String searchFold(String input) {
  final out = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x0300 && rune <= 0x036F) continue;
    final c = String.fromCharCode(rune);
    out.write(_turkish[c] ?? _lowerOne(c));
  }
  return out.toString();
}

/// Rust lower-cases a capital sigma to `σ` also at the end of a word, and
/// `ẞ` to `ß`; Dart's `toLowerCase` agrees for single characters, which is
/// what this is called with.
String _lowerOne(String c) => c.toLowerCase();

final RegExp _separator = RegExp(r'[^\p{Alphabetic}\p{N}]+', unicode: true);

/// Folded text split into tokens: everything that is not alphabetic or numeric
/// (what Rust's `is_alphanumeric` keeps, so also vowel signs and marks)
/// separates, so FTS5 syntax characters never reach a query.
List<String> searchTokens(String input) => searchFold(
  input,
).split(_separator).where((t) => t.isNotEmpty).toList(growable: false);
