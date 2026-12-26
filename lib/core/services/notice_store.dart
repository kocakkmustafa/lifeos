import 'package:shared_preferences/shared_preferences.dart';

/// L2-104 — what the phone remembers about notices, outside the encrypted
/// database because it is needed without it: the off switch, the times of the
/// app's own notices, and presses on "Done" the app has not written yet. Only
/// fixed numbers and times: no name, no value, no area.
abstract final class NoticeStore {
  static const offKey = 'notice.off';
  static const _timesKey = 'notice.times';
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

  /// Local times by notice number; the ones not after now have come.
  static List<(int, DateTime)> times(SharedPreferences prefs) => [
    for (final line in prefs.getStringList(_timesKey) ?? const <String>[])
      if (line.split('|') case [final id, final at])
        if ((int.tryParse(id), DateTime.tryParse(at)) case (
          final int id,
          final DateTime at,
        ))
          (id, at),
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
      if (t.$1 != id || !t.$2.isAfter(now)) t,
    if (at != null) (id, at),
  ]);

  /// Nothing is planned any more; what has come still counts.
  static Future<void> forgetPlanned(
    SharedPreferences prefs, {
    required DateTime now,
  }) => _write(prefs, [
    for (final t in _kept(prefs, now))
      if (!t.$2.isAfter(now)) t,
  ]);

  static Iterable<(int, DateTime)> _kept(
    SharedPreferences prefs,
    DateTime now,
  ) => times(
    prefs,
  ).where((t) => t.$2.isAfter(DateTime(now.year, now.month, now.day - 14)));

  static Future<void> _write(
    SharedPreferences prefs,
    List<(int, DateTime)> times,
  ) => prefs.setStringList(_timesKey, [
    for (final (id, at) in times) '$id|${_wall(at)}',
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

  /// Written by the button, also while the app is closed: one entry per
  /// press, so that nothing is read and written back.
  static Future<void> addDone(
    SharedPreferences prefs,
    int id,
    DateTime pressed,
  ) => prefs.setString(
    '$_donePrefix$id.${pressed.millisecondsSinceEpoch}',
    _wall(pressed),
  );

  /// Presses not written yet: entry, notice number, local time.
  static List<(String, int, DateTime)> done(SharedPreferences prefs) => [
    for (final key in prefs.getKeys())
      if (key.startsWith(_donePrefix))
        if ((
              int.tryParse(key.substring(_donePrefix.length).split('.').first),
              DateTime.tryParse(prefs.getString(key) ?? ''),
            )
            case (final int id, final DateTime at))
          (key, id, at),
  ];

  /// Everything a full erasure takes away.
  static Future<void> clear(SharedPreferences prefs) async {
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith('notice.')) await prefs.remove(key);
    }
  }
}
