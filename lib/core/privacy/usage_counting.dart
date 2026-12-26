/// L2-220a — counting of the first month, only with the person's own consent
/// (R5, [ConsentPurpose.usageCount]).
///
/// The question: does a new person reach a first entry of their own, and do
/// they come back on day 1, 7 and 30? Four marks answer it ([UsageMark]); each
/// carries only the Monday of the week of the first entry. No content, no kind
/// of record, no amount, no time of day, no device, no version.
///
/// On the phone: the day of the first confirmed record, the marks reached and
/// a SHA-256 of the account they belong to are kept in one small preference.
/// Nothing leaves the phone unless that account's consent to counting is on;
/// the server checks that again.
///
/// Counted is only who allowed it by the day of the first entry, and only if
/// the first mark went out on that day. Who allows it later, or whose phone
/// sends it later, has come back already: counting them would make the return
/// look better than it is. So a day later, without both, the state shrinks to
/// "closed" and the day is gone. A withdrawal closes for good, and the server
/// removes what it holds and takes nothing more of that account. A phone that was in use before this code (the
/// start screens were done) never counts. After day 50 the state closes. An
/// erasure of the private data removes the preference too.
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
    this.offered = false,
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

  /// SHA-256 of the account of the first entry (signed out then: the first
  /// account seen that day). The marks never go to another account.
  final String? accountDigest;

  /// The first mark was sent at least once (its answer may have been lost).
  final bool offered;

  bool get silent => existing || closed;

  UsageState copyWith({
    bool? closed,
    DateTime? firstDay,
    Set<UsageMark>? reached,
    Set<UsageMark>? done,
    String? accountDigest,
    bool? offered,
  }) => UsageState(
    existing: existing,
    closed: closed ?? this.closed,
    firstDay: firstDay ?? this.firstDay,
    reached: reached ?? this.reached,
    done: done ?? this.done,
    accountDigest: accountDigest ?? this.accountDigest,
    offered: offered ?? this.offered,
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
    if (offered) 'offered': true,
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
        offered: j['offered'] == true,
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

  /// The person confirmed a new record [now], signed in as [account] or not.
  static UsageState entry(UsageState s, DateTime now, String? account) {
    if (s.silent || s.firstDay != null) return s;
    return s.copyWith(
      firstDay: day(now),
      reached: {UsageMark.firstEntry},
      accountDigest: account == null ? null : accountDigest(account),
    );
  }

  /// Whether the state may go on (see the head of this file). Every step asks
  /// this first; in doubt it closes.
  static UsageState admitted(
    UsageState s,
    ConsentSnapshot consent,
    String? account,
    DateTime now,
  ) {
    if (s.silent) return s;
    final digest = s.accountDigest;
    final own =
        account != null && (digest == null || digest == accountDigest(account));
    final decisions = own
        ? consent.history(ConsentPurpose.usageCount, accountId: account)
        : const <ConsentEntry>[];
    if (decisions.any((e) => !e.granted)) return s.close();
    final first = s.firstDay;
    if (first == null) return s;
    final d = daysAfter(first, now);
    if (d < 0) return s; // a clock set back: the day is not known
    if (d > kUsageCloseAfterDays) return s.close();
    if (d == 0) {
      return own && digest == null
          ? s.copyWith(accountDigest: accountDigest(account))
          : s;
    }
    if (!s.done.contains(UsageMark.firstEntry)) {
      // Not sent on its day: no consent then, or no network. A decision's own
      // time is not asked: another time zone would move it to another day.
      if (!s.offered) return s.close();
      // Its answer was lost. It is not sent again: only the phones of people
      // who came back would do that. The server knows whether it arrived.
      if (s.reached.contains(UsageMark.firstEntry)) {
        return s.copyWith(
          reached: {...s.reached}..remove(UsageMark.firstEntry),
        );
      }
    }
    if (!own) return s; // signed out, or another account: nothing is sent
    return consent.isGranted(ConsentPurpose.usageCount, accountId: account)
        ? s
        : s.close();
  }

  /// The app is open [now] with [account] signed in: a return mark whose
  /// window holds today is reached; after [kUsageCloseAfterDays] the state
  /// closes. Another account, or nobody signed in, is no return of the counted
  /// one. A clock set back before the first entry changes nothing: the day is
  /// not known.
  static UsageState opened(UsageState s, DateTime now, String? account) {
    final first = s.firstDay;
    if (s.silent || first == null) return s;
    final d = daysAfter(first, now);
    if (d < 0) return s;
    if (d > kUsageCloseAfterDays) return s.close();
    if (account == null || s.accountDigest != accountDigest(account)) return s;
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
    if (s.accountDigest != accountDigest(account)) return const [];
    return [
      for (final m in UsageMark.values)
        if (s.reached.contains(m) && !s.done.contains(m)) m,
    ];
  }
}

