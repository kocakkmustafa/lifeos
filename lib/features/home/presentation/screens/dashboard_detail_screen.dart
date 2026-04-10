import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/widget_library.dart';
import 'add_widget_screen.dart';

class DashboardDetailScreen extends ConsumerStatefulWidget {
  const DashboardDetailScreen({super.key, required this.dashboard});

  final Dashboard dashboard;

  @override
  ConsumerState<DashboardDetailScreen> createState() =>
      _DashboardDetailScreenState();
}

class _DashboardDetailScreenState
    extends ConsumerState<DashboardDetailScreen> {
  bool _editMode = false;

  @override
  Widget build(BuildContext context) {
    final widgetsAsync =
        ref.watch(dashboardWidgetsProvider(widget.dashboard.id));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.dashboard.icon,
              style: const TextStyle(fontSize: 22),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(widget.dashboard.title),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              _editMode ? Icons.check : Icons.edit_outlined,
              color: _editMode ? AppColors.primary : AppColors.textSecondary,
            ),
            onPressed: () => setState(() => _editMode = !_editMode),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AddWidgetScreen(
                dashboardId: widget.dashboard.id,
              ),
            ),
          );
          ref.invalidate(dashboardWidgetsProvider(widget.dashboard.id));
        },
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: SafeArea(
        child: widgetsAsync.when(
          loading: () =>
              const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
          data: (widgets) {
            if (widgets.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.widgets_outlined,
                      size: 64,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Henüz widget yok.\n+ butonuyla ekle.',
                      style: AppTextStyles.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            if (_editMode) {
              return _EditModeList(
                widgets: widgets,
                dashboardId: widget.dashboard.id,
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.0,
              ),
              itemCount: widgets.length,
              itemBuilder: (context, i) => _WidgetCard(
                dashboardWidget: widgets[i],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WidgetCard extends StatelessWidget {
  const _WidgetCard({required this.dashboardWidget});

  final DashboardWidget dashboardWidget;

  @override
  Widget build(BuildContext context) {
    final config = _parseConfig(dashboardWidget.configJson);

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: _buildWidgetContent(dashboardWidget.widgetType, config),
    );
  }

  Map<String, dynamic> _parseConfig(String json) {
    try {
      return jsonDecode(json) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Widget _buildWidgetContent(
      String type, Map<String, dynamic> config) {
    return switch (type) {
      'metric' => MetricWidget(
          label: config['label'] as String? ?? 'Metrik',
          value: (config['value'] as num?)?.toDouble() ?? 0,
          trend: (config['trend'] as num?)?.toDouble(),
        ),
      'streak' => StreakWidget(
          days: config['days'] as int? ?? 0,
        ),
      'progress' => ProgressWidget(
          label: config['label'] as String? ?? 'İlerleme',
          percentage: (config['percentage'] as num?)?.toDouble() ?? 0,
        ),
      'checklist' => ChecklistWidget(
          items: (config['items'] as List<dynamic>?)
                  ?.cast<Map<String, dynamic>>()
                  .map((m) => ChecklistItem(
                        title: m['title'] as String? ?? '',
                        done: m['done'] as bool? ?? false,
                      ))
                  .toList() ??
              [],
        ),
      'chart' => ChartWidget(
          label: config['label'] as String? ?? 'Grafik',
          values: (config['values'] as List<dynamic>?)
                  ?.map((v) => (v as num).toDouble())
                  .toList() ??
              [],
        ),
      'countdown' => CountdownWidget(
          label: config['label'] as String? ?? 'Geri Sayım',
          targetDate: DateTime.tryParse(
                  config['targetDate'] as String? ?? '') ??
              DateTime.now().toUtc().add(const Duration(days: 30)),
        ),
      'habit_grid' => HabitGridWidget(
          label: config['label'] as String? ?? 'Alışkanlık',
          completedDays: (config['completedDays'] as List<dynamic>?)
                  ?.map((v) => v as int)
                  .toSet() ??
              {},
        ),
      'timer' => TimerWidget(
          label: config['label'] as String? ?? 'Zamanlayıcı',
        ),
      'custom_text' => CustomTextWidget(
          text: config['text'] as String? ?? '',
        ),
      _ => Center(
          child: Text('Bilinmeyen: $type',
              style: AppTextStyles.bodySmall),
        ),
    };
  }
}

class _EditModeList extends ConsumerWidget {
  const _EditModeList({
    required this.widgets,
    required this.dashboardId,
  });

  final List<DashboardWidget> widgets;
  final int dashboardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: widgets.length,
      onReorder: (oldIndex, newIndex) async {
        if (newIndex > oldIndex) newIndex--;
        final ids = widgets.map((w) => w.id).toList();
        final movedId = ids.removeAt(oldIndex);
        ids.insert(newIndex, movedId);
        await ref.read(dashboardDaoProvider).reorderWidgets(ids);
        ref.invalidate(dashboardWidgetsProvider(dashboardId));
      },
      itemBuilder: (context, i) {
        final w = widgets[i];
        return ListTile(
          key: ValueKey(w.id),
          leading: Icon(Icons.drag_handle, color: AppColors.textTertiary),
          title: Text(
            w.widgetType,
            style: AppTextStyles.titleSmall,
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
            onPressed: () async {
              await ref.read(dashboardDaoProvider).deleteWidget(w.id);
              ref.invalidate(dashboardWidgetsProvider(dashboardId));
            },
          ),
        );
      },
    );
  }
}
