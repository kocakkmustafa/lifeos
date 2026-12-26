import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/storage/conflict_audit_log.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/sync_pull_refusals.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

const String kSyncReviewPath = '/settings/sync-review';

/// The versions of this account that lost and nobody has looked at yet.
List<Map<String, dynamic>> openSyncConflicts() => [
  for (final a in HiveService.readConflictAudits(limit: 2000, older: false))
    if (ConflictAuditLog.isOpen(a)) a,
];

/// How many versions and refused rows there are to look at.
int syncReviewCount() =>
    openSyncConflicts().length + SyncPullRefusals.read().count;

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
  late List<Map<String, dynamic>> _open = openSyncConflicts();

  Future<void> _seen(Set<String> ids) async {
    await HiveService.conflictAudits?.markSeen(
      ids,
      now: DateTime.now().millisecondsSinceEpoch,
    );
    if (mounted) setState(() => _open = openSyncConflicts());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final caption = LifeType.caption(context);
    final dropped =
        HiveService.conflictAudits?.droppedOpen(HiveService.currentScope()) ??
        0;
    return LifeScreenScaffold(
      title: l10n.syncReviewTitle,
      showBack: true,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        itemCount: _open.length + 1,
        itemBuilder: (context, i) {
          if (i > 0) {
            final audit = _open[i - 1];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ConflictCard(
                key: ValueKey(audit['id']),
                audit: audit,
                onSeen: () => _seen({'${audit['id']}'}),
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final line in syncRefusalLines(l10n)) ...[
                Text(line, style: LifeType.body(context)),
                const SizedBox(height: 12),
              ],
              Text(l10n.syncReviewIntro, style: caption),
              const SizedBox(height: 8),
              Text(l10n.syncReviewClock, style: caption),
              if (dropped > 0) ...[
                const SizedBox(height: 8),
                Text(l10n.syncReviewDropped(dropped), style: caption),
              ],
              const SizedBox(height: 16),
              if (_open.isEmpty)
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
  final VoidCallback onSeen;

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
          const SizedBox(height: 12),
          FilledButton(
            key: Key('syncReviewSeen_${audit['id']}'),
            onPressed: onSeen,
            child: Text(l10n.syncReviewSeen),
          ),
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
    final content = deleted ? '' : syncVersionText(version, locale);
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

/// What a person wrote in [version], one item per line.
String syncVersionText(Map<dynamic, dynamic> version, String locale) {
  final value = version['valueNum'] ?? version['value'];
  final meta = version['meta'];
  final tags = meta is Map ? meta['tags'] : null;
  return [
    version['title'],
    version['body'],
    if (value is num) NumberFormat.decimalPattern(locale).format(value),
    version['valueText'],
    version['note'],
    if (tags is List) tags.join(', '),
  ].whereType<String>().where((line) => line.trim().isNotEmpty).join('\n');
}
