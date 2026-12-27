// L2-102 — the ritual's day ledger in the personal meta: per owner, last 14
// dates, a slot never goes back, a failed write still keeps the app from
// asking twice, a closed box is unreadable (= not due). Store functions are
// passed in; no box.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/ritual/ritual_ledger_store.dart';
import 'package:lifeos/domain/ritual/ritual_plan.dart';

void main() {
  late Map<String, Map<String, dynamic>> boxes;
  var failWrites = false;
  var open = true;

  RitualLedger ledger() => PersonalMetaRitualLedger(
    read: ({String? scope}) => {...?boxes[scope]},
    write: (data, {String? scope}) async {
      if (failWrites) throw StateError('no key');
      (boxes[scope!] ??= {}).addAll(data);
    },
    isOpen: () => open,
  );

  final d24 = DateTime(2026, 12, 24, 9);

  setUp(() {
    boxes = {};
    failWrites = false;
    open = true;
    PersonalMetaRitualLedger.debugReset();
  });

  test(
    'marks and answers per owner and date; another owner sees none',
    () async {
      final l = ledger();
      expect(
        await l.status('acct:a', d24, RitualSlot.morning),
        RitualDayStatus.none,
      );
      await l.mark('acct:a', d24, RitualSlot.morning, RitualDayStatus.started);
      await l.answer('acct:a', d24, RitualQuestion.spend);
      await l.answer('acct:a', d24, RitualQuestion.spend);
      expect(
        await l.status('acct:a', d24, RitualSlot.morning),
        RitualDayStatus.started,
      );
      expect(await l.answered('acct:a', d24), {RitualQuestion.spend});
      expect(
        await l.status('acct:b', d24, RitualSlot.morning),
        RitualDayStatus.none,
      );
      expect(await l.answered('guest', d24), isEmpty);
      expect(boxes.keys, ['a']);
      final stored = boxes['a']![ritualDaysKey] as Map;
      expect((stored['days'] as Map)['2026-12-24'], {
        'morning': 'started',
        'asked': ['spend'],
      });
    },
  );

  test('a slot never goes back: finished stays over started', () async {
    final l = ledger();
    await l.mark('acct:a', d24, RitualSlot.evening, RitualDayStatus.finished);
    await l.mark('acct:a', d24, RitualSlot.evening, RitualDayStatus.started);
    expect(
      await l.status('acct:a', d24, RitualSlot.evening),
      RitualDayStatus.finished,
    );
    await l.mark('acct:a', d24, RitualSlot.morning, RitualDayStatus.skipped);
    await l.mark('acct:a', d24, RitualSlot.morning, RitualDayStatus.finished);
    expect(
      await l.status('acct:a', d24, RitualSlot.morning),
      RitualDayStatus.skipped,
    );
  });

  test('only the last 14 dates are kept', () async {
    final l = ledger();
    for (var i = 0; i < 20; i++) {
      await l.answer('acct:a', DateTime(2026, 12, 1 + i), RitualQuestion.open);
    }
    final days = (boxes['a']![ritualDaysKey] as Map)['days'] as Map;
    expect(days, hasLength(kRitualDaysKept));
    expect(days.keys.first, '2026-12-07');
    expect(await l.answered('acct:a', DateTime(2026, 12, 1)), isEmpty);
  });

  test(
    'a failed write throws, and the change still holds in this process',
    () async {
      final l = ledger();
      failWrites = true;
      await expectLater(
        l.mark('acct:a', d24, RitualSlot.morning, RitualDayStatus.finished),
        throwsStateError,
      );
      expect(
        await l.status('acct:a', d24, RitualSlot.morning),
        RitualDayStatus.finished,
      );
      failWrites = false;
      await l.answer('acct:a', d24, RitualQuestion.sleep);
      final day =
          ((boxes['a']![ritualDaysKey] as Map)['days'] as Map)['2026-12-24'];
      expect(day, {
        'morning': 'finished',
        'asked': ['sleep'],
      });
      PersonalMetaRitualLedger.forgetUnsaved();
      expect(
        await l.status('acct:a', d24, RitualSlot.morning),
        RitualDayStatus.finished,
      );
    },
  );

  test('off is per owner and can be taken back', () async {
    final l = ledger();
    expect(await l.isOff('acct:a'), isFalse);
    await l.setOff('acct:a', true);
    expect(await l.isOff('acct:a'), isTrue);
    expect(await l.isOff('acct:b'), isFalse);
    await l.setOff('acct:a', false);
    expect(await l.isOff('acct:a'), isFalse);
  });

  test(
    'a closed box cannot be read; an unknown owner key is refused',
    () async {
      open = false;
      final l = ledger();
      await expectLater(
        l.status('acct:a', d24, RitualSlot.morning),
        throwsStateError,
      );
      await expectLater(l.isOff('acct:a'), throwsStateError);
      open = true;
      await expectLater(l.answered('nobody', d24), throwsArgumentError);
    },
  );

  test('a closed box is opened first, once per need, and then read', () async {
    boxes['a'] = {
      ritualDaysKey: {'off': true, 'days': <String, dynamic>{}},
    };
    open = false;
    var asked = 0;
    final l = PersonalMetaRitualLedger(
      read: ({String? scope}) => {...?boxes[scope]},
      write: (data, {String? scope}) async =>
          (boxes[scope!] ??= {}).addAll(data),
      isOpen: () => open,
      ensureOpen: () async {
        asked++;
        return open = true;
      },
    );
    expect(await l.isOff('acct:a'), isTrue);
    expect(await l.isOff('acct:a'), isTrue);
    expect(asked, 1);
    open = false;
    await l.setOff('acct:a', false);
    expect(await l.isOff('acct:a'), isFalse);
    expect(asked, 2);
  });

  test('a stored value of another shape reads as nothing', () async {
    boxes['a'] = {
      ritualDaysKey: {
        'days': {
          '2026-12-24': 'x',
          '2026-12-23': {
            'asked': ['nope', 'mood'],
          },
        },
      },
    };
    final l = ledger();
    expect(
      await l.status('acct:a', d24, RitualSlot.morning),
      RitualDayStatus.none,
    );
    expect(await l.answered('acct:a', DateTime(2026, 12, 23)), {
      RitualQuestion.mood,
    });
  });
}
