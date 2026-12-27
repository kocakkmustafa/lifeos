import 'dart:typed_data';

import 'package:meta/meta.dart';

import 'package:lifeos/core/search/meaning/meaning_vectors.dart';
import 'package:lifeos/core/search/search_fold.dart';

/// Version of the way the meaning index is laid out; raised when it changes.
const int kMeaningIndexSchema = 1;

/// A record is close in meaning from this cosine on; below it, it is not
/// mixed in. Chosen before the comparison of L2-149 was measured.
const double kMeaningMinCloseness = 0.3;

/// Query vectors kept for a repeated search; the oldest goes first.
const int kMeaningQueryCacheSize = 32;

/// What the vectors of a meaning index were made with. Vectors of another
/// version are never compared: they are thrown away and made again.
@immutable
class MeaningIndexVersion {
  const MeaningIndexVersion(this.modelId, this.dimensions);
  final String modelId;
  final int dimensions;
  int get schema => kMeaningIndexSchema;

  String get tag => '$schema|$modelId|$dimensions';

  @override
  bool operator ==(Object other) =>
      other is MeaningIndexVersion && other.tag == tag;

  @override
  int get hashCode => tag.hashCode;
}

/// One record close in meaning to a query.
typedef MeaningMatch = ({String ref, double closeness});

/// The vectors of the documents the text index holds now, and of the last
/// queries, for one content key (owner, areas, records, memory, data
/// lifetime) and one [MeaningIndexVersion].
///
/// It lives in memory only and is built only from documents the text index
/// already allowed, so an area that is off, another owner or a removed record
/// never has a vector here. Content, queries and the version can each be
/// thrown away on their own; the text index stays.
class MeaningIndex {
  MeaningIndex(this._embedder);

  final MeaningEmbedder _embedder;
  Map<String, Float32List> _vectors = const {};
  final Map<String, Float32List> _queries = {};
  String? _contentKey;
  MeaningIndexVersion? _version;
  bool _building = false;

  /// Raised by every [deleteContent]: vectors begun before it are not kept.
  int _epoch = 0;

  MeaningIndexVersion get wantedVersion =>
      MeaningIndexVersion(_embedder.modelId, _embedder.dimensions);

  /// Version the vectors held now were made with; null while there are none.
  MeaningIndexVersion? get version => _version;

  /// Content key the vectors held now were made for.
  String? get contentKey => _contentKey;

  /// The vectors fit [contentKey] and the model of now.
  bool isCurrent(String contentKey) =>
      _contentKey == contentKey && _version == wantedVersion;

  @visibleForTesting
  int get debugVectorCount => _vectors.length;

  @visibleForTesting
  int get debugQueryCount => _queries.length;

  /// Vectors of a content are being made, for the key of now or an older one.
  bool get building => _building;

  /// Makes the vectors of [bodies] (ref to text) and keeps them for
  /// [contentKey], unless [deleteContent] was called or the model changed
  /// before all of them were made. Completes when that is done or failed, or
  /// after [MeaningEmbedder.longestWait]; the work then goes on without the
  /// caller, and [isCurrent] tells later whether it came to something. Does
  /// nothing while [building]: the documents are not handed over twice at a
  /// time.
  Future<void> build(String contentKey, Map<String, String> bodies) async {
    if (_building) return;
    _building = true;
    final made = _make(contentKey, bodies);
    final wait = _embedder.longestWait;
    await (wait == null ? made : made.timeout(wait, onTimeout: () {}));
  }

  /// Never throws: nobody may be waiting any more.
  Future<void> _make(String contentKey, Map<String, String> bodies) async {
    final epoch = _epoch;
    final version = wantedVersion;
    try {
      final refs = bodies.keys.toList()..sort();
      final vectors = await _embedder.embedAll([
        for (final r in refs) bodies[r]!,
      ]);
      if (vectors.length != refs.length) return;
      if (_epoch != epoch || wantedVersion != version) return;
      // The query vectors of another version go too.
      if (_version != version) _queries.clear();
      _vectors = Map.unmodifiable({
        for (var i = 0; i < refs.length; i++)
          if (vectors[i].length == version.dimensions) refs[i]: vectors[i],
      });
      _contentKey = contentKey;
      _version = version;
    } on Object {
      // No vectors: the words alone count.
    } finally {
      _building = false;
    }
  }

  /// The vector of the query [text], from the cache when it was asked for
  /// before under the same version.
  Future<Float32List?> queryVector(String text) async {
    final key = searchTokens(text).join(' ');
    if (key.isEmpty) return null;
    final version = wantedVersion;
    final kept = _version == version ? _queries.remove(key) : null;
    if (kept != null) return _queries[key] = kept;
    final made = await _embedder.embed([text]);
    if (made.length != 1 || made.single.length != version.dimensions) {
      throw const MeaningIndexFailure();
    }
    // Kept only while the vectors are of the same version.
    if (_version == version) {
      _queries[key] = made.single;
      while (_queries.length > kMeaningQueryCacheSize) {
        _queries.remove(_queries.keys.first);
      }
    }
    return made.single;
  }

  /// Records among [allowed] whose closeness to [query] is at least
  /// [minCloseness], closest first, at most [limit].
  List<MeaningMatch> nearest(
    Float32List query, {
    required Set<String> allowed,
    required double minCloseness,
    required int limit,
  }) {
    final out = <MeaningMatch>[];
    for (final MapEntry(:key, :value) in _vectors.entries) {
      if (!allowed.contains(key)) continue;
      final c = meaningCloseness(query, value);
      if (c >= minCloseness) out.add((ref: key, closeness: c));
    }
    out.sort((a, b) {
      final by = b.closeness.compareTo(a.closeness);
      return by != 0 ? by : a.ref.compareTo(b.ref);
    });
    return out.length > limit ? out.sublist(0, limit) : out;
  }

  /// Throws the query vectors away.
  void deleteQueries() => _queries.clear();

  /// Throws the vectors of the content away; queries and version go too.
  void deleteContent() {
    _epoch++;
    _vectors = const {};
    _contentKey = null;
    _version = null;
    _queries.clear();
  }
}

/// A meaning search that failed inside; it carries no data.
final class MeaningIndexFailure implements Exception {
  const MeaningIndexFailure();

  @override
  String toString() => 'MeaningIndexFailure';
}
