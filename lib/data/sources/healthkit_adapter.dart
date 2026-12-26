/// L2-152 — Apple Health as a source of the strip (requests/L2-151.md
/// sections 4, 5 and 10). [HealthSourceAdapter] reads through
/// [HealthReadPorts.current]; Health Connect (L2-153) uses the same class
/// with its own platform and id.
///
/// - Steps: the platform's own day total (Watch and phone not added twice);
///   a day without steps gives no record, never 0.
/// - Sleep: the asleep periods of a night joined (overlaps of two devices
///   counted once), the night belongs to the day it ends.
/// - Workout: one record per platform workout (its id), minutes, with its
///   times: workouts whose times overlap are one thing (L2-154, measure kind).
/// - Today is open: it is left out and counted nowhere.
/// - A day total's id is '<type>:<day>' (one record per day and type): a
///   later total of a finished day is known, never a second record.
library;

import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/domain/capture/capture_candidate_days.dart'
    show ResolvedDay;
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// Error codes of a health read.
const kHealthNoPort = 'health_unavailable';
const kHealthNoConsent = 'health_no_consent';
const kHealthPlatformError = 'health_platform_error';

const _typeNames = <HealthReadType, String>{
  HealthReadType.steps: 'steps',
  HealthReadType.sleep: 'sleep',
  HealthReadType.workout: 'workout',
};

DateTime _systemNow() => DateTime.now();

