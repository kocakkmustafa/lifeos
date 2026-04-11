import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../../../home/presentation/providers/dashboard_providers.dart';

class RoutineListScreen extends ConsumerWidget {
  const RoutineListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routinesAsync = ref.watch(activeRoutinesProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Rutinler'),
      floatingActionButton: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add)),
      body: routinesAsync.when(
        data: (routines) => routines.isEmpty
            ? const EmptyState(icon: Icons.checklist, title: 'Rutin yok', actionLabel: 'Rutin Ekle')
            : ListView.builder(padding: AppSpacing.screenPadding, itemCount: routines.length, itemBuilder: (_, i) {
                final r = routines[i];
                return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.xs), child: AppCard(child: Row(children: [
                  Icon(Icons.check_circle_outline, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(r.title, style: AppTypography.bodyLarge)),
                ])));
              }),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Hata')),
      ),
    );
  }
}
