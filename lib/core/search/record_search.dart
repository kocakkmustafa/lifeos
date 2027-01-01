import 'package:lifeos/core/search/search_deeds.dart';
import 'package:lifeos/core/search/search_fold.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_language.dart';
import 'package:lifeos/core/search/search_letters.dart';
import 'package:lifeos/core/search/search_money.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/search_question.dart';
import 'package:lifeos/core/search/search_words.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';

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
///
/// With [language] (the app's, as a tag) the words may be a whole question
/// (L2-105): days said in that language count, and when every word as written
/// finds nothing, a month said by its name counts as one and then the
/// records that hold most of what is asked for are the hits, marked
/// [SearchHit.near]; no number is ever computed over those.
Future<List<SearchHit>> searchRecords(
  SearchIndex index, {
  required String raw,
  required DateTime now,
  required String owner,
  required int enabledMask,
  RecordSearchFilters filters = const RecordSearchFilters(),
  int limit = 0,
  bool meaning = false,
  String? language,
}) async {
  if (owner.isEmpty) return const [];
  final speaks = SearchLanguage.of(language);
  var words = readSearchWords(raw, now: now);
  if (speaks != null) words = takeDays(words, speaks, now: now);
  Future<List<SearchHit>> ask(
    SearchWords words, {
    bool close = false,
    List<String> terms = const [],
    MoneyAsked money = MoneyAsked.no,
  }) => _find(
    index,
    words,
    owner: owner,
    enabledMask: enabledMask,
    filters: filters,
    limit: limit,
    meaning: close,
    terms: terms,
    money: money,
  );
  try {
    if (speaks == null || searchTokens(words.text).isEmpty) {
      return await ask(words, close: meaning);
    }
    final asWritten = await ask(words);
    if (asWritten.isNotEmpty) {
      return meaning && index.hasMeaning
          ? await ask(words, close: true)
          : asWritten;
    }
    if (takeLastNight(raw, speaks, now: now) case final SearchWords night) {
      words = night;
    }
    if (takeMonth(words, speaks, now: now) case final SearchWords month) {
      words = month;
      if (searchTokens(words.text).isNotEmpty) {
        final inMonth = await ask(words);
        if (inMonth.isNotEmpty) return inMonth;
      }
    }
    words = takeAsWritten(raw, words, speaks);
    final terms = questionTerms(words.text, speaks);
    if (terms.isNotEmpty) {
      final money = moneyAsked(words.text, speaks);
      // Without a word that only sounds like the one for steps.
      final held = termsInTheirSense(raw, words.text, terms, language);
      var near = held.isEmpty
          ? <SearchHit>[]
          : await ask(words, terms: held, money: money);
      if (near.isEmpty && held.isNotEmpty && money != MoneyAsked.other) {
        // A word left out may be a part of a name ("spor salonu"): what else
        // than a measurement holds most of all the words.
        final every = termsInTheirSense(
          raw,
          words.text,
          questionTerms(words.text, speaks, every: true),
          language,
        );
        if (every.length > held.length) {
          near = await ask(
            words,
            terms: every,
            money: switch (money) {
              MoneyAsked.no || MoneyAsked.maybe => MoneyAsked.yes,
              _ => money,
            },
          );
        }
      }
      // A verb of consuming names no thing: only where nothing answered, the
      // other words alone. It may be a part of a name ("energy drink").
      if (near.isEmpty) {
        if (termsBesideIntake(held, speaks, money: money)
            case final List<String> things) {
          near = await ask(words, terms: things, money: money);
        }
      }
      // A phrase that asks a price, only where nothing answered: the payments.
      if (near.isEmpty) {
        final priced = priceTerms(words.text, speaks);
        if (priced.isNotEmpty) {
          near = [
            for (final hit in await ask(
              words,
              terms: priced,
              money: MoneyAsked.yes,
            ))
              if (hit.kind != kKindMeasurement) hit,
          ];
        }
      }
      Future<List<SearchHit>> deeds() => _deeds(
        words,
        terms,
        language: language,
        money: money,
        limit: limit,
        entity: filters.entity,
        ask: ask,
        askDays: (entity) => _find(
          index,
          SearchWords(
            text: '',
            fromDay: words.fromDay ?? 0,
            toDay: words.toDay,
          ),
          owner: owner,
          enabledMask: enabledMask,
          filters: RecordSearchFilters(
            kinds: filters.kinds,
            areas: filters.areas,
            entity: entity,
            fromDay: filters.fromDay,
            toDay: filters.toDay,
          ),
          limit: kSearchMaxLimit,
          meaning: false,
          terms: const [],
          money: MoneyAsked.no,
        ),
      );
      if (!meaning || !index.hasMeaning) {
        return near.isEmpty ? await deeds() : near;
      }
      // The forms of the words first, then what is close in meaning.
      final refs = {for (final hit in near) hit.ref};
      final all = [
        ...near,
        for (final hit in await ask(words, close: true))
          if (!refs.contains(hit.ref) &&
              !(money == MoneyAsked.yes && hit.kind == kKindMeasurement))
            hit,
      ];
      if (all.isEmpty) return await deeds();
      return limit > 0 ? all.take(limit).toList() : all;
    }
    // Nothing but what was spent ("how much did I spend"): the expenses. The
    // verb alone is no question: it is looked for as written, above.
    if (spendingTerm(words.text, speaks) case final String spent
        when plainLetters(raw).trim() != spent) {
      final expenses = await ask(words, terms: [spent]);
      if (expenses.isNotEmpty) return expenses;
    }
    // Only a time was asked for ("what did I do yesterday"): its records.
    if (words.fromDay == null && words.toDay == null) {
      // Nothing but quiet words: as they are, by meaning when that is on.
      return meaning ? await ask(words, close: true) : const [];
    }
    final days = await ask(
      SearchWords(text: '', fromDay: words.fromDay, toDay: words.toDay),
    );
    return [for (final hit in days) hit.asNear()];
  } on SearchPlanException {
    // An invalid query (too long, too many kinds) finds nothing.
    return const [];
  }
}

