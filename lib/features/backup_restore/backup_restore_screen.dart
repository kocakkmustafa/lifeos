// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/backup_restore/presentation/backup_restore_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_ben_d.dart';
import 'package:lifeos/shared/design/tokens.dart';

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

    return LifeScreenScaffold(
      title: AppLocalizations.of(context)!.backupTitle,
      showBack: true,
      child: asyncState.when(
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
    final p = LifePalette.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 32, color: p.danger),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.backupToolsUnavailable,
              style: LifeType.cardTitle(context),
            ),
            const SizedBox(height: 6),
            FailureDetailBlock(
              failure: appFailureFrom(error),
              textAlign: TextAlign.center,
              style: LifeType.caption(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, BackupRestoreState state) {
    final s = LifeStrings.of(context);
    final lastAt = state.lastExportAtEpochMs;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        LifeHeroCard(
          label: s.dLastBackup,
          value: lastAt == null ? s.dNoBackupYet : _formatDateTime(lastAt),
          caption: s.dOnThisDevice,
        ),
        const SizedBox(height: 16),
        BenDSectionLabel(AppLocalizations.of(context)!.backupSectionBackup),
        LifeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.backupPartialScopeNotice,
                style: LifeType.body(context),
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)!.backupLocalFileNotice,
                style: LifeType.caption(context),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: benDPrimaryStyle(context),
                onPressed: state.isBusy
                    ? null
                    : () async {
                        final revision = BackupLifecycle.revision;
                        await ref
                            .read(backupRestoreControllerProvider.notifier)
                            .exportBackup();
                        if (!mounted || revision != BackupLifecycle.revision) {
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
                            failureSnackBar(context, updated!.error!),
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
            ],
          ),
        ),
        const SizedBox(height: 16),
        BenDSectionLabel(AppLocalizations.of(context)!.backupSectionRestore),
        LifeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.backupRestoreMode,
                style: LifeType.body(context),
              ),
              const SizedBox(height: 8),
              // Tek geri yükleme kipi var (değiştir); seçili çip olarak
              // gösterilir, dokunma yine setMode'a gider.
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: LifeChip(
                  label: AppLocalizations.of(context)!.backupModeReplace,
                  selected: state.mode == RestoreMode.replace,
                  icon: Icons.check_rounded,
                  onTap: () => ref
                      .read(backupRestoreControllerProvider.notifier)
                      .setMode(RestoreMode.replace),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pathController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.backupPasteFilePath,
                  prefixIcon: const Icon(Icons.insert_drive_file_outlined),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                style: benDPrimaryStyle(context),
                onPressed: state.isBusy
                    ? null
                    : () async {
                        final revision = BackupLifecycle.revision;
                        await ref
                            .read(backupRestoreControllerProvider.notifier)
                            .loadPreviewFromPath(_pathController.text.trim());
                        if (!mounted || revision != BackupLifecycle.revision) {
                          return;
                        }
                        final updated = ref
                            .read(backupRestoreControllerProvider)
                            .maybeWhen(data: (v) => v, orElse: () => null);
                        if (updated?.error != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            failureSnackBar(context, updated!.error!),
                          );
                        }
                      },
                child: Text(AppLocalizations.of(context)!.backupLoadPreview),
              ),
              const SizedBox(height: 12),
              if (state.preview != null) _previewCard(context, state.preview!),
              if (state.preview != null) ...[
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!.backupReplaceWarning,
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: LifePalette.of(context).danger),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  style: benDPrimaryStyle(context),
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
    final p = LifePalette.of(context);
    final style = LifeType.body(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusSm),
        border: Border.all(color: p.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.backupPreviewTitle, style: LifeType.cardTitle(context)),
            const SizedBox(height: 6),
            Text(
              l10n.backupPreviewSchema('${preview.schemaVersion}'),
              style: style,
            ),
            Text(
              l10n.backupPreviewExportedAt(preview.exportedAt),
              style: style,
            ),
            Text(
              l10n.backupPreviewCategories(preview.categoriesCount),
              style: style,
            ),
            Text(l10n.backupPreviewEntries(preview.entriesCount), style: style),
            Text(l10n.backupPreviewPlans(preview.plansCount), style: style),
            Text(l10n.backupPreviewNotes(preview.journalCount), style: style),
            if (preview.invalidCount > 0)
              Text(
                l10n.backupPreviewSkippedInvalid(preview.invalidCount),
                style: style,
              ),
          ],
        ),
      ),
    );
  }

  Widget _errorBanner(AppFailure failure) {
    final p = LifePalette.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.danger.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: p.danger),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: p.danger),
          const SizedBox(width: 8),
          Expanded(
            child: FailureDetailBlock(
              failure: failure,
              style: LifeType.body(context),
            ),
          ),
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
      ).showSnackBar(failureSnackBar(context, updated!.error!));
    }
  }

  String _formatDateTime(int epochMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} '
        '${two(dt.hour)}:${two(dt.minute)}';
  }
}
