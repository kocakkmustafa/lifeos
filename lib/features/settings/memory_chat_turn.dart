/// L2-096 — a memory command said in the chat, answered in the chat: show
/// what memory holds, forget or correct one fact, stop or start learning.
/// A forget or a correction changes nothing before the person's yes in a
/// dialog that shows the one fact (and its new words); several facts that
/// fit are offered to choose from first. The owner is read when the command
/// starts: when the account changes or a wipe runs before the yes, the
/// dialog closes, nothing is written and nothing is said. The write after
/// the yes holds the account switch barrier, so it lands in that owner's
/// memory or nowhere.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/application/memory/memory_chat_control.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/domain/memory/memory_command.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Reads the control of the signed-in owner from a context of the surface.
typedef MemoryControlOf = MemoryChatControl Function(BuildContext context);

class MemoryChatTurn {
  MemoryChatTurn({
    required this.controlOf,
    String Function()? ownerNow,
    Listenable? ownerChanges,
    bool Function()? wiping,
  }) : ownerNow = ownerNow ?? ScopeService.currentScope,
       ownerChanges = ownerChanges ?? ScopeService.changes,
       wiping = wiping ?? (() => BackupLifecycle.isWiping);

  final MemoryControlOf controlOf;
  final String Function() ownerNow;

  /// Fires when the account changes (an open dialog then closes).
  final Listenable ownerChanges;
  final bool Function() wiping;

  /// The hook of [StorySurface.onCommand]: null for a sentence that is no
  /// memory command. A correction no fact fits stays the chat's own (it may
  /// correct a record: "düzelt su 3 yerine 2").
  Future<SurfaceCommandRun?> hook(BuildContext context, String text) async {
    final command = MemoryCommandParser.parse(text);
    if (command == null) return null;
    final control = controlOf(context);
    final owner = ownerNow();
    if (owner.isEmpty || !_same(owner)) return null;
    MemoryReply? first;
    if (command is CorrectMemory) {
      first = await _handle(control, command);
      if (first.kind == MemoryReplyKind.notFound) return null;
    }
    return (context, say) async {
      try {
        await _run(context, control, owner, command, first, say);
      } on Object {
        if (context.mounted && _same(owner)) {
          say(AppLocalizations.of(context)!.memoryChatFailed);
        }
      }
    };
  }

  bool _same(String owner) => !wiping() && ownerNow() == owner;

  Future<void> _run(
    BuildContext context,
    MemoryChatControl control,
    String owner,
    MemoryCommand command,
    MemoryReply? first,
    void Function(String) say,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    bool same() => _same(owner);
    var reply = first ?? await _handle(control, command);
    if (!context.mounted || !same()) return;
    MemoryFact? fact;
    if (reply.kind == MemoryReplyKind.choose) {
      fact = await _dialog<MemoryFact>(
        context,
        owner,
        (c) => _chooseDialog(c, l10n, reply.facts),
      );
      if (!context.mounted || !same()) return;
      if (fact == null) return say(l10n.memoryChatUnchanged);
    } else if (reply.kind == MemoryReplyKind.confirm) {
      fact = reply.facts.single;
    }
    if (fact != null) {
      final chosen = fact;
      String? preview;
      if (command is CorrectMemory) {
        preview = replaceWords(
          chosen.content,
          command.target,
          command.replacement,
        );
        // Words that change nothing are no correction (as in the control).
        if (preview == null ||
            preview.trim().isEmpty ||
            preview.trim().toLowerCase() ==
                chosen.content.trim().toLowerCase()) {
          return say(l10n.memoryChatNotFound);
        }
      }
      final yes = await _dialog<bool>(
        context,
        owner,
        (c) => _confirmDialog(c, l10n, chosen, preview),
      );
      if (!context.mounted || !same()) return;
      if (yes != true) return say(l10n.memoryChatUnchanged);
      final written = await AccountSwitchBarrier.hold(() async {
        // A switch applied while the barrier was closed is seen here.
        if (!same()) return null;
        return _handle(
          control,
          command,
          confirmedId: chosen.id,
          shownContent: chosen.content,
          owner: owner,
        );
      });
      if (written == null || !context.mounted || !same()) return;
      reply = written;
    }
    say(lineOf(l10n, reply));
  }

  static Future<MemoryReply> _handle(
    MemoryChatControl control,
    MemoryCommand command, {
    String? confirmedId,
    String? shownContent,
    String? owner,
  }) async {
    try {
      return await control.handle(
        command,
        confirmedId: confirmedId,
        shownContent: shownContent,
        owner: owner,
      );
    } on Object {
      return const MemoryReply(MemoryReplyKind.failed);
    }
  }

  /// A dialog that closes by itself when the account changes under it.
  Future<T?> _dialog<T>(
    BuildContext context,
    String owner,
    WidgetBuilder builder,
  ) async {
    BuildContext? open;
    void onChange() {
      final c = open;
      if (!_same(owner) && c != null && c.mounted) Navigator.of(c).pop();
    }

    ownerChanges.addListener(onChange);
    try {
      return await showDialog<T>(
        context: context,
        builder: (c) {
          open = c;
          return builder(c);
        },
      );
    } finally {
      ownerChanges.removeListener(onChange);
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

  static Widget _chooseDialog(
    BuildContext c,
    AppLocalizations l10n,
    List<MemoryFact> facts,
  ) => SimpleDialog(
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
  );

  static Widget _confirmDialog(
    BuildContext c,
    AppLocalizations l10n,
    MemoryFact fact,
    String? preview,
  ) => AlertDialog(
    content: Text(
      preview != null
          ? l10n.memoryChatCorrectAsk(fact.content, preview)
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
          preview != null ? l10n.memoryChatChange : l10n.memoryChatForget,
        ),
      ),
    ],
  );
}

/// The control read from the surface's provider scope.
MemoryChatControl Function(BuildContext) memoryControlFromScope(
  Provider<MemoryChatControl> provider,
) =>
    (context) =>
        ProviderScope.containerOf(context, listen: false).read(provider);
