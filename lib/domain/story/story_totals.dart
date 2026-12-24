/// L2-062 — one number a screen shows, read the way the screen reads it.
/// The interface lives in the domain (a kind names its totals); the readers
/// live beside the kinds in lib/application/story.
library;

enum TotalPeriod { day, month }

class TotalQuery {
  const TotalQuery({
    required this.ownerRef,
    required this.day,
    this.period = TotalPeriod.day,
  });
  final String ownerRef;

  /// Local day 'yyyy-MM-dd'; for a month, any day of it.
  final String day;
  final TotalPeriod period;
}

/// [read] MUST call the same repository function or provider the screen uses
/// (no second formula). Money totals are per currency.
abstract interface class KindTotal {
  /// 'spend.day', 'spend.month', 'water.day', 'sleep.night', ...
  String get key;

  /// Currency or unit -> amount (minor units for money).
  Future<Map<String, num>> read(TotalQuery q);
}

/// Every total of [totals] for [q], by key.
Future<Map<String, Map<String, num>>> readTotals(
  List<KindTotal> totals,
  TotalQuery q,
) async => {for (final t in totals) t.key: await t.read(q)};
