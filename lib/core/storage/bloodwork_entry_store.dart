import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';

/// L2-018: bloodwork rows keep their owner.
///
/// A row lives under `<scope>::<id>` (account id or `guest`), like the health
/// log. A bare id as key is resolved like this:
///  * once the device has a first account ([GuestDataClaim.ownerOf]) they move
///    to that account, whoever is signed in at that moment;
///  * until then they belong to the guest, who alone reads them. They keep
///    their bare key, so a later first account still gets them.
/// Moves are lossless ([ScopeKeyMove]) and continue at the next start.
class BloodworkEntryStore {
  BloodworkEntryStore._();

  static const String boxName = 'bloodwork_entries';

  /// Unit of the first account's one-time claim of guest rows.
  static const String claimUnit = 'bloodwork';

  static String key(String scope, String id) => '$scope::$id';

  static bool _isLegacy(Object? key) => !'$key'.contains('::');

  /// Do bare keys belong to [scope]? Unreadable [meta]: to nobody.
  static bool _ownsLegacy(Map<String, dynamic>? meta, String scope) =>
      meta != null &&
      (GuestDataClaim.ownerOf(meta) ?? ScopeService.guestScope) == scope;

  static Future<Box<Map>> _open() async => Hive.isBoxOpen(boxName)
      ? Hive.box<Map>(boxName)
      : await EncryptedBoxOpener.open<Map>(boxName);

  /// The staging file counts too: [EncryptedBoxOpener] goes on from there.
  static Future<bool> _exists() async =>
      Hive.isBoxOpen(boxName) ||
      await Hive.boxExists(boxName) ||
      await Hive.boxExists('${boxName}__enc');

  /// Moves and deletions of one open box run one after the other; a closed
  /// box never holds up its successor.
  static final _tails = Expando<Future<void>>();

  static Future<T> _serial<T>(Box<Map> box, Future<T> Function() body) {
    final next = (_tails[box] ?? Future<void>.value()).then((_) => body());
    _tails[box] = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  static Future<void> save(
    String scope,
    String id,
    Map<String, dynamic> row,
  ) async => (await _open()).put(key(scope, id), row);

  /// Rows of [scope] only.
  static Future<List<Map<String, dynamic>>> read(
    String scope,
    Map<String, dynamic>? Function() readMeta,
  ) async {
    final box = await _open();
    final legacy = _ownsLegacy(readMeta(), scope);
    return [
      for (final k in box.keys)
        if ('$k'.startsWith('$scope::') ||
            (legacy && _isLegacy(k) && !box.containsKey(key(scope, '$k'))))
          Map<String, dynamic>.from(box.get(k)!),
    ];
  }

  /// Runs at every start and account change. Does nothing while the device
  /// has no first account. Never throws; the next start goes on.
  static Future<void> adopt({
    required bool ready,
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic>) writeMeta,
    required void Function() notify,
  }) async {
    if (!ready) return;
    try {
      Future<void> claimGuestRows(List<Box<Map>> boxes) async {
        final owner = GuestDataClaim.ownerOf(readMeta() ?? const {});
        if (owner == null) return;
        for (final box in boxes) {
          await ScopeKeyMove.moveAllInto(box, scope: owner);
        }
        await GuestDataClaim.claim(
          scope: owner,
          unit: claimUnit,
          boxes: boxes,
          readMeta: readMeta,
          writeMeta: writeMeta,
        );
      }

      // Without a box the claim is settled too: guest rows made from now on
      // stay with the guest.
      if (!await _exists()) return await claimGuestRows(const []);
      final box = await _open();
      await _serial(box, () async {
        final before = box.keys.toList();
        await claimGuestRows([box]);
        if (!listEquals(before, box.keys.toList())) notify();
      });
    } catch (e) {
      debugPrint('BloodworkEntryStore: adoption deferred: ${e.runtimeType}');
    }
  }

  /// Account deletion: removes the rows of [scope], including bare keys that
  /// are its own, and compacts the file. Returns the number of rows removed;
  /// throws when one is left or the ownership record cannot be read. Without
  /// a record there is no first account: bare keys are the guest's.
  static Future<int> deleteScope(
    String scope,
    Map<String, dynamic> Function() readMeta,
  ) async {
    if (!await _exists()) return 0;
    final box = await _open();
    return _serial(box, () async {
      final own = await ScopeKeyMove.deleteScope(box, scope);
      final owner = GuestDataClaim.ownerOf(readMeta());
      final legacy = (owner ?? ScopeService.guestScope) == scope
          ? box.keys.where(_isLegacy).toList()
          : const <dynamic>[];
      await box.deleteAll(legacy);
      // Always: rows deleted before this call leave the file as well.
      await box.compact();
      return own + legacy.length;
    });
  }
}
