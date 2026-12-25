/// L2-152, L2-153 — the way a person connects the phone's health source
/// (Apple Health or Health Connect) to the strip and sees its first result:
/// the person taps connect, the platform's own access sheet is asked for the
/// types the app keeps (sleep and workouts), the last days are read once, the
/// counts are shown, and only the person's yes saves (one gate write per
/// record). One undo takes the saved records back.
///
/// The read writes the source's status row: from then on the source is
/// "connected" and the daily suggestion (L2-154) reads it once a day. A
/// refused or failed read only shows its state; the chat stays open and
/// writes what the person says, as always. Nothing here asks access by
/// itself: only [connect], called on the person's tap.
library;

import 'package:lifeos/application/sources/daily_health_suggestion.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';

/// The health adapters' reason for a record no kind takes yet.
const kHealthRejectNoTarget = 'no_target_yet';

/// Finished days the first read covers.
const kHealthConnectDays = 7;

/// The first read after a connect: the strip's batch and its counts.
class HealthConnectRead {
  const HealthConnectRead({
    required this.sourceId,
    required this.batch,
    this.access = const {},
  });

  final SourceId sourceId;
  final SourceBatch batch;

  /// The access the platform answered for each type asked.
  final Map<String, TypeAccess> access;

  SourceState get state => batch.status.state;

  /// The read did not finish (no port, an error, cancelled).
  bool get failed =>
      state == SourceState.error || state == SourceState.cancelled;

  /// Access refused or taken back for every type: nothing was read.
  bool get refused =>
      state == SourceState.refused || state == SourceState.revoked;

  /// New records the save writes.
  int get toAdd => batch.items.where((i) => i.canChoose).length;

  /// Records the person holds already.
  int get alreadyThere => batch.known;

  /// Records not taken, by their reason (a type no kind takes yet).
  Map<String, int> get refusedByReason {
    final out = <String, int>{};
    for (final r in batch.rejects) {
      out[r.reason] = (out[r.reason] ?? 0) + 1;
    }
    return out;
  }

  int get refusedCount => batch.rejects.length;
}

/// What a save did.
class HealthConnectSaved {
  const HealthConnectSaved({required this.batch, required this.saved});
  final SourceBatch batch;

  /// Records written now; a retry writes none a second time.
  final int saved;

  /// The account changed between the read and the save, nothing written.
  bool get otherOwner =>
      saved == 0 && batch.items.any((i) => i.note == StripNote.foreignOwner);
}

class HealthSourceConnect {
  HealthSourceConnect({
    required this.sources,
    required this.strip,
    required this._activeOwner,
    DateTime Function()? clock,
    bool Function(SourceAdapter adapter)? onThisPhone,
  }) : _clock = clock ?? DateTime.now,
       _onThisPhone = onThisPhone ?? _any;

  final Sources sources;
  final SourceStrip strip;
  final String Function() _activeOwner;
  final DateTime Function() _clock;

  /// Whether an adapter reads the health store of this phone (Apple Health
  /// on an iPhone, Health Connect on Android); the binding knows the port.
  final bool Function(SourceAdapter adapter) _onThisPhone;

  static bool _any(SourceAdapter _) => true;

  /// The health source of this phone the strip can read now; null while
  /// the switch or the adapter's release is off (the old card stays).
  SourceId? get offered {
    for (final id in kHealthSourceIds) {
      final a = sources.byId(id);
      if (a != null &&
          _onThisPhone(a) &&
          a.types.intersection(kDailyHealthTypes).isNotEmpty) {
        return id;
      }
    }
    return null;
  }

  /// The status row of [id] for the signed-in owner; null = not connected.
  Future<SourceStatus?> status(SourceId id) =>
      strip.status.get(_activeOwner(), id);

  /// The person's tap: asks the platform's sheet for sleep and workouts,
  /// then reads the last [kHealthConnectDays] days once. Writes no record;
  /// the status row it leaves makes the source connected. A source the
  /// person paused is read again (the tap is the person's choice).
  Future<HealthConnectRead> connect(SourceId id) async {
    final owner = _activeOwner();
    final a = sources.byId(id);
    if (a == null) {
      return HealthConnectRead(
        sourceId: id,
        batch: SourceBatch(
          ownerRef: owner,
          status: SourceStatus(
            sourceId: id,
            state: SourceState.error,
            errorCode: kRejectNoAdapter,
          ),
        ),
      );
    }
    final types = a.types.intersection(kDailyHealthTypes);
    Map<String, TypeAccess> access;
    try {
      access = await a.askAccess(types);
    } on Object {
      access = const {};
    }
    final before = await strip.status.get(owner, id);
    if (before?.choice == SourceChoice.pause) {
      await strip.choose(owner, id, SourceChoice.readNow);
    }
    final now = _clock();
    final batch = await strip.read(
      id,
      SourceReadRequest(
        ownerRef: owner,
        types: types,
        from: DateTime(now.year, now.month, now.day - kHealthConnectDays),
        to: now,
      ),
      SourceCancelFlag(),
    );
    return HealthConnectRead(sourceId: id, batch: batch, access: access);
  }

  /// Saves every new record of [r] after the person's yes. Another account
  /// writes nothing; a retry writes nothing twice.
  Future<HealthConnectSaved> save(HealthConnectRead r) async {
    final out = await strip.chooseAll(
      r.batch,
      ownerRefNow: _activeOwner(),
      now: _clock(),
    );
    var saved = 0;
    for (var i = 0; i < out.items.length; i++) {
      final was = r.batch.items[i];
      final now = out.items[i];
      if (was.state != StripItemState.saved &&
          now.state == StripItemState.saved &&
          now.note != StripNote.duplicate) {
        saved++;
      }
    }
    return HealthConnectSaved(batch: out, saved: saved);
  }

  /// One undo of what [s] saved; returns how many were taken back.
  Future<int> undo(HealthConnectSaved s) async {
    final out = await strip.undoAll(s.batch, ownerRefNow: _activeOwner());
    return out.items
        .where(
          (i) =>
              i.state == StripItemState.undone && i.note != StripNote.duplicate,
        )
        .length;
  }
}

/// The bound way; null until the gate starts (and in tests).
abstract final class HealthSourceConnects {
  static HealthSourceConnect? current;
}
