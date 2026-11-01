import 'package:flutter/material.dart';

import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// "This week's letter" card — Fabulous Letters-inspired weekly note
/// from the coach. Shown on the program detail screen whenever the
/// user lands on a 7-day milestone (day 7, 14, 21, 28, ...).
///
/// Body text is a deterministic, behaviourally-grounded l10n template
/// driven by the user's REAL consistency for the past week — fully
/// on-device. (A legacy Gemini path was removed in v2 L1.4: it was the
/// last user-facing surface that could send data to a cloud AI, which
/// contradicted the ENABLE_CLOUD_AI kill-switch and the "on-device"
/// promise. Do not reintroduce a network path here.)
class ProgramWeeklyLetter extends StatefulWidget {
  final Program program;
  final ProgramEnrollment enrollment;
  final int currentDay;

  const ProgramWeeklyLetter({
    super.key,
    required this.program,
    required this.enrollment,
    required this.currentDay,
  });

  /// True when the current day is a 7-day milestone within the program
  /// (day 7, 14, 21, ...). The first day (0) and post-end days don't
  /// trigger a letter.
  static bool shouldShow({required int currentDay, required int durationDays}) {
    if (currentDay < 7) return false;
    if (currentDay > durationDays) return false;
    return currentDay % 7 == 0;
  }

  @override
  State<ProgramWeeklyLetter> createState() => _ProgramWeeklyLetterState();
}

class _ProgramWeeklyLetterState extends State<ProgramWeeklyLetter> {
  Future<String>? _bodyFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialise once — the template fallback needs a localized string,
    // so we build the future here (where an inherited AppLocalizations
    // is available) rather than in initState.
    _bodyFuture ??= _generateBody(AppLocalizations.of(context)!);
  }

  Future<String> _generateBody(AppLocalizations l10n) async {
    final weekNumber = widget.currentDay ~/ 7;
    final daysThisWeek = widget.enrollment.completedDays
        .where((d) => d > (weekNumber - 1) * 7 && d <= weekNumber * 7)
        .length;

    return _templateLetter(
      l10n: l10n,
      weekNumber: weekNumber,
      daysThisWeek: daysThisWeek,
    );
  }

  /// Behaviourally-grounded template body — varies tone based on this
  /// week's consistency. Mirrors the supportive (not shaming) framing
  /// from the Kind Streak default.
  String _templateLetter({
    required AppLocalizations l10n,
    required int weekNumber,
    required int daysThisWeek,
  }) {
    final program = widget.program.name;
    if (daysThisWeek >= 6) {
      return l10n.programsWeeklyLetterHigh(weekNumber, daysThisWeek, program);
    }
    if (daysThisWeek >= 4) {
      return l10n.programsWeeklyLetterMid(weekNumber, daysThisWeek);
    }
    if (daysThisWeek >= 2) {
      return l10n.programsWeeklyLetterLow(weekNumber, daysThisWeek);
    }
    return l10n.programsWeeklyLetterZero(weekNumber);
  }

  @override
  Widget build(BuildContext context) {
    final weekNumber = widget.currentDay ~/ 7;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifePalette.of(context).accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: LifePalette.of(context).accent.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.mail_outline,
                color: LifePalette.of(context).accent.withValues(alpha: 0.9),
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(
                  context,
                )!.miscProgramWeeklyLetterBadge(weekNumber),
                style: LifeType.caption(context).copyWith(
                  color: LifePalette.of(context).accent,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FutureBuilder<String>(
            future: _bodyFuture,
            builder: (ctx, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(
                            LifePalette.of(context).accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        AppLocalizations.of(ctx)!.miscProgramLetterPreparing,
                        style: LifeType.caption(ctx),
                      ),
                    ],
                  ),
                );
              }
              return Text(
                snap.data ?? '',
                style: LifeType.body(ctx).copyWith(height: 1.5),
              );
            },
          ),
        ],
      ),
    );
  }
}
