import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/app/di/sync_keys_binding.dart';
import 'package:lifeos/core/crypto/human_code.dart';
import 'package:lifeos/core/crypto/sync_recovery_protocol.dart';
import 'package:lifeos/core/services/secure_window.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/sync/sync_pairing.dart';
import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_actions.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_pairing_screens.dart';
import 'package:lifeos/features/settings/sync_recovery_code_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Route of [SyncKeysScreen]; its row in Settings (`syncKeysRowFor`) shows
/// only in a build with the sync, to a person who is signed in. Setting up the
/// keys there is what switches the encrypted sync on.
const String kSyncKeysPath = '/settings/sync-keys';

/// The plain sentence for a failed step: never the text of an error.
String syncKeysProblem(AppLocalizations l, Object error) => switch (error) {
  SyncServerRefused(code: 'LS401') => l.syncKeysSignInAgain,
  PairingRefused(reason: PairingRefusal.used) => l.pairingRefusedUsed,
  PairingRefused(reason: PairingRefusal.expired) => l.pairingRefusedExpired,
  PairingRefused(reason: PairingRefusal.changed) => l.pairingRefusedChanged,
  PairingRefused(reason: PairingRefusal.foreign) => l.pairingRefusedForeign,
  PairingRefused(reason: PairingRefusal.repeated) => l.pairingRefusedRepeated,
  PairingRefused(reason: PairingRefusal.notConfirmed) =>
    l.pairingRefusedNotConfirmed,
  SyncRecoveryRejected() => l.syncKeysCodeNoMatch,
  BackupOperationCancelled() => l.syncKeysChanged,
  _ => l.syncKeysFailed,
};

/// The sentence for a start over that did not go through.
String syncKeysStartOverProblem(
  AppLocalizations l,
  Object error,
) => switch (error) {
  SyncRootStartOverNotAllowed(holdsRoot: true) => l.syncKeysStartOverNotNeeded,
  SyncRootStartOverNotAllowed(holdsRoot: false) => l.syncKeysStartOverNothing,
  SyncRootConflict() => l.syncRootConflict,
  SyncRootNeedsPairing() => l.syncKeysStartOverRaced,
  _ => syncKeysProblem(l, error),
};

/// What to do when a start over was not the person's own step, named after
/// how the account signs in.
String syncKeysNotYouWords(AppLocalizations l, SyncKeysSignIn signIn) =>
    switch (signIn) {
      SyncKeysSignIn.password => l.syncKeysNotYouPassword,
      SyncKeysSignIn.apple => l.syncKeysNotYouApple,
      SyncKeysSignIn.google => l.syncKeysNotYouGoogle,
      SyncKeysSignIn.other => l.syncKeysNotYouOther,
    };

/// The sentence that names how this account signs in on a new phone.
String syncKeysSignInWords(AppLocalizations l, SyncKeysSignIn signIn) =>
    switch (signIn) {
      SyncKeysSignIn.apple => l.syncKeysSignInApple,
      SyncKeysSignIn.google => l.syncKeysSignInGoogle,
      _ => l.syncKeysSignInNeeded,
    };

/// L2-125: where the encrypted sync of this phone stands, and every way the
/// person has: a recovery code, adding or approving a phone, opening with the
/// code, taking the account back, starting over, removing other phones.
/// A start over of the account is told before any pairing.
class SyncKeysScreen extends ConsumerStatefulWidget {
  const SyncKeysScreen({super.key});

  @override
  ConsumerState<SyncKeysScreen> createState() => _SyncKeysScreenState();
}

class _SyncKeysScreenState extends ConsumerState<SyncKeysScreen> {
  Future<SyncKeysView>? _view;
  SyncKeysActions? _actionsSeen;
  String? _problem;
  bool _busy = false;

  Future<SyncKeysView> _look(SyncKeysActions actions) {
    if (!identical(actions, _actionsSeen) || _view == null) {
      _actionsSeen = actions;
      _view = actions.lookAndStart();
    }
    return _view!;
  }

  /// Reads the state again. With [rebuild] the steps are built again too,
  /// for the account signed in now (after a sub-screen, or after the
  /// account or this phone changed meanwhile).
  void _again({bool rebuild = false}) {
    if (!mounted) return;
    if (rebuild) ref.invalidate(syncKeysActionsProvider);
    setState(() {
      _view = null;
      _problem = null;
    });
  }

