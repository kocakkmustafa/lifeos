import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/conflict_audit_log.dart';
import 'package:lifeos/core/storage/erased_record_copies.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/sync_pull_refusals.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

const String kSyncReviewPath = '/settings/sync-review';

/// The versions of this account that lost although the person wrote them, seen
/// ones too; nothing of a record that was erased for good.
List<Map<String, dynamic>> keptSyncConflicts() => [
  for (final a in HiveService.readConflictAudits(limit: 2000, older: false))
    if (a['needsReview'] == true && !ErasedRecordCopies.isCopyOfErased(a)) a,
];

/// Those nobody has looked at yet.
List<Map<String, dynamic>> openSyncConflicts() => [
  for (final a in keptSyncConflicts())
    if (ConflictAuditLog.isOpen(a)) a,
];

/// Without two versions to show there are only rows this device refused.
String syncReviewTitleOf(AppLocalizations l10n) =>
    keptSyncConflicts().isEmpty && SyncPullRefusals.read().count > 0
    ? l10n.syncKeysTitle
    : l10n.syncReviewTitle;

/// One line per answer to the rows the last pull did not apply (L2-132);
/// empty when there was none.
List<String> syncRefusalLines(AppLocalizations l10n) {
  final refused = SyncPullRefusals.read();
  return [
    if (refused.newerFormatCount > 0)
      l10n.syncRefusedUpdateApp(refused.newerFormatCount),
    if (refused.unreadable > 0) l10n.syncRefusedTryAgain(refused.unreadable),
    if (refused.notYours) l10n.syncRefusedNotYours,
  ];
}

/// L2-132: records that two devices changed. The later version counts; the
/// other one is shown here whole, with both times, so that a wrong clock can be
/// recognised. Nothing here is sent.
class SyncReviewScreen extends StatefulWidget {
  const SyncReviewScreen({super.key});

  @override
  State<SyncReviewScreen> createState() => _SyncReviewScreenState();
}

class _SyncReviewScreenState extends State<SyncReviewScreen> {
  late List<Map<String, dynamic>> _open, _seenBefore;

  @override
  void initState() {
    super.initState();
    _read();
    // The page of one account never shows its texts under another one.
    ScopeService.changes.addListener(_reread);
  }

  @override
  void dispose() {
    ScopeService.changes.removeListener(_reread);
    super.dispose();
  }

  void _read() {
    final kept = keptSyncConflicts();
    _open = kept.where(ConflictAuditLog.isOpen).toList();
    _seenBefore = kept.where((a) => !ConflictAuditLog.isOpen(a)).toList();
  }

  void _reread() {
    if (mounted) setState(_read);
  }

  Future<void> _seen(Map<String, dynamic> audit) async {
    await HiveService.conflictAudits?.markSeen(
      {'${audit['id']}'},
      scope: '${audit['scope']}',
      now: DateTime.now().millisecondsSinceEpoch,
    );
    _reread();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final caption = LifeType.caption(context);
    final dropped =
        HiveService.conflictAudits?.droppedOpen(HiveService.currentScope()) ??
        0;
    final refusals = syncRefusalLines(l10n);
    return LifeScreenScaffold(
      title: syncReviewTitleOf(l10n),
      showBack: true,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        itemCount: _open.length + 1 + _seenBefore.length,
        itemBuilder: (context, i) {
          if (i > 0) {
            final seen = i - 1 - _open.length;
            final audit = seen < 0 ? _open[i - 1] : _seenBefore[seen];
            final card = Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ConflictCard(
                key: ValueKey(audit['id']),
                audit: audit,
                onSeen: seen < 0 ? () => _seen(audit) : null,
              ),
            );
            if (seen != 0) return card;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                Text(l10n.syncReviewSeenBefore, style: LifeType.h2(context)),
                const SizedBox(height: 12),
                card,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final line in refusals) ...[
                Text(line, style: LifeType.body(context)),
                const SizedBox(height: 12),
              ],
              if (_open.isNotEmpty || _seenBefore.isNotEmpty) ...[
                Text(l10n.syncReviewIntro, style: caption),
                const SizedBox(height: 8),
                Text(l10n.syncReviewClock, style: caption),
              ],
              if (dropped > 0) ...[
                const SizedBox(height: 8),
                Text(l10n.syncReviewDropped(dropped), style: caption),
              ],
              const SizedBox(height: 16),
              if (_open.isEmpty && refusals.isEmpty)
                Text(l10n.syncReviewEmpty, style: LifeType.body(context)),
            ],
          );
        },
      ),
    );
  }
}

class _ConflictCard extends StatelessWidget {
  const _ConflictCard({super.key, required this.audit, required this.onSeen});

  final Map<String, dynamic> audit;

