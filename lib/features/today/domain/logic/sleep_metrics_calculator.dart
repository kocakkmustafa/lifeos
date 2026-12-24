/// Scientific sleep metrics calculator.
///
/// References:
///   - Buysse DJ et al., Pittsburgh Sleep Quality Index (PSQI), 1989
///   - Reed DL, Sacco WP, Measuring sleep efficiency: what should the
///     denominator be? J Clin Sleep Med, 2016
///   - Definitions: TIB, TST, SOL, WASO per AASM standards
class SleepMetricsCalculator {
  SleepMetricsCalculator._();

  /// Time In Bed (minutes) = wake_time − bedtime
  static double computeTIB(DateTime bedtime, DateTime waketime) {
    return waketime.difference(bedtime).inMinutes.toDouble();
  }

  /// Total Sleep Time (minutes).
  /// If device provides TST directly, use it; otherwise:
  ///   TST = TIB − SOL − WASO
  static double computeTST({
    required double tibMinutes,
    double solMinutes = 0,
    double wasoMinutes = 0,
    double? deviceTST,
  }) {
    if (deviceTST != null && deviceTST > 0) return deviceTST;
    return (tibMinutes - solMinutes - wasoMinutes).clamp(0, double.infinity);
  }

  /// Sleep Efficiency (%) = (TST / TIB) × 100
  static double computeSE(double tstMinutes, double tibMinutes) {
    if (tibMinutes <= 0) return 0.0;
    return ((tstMinutes / tibMinutes) * 100).clamp(0.0, 100.0);
  }

  /// One-shot compute from manual bedtime/wake data.
  static SleepMetrics computeFromManual({
    required DateTime bedtime,
    required DateTime waketime,
    double solMinutes = 0,
    double wasoMinutes = 0,
  }) {
    final tib = computeTIB(bedtime, waketime);
    final tst = computeTST(
      tibMinutes: tib,
      solMinutes: solMinutes,
      wasoMinutes: wasoMinutes,
    );
    final se = computeSE(tst, tib);

    return SleepMetrics(
      bedtime: bedtime,
      waketime: waketime,
      tibMinutes: tib,
      tstMinutes: tst,
      solMinutes: solMinutes,
      wasoMinutes: wasoMinutes,
      sleepEfficiencyPct: se,
    );
  }

  /// Human-readable explanation of the formulas with actual numbers plugged in.
  static String explainComputation(SleepMetrics m) {
    final buf = StringBuffer();
    buf.writeln('SLEEP METRICS — HOW COMPUTED');
    buf.writeln('');
    buf.writeln('1) Time In Bed (TIB)');
    buf.writeln('   = Wake Time − Bed Time');
    buf.writeln('   = ${_fmt(m.waketime)} − ${_fmt(m.bedtime)}');
    buf.writeln(
      '   = ${m.tibMinutes.toStringAsFixed(0)} min  (${_h(m.tibMinutes)})',
    );
    buf.writeln('');
    buf.writeln('2) Total Sleep Time (TST)');
    buf.writeln('   = TIB − SOL − WASO');
    buf.writeln(
      '   = ${m.tibMinutes.toStringAsFixed(0)} − ${m.solMinutes.toStringAsFixed(0)} − ${m.wasoMinutes.toStringAsFixed(0)}',
    );
    buf.writeln(
      '   = ${m.tstMinutes.toStringAsFixed(0)} min  (${_h(m.tstMinutes)})',
    );
    buf.writeln('');
    buf.writeln('3) Sleep Efficiency (SE%)');
    buf.writeln('   = (TST / TIB) × 100');
    buf.writeln(
      '   = (${m.tstMinutes.toStringAsFixed(0)} / ${m.tibMinutes.toStringAsFixed(0)}) × 100',
    );
    buf.writeln('   = ${m.sleepEfficiencyPct.toStringAsFixed(1)}%');
    buf.writeln('');
    buf.writeln('Definitions');
    buf.writeln('  SOL  = Sleep Onset Latency (time to fall asleep)');
    buf.writeln('  WASO = Wake After Sleep Onset (awake time during night)');
    buf.writeln('');
    buf.writeln('Ref: Buysse et al. PSQI 1989; AASM Standards');
    return buf.toString();
  }

  static String _fmt(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  static String _h(double minutes) => '${(minutes / 60).toStringAsFixed(1)}h';
}

/// Immutable container for one night's metrics.
class SleepMetrics {
  final DateTime bedtime;
  final DateTime waketime;
  final double tibMinutes;
  final double tstMinutes;
  final double solMinutes;
  final double wasoMinutes;
  final double sleepEfficiencyPct;

  const SleepMetrics({
    required this.bedtime,
    required this.waketime,
    required this.tibMinutes,
    required this.tstMinutes,
    required this.solMinutes,
    required this.wasoMinutes,
    required this.sleepEfficiencyPct,
  });

  double get tstHours => tstMinutes / 60;
  double get tibHours => tibMinutes / 60;
}
