// What the import screen says about single rows, and its shared helpers.
part of 'import_screen.dart';

/// L2-229 — the rows of a finished import the app cannot show; they are kept
/// in the old store, each with its reason where it has words.
class ImportNotTaken extends StatelessWidget {
  const ImportNotTaken({super.key, required this.items});
  final List<ImportPlanItem> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = LifeType.caption(
      context,
    ).copyWith(fontSize: 13, color: LifePalette.of(context).warning);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(top: LifeTokens.space2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [
                    _fmtDate(item.row.date),
                    _kindNoun(l10n, item.row.kind),
                    _rowValue(item.row),
                    l10n.nehirStatusSkipped,
                  ].where((t) => t.isNotEmpty).join(' · '),
                  style: style,
                ),
                if (_notTakenReason(l10n, item) case final reason?)
                  Text(reason, style: style),
              ],
            ),
          ),
      ],
    );
  }
}

/// L2-156 — the rows of a file that could not be read, so were not saved:
/// each reason with its count, on the result as in the preview.
class ImportUnreadReasons extends StatelessWidget {
  const ImportUnreadReasons({super.key, required this.report});
  final ImportParseReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final byReason = <String, int>{};
    for (final e in report.errors) {
      byReason[e.reason] = (byReason[e.reason] ?? 0) + 1;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(key: reason, value: n) in byReason.entries)
          Padding(
            padding: const EdgeInsets.only(top: LifeTokens.space2),
            child: Text(
              '$n · ${_reasonLabel(l10n, reason)}',
              style: LifeType.caption(context).copyWith(fontSize: 13),
            ),
          ),
      ],
    );
  }
}

// ── Paylaşılan yardımcılar ───────────────────────────────────────────────

/// Why a row was not taken over; null where there are no words for it.
String? _notTakenReason(AppLocalizations l10n, ImportPlanItem item) =>
    item.decision == ImportRowDecision.notTaken && item.reason == 'before1970'
    ? l10n.importReasonBefore1970
    : null;

String _reasonLabel(AppLocalizations l10n, String reason) => switch (reason) {
  'badDate' => l10n.importReasonBadDate,
  'badNumber' => l10n.importReasonBadNumber,
  'missingField' => l10n.importReasonMissingField,
  'unknownMood' => l10n.importReasonUnknownMood,
  'emptyRow' => l10n.importReasonEmptyRow,
  'tooFewColumns' => l10n.importReasonTooFewColumns,
  'ambiguousNumber' => l10n.importReasonAmbiguousNumber,
  _ => reason,
};

String _formatLabel(AppLocalizations l10n, String format) => switch (format) {
  'fuelio' => l10n.importFormatFuelio,
  'daylio' => l10n.importFormatDaylio,
  'loopHabits' => l10n.importFormatLoopHabits,
  'genericFinance' => l10n.importFormatGenericFinance,
  'drivvo' => l10n.importFormatDrivvo,
  _ => format,
};

String _kindNoun(AppLocalizations l10n, ImportRowKind kind) => switch (kind) {
  ImportRowKind.financeExpense => l10n.importKindFinanceExpense,
  ImportRowKind.financeIncome => l10n.importKindFinanceIncome,
  ImportRowKind.mood => l10n.importKindMood,
  ImportRowKind.fuelRecord => l10n.importKindFuelRecord,
  ImportRowKind.costRecord => l10n.importKindCostRecord,
  ImportRowKind.habitCheck => l10n.importKindHabitCheck,
};

String _fmtDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String _rowValue(ImportRow row) {
  if (row.amount != null) return row.amount!.toStringAsFixed(2);
  // v2 L-037 — eskiden hardcoded İngilizce 'mood N' basılıyordu (10 dilde
  // aynı). Satırın türü zaten yandaki sütunda lokalize yazıyor; değer
  // sütununda dilden bağımsız ölçek gösterimi yeter.
  if (row.mood != null) return '${row.mood}/5';
  if (row.habitDone != null) return row.habitDone! ? '✓' : '×';
  return '—';
}

/// The picked file as this screen reads it: the picker's copy, or its bytes
/// already in memory (the sources' way in read them and removed the copy).
class _Picked {
  _Picked.file(XFile f)
    : name = f.name,
      path = f.path,
      _file = f,
      _bytes = null;
  _Picked.memory(this.name, Uint8List bytes)
    : path = null,
      _file = null,
      _bytes = bytes;

  final String name;

  /// The picker's copy on disk; null once only the bytes are left.
  final String? path;
  final XFile? _file;
  final Uint8List? _bytes;

  Future<int> length() async => _bytes?.length ?? await _file!.length();

  Future<Uint8List> readAsBytes() async => _bytes ?? await _file!.readAsBytes();
}
