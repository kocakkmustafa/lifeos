import 'package:flutter/material.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Minimal confirmation bottom sheet for AI-parsed actions.
///
/// Shows when confidence < 0.6 or actions contain `unknown`.
/// User approves → returns true. User rejects → returns false.
class AiConfirmationSheet extends StatelessWidget {
  final AiParseResult result;

  /// The user's finance profile currency symbol; empty shows the bare amount
  /// (never an assumed `$`).
  final String currencySymbol;
  const AiConfirmationSheet({
    super.key,
    required this.result,
    this.currencySymbol = '',
  });

  /// Show the sheet and return true if user approves.
  static Future<bool> show(
    BuildContext context,
    AiParseResult result, {
    String currencySymbol = '',
  }) async {
    final approved = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) =>
          AiConfirmationSheet(result: result, currencySymbol: currencySymbol),
    );
    return approved ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final actions = result.actions.where((a) => a.type != 'unknown').toList();
    final unknowns = result.actions.where((a) => a.type == 'unknown').toList();
    final lowConfidence = result.confidence < 0.6;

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
            ...actions.map(
              (a) => _ActionTile(currencySymbol: currencySymbol, action: a),
            ),
          ],

          // Unknowns
          if (unknowns.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...unknowns.map(
              (a) => _ActionTile(
                currencySymbol: currencySymbol,
                action: a,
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
                  onPressed: actions.isNotEmpty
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
                    l10n.aiConfirmApplyActions(actions.length),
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

class _ActionTile extends StatelessWidget {
  final AiAction action;
  final bool isUnknown;
  final String currencySymbol;

  const _ActionTile({
    required this.action,
    this.isUnknown = false,
    this.currencySymbol = '',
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
        child: Text(
          aiActionSummary(
            AppLocalizations.of(context)!,
            action,
            currencySymbol: currencySymbol,
          ),
          style: TextStyle(
            color: isUnknown
                ? LifePalette.of(context).danger
                : LifePalette.of(context).inkPrimary,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
