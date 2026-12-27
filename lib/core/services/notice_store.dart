import 'package:shared_preferences/shared_preferences.dart';

/// One notice of the app's own, planned or come.
typedef PlannedNotice = ({int id, DateTime at, int instant, bool come});

/// L2-104 — what the phone remembers about notices, outside the encrypted
/// database because it is needed without it: the off switch, the times of the
/// app's own notices, and presses on "Done" the app has not written yet. Only
/// fixed numbers and times: no name, no value, no area.
abstract final class NoticeStore {
  static const offKey = 'notice.off';
  static const _timesKey = 'notice.times';
  static const _toldKey = 'notice.told';
  static const _offsetKey = 'notice.offset';
  static const _offsetBeforeKey = 'notice.offsetBefore';
  static const _donePrefix = 'notice.done.';

  /// A press nobody could write is given up after this time.
  static const doneKept = Duration(days: 7);

  /// The person switched every notice of the app off.
  static bool isOff(SharedPreferences prefs) => prefs.getBool(offKey) ?? false;

  static Future<void> setOff(
    SharedPreferences prefs, {
    required bool off,
  }) async {
    if (!await prefs.setBool(offKey, off)) {
      throw StateError('Notice switch was not saved');
    }
  }

  /// The app's own notices: `at` is the day and hour on the clock where it was
  /// planned, `come` whether that moment has passed, also after a journey into
  /// another time zone.
  static List<PlannedNotice> times(
    SharedPreferences prefs, {
    required DateTime now,
  }) => [
    for (final line in prefs.getStringList(_timesKey) ?? const <String>[])
      if (line.split('|') case [final id, final at, final instant])
        if ((int.tryParse(id), DateTime.tryParse(at), int.tryParse(instant))
            case (final int id, final DateTime at, final int instant))
          (
            id: id,
            at: at,
            instant: instant,
            come: instant <= now.millisecondsSinceEpoch,
          ),
  ];

  /// [id] is planned for [at], or for no time any more when null. What has
  /// come stays for two weeks: the budget counts it.
  static Future<void> plan(
    SharedPreferences prefs,
    int id,
    DateTime? at, {
    required DateTime now,
  }) => _write(prefs, [
    for (final t in _kept(prefs, now))
      if (t.id != id || t.come) t,
    if (at != null)
      (id: id, at: at, instant: at.millisecondsSinceEpoch, come: false),
  ]);

  /// Nothing is planned any more; what has come still counts. A bill whose
  /// notice will not come is not told.
  static Future<void> forgetPlanned(
    SharedPreferences prefs, {
    required DateTime now,
  }) async {
    await _write(prefs, [
      for (final t in _kept(prefs, now))
        if (t.come) t,
    ]);
    await tellAt(prefs, const [], null, now: now);
  }

  /// Bills whose notice has come, as numbers that name neither bill nor
  /// account ([bills] of [tellAt] below).
  static Set<int> told(SharedPreferences prefs, {required DateTime now}) => {
    for (final (bill, instant) in _told(prefs))
      if (instant <= now.millisecondsSinceEpoch) bill,
  };

  /// The bills one planned notice speaks of. It replaces what was planned
  /// before; what has come is kept for a month.
  static Future<void> tellAt(
    SharedPreferences prefs,
    Iterable<int> bills,
    DateTime? at, {
    required DateTime now,
  }) {
    final ms = now.millisecondsSinceEpoch;
    final told = [
      for (final (bill, instant) in _told(prefs))
        if (instant <= ms && ms - instant < 31 * Duration.millisecondsPerDay)
          '$bill|$instant',
      if (at != null)
        for (final bill in bills) '$bill|${at.millisecondsSinceEpoch}',
    ];
    return told.isEmpty
        ? prefs.remove(_toldKey)
        : prefs.setStringList(_toldKey, told);
  }

  static Iterable<(int, int)> _told(SharedPreferences prefs) sync* {
    for (final line in prefs.getStringList(_toldKey) ?? const <String>[]) {
      if (line.split('|') case [final bill, final instant]) {
        if ((int.tryParse(bill), int.tryParse(instant)) case (
          final int bill,
          final int instant,
        )) {
          yield (bill, instant);
        }
      }
    }
  }

  static Iterable<PlannedNotice> _kept(SharedPreferences prefs, DateTime now) =>
      times(
        prefs,
        now: now,
      ).where((t) => t.at.isAfter(DateTime(now.year, now.month, now.day - 14)));

  static Future<void> _write(
    SharedPreferences prefs,
    List<PlannedNotice> times,
  ) => times.isEmpty
      ? prefs.remove(_timesKey)
      : prefs.setStringList(_timesKey, [
          for (final t in times) '${t.id}|${_wall(t.at)}|${t.instant}',
        ]);

