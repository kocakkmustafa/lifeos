import 'package:lifeos/core/services/ai_gateway.dart';

/// L2-101 — who picks the figures of the AI part of a period summary. It is
/// given only the menu text the person approved ([grant]) and answers with
/// the model's reply as it came; the caller reads and proves it.
abstract interface class PeriodNarrator {
  Future<Object?> pick(AiTextGrant grant, String prompt);
}
