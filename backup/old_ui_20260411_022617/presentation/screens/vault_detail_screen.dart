import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../providers/vault_providers.dart';

const _categoryLabels = {
  'documents': 'Belgeler',
  'notes': 'Notlar',
  'media': 'Medya',
  'tickets': 'Biletler',
  'health': 'Saglik',
  'finance': 'Finans',
  'custom': 'Diger',
};

const _categoryIcons = {
  'documents': Icons.description,
  'notes': Icons.note,
  'media': Icons.image,
  'tickets': Icons.confirmation_number,
  'health': Icons.medical_services,
  'finance': Icons.account_balance_wallet,
};

class VaultDetailScreen extends ConsumerWidget {
  const VaultDetailScreen({super.key, required this.item});

  final VaultItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icon = _categoryIcons[item.category] ?? Icons.folder;
    final categoryLabel = _categoryLabels[item.category] ?? item.category;

    List<String> tags = [];
    try {
      tags = (jsonDecode(item.tags) as List).cast<String>();
    } catch (_) {}

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detay'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: AppColors.textPrimary),
            onPressed: () {
              // TODO: Navigate to edit screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Duzenleme yakinda')),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.delete, color: AppColors.danger),
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image / icon header
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLow,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: item.filePath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            item.filePath!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, e, st) =>
                                Icon(icon, size: 48, color: AppColors.secondary),
                          ),
                        )
                      : Icon(icon, size: 48, color: AppColors.secondary),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Title
              Text(item.title, style: AppTextStyles.headlineLarge),
              const SizedBox(height: AppSpacing.sm),

              // Category
              GlassCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 16, color: AppColors.secondary),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      categoryLabel,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.secondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Tags
              if (tags.isNotEmpty) ...[
                Text('Etiketler', style: AppTextStyles.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: tags
                      .map((tag) => Chip(
                            label: Text(tag,
                                style: AppTextStyles.labelSmall
                                    .copyWith(color: AppColors.textPrimary)),
                            backgroundColor: AppColors.surfaceMedium,
                            side:
                                BorderSide(color: AppColors.borderSubtle),
                          ))
                      .toList(),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],

              // Notes
              if (item.notes != null && item.notes!.isNotEmpty) ...[
                Text('Notlar', style: AppTextStyles.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                GlassCard(
                  child: Text(item.notes!, style: AppTextStyles.bodyLarge),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],

              // Date
              Row(
                children: [
                  Icon(Icons.calendar_today,
                      size: 14, color: AppColors.textTertiary),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    _formatDate(item.createdAt),
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Sil', style: AppTextStyles.titleMedium),
        content: Text(
          'Bu ogeyi silmek istediginizden emin misiniz?',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgec'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Sil',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(vaultDaoProvider).deleteItem(item.id);
      ref.invalidate(vaultItemsProvider);
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}
