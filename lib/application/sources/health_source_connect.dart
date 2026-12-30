/// L2-152, L2-153 — the way a person connects the phone's health source
/// (Apple Health or Health Connect) to the strip and sees its first result:
/// the person taps connect, the platform's own access sheet is asked for the
/// types the app keeps (sleep and workouts), the last days are read once, the
/// counts are shown, and only the person's yes saves (one gate write per
/// record). One undo takes the saved records back, as one run
/// ([ImportRunUndo]): cut in the middle, it goes on at the next start.
///
/// The read writes the source's status row: from then on the source is
/// "connected" and the daily suggestion (L2-154) reads it once a day. A
/// refused or failed read only shows its state; the chat stays open and
/// writes what the person says, as always. Nothing here asks access by
/// itself: only [connect], called on the person's tap.
library;

import 'package:lifeos/application/sources/daily_health_suggestion.dart';
import 'package:lifeos/application/sources/import_run_undo.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';

/// The health adapters' reason for a record no kind takes yet.
const kHealthRejectNoTarget = 'no_target_yet';

/// Finished days the first read covers when the person chose nothing else.
const kHealthConnectDays = 7;

/// The periods a person may choose, in days back; the first is the preset
/// (the smallest useful one).
const kHealthPeriods = [kHealthConnectDays, 30, 90];

/// The order types are offered in; only those the adapter reads.
const kHealthTypeOrder = ['sleep', 'workout', 'steps'];

/// Error code of a read with no type chosen (nothing is asked or read).
const kHealthNothingChosen = 'nothing_chosen';

/// Error code: the platform's own sheet did not open; nothing was read.
const kHealthSheetFailed = 'health_sheet_failed';

/// Error code of a read that did not begin because of [b].
String healthBlockCode(SourceBlock b) => 'blocked_${b.name}';

/// What the person may choose before a read, and what is chosen now.
class HealthReadChoice {
  const HealthReadChoice({
    required this.offered,
    required this.types,
    required this.days,
    this.blocked,
  });

  /// What stands before the platform's sheet now; null = it can be asked.
  final SourceBlock? blocked;

  /// Types this phone's store can give, in [kHealthTypeOrder].
  final List<String> offered;

  /// The chosen types: the person's last choice, else the preset (sleep and
  /// workouts where the store gives them).
  final Set<String> types;

  /// The chosen period in days back ([kHealthPeriods]).
  final int days;
}

/// The first read after a connect: the strip's batch and its counts.
class HealthConnectRead {
  const HealthConnectRead({
    required this.sourceId,
    required this.batch,
    this.access = const {},
    this.paused = false,
    this.blocked,
  });

  /// Why nothing was asked or read; null = the platform was asked.
  final SourceBlock? blocked;

  /// The platform's sheet did not open (no refusal, nothing was read).
  bool get sheetFailed => batch.status.errorCode == kHealthSheetFailed;

  /// The person paused the source: nothing was asked or read.
  final bool paused;

