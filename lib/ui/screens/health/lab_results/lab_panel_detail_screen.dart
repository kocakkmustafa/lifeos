import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/domain/models/health/lab_result.dart';
import 'package:lifeos/features/health/providers/lab_results_provider.dart';
import 'package:lifeos/ui/screens/health/lab_results/lab_results_screen.dart'
    show panelLabelTr;
import 'package:lifeos/ui/screens/health/lab_results/widgets/lab_status_badge.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';

/// `/health/labs/panel/:id` — single panel breakdown with marker rows.
class LabPanelDetailScreen extends ConsumerWidget {
  final String panelId;
  const LabPanelDetailScreen({super.key, required this.panelId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.lifeos;
    final panels = ref.watch(labPanelsProvider);
    final panel = panels.where((p) => p.id == panelId).firstOrNull;
    final results = ref.watch(labPanelResultsProvider(panelId));

    if (panel == null) {
      return Scaffold(
        backgroundColor: t.bgPrimary,
        appBar: AppBar(backgroundColor: t.bgPrimary, elevation: 0),
        body: Center(
          child: Text('Panel bulunamadı.',
              style: Theme.of(context).textTheme.bodyMedium),
        ),
      );
    }

    final dateStr =
        '${panel.sampleDate.year}-${_two(panel.sampleDate.month)}-${_two(panel.sampleDate.day)}';

    return Scaffold(
      backgroundColor: t.bgPrimary,
      appBar: AppBar(
        backgroundColor: t.bgPrimary,
        elevation: 0,
        title: Text(
          panelLabelTr(panel.panelType),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        actions: [
          IconButton(
            tooltip: 'Sil',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.s4),
        children: [
          Text(
            dateStr + (panel.labName != null ? ' · ${panel.labName}' : ''),
            style: AppTypography.mono(size: 13, color: t.inkSecondary),
          ),
          if (panel.notes != null) ...[
            const SizedBox(height: AppSpace.s2),
            Text(panel.notes!,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: t.inkSecondary)),
          ],
          const SizedBox(height: AppSpace.s4),
          if (results.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.s4),
              child: Text(
                'Bu panele bağlı ölçüm yok.',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: t.inkTertiary),
              ),
            )
          else
            ...results.map((r) => _MarkerRow(result: r)),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Paneli sil?'),
        content: const Text(
            'Bu paneli ve içindeki tüm ölçümleri kalıcı olarak siler.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Vazgeç')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sil')),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(labResultsRepositoryProvider)
          .deletePanel(panelId);
      ref.read(labResultsRevisionProvider.notifier).state++;
      if (context.mounted) context.pop();
    }
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
}

class _MarkerRow extends ConsumerWidget {
  final LabResult result;
  const _MarkerRow({required this.result});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.lifeos;
    final repo = ref.watch(labResultsRepositoryProvider);
    final ref0 = repo.referenceFor(result.markerId);
    final status = parseLabStatus(result.status);

    return InkWell(
      onTap: () => context.push('/health/labs/marker/${result.markerId}'),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpace.s2),
        padding: const EdgeInsets.all(AppSpace.s3),
        decoration: BoxDecoration(
          color: t.bgElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: t.line, width: 0.5),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ref0?.nameTr ?? result.markerId,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w500),
                  ),
                  if (ref0 != null) ...[
                    const SizedBox(height: 2),
                    Text(ref0.nameEn,
                        style: AppTypography.mono(
                            size: 11, color: t.inkTertiary)),
                  ],
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${_fmt(result.value)} ${result.unit}',
                    style: AppTypography.mono(
                        size: 14,
                        weight: FontWeight.w600,
                        color: t.inkPrimary),
                  ),
                  if (status != null) ...[
                    const SizedBox(height: 4),
                    LabStatusBadge(status: status, dense: true),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _fmt(double v) {
    if (v == v.roundToDouble()) return v.toStringAsFixed(0);
    return v.toStringAsFixed(2);
  }
}