/// The server's answer to one mark.
enum UsageAnswer {
  counted,

  /// The account has its first mark: an answer of ours that was lost, or
  /// another phone counts for it.
  already,
  consentRequired,

  /// Before its day by the server's clock: this phone's clock ran ahead.
  tooEarly,

  /// Never taken (no new account, another week, no first mark there).
  refused,
}

/// Thrown by [UsageMarkPort.send] when nothing left the phone.
class UsageNotSent extends StateError {
  UsageNotSent(super.message);
}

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

  /// The account is removed from this phone: what is kept of it goes. The
  /// state stays closed, so that the phone does not begin anew. Called inside
  /// the removal's own erasure.
  static Future<void> forget(String account) async {
    final s = await read();
    if (s?.accountDigest != UsageCounting.accountDigest(account)) return;
    final saved = await (await prefs()).setString(
      key,
      jsonEncode(s!.close().toJson()),
    );
    if (!saved) throw StateError('counting state was not removed');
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
    required this.recorded,
    required this.ready,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final UsageMarkPort port;
  final ConsentSnapshot Function() consent;
  final String? Function() account;

  /// The start screens were done before this code first ran.
  final bool Function() wasInUse;

  /// Brings the account's decisions to the server (no call when they are
  /// there); true when it has them.
  final Future<bool> Function() recorded;

  /// The stores were read. Before that nothing is decided or kept.
  final bool Function() ready;
  final DateTime Function() _clock;

  Future<void> _queue = Future.value();

  Future<void> _step(Future<void> Function() body) {
    final next = _queue
        .then((_) => ready() ? body() : null)
        .catchError((Object _) {});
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

  UsageState _admitted(UsageState s) =>
      UsageCounting.admitted(s, consent(), account(), _clock());

  Future<void> _run(UsageState Function(UsageState s) rule) async {
    final s = await _load();
    final next = rule(_admitted(s));
    await _save(s, next);
    await _send(next);
  }

  /// The app started or came to the front. A decision about counting that has
  /// not reached the server yet (a withdrawal above all) goes again.
  Future<void> opened() => _step(() async {
    await _run((s) => UsageCounting.opened(s, _clock(), account()));
    final who = account();
    if (who != null &&
        consent()
            .history(ConsentPurpose.usageCount, accountId: who)
            .isNotEmpty) {
      await recorded();
    }
  });

  /// A person confirmed a new record. Its day and its account are those of
  /// this moment, not of the moment an earlier step lets this one run.
  Future<void> confirmedEntry() {
    final now = _clock();
    final String? who;
    try {
      who = account();
    } catch (_) {
      return Future.value();
    }
    return _step(() => _run((s) => UsageCounting.entry(s, now, who)));
  }

  /// The consent or the account changed.
  Future<void> consentChanged() => _step(() => _run((s) => s));

  Future<void> _send(UsageState start) async {
    var s = start;
    final first = s.firstDay;
    if (first == null) return;
    var known = false;
    // Consent, account and clock are asked again before every mark: a
    // withdrawal while one is under way stops the next.
    while (true) {
      final before = s;
      s = _admitted(s);
      await _save(before, s);
      final who = account();
      if (who == null || UsageCounting.daysAfter(first, _clock()) < 0) return;
      final due = UsageCounting.due(s, consent(), who);
      if (due.isEmpty) return;
      if (!known) {
        // The server takes a mark only after the decision itself.
        if (!await recorded()) return;
        known = true;
        continue;
      }
      final m = due.first;
      final again = s.offered;
      if (m == UsageMark.firstEntry && !again) {
        s = s.copyWith(offered: true);
        await UsageStateStore.write(s);
      }
      final UsageAnswer answer;
      try {
        answer = await port.send(who, m, UsageCounting.cohortWeek(first));
      } on UsageNotSent {
        if (!again) await UsageStateStore.write(s.copyWith(offered: false));
        return;
      } catch (_) {
        return; // offline or slow: a later opening tries again
      }
      // Erased or closed while the mark was under way: nothing is written back.
      final kept = await UsageStateStore.read();
      if (kept == null || kept.closed) return;
      final isFirst = m == UsageMark.firstEntry;
      s = switch (answer) {
        // Taken back on another phone.
        UsageAnswer.consentRequired => s.close(),
        // Another phone counts, no new person, or no first mark there.
        UsageAnswer.already when isFirst && !again => s.close(),
        UsageAnswer.refused => s.close(),
        UsageAnswer.tooEarly => s.copyWith(reached: {...s.reached}..remove(m)),
        _ => s.copyWith(done: {...s.done, m}),
      };
      await UsageStateStore.write(s);
    }
  }
}
