/// L2-164 — a question the system assistant handed over, waiting for the
/// search screen to take it. It belongs to the owner it came for: after an
/// account change or while erasing it is gone, and it is taken once.
library;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// How long a handed question waits for the search screen.
const kAssistantQuestionLife = Duration(minutes: 1);

class AssistantQuestion extends Notifier<(String, String)?> {
  @visibleForTesting
  static DateTime Function() now = DateTime.now;
  DateTime? _at;

  @override
  (String, String)? build() => null;

  /// Keeps [text] for the signed-in owner, in place of any earlier one.
  void hand(String text) {
    _at = now();
    state = (ScopeService.currentScope(), text);
  }

  /// The question for the signed-in owner, once; null when there is none,
  /// it was for another owner, it waited too long, or erasing runs.
  String? take() {
    final held = state;
    state = null;
    if (held == null || BackupLifecycle.isWiping) return null;
    final at = _at;
    if (at == null || now().difference(at) >= kAssistantQuestionLife) {
      return null;
    }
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
