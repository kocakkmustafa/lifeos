import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'journal_dao.g.dart';

@DriftAccessor(tables: [JournalEntries])
class JournalDao extends DatabaseAccessor<AppDatabase>
    with _$JournalDaoMixin {
  JournalDao(super.db);

  /// Returns a journal entry for a specific month.
  Future<JournalEntry?> getEntry(int userId, int year, int month) {
    return (select(journalEntries)
          ..where((t) =>
              t.userId.equals(userId) &
              t.year.equals(year) &
              t.month.equals(month)))
        .getSingleOrNull();
  }

  /// Inserts a new journal entry and returns its id.
  Future<int> insertEntry(JournalEntriesCompanion companion) =>
      into(journalEntries).insert(companion);

  /// Returns all journal entries for a user, newest first.
  Future<List<JournalEntry>> getAllEntries(int userId) {
    return (select(journalEntries)
          ..where((t) => t.userId.equals(userId))
          ..orderBy([
            (t) => OrderingTerm.desc(t.year),
            (t) => OrderingTerm.desc(t.month),
          ]))
        .get();
  }
}
