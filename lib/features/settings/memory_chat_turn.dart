/// L2-096 — a memory command said in the chat, answered in the chat: show
/// what memory holds, forget or correct one fact, stop or start learning.
/// A forget or a correction changes nothing before the person's yes in a
/// dialog that shows the one fact (and its new words); several facts that
/// fit are offered to choose from first. The owner is read when the command
/// starts: when the account changes or a wipe runs before the yes, nothing
/// is written and nothing is said.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/application/memory/memory_chat_control.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/domain/memory/memory_command.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Reads the control of the signed-in owner from a context of the surface.
typedef MemoryControlOf = MemoryChatControl Function(BuildContext context);

class MemoryChatTurn {
  const MemoryChatTurn({
    required this.controlOf,
    this.ownerNow = ScopeService.currentScope,
    this.wiping = _isWiping,
  });

  final MemoryControlOf controlOf;
  final String Function() ownerNow;
  final bool Function() wiping;

  static bool _isWiping() => BackupLifecycle.isWiping;

  /// The hook of [StorySurface.onCommand]: null for a sentence that is no
  /// memory command.
  SurfaceCommandRun? hook(String text) {
    final command = MemoryCommandParser.parse(text);
    if (command == null) return null;
    return (context, say) => _run(context, command, say);
  }

  Future<void> _run(
    BuildContext context,
    MemoryCommand command,
    void Function(String) say,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final control = controlOf(context);
    final owner = ownerNow();
    bool same() => !wiping() && ownerNow() == owner;
    if (owner.isEmpty || !same()) return;
    var reply = await _handle(control, command);
    if (!context.mounted || !same()) return;
    MemoryFact? fact;
    if (reply.kind == MemoryReplyKind.choose) {
      fact = await _choose(context, l10n, reply.facts);
      if (!context.mounted || !same()) return;
      if (fact == null) return say(l10n.memoryChatUnchanged);
    } else if (reply.kind == MemoryReplyKind.confirm) {
      fact = reply.facts.single;
    }
    if (fact != null) {
      final yes = await _confirm(context, l10n, command, fact);
      if (!context.mounted || !same()) return;
      if (!yes) return say(l10n.memoryChatUnchanged);
      reply = await _handle(control, command, confirmedId: fact.id);
      if (!context.mounted || !same()) return;
    }
    say(lineOf(l10n, reply));
  }

  static Future<MemoryReply> _handle(
    MemoryChatControl control,
    MemoryCommand command, {
    String? confirmedId,
  }) async {
    try {
      return await control.handle(command, confirmedId: confirmedId);
    } on Object {
      return const MemoryReply(MemoryReplyKind.failed);
    }
  }

  /// The answer line of a finished command.
  static String lineOf(AppLocalizations l10n, MemoryReply reply) =>
      switch (reply.kind) {
        MemoryReplyKind.shown when reply.facts.isEmpty =>
          l10n.memoryChatKnowsNothing,
        MemoryReplyKind.shown => [
          l10n.memoryChatKnows,
          for (final f in reply.facts) '• ${f.content}',
        ].join('\n'),
        MemoryReplyKind.done => l10n.memoryChatDone,
        MemoryReplyKind.notFound => l10n.memoryChatNotFound,
        // A choose or confirm never stays open here: it was asked above.
        MemoryReplyKind.failed ||
        MemoryReplyKind.choose ||
        MemoryReplyKind.confirm => l10n.memoryChatFailed,
      };

  static Future<MemoryFact?> _choose(
    BuildContext context,
    AppLocalizations l10n,
    List<MemoryFact> facts,
  ) => showDialog<MemoryFact>(
    context: context,
    builder: (c) => SimpleDialog(
      title: Text(l10n.memoryChatChoose),
      children: [
        for (final f in facts)
          SimpleDialogOption(
            key: ValueKey('memory-choose-${f.id}'),
            onPressed: () => Navigator.of(c).pop(f),
            child: Text(f.content),
          ),
        SimpleDialogOption(
          key: const ValueKey('memory-choose-cancel'),
          onPressed: () => Navigator.of(c).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    ),
  );

  static Future<bool> _confirm(
    BuildContext context,
    AppLocalizations l10n,
    MemoryCommand command,
    MemoryFact fact,
  ) async {
    final preview = command is CorrectMemory
        ? replaceWords(fact.content, command.target, command.replacement)
        : null;
    final correct = command is CorrectMemory;
    // A correction whose new words cannot be shown is not asked.
    if (correct && preview == null) return false;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(
          correct
              ? l10n.memoryChatCorrectAsk(fact.content, preview!)
              : l10n.memoryChatForgetAsk(fact.content),
        ),
        actions: [
          TextButton(
            key: const ValueKey('memory-confirm-no'),
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('memory-confirm-yes'),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(
              correct ? l10n.memoryChatChange : l10n.memoryChatForget,
            ),
          ),
        ],
      ),
    );
    return yes ?? false;
  }
}

/// The control read from the surface's provider scope.
MemoryChatControl Function(BuildContext) memoryControlFromScope(
  Provider<MemoryChatControl> provider,
) =>
    (context) =>
        ProviderScope.containerOf(context, listen: false).read(provider);
