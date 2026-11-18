import 'package:flutter/material.dart';

import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_program.dart';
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
class ProgramWeeklyLetter extends StatelessWidget {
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

  /// Behaviourally-grounded template body: tone varies with this week's
  /// consistency (supportive, never shaming).
  String _body(AppLocalizations l10n) {
    final weekNumber = currentDay ~/ 7;
    final daysThisWeek = enrollment.completedDays
        .where((d) => d > (weekNumber - 1) * 7 && d <= weekNumber * 7)
        .length;
    if (daysThisWeek >= 6) {
      return l10n.programsWeeklyLetterHigh(
        weekNumber,
        daysThisWeek,
        program.name,
      );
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
    final s = LifeStrings.of(context);
    final weekNumber = currentDay ~/ 7;
    return LifeCard(
      title: s.programWeekLetter(weekNumber),
      child: Text(
        _body(AppLocalizations.of(context)!),
        style: LifeType.body(context).copyWith(height: 1.5),
      ),
    );
  }
}
