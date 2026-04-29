import 'package:lifeos/domain/alignment/services/alignment_calculator.dart';
import 'package:lifeos/domain/alignment/entities/alignment_reason.dart';

/// Domain contract for alignment day read/write. Implementations in data layer.
abstract class AlignmentRepository {
  Future<AlignmentDayInput> fetchDaySnapshot(String dateKey);

  /// Persist computed alignment day. Implementation maps to DB type.
  Future<void> upsertAlignmentDay(String dateKey, ComputedAlignmentDay day);
}
