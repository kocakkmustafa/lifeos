import 'package:lifeos/shared/design/tokens.dart';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/health_logs/presentation/health_logs_provider.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_ben_d.dart';

class HealthLogsScreen extends ConsumerWidget {
  const HealthLogsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final logsAsync = ref.watch(healthLogsProvider);

    return LifeScreenScaffold(
      title: l10n.healthLogsTitle,
      showBack: true,
      child: logsAsync.when(
        loading: () => StateView.loading(
          title: l10n.healthLogsLoadingTitle,
          message: l10n.healthLogsLoadingMessage,
        ),
        error: (error, _) => _errorView(context, ref, error),
        data: (state) => _content(context, ref, state),
      ),
    );
  }

  Widget _errorView(BuildContext context, WidgetRef ref, Object error) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 32, color: p.danger),
            const SizedBox(height: 8),
            Text(l10n.healthLogsErrorTitle, style: LifeType.cardTitle(context)),
            const SizedBox(height: 6),
            FailureDetailBlock(
              failure: appFailureFrom(error),
              textAlign: TextAlign.center,
              style: LifeType.caption(context),
            ),
            const SizedBox(height: 12),
            FilledButton(
              style: benDPrimaryStyle(context),
              onPressed: () => ref.read(healthLogsProvider.notifier).reload(),
              child: Text(l10n.healthLogsRetry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, HealthLogsState state) {
    final l10n = AppLocalizations.of(context)!;
    final filtered = _applyFilter(state.items, state.filter);
    final hasAny = state.items.isNotEmpty;

    final s = LifeStrings.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        BenDSectionLabel(s.dLogsLevelSection),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _filterChip(
              ref,
              state.filter,
              HealthLogFilter.all,
              l10n.healthLogsFilterAll,
            ),
            _filterChip(
              ref,
              state.filter,
              HealthLogFilter.error,
              l10n.healthLogsFilterError,
            ),
            _filterChip(
              ref,
              state.filter,
              HealthLogFilter.warn,
              l10n.healthLogsFilterWarn,
            ),
            _filterChip(
              ref,
              state.filter,
              HealthLogFilter.info,
              l10n.healthLogsFilterInfo,
            ),
          ],
        ),
        const SizedBox(height: 16),
        BenDSectionLabel(s.dLogsActionsSection),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              style: benDQuietStyle(context),
              onPressed: filtered.isEmpty
                  ? null
                  : () => _copyLogs(context, filtered),
              icon: const Icon(Icons.copy),
              label: Text(l10n.healthLogsCopy),
            ),
            // File export only works on macOS (writes to Documents/Downloads);
            // hide the control on mobile so it isn't a dead button there.
            if (Platform.isMacOS)
              OutlinedButton.icon(
                style: benDQuietStyle(context),
                onPressed: filtered.isEmpty
                    ? null
                    : () => _exportLogs(context, filtered),
                icon: const Icon(Icons.file_download_outlined),
                label: Text(l10n.healthLogsExport),
              ),
            OutlinedButton.icon(
              style: benDQuietStyle(context, danger: true),
              onPressed: hasAny ? () => _confirmClear(context, ref) : null,
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.healthLogsClear),
            ),
          ],
        ),
        const SizedBox(height: 16),
        BenDSectionLabel(s.dLogsEntriesSection),
        if (state.items.length >= state.limit)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.healthLogsShowingLatest(state.limit),
              style: LifeType.caption(context),
            ),
          ),
        if (filtered.isEmpty) ...[
          const SizedBox(height: 12),
          StateView.empty(
            title: hasAny
                ? l10n.healthLogsEmptyFilterTitle
                : l10n.healthLogsEmptyTitle,
            message: hasAny
                ? l10n.healthLogsEmptyFilterMessage
                : l10n.healthLogsEmptyMessage,
          ),
        ] else ...[
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = filtered[index];
              return _logTile(context, item);
            },
          ),
        ],
      ],
    );
  }

  Widget _filterChip(
    WidgetRef ref,
    HealthLogFilter current,
    HealthLogFilter value,
    String label,
  ) {
    return LifeChip(
      label: label,
      selected: current == value,
      onTap: () => ref.read(healthLogsProvider.notifier).setFilter(value),
    );
  }

  Widget _logTile(BuildContext context, HealthLogItem item) {
    final p = LifePalette.of(context);
    return LifeCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          minTileHeight: LifeRow.minHeight,
          leading: _levelBadge(context, item.level),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  _formatTimestamp(item.timestamp),
                  style: LifeType.body(
                    context,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (item.tag.isNotEmpty)
                Text(item.tag, style: LifeType.caption(context)),
            ],
          ),
          subtitle: Text(
            item.message,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: LifeType.caption(context),
          ),
          children: [
            if (item.details != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  _formatDetails(item.details),
                  style: LifeType.numCaption(context),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SelectableText(
                item.raw,
                style: LifeType.numCaption(
                  context,
                ).copyWith(color: p.inkSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _levelBadge(BuildContext context, HealthLogLevel level) {
    final p = LifePalette.of(context);
    final (Color color, String label) = switch (level) {
      HealthLogLevel.error => (p.danger, 'ERROR'),
      HealthLogLevel.warn => (p.warning, 'WARN'),
      HealthLogLevel.info => (p.domainEducation, 'INFO'),
    };
    // ERROR / WARN / INFO are universal severity tokens kept as-is across
    // locales, matching how log levels appear in copied/exported output.
    // Anlam yalnız renkle verilmez: metin etiketi + renkli çerçeve; metin
    // rengi her zaman ana mürekkep (kontrast).
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: LifeType.caption(
          context,
        ).copyWith(color: p.inkPrimary, fontWeight: FontWeight.w700),
      ),
    );
  }

  List<HealthLogItem> _applyFilter(
    List<HealthLogItem> items,
    HealthLogFilter filter,
  ) {
    switch (filter) {
      case HealthLogFilter.all:
        return items;
      case HealthLogFilter.error:
        return items.where((e) => e.level == HealthLogLevel.error).toList();
      case HealthLogFilter.warn:
        return items.where((e) => e.level == HealthLogLevel.warn).toList();
      case HealthLogFilter.info:
        return items.where((e) => e.level == HealthLogLevel.info).toList();
    }
  }

  String _formatTimestamp(DateTime? dt) {
    if (dt == null) return '-';
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} '
        '${two(dt.hour)}:${two(dt.minute)}';
  }

  String _formatDetails(Map<String, dynamic>? details) {
    if (details == null) return '';
    try {
      return const JsonEncoder.withIndent('  ').convert(details);
    } catch (_) {
      return details.toString();
    }
  }

  Future<void> _copyLogs(
    BuildContext context,
    List<HealthLogItem> items,
  ) async {
    final lines = items
        .map((e) {
          final ts = _formatTimestamp(e.timestamp);
          final tag = e.tag.isEmpty ? '-' : e.tag;
          return '[${e.level.name.toUpperCase()}] $ts [$tag] ${e.message}';
        })
        .join('\n');
    await Clipboard.setData(ClipboardData(text: lines));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.healthLogsSnackCopied),
      ),
    );
  }

  Future<void> _exportLogs(
    BuildContext context,
    List<HealthLogItem> items,
  ) async {
    if (!Platform.isMacOS) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.healthLogsExportUnsupported,
          ),
        ),
      );
      return;
    }
    try {
      final payload = items.map((e) => e.toExportMap()).toList();
      final json = const JsonEncoder.withIndent('  ').convert(payload);
      final path = await _writeExportFile(json);
      if (!context.mounted) return;
      if (path == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.healthLogsExportUnsupported,
            ),
          ),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.healthLogsExportedTo(path),
          ),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.healthLogsExportFailed),
        ),
      );
    }
  }

  Future<String?> _writeExportFile(String contents) async {
    // iOS'ta HOME uygulamanın kabıdır; açık dosya cihaz yedeğine girerdi.
    if (!Platform.isMacOS) return null;
    final home = Platform.environment['HOME'];
    if (home == null || home.isEmpty) return null;
    final docs = Directory('$home/Documents');
    final downloads = Directory('$home/Downloads');
    Directory target;
    if (docs.existsSync()) {
      target = docs;
    } else if (downloads.existsSync()) {
      target = downloads;
    } else {
      target = Directory(home);
    }
    final ts = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final name =
        'lifeos_health_logs_'
        '${ts.year}${two(ts.month)}${two(ts.day)}_'
        '${two(ts.hour)}${two(ts.minute)}${two(ts.second)}.json';
    final file = File('${target.path}/$name');
    await file.writeAsString(contents);
    return file.path;
  }

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.healthLogsClearDialogTitle),
        content: Text(l10n.healthLogsClearDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.healthLogsDialogCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.healthLogsDialogClear),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(healthLogsProvider.notifier).clear();
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.healthLogsSnackCleared)));
  }
}
