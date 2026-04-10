import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../providers/vault_providers.dart';

const _categoryOptions = [
  'documents',
  'notes',
  'media',
  'tickets',
  'health',
  'finance',
  'custom',
];

const _categoryLabels = {
  'documents': 'Belgeler',
  'notes': 'Notlar',
  'media': 'Medya',
  'tickets': 'Biletler',
  'health': 'Saglik',
  'finance': 'Finans',
  'custom': 'Diger',
};

class VaultAddScreen extends ConsumerStatefulWidget {
  const VaultAddScreen({super.key});

  @override
  ConsumerState<VaultAddScreen> createState() => _VaultAddScreenState();
}

class _VaultAddScreenState extends ConsumerState<VaultAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _category = 'notes';
  List<String> _tags = [];
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _tagsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _parseTags(String raw) {
    setState(() {
      _tags = raw
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Yeni Oge Ekle')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              // Title
              Text('Baslik', style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              GlassCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: TextFormField(
                  controller: _titleCtrl,
                  style: AppTextStyles.bodyLarge,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Baslik gerekli'
                      : null,
                  decoration: InputDecoration(
                    hintText: 'Oge basligi',
                    hintStyle: AppTextStyles.bodySmall,
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Category chips
              Text('Kategori', style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: _categoryOptions.map((cat) {
                  final selected = _category == cat;
                  return ChoiceChip(
                    label: Text(_categoryLabels[cat] ?? cat),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    labelStyle: AppTextStyles.bodySmall.copyWith(
                      color: selected
                          ? AppColors.background
                          : AppColors.textPrimary,
                    ),
                    onSelected: (_) => setState(() => _category = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Tags
              Text('Etiketler', style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              GlassCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: TextField(
                  controller: _tagsCtrl,
                  style: AppTextStyles.bodyMedium,
                  decoration: InputDecoration(
                    hintText: 'kisisel, onemli (virgul ile ayir)',
                    hintStyle: AppTextStyles.bodySmall,
                    border: InputBorder.none,
                  ),
                  onChanged: _parseTags,
                ),
              ),
              if (_tags.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: _tags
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
              ],
              const SizedBox(height: AppSpacing.lg),

              // Notes
              Text('Notlar', style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              GlassCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: TextField(
                  controller: _notesCtrl,
                  style: AppTextStyles.bodyLarge,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: 'Ek notlar...',
                    hintStyle: AppTextStyles.bodySmall,
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // File attach placeholder
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Dosya ekleme yakinda')),
                    );
                  },
                  icon: const Icon(Icons.attach_file),
                  label: const Text('Dosya Ekle'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: BorderSide(color: AppColors.borderSubtle),
                    padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Save
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.background,
                          ),
                        )
                      : const Text('Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final userId = await ref.read(currentUserIdProvider.future);
      final dao = ref.read(vaultDaoProvider);

      await dao.insertItem(
        VaultItemsCompanion(
          userId: Value(userId),
          title: Value(_titleCtrl.text.trim()),
          category: Value(_category),
          tags: Value(jsonEncode(_tags)),
          notes: Value(_notesCtrl.text.trim().isEmpty
              ? null
              : _notesCtrl.text.trim()),
          createdAt: Value(DateTime.now().toUtc()),
        ),
      );

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kaydedilemedi: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
