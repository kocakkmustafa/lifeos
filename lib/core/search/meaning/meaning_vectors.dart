import 'dart:math' as math;
import 'dart:typed_data';

import 'package:lifeos/core/search/search_fold.dart';

/// Turns texts into vectors whose closeness stands for closeness of meaning.
///
/// A vector made by one model is never compared with one of another: the
/// meaning index keeps [modelId] with its vectors and builds them again when
/// it changes.
abstract interface class MeaningEmbedder {
  /// Name and version of the model, e.g. `local-grams-1`.
  String get modelId;

  /// Length of every vector it gives.
  int get dimensions;

  /// One unit-length vector per text, in the same order; an empty text gives
  /// a vector of zeros. For the text of a search, which waits for it.
  Future<List<Float32List>> embed(List<String> texts);

  /// The same for all documents at once. It may take as long as it needs, but
  /// ends by itself: a second one is not begun before.
  Future<List<Float32List>> embedAll(List<String> texts);

  /// How long the search that begins [embedAll] waits for it before it gives
  /// the hits of the words; null: until it ends.
  Duration? get longestWait;
}

/// Vectors made on the phone from the letters of the words, with no model
/// file and nothing sent anywhere: every word of the folded text gives its
/// pieces of three and four letters (with a mark for the start and the end of
/// the word), each hashed into one of [kLocalGramDimensions] places.
///
/// Words that share a stem share most pieces, so `koşu`, `koştum` and
/// `koşmak` lie close; words that only mean the same (`araba`, `otomobil`)
/// do not. Small question words of Turkish and English are left out.
class LocalGramEmbedder implements MeaningEmbedder {
  const LocalGramEmbedder();

  static const String id = 'local-grams-1';

  @override
  String get modelId => id;

  @override
  int get dimensions => kLocalGramDimensions;

  @override
  Future<List<Float32List>> embed(List<String> texts) async => [
    for (final text in texts) localGramVector(text),
  ];

  @override
  Future<List<Float32List>> embedAll(List<String> texts) => embed(texts);

  @override
  Duration? get longestWait => null;
}

const int kLocalGramDimensions = 512;

/// Question and filler words that say nothing about what is searched for;
/// folded.
const Set<String> kMeaningQuietWords = {
  // Turkish, folded.
  'ne', 'neler', 'nedir', 'zaman', 'kadar', 'kac', 'hangi', 'nerede',
  'nereye', 'mi', 'mu', 'misin', 'miydi', 'muydu', 'bir', 've', 'ile',
  'icin', 'bu', 'su', 'o', 'en', 'son', 'da', 'de', 'ki', 'ben', 'benim',
  'bana', 'beni', 'ya', 'gibi', 'olan', 'oldu', 'var', 'yok',
  // English.
  'what', 'when', 'where', 'which', 'how', 'much', 'many', 'did', 'do',
  'does', 'i', 'my', 'me', 'the', 'a', 'an', 'of', 'for', 'to', 'in', 'on',
  'at', 'was', 'were', 'is', 'and', 'with', 'last', 'have', 'had',
};

/// The vector of [text] under [LocalGramEmbedder].
Float32List localGramVector(String text) {
  final v = Float32List(kLocalGramDimensions);
  void add(String piece, double weight) {
    // FNV-1a, 32 bit; the top bit gives the sign, so collisions cancel out
    // rather than pile up.
    var h = 0x811c9dc5;
    for (final unit in piece.codeUnits) {
      h = ((h ^ unit) * 0x01000193) & 0xffffffff;
    }
    final place = h % kLocalGramDimensions;
    v[place] += (h & 0x80000000) == 0 ? weight : -weight;
  }

  for (final token in searchTokens(text)) {
    if (kMeaningQuietWords.contains(token)) continue;
    final word = '<$token>';
    for (final n in const [3, 4]) {
      for (var i = 0; i + n <= word.length; i++) {
        add(word.substring(i, i + n), 1);
      }
    }
  }
  var norm = 0.0;
  for (final x in v) {
    norm += x * x;
  }
  if (norm == 0) return v;
  final scale = 1 / math.sqrt(norm);
  for (var i = 0; i < v.length; i++) {
    v[i] *= scale;
  }
  return v;
}

/// Cosine of two unit vectors of the same length; 0 when the lengths differ.
double meaningCloseness(Float32List a, Float32List b) {
  if (a.length != b.length) return 0;
  var dot = 0.0;
  for (var i = 0; i < a.length; i++) {
    dot += a[i] * b[i];
  }
  return dot;
}