String _day(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

class HealthSourceAdapter implements SourceAdapter, SourceGate {
  const HealthSourceAdapter({
    required this.sourceId,
    required this.platform,
    this.release = KindRelease.off,
    this.now = _systemNow,
    this.port,
  });

  @override
  final SourceId sourceId;
  final HealthPlatform platform;
  @override
  final KindRelease release;
  final DateTime Function() now;

  /// Tests give their own; else [HealthReadPorts.current].
  final HealthReadPort? port;

  HealthReadPort? get _port {
    final p = port ?? HealthReadPorts.current;
    return p != null && p.platform == platform ? p : null;
  }

  @override
  Set<String> get types => _typeNames.values.toSet();

  Set<HealthReadType> _ofNames(Set<String> names) => {
    for (final e in _typeNames.entries)
      if (names.contains(e.value)) e.key,
  };

  Map<String, TypeAccess> _named(Map<HealthReadType, TypeAccess> a) => {
    for (final e in a.entries) _typeNames[e.key]!: e.value,
  };

  Map<String, TypeAccess> _unavailable(Set<String> t) => {
    for (final n in t.intersection(types)) n: TypeAccess.unavailable,
  };

  /// Without consent nothing is asked: every type is "not asked".
  Future<Map<String, TypeAccess>> _guard(
    Set<String> t,
    Future<Map<HealthReadType, TypeAccess>> Function(HealthReadPort p) call,
  ) async {
    final p = _port;
    if (p == null) return _unavailable(t);
    try {
      return _named(await call(p));
    } on Object {
      // No consent or no answer: nothing is known to be allowed.
      return {for (final n in t.intersection(types)) n: TypeAccess.notAsked};
    }
  }

  @override
  Future<Map<String, TypeAccess>> access(Set<String> t) =>
      _guard(t, (p) => p.access(_ofNames(t)));

  @override
  Future<SourceBlock?> blocked() async {
    final p = _port;
    if (p == null) return SourceBlock.notHere;
    return p is SourceGate ? (p as SourceGate).blocked() : null;
  }

  @override
  Future<void> getStore() async {
    final p = _port;
    if (p is SourceGate) await (p as SourceGate).getStore();
  }

  @override
  Future<Map<String, TypeAccess>> askAccess(Set<String> t) async {
    final p = _port;
    if (p == null) return _unavailable(t);
    try {
      return _named(await p.askAccess(_ofNames(t)));
    } on HealthConsentMissing {
      return {for (final n in t.intersection(types)) n: TypeAccess.notAsked};
    } on Object {
      throw const SourceSheetFailed();
    }
  }

  @override
  Future<SourceRead> read(SourceReadRequest r, SourceCancel cancel) async {
    final readAt = now();
    SourceRead failed(String code) => SourceRead(
      sourceId: sourceId,
      readAt: readAt,
      records: const [],
      error: code,
    );
    SourceRead cancelled() => SourceRead(
      sourceId: sourceId,
      readAt: readAt,
      records: const [],
      cancelled: true,
    );
    final p = _port;
    if (p == null) return failed(kHealthNoPort);
    final owner = r.ownerRef;
    final asked = _ofNames(r.types);
    try {
      final access = {
        for (final t in asked) t: TypeAccess.notAsked,
        ...await p.access(asked, owner: owner),
      };
      final today = DateTime(readAt.year, readAt.month, readAt.day);
      final from = DateTime(r.from.year, r.from.month, r.from.day);
      final end = r.to.isBefore(today) ? r.to : today;
      bool closed(DateTime d) => _day(d).compareTo(_day(today)) < 0;
      final records = <SourceRecord>[];
      SourceRecord rec(
        String type,
        String id,
        String day,
        num value, {
        DateTime? start,
        DateTime? stop,
        String? origin,
      }) => SourceRecord(
        ref: SourceRecordRef(
          sourceId: sourceId,
          externalId: '$type:$id',
          readAt: readAt,
          origin: origin,
        ),
        type: type,
        day: day,
        start: start,
        end: stop,
        value: value,
      );

      Future<List<SourceRecord>> steps() async {
        final out = <SourceRecord>[];
        for (var d = from; d.isBefore(end); d = _next(d)) {
          if (cancel.cancelled) return out;
          final n = await p.stepsTotal(d, _next(d), owner: owner);
          if (n != null && n > 0) out.add(rec('steps', _day(d), _day(d), n));
        }
        return out;
      }

      Future<List<SourceRecord>> sleep() async {
        // A night that ends on the first day began the evening before.
        final s = await p.samples(
          HealthReadType.sleep,
          from.subtract(const Duration(hours: 12)),
          // The package gives periods by their start: a night that ends on
          // the last day began the evening before, so read past the end; a
          // night is kept only when its day is inside the period and closed.
          end.add(const Duration(hours: 12)),
          owner: owner,
        );
        return [
          for (final e in _nights(s, readAt: readAt).entries)
            if (e.key.compareTo(_day(from)) >= 0 &&
                closed(DateTime.parse(e.key)) &&
                DateTime.parse(e.key).isBefore(end) &&
                e.value > 0)
              rec('sleep', e.key, e.key, (e.value / 60 * 100).round() / 100),
        ];
      }

      Future<List<SourceRecord>> workouts() async {
        final s = await p.samples(
          HealthReadType.workout,
          from,
          end,
          owner: owner,
        );
        final out = <SourceRecord>[];
        for (final w in s) {
          final start = w.from.toLocal();
          final minutes = (w.to.difference(w.from).inSeconds / 60).round();
          if (!closed(start) ||
              start.isBefore(from) ||
              !start.isBefore(end) ||
              minutes <= 0) {
            continue;
          }
          out.add(
            rec(
              'workout',
              w.id,
              _day(start),
              minutes,
              start: w.from,
              stop: w.to,
              origin: w.origin,
            ),
          );
        }
        return out;
      }

      final readers = <HealthReadType, Future<List<SourceRecord>> Function()>{
        HealthReadType.steps: steps,
        HealthReadType.sleep: sleep,
        HealthReadType.workout: workouts,
      };
      var tried = 0;
      var broken = 0;
      for (final t in HealthReadType.values) {
        if (cancel.cancelled) return cancelled();
        if (!asked.contains(t) || access[t] != TypeAccess.granted) continue;
        tried++;
        try {
          records.addAll(await readers[t]!());
        } on HealthConsentMissing {
          rethrow;
        } on Object {
          // A platform error of this type: none of its records, and it is
          // shown as not available at this read, never as read or empty;
          // the other types stay as they were read.
          access[t] = TypeAccess.unavailable;
          broken++;
        }
      }
      if (cancel.cancelled) return cancelled();
      if (tried > 0 && broken == tried) return failed(kHealthPlatformError);
      return SourceRead(
        sourceId: sourceId,
        readAt: readAt,
        records: records,
        access: _named(access),
      );
    } on HealthConsentMissing {
      return failed(kHealthNoConsent);
    } on Object {
      return failed(kHealthPlatformError);
    }
  }

  @override
  Proposal? toProposal(SourceRecord rec, List<StoryKind> kinds) {
    final type = switch (rec.type) {
      'steps' => MeasureType.steps,
      'sleep' => MeasureType.sleep,
      'workout' => MeasureType.workout,
      _ => null,
    };
    final v = rec.value;
    if (type == null || v is! num || !v.isFinite || v <= 0) return null;
    if (!kinds.any((k) => k.id == MeasureKind.kindId)) return null;
    return SourceMeasureProposal(
      ref: rec.ref,
      start: type == MeasureType.workout ? rec.start : null,
      end: type == MeasureType.workout ? rec.end : null,
      base: MeasureProposal(
        partIndex: -1,
        span: const SourceSpan(0, 0),
        type: type,
        value: SourcedField(
          key: 'value',
          spec: QuantitySpec([type.unit]),
          value: Quantity(v.toDouble(), type.unit),
          checkFields: const {SourceField.amount, SourceField.type},
        ),
        day: SourcedField(
          key: 'day',
          spec: const DaySpec(),
          value: rec.day,
          checkFields: const {SourceField.day},
        ),
        writtenAt: rec.ref.readAt,
      ),
    );
  }

  @override
  String rejectReason(SourceRecord rec) => 'no_target_yet';
}

/// The next local day (summer time safe).
DateTime _next(DateTime d) => DateTime(d.year, d.month, d.day + 1);

/// A gap of this length or more between asleep periods starts a new night.
const _nightGap = Duration(hours: 4);

/// Minutes asleep per night. The periods of all devices are sorted; a night
/// runs until a gap of [_nightGap]; it belongs to the local day it ends, so a
/// stage that ends before midnight belongs to the same night. Overlaps of two
/// devices are joined: no minute counts twice. A night that ends less than
/// [_nightGap] before [readAt] may still grow (the person sleeps again): its
/// whole day is left out until a later read, never written as a part (a
/// day's total is one record, and a first write is never replaced).
Map<String, int> _nights(List<HealthSample> s, {required DateTime readAt}) {
  final stages = [
    for (final x in s)
      if (!x.session && x.asleep && x.to.isAfter(x.from)) x,
  ];
  // Health Connect gives a stage the id of its session: a session counts
  // whole only when it has no stage of its own (of any kind, also awake);
  // else its asleep stages count, never both. Another app's session beside
  // a device's stages counts; the overlap is joined below.
  final withStages = {
    for (final x in s)
      if (!x.session) x.id,
  };
  final list = [
    ...stages,
    for (final x in s)
      if (x.session && x.to.isAfter(x.from) && !withStages.contains(x.id)) x,
  ]..sort((a, b) => a.from.compareTo(b.from));
  final out = <String, int>{};
  final held = <String>{};
  var asleep = Duration.zero;
  DateTime? curFrom, curTo, nightEnd;
  void closeNight() {
    if (curTo != null) asleep += curTo!.difference(curFrom!);
    if (nightEnd != null && asleep > Duration.zero) {
      final day = _day(nightEnd!.toLocal());
      if (nightEnd!.add(_nightGap).isAfter(readAt)) held.add(day);
      out[day] = (out[day] ?? 0) + asleep.inMinutes;
    }
    asleep = Duration.zero;
    curFrom = curTo = nightEnd = null;
  }

  for (final x in list) {
    if (nightEnd != null && x.from.difference(nightEnd!) >= _nightGap) {
      closeNight();
    }
    if (curTo == null || x.from.isAfter(curTo!)) {
      if (curTo != null) asleep += curTo!.difference(curFrom!);
      curFrom = x.from;
      curTo = x.to;
    } else if (x.to.isAfter(curTo!)) {
      curTo = x.to;
    }
    if (nightEnd == null || curTo!.isAfter(nightEnd!)) nightEnd = curTo;
  }
  closeNight();
  return out..removeWhere((day, _) => held.contains(day));
}

/// A measure proposal that came from a source record: it names the record
/// (requests/L2-151.md 3.5) and keeps it through a fix.
class SourceMeasureProposal extends MeasureProposal implements TimedProposal {
  SourceMeasureProposal({
    required this.ref,
    required MeasureProposal base,
    this.start,
    this.end,
  }) : super(
         partIndex: base.partIndex,
         span: base.span,
         type: base.type,
         value: base.value,
         day: base.day,
         writtenAt: base.writtenAt,
       );

  final SourceRecordRef ref;

  @override
  final DateTime? start;
  @override
  final DateTime? end;

  @override
  SourceRecordRef? get source => ref;

  @override
  Proposal withField(String key, Object? value) => SourceMeasureProposal(
    ref: ref,
    start: start,
    end: end,
    base: super.withField(key, value) as MeasureProposal,
  );

  @override
  Proposal withDay(ResolvedDay day) => this;

  @override
  Map<String, Object?> toJson() => {
    ...super.toJson(),
    'source': '${ref.sourceId}/${ref.externalId}',
  };
}
