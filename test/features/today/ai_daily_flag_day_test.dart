// L2-036-R1 — AI eyleminin gün özeti eylemin KENDİ gününe yazılır.
import '../../helpers/ai_answer_confirmed.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';

void main() {
  test('iki günün eylemi iki güne işaretlenir, bugün boş kalır', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await AiEntryApplyService(db).applyConfirmed(
      const AiParseResult(
        confidence: 1,
        actions: [
          AiAction(
            type: 'health_log',
            date: '2026-10-15',
            data: {'sleep_hours': 8},
          ),
          AiAction(
            type: 'finance_tx',
            date: '2026-10-16',
            data: {'amount': 50, 'tx_type': 'expense'},
          ),
        ],
      ),
    );
    final rows = {
      for (final r in await db.select(db.dailyEntries).get())
        r.date: (r.hasHealthEntry, r.hasFinanceEntry),
    };
    expect(rows, {'2026-10-15': (true, false), '2026-10-16': (false, true)});
  });
}
