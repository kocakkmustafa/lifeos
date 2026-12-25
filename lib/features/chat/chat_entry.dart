import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/chat/chat_page.dart' show chatPageOpenCount;
import 'package:lifeos/features/ritual/ritual_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_launch.dart';
import 'package:lifeos/shared/chat_entry/chat_entry_request.dart';
import 'package:lifeos/shared/design/tokens.dart' show LifeDomain;

export 'package:lifeos/shared/chat_entry/chat_entry_request.dart';

/// L2-086 — the line above the chat that names the area a link came from.
/// Off until it is proved on a device; the one action itself is not behind
/// it (with the switch off every way in does what it did before).
const bool kChatEntryContext = false;

/// Tests show the line without changing the switch.
@visibleForTesting
bool debugChatEntryContextOn = false;

bool get chatEntryContextOn => kChatEntryContext || debugChatEntryContextOn;

/// What the chat was opened with. Only shown; it writes and fills nothing.
@immutable
class ChatEntryContext {
  const ChatEntryContext({required this.origin, required this.area});

  final ChatEntryOrigin origin;
  final LifeDomain area;

  @override
  bool operator ==(Object other) =>
      other is ChatEntryContext && other.origin == origin && other.area == area;

  @override
  int get hashCode => Object.hash(origin, area);
}

/// The context of the last way in. Memory only; an owner change and an erase
/// clear it, so one account's context never shows for another.
class ChatEntryContextNotifier extends Notifier<ChatEntryContext?> {
  @override
  ChatEntryContext? build() {
    void clear() => state = null;
    BackupLifecycle.erasureChanges.addListener(clear);
    ref.onDispose(() => BackupLifecycle.erasureChanges.removeListener(clear));
    var revision = BackupLifecycle.revision;
    void ownerChanged() {
      if (revision == BackupLifecycle.revision) return;
      revision = BackupLifecycle.revision;
      clear();
    }

    BackupLifecycle.changes.addListener(ownerChanged);
    ref.onDispose(() => BackupLifecycle.changes.removeListener(ownerChanged));
    return null;
  }

  void set(ChatEntryContext? value) {
    if (value != state) state = value;
  }
}

final chatEntryContextProvider =
    NotifierProvider<ChatEntryContextNotifier, ChatEntryContext?>(
      ChatEntryContextNotifier.new,
    );

/// Tests set a list to count the ways that reached the one action.
@visibleForTesting
List<ChatEntryRequest>? debugChatEntries;

/// THE one way into the chat (contract L2-086 section 2). In-app links reach
/// it through [ChatEntryPort]; outside ways (Tell, share, watch, assistant)
/// through `openChatForLaunch` with [launch] true.
/// 1. the context: the request's area while [contextOn], else none;
/// 2. a voice request asks the chat's microphone (taken once, only while the
///    chat is visible and the app unlocked);
/// 3. an open chat keeps its draft and microphone: an outside way changes no
///    route, a link on a screen above it goes back to it; else in-app
///    `push('/chat')`, from outside `go('/today')` then `push('/chat')`.
/// A ritual request (L2-102) opens `/ritual/<slot>` instead, only after the
/// ledger says that slot is still due; else it opens nothing more than
/// Today (an old notification of a finished slot).
void openChatEntry(
  ProviderContainer container,
  GoRouter router,
  ChatEntryRequest request, {
  bool launch = false,
  bool? contextOn,
}) {
  debugChatEntries?.add(request);
  if (request.origin == ChatEntryOrigin.ritual) {
    unawaited(_openRitual(container, router, request, launch: launch));
    return;
  }
  final area = request.area;
  container
      .read(chatEntryContextProvider.notifier)
      .set(
        (contextOn ?? chatEntryContextOn) && area != null
            ? ChatEntryContext(origin: request.origin, area: area)
            : null,
      );
  if (request.voice) {
    container.read(voiceCaptureRequestProvider.notifier).request();
  }
  if (chatPageOpenCount.value > 0) {
    // An outside way keeps the open chat as it is, also under another screen
    // (LIFE-UI-09c). A link on a screen above the open chat goes back to it
    // instead of opening a second one.
    if (!launch) _backToChat(router);
    return;
  }
  if (launch) router.go('/today');
  unawaited(router.push<void>('/chat'));
}

Future<void> _openRitual(
  ProviderContainer container,
  GoRouter router,
  ChatEntryRequest request, {
  required bool launch,
}) async {
  final slot = ritualSlotNamed(request.ritual);
  RitualSlot? due;
  if (ritualOn && slot != null) {
    // Read fresh: a slot finished a moment ago is never opened again.
    container.invalidate(ritualDueProvider);
    try {
      due = await container.read(ritualDueProvider.future);
    } on Object {
      due = null;
    }
  }
  if (launch) router.go('/today');
  // A ritual already on top (a second tap while the first opened) is not
  // stacked twice: the lower one would ask its questions again.
  final top = router.routerDelegate.currentConfiguration.matches;
  final open =
      top.isNotEmpty && top.last.matchedLocation.startsWith('/ritual/');
  if (slot != null && due == slot && !open) {
    unawaited(router.push<void>('/ritual/${slot.name}'));
  }
}

void _backToChat(GoRouter router) {
  for (var i = 0; i < 20; i++) {
    final matches = router.routerDelegate.currentConfiguration.matches;
    if (matches.isEmpty || matches.last.matchedLocation == '/chat') return;
    if (!router.canPop()) return;
    router.pop();
  }
}

/// The opener the router binds into [ChatEntryPort]: the one action with the
/// container and router of [context].
void openChatEntryFrom(BuildContext context, ChatEntryRequest request) {
  final router = GoRouter.of(context);
  ProviderContainer? container;
  try {
    container = ProviderScope.containerOf(context, listen: false);
  } on Object {
    container = null;
  }
  if (container == null) {
    unawaited(router.push<void>('/chat'));
    return;
  }
  openChatEntry(container, router, request);
}
