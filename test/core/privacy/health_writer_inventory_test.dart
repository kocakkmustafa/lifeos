// L2-173 — every place in lib that can write a health value a person gave,
// counted from the code. Each one asks for the consent, writes what another
// place asked for, or stands here with the reason why it needs none. A new
// writer, a new name of a health box or a new exemption turns this red: add
// the question (or the reason) first, then the line.
//
// Then look at the screen that calls it: a no was told already, so it never
// says its own "not saved, try again" after it (`HealthValueNotAllowed`).
//
// Asking alone is not trusted: the stores refuse a new value without the
// consent (`HealthValueConsent.check`, tested in health_value_consent_test).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _comments = RegExp(r'//[^\n]*|/\*[\s\S]*?\*/');

/// A write into a health store, table, cell or entry, or a hold of the store.
final _writer = RegExp(
  r'HealthRecordsStore\s*\.\s*store|BloodworkEntryStore\s*\.\s*(?:save|store)|'
  r'(?:HiveService|UserProfileStore)\s*\.\s*'
  r'(?:writeUserProfile|saveUserIdentity|writeHealthEntry|write)\s*\(|'
  r'\.\s*(?:upsertCell|upsertCellKeyed|insertReview|putBrainCell|'
  r'upsertHealthDay|changeFigure|addWater|ingestCompletion|'
  r'insert(?:HealthProfile|DietTarget|HydrationTarget|SleepTarget|'
  r'WorkoutProgram|WorkoutExercise|SupplementList|HealthDailyLog))\s*\(|'
  r'\.\s*(?:into|update)\(\s*\w+\s*\.\s*(?:healthDailyLogs|healthProfiles|'
  r'dietTargets|hydrationTargets|sleepTargets|workoutPrograms|'
  r'workoutExercises|supplementLists)\b|'
  r'\b(?:HealthEntryWrite|BodyRecordWrite|VitalsRecordWrite)\(|'
  r'\.\s*(?:addSupplement|updateSupplementStock|addDailyLog)\s*\(|'
  r'(?:StreakGateWriter\s*\.\s*set(?:Day|Current)|'
  r'LifestyleGateWriter\s*\.\s*write|'
  r'\.\s*write(?:StreakDayStatus|CurrentUserStatus))\s*\(',
);