  /// Runs [step]; true when it went through.
  Future<bool> _run(
    Future<void> Function() step, {
    String? needsPairing,
  }) async {
    if (_busy) return false;
    final l = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await step();
      return true;
    } catch (error) {
      // The account or this phone changed meanwhile: the steps are built
      // again for the account signed in now.
      if (error is BackupOperationCancelled) {
        ref.invalidate(syncKeysActionsProvider);
      }
      if (mounted) {
        setState(
          () => _problem = error is SyncRootNeedsPairing && needsPairing != null
              ? needsPairing
              : syncKeysProblem(l, error),
        );
      }
      return false;
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _view = null;
        });
      }
    }
  }

  bool _codeOpen = false;

  Future<void> _newCode(
    SyncKeysActions actions, {
    bool afterSeen = false,
  }) async {
    // One code screen at a time: a second tap makes no second code.
    if (_codeOpen) return;
    _codeOpen = true;
    final code = actions.makeCode();
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => SyncRecoveryCodeScreen(
          code: code,
          afterSeen: afterSeen,
          signInNote: syncKeysSignInWords(
            AppLocalizations.of(context)!,
            actions.signIn,
          ),
          write: afterSeen ? actions.writeCodeAfterSeen : actions.writeCode,
          onDone: () => Navigator.of(context).pop(),
        ),
      ),
    );
    _codeOpen = false;
    _again();
  }

  Future<bool> _agree(String title, String body, String yes) async {
    final l = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        // Title, words and buttons scroll together, also with very large text.
        scrollable: true,
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.syncKeysCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(yes),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _takeBack(SyncKeysActions actions) async {
    final l = AppLocalizations.of(context)!;
    if (!await _agree(
      l.syncKeysTakeBack,
      l.syncKeysTakeBackBody,
      l.syncKeysTakeBack,
    )) {
      return;
    }
    if (await _run(actions.takeBack, needsPairing: l.syncKeysTakeBackNo) &&
        mounted) {
      await _newCode(actions);
    }
  }

  Future<void> _push(Widget screen) => Navigator.of(context)
      .push<void>(MaterialPageRoute(builder: (_) => screen))
      .then((_) => _again(rebuild: true));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final actions = ref.watch(syncKeysActionsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.syncKeysTitle)),
      body: SafeArea(
        child: actions.when(
          loading: () => Center(
            child: CircularProgressIndicator(semanticsLabel: l.loading),
          ),
          error: (_, _) => _Plain(l.syncKeysFailed),
          data: (actions) => actions == null
              ? _Plain(l.syncKeysSignedOut)
              : FutureBuilder<SyncKeysView>(
                  future: _look(actions),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      final gone = snap.error is BackupOperationCancelled;
                      return _Plain(
                        syncKeysProblem(l, snap.error!),
                        retry: () => _again(rebuild: gone),
                        // Turning the sync off needs no server.
                        more: gone
                            ? const []
                            : [
                                ..._restWords(l, actions),
                                ..._restSwitch(l, actions),
                              ],
                      );
                    }
                    final view = snap.data;
                    if (view == null) {
                      return Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: l.loading,
                        ),
                      );
                    }
                    return _body(context, l, actions, view);
                  },
                ),
        ),
      ),
    );
  }

  /// L2-228: that the sync rests on this phone, with the button to go on.
  List<Widget> _restWords(AppLocalizations l, SyncKeysActions actions) => [
    if (actions.runState?.call() == SyncKeysRun.rests) ...[
      Text(
        l.syncKeysRests,
        key: const ValueKey('sync-keys-rests'),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: _busy
            ? null
            : () => _run(() async => actions.setResting?.call(false)),
        child: Text(l.syncKeysGoOn),
      ),
      const SizedBox(height: 20),
    ],
  ];

  /// The button that turns the running sync off, after a question.
  List<Widget> _restSwitch(AppLocalizations l, SyncKeysActions actions) => [
    if (actions.runState?.call() == SyncKeysRun.on) ...[
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: _busy
            ? null
            : () async {
                if (await _agree(
                      l.syncKeysTurnOff,
                      l.syncKeysTurnOffBody,
                      l.syncKeysTurnOffYes,
                    ) &&
                    mounted) {
                  await _run(() async => actions.setResting?.call(true));
                }
              },
        child: Text(l.syncKeysTurnOff),
      ),
    ],
  ];

  Widget _body(
    BuildContext context,
    AppLocalizations l,
    SyncKeysActions actions,
    SyncKeysView view,
  ) {
    final theme = Theme.of(context);
    final children = <Widget>[];
    void button(String text, VoidCallback onPressed, {bool main = false}) {
      children.add(const SizedBox(height: 12));
      children.add(
        main
            ? FilledButton(
                onPressed: _busy ? null : onPressed,
                child: Text(text),
              )
            : OutlinedButton(
                onPressed: _busy ? null : onPressed,
                child: Text(text),
              ),
      );
    }

    // A start over of the account comes first, before any pairing.
    final startedOver = view.startedOverOn;
    if (startedOver != null) {
      final day = DateFormat.yMMMMd(
        Localizations.localeOf(context).toLanguageTag(),
      ).format(startedOver.toLocal());
      children.add(
        Semantics(
          container: true,
          liveRegion: true,
          child: Card(
            key: const ValueKey('sync-keys-started-over'),
            color: theme.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '${l.syncKeysStartedOver(day)} '
                '${syncKeysNotYouWords(l, view.signIn)}',
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          ),
        ),
      );
      children.add(const SizedBox(height: 8));
    }

    // Before the first step: the sync is not on, and it starts here.
    if (view.saysStart) {
      children.add(
        Text(
          view.situation == SyncKeysSituation.needsPairing
              ? l.syncKeysStartsWithPairing
              : l.syncKeysStartsWithCode,
          key: const ValueKey('sync-keys-starts-here'),
          style: theme.textTheme.titleMedium,
        ),
      );
      children.add(const SizedBox(height: 12));
    }

    children.addAll(_restWords(l, actions));
    final rests = actions.runState?.call() == SyncKeysRun.rests;

    switch (view.situation) {
      case SyncKeysSituation.noRootYet:
      case SyncKeysSituation.holdsRoot:
        if (view.needsCode) {
          children.add(
            Text(
              view.owedRoot != null ? l.syncKeysOwed : l.syncKeysNoCode,
              key: const ValueKey('sync-keys-needs-code'),
              style: theme.textTheme.bodyLarge,
            ),
          );
          button(l.syncKeysNewCode, () => _newCode(actions), main: true);
        } else {
          // Resting, the phone does not sync: the words above say so.
          if (!rests) {
            children.add(
              Text(l.syncKeysReady, style: theme.textTheme.bodyLarge),
            );
          }
          button(l.syncKeysNewCode, () => _newCode(actions));
        }
        if (view.situation == SyncKeysSituation.holdsRoot) {
          button(
            l.syncKeysAddPhone,
            () => _push(SyncKeysAddPhoneScreen(actions: actions)),
          );
          button(l.syncKeysCodeSeen, () => _newCode(actions, afterSeen: true));
          button(l.syncKeysRemoveOthers, () async {
            if (!await _agree(
              l.syncKeysRemoveOthers,
              '${l.syncKeysRemoveOthersBody}\n\n${l.syncKeysOlderStays}',
              l.syncKeysRemoveOthersYes,
            )) {
              return;
            }
            if (await _run(actions.removeOtherDevices) && mounted) {
              await _newCode(actions);
            }
          });
        }
      case SyncKeysSituation.needsPairing:
        children.add(
          Text(l.syncNeedsPairing, style: theme.textTheme.bodyLarge),
        );
        button(
          l.syncKeysPairThis,
          () => _push(SyncKeysPairThisScreen(actions: actions)),
          main: true,
        );
        button(
          l.syncKeysEnterCode,
          () => _push(SyncKeysOpenScreen(actions: actions)),
        );
        // Only a phone that holds the root from before a start over.
        final mayTakeBack = startedOver != null && view.holdsOlderRoot;
        if (mayTakeBack) {
          button(l.syncKeysTakeBack, () => _takeBack(actions));
        }
        button(
          l.syncKeysStartOver,
          () => _push(
            SyncKeysStartOverScreen(
              actions: actions,
              holdsOlderRoot: view.holdsOlderRoot,
              onTakeBack: mayTakeBack ? () => _takeBack(actions) : null,
              onEnterCode: () => _push(SyncKeysOpenScreen(actions: actions)),
              onPair: () => _push(SyncKeysPairThisScreen(actions: actions)),
              onStartedOver: () => _newCode(actions),
            ),
          ),
        );
      case SyncKeysSituation.conflict:
        children.add(
          Text(l.syncRootConflict, style: theme.textTheme.bodyLarge),
        );
        button(l.syncKeysSetAside, () async {
          if (!await _agree(
            l.syncKeysSetAside,
            l.syncKeysSetAsideBody,
            l.syncKeysSetAside,
          )) {
            return;
          }
          await _run(actions.setAsideConflict);
        }, main: true);
    }
    children.addAll(_restSwitch(l, actions));
    children.add(const SizedBox(height: 20));
    children.add(Text(syncKeysSignInWords(l, view.signIn)));
    if (_problem != null) {
      children.insert(
        0,
        Semantics(
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _problem!,
              key: const ValueKey('sync-keys-problem'),
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _Plain extends StatelessWidget {
  const _Plain(this.text, {this.retry, this.more = const []});

  final String text;
  final VoidCallback? retry;
  final List<Widget> more;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text, style: Theme.of(context).textTheme.bodyLarge),
          if (retry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: retry, child: Text(l.syncKeysTryAgain)),
          ],
          if (more.isNotEmpty) const SizedBox(height: 20),
          ...more,
        ],
      ),
    );
  }
}

