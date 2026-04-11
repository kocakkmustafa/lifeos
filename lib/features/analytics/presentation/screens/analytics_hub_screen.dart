import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/molecules/chart_card.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/molecules/section_header.dart';

class AnalyticsHubScreen extends ConsumerWidget {
  const AnalyticsHubScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(length: 4, child: Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
          child: Text('Analiz', style: AppTypography.headlineLarge)),
        TabBar(
          tabs: const [Tab(text: 'Genel'), Tab(text: 'Korelasyon'), Tab(text: 'Gecen Yil'), Tab(text: 'Trend')],
          labelColor: AppColors.primary, unselectedLabelColor: AppColors.textTertiary, indicatorColor: AppColors.primary,
        ),
        Expanded(child: TabBarView(children: [
          // Genel
          ListView(padding: AppSpacing.screenPadding, children: [
            const SectionHeader(title: 'Life Score Trendi'),
            ChartCard(title: 'Son 7 Gun', data: const [65, 70, 68, 75, 72, 78, 80], color: AppColors.primary),
            const SizedBox(height: AppSpacing.md),
            ChartCard(title: 'Ruh Hali', data: const [5, 6, 7, 6, 8, 7, 9], color: AppColors.tertiary),
            const SizedBox(height: AppSpacing.md),
            ChartCard(title: 'Uyku (saat)', data: const [7, 6.5, 8, 7, 7.5, 6, 8], color: AppColors.info),
          ]),
          // Korelasyon
          const Center(child: EmptyState(icon: Icons.grid_on, title: 'Korelasyon Matrisi', description: 'Yeterli veri toplandikca korelasyonlar gorunecek.')),
          // Gecen Yil
          const Center(child: EmptyState(icon: Icons.history, title: 'Gecen Yil Bugun', description: '1 yillik veri toplandikca karsilastirma gorunecek.')),
          // Trend
          const Center(child: EmptyState(icon: Icons.trending_up, title: 'Trendler', description: 'Uzun donemli trendler burada gorunecek.')),
        ])),
      ])),
    ));
  }
}
