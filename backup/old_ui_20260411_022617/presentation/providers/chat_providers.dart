import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../../today/data/datasources/today_dao.dart';
import '../../../health/data/datasources/health_dao.dart';
import '../../../finance/data/datasources/finance_dao.dart';
import '../../data/datasources/chat_dao.dart';
import '../../domain/usecases/build_chat_context.dart';

final chatDaoProvider = Provider<ChatDao>((ref) {
  return ChatDao(ref.watch(databaseProvider));
});

final chatMessagesProvider =
    FutureProvider<List<ChatMessage>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  return ref.watch(chatDaoProvider).getMessages(userId);
});

final dailyMessageCountProvider = FutureProvider<int>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  return ref.watch(chatDaoProvider).todayMessageCount(userId);
});

final chatContextBuilderProvider = Provider<BuildChatContext>((ref) {
  final db = ref.watch(databaseProvider);
  return BuildChatContext(
    TodayDao(db),
    HealthDao(db),
    FinanceDao(db),
  );
});
