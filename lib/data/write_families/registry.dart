/// L2-039 — all writer families of the main database, read once at start.
/// Each list file belongs to one row (L2-041 to L2-044); this file only joins
/// them. A kind registered twice is an error (start test).
library;

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/write_families/families_041.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/data/write_families/families_043.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

/// Families by kind. Throws [StateError] when a kind appears twice.
Map<String, TxFamily> writeFamilies(
  AppDatabase db, {
  List<TxFamily> extra = const [],
}) {
  final out = <String, TxFamily>{};
  for (final f in [
    ...families041(db),
    ...families042(db),
    ...families043(db),
    ...families044(db),
    ...extra,
  ]) {
    if (out.containsKey(f.kind)) {
      throw StateError('write family registered twice: ${f.kind}');
    }
    out[f.kind] = f;
  }
  return out;
}
