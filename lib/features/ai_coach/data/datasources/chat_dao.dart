import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'chat_dao.g.dart';

@DriftAccessor(tables: [ChatMessages])
class ChatDao extends DatabaseAccessor<AppDatabase> with _$ChatDaoMixin {
  ChatDao(super.db);

  Future<List<ChatMessage>> getMessages(int userId, {int limit = 50}) {
    return (select(chatMessages)
          ..where((t) => t.userId.equals(userId))
          ..orderBy([(t) => OrderingTerm.desc(t.sentAt)])
          ..limit(limit))
        .get();
  }

  Future<int> insertMessage(ChatMessagesCompanion entry) {
    return into(chatMessages).insert(entry);
  }

  Future<int> todayMessageCount(int userId) async {
    final now = DateTime.now().toUtc();
    final dayStart = DateTime.utc(now.year, now.month, now.day);
    final rows = await (select(chatMessages)
          ..where((t) =>
              t.userId.equals(userId) &
              t.role.equals('user') &
              t.sentAt.isBiggerOrEqualValue(dayStart)))
        .get();
    return rows.length;
  }
}
