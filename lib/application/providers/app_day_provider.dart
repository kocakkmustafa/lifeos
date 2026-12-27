import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/application/providers/clock_provider.dart';

/// The local clock the day is read from; tests pass their own.
final dayClockProvider = Provider<DateTime Function()>(
  (ref) => ref.watch(clockProvider).now,
);

/// Makes the one timer that waits for midnight (tests pass their own).
final dayMidnightTimerProvider =
    Provider<Timer Function(Duration, void Function())>((ref) => Timer.new);

/// Registers a callback for "the app came back to the front" and returns how
/// to remove it. A suspended app gets no timer, so the day is looked at again
/// then. Without a binding (a plain unit test) nothing is registered.
final dayResumeHookProvider =
    Provider<void Function() Function(void Function() onResume)>((ref) {
      return (onResume) {
        try {
          final l = AppLifecycleListener(onResume: onResume);
          return l.dispose;
        } catch (_) {
          return () {};
        }
      };
    });

/// The one "today" of the app: the local calendar day, at its first moment.
///
/// It moves on at midnight and when the app comes back to the front, in both
/// directions (a clock or a time zone set back counts too). Whoever keeps a
/// result that depends on today watches this; whoever writes a record reads
/// the clock itself, or asks [AppDay.check] first.
///
/// The timer runs only while somebody listens. When nobody does, the next
/// look reads the clock again, so an old day is never handed out.
class AppDay extends Notifier<DateTime> {
  Timer? _midnight;

  @override
  DateTime build() {
    final now = ref.watch(dayClockProvider)();
    var idle = false;
    ref.onDispose(() => _midnight?.cancel());
    ref.onDispose(ref.watch(dayResumeHookProvider)(check));
    ref.onResume(() => idle = false);
    ref.onCancel(() {
      idle = true;
      _midnight?.cancel();
      scheduleMicrotask(() {
        if (!ref.mounted) return;
        if (idle) {
          ref.invalidateSelf();
        } else {
          check();
        }
      });
    });
    _wait(now);
    return dayOf(now);
  }

  static DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Looks at the clock again and returns today.
  DateTime check() {
    // A callback that comes late, after the end: nothing to move any more.
    if (!ref.mounted) return dayOf(DateTime.now());
    final now = ref.read(dayClockProvider)();
    final day = dayOf(now);
    // Compared as moments: after a change of the time zone the same date
    // begins at another moment, and the old one may read as the day before.
    if (day != state) state = day;
    _wait(now);
    return day;
  }

  /// Until the next local midnight: 23 or 25 hours where the clock changes.
  void _wait(DateTime now) {
    _midnight?.cancel();
    final next = DateTime(now.year, now.month, now.day + 1);
    _midnight = ref.read(dayMidnightTimerProvider)(next.difference(now), check);
  }
}

final appDayProvider = NotifierProvider<AppDay, DateTime>(AppDay.new);

/// A day, week or month somebody looks at: today's until they choose another
/// one. A chosen one stays when the day moves on; who stood on today goes
/// along. Kept as year, month and day, so a time zone does not shift it.
class ChosenDay {
  (int, int, int)? _chosen;
  (int, int, int)? _picked;

  /// What to show, when [current] is the one that holds today.
  DateTime resolve(DateTime current) {
    final c = _chosen;
    if (c == null) return current;
    final day = DateTime(c.$1, c.$2, c.$3);
    // The chosen one has become today's: from here on it moves along.
    if (day == current) _chosen = null;
    return day;
  }

  void choose(DateTime day, {required DateTime current}) {
    _picked = (day.year, day.month, day.day);
    _chosen = day == current ? null : _picked;
  }

  /// The last choice itself, also after it became today's and moved along:
  /// a day somebody chose is a date, not a distance from today.
  DateTime? get picked => switch (_picked) {
    (final y, final m, final d) => DateTime(y, m, d),
    null => null,
  };
}
