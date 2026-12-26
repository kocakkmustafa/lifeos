// L2-022: an unfinished erase of the guest, applied to its cells before they
// move. The erased health row is still stored here, as it is until the erase
// or the claim removes it.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/features/brain/data/guest_pending_erase.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

const _day = '2026-12-01';
final _at = DateTime.utc(2026, 12, 1, 9);

Cell _cell(String id, Map<String, Object?> data, {DateTime? recordedAt}) =>
    Cell(
      id: id,
      family: CellFamily.event,
      domain: LifeDomain.life,
      kind: id.split(':').first,
      label: id,
      occurredAt: _at,
      recordedAt: recordedAt ?? _at,
      provenance: Provenance.userStated,
      data: {'source': 'quick_capture', ...data},
    );

Map<String, Object> _row(
  String type,
  double value, {
  String time = '09:00',
  String day = _day,
  String source = 'quick_capture',
}) => {
  'trackerType': type,
  'value': value,
  'source': source,
  'date': '${day}T00:00:00.000',
  'createdAt': '${day}T$time:00.000',
};

CaptureEraseIntent _mood({int step = 0}) => CaptureEraseIntent(
  kind: 'mood',
  day: _day,
  cellRev: _at.millisecondsSinceEpoch,
  step: step,
);

void main() {
  group('mood', () {
    final cell = _cell('mood:$_day', {'value': 3});

    test('the erased cell goes', () {
      expect(guestPendingErase([_mood()], const {})(cell), isNull);
    });

    for (final (key, value) in <(String, Object)>[
      ('note', 'my words'),
      ('gratitude', 'the sun'),
      ('factors', ['work']),
    ]) {
      test('a cell with the own words of the person ($key) stays', () {
        final own = _cell('mood:$_day', {'value': 3, key: value});
        expect(guestPendingErase([_mood()], const {})(own), same(own));
      });
    }

    test('empty words are no words', () {
      final empty = _cell('mood:$_day', {
        'value': 3,
        'note': '  ',
        'factors': const <String>[],
      });
      expect(guestPendingErase([_mood()], const {})(empty), isNull);
    });

    test('a cell written again after the erase stays', () {
      final again = _cell('mood:$_day', {
        'value': 5,
      }, recordedAt: _at.add(const Duration(minutes: 1)));
      expect(guestPendingErase([_mood()], const {})(again), same(again));
    });

    test('from step 1 on the cell is no longer the erased one', () {
      for (final step in [1, 2]) {
        final rule = guestPendingErase([_mood(step: step)], const {});
        expect(rule(cell), same(cell), reason: 'step $step');
      }
    });

    test('another day and a cell from elsewhere stay', () {
      final rule = guestPendingErase([_mood()], const {});
      final other = _cell('mood:2026-12-02', {'value': 3});
      final typed = _cell('mood:$_day', {'value': 3, 'source': 'check_in'});
      expect(rule(other), same(other));
      expect(rule(typed), same(typed));
    });
  });

  group('water', () {
    const erase = CaptureEraseIntent(kind: 'water', day: _day, entryId: 'w1');
    final cell = _cell('water:$_day', {'value': 700});

    test('is counted without the erased row, although it is still stored', () {
      final left = guestPendingErase(
        [erase],
        {
          'w1': _row('hydration_ml', 500),
          'w2': _row('hydration_ml', 200),
          'other day': _row('hydration_ml', 50, day: '2026-12-02'),
          'other kind': _row('sleep_tst_min', 60),
          'not quick': _row('hydration_ml', 90, source: 'manual'),
        },
      )(cell);
      expect(left!.data['value'], 200);
    });

    test('goes when only the erased row was there', () {
      final rule = guestPendingErase(
        [erase],
        {'w1': _row('hydration_ml', 500)},
      );
      expect(rule(cell), isNull);
    });
  });

  group('sleep', () {
    const erase = CaptureEraseIntent(kind: 'sleep', day: _day, entryId: 's3');
    final cell = _cell('sleep:$_day', {'value': 9});

    test('the newest row left counts, whatever the stored order', () {
      final left = guestPendingErase(
        [erase],
        {
          's3': _row('sleep_tst_min', 540, time: '12:00'),
          's2': _row('sleep_tst_min', 420, time: '11:00'),
          's1': _row('sleep_tst_min', 300, time: '10:00'),
        },
      )(cell);
      expect(left!.data['value'], 7);
    });

    test('goes when no row is left', () {
      final rule = guestPendingErase(
        [erase],
        {'s3': _row('sleep_tst_min', 540)},
      );
      expect(rule(cell), isNull);
    });
  });

  group('a day a story entry stands in (L2-100)', () {
    CaptureEraseIntent erase(String kind) =>
        CaptureEraseIntent(kind: kind, day: _day, entryId: 'e-1');

    test(
      'water keeps the share of the story, also with no quick entry left',
      () {
        final cell = _cell('water:$_day', {
          'value': 2250,
          'story': {'s-1': 2000},
        });
        final rows = {'e-1': _row('hydration_ml', 250)};
        final left = guestPendingErase([erase('water')], rows)(cell);
        expect(left?.data['value'], 2000);
        expect(left?.data['story'], {'s-1': 2000});
      },
    );

    test('sleep told in a story is not the erased entry', () {
      final cell = _cell('sleep:$_day', {
        'value': 7,
        'story': {'s-1': 7},
      });
      final rows = {'e-1': _row('sleep_tst_min', 360)};
      expect(guestPendingErase([erase('sleep')], rows)(cell), same(cell));
    });
  });
}
