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
import '../providers/alter_ego_providers.dart';

const _availableTraits = [
  'Disiplinli',
  'Yaratici',
  'Cesur',
  'Sabırli',
  'Stratejik',
  'Empatik',
  'Kararli',
  'Merakli',
];

const _toneOptions = {
  'inspiring': 'Ilham verici',
  'strict': 'Sert',
  'kind': 'Nazik',
  'pragmatic': 'Pragmatik',
};

class AlterEgoScreen extends ConsumerStatefulWidget {
  const AlterEgoScreen({super.key});

  @override
  ConsumerState<AlterEgoScreen> createState() => _AlterEgoScreenState();
}

class _AlterEgoScreenState extends ConsumerState<AlterEgoScreen> {
  final _nameController = TextEditingController();
  final _selectedTraits = <String>{};
  String _selectedTone = 'inspiring';
  int? _existingId;
  bool _loaded = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _loadExisting(AlterEgo ego) {
    if (_loaded) return;
    _loaded = true;
    _nameController.text = ego.name;
    _selectedTone = ego.tone;
    _existingId = ego.id;
    try {
      final traits = (jsonDecode(ego.traits) as List).cast<String>();
      _selectedTraits.addAll(traits);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final egoAsync = ref.watch(activeEgoProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Alter Ego')),
      body: SafeArea(
        child: egoAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
          data: (ego) {
            if (ego != null) _loadExisting(ego);
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kisisel AI Karakterin',
                      style: AppTextStyles.headlineMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Sana rehberlik edecek bir alter ego olustur.',
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Name
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Isim', style: AppTextStyles.titleSmall),
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          controller: _nameController,
                          style: AppTextStyles.bodyLarge,
                          decoration: InputDecoration(
                            hintText: 'Alter ego ismi',
                            hintStyle: AppTextStyles.bodyMedium,
                            border: InputBorder.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Traits
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ozellikler (3-5 sec)',
                            style: AppTextStyles.titleSmall),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: _availableTraits.map((trait) {
                            final selected = _selectedTraits.contains(trait);
                            return FilterChip(
                              label: Text(trait),
                              selected: selected,
                              selectedColor:
                                  AppColors.primary.withValues(alpha: 0.2),
                              checkmarkColor: AppColors.primary,
                              backgroundColor: AppColors.surfaceLow,
                              side: BorderSide(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.borderSubtle,
                              ),
                              labelStyle: AppTextStyles.bodySmall.copyWith(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                              onSelected: (value) {
                                setState(() {
                                  if (value) {
                                    if (_selectedTraits.length < 5) {
                                      _selectedTraits.add(trait);
                                    }
                                  } else {
                                    _selectedTraits.remove(trait);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Tone
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Konusma Tonu', style: AppTextStyles.titleSmall),
                        const SizedBox(height: AppSpacing.sm),
                        ..._toneOptions.entries.map((entry) {
                          final isSelected = _selectedTone == entry.key;
                          return Padding(
                            padding: const EdgeInsets.only(
                                bottom: AppSpacing.xs),
                            child: Material(
                              color: Colors.transparent,
                              child: ListTile(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppColors.secondary
                                        : AppColors.borderSubtle,
                                  ),
                                ),
                                tileColor: isSelected
                                    ? AppColors.secondary
                                        .withValues(alpha: 0.1)
                                    : Colors.transparent,
                                title: Text(
                                  entry.value,
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    color: isSelected
                                        ? AppColors.secondary
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                trailing: isSelected
                                    ? const Icon(Icons.check_circle,
                                        color: AppColors.secondary)
                                    : null,
                                onTap: () =>
                                    setState(() => _selectedTone = entry.key),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Save button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.background,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _save,
                      child: Text(
                        _existingId != null ? 'Guncelle' : 'Olustur',
                        style: AppTextStyles.titleMedium
                            .copyWith(color: AppColors.background),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    if (_selectedTraits.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('En az 3 ozellik sec')),
      );
      return;
    }

    final userId = await ref.read(currentUserIdProvider.future);
    final traitsJson = jsonEncode(_selectedTraits.toList());
    final dao = ref.read(alterEgoDaoProvider);

    if (_existingId != null) {
      await dao.updateEgo(
        AlterEgosCompanion(
          id: Value(_existingId!),
          userId: Value(userId),
          name: Value(name),
          traits: Value(traitsJson),
          tone: Value(_selectedTone),
          isActive: const Value(true),
          createdAt: Value(DateTime.now().toUtc()),
        ),
      );
    } else {
      await dao.insertEgo(
        AlterEgosCompanion.insert(
          userId: userId,
          name: name,
          traits: traitsJson,
          tone: _selectedTone,
          createdAt: DateTime.now().toUtc(),
        ),
      );
    }

    ref.invalidate(activeEgoProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              _existingId != null ? 'Alter ego guncellendi' : 'Alter ego olusturuldu'),
        ),
      );
    }
  }
}
