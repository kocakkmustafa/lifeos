/// L2-220a — counting of the first month, only with the person's own consent
/// (R5, [ConsentPurpose.usageCount]).
///
/// The question: does a new person reach a first entry of their own, and do
/// they come back on day 1, 7 and 30? Four marks answer it ([UsageMark]); each
/// carries only the Monday of the week of the first entry. No content, no kind
/// of record, no amount, no time of day, no device, no version.
///
/// On the phone: the day of the first confirmed record and which marks were
/// reached are kept in one small preference (dates only; the account only as
/// a SHA-256). Nothing leaves the phone unless the signed-in account's consent
/// to counting is on; the server checks that again. A withdrawal closes the
/// counting on this phone for good, and the server removes what it holds.
/// A phone that was in use before this code (the start screens were done)
/// never counts: its first entry is long past. After day 50 the state shrinks
/// to "closed". An erasure of the private data removes the preference too.
library;

import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/consent/consent.dart';

/// One mark, with the day after the first entry from which it counts and the
/// last day of its window.
enum UsageMark {
  firstEntry('first_entry', 0, 0),
  day1('day_1', 1, 1),
  day7('day_7', 7, 13),
  day30('day_30', 30, 36);

  const UsageMark(this.wire, this.fromDay, this.toDay);
  final String wire;
  final int fromDay, toDay;
}

/// The last day after the first entry on which a reached mark is still sent
/// (a phone that was offline sends it late); then the state closes.
const int kUsageCloseAfterDays = 50;

/// The local state. Immutable.
class UsageState {
  const UsageState({
    this.existing = false,
    this.closed = false,
    this.firstDay,
    this.reached = const {},
    this.done = const {},
    this.accountDigest,
  });

  static const UsageState empty = UsageState();

  /// The phone was in use before the counting existed: never counted.
  final bool existing;

  /// Nothing is ever sent again (withdrawn, or the month is over).
  final bool closed;

  /// Local calendar day of the first confirmed entry (date only).
  final DateTime? firstDay;

  /// Marks reached on this phone.
  final Set<UsageMark> reached;

  /// Marks the server answered for (counted, or refused for good).
  final Set<UsageMark> done;

  /// SHA-256 of the account the first mark was sent under; the marks of
  /// this phone never go to another account.
  final String? accountDigest;

  bool get silent => existing || closed;

  UsageState copyWith({
    bool? closed,
    DateTime? firstDay,
    Set<UsageMark>? reached,
    Set<UsageMark>? done,
    String? accountDigest,
  }) => UsageState(
    existing: existing,
    closed: closed ?? this.closed,
    firstDay: firstDay ?? this.firstDay,
    reached: reached ?? this.reached,
    done: done ?? this.done,
    accountDigest: accountDigest ?? this.accountDigest,
  );

  /// Closed, with nothing of the month left.
  UsageState close() => UsageState(existing: existing, closed: true);

  Map<String, Object?> toJson() => {
    'v': 1,
    if (existing) 'existing': true,
    if (closed) 'closed': true,
    if (firstDay != null) 'firstDay': _day(firstDay!),
    if (reached.isNotEmpty) 'reached': [for (final m in reached) m.wire],
    if (done.isNotEmpty) 'done': [for (final m in done) m.wire],
    'account': ?accountDigest,
  };

  /// An unreadable value counts as closed: in doubt nothing is sent.
  static UsageState fromJson(Object? raw) {
    try {
      final j = raw! as Map<String, Object?>;
      Set<UsageMark> marks(Object? list) => {
        for (final w in (list as List?) ?? const [])
          UsageMark.values.firstWhere((m) => m.wire == w),
      };
      final first = j['firstDay'] as String?;
      return UsageState(
        existing: j['existing'] == true,
        closed: j['closed'] == true,
        firstDay: first == null ? null : _parseDay(first),
        reached: marks(j['reached']),
        done: marks(j['done']),
        accountDigest: j['account'] as String?,
      );
    } catch (_) {
      return const UsageState(closed: true);
    }
  }

  static DateTime _parseDay(String s) {
    final d = DateTime.parse(s);
    return DateTime.utc(d.year, d.month, d.day);
  }

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

/// The rules, without storage, network or clock.
abstract final class UsageCounting {
  /// Calendar day of [t] in its own zone, as a UTC date (no summer time).
  static DateTime day(DateTime t) => DateTime.utc(t.year, t.month, t.day);

  static int daysAfter(DateTime first, DateTime today) =>
      day(today).difference(day(first)).inDays;

  /// Monday of the week of [first].
  static DateTime cohortWeek(DateTime first) {
    final d = day(first);
    return d.subtract(Duration(days: d.weekday - DateTime.monday));
  }

  static String wireDay(DateTime d) => UsageState._day(d);

  static String accountDigest(String account) =>
      sha256.convert(utf8.encode('lifeos.usage.account:$account')).toString();

  /// The person confirmed a new record [now].
  static UsageState entry(UsageState s, DateTime now) {
    if (s.silent || s.firstDay != null) return s;
    return s.copyWith(firstDay: day(now), reached: {UsageMark.firstEntry});
  }

