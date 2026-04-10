import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/ai/gemma_service.dart';
import '../../data/datasources/today_dao.dart';
import '../../data/repositories/today_repository_impl.dart';
import '../../domain/entities/today_entry.dart';
import '../../domain/repositories/today_repository.dart';
import '../../domain/usecases/get_today_entry.dart';
import '../../domain/usecases/save_today_entry.dart';

/// Current user ID. For now returns first user.
final currentUserIdProvider = FutureProvider<int>((ref) async {
  final db = ref.watch(databaseProvider);
  final users = await db.select(db.users).get();
  if (users.isEmpty) return -1;
  return users.first.id;
});

final todayDaoProvider = Provider<TodayDao>((ref) {
  return TodayDao(ref.watch(databaseProvider));
});

final todayRepositoryProvider = Provider<TodayRepository>((ref) {
  return TodayRepositoryImpl(ref.watch(todayDaoProvider));
});

final saveTodayEntryProvider = Provider<SaveTodayEntry>((ref) {
  return SaveTodayEntry(ref.watch(todayRepositoryProvider));
});

final getTodayEntryProvider = Provider<GetTodayEntry>((ref) {
  return GetTodayEntry(ref.watch(todayRepositoryProvider));
});

/// Today's entry for current user.
final todayEntryProvider = FutureProvider<TodayEntry?>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return null;
  final getEntry = ref.watch(getTodayEntryProvider);
  return getEntry(userId, DateTime.now().toUtc());
});

/// Current streak.
final streakProvider = FutureProvider<int>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return 0;
  return ref.watch(todayRepositoryProvider).getStreak(userId);
});

/// Gemma service provider.
final gemmaServiceProvider = Provider<GemmaService>((ref) {
  return GemmaService.instance;
});
