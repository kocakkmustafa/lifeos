import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../providers/vault_providers.dart';

class VaultScreen extends ConsumerWidget {
  const VaultScreen({super.key});

  static const _categories = ['Tumu', 'Belgeler', 'Notlar', 'Medya', 'Saglik', 'Finans', 'Ozel'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(vaultItemsProvider);
    return DefaultTabController(length: _categories.length, child: Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBarCustom(title: 'Vault', bottom: TabBar(
        isScrollable: true,
        tabs: _categories.map((c) => Tab(text: c)).toList(),
        labelColor: AppColors.primary, unselectedLabelColor: AppColors.textTertiary, indicatorColor: AppColors.primary,
      )),
      floatingActionButton: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add)),
      body: itemsAsync.when(
        data: (items) => items.isEmpty
            ? const EmptyState(icon: Icons.lock, title: 'Vault bos', description: 'Belgelerinizi guvenle saklayin.', actionLabel: 'Ekle')
            : GridView.builder(
                padding: AppSpacing.screenPadding,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final item = items[i];
                  return AppCard(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.description, color: AppColors.primary, size: 32),
                    const SizedBox(height: AppSpacing.xs),
                    Text(item.title, style: AppTypography.labelMedium, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis),
                  ]));
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Hata')),
      ),
    ));
  }
}
