import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/atoms/app_button.dart';
import '../../../../core/widgets/atoms/app_text_field.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/molecules/metric_card.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../../../../core/widgets/organisms/widget_grid.dart';
import '../providers/health_providers.dart';

class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(nutritionLogsProvider);
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBarCustom(
          title: 'Beslenme',
          bottom: TabBar(
            tabs: const [Tab(text: 'Kahvalti'), Tab(text: 'Ogle'), Tab(text: 'Aksam'), Tab(text: 'Snack')],
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textTertiary,
            indicatorColor: AppColors.primary,
          ),
        ),
        body: TabBarView(
          children: List.generate(4, (_) => _MealTab(logsAsync: logsAsync)),
        ),
      ),
    );
  }
}

class _MealTab extends StatelessWidget {
  const _MealTab({required this.logsAsync});
  final AsyncValue<List<dynamic>> logsAsync;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        WidgetGrid(children: const [
          MetricCard(label: 'Kalori', value: '620', unit: 'kcal', icon: Icons.local_fire_department, color: AppColors.warning),
          MetricCard(label: 'Protein', value: '28', unit: 'g', icon: Icons.egg, color: AppColors.error),
          MetricCard(label: 'Karb', value: '65', unit: 'g', icon: Icons.grain, color: AppColors.primary),
          MetricCard(label: 'Yag', value: '22', unit: 'g', icon: Icons.water_drop, color: AppColors.tertiary),
        ]),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(hint: 'Yemek ara...', prefixIcon: Icons.search),
        const SizedBox(height: AppSpacing.sm),
        Row(children: [
          Expanded(child: AppButton(label: 'Barkod Tara', icon: Icons.qr_code_scanner, onPressed: () {}, variant: AppButtonVariant.secondary, size: 44)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: AppButton(label: 'Manuel Ekle', icon: Icons.add, onPressed: () {}, size: 44)),
        ]),
        const SizedBox(height: AppSpacing.lg),
        logsAsync.when(
          data: (logs) => logs.isEmpty
              ? const EmptyState(icon: Icons.restaurant, title: 'Henuz kayit yok')
              : const SizedBox.shrink(),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Center(child: Text('Hata')),
        ),
      ],
    );
  }
}
