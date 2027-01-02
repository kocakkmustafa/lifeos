import 'package:lifeos/core/search/period_answer.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/domain/migration/legacy_value_converters.dart'
    show currencyMinorUnitExponent;

/// L2-224 — the records of some days of one area, read for a decision
/// screen. The screen computes every figure itself (no model picks), so the
/// menu holds every figure ([kDecisionMenuEntries]), and three states stay
/// apart: figures, surely nothing, and records that cannot be read whole
/// (a list that may be cut, a record that cannot be opened, the area off).
/// The last is never said as "no records".
const int kDecisionMenuEntries = 1000;

class DecisionPeriod {
  const DecisionPeriod({
    required this.whole,
    this.menu,
    this.opened = const [],
  });

  /// False when the records of the days cannot be read whole: nothing of
  /// them is said.
  final bool whole;

  /// The proved figures; null with [whole] when the days surely hold none.
  final PeriodMenu? menu;

  /// Every record of [menu], opened for its owner and the areas on.
  final List<OpenedRecord> opened;

  Map<String, SearchHit> get hitOf => {
    for (final o in opened) o.hit.ref: o.hit,
  };

  /// Whether [refs] are exactly the opened records [take] keeps: a figure
  /// over a part of them (one in another unit, one without a number) is not
  /// said.
  bool covers(bool Function(OpenedRecord) take, Iterable<String> refs) {
    final all = {for (final o in opened.where(take)) o.hit.ref};
    final named = refs.toSet();
    return all.length == named.length && all.containsAll(named);
  }
}

/// The records of [areaKey] in the days [fromDay]..[toDay] of [owner].
Future<DecisionPeriod> readDecisionPeriod(
  SearchIndex index, {
  required String areaKey,
  required int fromDay,
  required int toDay,
  required String owner,
  required int enabledMask,
  required DateTime now,
}) async {
  final menu = await buildPeriodMenu(
    index,
    areaKey: areaKey,
    fromDay: fromDay,
    toDay: toDay,
    owner: owner,
    enabledMask: enabledMask,
    now: now,
    maxEntries: kDecisionMenuEntries,
    keepEmpty: true,
  );
  if (menu == null) {
    return DecisionPeriod(
      whole: await periodSurelyEmpty(
        index,
        areaKey: areaKey,
        fromDay: fromDay,
        toDay: toDay,
        owner: owner,
        enabledMask: enabledMask,
        now: now,
      ),
    );
  }
  final opened = await index.openAll(
    menu.refs,
    owner: owner,
    enabledMask: enabledMask,
  );
  if (opened == null || opened.length != menu.refs.length) {
    return const DecisionPeriod(whole: false);
  }
  return DecisionPeriod(whole: true, menu: menu, opened: opened);
}

/// Whether [o] is a measurement of [metric].
bool isMetricRecord(OpenedRecord o, String metric) =>
    o.hit.kind == 'measurement' &&
    periodMetricOf(o.payload?['metric']) == metric;

/// Whether [o] is money in or out of a currency the app knows ([direction]
/// and [currency] when given). Savings and other moves of money that are
/// neither an expense nor an income are not part of money in or out.
bool isMoneyRecord(OpenedRecord o, {String? direction, String? currency}) {
  final p = o.payload;
  if (o.hit.kind != 'movement' || p == null) return false;
  final c = p['currency'];
  final type = p['txType'];
  return c is String &&
      currencyMinorUnitExponent(c) != null &&
      (type == null || type == 'expense' || type == 'income') &&
      (direction == null || p['direction'] == direction) &&
      (currency == null || c == currency);
}
