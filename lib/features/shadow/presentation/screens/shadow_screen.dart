import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../providers/shadow_providers.dart';

class ShadowScreen extends ConsumerWidget {
  const ShadowScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commitmentsAsync = ref.watch(activeCommitmentsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Golge Takip')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.tertiary,
        onPressed: () => _showAddCommitment(context, ref),
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: SafeArea(
        child: commitmentsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
          data: (commitments) {
            if (commitments.isEmpty) {
              return Center(
                child: Text(
                  'Henuz taahhut yok.\n+ butonuyla ekle.',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              );
            }

            final now = DateTime.now().toUtc();
            final dueItems =
                commitments.where((c) => c.reviewAt.isBefore(now)).toList();
            final upcomingItems =
                commitments.where((c) => !c.reviewAt.isBefore(now)).toList();

            return ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                if (dueItems.isNotEmpty) ...[
                  Text('Degerlendirme Bekleyenler',
                      style: AppTextStyles.titleMedium
                          .copyWith(color: AppColors.warning)),
                  const SizedBox(height: AppSpacing.sm),
                  ...dueItems.map((c) => _buildCommitmentCard(c, true)),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Text('Aktif Taahhutler',
                    style: AppTextStyles.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                if (upcomingItems.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Text(
                      'Tum taahhutler degerlendirme bekliyor.',
                      style: AppTextStyles.bodySmall,
                    ),
                  )
                else
                  ...upcomingItems.map((c) => _buildCommitmentCard(c, false)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCommitmentCard(Commitment commitment, bool isDue) {
    final dateFormat = DateFormat('dd MMM yyyy', 'tr');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        active: isDue,
        child: Row(
          children: [
            Icon(
              isDue ? Icons.warning_amber_rounded : Icons.track_changes,
              color: isDue ? AppColors.warning : AppColors.tertiary,
              size: 28,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    commitment.commitment,
                    style: AppTextStyles.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Degerlendirme: ${dateFormat.format(commitment.reviewAt)}',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCommitment(BuildContext context, WidgetRef ref) {
    final textController = TextEditingController();
    DateTime reviewDate = DateTime.now().toUtc().add(const Duration(days: 7));

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final dateFormat = DateFormat('dd MMM yyyy', 'tr');
          return Padding(
            padding: EdgeInsets.only(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              top: AppSpacing.lg,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Yeni Taahhut', style: AppTextStyles.titleMedium),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: textController,
                  autofocus: true,
                  style: AppTextStyles.bodyLarge,
                  decoration: InputDecoration(
                    hintText: 'Kendine ne soz veriyorsun?',
                    hintStyle: AppTextStyles.bodyMedium,
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: AppSpacing.md),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: reviewDate,
                      firstDate: DateTime.now(),
                      lastDate:
                          DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setSheetState(() => reviewDate = picked.toUtc());
                    }
                  },
                  child: GlassCard(
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            color: AppColors.secondary, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Degerlendirme: ${dateFormat.format(reviewDate)}',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.tertiary,
                      foregroundColor: AppColors.background,
                    ),
                    onPressed: () async {
                      if (textController.text.trim().isEmpty) return;
                      final userId =
                          await ref.read(currentUserIdProvider.future);
                      final now = DateTime.now().toUtc();
                      await ref.read(shadowDaoProvider).insertCommitment(
                            CommitmentsCompanion.insert(
                              userId: userId,
                              commitment: textController.text.trim(),
                              committedAt: now,
                              reviewAt: reviewDate,
                              createdAt: now,
                            ),
                          );
                      ref.invalidate(activeCommitmentsProvider);
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: const Text('Taahhut Et'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