  /// The app is open [now]: a return mark whose window holds today is
  /// reached; after [kUsageCloseAfterDays] the state closes. A clock set back
  /// before the first entry changes nothing: the day is not known.
  static UsageState opened(UsageState s, DateTime now) {
    final first = s.firstDay;
    if (s.silent || first == null) return s;
    final d = daysAfter(first, now);
    if (d < 0) return s;
    if (d > kUsageCloseAfterDays) return s.close();
    final reached = {
      ...s.reached,
      for (final m in UsageMark.values)
        if (m != UsageMark.firstEntry && d >= m.fromDay && d <= m.toDay) m,
    };
    return reached.length == s.reached.length
        ? s
        : s.copyWith(reached: reached);
  }

  /// What may be sent now for [account] under [consent]; in the order of
  /// the marks (a return never goes before its first entry).
  static List<UsageMark> due(
    UsageState s,
    ConsentSnapshot consent,
    String? account,
  ) {
    if (s.silent || account == null) return const [];
    if (!consent.isGranted(ConsentPurpose.usageCount, accountId: account)) {
      return const [];
    }
    final digest = s.accountDigest;
    if (digest != null && digest != accountDigest(account)) return const [];
    return [
      for (final m in UsageMark.values)
        if (s.reached.contains(m) && !s.done.contains(m)) m,
    ];
  }

  /// The consent of the account the marks belong to was taken back (or of
  /// the signed-in account, before any mark was sent): close for good.
  static UsageState afterConsent(
    UsageState s,
    ConsentSnapshot consent,
    String? account,
  ) {
    if (s.silent || account == null) return s;
    final digest = s.accountDigest;
    if (digest != null && digest != accountDigest(account)) return s;
    return consent.status(ConsentPurpose.usageCount, accountId: account) ==
            ConsentStatus.withdrawn
        ? s.close()
        : s;
  }
}

/// The server's answer to one mark.
enum UsageAnswer { counted, consentRequired, refused }

/// Sends one mark for the signed-in account.
abstract interface class UsageMarkPort {
  Future<UsageAnswer> send(String account, UsageMark mark, DateTime week);
}

/// The preference that holds [UsageState].
abstract final class UsageStateStore {
  static const key = 'usage.first_month.v1';

  @visibleForTesting
  static Future<SharedPreferences> Function() prefs =
      SharedPreferences.getInstance;

  static Future<UsageState?> read() async {
    final raw = (await prefs()).getString(key);
    if (raw == null) return null;
    try {
      return UsageState.fromJson(jsonDecode(raw));
    } catch (_) {
      return const UsageState(closed: true);
    }
  }

  static Future<void> write(UsageState s) async {
    if (BackupLifecycle.isWiping) throw StateError('erasing');
    await (await prefs()).setString(key, jsonEncode(s.toJson()));
  }
}

/// Runs the rules one step at a time against the store and the server.
class UsageCountingRunner {
  UsageCountingRunner({
    required this.port,
    required this.consent,
    required this.account,
    required this.wasInUse,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final UsageMarkPort port;
  final ConsentSnapshot Function() consent;
  final String? Function() account;

  /// The start screens were done before this code first ran.
  final bool Function() wasInUse;
  final DateTime Function() _clock;

  Future<void> _queue = Future.value();

  Future<void> _step(Future<void> Function() body) {
    final next = _queue.then((_) => body()).catchError((Object _) {});
    _queue = next;
    return next;
  }

  /// The stored state; the first time, whether the phone was in use before
  /// is decided once and kept.
  Future<UsageState> _load() async {
    final stored = await UsageStateStore.read();
    if (stored != null) return stored;
    final s = wasInUse() ? const UsageState(existing: true) : UsageState.empty;
    await UsageStateStore.write(s);
    return s;
  }

  Future<void> _save(UsageState before, UsageState after) async {
    if (identical(before, after)) return;
    await UsageStateStore.write(after);
  }

  /// The app started or came to the front.
  Future<void> opened() => _step(() async {
    final s = await _load();
    final next = UsageCounting.opened(s, _clock());
    await _save(s, next);
    await _send(next);
  });

  /// A person confirmed a new record.
  Future<void> confirmedEntry() => _step(() async {
    final s = await _load();
    final next = UsageCounting.entry(s, _clock());
    await _save(s, next);
    await _send(next);
  });

  /// The consent or the account changed.
  Future<void> consentChanged() => _step(() async {
    final s = await _load();
    final next = UsageCounting.afterConsent(s, consent(), account());
    await _save(s, next);
    await _send(next);
  });

  Future<void> _send(UsageState start) async {
    var s = start;
    final first = s.firstDay;
    if (first == null) return;
    // Consent, account and clock are asked again before every mark: a
    // withdrawal while one is under way stops the next.
    while (true) {
      final who = account();
      final d = UsageCounting.daysAfter(first, _clock());
      if (who == null || d < 0 || d > kUsageCloseAfterDays) return;
      final due = UsageCounting.due(s, consent(), who);
      if (due.isEmpty) return;
      final m = due.first;
      final UsageAnswer answer;
      try {
        answer = await port.send(who, m, UsageCounting.cohortWeek(first));
      } catch (_) {
        return; // offline or slow: the next opening tries again
      }
      if (answer == UsageAnswer.consentRequired) return;
      // Erased while the mark was under way: nothing is written back.
      if (await UsageStateStore.read() == null) return;
      // Refused for good (a mark the server will not take): not counted,
      // never sent again.
      s = s.copyWith(
        done: {...s.done, m},
        accountDigest: UsageCounting.accountDigest(who),
      );
      await UsageStateStore.write(s);
    }
  }
}
