import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/ai/gemma_service.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../providers/journal_providers.dart';

const _moodEmojis = ['😢', '😔', '😐', '😊', '😁'];

class JournalEntryScreen extends ConsumerStatefulWidget {
  const JournalEntryScreen({super.key, this.initialDate});

  final DateTime? initialDate;

  @override
  ConsumerState<JournalEntryScreen> createState() =>
      _JournalEntryScreenState();
}

class _JournalEntryScreenState extends ConsumerState<JournalEntryScreen> {
  final _textCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();

  String _type = 'text'; // text, voice
  int _selectedMood = 2; // index into _moodEmojis (0-4)
  List<String> _tags = [];
  bool _saving = false;
  String? _aiSummary;
  String? _aiInsight;

  @override
  void dispose() {
    _textCtrl.dispose();
    _tagsCtrl.dispose();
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
      appBar: AppBar(title: const Text('Yeni Kayit')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // Type selector
            Text('Tur', style: AppTextStyles.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                _typeChip('Yazi', 'text', Icons.edit_note),
                const SizedBox(width: AppSpacing.sm),
                _typeChip('Ses', 'voice', Icons.mic),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Voice stub message
            if (_type == 'voice') ...[
              GlassCard(
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        color: AppColors.warning, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Ses kaydi yakinda kullanilabilir olacak.',
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.warning),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Text input
            Text('Gunluk', style: AppTextStyles.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            GlassCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: TextField(
                controller: _textCtrl,
                style: AppTextStyles.bodyLarge,
                maxLines: 8,
                decoration: InputDecoration(
                  hintText: 'Bugun neler yasadin?',
                  hintStyle: AppTextStyles.bodySmall,
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Tags input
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
                  hintText: 'spor, okuma, is (virgul ile ayir)',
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
                          side: BorderSide(color: AppColors.borderSubtle),
                        ))
                    .toList(),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),

            // Mood selector
            Text('Ruh Hali', style: AppTextStyles.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            GlassCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(_moodEmojis.length, (i) {
                  final selected = _selectedMood == i;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedMood = i),
                    child: Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: selected
                          ? BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  AppColors.primary.withValues(alpha: 0.2),
                              border: Border.all(
                                  color: AppColors.primary, width: 2),
                            )
                          : null,
                      child: Text(
                        _moodEmojis[i],
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Save button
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

            // AI Summary after save
            if (_aiSummary != null) ...[
              const SizedBox(height: AppSpacing.lg),
              GlassCard(
                active: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome,
                            size: 18, color: AppColors.tertiary),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'AI Ozet',
                          style: AppTextStyles.titleSmall
                              .copyWith(color: AppColors.tertiary),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(_aiSummary!, style: AppTextStyles.bodyMedium),
                  ],
                ),
              ),
            ],
            if (_aiInsight != null) ...[
              const SizedBox(height: AppSpacing.sm),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline,
                            size: 18, color: AppColors.secondary),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Icgoru',
                          style: AppTextStyles.titleSmall
                              .copyWith(color: AppColors.secondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(_aiInsight!, style: AppTextStyles.bodyMedium),
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  Widget _typeChip(String label, String value, IconData icon) {
    final selected = _type == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _type = value),
        child: GlassCard(
          active: selected,
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 18,
                  color:
                      selected ? AppColors.primary : AppColors.textTertiary),
              const SizedBox(width: AppSpacing.sm),
              Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lutfen bir seyler yazin')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final userId = await ref.read(currentUserIdProvider.future);
      final dao = ref.read(journalDaoProvider);
      final now = widget.initialDate ?? DateTime.now();

      await dao.insertEntry(
        JournalEntriesCompanion.insert(
          userId: userId,
          year: now.year,
          month: now.month,
          narrative: text,
          createdAt: DateTime.now().toUtc(),
        ),
      );

      // Generate AI summary
      final summaryPrompt =
          'Bu gunluk kaydini ozetle (3 cumle):\n\n$text';
      final insightPrompt =
          'Bu gunluk kaydinden bir icgoru cikar (1 cumle):\n\n$text';

      final results = await Future.wait([
        GemmaService.instance.generate(summaryPrompt),
        GemmaService.instance.generate(insightPrompt),
      ]);

      ref.invalidate(journalEntriesProvider);

      if (mounted) {
        setState(() {
          _aiSummary = results[0];
          _aiInsight = results[1];
          _saving = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kaydedilemedi: $e')),
        );
        setState(() => _saving = false);
      }
    }
  }
}