  /// Cancelled by the person, by closing the screen or by another account:
  /// nothing of it can be saved.
  bool get cancelled => state == SourceState.cancelled;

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
    required this.undoer,
    required this._activeOwner,
    DateTime Function()? clock,
    bool Function(SourceAdapter adapter)? onThisPhone,
  }) : _clock = clock ?? DateTime.now,
       _onThisPhone = onThisPhone ?? _any;

  final Sources sources;
  final SourceStrip strip;
  final ImportRunUndo undoer;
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

  /// What the person may choose for [id]: the types this phone's store can
  /// give (a type it cannot give is not offered) and the kept choice, else
  /// the preset.
  Future<HealthReadChoice> choice(SourceId id) async {
    final a = sources.byId(id);
    if (a == null) {
      return const HealthReadChoice(
        offered: [],
        types: {},
        days: kHealthConnectDays,
      );
    }
    final gate = await _blocked(a);
    final all = [
      for (final t in kHealthTypeOrder)
        if (a.types.contains(t)) t,
    ];
    Map<String, TypeAccess> access;
    try {
      access = await a.access(all.toSet());
    } on Object {
      access = const {};
    }
    final offered = [
      for (final t in all)
        if (access[t] != TypeAccess.unavailable) t,
    ];
    final st = await strip.status.get(_activeOwner(), id);
    final kept = st?.readTypes?.where(offered.contains).toSet();
    final preset = offered.where(kDailyHealthTypes.contains).toSet();
    return HealthReadChoice(
      offered: offered,
      types: kept != null && kept.isNotEmpty
          ? kept
          : preset.isNotEmpty
          ? preset
          : offered.take(1).toSet(),
      days: kHealthPeriods.contains(st?.readDays)
          ? st!.readDays!
          : kHealthConnectDays,
      blocked: gate,
    );
  }

  /// The person's tap on the way to install or update the store of [id].
  Future<void> getStore(SourceId id) async {
    final a = sources.byId(id);
    if (a is SourceGate) await (a as SourceGate).getStore();
  }

  Future<SourceBlock?> _blocked(SourceAdapter a) async =>
      a is SourceGate ? (a as SourceGate).blocked() : null;

  /// A read that did not take place: said to the person, nothing stored.
  HealthConnectRead _notRead(
    SourceId id,
    String owner,
    String code, {
    SourceStatus? before,
    SourceBlock? blocked,
  }) => HealthConnectRead(
    sourceId: id,
    blocked: blocked,
    batch: SourceBatch(
      ownerRef: owner,
      status: SourceStatus(
        sourceId: id,
        state: SourceState.error,
        errorCode: code,
        lastReadAt: before?.lastReadAt,
        choice: before?.choice,
      ),
    ),
  );

  /// The person's choice from the status row: "read now" ends a pause,
  /// "pause" stops every read until the person goes on, "forget" removes
  /// the connection with its marks and choice; saved records stay.
  Future<void> choose(SourceId id, SourceChoice choice) =>
      strip.choose(_activeOwner(), id, choice);

  /// The person's tap: keeps the chosen [types] and [days] (else the kept
  /// choice or the preset) for the owner, asks the platform's sheet for
  /// those types only, then reads that period once. Writes no record; the
  /// status row it leaves makes the source connected. A paused source is
  /// neither asked nor read. [cancel] stops the read: nothing of it can be
  /// saved, also when the account changed while it ran.
  Future<HealthConnectRead> connect(
    SourceId id, {
    Set<String>? types,
    int? days,
    SourceCancelFlag? cancel,
  }) async {
    final owner = _activeOwner();
    final flag = cancel ?? SourceCancelFlag();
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
    final before = await strip.status.get(owner, id);
    if (before?.choice == SourceChoice.pause) {
      return HealthConnectRead(
        sourceId: id,
        batch: SourceBatch(ownerRef: owner, status: before!),
        paused: true,
      );
    }
    // Said before the choice is kept: a source that cannot be asked is not
    // connected by a tap.
    final block = await _blocked(a);
    if (block != null) {
      return _notRead(
        id,
        owner,
        healthBlockCode(block),
        before: before,
        blocked: block,
      );
    }
    final c = types == null || days == null ? await choice(id) : null;
    final chosen = (types ?? c!.types).intersection(a.types);
    final back = days ?? c!.days;
    if (chosen.isEmpty) {
      return HealthConnectRead(
        sourceId: id,
        batch: SourceBatch(
          ownerRef: owner,
          status: SourceStatus(
            sourceId: id,
            state: SourceState.error,
            errorCode: kHealthNothingChosen,
          ),
        ),
      );
    }
    await strip.status.update(
      owner,
      id,
      (now) =>
          (now ?? SourceStatus(sourceId: id, state: SourceState.notConnected))
              .withRead(chosen, back),
    );
    // Another account since the tap: its person did not ask for the sheet.
    if (flag.cancelled || _activeOwner() != owner) {
      return HealthConnectRead(
        sourceId: id,
        batch: SourceBatch(
          ownerRef: owner,
          status: SourceStatus(sourceId: id, state: SourceState.cancelled),
        ),
      );
    }
    Map<String, TypeAccess> access;
    try {
      access = await a.askAccess(chosen);
    } on Object {
      if (flag.cancelled || _activeOwner() != owner) {
        access = const {};
      } else {
        return _notRead(id, owner, kHealthSheetFailed, before: before);
      }
    }
    // Cancelled or another account while the system sheet was open: the
    // store is not read at all.
    if (flag.cancelled || _activeOwner() != owner) {
      return HealthConnectRead(
        sourceId: id,
        batch: SourceBatch(
          ownerRef: owner,
          status: SourceStatus(sourceId: id, state: SourceState.cancelled),
        ),
        access: access,
      );
    }
    final now = _clock();
    final batch = await strip.read(
      id,
      SourceReadRequest(
        ownerRef: owner,
        types: chosen,
        from: DateTime(now.year, now.month, now.day - back),
        to: now,
      ),
      // Another account now counts as a cancel: the strip writes nothing.
      _CancelOrOwner(flag, () => _activeOwner() != owner),
    );
    // A late answer after a cancel, or another account now: nothing of the
    // read is offered (the strip counts it as cancelled).
    if (flag.cancelled || _activeOwner() != owner) {
      return HealthConnectRead(
        sourceId: id,
        batch: SourceBatch(
          ownerRef: owner,
          status: SourceStatus(
            sourceId: id,
            state: SourceState.cancelled,
            lastReadAt: batch.status.lastReadAt,
          ),
        ),
        access: access,
      );
    }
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

  /// One undo of what [s] saved; returns how many this call took back (none
  /// that an earlier press or the next start took back already).
  Future<int> undo(HealthConnectSaved s) async {
    final r = await undoer.undoBatch(s.batch, ownerRefNow: _activeOwner());
    return r?.undoneNow ?? 0;
  }
}

/// The bound way; null until the gate starts (and in tests).
abstract final class HealthSourceConnects {
  static HealthSourceConnect? current;
}

/// The screen's cancel, or another account than the read's owner.
class _CancelOrOwner implements SourceCancel {
  _CancelOrOwner(this.flag, this.otherOwner);

  final SourceCancel flag;
  final bool Function() otherOwner;

  @override
  bool get cancelled => flag.cancelled || otherOwner();
}
