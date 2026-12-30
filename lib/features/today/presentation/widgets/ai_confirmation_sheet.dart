import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart'
    show photoTextEntryOf;
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/shared/widgets/data_destination_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Minimal confirmation bottom sheet for AI-parsed actions.
///
/// Always shown before a write. L2-061: a value without a source in the
/// person's words is marked and must be confirmed here, field by field, before
/// the approve button works; a row that cannot be saved (another currency, an
/// order to the model) is shown as not saved.
class AiConfirmationSheet extends StatefulWidget {
  final AiParseResult result;

  /// The text the model read; the sheet adds the person's confirmations.
  final AiAnswerSource source;

  /// The user's finance profile currency symbol; empty shows the bare amount
  /// (never an assumed `$`).
  final String currencySymbol;

  /// L2-094: the sent text when it holds words of a photo: it is kept as the
  /// note of one of the entries, and the sheet shows it there. Null: not kept.
  final String? photoText;
  const AiConfirmationSheet({
    super.key,
    required this.result,
    required this.source,
    this.currencySymbol = '',
    this.photoText,
  });

  /// Show the sheet and return true if user approves.
  static Future<bool> show(
    BuildContext context,
    AiParseResult result, {
    required AiAnswerSource source,
    String currencySymbol = '',
    String? photoText,
  }) async {
    final approved = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => AiConfirmationSheet(
        result: result,
        source: source,
        currencySymbol: currencySymbol,
        photoText: photoText,
      ),
    );
    return approved ?? false;
  }

  @override
  State<AiConfirmationSheet> createState() => _AiConfirmationSheetState();
}

class _AiConfirmationSheetState extends State<AiConfirmationSheet> {
  AiParseResult get result => widget.result;
  String get currencySymbol => widget.currencySymbol;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final verdict = widget.source.check(result);
    final indexed = [
      for (final (i, a) in result.actions.indexed)
        if (a.type != 'unknown') (i, a),
    ];
    final actions = [for (final (_, a) in indexed) a];
    final unknowns = result.actions.where((a) => a.type == 'unknown').toList();
    final lowConfidence = result.confidence < 0.6;
    final savable = [
      for (final (i, _) in indexed)
        if (verdict.canSave(i)) i,
    ];
    // Every field without a source is confirmed (or the sheet is cancelled).
    final open = verdict.gaps.any(
      (g) => !g.blocked && !verdict.refused.contains(g.row),
    );

    final noteOf = widget.photoText == null
        ? null
        : photoTextEntryOf(result, verdict.canSave);