/// The field of a typed recovery code: no suggestions, no learning, paste
/// only, no copy, cut or select-all (also not by the keys of a keyboard).
class SyncKeysCodeField extends StatelessWidget {
  const SyncKeysCodeField({
    super.key,
    required this.controller,
    required this.enabled,
    required this.onSubmitted,
    this.focusNode,
  });

  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onSubmitted;
  final FocusNode? focusNode;

  static const Map<ShortcutActivator, Intent> noCopyKeys = {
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Shortcuts(
      shortcuts: noCopyKeys,
      child: TextField(
        key: const ValueKey('sync-keys-code-field'),
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
        keyboardType: TextInputType.visiblePassword,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(labelText: l.rk1Field),
        autofocus: true,
        contextMenuBuilder: (context, state) =>
            AdaptiveTextSelectionToolbar.buttonItems(
              anchors: state.contextMenuAnchors,
              buttonItems: state.contextMenuButtonItems
                  .where((item) => item.type == ContextMenuButtonType.paste)
                  .toList(),
            ),
        onSubmitted: onSubmitted,
      ),
    );
  }
}

/// L2-125: opens the data on a phone without the root with the recovery
/// code. The root is installed only when the account's claim names it
/// ([SyncRecoveryCodes.open]); what was typed is hidden in the background
/// and cleared when the screen goes.
class SyncKeysOpenScreen extends StatefulWidget {
  const SyncKeysOpenScreen({super.key, required this.actions});

