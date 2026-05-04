import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/libraries/lab_reference_ranges_library.dart';
import 'package:lifeos/domain/models/health/lab_panel.dart';
import 'package:lifeos/features/health/providers/lab_results_provider.dart';
import 'package:lifeos/ui/screens/health/lab_results/add_lab_result_modal.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';

/// `/health/labs` — chronological list of lab panels (newest first).
class LabResultsScreen extends ConsumerWidget {
  const LabResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.lifeos;
    final panels = ref.watch(labPanelsProvider);

    return Scaffold(
      backgroundColor: t.bgPrimary,
      appBar: AppBar(
        backgroundColor: t.bgPrimary,
        elevation: 0,
        title: Text(
          'Lab Sonuçları',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        actions: [
          IconButton(
            tooltip: 'Yeni sonuç ekle',
            icon: const Icon(Icons.add),
            onPressed: () => _openAddModal(context, ref),
          ),
        ],
      ),
      body: panels.isEmpty
          ? _EmptyState(onAdd: () => _openAddModal(context, ref))
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpace.s4),
              itemCount: panels.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpace.s3),
              itemBuilder: (_, i) => _PanelTile(panel: panels[i]),
            ),
    );
  }

  Future<void> _openAddModal(BuildContext context, WidgetRef ref) async {
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.lifeos.bgPrimary,
      builder: (_) => const AddLabResultModal(),
    );
    if (created == true) {
      ref.read(labResultsRevisionProvider.notifier).state++;
    }
  }
}

class _PanelTile extends StatelessWidget {
  final LabPanel panel;
  const _PanelTile({required this.panel});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final dateStr =
        '${panel.sampleDate.year}-${_two(panel.sampleDate.month)}-${_two(panel.sampleDate.day)}';
    final panelLabel = _panelLabelTr(panel.panelType);
    return InkWell(
      onTap: () => context.push('/health/labs/panel/${panel.id}'),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpace.s4),
        decoration: BoxDecoration(
          color: t.bgElevated,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: t.line, width: 0.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(panelLabel,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    dateStr +
                        (panel.labName != null ? ' · ${panel.labName}' : ''),
                    style: AppTypography.mono(
                        size: 12, color: t.inkTertiary),
                  ),
                  const SizedBox(height: AppSpace.s2),
                  Text(
                    '${panel.resultIds.length} ölçüm',
                    style: AppTypography.label(color: t.inkSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: t.inkTertiary, size: 20),
          ],
        ),
      ),
    );
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.science_outlined, size: 64, color: t.inkTertiary),
            const SizedBox(height: AppSpace.s4),
            Text(
              'Henüz lab sonucu yok',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpace.s2),
            Text(
              'Kan tahlili sonuçlarını kaydet, '
              'zaman içinde değişimi izle, '
              'biyolojik yaş ve kardiyometabolik skoruna otomatik beslensin.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: t.inkSecondary),
            ),
            const SizedBox(height: AppSpace.s5),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('İlk sonucu ekle'),
            ),
          ],
        ),
      ),
    );
  }
}

String _panelLabelTr(String panelType) {
  switch (panelType) {
    case 'lipid':
      return 'Lipid Paneli';
    case 'metabolic':
      return 'Metabolik Panel';
    case 'cbc':
      return 'Tam Kan Sayımı';
    case 'thyroid':
      return 'Tiroid Paneli';
    case 'vitamins':
      return 'Vitamin / Mineral';
    case 'inflammation':
      return 'İnflamasyon';
    case 'hormones':
      return 'Hormon Paneli';
    case 'insulin':
      return 'İnsülin / Diyabet';
    default:
      return 'Özel Panel';
  }
}

const List<({String key, String label})> kPanelOptions = [
  (key: 'lipid', label: 'Lipid Paneli'),
  (key: 'metabolic', label: 'Metabolik Panel'),
  (key: 'cbc', label: 'Tam Kan Sayımı'),
  (key: 'thyroid', label: 'Tiroid Paneli'),
  (key: 'vitamins', label: 'Vitamin / Mineral'),
  (key: 'inflammation', label: 'İnflamasyon'),
  (key: 'hormones', label: 'Hormon Paneli'),
  (key: 'insulin', label: 'İnsülin / Diyabet'),
  (key: 'custom', label: 'Özel'),
];

/// Public access to panel-type → display label, used by sibling screens.
String panelLabelTr(String panelType) => _panelLabelTr(panelType);

/// All marker definitions in [kLabReferenceRanges] grouped by panel.
Map<String, List<LabReferenceRange>> markersByPanel() {
  final map = <String, List<LabReferenceRange>>{};
  for (final r in kLabReferenceRanges) {
    map.putIfAbsent(r.panel, () => []).add(r);
  }
  return map;
}
