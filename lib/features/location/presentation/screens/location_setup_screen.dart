import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class LocationSetupScreen extends ConsumerWidget {
  const LocationSetupScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Konum Ayarlari'),
      floatingActionButton: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add_location)),
      body: const Padding(padding: AppSpacing.screenPadding,
        child: EmptyState(icon: Icons.location_on, title: 'Konum yok', description: 'Geofence konumlari ekleyerek otomatik takip yap.')),
    );
  }
}
