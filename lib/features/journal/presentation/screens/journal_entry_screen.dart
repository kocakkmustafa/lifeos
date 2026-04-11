import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_button.dart';
import '../../../../core/widgets/atoms/app_text_field.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class JournalEntryScreen extends ConsumerStatefulWidget {
  const JournalEntryScreen({super.key});
  @override
  ConsumerState<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends ConsumerState<JournalEntryScreen> {
  final _contentC = TextEditingController();
  String? _selectedMood;
  static const _moods = ['😊', '😌', '😐', '😔', '😤', '😰', '🥳'];

  @override
  void dispose() { _contentC.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBarCustom(title: 'Yeni Yazi', actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Kaydet')),
      ]),
      body: ListView(padding: AppSpacing.screenPadding, children: [
        Text('Ruh Hali', style: AppTypography.labelMedium),
        const SizedBox(height: AppSpacing.xs),
        Wrap(spacing: AppSpacing.xs, children: _moods.map((m) => GestureDetector(
          onTap: () => setState(() => _selectedMood = m),
          child: Container(
            width: 44, height: 44,
            decoration: BoxDecoration(shape: BoxShape.circle, color: _selectedMood == m ? AppColors.primarySurface : Colors.transparent,
              border: Border.all(color: _selectedMood == m ? AppColors.primary : AppColors.border)),
            child: Center(child: Text(m, style: const TextStyle(fontSize: 22))),
          ),
        )).toList()),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(controller: _contentC, hint: 'Bugunu anlat...', maxLines: 12),
        const SizedBox(height: AppSpacing.xl),
        AppButton(label: 'Kaydet', onPressed: () => Navigator.pop(context)),
      ]),
    );
  }
}