const _writers = <String, (int, String)>{
  // Ask themselves, at the write.
  'lib/app/di/mood_entry_port_binding.dart': (1, 'asks: a told mood'),
  'lib/application/services/onboarding_service.dart': (
    8,
    'asks once, before the first of them',
  ),
  'lib/core/providers/identity_provider.dart': (1, 'asks: words of the setup'),
  'lib/core/storage/saved_value_change.dart': (
    4,
    'asks: a corrected medicine, stress result or lab value; deletion and '
        'undo are free; the fourth is a film or a book',
  ),
  'lib/data/repositories/write/body_record_writes.dart': (
    4,
    'asks: measures; the other uses are reads and the step of the gate',
  ),
  'lib/data/repositories/write/health_entry_writes.dart': (
    1,
    'asks for every entry of a day that is not a deletion',
  ),
  'lib/data/repositories/write/health_write_repository_impl.dart': (
    9,
    'asks: day row and lab value; the seven of the setup refuse, the setup '
        'asks',
  ),
  'lib/data/repositories/write/vitals_record_writes.dart': (
    1,
    'asks: pulse and pressure',
  ),
  'lib/features/brain/brain_service.dart': (1, 'asks: reviewed numbers'),
  'lib/features/brain/capture_brain_bridge.dart': (
    2,
    'asks: numbers of a day; taking one back is free',
  ),
  'lib/features/brain/cycle_brain_controller.dart': (2, 'asks: cycle'),
  'lib/features/brain/mood_brain_controller.dart': (3, 'asks: mood'),
  'lib/features/brain/presentation/brain_setup_screen.dart': (
    1,
    'asks: health answers of the setup; the others are kept after a no',
  ),
  'lib/features/health/data/repositories/health_repository_v2.dart': (
    2,
    'asks',
  ),
  'lib/features/health/data/repositories/meds_management_repository.dart': (
    2,
    'asks',
  ),
  'lib/features/health/data/repositories/nutrition_management_repository.dart':
      (2, 'asks'),
  'lib/features/health/data/repositories/pss10_repository.dart': (1, 'asks'),
  'lib/features/health/data/repositories/routine_management_repository.dart': (
    2,
    'asks',
  ),
  'lib/features/health/data/repositories/training_management_repository.dart': (
    2,
    'asks',
  ),
  'lib/features/onboarding/domain/onboarding_v2_seeder.dart': (
    1,
    'asks: first water',
  ),
  'lib/features/today/data/repositories/daily_entry_repository.dart': (
    1,
    'asks: entries of a day',
  ),
  'lib/features/today/domain/ai_entry_apply_service.dart': (
    1,
    'asks: what the journal read from a sentence',
  ),
  'lib/features/today/domain/saved_day_entry_change.dart': (
    3,
    'asks: a corrected entry; deletion and undo are free',
  ),
  'lib/features/today/domain/saved_day_figure_change.dart': (
    1,
    'asks: a corrected number; deletion and undo are free',
  ),
  'lib/features/today/domain/saved_mood_change.dart': (
    1,
    'asks: a corrected mood; deletion and undo are free',
  ),
  'lib/features/today/data/repositories/lifestyle_repository.dart': (
    1,
    'asks: caffeine, alcohol, stress of a day',
  ),
  // End in a writer that asks.
  'lib/core/services/streak_service.dart': (
    4,
    'a sick or injured day: streak_gate_writer asks; a day set to active',
  ),
  'lib/app/di/body_story_port_binding.dart': (1, 'body_record_writes asks'),
  'lib/app/di/health_story_port_binding.dart': (1, 'health_entry_writes asks'),
  'lib/app/di/vitals_story_port_binding.dart': (1, 'vitals_record_writes asks'),
  'lib/features/story/health_measure_port.dart': (
    2,
    'health_entry_writes asks',
  ),
  'lib/features/settings/user_profile_screen.dart': (
    1,
    'user_profile_store asks; name and plain fields are kept after a no',
  ),
  'lib/core/storage/hive_service.dart': (1, 'user_profile_store asks'),
  // Asked before, by the capture commit and the quick entry.
  'lib/features/today/domain/quick_capture_providers.dart': (
    2,
    'water: the commit asks; the other is the eraser, see _exempt',
  ),
  // The stores and tables themselves: they refuse, they never ask.
  'lib/data/repositories/write/day_writes.dart': (1, 'refuses'),
  'lib/data/repositories/write/health_day_writes.dart': (2, 'refuses'),
  'lib/features/brain/data/brain_store.dart': (1, 'refuses'),
  'lib/features/brain/data/brain_session_writes.dart': (
    1,
    'under brain_store, which refuses',
  ),
  // A ticked routine asks nothing: the tick itself is kept, the health cell
  // is refused by brain_store without the consent.
  'lib/features/brain/routine_brain_sync.dart': (1, 'no question; refused'),
  'lib/app/reminder_done.dart': (1, 'ticked routine'),
  'lib/features/routines/routine_detail_screen.dart': (1, 'ticked routine'),
  'lib/features/routines/routines_list_screen.dart': (1, 'ticked routine'),
  // Need none.
  'lib/core/services/lifestyle_repository.dart': (
    2,
    'a film, book, game or hobby',
  ),
  'lib/app/di/found_record_delete.dart': (5, 'deletions, see _exempt'),
  'lib/app/di/found_day_total.dart': (2, 'a deletion, its undo, see _exempt'),
  'lib/features/today/domain/capture_record_eraser.dart': (
    5,
    'deletions and their undo, see _exempt',
  ),
  'lib/features/brain/story_day_cells.dart': (1, 'follows, see _exempt'),
  'lib/features/health/integrations/health_platform_service_impl.dart': (
    1,
    'read from the health platform, under its own permission',
  ),
  'lib/features/health/integrations/routine_health_sync.dart': (
    1,
    'read from the health platform, see _exempt',
  ),
  'lib/features/health/repositories/health_repository.dart': (1, 'reads'),
  'lib/data/sources/old_archive_search_source.dart': (1, 'reads'),
  'lib/data/sources/old_boxes_search_source.dart': (2, 'reads'),
  'lib/core/storage/owned_boxes.dart': (
    2,
    'moves records to their owner and deletes them',
  ),
};

/// `HealthValueConsent.kept`: writes the stores let pass without the consent.
const _exempt = <String, (int, String)>{
  'lib/app/di/found_day_total.dart': (2, 'a part less; the undo of it'),
  'lib/app/di/found_record_delete.dart': (
    2,
    'a deletion: one word, one number less',
  ),
  'lib/core/storage/saved_value_change.dart': (
    2,
    'an undo; the way back after a write that broke off',
  ),
  'lib/data/repositories/write/body_record_writes.dart': (
    1,
    'the step of the gate: asked before it began; undo and recovery',
  ),
  'lib/features/brain/capture_brain_bridge.dart': (1, 'takes a number back'),
  'lib/features/brain/story_day_cells.dart': (
    1,
    'a sum of entries that were kept with the consent, also after a deletion',
  ),
  'lib/features/health/integrations/routine_health_sync.dart': (
    1,
    'a routine the health platform completed',
  ),
  'lib/features/today/domain/quick_capture_providers.dart': (
    1,
    'the eraser: what stays after a deletion or stands again after its undo',
  ),
  'lib/features/today/domain/saved_day_entry_change.dart': (
    2,
    'the row follows a deletion; an undo',
  ),
};

