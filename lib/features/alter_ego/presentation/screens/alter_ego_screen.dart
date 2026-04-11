import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class AlterEgoScreen extends ConsumerWidget {
  const AlterEgoScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Alter Ego'),
      floatingActionButton: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add)),
      body: const Padding(padding: AppSpacing.screenPadding,
        child: EmptyState(icon: Icons.face, title: 'Alter Ego olustur', description: 'Hedeflerine ulasmak icin ideal kisiligini tanimla.')),
    );
  }
}
