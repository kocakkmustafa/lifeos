import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/database_provider.dart';
import '../../data/dao/preferences_dao.dart';
import '../../data/dao/today_dao.dart';
import '../../domain/today/today_builder.dart';
import '../../domain/today/today_models.dart';

final preferencesDaoProvider = Provider<PreferencesDao>((ref) {
  return ref.watch(dataAppDatabaseProvider).preferencesDao;
});

final todayDaoProvider = Provider<TodayDao>((ref) {
  return ref.watch(dataAppDatabaseProvider).todayDao;
});

final todayBuilderProvider = Provider<TodayBuilder>((ref) {
  return TodayBuilder(
    ref.watch(preferencesDaoProvider),
    ref.watch(todayDaoProvider),
  );
});

final selectedDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

final todaySectionsProvider = StreamProvider<List<TodaySection>>((ref) {
  final date = ref.watch(selectedDateProvider);
  final builder = ref.watch(todayBuilderProvider);
  return builder.watchToday(date);
});