    return Container(
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgPrimary,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(LifeTokens.radiusSheet),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: LifePalette.of(context).line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Row(
            children: [
              Icon(
                lowConfidence ? Icons.help_outline : Icons.check_circle_outline,
                color: lowConfidence
                    ? LifePalette.of(context).warning
                    : LifePalette.of(context).success,
                size: 24,
              ),
              const SizedBox(width: 10),
              Text(
                lowConfidence
                    ? l10n.aiConfirmReviewTitle
                    : l10n.aiConfirmActionsTitle,
                style: TextStyle(
                  color: LifePalette.of(context).inkPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          // L2-177: what the online AI made says so.
          const Align(alignment: Alignment.centerLeft, child: AiMadeTag()),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.aiConfirmConfidence((result.confidence * 100).toInt()),
              style: TextStyle(
                color: LifePalette.of(context).inkTertiary,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Actions list
          if (actions.isNotEmpty) ...[
            for (final (i, a) in indexed) ...[
              _ActionTile(
                currencySymbol: currencySymbol,
                action: a,
                day: widget.source.now,
                notes: aiSourceNotes(l10n, verdict, i),
              ),
              if (i == noteOf)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '${l10n.categoriesFieldNote}: ${widget.photoText}',
                    key: const Key('aiConfirm.photoText'),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: LifePalette.of(context).inkSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
              Wrap(
                spacing: 8,
                children: [
                  for (final g in aiSourceAsks(verdict, i))
                    ActionChip(
                      label: Text(
                        l10n.aiSourceConfirm(
                          aiSourceFieldLabel(l10n, g.field),
                          aiSourceValue(context, a, g, day: widget.source.now),
                        ),
                      ),
                      onPressed: () => setState(() => widget.source.confirm(g)),
                    ),
                ],
              ),
            ],
          ],

          // Unknowns
          if (unknowns.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...unknowns.map(
              (a) => _ActionTile(
                currencySymbol: currencySymbol,
                action: a,
                day: widget.source.now,
                isUnknown: true,
              ),
            ),
          ],

          const SizedBox(height: 24),

          // Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: LifePalette.of(context).line),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n.aiConfirmCancel,
                    style: TextStyle(
                      color: LifePalette.of(context).inkSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: savable.isNotEmpty && !open
                      ? () => Navigator.pop(context, true)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LifePalette.of(context).success,
                    disabledBackgroundColor: LifePalette.of(context).bgInset,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n.aiConfirmApplyActions(savable.length),
                    style: TextStyle(
                      color: LifePalette.of(context).bgPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// lifeos-12: localized, user-facing summary of one AI-proposed action.
/// Numbers stay as given; labels and the currency come from the app, never
/// hard-coded English or an assumed currency.
String aiActionSummary(
  AppLocalizations l10n,
  AiAction a, {
  String currencySymbol = '',
}) {
  switch (a.type) {
    case 'health_log':
      final parts = <String>[
        if (a.calories != null) l10n.aiSummaryCalories('${a.calories}'),
        if (a.proteinG != null) l10n.aiSummaryProtein('${a.proteinG}'),
        if (a.waterMl != null) l10n.aiSummaryWater('${a.waterMl}'),
        if (a.sleepHours != null) l10n.aiSummarySleep('${a.sleepHours}'),
        if (a.cardioMinutes != null) l10n.aiSummaryCardio('${a.cardioMinutes}'),
        if (a.workoutCompleted == true) l10n.aiSummaryWorkoutDone,
      ];
      return l10n.aiSummaryHealth(parts.join(', '));
    case 'education_log':
      final course = a.courseName;
      return '${l10n.aiSummaryStudy('${a.minutesStudied ?? 0}')}'
          '${course != null ? ' ($course)' : ''}';
    case 'finance_tx':
      final type = switch (a.txType) {
        'income' => l10n.captureTypeIncome,
        'saving' || 'savings' => l10n.financeEntryNounSavings,
        'invest' || 'investment_allocation' => l10n.aiSummaryTxInvest,
        'withdraw' => l10n.aiSummaryTxWithdraw,
        _ => l10n.captureTypeExpense,
      };
      final amount = '$currencySymbol${a.amount?.toStringAsFixed(2) ?? '0'}';
      final category = a.category;
      return '${l10n.aiSummaryFinance(type, amount)}'
          '${category != null ? ' ($category)' : ''}';
    case 'life_alignment':
      return l10n.aiSummaryAlignment('${a.alignmentScore ?? 0}');
    default:
      return l10n.aiSummaryUnknown(a.reason ?? '—');
  }
}

/// L2-061: the source of a model answer, read with the app's language: days
/// day-first outside English, month names of the interface language. A
/// screen that knows the order of the place passes [dayFirst] (null: the
/// place [countryCode] decides), as the chat does for its own reading.
AiAnswerSource aiAnswerSourceFor(
  BuildContext context,
  AiInput input, {
  String? profileCurrency,
  DateTime? now,
  bool? Function()? dayFirst,
  String? countryCode,
}) {
  final locale = Localizations.localeOf(context);
  final d = DateFormat.MMMM(locale.toLanguageTag()).dateSymbols;
  return AiAnswerSource.of(
    input,
    profileCurrency: profileCurrency,
    languageCode: locale.languageCode,
    dayFirst: dayFirst != null ? dayFirst() : locale.languageCode != 'en',
    countryCode: countryCode,
    monthNames: [...d.MONTHS, ...d.STANDALONEMONTHS, ...d.SHORTMONTHS],
    now: now,
  );
}

/// L2-061: the label of a field that has no source.
String aiSourceFieldLabel(AppLocalizations l10n, SourceField f) => switch (f) {
  SourceField.amount => l10n.aiSourceFieldAmount,
  SourceField.currency => l10n.aiSourceFieldCurrency,
  SourceField.unit => l10n.aiSourceFieldUnit,
  SourceField.type => l10n.aiSourceFieldType,
  SourceField.person => l10n.aiSourceFieldPerson,
  SourceField.day => l10n.aiSourceFieldDay,
  SourceField.time => l10n.aiSourceFieldTime,
};

/// The model's value of the asked field, as it would be saved.
String aiSourceValue(
  BuildContext context,
  AiAction a,
  SourceGap g, {
  DateTime? day,
}) {
  if (g.field == SourceField.day) {
    final d = DateTime.tryParse(a.date) ?? day ?? DateTime.now();
    return DateFormat.yMMMEd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(d);
  }
  final v = a.data[g.key];
  if (v is num) {
    return v == v.roundToDouble() ? '${v.round()}' : '$v';
  }
  if (v == null && g.key == 'tx_type') return 'expense';
  return v == null ? '—' : '$v';
}

/// Fields of row [i] the person may confirm (blocked ones cannot be).
List<SourceGap> aiSourceAsks(SourceVerdict v, int i, {bool all = false}) => [
  for (final g in all ? v.gaps : v.gapsOf(i))
    if (!g.blocked && !v.refused.contains(g.row)) g,
];

/// Lines under row [i]: what is not in the person's words, or why the row is
/// not saved.
List<String> aiSourceNotes(AppLocalizations l10n, SourceVerdict v, int i) {
  if (v.refused.contains(i)) return [l10n.aiSourceRefused];
  final gaps = v.gapsOf(i);
  if (gaps.any((g) => g.blocked && g.field == SourceField.currency)) {
    return [l10n.nehirCurrencyMismatch];
  }
  return [
    for (final f in {for (final g in gaps) g.field})
      l10n.aiSourceNotInText(aiSourceFieldLabel(l10n, f)),
  ];
}

class _ActionTile extends StatelessWidget {
  final AiAction action;

  /// The day a row without a date is saved on.
  final DateTime day;
  final bool isUnknown;
  final String currencySymbol;
  final List<String> notes;

  const _ActionTile({
    required this.action,
    required this.day,
    this.isUnknown = false,
    this.currencySymbol = '',
    this.notes = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUnknown
              ? LifePalette.of(context).danger.withValues(alpha: 0.08)
              : LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isUnknown
                ? LifePalette.of(context).danger.withValues(alpha: 0.2)
                : LifePalette.of(context).line,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                aiActionSummary(
                  AppLocalizations.of(context)!,
                  action,
                  currencySymbol: currencySymbol,
                ),
                // The day the row is saved on is always visible.
                if (!isUnknown)
                  DateFormat.yMMMEd(
                    Localizations.localeOf(context).toLanguageTag(),
                  ).format(DateTime.tryParse(action.date) ?? day),
              ].join(' · '),
              style: TextStyle(
                color: isUnknown
                    ? LifePalette.of(context).danger
                    : LifePalette.of(context).inkPrimary,
                fontSize: 14,
              ),
            ),
            for (final n in notes)
              Text(
                n,
                style: TextStyle(
                  color: LifePalette.of(context).warning,
                  fontSize: 12,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
