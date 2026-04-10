import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../providers/dashboard_providers.dart';

class DashboardCard extends ConsumerWidget {
  const DashboardCard({
    super.key,
    required this.dashboard,
    required this.onTap,
  });

  final Dashboard dashboard;
  final VoidCallback onTap;

  Color _parseColor(String hex) {
    final buffer = StringBuffer();
    if (hex.startsWith('#')) buffer.write(hex.substring(1));
    if (buffer.length == 6) buffer.write('FF');
    // Rearrange: RRGGBBAA -> AARRGGBB
    final hexStr = buffer.toString();
    if (hexStr.length == 8) {
      final rgb = hexStr.substring(0, 6);
      final alpha = hexStr.substring(6, 8);
      return Color(int.parse('$alpha$rgb', radix: 16));
    }
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final widgetsAsync = ref.watch(dashboardWidgetsProvider(dashboard.id));
    final accentColor = _parseColor(dashboard.color);

    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: icon + title + widget count
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: accentColor.withValues(alpha: 0.2),
                  ),
                  child: Center(
                    child: Text(
                      dashboard.icon,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    dashboard.title,
                    style: AppTextStyles.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                widgetsAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (widgets) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMedium,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${widgets.length} widget',
                      style: AppTextStyles.labelSmall,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            // Body: mini widget preview grid
            widgetsAsync.when(
              loading: () => SizedBox(
                height: 48,
                child: Center(
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              ),
              error: (_, _) => const SizedBox.shrink(),
              data: (widgets) {
                if (widgets.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: Text(
                      'Widget ekle →',
                      style: AppTextStyles.bodySmall,
                    ),
                  );
                }
                final previewWidgets =
                    widgets.length > 3 ? widgets.sublist(0, 3) : widgets;
                return Row(
                  children: [
                    for (final w in previewWidgets) ...[
                      _MiniWidgetPreview(widget: w, color: accentColor),
                      if (w != previewWidgets.last)
                        const SizedBox(width: AppSpacing.sm),
                    ],
                    if (widgets.length > 3) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '+${widgets.length - 3}',
                        style: AppTextStyles.labelSmall,
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniWidgetPreview extends StatelessWidget {
  const _MiniWidgetPreview({required this.widget, required this.color});

  final DashboardWidget widget;
  final Color color;

  IconData _iconForType(String type) {
    return switch (type) {
      'metric' => Icons.show_chart,
      'streak' => Icons.local_fire_department,
      'progress' => Icons.donut_small,
      'checklist' => Icons.checklist,
      'chart' => Icons.insert_chart_outlined,
      'countdown' => Icons.timer,
      'habit_grid' => Icons.grid_on,
      'timer' => Icons.hourglass_empty,
      'custom_text' => Icons.text_fields,
      _ => Icons.widgets,
    };
  }

  String _labelForType(String type) {
    return switch (type) {
      'metric' => 'Metrik',
      'streak' => 'Seri',
      'progress' => 'İlerleme',
      'checklist' => 'Liste',
      'chart' => 'Grafik',
      'countdown' => 'Sayaç',
      'habit_grid' => 'Grid',
      'timer' => 'Zamanlayıcı',
      'custom_text' => 'Metin',
      _ => 'Widget',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _iconForType(widget.widgetType),
            size: 14,
            color: color,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            _labelForType(widget.widgetType),
            style: AppTextStyles.labelSmall.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
