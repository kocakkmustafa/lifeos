import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../providers/dashboard_providers.dart';

class CreateDashboardScreen extends ConsumerStatefulWidget {
  const CreateDashboardScreen({super.key});

  @override
  ConsumerState<CreateDashboardScreen> createState() =>
      _CreateDashboardScreenState();
}

class _CreateDashboardScreenState
    extends ConsumerState<CreateDashboardScreen> {
  final _titleController = TextEditingController();
  String _selectedIcon = '📋';
  String _selectedColor = '#4ade80';
  bool _saving = false;

  static const _emojis = [
    '📋', '🏠', '💪', '💰', '📚', '🧠', '❤️', '🎯',
    '⭐', '🔥', '🌱', '🎨', '🏃', '💡', '🔔', '📊',
    '🎵', '☕', '🍎', '💤', '🧘', '✈️', '🎮', '🐾',
  ];

  static const _presetColors = [
    '#4ade80', // green
    '#60a5fa', // blue
    '#e879f9', // purple
    '#fbbf24', // yellow
    '#ef4444', // red
    '#38bdf8', // sky
  ];

  Color _hexToColor(String hex) {
    final cleaned = hex.replaceFirst('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Yeni Pano')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text('Başlık', style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _titleController,
                autofocus: true,
                style: AppTextStyles.bodyLarge,
                decoration: InputDecoration(
                  hintText: 'Pano adını gir...',
                  hintStyle: AppTextStyles.bodyMedium,
                  filled: true,
                  fillColor: AppColors.surfaceLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.borderSubtle),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.borderSubtle),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.borderActive),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Emoji picker
              Text('İkon', style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              GlassCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: _emojis.map((emoji) {
                    final selected = emoji == _selectedIcon;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedIcon = emoji),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary.withValues(alpha: 0.2)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: selected
                              ? Border.all(color: AppColors.primary, width: 2)
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 22),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Color picker
              Text('Renk', style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: _presetColors.map((hex) {
                  final selected = hex == _selectedColor;
                  final color = _hexToColor(hex);
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _selectedColor = hex),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(
                                  color: AppColors.textPrimary,
                                  width: 3,
                                )
                              : null,
                        ),
                        child: selected
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.background,
                          ),
                        )
                      : Text(
                          'Kaydet',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: AppColors.background,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Başlık boş olamaz')),
      );
      return;
    }

    setState(() => _saving = true);

    final userId = await ref.read(currentUserIdProvider.future);
    await ref.read(dashboardDaoProvider).insertDashboard(
          DashboardsCompanion.insert(
            userId: userId,
            title: title,
            icon: Value(_selectedIcon),
            color: Value(_selectedColor),
            createdAt: DateTime.now().toUtc(),
          ),
        );

    ref.invalidate(dashboardsProvider);

    if (mounted) Navigator.of(context).pop();
  }
}
