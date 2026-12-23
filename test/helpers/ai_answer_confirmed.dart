// L2-061: storage tests write model rows the person has confirmed field by
// field on the card (a confirmed value is a source). The source check itself
// is tested in test/features/today/domain/ai_answer_sources_test.dart.
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';

/// A source on which the person confirmed every open field of [result].
AiAnswerSource confirmedByPerson(AiParseResult result) {
  final source = AiAnswerSource(text: '', reference: DateTime.now());
  for (final g in source.check(result).gaps) {
    source.confirmed.add((g.row, g.key));
  }
  return source;
}

extension AiApplyConfirmed on AiEntryApplyService {
  /// [AiEntryApplyService.apply] after the person confirmed every field.
  Future<int> applyConfirmed(
    AiParseResult result, {
    void Function()? checkCurrent,
  }) => apply(
    result,
    source: confirmedByPerson(result),
    checkCurrent: checkCurrent,
  );
}
