import 'package:lifeos/domain/insights/daily_observation.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';

/// L2-098: the one place the connection engine reads its daily series from.
///
/// A series is `local day key ('YYYY-MM-DD') → value`. A day without a record
/// (not mentioned) is left out; an explicit "did not happen" counts as 0; the
/// last record of a day wins.
///
/// Today the series come from the brain cells ([CellInsightSeriesSource]).
/// When the new record store (L2-047) is the reader, only the default in
/// [defaultInsightSeriesSource] changes; the engine and its gates stay as they
/// are.
abstract interface class InsightSeriesSource {
  Future<Map<String, double>> dailySeries(String kind);
}

/// The reader of today. Switch here when the new store is the reader.
InsightSeriesSource defaultInsightSeriesSource(BrainRepository repo) =>
    CellInsightSeriesSource(repo);

/// Daily series from the brain cells of one kind.
class CellInsightSeriesSource implements InsightSeriesSource {
  CellInsightSeriesSource(this._repo);
  final BrainRepository _repo;

  @override
  Future<Map<String, double>> dailySeries(String kind) async {
    final cells = await _repo.queryCells(kind: kind); // occurredAt ascending
    final byDay = <String, DailyObservation>{};
    for (final c in cells) {
      final o = DailyObservation.fromData(c.data);
      if (o is NotMentionedDay) continue;
      byDay[insightDayKey(c.occurredAt)] = o;
    }
    return observedSeries(byDay);
  }
}

/// Fixed series by kind; for tests and for callers that already hold them.
class FixedInsightSeriesSource implements InsightSeriesSource {
  const FixedInsightSeriesSource(this._byKind);
  final Map<String, Map<String, double>> _byKind;

  @override
  Future<Map<String, double>> dailySeries(String kind) async =>
      _byKind[kind] ?? const <String, double>{};
}

/// Local calendar day of an instant. Daily capture uses the device's local
/// day; Drift returns UTC instants, so the conversion happens only here.
String insightDayKey(DateTime d) {
  final local = d.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}
