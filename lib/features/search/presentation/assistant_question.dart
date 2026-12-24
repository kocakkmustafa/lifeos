/// L2-164 — a question the system assistant handed over, waiting for the
/// search screen to take it. It belongs to the owner it came for: after an
/// account change or while erasing it is gone, and it is taken once.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

class AssistantQuestion extends Notifier<(String, String)?> {
  @override
  (String, String)? build() => null;

  /// Keeps [text] for the signed-in owner, in place of any earlier one.
  void hand(String text) => state = (ScopeService.currentScope(), text);

  /// The question for the signed-in owner, once; null when there is none,
  /// it was for another owner, or erasing runs.
  String? take() {
    final held = state;
    state = null;
    if (held == null || BackupLifecycle.isWiping) return null;
    final (scope, text) = held;
    return scope == ScopeService.currentScope() ? text : null;
  }

  /// Account change or erasure.
  void drop() => state = null;
}

final assistantQuestionProvider =
    NotifierProvider<AssistantQuestion, (String, String)?>(
      AssistantQuestion.new,
    );
