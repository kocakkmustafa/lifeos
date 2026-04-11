import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/chat_dao.dart';

final chatDaoProvider = Provider<ChatDao>((ref) => ChatDao(ref.watch(databaseProvider)));

final chatMessagesProvider = FutureProvider.autoDispose<List<ChatMessage>>((ref) async {
  return ref.watch(chatDaoProvider).getMessages(1);
});
