import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/molecules/metric_card.dart';
import '../../../../core/widgets/molecules/section_header.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../../../../core/widgets/organisms/widget_grid.dart';
import 'breathing_exercise_screen.dart';
import 'gratitude_screen.dart';
import 'social_tracker_screen.dart';
import 'digital_detox_screen.dart';

class LifeDashboardScreen extends ConsumerWidget {
  const LifeDashboardScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Yasam'),
      body: ListView(padding: AppSpacing.screenPadding, children: [
        const WidgetGrid(children: [
          MetricCard(label: 'Sukran', value: '3', icon: Icons.favorite, color: AppColors.error),
          MetricCard(label: 'Nefes', value: '2', unit: 'seans', icon: Icons.air, color: AppColors.info),
          MetricCard(label: 'Sosyal', value: '5', unit: 'kisi', icon: Icons.people, color: AppColors.tertiary),
          MetricCard(label: 'Detoks', value: '4', unit: 'saat', icon: Icons.phone_android, color: AppColors.warning),
        ]),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeader(title: 'Moduller'),
        _NavTile(icon: Icons.air, title: 'Nefes Egzersizi', color: AppColors.info, onTap: () => _push(context, const BreathingExerciseScreen())),
        _NavTile(icon: Icons.favorite, title: 'Sukran Gunlugu', color: AppColors.error, onTap: () => _push(context, const GratitudeScreen())),
        _NavTile(icon: Icons.people, title: 'Sosyal Baglanti', color: AppColors.tertiary, onTap: () => _push(context, const SocialTrackerScreen())),
        _NavTile(icon: Icons.phone_android, title: 'Dijital Detoks', color: AppColors.warning, onTap: () => _push(context, const DigitalDetoxScreen())),
      ]),
    );
  }
  void _push(BuildContext ctx, Widget s) => Navigator.push(ctx, MaterialPageRoute<void>(builder: (_) => s));
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.title, required this.color, this.onTap});
  final IconData icon; final String title; final Color color; final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.xs), child: AppCard(onTap: onTap, child: Row(children: [
      Container(width: 36, height: 36, decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: AppSpacing.borderRadiusMd), child: Icon(icon, size: 20, color: color)),
      const SizedBox(width: AppSpacing.sm), Expanded(child: Text(title, style: AppTypography.bodyLarge)),
      Icon(Icons.chevron_right, color: AppColors.textTertiary),
    ])));
  }
}
