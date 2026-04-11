import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/journal_dao.dart';

final journalDaoProvider = Provider<JournalDao>((ref) => JournalDao(ref.watch(databaseProvider)));

final journalEntriesProvider = FutureProvider.autoDispose<List<JournalEntry>>((ref) async {
  return ref.watch(journalDaoProvider).getAllEntries(1);
});
