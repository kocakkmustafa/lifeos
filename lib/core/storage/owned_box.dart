import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_view.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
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
    this.scopedKey,
    this.beforeMove,
    this.combine,
    this.beforePut,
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

  /// The key with its owner for a bare key that names one in an older layout.
  /// Such a record goes to that owner, never to the first account.
  final String? Function(Object? key)? scopedKey;

  /// Runs before a move; false puts the move off to the next start.
  final Future<bool> Function(Box<E> box)? beforeMove;

  /// Joins a bare record with a different one of its owner. `whole` is false
  /// when a part of [bare] is not in `joined`: the bare record is then kept
  /// aside, once ([asideKey]). Without this function both records stay.
  final ({E joined, bool whole}) Function(E own, E bare)? combine;

  /// Runs right before [put] writes; a throw there writes nothing. Moves,
  /// joins and a restored backup do not pass here.
  final void Function(String scope, E? before, E value)? beforePut;

  /// Rises when records changed their key: a list held in memory is old then.
  static final moves = ValueNotifier<int>(0);

  static String key(String scope, Object id) => '$scope::$id';

  /// Where a bare record with another version of an entry is kept: it
  /// belongs to [scope] (export, deletion) and is not shown.
  static String asideKey(String scope, Object id) => '${key(scope, id)}::aside';

  static bool isBare(Object? key) => !'$key'.contains('::');

  /// A bare key of a person, not of the device, that names no owner.
  bool isBareRecord(Object? key) =>
      isBare(key) &&
      (isPersonal?.call('$key') ?? true) &&
      scopedKey?.call(key) == null;

  /// Is the bare [key] of a person who is not [scope]?
  bool isBareOfOthers(Object? key, String scope) {
    final named = isBare(key) ? scopedKey?.call(key) : null;
    return named != null
        ? !named.startsWith('$scope::')
        : isBareRecord(key) && !ownsBare(scope);
  }

  /// Keys of the open box.
  Iterable<dynamic> get openKeys => openBox.keys;

  /// The box, which must be open.
  Box<E> get openBox => Hive.box<E>(name);

  /// Do bare keys belong to [scope]? Unreadable `app_meta`: to nobody.
  static bool ownsBare(String scope) {
    final meta = HiveService.readAppMeta();
    return meta != null &&
        (GuestDataClaim.ownerOf(meta) ?? ScopeService.guestScope) == scope;
  }

  Future<Box<E>> open() async =>
      Hive.isBoxOpen(name) ? openBox : await openEncrypted();

  /// The records of [scope] alone, for a repository of that person.
  OwnedView<E> view(String scope) => OwnedView(this, scope);

  /// The staging file counts too: the opener goes on from there.
  Future<bool> exists() async =>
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
    final box = openBox;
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
    final box = openBox;
    final k = key(scope, id);
    beforePut?.call(scope, get(scope, id), value);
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
    if (RecordErasureHook.backNote != null) {
      await RecordErasureHook.back('hive/$name', id, _ownerRef(scope));
    }
    if (replaced.isEmpty) return;
    await box.flush();
    await box.deleteAll(replaced);
  }

  static String _ownerRef(String scope) =>
      RecordErasureHook.ownerRefOfScope(scope);

  /// Right before the person's deletion of the record [id] of [scope].
  Future<void> leaving(String scope, String id) async {
    if (RecordErasureHook.leftNote == null || get(scope, id) == null) return;
    await RecordErasureHook.left('hive/$name', id, _ownerRef(scope));
  }

  /// Removes the record [id] of [scope] with its other version; the box is
  /// open. The source of a running move goes too, or it would come back.
  Future<void> remove(String scope, String id) async {
    await leaving(scope, id);
    final box = openBox;
    final k = key(scope, id);
    final guestKey = key(ScopeService.guestScope, id);
    await box.deleteAll([
      for (final x in [k, asideKey(scope, id)])
        if (box.containsKey(x)) x,
      if (box.containsKey(id) && isBareRecord(id) && ownsBare(scope)) id,
      if (box.containsKey(k) &&
          box.containsKey(guestKey) &&
          _isMoving(scope) &&
          ScopeKeyMove.deepEq(box.get(k), box.get(guestKey)))
        guestKey,
    ]);
  }

  Future<void> _combineBare(Box<E> box, String owner) async {
    final join = combine;
    if (join == null) return;
    for (final id in box.keys.where(isBareRecord).toList()) {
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
  /// has no first account. Never throws; the next start goes on. [onDisk]:
  /// what [exists] answered just before; a box opened since then counts.
  Future<void> adopt(bool ready, void Function() notify, {bool? onDisk}) async {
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
            await ScopeKeyMove.moveKey(box, id, key(owner, id));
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
      if (!Hive.isBoxOpen(name) && !(onDisk ?? await exists())) {
        return await claimGuestRecords(const []);
      }
      final box = await open();
      await serial(box, () async {
        final before = box.keys.toList();
        try {
          for (final k in box.keys.where(isBare).toList()) {
            final named = scopedKey?.call(k);
            if (named != null) await ScopeKeyMove.moveKey(box, k, named);
          }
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
    if (!await exists()) return 0;
    final box = await open();
    return serial(box, () async {
      final own = await ScopeKeyMove.deleteScope(box, scope);
      final owner = GuestDataClaim.ownerOf(
        HiveService.readAppMeta(orThrow: true) ?? const {},
      );
      final ownsBare = (owner ?? ScopeService.guestScope) == scope;
      final bare = [
        for (final k in box.keys.where(isBare))
          if (isBareRecord(k)
              ? ownsBare
              : scopedKey?.call(k)?.startsWith('$scope::') ?? false)
            k,
      ];
      await box.deleteAll(bare);
      // Always: records deleted before this call leave the file as well.
      await box.compact();
      return own + bare.length;
    });
  }
}
