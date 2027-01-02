/// L2-055 — the one confirm switch in the person's hands: the row in
/// Settings, the button on a saved card and the sentence in the chat. All
/// three read and store the same choice of the owner of now
/// ([StoryStripSources.askFirst], [StoryStripSources.setAskFirst]); asking is
/// on until that owner turns it off. What may be saved without asking is the
/// rule's (`no_confirm.dart`), never the switch's.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/story/confirm_switch_command.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

abstract final class ConfirmSwitch {
  /// Fires after a change, so every place that shows the switch reads again.
  static final ValueNotifier<int> changes = ValueNotifier(0);

  /// A surface shows the strip and the choice can be kept; else no way to
  /// the switch is shown.
  static bool get offered =>
      StoryStripSources.sliceOn && StoryStripSources.setAskFirst != null;

  /// True = ask before every write; also when it cannot be read.
  static Future<bool> askFirst(String ownerRef) async {
    try {
      return await StoryStripSources.askFirst?.call(ownerRef) ?? true;
    } on Object {
      return true;
    }
  }

  /// Keeps the choice of [ownerRef]; false when it was not kept.
  static Future<bool> set(String ownerRef, bool askFirst) async {
    final store = StoryStripSources.setAskFirst;
    if (store == null) return false;
    try {
      await store(ownerRef, askFirst);
      return true;
    } on Object {
      return false;
    } finally {
      changes.value++;
    }
  }

  /// The line said after a change.
  static String said(AppLocalizations l, {required bool ask}) =>
      ask ? l.confirmSwitchSaidOn : l.confirmSwitchSaidOff;
}

/// Builds with the switch of the owner of now; null while it is read.
class _AskFirst extends StatefulWidget {
  const _AskFirst({required this.ownerRefNow, required this.builder});

  final String Function() ownerRefNow;
  final Widget Function(
    BuildContext context,
    bool? ask,
    Future<bool> Function(bool ask) set,
  )
  builder;

  @override
  State<_AskFirst> createState() => _AskFirstState();
}

class _AskFirstState extends State<_AskFirst> {
  bool? _ask;
  int _reads = 0;

  /// The owner [_ask] was read for: a tap never changes another's switch.
  String? _owner;

  @override
  void initState() {
    super.initState();
    ConfirmSwitch.changes.addListener(_read);
    BackupLifecycle.changes.addListener(_ownerChanged);
    unawaited(_read());
  }

  @override
  void dispose() {
    ConfirmSwitch.changes.removeListener(_read);
    BackupLifecycle.changes.removeListener(_ownerChanged);
    super.dispose();
  }

  void _ownerChanged() {
    if (!mounted) return;
    if (widget.ownerRefNow() != _owner) setState(() => _ask = null);
    unawaited(_read());
  }

  Future<void> _read() async {
    final n = ++_reads;
    final owner = widget.ownerRefNow();
    final ask = await ConfirmSwitch.askFirst(owner);
    if (!mounted || n != _reads) return;
    if (owner != widget.ownerRefNow()) return _read();
    setState(() {
      _ask = ask;
      _owner = owner;
    });
  }

  Future<bool> _set(bool ask) async {
    final owner = _owner;
    if (owner == null || owner != widget.ownerRefNow()) return false;
    return ConfirmSwitch.set(owner, ask);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _ask, _set);
}

/// The row in Settings.
class ConfirmSwitchRow extends StatelessWidget {
  const ConfirmSwitchRow({
    super.key,
    required this.ownerRefNow,
    this.divider = true,
  });

  final String Function() ownerRefNow;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
      ),
      child: _AskFirst(
        ownerRefNow: ownerRefNow,
        builder: (context, ask, set) => SwitchListTile.adaptive(
          key: const ValueKey('confirm-switch-row'),
          contentPadding: EdgeInsets.zero,
          title: Text(l.confirmSwitchTitle, style: LifeType.body(context)),
          subtitle: Text(l.confirmSwitchSub, style: LifeType.caption(context)),
          value: ask ?? true,
          onChanged: ask == null
              ? null
              : (v) async {
                  final messenger = ScaffoldMessenger.maybeOf(context);
                  if (await set(v)) return;
                  messenger?.showSnackBar(
                    SnackBar(content: Text(l.ritualChoiceNotKept)),
                  );
                },
        ),
      ),
    );
  }
}

/// The button on a saved card: asking off, or on again.
class ConfirmSwitchCardAction extends StatelessWidget {
  const ConfirmSwitchCardAction({super.key, required this.ownerRefNow});

  final String Function() ownerRefNow;

  @override
  Widget build(BuildContext context) {
    if (!ConfirmSwitch.offered) return const SizedBox.shrink();
    final l = AppLocalizations.of(context)!;
    return _AskFirst(
      ownerRefNow: ownerRefNow,
      builder: (context, ask, set) => ask == null
          ? const SizedBox.shrink()
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: const ValueKey('confirm-switch-card'),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.maybeOf(context);
                  final kept = await set(!ask);
                  messenger?.showSnackBar(
                    SnackBar(
                      content: Text(
                        kept
                            ? ConfirmSwitch.said(l, ask: !ask)
                            : l.ritualChoiceNotKept,
                      ),
                    ),
                  );
                },
                child: Text(
                  ask ? l.confirmSwitchCardOff : l.confirmSwitchCardOn,
                ),
              ),
            ),
    );
  }
}

/// The sentence in the chat ([ConfirmSwitchCommand]): the choice is kept and
/// the answer says what holds now. While the strip is not shown no sentence
/// is taken.
class ConfirmSwitchTurn {
  const ConfirmSwitchTurn({required this.ownerRefNow});

  final String Function() ownerRefNow;

  /// The hook of [StorySurface.onSwitchCommand].
  Future<SurfaceCommandRun?> hook(BuildContext context, String text) async {
    if (!ConfirmSwitch.offered) return null;
    final ask = ConfirmSwitchCommand.parse(text);
    if (ask == null) return null;
    final owner = ownerRefNow();
    return (context, say) async {
      final kept = await ConfirmSwitch.set(owner, ask);
      // Another account meanwhile: nothing was kept and nothing is said.
      if (!context.mounted || ownerRefNow() != owner) return;
      final l = AppLocalizations.of(context)!;
      say(kept ? ConfirmSwitch.said(l, ask: ask) : l.ritualChoiceNotKept);
    };
  }
}
