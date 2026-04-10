import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../providers/vault_providers.dart';
import 'vault_add_screen.dart';
import 'vault_detail_screen.dart';

const _categories = [
  'Tumunu',
  'documents',
  'notes',
  'media',
  'tickets',
  'health',
  'finance',
];

const _categoryLabels = {
  'Tumunu': 'Tumu',
  'documents': 'Belgeler',
  'notes': 'Notlar',
  'media': 'Medya',
  'tickets': 'Biletler',
  'health': 'Saglik',
  'finance': 'Finans',
};

const _categoryIcons = {
  'documents': Icons.description,
  'notes': Icons.note,
  'media': Icons.image,
  'tickets': Icons.confirmation_number,
  'health': Icons.medical_services,
  'finance': Icons.account_balance_wallet,
};

class VaultScreen extends ConsumerStatefulWidget {
  const VaultScreen({super.key});

  @override
  ConsumerState<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends ConsumerState<VaultScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  String _searchQuery = '';
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _categories.length, vsync: this);
    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: _showSearch
            ? TextField(
                autofocus: true,
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Ara...',
                  hintStyle: AppTextStyles.bodySmall,
                  border: InputBorder.none,
                ),
                onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              )
            : const Text('Kasa'),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) _searchQuery = '';
              });
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textTertiary,
          tabs: _categories
              .map((c) => Tab(text: _categoryLabels[c] ?? c))
              .toList(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.background,
        onPressed: () async {
          await Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => const VaultAddScreen()),
          );
          ref.invalidate(vaultItemsProvider);
        },
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabCtrl,
          children: _categories.map((cat) {
            if (cat == 'Tumunu') {
              return _AllItemsTab(searchQuery: _searchQuery);
            }
            return _CategoryTab(
                category: cat, searchQuery: _searchQuery);
          }).toList(),
        ),
      ),
    );
  }
}

class _AllItemsTab extends ConsumerWidget {
  const _AllItemsTab({required this.searchQuery});

  final String searchQuery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(vaultItemsProvider);

    return itemsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Hata: $e')),
      data: (items) {
        final filtered = searchQuery.isEmpty
            ? items
            : items
                .where((i) =>
                    i.title.toLowerCase().contains(searchQuery) ||
                    (i.notes ?? '').toLowerCase().contains(searchQuery))
                .toList();

        if (filtered.isEmpty) {
          return _EmptyVault();
        }

        return _ItemsGrid(items: filtered);
      },
    );
  }
}

class _CategoryTab extends ConsumerWidget {
  const _CategoryTab({
    required this.category,
    required this.searchQuery,
  });

  final String category;
  final String searchQuery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(vaultByCategoryProvider(category));

    return itemsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Hata: $e')),
      data: (items) {
        final filtered = searchQuery.isEmpty
            ? items
            : items
                .where((i) =>
                    i.title.toLowerCase().contains(searchQuery) ||
                    (i.notes ?? '').toLowerCase().contains(searchQuery))
                .toList();

        if (filtered.isEmpty) {
          return _EmptyVault();
        }

        return _ItemsGrid(items: filtered);
      },
    );
  }
}

class _ItemsGrid extends StatelessWidget {
  const _ItemsGrid({required this.items});

  final List<VaultItem> items;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.85,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _VaultItemCard(item: items[i]),
    );
  }
}

class _VaultItemCard extends StatelessWidget {
  const _VaultItemCard({required this.item});

  final VaultItem item;

  @override
  Widget build(BuildContext context) {
    final icon = _categoryIcons[item.category] ?? Icons.folder;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => VaultDetailScreen(item: item),
          ),
        );
      },
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon / thumbnail area
            Expanded(
              child: Center(
                child: item.thumbnailPath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          item.thumbnailPath!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, e, st) =>
                              Icon(icon, size: 40, color: AppColors.secondary),
                        ),
                      )
                    : Icon(icon, size: 40, color: AppColors.secondary),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              item.title,
              style: AppTextStyles.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              _formatDate(item.createdAt),
              style: AppTextStyles.labelSmall,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
  }
}

class _EmptyVault extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline,
                  size: 48, color: AppColors.textTertiary),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Kasada henuz oge yok.\nSag alttaki butona dokunarak yeni bir oge ekle.',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
