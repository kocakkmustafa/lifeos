import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class PredictiveScreen extends ConsumerWidget {
  const PredictiveScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Tahminler'),
      body: const Padding(padding: AppSpacing.screenPadding,
        child: EmptyState(icon: Icons.warning_amber, title: 'Tahmin sistemi', description: 'Burnout riski ve performans tahminleri burada gorunecek.')),
    );
  }
}
