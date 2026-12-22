import 'package:lifeos/features/brain/domain/cell.dart';

/// YENI-79: ids are device-wide primary keys, yet two accounts may use the
/// same one (`mood:<day>`). Callers always use the LOGICAL id. The PHYSICAL
/// (stored) id is the logical one unless that slot is not this owner's; then
/// it is the owner-scoped form below. The form is reversible, and the owner's
/// length is part of it, so no owner's prefix can be a prefix of another's.
abstract final class BrainIdScope {
  static const _marker = '~o1:';

  static String prefixOf(String ownerRef) =>
      '$_marker${ownerRef.length}:$ownerRef:';

  static String scoped(String ownerRef, String logicalId) =>
      '${prefixOf(ownerRef)}$logicalId';

  /// True for any owner's scoped form. A caller's logical id that looks like
  /// one is never stored as it is: it is scoped (again) under the caller.
  static bool looksScoped(String id) => id.startsWith(_marker);

  static bool isScopedFor(String ownerRef, String physicalId) =>
      physicalId.startsWith(prefixOf(ownerRef));

  static String logical(String ownerRef, String physicalId) {
    final prefix = prefixOf(ownerRef);
    return physicalId.startsWith(prefix)
        ? physicalId.substring(prefix.length)
        : physicalId;
  }

  /// First string after every id that starts with [prefix] (it ends in ':').
  static String prefixEnd(String prefix) =>
      '${prefix.substring(0, prefix.length - 1)};';
}

/// What the session layer needs from a raw repository to tell slots apart.
/// Knows physical ids only.
abstract interface class BrainPhysicalLookup {
  Future<Edge?> edgeById(String id);

  Future<Set<String>> cellIdsWithPrefix(String prefix);

  /// Removes every edge whose id or endpoint starts with [prefix].
  Future<void> removeEdgesWithPrefix(String prefix);
}
