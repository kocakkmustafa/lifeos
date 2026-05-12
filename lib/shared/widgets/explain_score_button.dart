import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';

/// Reusable "Explain my score" button that opens a bottom-sheet explanation
/// of a computed score — formula, weights, citation, and (optionally) the
/// per-component contributions.
///
/// Pairs with [BiologicalAgeService] / [LifeEnergyService] / etc.
/// EU AI Act friendly: every Health / Finance / AI score in LifeOS can
/// surface its formula on demand.
class ExplainScoreButton extends StatelessWidget {
  /// Display title of the score (e.g. "Life Energy", "Biological Age").
  final String title;

  /// Plain-language one-line formula description.
  final String formula;

  /// Component weight breakdown — each entry is `"label" → percentage 0-100`.
  /// Optional; when empty the breakdown section is hidden.
  final Map<String, double> components;

  /// Academic / methodological citation displayed at the foot of the sheet.
  /// Optional.
  final String? citation;

  const ExplainScoreButton({
    super.key,
    required this.title,
    required this.formula,
    this.components = const {},
    this.citation,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IconButton(
      iconSize: 18,
      visualDensity: VisualDensity.compact,
      icon: const Icon(Icons.info_outline),
      tooltip: l10n.explainScore,
      onPressed: () => _show(context),
    );
  }

  void _show(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.explainScore,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  formula,
                  style: theme.textTheme.bodyMedium,
                ),
                if (components.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  ...components.entries.map((e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                e.key,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            Text(
                              _fmt(e.value),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
                if (citation != null) ...[
                  const SizedBox(height: 20),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Text(
                    citation!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(ctx).maybePop(),
                    child: Text(l10n.close),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _fmt(double v) {
    final rounded = (v * 10).round() / 10;
    if (rounded == rounded.roundToDouble()) return rounded.toStringAsFixed(0);
    return rounded.toStringAsFixed(1);
  }
}
