import 'package:lifeos/core/decisions/decision_period.dart';
import 'package:lifeos/core/search/period_answer.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/sourced_answer.dart';
import 'package:lifeos/domain/migration/legacy_value_converters.dart'
    show currencyMinorUnitExponent;

/// L2-224b — "can I afford this?": the person's own money records of the
/// last full months, side by side with a price they type. The app computes
/// every sum here from the records it names ([buildPeriodMenu], which
/// proves each figure through [proveAnswer]); it gives no verdict, no
/// advice and takes no action. A month whose records cannot be read whole
/// (the list may be cut, a record cannot be opened, the finance area is
/// off) shows nothing rather than a part.

/// How many full months before the current one are shown.
const int kAffordMonths = 3;

/// The money of one direction and one currency in one month, proved.
class AffordFigure {
  const AffordFigure({required this.proved, required this.sources});

  /// The sum in minor units of its currency, with the number of each record.
  final ProvedFigure proved;

  /// The records it was computed from, one by one.
  final List<SearchHit> sources;
}

/// One month of one currency: money in and money out, each null when the
/// month surely holds none.
class AffordMonth {
  const AffordMonth({
    required this.year,
    required this.month,
    this.moneyIn,
    this.moneyOut,
    this.whole = true,
  });

  /// False when the money records of this month cannot be read whole (a
  /// list that may be cut, a record that cannot be opened, a record left out
  /// of its sum): nothing of the month is said.
  final bool whole;

  final int year;
  final int month;
  final AffordFigure? moneyIn;
  final AffordFigure? moneyOut;
}

/// What the screen may show: per currency found in the records, the months
/// from the oldest to the newest. Empty when nothing can be shown.
class AffordView {
  const AffordView({required this.byCurrency, this.anyNotWhole = false});

  /// A month could not be read whole: an empty view is then never said as
  /// "no money records".
  final bool anyNotWhole;

  final Map<String, List<AffordMonth>> byCurrency;

  bool get isEmpty => byCurrency.isEmpty;
}

/// The full months before the month of [now], oldest first.
List<(int, int)> affordMonthsBefore(DateTime now, {int count = kAffordMonths}) {
  final local = now.toLocal();
  return [
    for (var i = count; i >= 1; i--)
      (
        DateTime(local.year, local.month - i).year,
        DateTime(local.year, local.month - i).month,
      ),
  ];
}

/// The money records of the [kAffordMonths] full months before [now] of
/// [owner], for the areas on in [enabledMask]. Every sum is proved; a month
/// that cannot be read whole gives no figure.
Future<AffordView> buildAffordView(
  SearchIndex index, {
  required String owner,
  required int enabledMask,
  required DateTime now,
}) async {
  final months = affordMonthsBefore(now);
  final perMonth = <(int, int), Map<String, AffordMonth>>{};
  final unreadMonths = <(int, int)>{};
  final currencies = <String>{};
  for (final (year, month) in months) {
    final period = await readDecisionPeriod(
      index,
      areaKey: 'finance',
      fromDay: periodDayKey(DateTime(year, month)),
      toDay: periodDayKey(DateTime(year, month + 1, 0)),
      owner: owner,
      enabledMask: enabledMask,
      now: now,
    );
    if (!period.whole) {
      unreadMonths.add((year, month));
      perMonth[(year, month)] = const {};
      continue;
    }
    final byCurrency = <String, ({AffordFigure? moneyIn, AffordFigure? out})>{};
    final menu = period.menu;
    final hitOf = period.hitOf;
    for (final entry in menu?.entries ?? const <PeriodMenuEntry>[]) {
      if (entry.figure.op != AnswerOp.sum ||
          entry.figure.field != kMoneyField) {
        continue;
      }
      final currency = entry.proved.currency;
      final direction = entry.names['direction'];
      if (currency == null || currencyMinorUnitExponent(currency) == null) {
        continue;
      }
      final figure = AffordFigure(
        proved: entry.proved,
        sources: [for (final ref in entry.proved.refs) hitOf[ref]!],
      );
      final was = byCurrency[currency] ?? (moneyIn: null, out: null);
      byCurrency[currency] = switch (direction) {
        'in' => (moneyIn: figure, out: was.out),
        'out' => (moneyIn: was.moneyIn, out: figure),
        _ => was,
      };
    }
    // Every money record of a currency is in one of its two sums, or the
    // month says nothing of that currency.
    final seen = {
      ...byCurrency.keys,
      for (final o in period.opened)
        if (isMoneyRecord(o)) o.payload!['currency']! as String,
    };
    final shown = <String, AffordMonth>{};
    for (final currency in seen) {
      final sums = byCurrency[currency];
      final refs = [...?sums?.moneyIn?.proved.refs, ...?sums?.out?.proved.refs];
      final whole = period.covers(
        (o) => isMoneyRecord(o, currency: currency),
        refs,
      );
      shown[currency] = whole
          ? AffordMonth(
              year: year,
              month: month,
              moneyIn: sums?.moneyIn,
              moneyOut: sums?.out,
            )
          : AffordMonth(year: year, month: month, whole: false);
      currencies.add(currency);
    }
    perMonth[(year, month)] = shown;
  }
  final sorted = currencies.toList()..sort();
  return AffordView(
    anyNotWhole: unreadMonths.isNotEmpty,
    byCurrency: {
      for (final currency in sorted)
        currency: [
          for (final (year, month) in months)
            perMonth[(year, month)]![currency] ??
                AffordMonth(
                  year: year,
                  month: month,
                  whole: !unreadMonths.contains((year, month)),
                ),
        ],
    },
  );
}

/// [text] as minor units of [currency]: digits with at most one decimal
/// mark (`.` or `,`) and no more decimals than the currency has. Null for
/// anything else, zero or a negative amount.
int? affordPriceMinor(String text, String currency) {
  final digits = currencyMinorUnitExponent(currency);
  if (digits == null) return null;
  final t = text.trim().replaceAll(' ', '');
  final m = RegExp(r'^(\d{1,12})(?:[.,](\d+))?$').firstMatch(t);
  if (m == null) return null;
  final fraction = m.group(2) ?? '';
  if (fraction.length > digits) return null;
  var scale = 1;
  for (var i = 0; i < digits; i++) {
    scale *= 10;
  }
  final whole = int.parse(m.group(1)!);
  final part = fraction.isEmpty ? 0 : int.parse(fraction.padRight(digits, '0'));
  final minor = whole * scale + part;
  return minor > 0 ? minor : null;
}
