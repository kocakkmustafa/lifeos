// A summary is only written again when its hash differs. After the way of
// counting changed, a summary counted the old way must not keep its figure:
// the same logs give another hash than before.
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/summary/services/monthly_summary_calculator.dart';
import 'package:lifeos/domain/summary/services/weekly_summary_calculator.dart';

import '../../helpers/data_factories.dart';

void main() {
  test('the same logs, counted the old way: week and month are made '
      'again', () {
    final log = testHealthDailyLog(date: '2026-07-20', sleepHours: 8);
    final old = sha256
        .convert(
          utf8.encode(
            'H|${log.date}|${log.waterMl}|${log.sleepHours}|'
            '${log.cardioMinutes};;;;;',
          ),
        )
        .toString();
    final week = WeeklySummaryCalculator.compute(
      weekStartDate: '2026-07-20',
      healthLogs: [log],
      studyLogs: [],
      routineLogs: [],
      dailyEntries: [],
      clock: const SystemClock(),
    );
    final month = MonthlySummaryCalculator.computeFromRawLogs(
      month: '2026-07',
      healthLogs: [log],
      studyLogs: [],
      routineLogs: [],
      dailyEntries: [],
      clock: const SystemClock(),
    );
    expect(week.sourceVersionHash, isNot(old));
    expect(month.sourceWeekHash, isNot(old));
  });
}
