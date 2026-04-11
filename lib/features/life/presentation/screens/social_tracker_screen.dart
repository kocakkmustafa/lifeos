import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class SocialTrackerScreen extends ConsumerWidget {
  const SocialTrackerScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Sosyal Baglanti'),
      floatingActionButton: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.person_add)),
      body: const Padding(
        padding: AppSpacing.screenPadding,
        child: EmptyState(icon: Icons.people, title: 'Kisi ekle', description: 'Onemli kisilerini ekleyerek iletisim takibi yap.', actionLabel: 'Kisi Ekle'),
      ),
    );
  }
}
