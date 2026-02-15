import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/app_refresh.dart';
import '../../../core/services/category_providers.dart';
import '../../../core/utils/date_keys.dart';

String _todayKey() {
  final now = DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${now.year}-${two(now.month)}-${two(now.day)}';
}

final todayProgressProvider = Provider<double>((ref) {
  ref.watch(appRefreshProvider);
  final key = _todayKey();
  final categories = ref.watch(categoriesProvider);
  if (categories.isEmpty) return 0.0;

  final entries = ref.watch(categoryEntriesByDateProvider(key));
  final doneIds = entries.map((e) => e.categoryId).toSet();
  return doneIds.length / categories.length;
});
