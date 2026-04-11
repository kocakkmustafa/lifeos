import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class ShadowScreen extends ConsumerWidget {
  const ShadowScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Taahhut Takibi'),
      body: const Padding(padding: AppSpacing.screenPadding,
        child: EmptyState(icon: Icons.track_changes, title: 'Taahhut yok', description: 'Kendine verdigi sozleri takip et.')),
    );
  }
}
