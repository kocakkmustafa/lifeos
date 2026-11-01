// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/common/back_fab.dart';
import 'package:lifeos/features/export/presentation/export_providers.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filters = ref.watch(exportFiltersProvider);
    final preview = ref.watch(exportPreviewProvider);
    final exportState = ref.watch(exportControllerProvider);
    final categories = ref.watch(allTrackersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.exportTitle),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // v2 L6 WP3 — "kilitlenme yok" anlatısı (your_data_screen'deki
          // aynı vaadin dışa-aktarım tarafı).
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(l10n.exportNoLockInIntro),
          ),
          _sectionTitle(l10n.exportSectionFormat),
          const SizedBox(height: 8),
          SegmentedButton<ExportFormat>(
            segments: const [
              ButtonSegment(value: ExportFormat.csv, label: Text('CSV')),
              ButtonSegment(value: ExportFormat.json, label: Text('JSON')),
            ],
            selected: {filters.format},
            onSelectionChanged: (value) =>
                ref.read(exportFiltersProvider.notifier).setFormat(value.first),
          ),
          const SizedBox(height: 16),
          _sectionTitle(l10n.exportSectionCategory),
          const SizedBox(height: 8),
          DropdownButtonFormField<String?>(
            initialValue: filters.categoryId,
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(l10n.exportAllCategories),
              ),
              ...categories.map(
                (c) => DropdownMenuItem(
                  value: c.id,
                  child: Text(
                    c.isArchived
                        ? l10n.exportCategoryArchivedSuffix(c.title)
                        : c.title,
                  ),
                ),
              ),
            ],
            onChanged: (value) =>
                ref.read(exportFiltersProvider.notifier).setCategoryId(value),
            decoration: InputDecoration(labelText: l10n.exportFieldCategory),
          ),
          const SizedBox(height: 16),
          _sectionTitle(l10n.exportSectionDateRange),
          const SizedBox(height: 8),
          _rangeChips(context, filters),
          if (filters.rangePreset == ExportRangePreset.custom) ...[
            const SizedBox(height: 8),
            _customRangeRow(context, filters),
          ],
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.exportIncludeArchived),
            value: filters.includeArchived,
            onChanged: (value) => ref
                .read(exportFiltersProvider.notifier)
                .setIncludeArchived(value),
          ),
          const SizedBox(height: 16),
          _sectionTitle(l10n.exportSectionPreview),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.exportPreviewWillExport(preview.exportedCount)),
                  const SizedBox(height: 4),
                  Text(l10n.exportPreviewSkipped(preview.skippedInvalid)),
                  const SizedBox(height: 4),
                  Text(
                    l10n.exportPreviewRange(
                      _dateKey(preview.start),
                      _dateKey(preview.end),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.exportPreviewCategory(preview.categoryLabel)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: exportState.isBusy ? null : () => _export(context),
            child: Text(
              exportState.isBusy
                  ? l10n.exportButtonExporting
                  : l10n.exportButtonExport,
            ),
          ),
          if (exportState.lastPath != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.exportLastPathTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(exportState.lastPath!),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: exportState.lastPath!),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.exportSnackPathCopied)),
                        );
                      },
                      icon: const Icon(Icons.copy),
                      label: Text(l10n.exportCopyPath),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (exportState.error != null) ...[
            const SizedBox(height: 8),
            StateView.error(
              title: l10n.exportErrorTitle,
              message: exportState.error!,
            ),
          ],
        ],
      ),
      floatingActionButton: const AppBackFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
    );
  }

  Widget _rangeChips(BuildContext context, ExportFilters filters) {
    final l10n = AppLocalizations.of(context)!;
    bool isPreset(ExportRangePreset preset) => filters.rangePreset == preset;
    return Row(
      children: [
        _chip(
          label: '7d',
          selected: isPreset(ExportRangePreset.days7),
          onTap: () => ref
              .read(exportFiltersProvider.notifier)
              .setRangePreset(ExportRangePreset.days7),
        ),
        const SizedBox(width: 8),
        _chip(
          label: '30d',
          selected: isPreset(ExportRangePreset.days30),
          onTap: () => ref
              .read(exportFiltersProvider.notifier)
              .setRangePreset(ExportRangePreset.days30),
        ),
        const SizedBox(width: 8),
        _chip(
          label: l10n.exportRangeCustom,
          selected: isPreset(ExportRangePreset.custom),
          onTap: () async {
            final picked = await showDateRangePicker(
              context: context,
              initialDateRange: DateTimeRange(
                start: filters.startDate,
                end: filters.endDate,
              ),
              firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
              lastDate: DateTime.now(),
            );
            if (picked == null) return;
            ref
                .read(exportFiltersProvider.notifier)
                .setCustomRange(picked.start, picked.end);
          },
        ),
      ],
    );
  }

  Widget _customRangeRow(BuildContext context, ExportFilters filters) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () async {
              final picked = await showDateRangePicker(
                context: context,
                initialDateRange: DateTimeRange(
                  start: filters.startDate,
                  end: filters.endDate,
                ),
                firstDate: DateTime.now().subtract(
                  const Duration(days: 365 * 5),
                ),
                lastDate: DateTime.now(),
              );
              if (picked == null) return;
              ref
                  .read(exportFiltersProvider.notifier)
                  .setCustomRange(picked.start, picked.end);
            },
            child: Text(
              '${_dateKey(filters.startDate)} → ${_dateKey(filters.endDate)}',
            ),
          ),
        ),
      ],
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Chip(
        label: Text(label),
        backgroundColor: selected
            ? LifePalette.of(context).accentSoft
            : LifePalette.of(context).bgInset,
      ),
    );
  }

  Future<void> _export(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await ref.read(exportControllerProvider.notifier).exportToFile();
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.exportSnackFailed)));
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.exportSnackDone)));
  }

  String _dateKey(DateTime dt) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)}';
  }
}
