import 'package:lifeos/core/search/search_fold.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/search_words.dart';

/// What the person chose next to the words: kinds, areas, one entity and a
/// day range. Dates said in the words are intersected with the range.
class RecordSearchFilters {
  const RecordSearchFilters({
    this.kinds = const [],
    this.areas = 0,
    this.entity,
    this.fromDay,
    this.toDay,
  });

  final List<String> kinds;

  /// [SearchSensitive] bits a hit must carry; 0 = any.
  final int areas;
  final String? entity;
  final int? fromDay;
  final int? toDay;
}

/// One query over the five areas and the memory: the words (Turkish folded,
/// dates in words taken out), the filters, the owner and the areas that are
/// on. Answers hits only; an empty or impossible query answers none, never an
/// error, and never says how many were left out. [meaning] mixes in records
/// close in meaning when the index has a meaning part (L2-149); answers built
/// on numbers leave it off.
Future<List<SearchHit>> searchRecords(
  SearchIndex index, {
  required String raw,
  required DateTime now,
  required String owner,
  required int enabledMask,
  RecordSearchFilters filters = const RecordSearchFilters(),
  int limit = 0,
  bool meaning = false,
}) async {
  if (owner.isEmpty) return const [];
  final words = readSearchWords(raw, now: now);
  int? later(int? a, int? b) => a == null || (b != null && b > a) ? b : a;
  int? earlier(int? a, int? b) => a == null || (b != null && b < a) ? b : a;
  final from = later(words.fromDay, filters.fromDay);
  final to = earlier(words.toDay, filters.toDay);
  if (from != null && to != null && from > to) return const [];
  final noWord = searchTokens(words.text).isEmpty;
  final planned = filters.kinds.isNotEmpty || from != null || to != null;
  final after = filters.areas != 0 || filters.entity != null;
  if (noWord && !planned && !after) return const [];
  try {
    return await index.find(
      SearchQuery(
        text: words.text,
        mode: SearchTextMode.prefix,
        kinds: filters.kinds,
        // Only an area or an entity chosen: every day, so that the planner
        // has a filter; what is kept is decided after it.
        fromDay: noWord && !planned ? 0 : from,
        toDay: to,
        areas: filters.areas,
        entity: filters.entity,
        limit: limit,
        meaning: meaning,
      ),
      owner: owner,
      enabledMask: enabledMask,
    );
  } on SearchPlanException {
    // An invalid query (too long, too many kinds) finds nothing.
    return const [];
  }
}
