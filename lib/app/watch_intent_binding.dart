/// L2-165 — binds quick intents from a paired watch at start (`main.dart`).
///
/// The phone's native side (`WatchIntentBridge` in `AppDelegate.swift` for
/// the watchOS app, `WearIntentBridge.kt` for the Wear OS app, both on this
/// channel) starts its watch link only after Dart sent it the owner tag, which
/// happens only while [kQuickIntents] is on. A watch message
/// `{'id', 'text', 'owner'}` comes in as `intent`; the answer is the name of
/// a [QuickIntentResult], the same for every retry of one id. Accepted words
/// go into the chat's text box; nothing is written without the chat's own
/// confirm.
library;

import 'dart:async' show unawaited;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/home_widget_service.dart'
    show widgetOwnerTag;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/quick_intent/quick_intent_switch.dart';
import 'package:lifeos/features/today/domain/quick_intent.dart';
import 'package:lifeos/features/today/domain/shared_capture_inbox.dart';

const kWatchChannel = MethodChannel('lifeos.watch');

/// Binds the watch channel; returns the unbinding (tests). With [on] false
/// nothing is bound and the native session never starts.
void Function() bindWatchIntents(
  ProviderContainer container, {
  required void Function() openChat,
  bool on = kQuickIntents,
  MethodChannel channel = kWatchChannel,
}) {
  if (!on) return () {};
  String tag() => widgetOwnerTag(ScopeService.currentUserId());
  final gate = QuickIntentGate(ownerTag: tag);

  void pushOwner() {
    unawaited(
      channel.invokeMethod<void>('owner', tag()).catchError((Object _) {}),
    );
  }

  channel.setMethodCallHandler((call) async {
    if (call.method != 'intent') return null;
    // Erasing: no answer, the watch retries the same id afterwards.
    if (BackupLifecycle.isWiping) return null;
    final intent = QuickIntent.fromMessage(call.arguments);
    if (intent == null) return QuickIntentResult.invalid.name;
    final inbox = container.read(sharedCaptureInboxProvider.notifier);
    final result = gate.admit(intent, inbox.receive);
    if (result == QuickIntentResult.accepted) openChat();
    return result.name;
  });

  var revision = BackupLifecycle.revision;
  void ownerChanged() {
    if (revision == BackupLifecycle.revision) return;
    revision = BackupLifecycle.revision;
    gate.forget();
    pushOwner();
  }

  void erased() => gate.forget();

  BackupLifecycle.changes.addListener(ownerChanged);
  BackupLifecycle.erasureChanges.addListener(erased);
  pushOwner();
  return () {
    BackupLifecycle.changes.removeListener(ownerChanged);
    BackupLifecycle.erasureChanges.removeListener(erased);
    channel.setMethodCallHandler(null);
  };
}
