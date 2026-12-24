import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/error/app_failure_message.dart';
import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/export/presentation/export_providers.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_ben_d.dart';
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

    return LifeScreenScaffold(
      title: l10n.exportTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // v2 L6 WP3 — "kilitlenme yok" anlatısı (your_data_screen'deki
          // aynı vaadin dışa-aktarım tarafı).
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Text(
              l10n.exportNoLockInIntro,
              style: LifeType.body(context),
            ),
          ),
          BenDSectionLabel(l10n.exportSectionFormat),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              LifeChip(
                label: 'CSV',
                selected: filters.format == ExportFormat.csv,
                onTap: () => ref
                    .read(exportFiltersProvider.notifier)
                    .setFormat(ExportFormat.csv),
              ),
              LifeChip(
                label: 'JSON',
                selected: filters.format == ExportFormat.json,
                onTap: () => ref
                    .read(exportFiltersProvider.notifier)
                    .setFormat(ExportFormat.json),
              ),
            ],
          ),
          // L2-049: all records as a readable PDF, free, next to CSV/JSON.
          const SizedBox(height: 8),
          LifeRow(
            key: const ValueKey('export-records-pdf-row'),
            title: l10n.recordsPdfExportRow,
            divider: false,
            onTap: () => context.push('/settings/export-all'),
          ),
          const SizedBox(height: 16),
          BenDSectionLabel(l10n.exportSectionCategory),
          LifeCard(
            child: DropdownButtonFormField<String?>(
              initialValue: filters.categoryId,
              isExpanded: true,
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
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: (value) =>
                  ref.read(exportFiltersProvider.notifier).setCategoryId(value),
              decoration: InputDecoration(labelText: l10n.exportFieldCategory),
            ),
          ),
          const SizedBox(height: 16),
          BenDSectionLabel(l10n.exportSectionDateRange),
          _rangeChips(context, filters),
          if (filters.rangePreset == ExportRangePreset.custom) ...[
            const SizedBox(height: 8),
            _customRangeRow(context, filters),
          ],
          const SizedBox(height: 8),
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            // Satır ve anahtar tek düğüm (SwitchListTile gibi): başlık
            // anahtarın etiketi olur, açık/kapalı durumu bir kez okunur.
            child: MergeSemantics(
              child: LifeRow(
                title: l10n.exportIncludeArchived,
                divider: false,
                onTap: () => ref
                    .read(exportFiltersProvider.notifier)
                    .setIncludeArchived(!filters.includeArchived),
                trailing: Switch(
                  value: filters.includeArchived,
                  onChanged: (value) => ref
                      .read(exportFiltersProvider.notifier)
                      .setIncludeArchived(value),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          BenDSectionLabel(l10n.exportSectionPreview),
          LifeCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.exportPreviewWillExport(preview.exportedCount),
                  style: LifeType.body(context),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.exportPreviewSkipped(preview.skippedInvalid),
                  style: LifeType.caption(context),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.exportPreviewRange(
                    _dateKey(preview.start),
                    _dateKey(preview.end),
                  ),
                  style: LifeType.caption(context),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.exportPreviewCategory(preview.categoryLabel),
                  style: LifeType.caption(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: benDPrimaryStyle(context),
            onPressed: exportState.isBusy ? null : () => _export(context),
            child: Text(
              exportState.isBusy
                  ? l10n.exportButtonExporting
                  : l10n.exportButtonExport,
            ),
          ),
          if (exportState.lastPath != null) ...[
            const SizedBox(height: 12),
            LifeCard(
              title: l10n.exportLastPathTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exportState.lastPath!, style: LifeType.caption(context)),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: benDQuietStyle(context),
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
          ],
          if (exportState.error != null) ...[
            const SizedBox(height: 8),
            StateView.error(
              title: l10n.exportErrorTitle,
              message: appFailureMessage(l10n, exportState.error!).toString(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _rangeChips(BuildContext context, ExportFilters filters) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    bool isPreset(ExportRangePreset preset) => filters.rangePreset == preset;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        LifeChip(
          label: s.dDays7,
          selected: isPreset(ExportRangePreset.days7),
          onTap: () => ref
              .read(exportFiltersProvider.notifier)
              .setRangePreset(ExportRangePreset.days7),
        ),
        LifeChip(
          label: s.dDays30,
          selected: isPreset(ExportRangePreset.days30),
          onTap: () => ref
              .read(exportFiltersProvider.notifier)
              .setRangePreset(ExportRangePreset.days30),
        ),
        LifeChip(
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
            style: benDQuietStyle(context),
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

  Future<void> _export(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await ref.read(exportControllerProvider.notifier).exportToFile();
    if (!context.mounted) return;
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
