import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:lifeos/application/providers/app_day_provider.dart';

/// The clock, the midnight timer and the way back from the background in the
/// hands of a test: nothing waits for real time.
class DayTurn {
  DayTurn(this.now);

  DateTime now;
  final waits = <DayTimer>[];
  final _back = <void Function()>[];

  List<DayTimer> get active => [
    for (final w in waits)
      if (w.isActive) w,
  ];

  List<Override> get overrides => [
    dayClockProvider.overrideWithValue(() => now),
    dayMidnightTimerProvider.overrideWithValue((wait, then) {
      final t = DayTimer(wait, then);
      waits.add(t);
      return t;
    }),
    dayResumeHookProvider.overrideWithValue((onResume) {
      _back.add(onResume);
      return () => _back.remove(onResume);
    }),
  ];

  /// The app stays open until [at]; the timer that waits for midnight ends.
  void midnight(DateTime at) {
    now = at;
    for (final t in active) {
      t.fire();
    }
  }

  /// The app was in the background until [at]; no timer ran meanwhile.
  void comeBack(DateTime at) {
    now = at;
    for (final b in [..._back]) {
      b();
    }
  }
}

class DayTimer implements Timer {
  DayTimer(this.wait, this._then);
  final Duration wait;
  final void Function() _then;
  bool _active = true;

  void fire() {
    _active = false;
    _then();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => _active ? 0 : 1;
}
