import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';

/// L2-018: a box whose records keep their owner.
///
/// A record lives under `<scope>::<id>` (account id or `guest`), like the
/// health log. A bare id as key is resolved like this:
///  * once the device has a first account ([GuestDataClaim.ownerOf]) it moves
///    to that account, whoever is signed in at that moment;
///  * until then it belongs to the guest, who alone reads it. It keeps its
///    bare key, so a later first account still gets it.
/// Moves are lossless ([ScopeKeyMove]) and continue at the next start.
class OwnedBox<E> {
  OwnedBox(
    this.name, {
    required this.openEncrypted,
    required this.claimUnit,
    this.isPersonal,
    this.beforeMove,
    this.combine,
  });

  final String name;

  /// `EncryptedBoxOpener.open` with the constant name: the owner of the name
  /// opens the box, so the file inventory finds it.
  final Future<Box<E>> Function() openEncrypted;

  /// Unit of the first account's one-time claim of guest records.
  final String claimUnit;

  /// Which ids belong to a person; the others are of the device and keep
  /// their bare key. Null: all of them.
  final bool Function(String id)? isPersonal;

  /// Runs before a move; false puts the move off to the next start.
  final Future<bool> Function(Box<E> box)? beforeMove;

  /// Joins a bare record with a different one of its owner. `whole` is false
  /// when a part of [bare] is not in `joined`: the bare record is then kept
  /// aside, once ([asideKey]). Without this function both records stay.
  final ({E joined, bool whole}) Function(E own, E bare)? combine;

  /// Rises when records changed their key: a list held in memory is old then.
  static final moves = ValueNotifier<int>(0);

  static String key(String scope, String id) => '$scope::$id';

  /// Where a bare record with another version of an entry is kept: it
  /// belongs to [scope] (export, deletion) and is not shown.
  static String asideKey(String scope, String id) => '${key(scope, id)}::aside';

  static bool isBare(Object? key) => !'$key'.contains('::');

  /// A bare key of a person, not of the device.
  bool isBareRecord(Object? key) =>
      isBare(key) && (isPersonal?.call('$key') ?? true);

  /// Keys of the open box.
  Iterable<dynamic> get openKeys => Hive.box<E>(name).keys;

  /// Do bare keys belong to [scope]? Unreadable `app_meta`: to nobody.
  static bool ownsBare(String scope) {
    final meta = HiveService.readAppMeta();
    return meta != null &&
        (GuestDataClaim.ownerOf(meta) ?? ScopeService.guestScope) == scope;
  }

  Future<Box<E>> open() async =>
      Hive.isBoxOpen(name) ? Hive.box<E>(name) : await openEncrypted();

  /// The staging file counts too: the opener goes on from there.
  Future<bool> _exists() async =>
      Hive.isBoxOpen(name) ||
      await Hive.boxExists(name) ||
      await Hive.boxExists('${name}__enc');

  /// Moves and deletions of one open box run one after the other; a closed
  /// box never holds up its successor.
  static final _tails = Expando<Future<void>>();

