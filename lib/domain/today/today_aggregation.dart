import 'package:lifeos/domain/today/today_models.dart';

class TodayAggregation {
  static double? aggregateNumeric(List<double> values, Aggregation agg) {
    if (values.isEmpty) return null;

    switch (agg) {
      case Aggregation.sum:
        return values.reduce((a, b) => a + b);
      case Aggregation.last:
        return values.last;
      case Aggregation.avg:
        return values.reduce((a, b) => a + b) / values.length;
      case Aggregation.max:
        return values.reduce((a, b) => a > b ? a : b);
      case Aggregation.min:
        return values.reduce((a, b) => a < b ? a : b);
    }
  }

  static int? aggregateInt(List<int> values, Aggregation agg) {
    if (values.isEmpty) return null;

    switch (agg) {
      case Aggregation.sum:
        return values.reduce((a, b) => a + b);
      case Aggregation.last:
        return values.last;
      case Aggregation.avg:
        return (values.reduce((a, b) => a + b) / values.length).round();
      case Aggregation.max:
        return values.reduce((a, b) => a > b ? a : b);
      case Aggregation.min:
        return values.reduce((a, b) => a < b ? a : b);
    }
  }
}
