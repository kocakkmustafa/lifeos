/// L2-078 — the pulse and blood pressure family (readings in the health
/// records the screens read). Only the L2-078 session edits this file; the
/// body executor of L2-077 writes one element of its lists.
library;

import 'package:lifeos/data/repositories/write/vitals_record_writes.dart';

/// Kinds of this family. Hive kinds, never a `TxFamily` name.
abstract final class Kinds078 {
  static const vitalsRecord = kVitalsRecordKind;
}
