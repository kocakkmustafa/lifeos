/// Decides between two versions of one record: the stored one and one that
/// arrives from another device (LIFE-208). Pure: no storage, clock or network.
///
/// The later version counts as a whole. Fields are never mixed: a shortened
/// text, an emptied field and a removed tag stay as the person left them. The
/// order looks only at the two versions, never at the device that asks, so
/// every device ends with the same version in every order of arrival, and a
/// version that arrives again changes nothing. Permanent erasure beats every
/// version; a reversible deletion is a version like any other, so an undo,
/// which is a later version, brings the record back.
///
/// This continues [decideWrite] and [decideUndo], which decide about requests
/// of this device. What the caller must guarantee:
/// - An edit, a deletion and an undo are stamped later than the version they
///   replace, also when this device's clock is behind.
/// - A version is stored exactly as it arrived, with fields this app does not
///   know, and under the next local revision. An undo of an earlier local
///   operation then meets `revisionChanged`.
/// - `keepOther`: the version that lost stays readable on this device until the
///   person has seen it and [kUndoLimitMs] after that, or until its room is
///   full. It is not sent.
/// - An edit that was not sent and loses is looked at also when `review` is
///   false: times cannot tell that the other version was there before it.
/// - An erased id stays known as erased; nothing of its content is kept.
///
/// Rust twin: `rust/crate/src/conflict_rules.rs` (bridge: `conflictDecide`).
/// Both pass `test/fixtures/conflict_rules/vectors.json`.
library;

import 'package:lifeos/domain/write_gate/write_rules.dart';

enum VersionState {
  live,

  /// Carries a deletion mark and can be restored.
  deleted,

  /// Permanently erased; only the id is left.
  erased,
}

/// One version of a record.
class VersionFact {
  final String owner;
  final String recordId;
  final VersionState state;
  final int updatedAtMs;

  /// The device that wrote this version; empty in old records.
  final String deviceId;

  /// Canonical content including the deletion mark. Empty only when erased.
  final String contentKey;

  /// Written after this device's last completed sync, as far as it knows.
  /// Never changes which version counts.
  final bool changed;

  const VersionFact({
    required this.owner,
    required this.recordId,
    required this.state,
    required this.updatedAtMs,
    required this.deviceId,
    required this.contentKey,
    required this.changed,
  });
}

enum ConflictAction {
  /// The stored version stays; write nothing.
  keep,

  /// Store the incoming version as it arrived.
  take,

  /// Erase the record, its previous values and every kept version.
  erase,

  /// Write nothing and set the incoming version aside unchanged.
  hold,

  /// Never write this.
  refuse,
}

enum ConflictReason {
  newRecord,
  sameVersion,
  laterVersion,
  erased,
  storedUnreadable,

  /// Damaged, or a format of a newer app version.
  incomingUnreadable,
  otherOwner,
  invalidVersion,
}

class ConflictDecision {
  final ConflictAction action;
  final ConflictReason reason;

  /// The version that lost has other content: keep it readable here.
  final bool keepOther;

  /// Both sides changed since the last sync: show it to the person.
  final bool review;

  const ConflictDecision(
    this.action,
    this.reason, {
    this.keepOther = false,
    this.review = false,
  });
}

/// Positive when [a] is the later version, negative when [b] is, 0 when they
/// are the same: time, then device, then content, texts by UTF-16 unit. The
/// order of `compareEncryptedSyncVersions`, which the server copy follows.
int compareVersions(VersionFact a, VersionFact b) {
  for (final order in [
    a.updatedAtMs.compareTo(b.updatedAtMs),
    a.deviceId.compareTo(b.deviceId),
    a.contentKey.compareTo(b.contentKey),
    a.state.index.compareTo(b.state.index),
  ]) {
    if (order != 0) return order.sign;
  }
  return 0;
}

/// [owner]: the account that is open now.
ConflictDecision decideConflict({
  required String owner,
  required Lookup<VersionFact> stored,
  required Lookup<VersionFact> incoming,
}) {
  final here = stored.found;
  final there = incoming.found;
  // An erasure does not look at the content it removes.
  final erases = there?.state == VersionState.erased;
  for (final v in [?there, ?here]) {
    if (v.owner.trim().isEmpty ||
        v.recordId.trim().isEmpty ||
        (!erases &&
            v.state != VersionState.erased &&
            v.contentKey.trim().isEmpty)) {
      return const ConflictDecision(
        ConflictAction.refuse,
        ConflictReason.invalidVersion,
      );
    }
    if (v.owner != owner) {
      return const ConflictDecision(
        ConflictAction.refuse,
        ConflictReason.otherOwner,
      );
    }
  }
  if (here != null && there != null && here.recordId != there.recordId) {
    return const ConflictDecision(
      ConflictAction.refuse,
      ConflictReason.invalidVersion,
    );
  }
  if (here?.state == VersionState.erased) {
    return const ConflictDecision(ConflictAction.keep, ConflictReason.erased);
  }
  if (there == null) {
    return const ConflictDecision(
      ConflictAction.hold,
      ConflictReason.incomingUnreadable,
    );
  }
  if (there.state == VersionState.erased) {
    return const ConflictDecision(ConflictAction.erase, ConflictReason.erased);
  }
  if (!stored.readable) {
    return const ConflictDecision(
      ConflictAction.hold,
      ConflictReason.storedUnreadable,
    );
  }
  if (here == null) {
    return const ConflictDecision(
      ConflictAction.take,
      ConflictReason.newRecord,
    );
  }
  final order = compareVersions(there, here);
  if (order == 0) {
    return const ConflictDecision(
      ConflictAction.keep,
      ConflictReason.sameVersion,
    );
  }
  final differs =
      here.contentKey != there.contentKey || here.state != there.state;
  return ConflictDecision(
    order > 0 ? ConflictAction.take : ConflictAction.keep,
    ConflictReason.laterVersion,
    keepOther: differs,
    review: differs && here.changed && there.changed,
  );
}
