/// L2-082 — the strip's words for a kind's own problem: each kind that has
/// its own problem codes gives them here; null = the strip's shared words
/// ("check this field").
library;

import 'package:lifeos/application/story/kinds/category_kind.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/kinds/routine_kind.dart';
import 'package:lifeos/application/story/kinds/study_kind.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/kinds/category_plan_problem_text.dart';
import 'package:lifeos/features/story/kinds/routine_problem_text.dart';
import 'package:lifeos/features/story/kinds/study_problem_text.dart';
import 'package:lifeos/features/story/kinds/task_problem_text.dart';
import 'package:lifeos/features/story/kinds/tracker_problem_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';

String? kindProblemText(AppLocalizations l, String kindId, FieldProblem p) =>
    switch (kindId) {
      RoutineKind.kindId => routineProblemText(l, p),
      TrackerKind.kindId => trackerProblemText(l, p),
      StudyKind.kindId => studyProblemText(l, p),
      TaskKind.kindId => taskProblemText(l, p),
      CategoryKind.kindId => categoryProblemText(l, p),
      PlanKind.kindId => planProblemText(l, p),
      _ => null,
    };
