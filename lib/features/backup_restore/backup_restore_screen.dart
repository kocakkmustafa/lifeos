// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/backup_restore/presentation/backup_restore_provider.dart';

class BackupRestoreScreen extends ConsumerStatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  ConsumerState<BackupRestoreScreen> createState() =>
      _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends ConsumerState<BackupRestoreScreen> {
  final _pathController = TextEditingController();

  @override
  void dispose() {
    _pathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(backupRestoreControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup & Restore'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: asyncState.when(
        loading: () => StateView.loading(
          title: 'Loading',
          message: 'Preparing backup tools...',
        ),
        error: (error, _) => _errorView(context, error),
        data: (state) => _content(context, state),
      ),
    );
  }

  Widget _errorView(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 32),
            const SizedBox(height: 8),
            const Text(
              'Backup tools unavailable',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, BackupRestoreState state) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionTitle('Backup'),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FilledButton.icon(
                  onPressed: state.isBusy
                      ? null
                      : () async {
                          await ref
                              .read(backupRestoreControllerProvider.notifier)
                              .exportBackup();
                          if (!mounted) return;
                          final updated = ref
                              .read(backupRestoreControllerProvider)
                              .maybeWhen(data: (v) => v, orElse: () => null);
                          if (updated?.lastExportPath != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Exported to ${updated!.lastExportPath}'),
                              ),
                            );
                          }
                          if (updated?.error != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(updated!.error!)),
                            );
                          }
                        },
                  icon: const Icon(Icons.file_download_outlined),
                  label: const Text('Export backup to file'),
                ),
                const SizedBox(height: 8),
                if (state.lastExportPath != null)
                  Text(
                    'Last export: ${state.lastExportPath}',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                if (state.lastExportAtEpochMs != null)
                  Text(
                    'Exported at: ${_formatDateTime(state.lastExportAtEpochMs!)}',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _sectionTitle('Restore'),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Restore mode'),
                const SizedBox(height: 8),
                SegmentedButton<RestoreMode>(
                  segments: const [
                    ButtonSegment(
                        value: RestoreMode.replace, label: Text('Replace')),
                    ButtonSegment(
                        value: RestoreMode.merge, label: Text('Merge')),
                  ],
                  selected: {state.mode},
                  onSelectionChanged: (values) => ref
                      .read(backupRestoreControllerProvider.notifier)
                      .setMode(values.first),
                ),
                if (state.mode == RestoreMode.merge) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Merge is coming soon.',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('File picker not supported yet')),
                    );
                  },
                  icon: const Icon(Icons.folder_open),
                  label: const Text('Choose backup file'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _pathController,
                  decoration: const InputDecoration(
                    labelText: 'Paste file path',
                    prefixIcon: Icon(Icons.insert_drive_file_outlined),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: state.isBusy
                      ? null
                      : () async {
                          await ref
                              .read(backupRestoreControllerProvider.notifier)
                              .loadPreviewFromPath(_pathController.text.trim());
                          if (!mounted) return;
                          final updated = ref
                              .read(backupRestoreControllerProvider)
                              .maybeWhen(data: (v) => v, orElse: () => null);
                          if (updated?.error != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(updated!.error!)),
                            );
                          }
                        },
                  child: const Text('Load preview'),
                ),
                const SizedBox(height: 12),
                if (state.preview != null) _previewCard(state.preview!),
                if (state.preview != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Replace will overwrite local data.',
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: state.isBusy || state.mode == RestoreMode.merge
                        ? null
                        : () => _confirmRestore(context),
                    child: const Text('Restore backup'),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (state.error != null) ...[
          const SizedBox(height: 12),
          _errorBanner(state.error!),
        ],
        if (state.isBusy) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
        ],
      ],
    );
  }

  Widget _previewCard(BackupPreview preview) {
    return Card(
      color: const Color(0xFF8A887F).withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Preview',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Schema: ${preview.schemaVersion}'),
            Text('Exported at: ${preview.exportedAt}'),
            Text('Categories: ${preview.categoriesCount}'),
            Text('Entries: ${preview.entriesCount}'),
            Text('Plans: ${preview.plansCount}'),
            Text('Notes: ${preview.notesCount}'),
            if (preview.invalidCount > 0)
              Text('Skipped invalid: ${preview.invalidCount}'),
          ],
        ),
      ),
    );
  }

  Widget _errorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFC86B3C).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber),
          const SizedBox(width: 8),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }

  Future<void> _confirmRestore(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore backup?'),
        content: const Text(
          'This will replace local data. Make sure you have a safe backup.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(backupRestoreControllerProvider.notifier).restore();
    if (!mounted) return;
    final updated = ref
        .read(backupRestoreControllerProvider)
        .maybeWhen(data: (v) => v, orElse: () => null);
    if (updated?.error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Restore completed')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(updated!.error!)),
      );
    }
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
    );
  }

  String _formatDateTime(int epochMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} '
        '${two(dt.hour)}:${two(dt.minute)}';
  }
}
