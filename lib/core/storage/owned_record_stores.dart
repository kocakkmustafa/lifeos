import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';

/// L2-018: habits, plans, life centre, study, insight and feedback records
/// keep their owner. Of two versions of one record the owner's is shown and
/// the bare one is kept aside.
abstract final class OwnedRecordStores {
  static const names = <String>{
    habitsBox,
    habitLogsBox,
    quarterlyPlansBox,
    lifeCenterEntriesBox,
    alignmentSnapshotsBox,
    educationTasksBox,
    educationProgressBox,
    educationCompletionBox,
    educationPlansBox,
    routineTemplatesBox,
    educationSettingsBox,
    educationAssignmentsBox,
    educationTrackersBox,
    dailySummariesBox,
    hiddenInsightsBox,
    aiFeedbackBox,
  };

  static final List<OwnedBox<dynamic>> all = [
    habits,
    habitLogs,
    quarterlyPlans,
    lifeCenterEntries,
    alignmentSnapshots,
    educationTasks,
    educationProgress,
    educationCompletion,
    educationPlans,
    routineTemplates,
    educationSettings,
    educationAssignments,
    educationTrackers,
    dailySummaries,
    hiddenInsights,
    aiFeedback,
  ];

  static const String habitsBox = 'life_habits';
  static const String habitLogsBox = 'life_habit_logs';
  static const String quarterlyPlansBox = 'quarterly_plans';
  static const String lifeCenterEntriesBox = 'lifecenter_entries';
  static const String alignmentSnapshotsBox = 'lifecenter_alignment_snapshots';
  static const String educationTasksBox = 'education_tasks';
  static const String educationProgressBox = 'education_daily_progress';
  static const String educationCompletionBox = 'education_daily_completion';
  static const String educationPlansBox = 'education_plans';
  static const String routineTemplatesBox = 'education_routine_templates';
  static const String educationSettingsBox = 'education_settings';
  static const String educationAssignmentsBox = 'education_task_entities';
  static const String educationTrackersBox = 'education_trackers';
  static const String dailySummariesBox = 'daily_summaries';
  static const String hiddenInsightsBox = 'brain_hidden_insights';
  static const String aiFeedbackBox = 'ai_feedback';

  static ({E joined, bool whole}) _ownFirst<E>(E own, E bare) =>
      (joined: own, whole: false);

  static OwnedBox<Map> _maps(String unit, String name, _Opener<Map> open) =>
      OwnedBox<Map>(
        name,
        openEncrypted: open,
        claimUnit: unit,
        combine: _ownFirst,
      );

  static final habits = _maps(
    'habits',
    habitsBox,
    () => EncryptedBoxOpener.open<Map>(habitsBox),
  );
  static final habitLogs = _maps(
    'habitLogs',
    habitLogsBox,
    () => EncryptedBoxOpener.open<Map>(habitLogsBox),
  );
  static final quarterlyPlans = _maps(
    'quarterlyPlans',
    quarterlyPlansBox,
    () => EncryptedBoxOpener.open<Map>(quarterlyPlansBox),
  );
  static final lifeCenterEntries = _maps(
    'lifeCenterEntries',
    lifeCenterEntriesBox,
    () => EncryptedBoxOpener.open<Map>(lifeCenterEntriesBox),
  );
  static final alignmentSnapshots = _maps(
    'alignmentSnapshots',
    alignmentSnapshotsBox,
    () => EncryptedBoxOpener.open<Map>(alignmentSnapshotsBox),
  );
  static final educationTasks = _maps(
    'educationTasks',
    educationTasksBox,
    () => EncryptedBoxOpener.open<Map>(educationTasksBox),
  );
  static final educationProgress = _maps(
    'educationProgress',
    educationProgressBox,
    () => EncryptedBoxOpener.open<Map>(educationProgressBox),
  );
  static final educationCompletion = _maps(
    'educationCompletion',
    educationCompletionBox,
    () => EncryptedBoxOpener.open<Map>(educationCompletionBox),
  );
  static final educationPlans = _maps(
    'educationPlans',
    educationPlansBox,
    () => EncryptedBoxOpener.open<Map>(educationPlansBox),
  );
  static final routineTemplates = _maps(
    'routineTemplates',
    routineTemplatesBox,
    () => EncryptedBoxOpener.open<Map>(routineTemplatesBox),
  );
  static final educationSettings = _maps(
    'educationSettings',
    educationSettingsBox,
    () => EncryptedBoxOpener.open<Map>(educationSettingsBox),
  );
  static final educationAssignments = _maps(
    'educationAssignments',
    educationAssignmentsBox,
    () => EncryptedBoxOpener.open<Map>(educationAssignmentsBox),
  );
  static final educationTrackers = _maps(
    'educationTrackers',
    educationTrackersBox,
    () => EncryptedBoxOpener.open<Map>(educationTrackersBox),
  );

  /// Only read today; the records come from earlier installs.
  static final dailySummaries = OwnedBox(
    dailySummariesBox,
    openEncrypted: HiveService.openDailySummariesTyped,
    claimUnit: 'dailySummaries',
    // Objects without an equality of their own: compared by their content.
    combine: (own, bare) =>
        (joined: own, whole: ScopeKeyMove.deepEq(own.toJson(), bare.toJson())),
  );

  /// Patterns a person hid, and `smartq|<kind>|<metric>`: questions asked.
  static final hiddenInsights = OwnedBox<dynamic>(
    hiddenInsightsBox,
    openEncrypted: () => EncryptedBoxOpener.open<dynamic>(hiddenInsightsBox),
    claimUnit: 'hiddenInsights',
    scopedKey: _questionKey,
    combine: _ownFirst,
  );

  /// Keys were running numbers in earlier installs.
  static final aiFeedback = OwnedBox<dynamic>(
    aiFeedbackBox,
    openEncrypted: () => EncryptedBoxOpener.open<dynamic>(aiFeedbackBox),
    claimUnit: 'aiFeedback',
    combine: _ownFirst,
  );

  static const String questionPrefix = 'smartq|';

  /// `smartq|<scope>|<kind>|<metric>` of earlier installs names its owner.
  static String? _questionKey(Object? key) {
    final parts = '$key'.split('|');
    if (parts.length < 4 || '${parts.first}|' != questionPrefix) return null;
    return OwnedBox.key(parts[1], '$questionPrefix${parts.skip(2).join('|')}');
  }
}

typedef _Opener<E> = Future<Box<E>> Function();
