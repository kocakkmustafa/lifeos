import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../data/datasources/vault_dao.dart';

/// DAO provider for vault items.
final vaultDaoProvider = Provider<VaultDao>((ref) {
  return VaultDao(ref.watch(databaseProvider));
});

/// All vault items for the current user.
final vaultItemsProvider =
    FutureProvider<List<VaultItem>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  return ref.watch(vaultDaoProvider).getItems(userId);
});

/// Vault items filtered by category.
final vaultByCategoryProvider =
    FutureProvider.family<List<VaultItem>, String>((ref, category) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  return ref.watch(vaultDaoProvider).getByCategory(userId, category);
});
