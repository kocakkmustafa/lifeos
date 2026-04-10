import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';

class GratitudeScreen extends StatefulWidget {
  const GratitudeScreen({super.key});

  @override
  State<GratitudeScreen> createState() => _GratitudeScreenState();
}

class _GratitudeScreenState extends State<GratitudeScreen> {
  final _entry1 = TextEditingController();
  final _entry2 = TextEditingController();
  final _entry3 = TextEditingController();
  bool _saved = false;

  @override
  void dispose() {
    _entry1.dispose();
    _entry2.dispose();
    _entry3.dispose();
    super.dispose();
  }

  void _save() {
    if (_entry1.text.isEmpty &&
        _entry2.text.isEmpty &&
        _entry3.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('En az bir minnet yazisi ekle')),
      );
      return;
    }
    // TODO: persist via Drift DAO
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Kaydedildi'),
        backgroundColor: AppColors.success,
      ),
    );
    _entry1.clear();
    _entry2.clear();
    _entry3.clear();
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _saved = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Minnettarlik')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _buildHeader(),
            const SizedBox(height: AppSpacing.xl),
            _buildEntryField(
              controller: _entry1,
              index: 1,
              hint: 'Bugun icin minnettar oldugum bir sey...',
            ),
            const SizedBox(height: AppSpacing.md),
            _buildEntryField(
              controller: _entry2,
              index: 2,
              hint: 'Beni mutlu eden bir an...',
            ),
            const SizedBox(height: AppSpacing.md),
            _buildEntryField(
              controller: _entry3,
              index: 3,
              hint: 'Hayatimda deger verdigim bir sey...',
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildSaveButton(),
            const SizedBox(height: AppSpacing.xl),
            _buildPastEntries(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return GlassCard(
      child: Column(
        children: [
          const Text(
            '🙏',
            style: TextStyle(fontSize: 40),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Her gun uc minnet yazisi,\nhayatini degistirebilir.',
            style: AppTextStyles.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Bugune odaklan ve minnettar ol.',
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEntryField({
    required TextEditingController controller,
    required int index,
    required String hint,
  }) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Minnet #$index',
            style: AppTextStyles.titleSmall.copyWith(
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: controller,
            maxLines: 3,
            style: AppTextStyles.bodyLarge,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textDisabled,
              ),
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
                borderSide: const BorderSide(color: AppColors.primary),
              ),
              filled: true,
              fillColor: AppColors.surfaceLow,
              contentPadding: const EdgeInsets.all(AppSpacing.md),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: _saved ? AppColors.success : AppColors.primary,
          foregroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: _saved ? null : _save,
        icon: Icon(
          _saved ? Icons.check : Icons.save_outlined,
          color: AppColors.background,
        ),
        label: Text(
          _saved ? 'Kaydedildi' : 'Kaydet',
          style: AppTextStyles.titleMedium.copyWith(
            color: AppColors.background,
          ),
        ),
      ),
    );
  }

  Widget _buildPastEntries() {
    return GlassCard(
      child: Column(
        children: [
          Icon(
            Icons.history,
            color: AppColors.textTertiary,
            size: 32,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Gecmis kayitlar yakinda',
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Onceki minnet kayitlarin burada gorunecek.',
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
