import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/vault_dao.dart';

final vaultDaoProvider = Provider<VaultDao>((ref) => VaultDao(ref.watch(databaseProvider)));

final vaultItemsProvider = FutureProvider.autoDispose<List<VaultItem>>((ref) async {
  return ref.watch(vaultDaoProvider).getItems(1);
});
