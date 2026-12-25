import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lifeos/core/crypto/human_code.dart';
import 'package:lifeos/core/services/secure_window.dart';
import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// L2-125: shows a new recovery code once and has it written only after the
/// person typed it back correctly.
///
/// The code is held in memory by [PendingRecoveryCode] only. This screen
/// never copies it, never offers it for selection, never puts it into a log
/// or an error, and hides it (and what was typed) while the app is not in the
/// foreground, so that the app switcher shows no code. [write] is called
/// once the typed code matches; its error is shown as a plain sentence, never
/// with its text.
class SyncRecoveryCodeScreen extends StatefulWidget {
  const SyncRecoveryCodeScreen({
    super.key,
    required this.code,
    required this.write,
    required this.onDone,
    this.afterSeen = false,
    this.signInNote,
  });

  /// How this account signs in on a new phone: the code alone opens nothing
  /// there.
  final String? signInNote;

  /// The code before was seen by somebody else ([SyncRecoveryCodes.writeAfterSeen]):
  /// the screen says what that means first.
  final bool afterSeen;

  /// The new code, made by [SyncRecoveryCodes.make]; nothing is written yet.
  final PendingRecoveryCode code;

  /// Writes [code] after it was confirmed ([SyncRecoveryCodes.write] or
  /// [SyncRecoveryCodes.writeAfterSeen]).
  final Future<void> Function(PendingRecoveryCode code) write;

  /// Called once the code is written. A screen left without it means that
  /// the code was not written: the code before it stays the one that works.
  final VoidCallback onDone;

  @override
  State<SyncRecoveryCodeScreen> createState() => _SyncRecoveryCodeScreenState();
}

