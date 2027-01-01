/// L2-102 — the ritual's day ledger: per owner and local date, whether the
/// morning and the evening were started, finished or skipped, and which
/// questions were asked. Kept in the personal meta of the owner's scope
/// (encrypted box `app_meta_personal`, key [ritualDaysKey]), last 14 dates
/// only; never a word of an answer. The owner's own off switch lives there
/// too.
library;

import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/domain/ritual/ritual_plan.dart';

/// Personal meta key. Value: `{'off': bool?, 'days': {'YYYY-MM-DD':
/// {'morning': status, 'evening': status, 'asked': [question names]}}}`.
const String ritualDaysKey = 'ritual_days';

/// Dates kept; older ones are dropped at the next write.
const int kRitualDaysKept = 14;

enum RitualDayStatus { none, started, finished, skipped }

abstract interface class RitualLedger {
  Future<RitualDayStatus> status(
    String ownerRef,
    DateTime localDate,
    RitualSlot slot,
  );
  Future<Set<RitualQuestion>> answered(String ownerRef, DateTime localDate);
  Future<void> mark(
    String ownerRef,
    DateTime localDate,
    RitualSlot slot,
    RitualDayStatus status,
  );
  Future<void> answer(String ownerRef, DateTime localDate, RitualQuestion q);

  /// The owner switched the ritual off (contract change 2026-12-25).
  Future<bool> isOff(String ownerRef);
  Future<void> setOff(String ownerRef, bool off);
}

/// The scope of an owner key ('guest' or 'acct:<scope>').
String _scopeOf(String ownerRef) {
  if (ownerRef == 'guest') return 'guest';
  if (ownerRef.startsWith('acct:') && ownerRef.length > 5) {
    return ownerRef.substring(5);
  }
  throw ArgumentError.value(ownerRef, 'ownerRef', 'not an owner key');
}

/// A slot never goes back: finished and skipped stay, started stays over
/// none.
int _rank(RitualDayStatus s) => switch (s) {
  RitualDayStatus.none => 0,
  RitualDayStatus.started => 1,
  RitualDayStatus.finished => 2,
  RitualDayStatus.skipped => 2,
};

RitualDayStatus _statusNamed(Object? v) {
  for (final s in RitualDayStatus.values) {
    if (s.name == v) return s;
  }
  return RitualDayStatus.none;
}

/// The ledger in the personal meta box. A closed box is opened first; one
/// that does not open throws (the caller counts that as "not due": asking
/// nothing is safer than asking twice). Changes run one after another; a
/// change whose write failed is still kept for the rest of the process, so a
/// failed write never makes the app ask again, and it is written with the
/// next change of the owner.
class PersonalMetaRitualLedger implements RitualLedger {
  const PersonalMetaRitualLedger({
    this.read = PersonalMetaBox.read,
    this.write = PersonalMetaBox.write,
    this.isOpen = _boxOpen,
    this.ensureOpen = PersonalMetaBox.ensureOpen,
  });

  final Map<String, dynamic> Function({String? scope}) read;
  final Future<void> Function(Map<String, dynamic> data, {String? scope}) write;
  final bool Function() isOpen;

  /// Asked when the box is closed; false = it cannot be read now.
  final Future<bool> Function() ensureOpen;

  static bool _boxOpen() => Hive.isBoxOpen(PersonalMetaBox.boxName);

  static Future<void> _queue = Future<void>.value();

  /// Owner -> the value of changes not written yet (memory only).
  static final Map<String, Map<String, dynamic>> _unsaved = {};

  /// Tests: forget the changes of this process.
  static void debugReset() {
    _unsaved.clear();
    _queue = Future<void>.value();
  }

  /// Forgets what this process kept for owners (an erase).
  static void forgetUnsaved() => _unsaved.clear();

  Future<Map<String, dynamic>> _stored(String ownerRef) async {
    if (!isOpen() && !await ensureOpen()) {
      throw StateError('ritual ledger is not readable');
    }
    final raw = read(scope: _scopeOf(ownerRef))[ritualDaysKey];
    return raw is Map ? _copy(raw) : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> _value(String ownerRef) async =>
      _unsaved[ownerRef] ?? await _stored(ownerRef);

  static Map<String, dynamic> _copy(Map raw) {
    final days = raw['days'];
    return {
      if (raw['off'] == true) 'off': true,
      'days': {
        if (days is Map)
          for (final e in days.entries)
            if (e.value is Map)
              e.key.toString(): Map<String, dynamic>.from(e.value as Map),
      },
    };
  }

  Future<Map<String, dynamic>?> _day(
    String ownerRef,
    DateTime localDate,
  ) async {
    final days = (await _value(ownerRef))['days'];
    final day = days is Map ? days[ritualDateKey(localDate)] : null;
    return day is Map ? Map<String, dynamic>.from(day) : null;
  }

  @override
  Future<RitualDayStatus> status(
    String ownerRef,
    DateTime localDate,
    RitualSlot slot,
  ) async => _statusNamed((await _day(ownerRef, localDate))?[slot.name]);

  @override
  Future<Set<RitualQuestion>> answered(
    String ownerRef,
    DateTime localDate,
  ) async {
    final asked = (await _day(ownerRef, localDate))?['asked'];
    return {
      if (asked is List)
        for (final n in asked) ?ritualQuestionNamed(n?.toString()),
    };
  }

  @override
  Future<bool> isOff(String ownerRef) async =>
      (await _value(ownerRef))['off'] == true;

  @override
  Future<void> setOff(String ownerRef, bool off) => _change(ownerRef, (v) {
    if (off) {
      v['off'] = true;
    } else {
      v.remove('off');
    }
  });

  @override
  Future<void> mark(
    String ownerRef,
    DateTime localDate,
    RitualSlot slot,
    RitualDayStatus status,
  ) => _change(ownerRef, (v) {
    final day = _dayOf(v, localDate);
    if (_rank(status) > _rank(_statusNamed(day[slot.name]))) {
      day[slot.name] = status.name;
    }
  });

  @override
  Future<void> answer(String ownerRef, DateTime localDate, RitualQuestion q) =>
      _change(ownerRef, (v) {
        final day = _dayOf(v, localDate);
        final asked = {
          ...?(day['asked'] as List?)?.map((e) => e.toString()),
          q.name,
        };
        day['asked'] = asked.toList()..sort();
      });

  static Map<String, dynamic> _dayOf(Map<String, dynamic> v, DateTime date) {
    final days = v['days'] as Map<String, dynamic>;
    return (days[ritualDateKey(date)] ??= <String, dynamic>{})
        as Map<String, dynamic>;
  }

  Future<void> _change(
    String ownerRef,
    void Function(Map<String, dynamic> value) edit,
  ) {
    final scope = _scopeOf(ownerRef);
    final done = _queue.then((_) async {
      final value = _copy(await _value(ownerRef));
      edit(value);
      final days = value['days'] as Map<String, dynamic>;
      final keys = days.keys.toList()..sort();
      for (final old in keys.take(
        keys.length > kRitualDaysKept ? keys.length - kRitualDaysKept : 0,
      )) {
        days.remove(old);
      }
      _unsaved[ownerRef] = value;
      await write({ritualDaysKey: value}, scope: scope);
      if (identical(_unsaved[ownerRef], value)) _unsaved.remove(ownerRef);
    });
    // The queue goes on after a failure; the caller sees the failure.
    _queue = done.then<void>((_) {}, onError: (Object _) {});
    return done;
  }
}
