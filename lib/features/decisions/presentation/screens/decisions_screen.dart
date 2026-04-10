import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/ai/gemma_service.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../providers/decisions_providers.dart';

const _areaOptions = {
  'finance': 'Finans',
  'career': 'Kariyer',
  'health': 'Saglik',
  'relationship': 'Iliski',
};

class DecisionsScreen extends ConsumerStatefulWidget {
  const DecisionsScreen({super.key});

  @override
  ConsumerState<DecisionsScreen> createState() => _DecisionsScreenState();
}

class _DecisionsScreenState extends ConsumerState<DecisionsScreen> {
  final _titleController = TextEditingController();
  final _contextController = TextEditingController();
  String _selectedArea = 'finance';
  bool _isAnalyzing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final decisionsAsync = ref.watch(decisionsProvider);
    final pendingAsync = ref.watch(pendingReviewsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Kararlar')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.background,
        onPressed: _showAddSheet,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Karar Arsivi', style: AppTextStyles.headlineMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Aldgin kararlar ve AI analizleri.',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),

              // Pending reviews
              pendingAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (pending) {
                  if (pending.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bekleyen Analizler',
                          style: AppTextStyles.titleMedium),
                      const SizedBox(height: AppSpacing.sm),
                      ...pending.map((d) => _PendingReviewCard(
                            decision: d,
                            isAnalyzing: _isAnalyzing,
                            onAnalyze: () => _analyzeDecision(d),
                          )),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  );
                },
              ),

              // All decisions
              Text('Tum Kararlar', style: AppTextStyles.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              decisionsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Hata: $e')),
                data: (decisions) {
                  if (decisions.isEmpty) {
                    return GlassCard(
                      child: Center(
                        child: Text(
                          'Henuz karar kaydedilmedi.',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: decisions
                        .map((d) => Padding(
                              padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm),
                              child: _DecisionCard(decision: d),
                            ))
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddSheet() {
    _titleController.clear();
    _contextController.clear();
    _selectedArea = 'finance';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Yeni Karar', style: AppTextStyles.headlineMedium),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _titleController,
                style: AppTextStyles.bodyLarge,
                decoration: InputDecoration(
                  hintText: 'Karar basligi',
                  hintStyle: AppTextStyles.bodyMedium,
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('Alan', style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: _areaOptions.entries.map((entry) {
                  final selected = _selectedArea == entry.key;
                  return ChoiceChip(
                    label: Text(entry.value),
                    selected: selected,
                    selectedColor:
                        AppColors.primary.withValues(alpha: 0.2),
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
                    onSelected: (_) =>
                        setSheetState(() => _selectedArea = entry.key),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _contextController,
                style: AppTextStyles.bodyMedium,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Bagla (neden bu karari aldin?)',
                  hintStyle: AppTextStyles.bodySmall,
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => _saveDecision(ctx),
                  child: Text(
                    'Kaydet',
                    style: AppTextStyles.titleMedium
                        .copyWith(color: AppColors.background),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveDecision(BuildContext ctx) async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    final userId = await ref.read(currentUserIdProvider.future);
    final dao = ref.read(decisionsDaoProvider);

    await dao.insertDecision(
      DecisionsCompanion.insert(
        userId: userId,
        title: title,
        area: _selectedArea,
        context: Value(_contextController.text.trim().isEmpty
            ? null
            : _contextController.text.trim()),
        decidedAt: DateTime.now().toUtc(),
        createdAt: DateTime.now().toUtc(),
      ),
    );

    ref.invalidate(decisionsProvider);
    ref.invalidate(pendingReviewsProvider);

    if (ctx.mounted) Navigator.of(ctx).pop();
  }

  Future<void> _analyzeDecision(Decision decision) async {
    setState(() => _isAnalyzing = true);

    try {
      final prompt =
          'Kullanici su karari aldi: "${decision.title}" (Alan: ${decision.area}). '
          'Baglam: ${decision.context ?? "belirtilmemis"}. '
          'Bu kararin olasi sonuclarini ve riskleri kisa analiz et.';

      final analysis = await GemmaService.instance.generate(prompt);

      final dao = ref.read(decisionsDaoProvider);
      await dao.updateDecision(
        DecisionsCompanion(
          id: Value(decision.id),
          userId: Value(decision.userId),
          title: Value(decision.title),
          area: Value(decision.area),
          context: Value(decision.context),
          decidedAt: Value(decision.decidedAt),
          outcomeNotes: Value(decision.outcomeNotes),
          aiAnalysis: Value(analysis),
          createdAt: Value(decision.createdAt),
        ),
      );

      ref.invalidate(decisionsProvider);
      ref.invalidate(pendingReviewsProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Analiz yapilamadi')),
        );
      }
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }
}

class _PendingReviewCard extends StatelessWidget {
  const _PendingReviewCard({
    required this.decision,
    required this.isAnalyzing,
    required this.onAnalyze,
  });

  final Decision decision;
  final bool isAnalyzing;
  final VoidCallback onAnalyze;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: GlassCard(
        active: true,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(decision.title, style: AppTextStyles.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _areaOptions[decision.area] ?? decision.area,
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
            isAnalyzing
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : TextButton(
                    onPressed: onAnalyze,
                    child: Text(
                      'Analiz Et',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _DecisionCard extends StatelessWidget {
  const _DecisionCard({required this.decision});

  final Decision decision;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _areaOptions[decision.area] ?? decision.area,
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.secondary),
                ),
              ),
              const Spacer(),
              Text(
                '${decision.decidedAt.day}.${decision.decidedAt.month}.${decision.decidedAt.year}',
                style: AppTextStyles.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(decision.title, style: AppTextStyles.titleSmall),
          if (decision.context != null && decision.context!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(decision.context!, style: AppTextStyles.bodySmall),
          ],
          if (decision.aiAnalysis != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Analizi',
                    style: AppTextStyles.labelSmall
                        .copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(decision.aiAnalysis!, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
