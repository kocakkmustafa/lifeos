import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_progress_bar.dart';
import '../../../../core/widgets/molecules/section_header.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class LifeScoreScreen extends ConsumerWidget {
  const LifeScoreScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Life Score'),
      body: ListView(padding: AppSpacing.screenPadding, children: [
        AppCard(elevation: CardElevation.high, child: Column(children: [
          AppCircularProgress(value: 0, size: 120, strokeWidth: 12,
            child: Text('0', style: AppTypography.monoLarge.copyWith(fontSize: 36))),
          const SizedBox(height: AppSpacing.sm),
          Text('Toplam Skor', style: AppTypography.titleSmall),
        ])),
        const SizedBox(height: AppSpacing.xl),
        const SectionHeader(title: 'Kategoriler'),
        _ScoreRow(label: 'Saglik', score: 0, color: AppColors.error),
        _ScoreRow(label: 'Finans', score: 0, color: AppColors.secondary),
        _ScoreRow(label: 'Aliskanlik', score: 0, color: AppColors.tertiary),
        _ScoreRow(label: 'Egitim', score: 0, color: AppColors.primary),
        _ScoreRow(label: 'Yasam', score: 0, color: AppColors.warning),
      ]),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.label, required this.score, required this.color});
  final String label; final double score; final Color color;
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: AppTypography.bodyLarge),
        Text('${score.round()}', style: AppTypography.mono.copyWith(color: color)),
      ]),
      const SizedBox(height: AppSpacing.xxs),
      AppProgressBar(value: score / 100, color: color),
    ])));
  }
}
