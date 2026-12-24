// L2-040 — a retry of the same capture does not stack the mood over itself
// (real controller and brain), and the water day cell is the quick-capture
// sum after a cut between the entry and the cell. Synthetic data only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mood_replacement.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_finance_once.dart';

final _day = DateTime(2026, 11, 8);

Cell _water(double value, {String source = 'quick_capture'}) => Cell(
  id: 'water:2026-11-08',
  family: CellFamily.measurement,
  domain: LifeDomain.health,
  kind: 'water',
  label: 'water',
  occurredAt: _day,
  recordedAt: _day,
  provenance: Provenance.userStated,
  confidence: 1,
  data: {'value': value, 'source': source},
);

DailyEntry _entry(double ml, {String source = 'quick_capture'}) => DailyEntry(
  date: _day,
  trackerType: TrackerTypes.hydrationMl,
  value: ml,
  unit: 'ml',
  source: source,
);

DailyEntry _sleep(double hours, DateTime at) => DailyEntry(
  date: _day,
  trackerType: TrackerTypes.sleepTstMin,
  value: hours * 60,
  unit: 'dk',
  source: 'quick_capture',
  createdAt: at,
);

void main() {
  group('mood keyed by the capture', () {
    late InMemoryBrainRepository repo;
    late MoodBrainController mood;

    setUp(() {
      repo = InMemoryBrainRepository();
      mood = MoodBrainController(
        BrainService(repo: repo, index: InMemorySemanticIndex()),
      );
    });

    Future<Cell> cell() async => (await repo.cellById('mood:2026-11-08'))!;

    test('the same capture twice keeps one layer: erasing it brings back the '
        'mood before it', () async {
      await mood.submitMoodOnly(2, _day);
      await mood.submitMoodOnly(4, _day, captureKey: 'k1');
      await mood.submitMoodOnly(4, _day, captureKey: 'k1');
      final c = await cell();
      expect(c.data['value'], 4);
      expect(c.data[kMoodCaptureKey], 'k1');
      // One layer under it: the mood before the capture, not itself.
      final under = replacedMood(c)!;
      expect(under.data['value'], 2);
      expect(replacedMood(under), isNull);
    });

    test('a retry under a later mood of the day writes nothing', () async {
      await mood.submitMoodOnly(4, _day, captureKey: 'k1');
      await mood.submitMoodOnly(1, _day, captureKey: 'k2');
      await mood.submitMoodOnly(4, _day, captureKey: 'k1');
      final c = await cell();
      expect(c.data['value'], 1);
      expect(moodCarriesCapture(c, 'k1'), isTrue);
      expect(moodCarriesCapture(c, 'k3'), isFalse);
    });

    test('without a key the old behaviour stays (each call a layer)', () async {
      await mood.submitMoodOnly(4, _day);
      await mood.submitMoodOnly(4, _day);
      expect(replacedMood(await cell()), isNotNull);
    });
  });

  group('water day cell', () {
    late Map<String, Cell> cells;
    late List<DailyEntry> entries;
    late List<double> added;

    setUp(() {
      cells = {};
      entries = [];
      added = [];
    });

    Future<void> run(double amount, {required bool fresh}) =>
        captureWaterCellOnce(
          cellId: 'water:2026-11-08',
          amount: amount,
          fresh: fresh,
          cell: (id) async => cells[id],
          // The sources the sink and the eraser sum (one shared set).
          quickEntries: () async => [
            for (final e in entries)
              if (captureWaterSources.contains(e.source)) e,
          ],
          put: (c) async => cells[c.id] = c,
          add: (v) async {
            added.add(v);
            final old = (cells['water:2026-11-08']?.data['value'] as num?) ?? 0;
            cells['water:2026-11-08'] = _water(old + v);
          },
        );

    double value() =>
        (cells['water:2026-11-08']!.data['value'] as num).toDouble();

    test('no cell yet: created with the day sum', () async {
      entries.add(_entry(250));
      await run(250, fresh: true);
      expect(value(), 250);
    });

    test('a cut before the cell: the retry (entry not fresh) finishes it, '
        'and a second retry adds nothing', () async {
      cells['water:2026-11-08'] = _water(250);
      entries.addAll([_entry(250), _entry(500)]); // 500 written, cell not
      await run(500, fresh: false);
      expect(value(), 750);
      await run(500, fresh: false);
      expect(value(), 750);
    });

    test('the onboarding water counts in the sum', () async {
      cells['water:2026-11-08'] = _water(500);
      entries.add(_entry(500, source: 'onboarding_v2'));
      entries.add(_entry(250));
      await run(250, fresh: true);
      expect(value(), 750);
    });

    test('an account switch during the step writes no cell', () async {
      cells['water:2026-11-08'] = _water(250);
      entries.add(_entry(250));
      entries.add(_entry(500));
      await expectLater(
        captureWaterCellOnce(
          cellId: 'water:2026-11-08',
          amount: 500,
          fresh: false,
          cell: (id) async {
            ScopeService.setCurrentUserId('other');
            return cells[id];
          },
          quickEntries: () async => entries,
          put: (c) async => cells[c.id] = c,
          add: (v) async => added.add(v),
        ),
        throwsA(isA<BackupOperationCancelled>()),
      );
      expect(value(), 250);
      ScopeService.setCurrentUserId(null);
    });

    test('a cell of another source gets the amount only when fresh', () async {
      cells['water:2026-11-08'] = _water(1000, source: 'health_kit');
      entries.add(_entry(250));
      await run(250, fresh: false);
      expect(value(), 1000);
      await run(250, fresh: true);
      expect(added, [250]);
    });
  });

  group('sleep day cell', () {
    test('a fresh entry sets it; a retry of an older draft keeps the newest '
        'value; a retry after a cut finishes it', () async {
      final set = <double>[];
      Future<void> run(double h, bool fresh, List<DailyEntry> left) =>
          captureSleepCellOnce(
            hours: h,
            fresh: fresh,
            quickEntries: () async => left,
            set: (v) async => set.add(v),
          );
      await run(7, true, []);
      expect(set, [7]);
      final older = _sleep(7, DateTime(2026, 11, 8, 8));
      final newer = _sleep(8, DateTime(2026, 11, 8, 9));
      await run(7, false, [newer, older]);
      expect(set.last, 8);
      await run(7, false, [older]);
      expect(set.last, 7);
      set.clear();
      await run(7, false, []);
      expect(set, isEmpty);
    });
  });
}