/// Who names a health box and could open it past its store.
final _box = RegExp(
  r'\b(?:HealthRecordsStore|BloodworkEntryStore|UserProfileStore|'
  r'HealthEntryStore|DailyEntryRepository)\s*\.\s*boxName|'
  r"'(?:health_v2_cache|bloodwork_entries|health_daily_entries|"
  r"user_profile|user_identity|health_inventory|streak_day_statuses|"
  r"streak_user_status|daily_log_entries)'",
);

const _boxes = <String, (int, String)>{
  'lib/app/di/guest_memory_move.dart': (1, 'moves to the owner'),
  'lib/app/di/legacy_hold_erasure_binding.dart': (
    4,
    'looks where a record went, before a deletion',
  ),
  'lib/core/export/full_export_service.dart': (11, 'reads'),
  'lib/core/export/records_pdf_kinds.dart': (9, 'names only'),
  'lib/core/services/moved_records.dart': (1, 'moves to the owner'),
  'lib/core/services/owner_traces.dart': (1, 'reads'),
  'lib/core/storage/bloodwork_entry_store.dart': (1, 'the store: refuses'),
  'lib/core/storage/capture_erase_intents.dart': (4, 'deletions'),
  'lib/core/storage/health_entry_store.dart': (1, 'moves to the owner'),
  'lib/core/storage/health_records_store.dart': (1, 'the store: refuses'),
  'lib/core/storage/hive_service.dart': (
    8,
    'opens; stock of supplements refuses; restore of a backup of the person; platform copy',
  ),
  'lib/core/storage/owned_boxes.dart': (3, 'moves, deletes'),
  'lib/core/storage/personal_boxes.dart': (2, 'names only'),
  'lib/core/storage/profile_streak_adoption.dart': (1, 'moves to the owner'),
  'lib/core/storage/user_profile_store.dart': (1, 'the store: asks'),
  'lib/data/repositories/write/body_record_writes.dart': (1, 'target name'),
  'lib/data/repositories/write/health_entry_writes.dart': (1, 'target name'),
  'lib/data/repositories/legacy_entry_lists.dart': (1, 'names only'),
  'lib/data/repositories/legacy_hold_erasure.dart': (
    3,
    'names only, tells the kinds of records apart, and reads',
  ),
  'lib/data/sources/old_entries_search_source.dart': (2, 'reads'),
  'lib/domain/migration/legacy_kind_map.dart': (9, 'names only'),
  'lib/features/today/data/repositories/daily_entry_repository.dart': (
    1,
    'asks',
  ),
};

void main() {
  final code = {
    for (final f in Directory('lib').listSync(recursive: true))
      if (f is File && f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))
        f.path: f.readAsStringSync().replaceAll(_comments, ''),
  };
  Map<String, int> count(Pattern p) => {
    for (final MapEntry(:key, :value) in code.entries)
      if (p.allMatches(value).length case final n when n > 0) key: n,
  };
  Map<String, int> pinned(Map<String, (int, String)> m) =>
      m.map((k, v) => MapEntry(k, v.$1));

  test('every writer of a health value is known', () {
    expect(count(_writer), pinned(_writers));
  });

  test('every write that passes without the consent is known', () {
    expect(count(RegExp(r'HealthValueConsent\s*\.\s*kept\(')), pinned(_exempt));
  });

  test('every place that names a health box is known', () {
    expect(count(_box), pinned(_boxes));
  });

  test('a writer that is said to ask does ask, one that refuses refuses', () {
    final asks = RegExp(
      r'HealthValueConsent\s*\.\s*(?:given|require|guard)\(|'
      r'HealthRecordsStore\s*\.\s*consentTo\(',
    );
    final refuses = RegExp(r'HealthValueConsent\s*\.\s*check\(');
    for (final MapEntry(:key, value: (_, why)) in _writers.entries) {
      if (why.startsWith('asks')) {
        expect(code[key], contains(asks), reason: key);
      }
      if (why == 'refuses') {
        expect(code[key], contains(refuses), reason: key);
      }
    }
  });
}
