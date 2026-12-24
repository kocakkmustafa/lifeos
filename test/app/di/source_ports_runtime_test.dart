// L2-156 — the start of the gate binds the three source ports (a Daylio
// mood, a Loop habit check, a Day One entry) and the journal's item-wise
// undo; the test reset clears them and the bound brain store.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/habit_check_port_binding.dart';
import 'package:lifeos/app/di/journal_entry_port_binding.dart';
import 'package:lifeos/app/di/mood_entry_port_binding.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/kinds/journal_entry_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/domain/write_gate/item_list_undo.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    WriteGateRuntime.resetForTest();
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });
  tearDown(() async {
    WriteGateRuntime.resetForTest();
    await db.close();
  });

  test('the start binds the mood, habit check and journal entry ports and '
      'the journal\'s item-wise undo', () async {
    expect(MoodEntryPorts.current, isNull);
    expect(HabitCheckPorts.current, isNull);
    expect(JournalEntryPorts.current, isNull);
    final store = DriftWriteJournalStore(db);
    await startWriteGateRuntime(
      db,
      runtimeOverride: WriteGateRuntime(
        journal: store,
        executor: DriftJournalExecutor.unsealedForTest(
          journal: store,
          data: FakeExecutor(),
        ),
        planFor: (_) async => null,
      ),
      diag: (_) {},
    );
    expect(MoodEntryPorts.current, isA<GateMoodEntryPort>());
    expect(HabitCheckPorts.current, isA<GateHabitCheckPort>());
    expect(JournalEntryPorts.current, isA<GateJournalEntryPort>());
    expect(ItemListUndo.fieldOf(JournalGateWriter.kind), 'entries');
  });

  test('the test reset clears the three ports, the item-wise undo and the '
      'bound brain store', () {
    bindMoodEntryPort();
    bindHabitCheckPort(db);
    bindJournalEntryPort();
    BrainStore.bound = BrainStore.memory();
    WriteGateRuntime.resetForTest();
    expect(MoodEntryPorts.current, isNull);
    expect(HabitCheckPorts.current, isNull);
    expect(JournalEntryPorts.current, isNull);
    expect(ItemListUndo.fieldOf(JournalGateWriter.kind), isNull);
    expect(BrainStore.bound, isNull);
  });
}
