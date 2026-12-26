/// L2-080 — gives the history of the story slice its real sources over the
/// database passed to the write gate start: the journal lookup and the
/// record readers by kind (the expense kind reads its finance movement, the
/// measure kind its water or sleep day entry).
/// Bound whatever the release switch says; the switch only decides whether
/// the history is offered.
library;

import 'package:lifeos/app/di/story_history_body_readers.dart';
import 'package:lifeos/app/di/story_history_day_readers.dart';
import 'package:lifeos/app/di/story_history_finance_readers.dart';
import 'package:lifeos/app/di/story_history_life_readers.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/finance_story_expense_store.dart';
import 'package:lifeos/data/story/expense_record_reader.dart';
import 'package:lifeos/features/story/measure_record_reader.dart';
import 'package:lifeos/data/story/story_journal_lookup.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

void bindStoryHistory(AppDatabase db) {
  final planning = FinancePlanningRepository(db);
  StoryJournalLookups.current = DriftStoryJournalLookup(db).call;
  StoryRecordReaders.current = {
    ExpenseKind.kindId: ExpenseRecordReader(
      FinanceStoryExpenseStore(db),
      // The finance screens' default without a profile is USD (as the port).
      currency: () async => await planning.profileCurrency() ?? 'USD',
    ),
    MeasureKind.kindId: MeasureRecordReader(),
    ...financeRecordReaders(db),
    ...lifeRecordReaders(db),
    ...dayRecordReaders(db),
    ...bodyRecordReaders(db),
  };
}

/// Drops the sources (a closed database, tests).
void unbindStoryHistory() {
  StoryJournalLookups.current = null;
  StoryRecordReaders.current = const {};
}
