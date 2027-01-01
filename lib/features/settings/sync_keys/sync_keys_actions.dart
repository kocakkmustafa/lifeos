import 'package:flutter/foundation.dart';

import 'package:lifeos/core/sync/sync_pairing.dart';
import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

/// Where the encrypted sync of this device stands for its account.
enum SyncKeysSituation {
  /// The account has no root yet: the first one is made with the first code.
  noRootYet,

  /// This device holds the newest root of the account.
  holdsRoot,

  /// The account has a newer root that this device does not hold.
  needsPairing,

  /// This device holds another key than the account under the same version.
  conflict,
}

/// How the account signs in, so that the screens can name it: an account
/// without a password needs its Apple or Google sign-in on a new phone.
enum SyncKeysSignIn { password, apple, google, other }

/// Whether the encrypted sync of the account runs on this device.
enum SyncKeysRun {
  /// Not set up yet, or a build without the sync.
  notYet,
  on,

  /// Set up, and turned off by the person: nothing is sent or received until
  /// they turn it on again.
  rests,
}

/// What the screens show; read by [SyncKeysActions.look].
@immutable
final class SyncKeysView {
  const SyncKeysView({
    required this.situation,
    required this.startedOverOn,
    required this.owedRoot,
    required this.hasCode,
    required this.signIn,
    this.holdsOlderRoot = false,
    this.startsSync = false,
  });

  final SyncKeysSituation situation;

  /// When the account was started over above the root this device uses, or
  /// null. Shown before any pairing.
  final DateTime? startedOverOn;

  /// A root of this device that still waits for a new code, or null.
  final int? owedRoot;

  /// Whether the account has a recovery code at all.
  final bool hasCode;
  final SyncKeysSignIn signIn;

  /// This device needs pairing but still holds an older root of the account:
  /// what was synced under it still opens here, and it may take the account
  /// back ([SyncKeysActions.takeBack]).
  final bool holdsOlderRoot;

  /// The encrypted sync was not on when this was read, and it starts on this
  /// device once its keys are set up.
  final bool startsSync;

  /// A new code is asked for first, before anything else.
  bool get needsCode =>
      situation == SyncKeysSituation.noRootYet ||
      (situation == SyncKeysSituation.holdsRoot &&
          (owedRoot != null || !hasCode));

  /// The keys of this device are set up: it holds the newest root, and a
  /// recovery code opens it.
  bool get isReady => situation == SyncKeysSituation.holdsRoot && !needsCode;

  /// The screen says that the sync is not on yet: before the last step that
  /// starts it, and not beside a conflict, which has its own words.
  bool get saysStart =>
      startsSync && !isReady && situation != SyncKeysSituation.conflict;
}

/// How far a recovery code opened the data.
enum SyncKeysOpened {
  /// The newest root: this device syncs again.
  all,

  /// A root made before a newer one: the data up to it opens; the newer one
  /// needs another phone of the account.
  older,
}

/// L2-125: the steps of the screens of the encrypted sync, for one signed-in
/// account on this device: the root gate, the recovery codes and pairing.
/// The app builds it in `lib/app/di/sync_keys_binding.dart`; every step there
/// stops when the account is no longer the one signed in or while the data
/// of this device is being erased.
final class SyncKeysActions {
  SyncKeysActions({
    required this.userId,
    required this.deviceLabel,
    required this.gate,
    required this.codes,
    required this.pairing,
    required this.wrappers,
    required this.signIn,
    this.mayTurnOn,
    this.turnOn,
    this.runState,
    this.setResting,
  });

  /// The name this device gives itself in a pairing request: a word for the
  /// kind of phone and eight signs of its id, nothing of the person. Two
  /// phones of one account must not share it (pairing refuses that).
  static String labelOf(String deviceId, TargetPlatform platform) {
    final kind = switch (platform) {
      TargetPlatform.iOS => 'iPhone',
      TargetPlatform.android => 'Android',
      _ => 'device',
    };
    final tail = deviceId.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    return tail.isEmpty
        ? kind
        : '$kind-${tail.substring(0, tail.length < 8 ? tail.length : 8)}';
  }

  /// How the account signs in, from the providers of its sign-in record.
  static SyncKeysSignIn signInOf(Map<String, dynamic> appMetadata) {
    final providers = <String>{
      ...?(appMetadata['providers'] as List?)?.whereType<String>(),
      if (appMetadata['provider'] case final String one) one,
    };
    if (providers.contains('email')) return SyncKeysSignIn.password;
    if (providers.contains('apple')) return SyncKeysSignIn.apple;
    if (providers.contains('google')) return SyncKeysSignIn.google;
    return SyncKeysSignIn.other;
  }

  final String userId;
  final String deviceLabel;
  final SyncRootGate gate;
  final SyncRecoveryCodes codes;
  final SyncPairing pairing;
  final SyncRecoveryWrapperServer wrappers;
  final SyncKeysSignIn signIn;

  /// Whether [turnOn] would turn the sync on now.
  final bool Function()? mayTurnOn;

