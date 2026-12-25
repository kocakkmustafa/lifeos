/// L2-154 — the daily health suggestion (LIFE-126 D3): once a day the
/// health source the person connected (Apple Health or Health Connect) is
/// read for the last finished day and its sleep and workouts become items of
/// the confirm strip, the source first. Health never depends on the source:
/// where none is connected, where the person paused or forgot it, refused or
/// took back its access, or where the read fails, the suggestion says "ask
/// in the chat" and the chat writes what the person says, the usual way.
///
/// - Only a source the person connected in the strip is read (it has a
///   status row); a source never connected or forgotten is not touched, and
///   no status row is written for it.
/// - Access is never asked: no permission prompt comes from here.
/// - Reading writes nothing; a choose is one write per record (the strip).
/// - The day before is read too, so a workout that runs over midnight and
///   was recorded twice (Watch and phone) is met with its twin; only the
///   items of the day are offered.
/// - A type with no record of the day (refused, also where the platform
///   does not tell a refusal, or no data) is asked in the chat, never 0.
/// - Steps are not offered: the health family has no day entry for them yet.
library;

import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/data/sources/health_connect_adapter.dart'
    show kHealthConnectSourceId;
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';

/// The health sources, in the order they are tried; a phone has one.
const kHealthSourceIds = ['healthkit', kHealthConnectSourceId];

/// The types the daily suggestion reads: those the app can keep.
const kDailyHealthTypes = {'sleep', 'workout'};

/// Why the chat asks instead of the source.
const kDailyNotConnected = 'not_connected';
const kDailyPaused = 'paused';

enum DailyHealthState {
  /// Items of the day to confirm, the source first.
  suggest,

  /// The source gave nothing new for the day (all known or no data).
  nothingNew,

  /// Not connected, paused by the person, or no type allowed: the chat
  /// asks; nothing is blocked.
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

  /// The strip's batch with the items of [day] only.
  final SourceBatch? batch;

  /// [kDailyNotConnected], [kDailyPaused], the state ('refused', 'revoked')
  /// or the error code of the read.
  final String? reason;

  List<StripItem> get items => batch?.items ?? const [];

  /// The suggestion never closes the chat: whatever the source did, an
  /// entry the person says is written the usual way.
  bool get chatOpen => true;

  /// Types the chat asks about: those the source gave no record of for the
  /// day (not allowed, not told, or no data), never shown as 0.
  Set<String> get chatTypes {
    final b = batch;
    if (b == null ||
        state == DailyHealthState.askInChat ||
        state == DailyHealthState.failed) {
      return kDailyHealthTypes;
    }
    final had = {
      for (final (type, d) in b.knownTypeDays)
        if (d == day) type,
      for (final i in b.items)
        if (i.proposal case final MeasureProposal p) p.type.name,
    };
    return kDailyHealthTypes.difference(had);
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
    final dayKey = _dayOf(DateTime(d.year, d.month, d.day));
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
        // Only a source the person connected and read once (a first read
        // that was cancelled or never finished connects nothing);
        // forgetting removes its row.
        final before = await strip.status.get(ownerRef, id);
        if (before == null || _neverRead(before)) continue;
        if (before.choice == SourceChoice.pause ||
            before.choice == SourceChoice.forget) {
          return ask(kDailyPaused, id: id);
        }
        // Only the types the person chose for this source.
        final chosen = before.readTypes;
        final types = adapter.types
            .intersection(kDailyHealthTypes)
            .intersection(chosen ?? adapter.types);
        if (types.isEmpty) continue;
        final read = await strip.read(
          id,
          SourceReadRequest(
            ownerRef: ownerRef,
            types: types,
            from: DateTime(d.year, d.month, d.day - 1),
            to: DateTime(d.year, d.month, d.day + 1),
          ),
          SourceCancelFlag(),
        );
        final batch = read.withItems([
          for (final i in read.items)
            if (i.proposal.field('day')?.value == dayKey) i,
        ]);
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
      return ask(kDailyNotConnected);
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

/// L2-154 — the suggestion as the strip of a surface asks for it: at most
/// one read per owner and day (the first surface that opens that day), its
/// items only when there are some. A read that failed or found nothing is
/// not repeated the same day; the chat asks, as always. A new day or
/// another owner reads again.
class DailyHealthOffer {
  DailyHealthOffer(this._suggestion, {DateTime Function()? now})
    : _now = now ?? _systemNow;

  final DailyHealthSuggestion _suggestion;
  final DateTime Function() _now;

  /// The owners asked today, with the day they were asked.
  final Map<String, String> _asked = {};

  /// The items of [ownerRef]'s day before; empty after the first call of a
  /// day. When [wanted] says no once the read ends (the surface closed or
  /// another owner is signed in), the items are not given and the day is
  /// not counted as asked: the next surface of that owner reads again.
  Future<List<StripItem>> itemsFor(
    String ownerRef, {
    bool Function()? wanted,
  }) async {
    final today = _dayOf(_now());
    if (_asked[ownerRef] == today) return const [];
    _asked[ownerRef] = today;
    final d = await _suggestion.forOwner(ownerRef);
    if (wanted != null && !wanted()) {
      if (_asked[ownerRef] == today) _asked.remove(ownerRef);
      return const [];
    }
    return d.state == DailyHealthState.suggest ? d.items : const [];
  }
}

/// The row the connect screen writes before its first read, still without
/// a finished read (the read was cancelled or never ended).
bool _neverRead(SourceStatus s) =>
    s.lastReadAt == null &&
    (s.state == SourceState.notConnected || s.state == SourceState.cancelled);
