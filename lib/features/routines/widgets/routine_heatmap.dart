import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// A GitHub-style year heatmap of routine completions.
///
/// 7 rows (Mon–Sun) × up to 53 columns (weeks). Each cell is a small
/// rounded square coloured by whether a [RoutineLog] exists for that
/// date. Completion intensity is binary in v1 (done / not done) — when
/// the sealed `RoutineType` lands in Faz 1.2 (Quantity / Duration etc.)
/// we'll scale opacity by progress vs. target.
///
/// Designed to be dropped into [RoutineDetailScreen]; not exported as a
/// general widget so it can stay tight to the routine domain.
class RoutineHeatmap extends StatelessWidget {
  /// Set of completed dates in `YYYY-MM-DD` string form.
  final Set<String> completedDates;

  /// v2 L2.2 — bilinçli atlanan günler: nötr renkte gösterilir ("sarı kare"
  /// deseni; kaçırılmış gibi soluk DEĞİL, tamamlanmış gibi dolu DEĞİL).
  final Set<String> skippedDates;

  /// Optional override for "today" — useful for tests / golden snapshots.
  final DateTime? now;

  /// How many weeks back to draw. 12 weeks ≈ 3 months fits comfortably
  /// on a phone without horizontal scroll; 52 = a full year.
  final int weeks;

  const RoutineHeatmap({
    super.key,
    required this.completedDates,
    this.skippedDates = const {},
    this.now,
    this.weeks = 12,
  });

  @override
  Widget build(BuildContext context) {
    final today = now ?? DateTime.now();
    // Align "this Sunday" so the right-most column ends on the current week.
    final endSunday = today.add(
      Duration(days: 7 - today.weekday),
    ); // Sunday after today

    // Build the grid: 7 rows × N columns (weeks).
    return LayoutBuilder(
      builder: (ctx, constraints) {
        // Cell size from available width — leave room for monthly labels and a
        // 2-pixel gutter between each.
        final w = constraints.maxWidth;
        final cell = ((w - 24) / weeks).clamp(8.0, 18.0);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 16),
              child: _MonthLabelRow(
                weeks: weeks,
                endSunday: endSunday,
                cellSize: cell,
              ),
            ),
            const SizedBox(height: 4),
            // Grid
            Row(
              children: List.generate(weeks, (weekIdx) {
                // weekIdx 0 = oldest, weeks-1 = current
                final weekEnd = endSunday.subtract(
                  Duration(days: 7 * (weeks - 1 - weekIdx)),
                );
                return Padding(
                  padding: EdgeInsets.only(right: weekIdx == weeks - 1 ? 0 : 2),
                  child: Column(
                    children: List.generate(7, (dayIdx) {
                      // dayIdx 0 = Monday, 6 = Sunday
                      final date = weekEnd.subtract(Duration(days: 6 - dayIdx));
                      final key =
                          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                      final done = completedDates.contains(key);
                      final skipped = !done && skippedDates.contains(key);
                      final isFuture = date.isAfter(today);
                      return Padding(
                        padding: EdgeInsets.only(bottom: dayIdx == 6 ? 0 : 2),
                        child: Tooltip(
                          message:
                              '$key${done
                                  ? " · ✓"
                                  : skipped
                                  ? " · —"
                                  : ""}',
                          waitDuration: const Duration(milliseconds: 400),
                          child: Container(
                            width: cell,
                            height: cell,
                            decoration: BoxDecoration(
                              color: isFuture
                                  ? Colors.transparent
                                  : done
                                  ? LifePalette.of(
                                      context,
                                    ).accent.withValues(alpha: 0.9)
                                  : skipped
                                  ? LifePalette.of(context).line
                                  : LifePalette.of(
                                      context,
                                    ).accentSoft.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(3),
                              border: isFuture
                                  ? Border.all(
                                      color: LifePalette.of(
                                        context,
                                      ).accentSoft.withValues(alpha: 0.25),
                                      width: 0.5,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }
}

class _MonthLabelRow extends StatelessWidget {
  final int weeks;
  final DateTime endSunday;
  final double cellSize;

  const _MonthLabelRow({
    required this.weeks,
    required this.endSunday,
    required this.cellSize,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final months = <int, String>{
      1: l10n.routinesMonthJan,
      2: l10n.routinesMonthFeb,
      3: l10n.routinesMonthMar,
      4: l10n.routinesMonthApr,
      5: l10n.routinesMonthMay,
      6: l10n.routinesMonthJun,
      7: l10n.routinesMonthJul,
      8: l10n.routinesMonthAug,
      9: l10n.routinesMonthSep,
      10: l10n.routinesMonthOct,
      11: l10n.routinesMonthNov,
      12: l10n.routinesMonthDec,
    };
    int? lastShown;
    final labels = <Widget>[];
    for (int i = 0; i < weeks; i++) {
      final weekEnd = endSunday.subtract(Duration(days: 7 * (weeks - 1 - i)));
      final monthOfWeek = weekEnd.month;
      String? text;
      if (monthOfWeek != lastShown) {
        text = months[monthOfWeek];
        lastShown = monthOfWeek;
      }
      labels.add(
        SizedBox(
          width: cellSize + (i == weeks - 1 ? 0 : 2),
          child: text != null
              ? Text(
                  text,
                  style: TextStyle(
                    fontSize: 10,
                    color: LifePalette.of(
                      context,
                    ).inkSecondary.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w500,
                  ),
                )
              : const SizedBox.shrink(),
        ),
      );
    }
    return Row(children: labels);
  }
}