  /// Turns the encrypted sync of this account on when it is not on yet; does
  /// nothing in a build without the sync.
  final Future<void> Function()? turnOn;

  /// Whether the sync runs now; read on this device, without the server.
  final SyncKeysRun Function()? runState;

  /// Turns the sync off on this device (true), or on again after that (false).
  /// The keys, the recovery code and the records stay as they are.
  final Future<void> Function(bool rest)? setResting;

  /// [look], and once the keys are set up the encrypted sync is turned on:
  /// after the first code, a pairing or a typed code the screen looks again.
  /// When that did not go through, the next look does it.
  Future<SyncKeysView> lookAndStart() async {
    final view = await look();
    if (view.isReady) await turnOn?.call();
    return view;
  }

  /// Reads where this device stands. Makes no root and writes no claim: an
  /// account without a root is told so ([SyncKeysSituation.noRootYet]).
  Future<SyncKeysView> look() async {
    final newest = await gate.newestVersion(userId);
    var situation = SyncKeysSituation.noRootYet;
    int? held;
    if (newest != null) {
      try {
        held = (await gate.root(userId)).version;
        situation = SyncKeysSituation.holdsRoot;
      } on SyncRootNeedsPairing {
        situation = SyncKeysSituation.needsPairing;
      } on SyncRootConflict {
        situation = SyncKeysSituation.conflict;
      }
    }
    final startedOver = newest == null
        ? null
        : await gate.startedOverSince(userId);
    final holds = situation == SyncKeysSituation.holdsRoot;
    final olderHeld =
        situation == SyncKeysSituation.needsPairing &&
        await gate.heldVersion(userId) != null;
    return SyncKeysView(
      situation: situation,
      startedOverOn: startedOver,
      owedRoot: holds ? await codes.owedRoot(userId) : null,
      // A code counts only when it opens the root this device writes under:
      // a newer root made on another phone, or before a reinstall, whose
      // code was never written asks for one here too.
      hasCode: await _hasCodeFor(newest, held),
      signIn: signIn,
      holdsOlderRoot: olderHeld,
      startsSync: mayTurnOn?.call() ?? false,
    );
  }

  Future<bool> _hasCodeFor(int? newest, int? held) async {
    if (newest == null) return false;
    final head = await wrappers.readNewest(userId);
    if (head == null) return false;
    return held == null || head.keyVersion >= held;
  }

  /// A new code; nothing is written yet.
  PendingRecoveryCode makeCode() => codes.make();

  /// Writes [code] for the newest root (the first root of the account is made
  /// here). A root still owing a code is paid by it as well.
  Future<void> writeCode(PendingRecoveryCode code) async {
    await codes.write(userId, code);
    await codes.retireSuperseded(userId);
  }

  /// The code before was seen by somebody else: a new root first, then
  /// [code] for it ([SyncRecoveryCodes.writeAfterSeen]).
  Future<void> writeCodeAfterSeen(PendingRecoveryCode code) async {
    await codes.writeAfterSeen(userId, code);
    await codes.retireSuperseded(userId);
  }

  /// Every other device stops; a new code is owed afterwards.
  Future<void> removeOtherDevices() => codes.removeOtherDevices(userId);

  /// Takes the account back after a start over made elsewhere; a new code is
  /// owed afterwards. [SyncRootNeedsPairing] when this device cannot.
  Future<void> takeBack() => codes.takeBack(userId);

  /// Starts over without the data of the roots before; a new code is owed.
  Future<void> startOver() => codes.startOver(userId);

  /// Puts the conflicting key of this device aside (never deleted).
  Future<void> setAsideConflict() => gate.setAsideConflict(userId);

  /// Opens the data with a typed recovery code ([SyncRecoveryRejected] when
  /// it opens nothing). [typed] is not kept.
  Future<SyncKeysOpened> open(String typed) async {
    await codes.open(userId, typed);
    try {
      await gate.root(userId);
      return SyncKeysOpened.all;
    } on SyncRootNeedsPairing {
      return SyncKeysOpened.older;
    }
  }

  // ---- pairing, the new device ----

  Future<PairingRequest> request() =>
      pairing.request(userId: userId, deviceId: deviceLabel);

  Future<PairingProgress> complete(PairingRequest request) =>
      pairing.complete(request);

  // ---- pairing, the old device ----

  /// The open requests of other phones, newest first: a request under this
  /// device's own name is left out, and of one name only the newest stays.
  Future<List<PairingSessionRow>> openRequests() async {
    final seen = <String>{deviceLabel};
    return [
      for (final row in await pairing.openRequests(userId))
        if (seen.add(row.requesterDeviceId)) row,
    ];
  }

  Future<PairingOffer> answer(String sessionId) => pairing.answer(
    userId: userId,
    sessionId: sessionId,
    ownDeviceId: deviceLabel,
  );

  Future<bool> lookAt(PairingOffer offer) =>
      pairing.look(offer, userId: userId);

  Future<void> approve(PairingOffer offer, String shownCode) =>
      pairing.approve(offer, userId: userId, confirmedCode: shownCode);
}