class _SyncRecoveryCodeScreenState extends State<SyncRecoveryCodeScreen> {
  final TextEditingController _typed = TextEditingController();
  final FocusNode _field = FocusNode();
  late final AppLifecycleListener _life;
  bool _confirming = false;
  bool _hidden = false;
  bool _busy = false;
  String? _problem;

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _hidden = state != null && state != AppLifecycleState.resumed;
    _life = AppLifecycleListener(
      onStateChange: (state) {
        if (!mounted) return;
        setState(() => _hidden = state != AppLifecycleState.resumed);
      },
    );
  }

  @override
  void dispose() {
    _life.dispose();
    _typed.clear();
    _typed.dispose();
    _field.dispose();
    super.dispose();
  }

  Future<void> _check(AppLocalizations l) async {
    if (_busy) return;
    final input = _typed.text;
    final typed = HumanCode.parse(HumanCodeKind.recovery, input);
    if (typed == null) {
      setState(
        () => _problem = HumanCode.looksNewer(HumanCodeKind.recovery, input)
            ? l.rk1Newer
            : l.rk1Invalid,
      );
      return;
    }
    final own = HumanCode.parse(HumanCodeKind.recovery, widget.code.text)!;
    var same = typed.length == own.length;
    for (var i = 0; same && i < own.length; i++) {
      same = typed[i] == own[i];
    }
    if (!same) {
      setState(() => _problem = l.rk1Invalid);
      return;
    }
    widget.code.confirmSeen();
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await widget.write(widget.code);
    } catch (error) {
      // The error may name the server or the key store: never shown. Only a
      // sign-in that is too old gets its own sentence: trying again alone
      // would never help.
      if (mounted) {
        setState(() {
          _busy = false;
          _problem = error is SyncServerRefused && error.code == 'LS401'
              ? l.syncKeysSignInAgain
              : l.rk1NotWritten;
        });
        _field.requestFocus();
      }
      return;
    }
    _typed.clear();
    if (!mounted) return;
    setState(() => _busy = false);
    widget.onDone();
  }

  /// Copy, cut and select-all by the keys of a hardware keyboard do nothing
  /// in the field of the typed code (the menu offers paste only).
  static const Map<ShortcutActivator, Intent> _noCopyKeys = {
    SingleActivator(LogicalKeyboardKey.keyC, control: true):
        DoNothingAndStopPropagationTextIntent(),
    SingleActivator(LogicalKeyboardKey.keyC, meta: true):
        DoNothingAndStopPropagationTextIntent(),
    SingleActivator(LogicalKeyboardKey.keyX, control: true):
        DoNothingAndStopPropagationTextIntent(),
    SingleActivator(LogicalKeyboardKey.keyX, meta: true):
        DoNothingAndStopPropagationTextIntent(),
    SingleActivator(LogicalKeyboardKey.keyA, control: true):
        DoNothingAndStopPropagationTextIntent(),
    SingleActivator(LogicalKeyboardKey.keyA, meta: true):
        DoNothingAndStopPropagationTextIntent(),
    SingleActivator(LogicalKeyboardKey.copy):
        DoNothingAndStopPropagationTextIntent(),
    SingleActivator(LogicalKeyboardKey.cut):
        DoNothingAndStopPropagationTextIntent(),
  };

  /// The code read out group by group and sign by sign by a screen reader.
  static String _spoken(String code) =>
      code.split('-').map((group) => group.split('').join(' ')).join(', ');

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final children = <Widget>[
      if (widget.afterSeen) ...[
        Text(l.rk1Seen, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 12),
      ],
      Text(l.rk1Why, style: theme.textTheme.bodyLarge),
      const SizedBox(height: 16),
    ];
    if (_hidden) {
      children.add(Text(l.rk1Hidden, style: theme.textTheme.bodyLarge));
    } else if (!_confirming) {
      children.addAll([
        Semantics(
          label: _spoken(widget.code.text),
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outline),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              widget.code.text.replaceAll('-', ' '),
              key: const ValueKey('recovery-code'),
              style: theme.textTheme.titleLarge?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
                letterSpacing: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(l.rk1Keep),
        const SizedBox(height: 8),
        Text(l.rk1Avoid),
        const SizedBox(height: 8),
        Text(l.rk1Lost),
        if (widget.signInNote != null) ...[
          const SizedBox(height: 8),
          Text(widget.signInNote!),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => setState(() => _confirming = true),
          child: Text(l.rk1WroteDown),
        ),
      ]);
    } else {
      children.addAll([
        Text(l.rk1Confirm),
        const SizedBox(height: 16),
        // No copy, cut or select-all of what was typed, also not by the keys
        // of a hardware keyboard.
        Shortcuts(
          shortcuts: _noCopyKeys,
          child: TextField(
            key: const ValueKey('recovery-code-typed'),
            controller: _typed,
            focusNode: _field,
            enabled: !_busy,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            keyboardType: TextInputType.visiblePassword,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: l.rk1Field),
            autofocus: true,
            // Paste only (from a password manager): no copy, cut, share or
            // look-up of what was typed.
            contextMenuBuilder: (context, state) =>
                AdaptiveTextSelectionToolbar.buttonItems(
                  anchors: state.contextMenuAnchors,
                  buttonItems: state.contextMenuButtonItems
                      .where((item) => item.type == ContextMenuButtonType.paste)
                      .toList(),
                ),
            onSubmitted: (_) => _check(l),
          ),
        ),
        if (_problem != null) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              _problem!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _busy ? null : () => _check(l),
          child: Text(l.rk1Check),
        ),
        TextButton(
          onPressed: _busy
              ? null
              : () => setState(() {
                  _confirming = false;
                  _problem = null;
                  _typed.clear();
                }),
          child: Text(l.rk1ShowAgain),
        ),
      ]);
    }
    return SecureWindowScope(
      child: PopScope(
        // While the code is being written the screen stays: leaving then would
        // hide whether it was written.
        canPop: !_busy,
        child: Scaffold(
          appBar: AppBar(title: Text(l.rk1Title)),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