  /// Null: seen already.
  final VoidCallback? onSeen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final remoteCounts = audit['chosenSide'] == 'remote';
    return LifeCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _side(context, remote: remoteCounts, counts: true),
          const SizedBox(height: 12),
          _side(context, remote: !remoteCounts, counts: false),
          if (syncVersionsDifferUnseen(audit)) ...[
            const SizedBox(height: 12),
            Text(l10n.syncReviewMore, style: LifeType.caption(context)),
          ],
          if (onSeen != null) ...[
            const SizedBox(height: 12),
            FilledButton(
              key: Key('syncReviewSeen_${audit['id']}'),
              onPressed: onSeen,
              child: Text(l10n.syncReviewSeen),
            ),
          ],
        ],
      ),
    );
  }

  Widget _side(
    BuildContext context, {
    required bool remote,
    required bool counts,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final raw = audit[remote ? 'remoteSnapshot' : 'localSnapshot'];
    final version = raw is Map ? raw : const {};
    final text = audit[remote ? 'remoteUpdatedAt' : 'localUpdatedAt'];
    final at = text is String ? DateTime.tryParse(text) : null;
    final locale = Localizations.localeOf(context).toString();
    final deleted =
        version.containsKey('deletedAtEpochMs') || version['isDeleted'] == true;
    final content = deleted ? '' : syncVersionText(version, l10n);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            counts ? l10n.syncReviewCounts : l10n.syncReviewOther,
            style: LifeType.h2(context),
          ),
          Text(
            [
              remote ? l10n.syncReviewOtherDevice : l10n.syncReviewThisDevice,
              if (at != null) DateFormat.yMMMd(locale).add_Hms().format(at),
            ].join(' · '),
            style: LifeType.caption(context),
          ),
          const SizedBox(height: 4),
          Text(
            deleted
                ? l10n.syncReviewDeleted
                : content.isEmpty
                ? '—'
                : content,
            style: LifeType.body(context),
          ),
        ],
      ),
    );
  }
}

/// What a person wrote in [version], one item per line; an entry begins with
/// its tracker and its day.
String syncVersionText(Map<dynamic, dynamic> version, AppLocalizations l10n) {
  if (version case {'form': String(), 'payload': final Map payload}) {
    return _recordText(version['localDay'], payload, l10n);
  }
  final locale = l10n.localeName;
  final value = version['valueNum'] ?? version['value'];
  final yes = version['valueBool'];
  final tracker = version['trackerId'];
  final day = version['entryDateEpochMs'];
  final time = version['occurredAtEpochMs'];
  DateTime at(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);
  return [
    if (tracker is String) HiveService.readTracker(tracker)?['title'],
    if (day is int)
      [
        DateFormat.yMMMd(locale).format(at(day)),
        if (time is int) DateFormat.jm(locale).format(at(time)),
      ].join(' · '),
    version['title'],
    version['body'],
    [
      if (value is num) NumberFormat.decimalPattern(locale).format(value),
      if (version['unit'] case final String unit) unit,
    ].join(' ').trim(),
    if (yes is bool) yes ? l10n.rutinStringsRoutineYes : l10n.brainCycleOptInNo,
    version['valueText'],
    version['note'],
    if (_tagsOf(version) case final List<dynamic> tags) tags.join(', '),
  ].whereType<String>().where((line) => line.trim().isNotEmpty).join('\n');
}

/// A kept version of a sealed record: its day, then what the person wrote.
String _recordText(
  Object? localDay,
  Map<dynamic, dynamic> payload,
  AppLocalizations l10n,
) {
  final locale = l10n.localeName;
  final day = localDay is String ? DateTime.tryParse(localDay) : null;
  final amount = payload['amount'];
  return [
    if (day != null) DateFormat.yMMMd(locale).format(day),
    payload['name'],
    payload['content'],
    syncVersionText(payload, l10n),
    if (amount is num)
      [
        NumberFormat.decimalPattern(locale).format(amount),
        if (payload['currency'] case final String currency) currency,
      ].join(' '),
  ].whereType<String>().where((line) => line.trim().isNotEmpty).join('\n');
}

Object? _tagsOf(Object? version) {
  final meta = version is Map ? version['meta'] : null;
  return meta is Map ? meta['tags'] : null;
}

/// Whether the two versions of [audit] also differ in something
/// [syncVersionText] does not show, such as an icon or a rhythm.
bool syncVersionsDifferUnseen(Map<String, dynamic> audit) {
  const shown = {
    'title', 'body', 'note', 'unit', 'value', 'valueNum', 'valueText', //
    'valueBool', 'trackerId', 'entryDateEpochMs', 'occurredAtEpochMs',
    'isDeleted',
  };
  Object? rest(Object? meta) =>
      meta is Map ? jsonEncode({...meta}..remove('tags')) : null;
  final diffs = audit['fieldDiffs'];
  return diffs is List &&
      diffs.any(
        (d) =>
            d is Map &&
            !shown.contains(d['field']) &&
            (d['field'] != 'meta' || rest(d['local']) != rest(d['remote'])),
      );
}
