import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/gratitude` — Claude Design V2.
///
/// Three editable journal lines. Only saved user text is displayed; this
/// surface has no historical streak, mood correlation or keyword analysis.
class GratitudeJournalScreen extends ConsumerStatefulWidget {
  const GratitudeJournalScreen({super.key});

  @override
  ConsumerState<GratitudeJournalScreen> createState() =>
      _GratitudeJournalScreenState();
}

class _GratitudeJournalScreenState
    extends ConsumerState<GratitudeJournalScreen> {
  final _c1 = TextEditingController();
  final _c2 = TextEditingController();
  final _c3 = TextEditingController();

  static const _store = GratitudeJournalStore();
  bool _saving = false;
  bool _loading = true;
  int _loadRevision = 0;

  @override
  void initState() {
    super.initState();
    BackupLifecycle.changes.addListener(_onLifetimeChanged);
    _load();
  }

  Future<void> _load() async {
    final load = ++_loadRevision;
    final lifetime = BackupLifecycle.revision;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    try {
      final values = await _store.readDay(today);
      if (!mounted ||
          load != _loadRevision ||
          lifetime != BackupLifecycle.revision ||
          BackupLifecycle.isWiping) {
        return;
      }
      _c1.text = values[0];
      _c2.text = values[1];
      _c3.text = values[2];
      setState(() => _loading = false);
    } on BackupOperationCancelled {
      // A wipe or account transition revoked the old content.
    } catch (_) {
      if (mounted && load == _loadRevision) {
        // Unknown stored content is not an empty journal safe to overwrite.
        _showError(retry: _load);
      }
    }
  }

  void _onLifetimeChanged() {
    if (!mounted) return;
    _loadRevision++;
    _c1.clear();
    _c2.clear();
    _c3.clear();
    setState(() => _loading = true);
    if (!BackupLifecycle.isWiping) _load();
  }

  Future<void> _save() async {
    if (_saving || _loading || BackupLifecycle.isWiping) return;
    final lifetime = BackupLifecycle.revision;
    setState(() => _saving = true);
    try {
      final today = DateTime.now().toIso8601String().substring(0, 10);
      await _store.writeDay(today, [_c1.text, _c2.text, _c3.text]);
      if (!mounted ||
          lifetime != BackupLifecycle.revision ||
          BackupLifecycle.isWiping) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.lifeGratitudeSaved),
        ),
      );
    } on BackupOperationCancelled {
      // The wipe drains any started write, then erases it; never report saved.
    } catch (_) {
      if (mounted && lifetime == BackupLifecycle.revision) _showError();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError({VoidCallback? retry}) {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.genericError),
        action: retry == null
            ? null
            : SnackBarAction(label: l10n.retry, onPressed: retry),
      ),
    );
  }

  @override
  void dispose() {
    BackupLifecycle.changes.removeListener(_onLifetimeChanged);
    _loadRevision++;
    _c1.dispose();
    _c2.dispose();
    _c3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.lifeTopBarGratitude,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            AppLocalizations.of(context)!.lifeGratitudeTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: LifePalette.of(context).accent,
                  width: 2,
                ),
              ),
            ),
            child: Text(
              AppLocalizations.of(context)!.lifeGratitudeGuidance,
              style: LifeType.aiVoice(context).copyWith(fontSize: 16),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            AppLocalizations.of(context)!.lifeGratitudePrompt,
            style: LifeType.aiVoice(context).copyWith(fontSize: 16),
          ),
          const SizedBox(height: 24),
          _row(
            context,
            '01',
            _c1,
            hint: AppLocalizations.of(context)!.lifeGratitudeHint1,
          ),
          _row(
            context,
            '02',
            _c2,
            hint: AppLocalizations.of(context)!.lifeGratitudeHint2,
          ),
          _row(
            context,
            '03',
            _c3,
            hint: AppLocalizations.of(context)!.lifeGratitudeHint3,
            isLast: true,
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              FilledButton(
                onPressed: _saving || _loading || BackupLifecycle.isWiping
                    ? null
                    : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: LifePalette.of(context).accent,
                  foregroundColor: LifePalette.of(context).bgPrimary,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  _saving ? '…' : AppLocalizations.of(context)!.lifeSave,
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: () => Navigator.of(context).maybePop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: LifePalette.of(context).inkSecondary,
                  side: BorderSide(color: LifePalette.of(context).line),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                ),
                child: Text(AppLocalizations.of(context)!.lifeGratitudeSkip),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String num,
    TextEditingController c, {
    required String hint,
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: LifePalette.of(context).line),
          bottom: isLast
              ? BorderSide(color: LifePalette.of(context).line)
              : BorderSide.none,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                num,
                style: LifeType.numCaption(context).copyWith(
                  fontSize: 14,
                  color: LifePalette.of(context).inkTertiary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: c,
              enabled: !_loading && !BackupLifecycle.isWiping,
              maxLines: null,
              minLines: 1,
              style: LifeType.aiVoice(context).copyWith(
                fontSize: 15,
                fontStyle: c.text.isEmpty ? FontStyle.italic : FontStyle.normal,
                color: LifePalette.of(context).inkPrimary,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: LifeType.aiVoice(context).copyWith(
                  fontSize: 15,
                  color: LifePalette.of(context).inkTertiary,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }
}
