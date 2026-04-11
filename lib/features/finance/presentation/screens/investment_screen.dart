import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/molecules/metric_card.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../../../../core/widgets/organisms/widget_grid.dart';

class InvestmentScreen extends ConsumerWidget {
  const InvestmentScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Yatirim Takibi'),
      floatingActionButton: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add)),
      body: ListView(padding: AppSpacing.screenPadding, children: [
        const WidgetGrid(children: [
          MetricCard(label: 'Toplam', value: '0', unit: 'TL', icon: Icons.trending_up, color: AppColors.primary),
          MetricCard(label: 'Kar/Zarar', value: '0', unit: 'TL', icon: Icons.show_chart, color: AppColors.success),
        ]),
        const SizedBox(height: AppSpacing.lg),
        const EmptyState(icon: Icons.pie_chart, title: 'Portfoy bos', description: 'Yatirim ekleyerek portfoyunu olustur.', actionLabel: 'Yatirim Ekle'),
      ]),
    );
  }
}
