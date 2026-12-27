/// L2-164 — binds the system assistant's intents (Siri, Shortcuts) at start
/// (`main.dart`).
///
/// The native side (`AssistantIntentBridge` in `AppDelegate.swift`) holds an
/// intent until Dart said `ready`, which Dart does only while [kQuickIntents]
/// is on. An intent `{'id', 'text', 'owner', 'kind', 'unlocked'}` comes in
/// as `intent`; the answer is the name of a [QuickIntentResult].
///
/// - Each kind has its own permission of the signed-in owner, off until the
///   owner turns it on in Settings; without it nothing is kept and Settings
///   opens.
/// - Another owner's or an untagged intent is refused.
/// - A save puts the words into the chat's text box: nothing is written
///   without the chat's own confirm.
/// - A memory question is never answered by a model: "what do you know
///   about me" goes to the chat's text box (the memory commands answer it
///   there after the person sends it), any other question opens the record search with it,
///   which shows a sum or a count only with its proof and its sources. While
///   the phone is locked nothing is taken, of either kind. Until the
///   owner's permissions can be read there is no answer; the native side
///   tries again for a minute.
library;

import 'dart:async' show unawaited;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/search/search_switch.dart';
import 'package:lifeos/core/services/home_widget_service.dart'
    show widgetOwnerTag;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/assistant/assistant_permission_store.dart';
import 'package:lifeos/domain/memory/memory_chat_switch.dart';
import 'package:lifeos/domain/memory/memory_command.dart';
import 'package:lifeos/domain/quick_intent/quick_intent_switch.dart';
import 'package:lifeos/features/search/presentation/assistant_question.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/today/domain/quick_intent.dart';
import 'package:lifeos/features/today/domain/shared_capture_inbox.dart';

const kAssistantChannel = MethodChannel('lifeos.assistant');

/// Binds the assistant channel; returns the unbinding (tests). With [on]
/// false nothing is bound and the native side never hands an intent over.
void Function() bindAssistantIntents(
  ProviderContainer container, {
  required void Function() openChat,
  required void Function() openSearch,
  required void Function() openSettings,
  bool on = kQuickIntents,
  bool recordSearch = kRecordSearch,
  bool memoryCommands = kMemoryChatCommands,
  AssistantPermissionStore store = const AssistantPermissionStore(),
  MethodChannel channel = kAssistantChannel,
}) {
  if (!on) return () {};
  String tag() => widgetOwnerTag(ScopeService.currentUserId());
  final gate = QuickIntentGate(ownerTag: tag);

  bool toChat(String text) =>
      container.read(sharedCaptureInboxProvider.notifier).receive(text);

  bool toSearch(String text) {
    container.read(assistantQuestionProvider.notifier).hand(text);
    return true;
  }

  QuickIntentResult decide(QuickIntent intent, Object? arguments) {
    if (intent.ownerTag != tag()) return QuickIntentResult.refused;
    // The system asks for the unlock first; this is the second line.
    final unlocked = arguments is Map && arguments['unlocked'] == true;
    if (!unlocked) return QuickIntentResult.locked;
    final memory = intent.kind == QuickIntentKind.memory;
    final permission = memory
        ? AssistantPermission.memory
        : AssistantPermission.save;
    if (!store.allowed(permission, scope: ScopeService.currentScope())) {
      openSettings();
      return QuickIntentResult.notAllowed;
    }
    if (!memory) {
      final result = gate.admit(intent, toChat);
      if (result == QuickIntentResult.accepted) openChat();
      return result;
    }
    // A question never changes memory: only "what do you know" goes to the
    // chat's memory commands; a forget or a correction is never handed over.
    final show =
        memoryCommands && MemoryCommandParser.parse(intent.text) is ShowMemory;
    if (show) {
      final result = gate.admit(intent, toChat);
      if (result == QuickIntentResult.accepted) openChat();
      return result;
    }
    // Only the record search answers, and only with proof.
    if (!recordSearch) return QuickIntentResult.notAllowed;
    final result = gate.admit(intent, toSearch);
    if (result == QuickIntentResult.accepted) openSearch();
    return result;
  }

  channel.setMethodCallHandler((call) async {
    if (call.method != 'intent') return null;
    // Erasing: no answer; the native side drops the intent.
    if (BackupLifecycle.isWiping) return null;
    // The owner's permissions are not readable yet (early start): no
    // answer, the native side tries the same intent again shortly; the
    // box is opened meanwhile.
    if (!store.isOpen()) {
      unawaited(store.ensureOpen());
      return null;
    }
    final intent = QuickIntent.fromMessage(call.arguments);
    if (intent == null) return QuickIntentResult.invalid.name;
    return decide(intent, call.arguments).name;
  });

  // A question handed over, and the search it started, go with an account
  // change or an erasure.
  void dropQuestions() {
    gate.forget();
    container.read(assistantQuestionProvider.notifier).drop();
    container.read(searchQueryProvider.notifier).setQuery('');
  }

  var revision = BackupLifecycle.revision;
  void ownerChanged() {
    if (revision == BackupLifecycle.revision) return;
    revision = BackupLifecycle.revision;
    dropQuestions();
  }

  void erased() => dropQuestions();

  BackupLifecycle.changes.addListener(ownerChanged);
  BackupLifecycle.erasureChanges.addListener(erased);
  unawaited(channel.invokeMethod<void>('ready').catchError((Object _) {}));
  return () {
    BackupLifecycle.changes.removeListener(ownerChanged);
    BackupLifecycle.erasureChanges.removeListener(erased);
    channel.setMethodCallHandler(null);
  };
}
