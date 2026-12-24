// L2-164 — a question handed over by the assistant is taken once, only by
// the owner it came for, never while erasing.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/search/presentation/assistant_question.dart';

void main() {
  late ProviderContainer c;
  AssistantQuestion q() => c.read(assistantQuestionProvider.notifier);

  setUp(() {
    ScopeService.setCurrentUserId('user-a');
    c = ProviderContainer();
  });

  tearDown(() {
    c.dispose();
    ScopeService.setCurrentUserId(null);
  });

  test('taken once', () {
    q().hand('coffee');
    expect(q().take(), 'coffee');
    expect(q().take(), isNull);
  });

  test('another owner takes nothing, and it is gone', () {
    q().hand('coffee');
    ScopeService.setCurrentUserId('user-b');
    expect(q().take(), isNull);
    ScopeService.setCurrentUserId('user-a');
    expect(q().take(), isNull);
  });

  test('nothing while erasing', () async {
    q().hand('coffee');
    final gate = Completer<void>();
    final wipe = BackupLifecycle.wipe(() => gate.future);
    expect(q().take(), isNull);
    gate.complete();
    await wipe;
  });

  test('a question that waited a minute is not taken', () {
    var t = DateTime(2026, 1, 1, 9);
    AssistantQuestion.now = () => t;
    addTearDown(() => AssistantQuestion.now = DateTime.now);
    q().hand('coffee');
    t = t.add(kAssistantQuestionLife);
    expect(q().take(), isNull);
    q().hand('tea');
    t = t.add(const Duration(seconds: 59));
    expect(q().take(), 'tea');
  });

  test('the newest replaces an earlier one; drop clears', () {
    q().hand('coffee');
    q().hand('tea');
    expect(q().take(), 'tea');
    q().hand('x');
    q().drop();
    expect(q().take(), isNull);
  });
}
