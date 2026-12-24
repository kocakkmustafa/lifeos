/// L2-154 — the daily health suggestion (LIFE-126 D3): once a day the
/// health source of this phone (Apple Health or Health Connect) is read for
/// the last finished day and its steps, sleep and workouts become items of
/// the confirm strip, the source first. Health never depends on the source:
/// where there is none, where the person paused it, refused or took back
/// its access, or where the read fails, the suggestion says "ask in the
/// chat" and the chat writes what the person says, the usual way.
///
/// - Reading writes nothing; a choose is one write per record (the strip).
/// - Access is only looked at, never asked: no permission prompt comes from
///   the daily suggestion.
/// - A workout the person said and the same workout of the source are one
///   workout (the measure and workout kinds); workouts of the platform whose
///   times overlap are one record (the adapter).
library;

import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/data/sources/health_connect_adapter.dart'
    show kHealthConnectSourceId;
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';

/// The health sources, in the order they are tried; a phone has one.
const kHealthSourceIds = ['healthkit', kHealthConnectSourceId];

/// The types the daily suggestion reads.
const kDailyHealthTypes = {'steps', 'sleep', 'workout'};

/// Why the chat asks instead of the source.
const kDailyNoSource = 'no_source';
const kDailyPaused = 'paused';

enum DailyHealthState {
  /// Items of the day to confirm, the source first.
  suggest,

  /// The source gave nothing new for the day (all known or no data).
  nothingNew,

  /// No source here, paused or forgotten by the person, or no type allowed:
  /// the chat asks; nothing is blocked.
  askInChat,

  /// The read failed: the chat asks; items of earlier reads stay as they
  /// were.
  failed,
}

class DailyHealth {
  const DailyHealth({
    required this.ownerRef,
    required this.day,
    required this.state,
    this.sourceId,
    this.batch,
    this.reason,
  });

  final String ownerRef;

  /// 'yyyy-MM-dd' of the day read.
  final String day;
  final DailyHealthState state;
  final SourceId? sourceId;
  final SourceBatch? batch;

  /// [kDailyNoSource], [kDailyPaused], the state ('refused', 'revoked') or
  /// the error code of the read.
  final String? reason;

  List<StripItem> get items => batch?.items ?? const [];

  /// The suggestion never closes the chat: whatever the source did, an
  /// entry the person says is written the usual way.
  bool get chatOpen => true;

  /// Types the chat asks about: all of them when the source gives nothing,
  /// else the ones not allowed at this read.
  Set<String> get chatTypes {
    if (state == DailyHealthState.askInChat ||
        state == DailyHealthState.failed) {
      return kDailyHealthTypes;
    }
    final access = batch?.status.access ?? const <String, TypeAccess>{};
    return {
      for (final t in kDailyHealthTypes)
        if ((access[t] ?? TypeAccess.granted) != TypeAccess.granted) t,
    };
  }
}

DateTime _systemNow() => DateTime.now();

String _dayOf(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

class DailyHealthSuggestion {
  DailyHealthSuggestion({
    required this.sources,
    required this.strip,
    DateTime Function()? now,
  }) : _now = now ?? _systemNow;

  final Sources sources;
  final SourceStrip strip;
  final DateTime Function() _now;

  /// The suggestion of [ownerRef] for [day] (default: yesterday, the last
  /// finished day). Never throws: a failure is [DailyHealthState.failed].
  Future<DailyHealth> forOwner(String ownerRef, {DateTime? day}) async {
    final now = _now();
    final d = day ?? DateTime(now.year, now.month, now.day - 1);
    final from = DateTime(d.year, d.month, d.day);
    final to = DateTime(d.year, d.month, d.day + 1);
    final dayKey = _dayOf(from);
    DailyHealth ask(String reason, {SourceId? id}) => DailyHealth(
      ownerRef: ownerRef,
      day: dayKey,
      state: DailyHealthState.askInChat,
      sourceId: id,
      reason: reason,
    );
    try {
      for (final id in kHealthSourceIds) {
        final adapter = sources.byId(id);
        if (adapter == null) continue;
        final types = adapter.types.intersection(kDailyHealthTypes);
        if (types.isEmpty) continue;
        // Only looked at: no port of this platform answers unavailable for
        // every type, and then the other platform's source is tried.
        final access = await adapter.access(types);
        if (access.isNotEmpty &&
            access.values.every((a) => a == TypeAccess.unavailable)) {
          continue;
        }
        final before = await strip.status.get(ownerRef, id);
        if (before?.choice == SourceChoice.pause ||
            before?.choice == SourceChoice.forget) {
          return ask(kDailyPaused, id: id);
        }
        final batch = await strip.read(
          id,
          SourceReadRequest(
            ownerRef: ownerRef,
            types: types,
            from: from,
            to: to,
          ),
          SourceCancelFlag(),
        );
        final st = batch.status;
        final state = switch (st.state) {
          SourceState.error || SourceState.cancelled => DailyHealthState.failed,
          SourceState.refused ||
          SourceState.revoked => DailyHealthState.askInChat,
          _ when batch.items.isEmpty => DailyHealthState.nothingNew,
          _ => DailyHealthState.suggest,
        };
        return DailyHealth(
          ownerRef: ownerRef,
          day: dayKey,
          state: state,
          sourceId: id,
          batch: batch,
          reason: switch (state) {
            DailyHealthState.failed => st.errorCode ?? st.state.name,
            DailyHealthState.askInChat => st.state.name,
            _ => null,
          },
        );
      }
      return ask(kDailyNoSource);
    } on Object {
      return DailyHealth(
        ownerRef: ownerRef,
        day: dayKey,
        state: DailyHealthState.failed,
        reason: kErrorReadFailed,
      );
    }
  }
}
