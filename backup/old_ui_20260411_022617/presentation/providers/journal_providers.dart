import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../data/datasources/journal_dao.dart';

final journalDaoProvider = Provider<JournalDao>((ref) {
  return JournalDao(ref.watch(databaseProvider));
});

final journalEntriesProvider =
    FutureProvider<List<JournalEntry>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  return ref.watch(journalDaoProvider).getAllEntries(userId);
});
