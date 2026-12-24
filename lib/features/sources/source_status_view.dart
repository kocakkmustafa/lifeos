/// L2-151 — one row per source above the confirm strip: state, last read,
/// the counts of the last read and the person's choice (read now, pause,
/// forget). It shows counts only, never a value of a record
/// (requests/L2-151.md 3.4 and 3.5). Draws nothing for an empty list.
library;

import 'package:flutter/material.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/domain/compute/import_parsers/bank_statement_parser.dart';

import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class SourceStatusView extends StatelessWidget {
  const SourceStatusView({
    super.key,
    required this.rows,
    this.nameOf,
    this.onChoice,
  });

  final List<SourceStatus> rows;

  /// The name the person knows ("Apple Health"); default the source id.
  final String Function(SourceId id)? nameOf;

  /// The person's choice for a source; null = no buttons.
  final void Function(SourceId id, SourceChoice choice)? onChoice;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final s in rows) _Row(s, nameOf: nameOf, onChoice: onChoice),
      ],
    );
  }
}

/// Why a read did not finish, in words the person can act on; null when the
/// state's own words say enough.
String? sourceErrorText(AppLocalizations l, SourceStatus s) {
  if (s.state != SourceState.error) return null;
  return switch (s.errorCode) {
    BankReadError.signRuleNeeded ||
    BankReadError.directionUnknown => l.srcErrSignRule,
    BankReadError.currencyNeeded => l.srcErrCurrency,
    BankReadError.accountNeeded => l.srcErrAccount,
    BankReadError.dateOrderNeeded => l.srcErrDateOrder,
    BankFileError.encrypted => l.srcErrEncrypted,
    BankFileError.noTextInPdf => l.srcErrNoTextPdf,
    BankFileError.tooLarge => l.srcErrTooLarge,
    BankReadError.wrongFormat ||
    BankReadError.empty ||
    BankFileError.notText ||
    BankFileError.notPdf ||
    BankFileError.unreadable => l.srcErrNotStatement,
    _ => null,
  };
}

/// The words for a state; paused wins over the state of the last read.
String sourceStateText(AppLocalizations l, SourceStatus s) {
  if (s.choice == SourceChoice.pause) return l.srcStatePaused;
  return switch (s.state) {
    SourceState.notConnected => l.srcStateNotConnected,
    SourceState.reading => l.srcStateReading,
    SourceState.ok => l.srcStateOk,
    SourceState.partial => l.srcStatePartial,
    SourceState.refused => l.srcStateRefused,
    SourceState.revoked => l.srcStateRevoked,
    SourceState.cancelled => l.srcStateCancelled,
    SourceState.error => l.srcStateError,
  };
}

class _Row extends StatelessWidget {
  const _Row(this.s, {this.nameOf, this.onChoice});
  final SourceStatus s;
  final String Function(SourceId id)? nameOf;
  final void Function(SourceId id, SourceChoice choice)? onChoice;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final at = s.lastReadAt?.toLocal();
    final paused = s.choice == SourceChoice.pause;
    // Counts of a read that did not finish are not those of the last read.
    final counted =
        at != null &&
        s.state != SourceState.error &&
        s.state != SourceState.cancelled &&
        s.state != SourceState.reading;
    final choice = onChoice;
    return Card(
      key: ValueKey('source-status-${s.sourceId}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              nameOf?.call(s.sourceId) ?? s.sourceId,
              style: theme.textTheme.titleSmall,
            ),
            Text(sourceStateText(l, s)),
            if (sourceErrorText(l, s) case final why?)
              Text(why, key: ValueKey('source-error-${s.sourceId}')),
            Text(
              at == null
                  ? l.srcNeverRead
                  : l.srcLastRead(
                      '${m.formatShortDate(at)} '
                      '${m.formatTimeOfDay(TimeOfDay.fromDateTime(at))}',
                    ),
              style: theme.textTheme.bodySmall,
            ),
            if (counted)
              Text(
                l.srcCounts(
                  s.newCount,
                  s.knownCount,
                  s.conflictCount,
                  s.rejectCount,
                ),
                style: theme.textTheme.bodySmall,
              ),
            if (counted && s.undoneCount > 0)
              Text(
                l.srcUndone(s.undoneCount),
                style: theme.textTheme.bodySmall,
              ),
            if (choice != null)
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => choice(s.sourceId, SourceChoice.readNow),
                    child: Text(l.srcReadNow),
                  ),
                  if (!paused)
                    TextButton(
                      onPressed: () => choice(s.sourceId, SourceChoice.pause),
                      child: Text(l.srcPause),
                    ),
                  TextButton(
                    onPressed: () => choice(s.sourceId, SourceChoice.forget),
                    child: Text(l.srcForget),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
