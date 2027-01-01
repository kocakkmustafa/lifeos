/// L2-156 — kinds whose one record is a list of items, each with its own
/// `id` (the journal: `{'entries': [...]}`). A write of such a kind keeps
/// in its inverse the list field (`items`), and its undo (and rollback)
/// puts back only the items that write changed, by id, into the list as it
/// is NOW: a later item (another imported entry, the person's own new
/// entry) never blocks it and is never taken away. An item the person
/// changed since is "interfered": nothing is undone.
///
/// Rows written before the kind was bound keep the whole-record undo.
library;

abstract final class ItemListUndo {
  static final Map<String, String> _fields = {};

  /// Writes of [kind] from now on undo item by item in the list [field].
  static void bind(String kind, String field) => _fields[kind] = field;

  /// The list field of [kind], or null (whole-record undo).
  static String? fieldOf(String kind) => _fields[kind];

  /// Told right before an undo takes items out of a list, since the journal
  /// names the list only: their ids, the owner and the undo's journal row.
  /// That row counts only once it is applied. Must not throw.
  static Future<void> Function(Set<String> ids, String ownerRef, String undoId)?
  takingOut;

  /// Forgets every bound kind (start of the runtime, tests).
  static void reset() {
    _fields.clear();
    takingOut = null;
  }
}
