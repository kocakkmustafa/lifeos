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
/// month holds none (or none that could be proved).
class AffordMonth {
  const AffordMonth({
    required this.year,
    required this.month,
    this.moneyIn,
    this.moneyOut,
  });

  final int year;
  final int month;
  final AffordFigure? moneyIn;
  final AffordFigure? moneyOut;
}

/// What the screen may show: per currency found in the records, the months
/// from the oldest to the newest. Empty when nothing can be shown.
class AffordView {
  const AffordView({required this.byCurrency});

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
  final currencies = <String>{};
  for (final (year, month) in months) {
    final menu = await buildPeriodMenu(
      index,
      areaKey: 'finance',
      fromDay: periodDayKey(DateTime(year, month)),
      toDay: periodDayKey(DateTime(year, month + 1, 0)),
      owner: owner,
      enabledMask: enabledMask,
      now: now,
    );
    final byCurrency = <String, ({AffordFigure? moneyIn, AffordFigure? out})>{};
    if (menu != null) {
      final opened = await index.openAll(
        menu.refs,
        owner: owner,
        enabledMask: enabledMask,
      );
      final hitOf = {
        for (final o in opened ?? const <OpenedRecord>[]) o.hit.ref: o.hit,
      };
      for (final entry in menu.entries) {
        if (entry.figure.op != AnswerOp.sum ||
            entry.figure.field != kMoneyField) {
          continue;
        }
        final currency = entry.proved.currency;
        final direction = entry.names['direction'];
        if (currency == null || currencyMinorUnitExponent(currency) == null) {
          continue;
        }
        final sources = [for (final ref in entry.proved.refs) ?hitOf[ref]];
        // A source that cannot be shown: the figure is not said.
        if (sources.length != entry.proved.refs.length) continue;
        final figure = AffordFigure(proved: entry.proved, sources: sources);
        final was = byCurrency[currency] ?? (moneyIn: null, out: null);
        byCurrency[currency] = switch (direction) {
          'in' => (moneyIn: figure, out: was.out),
          'out' => (moneyIn: was.moneyIn, out: figure),
          _ => was,
        };
        currencies.add(currency);
      }
    }
    perMonth[(year, month)] = {
      for (final MapEntry(:key, :value) in byCurrency.entries)
        key: AffordMonth(
          year: year,
          month: month,
          moneyIn: value.moneyIn,
          moneyOut: value.out,
        ),
    };
  }
  final sorted = currencies.toList()..sort();
  return AffordView(
    byCurrency: {
      for (final currency in sorted)
        currency: [
          for (final (year, month) in months)
            perMonth[(year, month)]![currency] ??
                AffordMonth(year: year, month: month),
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
