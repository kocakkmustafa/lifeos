// L2-062 — the measure kind is bound by the real start of the write gate:
// a chosen water entry lands in the health day entries through the gate,
// a retry is no second entry, undo takes it away, another owner reads
// nothing. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/health_measure_port.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([MeasureKind()]);
  });
  tearDown(h.tearDown);

  Future<int> entryCount() async {
    final repo = DailyEntryRepository();
    await repo.ensureBoxOpen();
    return repo.listEntriesByDate(DateTime(2026, 12, 23)).length;
  }

  test('start binds the measure port; a reset clears it', () {
    expect(MeasureEntryPorts.current, isA<HealthMeasurePort>());
    WriteGateRuntime.resetForTest();
    expect(MeasureEntryPorts.current, isNull);
  });

  test('create writes one entry, a retry no second, undo removes it, '
      'another owner reads nothing', () async {
    final item = h.items(kinds, 'dün 2 litre su içtim').single;
    final c = h.commit(kinds);
    final saved = await c.choose(item, ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    expect(await entryCount(), 1);
    expect(await h.db.select(h.db.writeJournals).get(), hasLength(1));
    final port = MeasureEntryPorts.current!;
    expect(await port.total(a, '2026-12-23', MeasureType.water), {'ml': 2000});
    expect(await port.total('acct:user-b', '2026-12-23', MeasureType.water), {});

    final again = await c.choose(item, ownerRefNow: a, now: h.now);
    expect(again.note, StripNote.duplicate);
    expect(await entryCount(), 1);
    expect(await h.db.select(h.db.writeJournals).get(), hasLength(1));

    await c.undo(saved, ownerRefNow: a);
    expect(await entryCount(), 0);
    expect(await port.total(a, '2026-12-23', MeasureType.water), {});
  });

  test('a write for another owner than the signed-in one is refused', () async {
    final item = h.items(kinds, 'dün 2 litre su içtim').single;
    final r = await h.commit(kinds).choose(
      item,
      ownerRefNow: 'acct:user-b',
      now: h.now,
    );
    expect(r.state, isNot(StripItemState.saved));
    expect(await entryCount(), 0);
  });
}
