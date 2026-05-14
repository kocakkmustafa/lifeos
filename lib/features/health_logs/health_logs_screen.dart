import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/health_logs/presentation/health_logs_provider.dart';

class HealthLogsScreen extends ConsumerWidget {
  const HealthLogsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(healthLogsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Logs'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: logsAsync.when(
        loading: () => StateView.loading(
          title: 'Loading logs',
          message: 'Fetching recent health logs...',
        ),
        error: (error, _) => _errorView(context, ref, error),
        data: (state) => _content(context, ref, state),
      ),
    );
  }

  Widget _errorView(BuildContext context, WidgetRef ref, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 32),
            const SizedBox(height: 8),
            const Text(
              'Failed to load logs',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => ref.read(healthLogsProvider.notifier).reload(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, HealthLogsState state) {
    final filtered = _applyFilter(state.items, state.filter);
    final hasAny = state.items.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _filterChip(ref, state.filter, HealthLogFilter.all, 'All'),
            _filterChip(ref, state.filter, HealthLogFilter.error, 'Error'),
            _filterChip(ref, state.filter, HealthLogFilter.warn, 'Warn'),
            _filterChip(ref, state.filter, HealthLogFilter.info, 'Info'),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed:
                  filtered.isEmpty ? null : () => _copyLogs(context, filtered),
              icon: const Icon(Icons.copy),
              label: const Text('Copy'),
            ),
            OutlinedButton.icon(
              onPressed: filtered.isEmpty
                  ? null
                  : () => _exportLogs(context, filtered),
              icon: const Icon(Icons.file_download_outlined),
              label: const Text('Export'),
            ),
            OutlinedButton.icon(
              onPressed: hasAny ? () => _confirmClear(context, ref) : null,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Clear'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (state.items.length >= state.limit)
          Text(
            'Showing latest ${state.limit}',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        if (filtered.isEmpty) ...[
          const SizedBox(height: 12),
          StateView.empty(
            title: hasAny ? 'No logs for this filter' : 'No logs yet',
            message: hasAny
                ? 'Try another filter.'
                : 'Health logs will appear here.',
          ),
        ] else ...[
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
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
    return ChoiceChip(
      label: Text(label),
      selected: current == value,
      onSelected: (_) => ref.read(healthLogsProvider.notifier).setFilter(value),
    );
  }

  Widget _logTile(BuildContext context, HealthLogItem item) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ExpansionTile(
        leading: _levelBadge(item.level),
        title: Row(
          children: [
            Expanded(
              child: Text(
                _formatTimestamp(item.timestamp),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            if (item.tag.isNotEmpty)
              Text(
                item.tag,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
          ],
        ),
        subtitle: Text(
          item.message,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        children: [
          if (item.details != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                _formatDetails(item.details),
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SelectableText(
              item.raw,
              style: TextStyle(
                fontFamily: 'monospace',
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _levelBadge(HealthLogLevel level) {
    Color color;
    String label;
    switch (level) {
      case HealthLogLevel.error:
        color = const Color(0xFFA84A3A);
        label = 'ERROR';
        break;
      case HealthLogLevel.warn:
        color = const Color(0xFFC86B3C);
        label = 'WARN';
        break;
      case HealthLogLevel.info:
        color = const Color(0xFF5A6B8E);
        label = 'INFO';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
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
      BuildContext context, List<HealthLogItem> items) async {
    final lines = items.map((e) {
      final ts = _formatTimestamp(e.timestamp);
      final tag = e.tag.isEmpty ? '-' : e.tag;
      return '[${e.level.name.toUpperCase()}] $ts [$tag] ${e.message}';
    }).join('\n');
    await Clipboard.setData(ClipboardData(text: lines));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied')),
    );
  }

  Future<void> _exportLogs(
    BuildContext context,
    List<HealthLogItem> items,
  ) async {
    if (!Platform.isMacOS) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Export not supported yet')),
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
          const SnackBar(content: Text('Export not supported yet')),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Exported to $path')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Export failed')),
      );
    }
  }

  Future<String?> _writeExportFile(String contents) async {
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
    final name = 'lifeos_health_logs_'
        '${ts.year}${two(ts.month)}${two(ts.day)}_'
        '${two(ts.hour)}${two(ts.minute)}${two(ts.second)}.json';
    final file = File('${target.path}/$name');
    await file.writeAsString(contents);
    return file.path;
  }

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all health logs?'),
        content: const Text('This will permanently remove all logs.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(healthLogsProvider.notifier).clear();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logs cleared')),
    );
  }
}