  final SyncKeysActions actions;

  @override
  State<SyncKeysOpenScreen> createState() => _SyncKeysOpenScreenState();
}

class _SyncKeysOpenScreenState extends State<SyncKeysOpenScreen> {
  final TextEditingController _typed = TextEditingController();
  late final AppLifecycleListener _life;
  bool _hidden = false;
  bool _busy = false;
  String? _problem;
  SyncKeysOpened? _opened;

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
    super.dispose();
  }

  Future<void> _openWithCode(AppLocalizations l) async {
    if (_busy) return;
    final input = _typed.text;
    if (HumanCode.parse(HumanCodeKind.recovery, input) == null) {
      setState(
        () => _problem = HumanCode.looksNewer(HumanCodeKind.recovery, input)
            ? l.rk1Newer
            : l.rk1Invalid,
      );
      return;
    }
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final opened = await widget.actions.open(input);
      _typed.clear();
      if (mounted) setState(() => _opened = opened);
    } catch (error) {
      if (mounted) setState(() => _problem = syncKeysProblem(l, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final opened = _opened;
    final children = <Widget>[
      if (opened != null)
        Semantics(
          liveRegion: true,
          child: Text(
            opened == SyncKeysOpened.all
                ? l.syncKeysOpened
                : l.syncKeysOpenedOlder,
            style: theme.textTheme.bodyLarge,
          ),
        )
      else if (_hidden)
        Text(l.rk1Hidden, style: theme.textTheme.bodyLarge)
      else ...[
        Text(l.syncKeysEnterCodeBody, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 16),
        SyncKeysCodeField(
          controller: _typed,
          enabled: !_busy,
          onSubmitted: (_) => _openWithCode(l),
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
          onPressed: _busy ? null : () => _openWithCode(l),
          child: Text(l.syncKeysOpen),
        ),
      ],
    ];
    return SecureWindowScope(
      child: PopScope(
        canPop: !_busy,
        child: Scaffold(
          appBar: AppBar(title: Text(l.syncKeysEnterCode)),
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

/// L2-125: the way out for a person with no other phone and no code. The
/// recovery code is offered first; the loss is said in plain words and has
/// to be agreed to before the button works.
class SyncKeysStartOverScreen extends StatefulWidget {
  const SyncKeysStartOverScreen({
    super.key,
    required this.actions,
    this.holdsOlderRoot = false,
    this.onTakeBack,
    this.onEnterCode,
    this.onPair,
    this.onStartedOver,
  });

  final SyncKeysActions actions;

  /// This phone still opens what was synced under an older root: the loss is
  /// told for what came later only.
  final bool holdsOlderRoot;

  /// Offered before a start over when this phone may take the account back;
  /// the screen closes first.
  final VoidCallback? onTakeBack;

  /// Offered first, before the loss: the recovery code and the pairing. The
  /// screen closes, and the screen that called it opens the step, so that it
  /// shows the new state when the person comes back.
  final VoidCallback? onEnterCode;
  final VoidCallback? onPair;

  /// After the start over: the screen closes and a new code is made.
  final VoidCallback? onStartedOver;

  @override
  State<SyncKeysStartOverScreen> createState() =>
      _SyncKeysStartOverScreenState();
}

class _SyncKeysStartOverScreenState extends State<SyncKeysStartOverScreen> {
  bool _agreed = false;
  bool _busy = false;
  bool _done = false;
  String? _problem;

  Future<void> _startOver(AppLocalizations l) async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await widget.actions.startOver();
      if (mounted) setState(() => _done = true);
    } catch (error) {
      if (mounted) {
        setState(() => _problem = syncKeysStartOverProblem(l, error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Runs [step]; first closes this screen when [leave].
  void _leaveFor(VoidCallback step, {bool leave = true}) {
    if (leave) Navigator.of(context).pop();
    step();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final takeBack = widget.onTakeBack;
    final children = _done
        ? <Widget>[
            Semantics(
              liveRegion: true,
              child: Text(
                l.syncKeysStartedOverDone,
                style: theme.textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              key: const ValueKey('sync-keys-started-over-new-code'),
              onPressed: () {
                final next = widget.onStartedOver;
                Navigator.of(context).pop();
                next?.call();
              },
              child: Text(l.syncKeysNewCode),
            ),
          ]
        : <Widget>[
            Text(l.syncKeysStartOverFirst, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () => _leaveFor(
                      widget.onEnterCode ??
                          () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  SyncKeysOpenScreen(actions: widget.actions),
                            ),
                          ),
                      leave: widget.onEnterCode != null,
                    ),
              child: Text(l.syncKeysEnterCode),
            ),
            if (widget.onPair case final pair?) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _busy ? null : () => _leaveFor(pair),
                child: Text(l.syncKeysPairThis),
              ),
            ],
            if (takeBack != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                key: const ValueKey('sync-keys-start-over-take-back'),
                onPressed: _busy ? null : () => _leaveFor(takeBack),
                child: Text(l.syncKeysTakeBack),
              ),
            ],
            const SizedBox(height: 20),
            Text(
              widget.holdsOlderRoot
                  ? l.syncKeysStartOverOlderBody
                  : l.syncKeysStartOverBody,
              key: const ValueKey('sync-keys-loss'),
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              key: const ValueKey('sync-keys-agree'),
              value: _agreed,
              onChanged: _busy
                  ? null
                  : (v) => setState(() => _agreed = v ?? false),
              title: Text(
                widget.holdsOlderRoot
                    ? l.syncKeysStartOverOlderAgree
                    : l.syncKeysStartOverAgree,
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            if (_problem != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  _problem!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _agreed && !_busy ? () => _startOver(l) : null,
              child: Text(l.syncKeysStartOver),
            ),
          ];
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(l.syncKeysStartOver)),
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
    );
  }
}