  Future<T> serial<T>(Box<E> box, Future<T> Function() body) {
    final next = (_tails[box] ?? Future<void>.value()).then((_) => body());
    _tails[box] = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  /// The record [id] of [scope]; the box is open.
  E? get(String scope, String id) {
    final box = Hive.box<E>(name);
    return box.get(key(scope, id)) ?? (ownsBare(scope) ? box.get(id) : null);
  }

  /// Is the first account [scope] taking over guest records right now?
  bool _isMoving(String scope) {
    final state = HiveService.readAppMeta()?[GuestDataClaim.metaKey];
    return state is Map &&
        state[GuestDataClaim.ownerField] == scope &&
        state[claimUnit] == 'moving';
  }

  /// Writes the record [id] of [scope]; the box is open. It replaces the bare
  /// record that [get] returned until now, and the source of a running move.
  Future<void> put(String scope, String id, E value) async {
    final box = Hive.box<E>(name);
    final k = key(scope, id);
    final own = box.get(k);
    final guestKey = key(ScopeService.guestScope, id);
    final replaced = [
      if (box.containsKey(id) &&
          ownsBare(scope) &&
          (own == null || ScopeKeyMove.deepEq(own, box.get(id))))
        id,
      if (own != null &&
          box.containsKey(guestKey) &&
          _isMoving(scope) &&
          ScopeKeyMove.deepEq(own, box.get(guestKey)))
        guestKey,
    ];
    await box.put(k, value);
    if (replaced.isEmpty) return;
    await box.flush();
    await box.deleteAll(replaced);
  }

  Future<void> _combineBare(Box<E> box, String owner) async {
    final join = combine;
    if (join == null) return;
    for (final id in box.keys.where(isBareRecord).map((k) => '$k').toList()) {
      final k = key(owner, id);
      final own = box.get(k);
      final bare = box.get(id);
      if (own == null || bare == null || ScopeKeyMove.deepEq(own, bare)) {
        continue;
      }
      final (:joined, :whole) = join(own, bare);
      final aside = asideKey(owner, id);
      if (!whole) {
        final kept = box.get(aside);
        if (kept != null && !ScopeKeyMove.deepEq(kept, bare)) continue;
      }
      // Both without a wait in between: nobody writes from an older list.
      final writes = [if (!whole) box.put(aside, bare), box.put(k, joined)];
      await Future.wait(writes);
      await box.flush();
      if (ScopeKeyMove.deepEq(box.get(k), joined)) await box.delete(id);
    }
  }

  /// Runs at every start and account change. Does nothing while the device
  /// has no first account. Never throws; the next start goes on.
  Future<void> adopt(bool ready, void Function() notify) async {
    if (!ready) return;
    try {
      Future<void> claimGuestRecords(List<Box<E>> boxes) async {
        final owner = GuestDataClaim.ownerOf(
          HiveService.readAppMeta() ?? const {},
        );
        if (owner == null) return;
        for (final box in boxes) {
          // The owner reads bare records from now on.
          if (box.keys.any(isBareRecord)) moves.value++;
          await _combineBare(box, owner);
          for (final id in box.keys.where(isBareRecord).toList()) {
            await ScopeKeyMove.moveKey(box, '$id', key(owner, '$id'));
          }
        }
        await GuestDataClaim.claim(
          scope: owner,
          unit: claimUnit,
          boxes: boxes,
          readMeta: HiveService.readAppMeta,
          writeMeta: HiveService.writeAppMeta,
        );
      }

      // Without a box the claim is settled too: guest records made from now
      // on stay with the guest.
      if (!await _exists()) return await claimGuestRecords(const []);
      final box = await open();
      await serial(box, () async {
        final before = box.keys.toList();
        try {
          if (await beforeMove?.call(box) == false) return;
          await claimGuestRecords([box]);
        } finally {
          // Also after a move that stopped halfway.
          if (!listEquals(before, box.keys.toList())) {
            moves.value++;
            notify();
          }
        }
      });
    } catch (e) {
      debugPrint('OwnedBox($name): adoption deferred: ${e.runtimeType}');
    }
  }

  /// Account deletion: removes the records of [scope], including bare keys
  /// that are its own, and compacts the file. Returns the number of records
  /// removed; throws when one is left or the ownership record cannot be read.
  /// Without a record there is no first account: bare keys are the guest's.
  Future<int> deleteScope(String scope) async {
    if (!await _exists()) return 0;
    final box = await open();
    return serial(box, () async {
      final own = await ScopeKeyMove.deleteScope(box, scope);
      final owner = GuestDataClaim.ownerOf(
        HiveService.readAppMeta(orThrow: true) ?? const {},
      );
      final bare = (owner ?? ScopeService.guestScope) == scope
          ? box.keys.where(isBareRecord).toList()
          : const <dynamic>[];
      await box.deleteAll(bare);
      // Always: records deleted before this call leave the file as well.
      await box.compact();
      return own + bare.length;
    });
  }
}
