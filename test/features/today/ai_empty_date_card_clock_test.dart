// L2-061: an empty model date is written on the day of the clock the card
// showed the answer with (the one the source check used), never on the wall
// clock. A card opened late on one day and approved after midnight must not
// move the rows to the next day.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';

void main() {
  test('empty dates take the card day, not the wall clock', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final mirrored = <DateTime>[];
    final svc = AiEntryApplyService(
      db,
      mirrorToScreens: (type, value, unit, date, {photoText}) async =>
          mirrored.add(date),
    );
    // A day that is never the wall clock's day while the test runs.
    final cardClock = DateTime(2025, 3, 14, 23, 58);
    const result = AiParseResult(
      confidence: 1,
      actions: [
        AiAction(type: 'health_log', date: '', data: {'sleep_hours': 8}),
        AiAction(
          type: 'finance_tx',
          date: '',
          data: {'amount': 50, 'tx_type': 'expense'},
        ),
        AiAction(
          type: 'education_log',
          date: '',
          data: {'minutes_studied': 30, 'course_name': 'Matematik'},
        ),
      ],
    );
    final source = AiAnswerSource(
      text: '',
      reference: cardClock,
      now: cardClock,
    );
    for (final g in source.check(result).gaps) {
      source.confirm(g);
    }

    expect(await svc.apply(result, source: source), 3);

    expect(
      (await db.select(db.healthDailyLogs).getSingle()).date,
      '2025-03-14',
    );
    expect(
      (await db.select(db.financeTransactions).getSingle()).date,
      '2025-03-14',
    );
    expect((await db.select(db.studyDailyLogs).getSingle()).date, '2025-03-14');
    expect(
      [for (final r in await db.select(db.dailyEntries).get()) r.date],
      ['2025-03-14'],
    );
    expect(mirrored, [DateTime(2025, 3, 14)]);
  });
}