  /// The time on the clock, without a zone.
  static String _wall(DateTime d) => DateTime(
    d.year,
    d.month,
    d.day,
    d.hour,
    d.minute,
    d.second,
    d.millisecond,
  ).toIso8601String();

  /// Offset of the zone the reminders are planned in: after a journey they
  /// come by the old clock until they are planned again. The one before stays
  /// with the moment of the change: a notice of then may still be on the
  /// screen.
  static Future<void> setPlanOffset(
    SharedPreferences prefs,
    Duration offset, {
    required DateTime now,
  }) async {
    final was = prefs.getInt(_offsetKey);
    if (was == offset.inMinutes) return;
    if (was != null) {
      await prefs.setString(
        _offsetBeforeKey,
        '$was|${now.millisecondsSinceEpoch}',
      );
    }
    await prefs.setInt(_offsetKey, offset.inMinutes);
  }

  /// The clock changed and the system was told to keep every planned notice
  /// at its hour on the new one: the moments follow. What that hour has
  /// already passed for will not come; a bill it spoke of is not told.
  static Future<void> toNewClock(
    SharedPreferences prefs, {
    required DateTime now,
  }) async {
    final ms = now.millisecondsSinceEpoch;
    final moved = <int, int>{};
    final times = <PlannedNotice>[];
    for (final t in _kept(prefs, now).toList()) {
      if (t.come) {
        times.add(t);
        continue;
      }
      // Kept without a zone, so it is read by the clock of now.
      final instant = t.at.millisecondsSinceEpoch;
      if (instant <= ms) continue;
      moved[t.instant] = instant;
      times.add((id: t.id, at: t.at, instant: instant, come: false));
    }
    final told = [
      for (final (bill, instant) in _told(prefs))
        if (instant <= ms)
          '$bill|$instant'
        else if (moved[instant] case final int instant)
          '$bill|$instant',
    ];
    await _write(prefs, times);
    await (told.isEmpty
        ? prefs.remove(_toldKey)
        : prefs.setStringList(_toldKey, told));
  }

  /// Written by the button, also while the app is closed: one entry per
  /// press, so that nothing is read and written back.
  static Future<void> addDone(
    SharedPreferences prefs,
    int id,
    DateTime pressed,
  ) {
    final offset = prefs.getInt(_offsetKey) ?? pressed.timeZoneOffset.inMinutes;
    final planned = pressed.toUtc().add(Duration(minutes: offset));
    var before = '';
    if ((prefs.getString(_offsetBeforeKey) ?? '').split('|') case [
      final a,
      final b,
    ]) {
      if ((int.tryParse(a), int.tryParse(b)) case (
        final int was,
        final int changed,
      )) {
        final ago = (pressed.millisecondsSinceEpoch - changed) ~/ 60000;
        // A day later every reminder has come by the new clock.
        if (ago < Duration.minutesPerDay) {
          final at = pressed.toUtc().add(Duration(minutes: was));
          before = '|${_wall(at)}|$ago';
        }
      }
    }
    return prefs.setString(
      '$_donePrefix$id.${pressed.millisecondsSinceEpoch}',
      '${_wall(pressed)}|${_wall(planned)}$before',
    );
  }

  /// Presses not written yet: `pressed` by the clock of the person,
  /// `planned` by the clock the reminder was planned in, `before` by the one
  /// everything was planned in until so many minutes before the press.
  static List<
    ({
      String key,
      int id,
      DateTime pressed,
      DateTime planned,
      ({DateTime at, int minutesAgo})? before,
    })
  >
  done(SharedPreferences prefs) => [
    for (final key in prefs.getKeys())
      if (key.startsWith(_donePrefix))
        if ((
              int.tryParse(key.substring(_donePrefix.length).split('.').first),
              (prefs.getString(key) ?? '').split('|'),
            )
            case (final int id, [final a, final b, ...final more]))
          if ((DateTime.tryParse(a), DateTime.tryParse(b)) case (
            final DateTime pressed,
            final DateTime planned,
          ))
            (
              key: key,
              id: id,
              pressed: pressed,
              planned: planned,
              before: switch (more) {
                [final at, final ago] => switch ((
                  DateTime.tryParse(at),
                  int.tryParse(ago),
                )) {
                  (final DateTime at, final int ago) => (
                    at: at,
                    minutesAgo: ago,
                  ),
                  _ => null,
                },
                _ => null,
              },
            ),
  ];

  static Future<void> dropDone(SharedPreferences prefs, String key) =>
      prefs.remove(key);

  /// Everything a full erasure takes away.
  static Future<void> clear(SharedPreferences prefs) async {
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith('notice.')) await prefs.remove(key);
    }
  }
}
