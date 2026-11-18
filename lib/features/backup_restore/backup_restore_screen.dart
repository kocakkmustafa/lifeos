// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/backup_restore/presentation/backup_restore_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class BackupRestoreScreen extends ConsumerStatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  ConsumerState<BackupRestoreScreen> createState() =>
      _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends ConsumerState<BackupRestoreScreen> {
  final _pathController = TextEditingController();

  @override
  void initState() {
    super.initState();
    BackupLifecycle.changes.addListener(_clearBackupPath);
  }

  void _clearBackupPath() => _pathController.clear();

  @override
  void dispose() {
    BackupLifecycle.changes.removeListener(_clearBackupPath);
    _pathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(backupRestoreControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.backupTitle),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: asyncState.when(
        loading: () => StateView.loading(
          title: AppLocalizations.of(context)!.backupLoadingTitle,
          message: AppLocalizations.of(context)!.backupLoadingMessage,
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
            Text(
              AppLocalizations.of(context)!.backupToolsUnavailable,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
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
        _sectionTitle(AppLocalizations.of(context)!.backupSectionBackup),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context)!.backupPartialScopeNotice),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!.backupLocalFileNotice,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: state.isBusy
                      ? null
                      : () async {
                          final revision = BackupLifecycle.revision;
                          await ref
                              .read(backupRestoreControllerProvider.notifier)
                              .exportBackup();
                          if (!mounted ||
                              revision != BackupLifecycle.revision) {
                            return;
                          }
                          final updated = ref
                              .read(backupRestoreControllerProvider)
                              .maybeWhen(data: (v) => v, orElse: () => null);
                          if (updated?.error == null &&
                              updated?.lastExportPath != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.backupExportedTo(updated!.lastExportPath!),
                                ),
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
                  label: Text(AppLocalizations.of(context)!.backupExportToFile),
                ),
                const SizedBox(height: 8),
                if (state.lastExportPath != null)
                  Text(
                    AppLocalizations.of(
                      context,
                    )!.backupLastExport(state.lastExportPath!),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                if (state.lastExportAtEpochMs != null)
                  Text(
                    AppLocalizations.of(context)!.backupExportedAt(
                      _formatDateTime(state.lastExportAtEpochMs!),
                    ),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _sectionTitle(AppLocalizations.of(context)!.backupSectionRestore),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context)!.backupRestoreMode),
                const SizedBox(height: 8),
                SegmentedButton<RestoreMode>(
                  segments: [
                    ButtonSegment(
                      value: RestoreMode.replace,
                      label: Text(
                        AppLocalizations.of(context)!.backupModeReplace,
                      ),
                    ),
                  ],
                  selected: const {RestoreMode.replace},
                  onSelectionChanged: (values) => ref
                      .read(backupRestoreControllerProvider.notifier)
                      .setMode(values.first),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _pathController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(
                      context,
                    )!.backupPasteFilePath,
                    prefixIcon: const Icon(Icons.insert_drive_file_outlined),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: state.isBusy
                      ? null
                      : () async {
                          final revision = BackupLifecycle.revision;
                          await ref
                              .read(backupRestoreControllerProvider.notifier)
                              .loadPreviewFromPath(_pathController.text.trim());
                          if (!mounted ||
                              revision != BackupLifecycle.revision) {
                            return;
                          }
                          final updated = ref
                              .read(backupRestoreControllerProvider)
                              .maybeWhen(data: (v) => v, orElse: () => null);
                          if (updated?.error != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(updated!.error!)),
                            );
                          }
                        },
                  child: Text(AppLocalizations.of(context)!.backupLoadPreview),
                ),
                const SizedBox(height: 12),
                if (state.preview != null)
                  _previewCard(context, state.preview!),
                if (state.preview != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.backupReplaceWarning,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: state.isBusy
                        ? null
                        : () => _confirmRestore(context),
                    child: Text(
                      AppLocalizations.of(context)!.backupRestoreButton,
                    ),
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

  Widget _previewCard(BuildContext context, BackupPreview preview) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      color: const Color(0xFF8A887F).withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.backupPreviewTitle,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(l10n.backupPreviewSchema('${preview.schemaVersion}')),
            Text(l10n.backupPreviewExportedAt(preview.exportedAt)),
            Text(l10n.backupPreviewCategories(preview.categoriesCount)),
            Text(l10n.backupPreviewEntries(preview.entriesCount)),
            Text(l10n.backupPreviewPlans(preview.plansCount)),
            Text(l10n.backupPreviewNotes(preview.journalCount)),
            if (preview.invalidCount > 0)
              Text(l10n.backupPreviewSkippedInvalid(preview.invalidCount)),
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
    final revision = BackupLifecycle.revision;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.backupRestoreDialogTitle),
        content: Text(AppLocalizations.of(context)!.backupRestoreDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.backupCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.backupRestoreConfirm),
          ),
        ],
      ),
    );
    if (ok != true || !mounted || revision != BackupLifecycle.revision) return;
    await ref.read(backupRestoreControllerProvider.notifier).restore();
    if (!mounted || revision != BackupLifecycle.revision) return;
    final updated = ref
        .read(backupRestoreControllerProvider)
        .maybeWhen(data: (v) => v, orElse: () => null);
    if (updated?.error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.backupRestoreCompleted),
        ),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(updated!.error!)));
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
