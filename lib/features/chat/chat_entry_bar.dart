import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/chat/chat_entry.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// L2-086 — the `/chat` route shows the chat inside this frame: while the
/// switch is on and the chat was opened from an area, one line above it
/// names the area and one example of what can be told there. Only shown:
/// nothing is put into the input and nothing is written. The chat files stay
/// as they are.
class ChatEntryFrame extends ConsumerWidget {
  const ChatEntryFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = ref.watch(chatEntryContextProvider);
    final shown = entry != null && chatEntryContextOn;
    // The same widget types in both states, so the chat page keeps its state
    // (draft, microphone, scroll) when the line comes or goes.
    return Column(
      children: [
        if (shown) ChatEntryBar(entry: entry) else const SizedBox.shrink(),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: shown,
            child: child,
          ),
        ),
      ],
    );
  }
}

/// The line itself: area name, one example, a close button.
class ChatEntryBar extends ConsumerWidget {
  const ChatEntryBar({super.key, required this.entry});

  final ChatEntryContext entry;

  static String areaName(AppLocalizations l, LifeDomain area) => switch (area) {
    LifeDomain.health => l.homeDomainHealth,
    LifeDomain.finance => l.homeDomainFinance,
    LifeDomain.education => l.discoverLensEducationWorkTitle,
    LifeDomain.life => l.homeDomainLife,
    LifeDomain.vehicle => l.homeDomainAssets,
  };

  static String example(AppLocalizations l, LifeDomain area) => switch (area) {
    LifeDomain.health => l.chatEntryExampleHealth,
    LifeDomain.finance => l.chatEntryExampleFinance,
    LifeDomain.education => l.chatEntryExampleEducation,
    LifeDomain.life => l.chatEntryExampleLife,
    LifeDomain.vehicle => l.chatEntryExampleVehicle,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final name = areaName(l, entry.area);
    final hint = example(l, entry.area);
    return Material(
      key: const ValueKey('chat-entry-bar'),
      color: p.bgElevated,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  label: '${l.chatEntryFrom(name)}. $hint',
                  excludeSemantics: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l.chatEntryFrom(name),
                        style: LifeType.label(
                          context,
                        ).copyWith(color: p.accentText),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hint,
                        style: LifeType.caption(
                          context,
                        ).copyWith(color: p.inkSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('chat-entry-bar-close'),
                tooltip: l.chatEntryHide,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: p.inkSecondary,
                ),
                onPressed: () =>
                    ref.read(chatEntryContextProvider.notifier).set(null),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