/// The records of a question about what a person did ([deedAsked]), the
/// latest first, marked [SearchHit.near]; asked only where nothing answered.
Future<List<SearchHit>> _deeds(
  SearchWords words,
  List<String> terms, {
  required String? language,
  required MoneyAsked money,
  required int limit,
  required String? entity,
  required Future<List<SearchHit>> Function(
    SearchWords words, {
    List<String> terms,
  })
  ask,
  required Future<List<SearchHit>> Function(String? entity) askDays,
}) async {
  // "How many minutes" is no money; a question of a sum or a payment is.
  if (money != MoneyAsked.no &&
      money != MoneyAsked.other &&
      money != MoneyAsked.maybe) {
    return const [];
  }
  // A chosen entity stays the only one.
  if (entity != null) return const [];
  if (termsWithoutEating(words.text, terms, language)
      case final List<String> things) {
    final named = [
      for (final hit in await ask(words, terms: things))
        if (isLogged(hit) && holdsWhole(hit, things)) hit,
    ];
    if (named.isNotEmpty) return named;
  }
  final deed = deedAsked(words.text, terms, language);
  if (deed == null) return const [];
  final found = <String, SearchHit>{};
  for (final metric in deed.metrics) {
    for (final hit in await askDays('metric:$metric')) {
      found[hit.ref] = hit.asNear();
    }
  }
  if (deed.lists.isNotEmpty) {
    for (final hit in await askDays(null)) {
      if (deed.lists.any(hit.ref.startsWith)) found[hit.ref] = hit.asNear();
    }
  }
  for (final name in deed.names) {
    for (final hit in await ask(words, terms: [name])) {
      if (deed.holds(hit)) found[hit.ref] ??= hit;
    }
  }
  final out = found.values.toList()..sort((a, b) => b.day.compareTo(a.day));
  return limit > 0 ? out.take(limit).toList() : out;
}

Future<List<SearchHit>> _find(
  SearchIndex index,
  SearchWords words, {
  required String owner,
  required int enabledMask,
  required RecordSearchFilters filters,
  required int limit,
  required bool meaning,
  required List<String> terms,
  required MoneyAsked money,
}) async {
  int? later(int? a, int? b) => a == null || (b != null && b > a) ? b : a;
  int? earlier(int? a, int? b) => a == null || (b != null && b < a) ? b : a;
  final from = later(words.fromDay, filters.fromDay);
  final to = earlier(words.toDay, filters.toDay);
  if (from != null && to != null && from > to) return const [];
  final noWord = searchTokens(words.text).isEmpty;
  final planned = filters.kinds.isNotEmpty || from != null || to != null;
  final after = filters.areas != 0 || filters.entity != null;
  if (noWord && !planned && !after) return const [];
  return index.find(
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
      terms: terms,
      money: money,
    ),
    owner: owner,
    enabledMask: enabledMask,
  );
}
