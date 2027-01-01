/// L2-152, L2-153 — the screen where a person connects the phone's health
/// source to the strip and sees its first result. Reached from the health
/// card's connect button while the strip's switch is on (the card keeps its
/// old way while it is off). Connect asks the platform's own sheet, reads
/// the last days once and shows the counts; only "yes" saves; one undo takes
/// the saved records back. A refused or failed read shows its state: the
/// chat stays open and writes what the person says.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/application/sources/health_source_connect.dart';
import 'package:lifeos/data/sources/health_connect_adapter.dart'
    show kHealthConnectSourceId;
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/features/sources/integrations/health_settings.dart';
import 'package:lifeos/features/sources/source_status_view.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// The name the person knows for a health source.
String healthSourceName(AppLocalizations l10n, SourceId id) =>
    id == kHealthConnectSourceId
    ? l10n.healthSourceAndroid
    : l10n.healthSourceApple;

enum _Stage { intro, busy, result, saved, undone, failed }

class HealthSourceConnectScreen extends StatefulWidget {
  const HealthSourceConnectScreen({
    super.key,
    required this.connector,
    required this.sourceId,
    this.openSettings,
  });

  final HealthSourceConnect connector;
  final SourceId sourceId;

  /// Opens the settings where health access is given; tests give their own.
  final Future<bool> Function()? openSettings;

  @override
  State<HealthSourceConnectScreen> createState() =>
      _HealthSourceConnectScreenState();
}

class _HealthSourceConnectScreenState extends State<HealthSourceConnectScreen> {
  _Stage _stage = _Stage.busy;
  SourceStatus? _status;
  HealthReadChoice? _choice;
  Set<String> _types = const {};
  int _days = kHealthConnectDays;

  /// The running read's flag; a cancel, a close or a new read sets it.
  SourceCancelFlag? _flag;

  /// Bumped by a cancel: a late answer of the read it left is dropped.
  int _gen = 0;
  HealthConnectRead? _read;
  HealthConnectSaved? _saved;
  int _undone = 0;
  bool _working = false;

  /// The status or the store could not be read: said, with a retry.
  bool _loadFailed = false;

  /// This screen's own read was cancelled (by the person or by another
  /// account): said at once, not only when the row is read again.
  bool _cancelledNow = false;

  /// A pause, read now or forget could not be written: said on the intro,
  /// where the row can be tapped again (no read starts by itself).
  bool _choiceFailed = false;

  SourceBlock? get _blockedNow => _choice?.blocked;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    // Closing the screen cancels a running read: nothing of it is saved.
    _flag?.cancelled = true;
    super.dispose();
  }

  Future<void> _load() async {
    SourceStatus? st;
    HealthReadChoice? c;
    var failed = false;
    try {
      st = await widget.connector.status(widget.sourceId);
      c = await widget.connector.choice(widget.sourceId);
    } on Object {
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _loadFailed = failed;
      _status = st;
      _choice = c;
      _types = {...?c?.types};
      _days = c?.days ?? kHealthConnectDays;
      _read = null;
      _stage = _Stage.intro;
    });
  }

  Future<void> _connect() async {
    // A second tap while a read runs starts no second read.
    if (_stage == _Stage.busy) return;
    _cancelledNow = false;
    final flag = SourceCancelFlag();
    final gen = ++_gen;
    setState(() {
      _flag = flag;
      _stage = _Stage.busy;
    });
    try {
      final r = await widget.connector.connect(
        widget.sourceId,
        types: _types,
        days: _days,
        cancel: flag,
      );
      if (!mounted || gen != _gen) return;
      if (r.blocked != null) {
        // Closed since the screen was opened: the intro says why.
        _flag = null;
        await _load();
        return;
      }
      if (r.paused || r.cancelled) {
        // The row and the choice are read again: after another account took
        // over, what is shown and what Pause or Forget acts on are the same.
        _flag = null;
        await _load();
        if (mounted && r.cancelled) setState(() => _cancelledNow = true);
        return;
      }
      setState(() {
        _flag = null;
        _status = r.batch.status;
        _read = r;
        _stage = _Stage.result;
      });
    } on Object {
      if (!mounted || gen != _gen) return;
      setState(() {
        _flag = null;
        _stage = _Stage.failed;
      });
    }
  }

  /// Opens another page of the app and looks again when the person is back.
  Future<void> _goAndLook(String location) async {
    await context.push(location);
    if (mounted) await _load();
  }

  Future<void> _getStore() async {
    try {
      await widget.connector.getStore(widget.sourceId);
    } on Object {
      // The sentence and the retry stay on the screen.
    }
  }

  /// What stands before the platform's sheet, each with its own way on.
  List<Widget> _blockedView(
    BuildContext context,
    AppLocalizations l10n,
    String name,
    SourceBlock block,
  ) => [
    _text(context, switch (block) {
      SourceBlock.signIn => l10n.healthNeedsSignIn,
      SourceBlock.consent => l10n.healthNeedsPermission(name),
      SourceBlock.notHere => l10n.healthStoreNotHere(name),
      SourceBlock.needsUpdate => l10n.healthStoreNeedsUpdate(name),
    }, key: ValueKey('health-blocked-${block.name}')),
    if (block == SourceBlock.signIn)
      LifeButton.accent(
        key: const ValueKey('health-sign-in'),
        label: l10n.authSignIn,
        onPressed: () => _goAndLook('/auth'),
      ),
    if (block == SourceBlock.consent)
      LifeButton.accent(
        key: const ValueKey('health-open-permissions'),
        label: l10n.consentCardOpen,
        onPressed: () => _goAndLook('$consentCenterPath?missing=health'),
      ),
    if (block == SourceBlock.needsUpdate) ...[
      LifeButton.accent(
        key: const ValueKey('health-get-store'),
        label: l10n.healthStoreGet,
        onPressed: _getStore,
      ),
      LifeButton.ghost(
        key: const ValueKey('health-blocked-retry'),
        label: l10n.retry,
        onPressed: _load,
      ),
    ],
  ];

  /// The person's cancel while the read runs: the late answer is dropped
  /// and nothing of it can be saved.
  Future<void> _cancel() async {
    _flag?.cancelled = true;
    _gen++;
    _flag = null;
    await _load();
    if (mounted) setState(() => _cancelledNow = true);
  }

  Future<void> _onChoice(SourceId id, SourceChoice choice) async {
    if (_working) return;
    if (choice == SourceChoice.forget && !await _confirmForget()) return;
    if (!mounted) return;
    setState(() {
      _working = true;
      _cancelledNow = false;
      _choiceFailed = false;
    });
    try {
      await widget.connector.choose(id, choice);
    } on Object {
      if (mounted) {
        setState(() {
          _working = false;
          _choiceFailed = true;
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() => _working = false);
    // What was read but not saved goes with every choice; read now goes on,
    // only with at least one type chosen.
    await _load();
    if (choice == SourceChoice.readNow && mounted && _types.isNotEmpty) {
      await _connect();
    }
  }

  Future<bool> _confirmForget() async {
    final l10n = AppLocalizations.of(context)!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        // Large text on a small screen: the three lines scroll, none is cut.
        scrollable: true,
        title: Text(l10n.healthForgetTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.healthForgetStays),
            const SizedBox(height: 8),
            Text(l10n.healthForgetGoes),
            const SizedBox(height: 8),
            Text(l10n.healthForgetSystem),
          ],
        ),
        actions: [
          TextButton(
            key: const ValueKey('health-forget-no'),
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const ValueKey('health-forget-yes'),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(l10n.srcForget),
          ),
        ],
      ),
    );
    return yes ?? false;
  }

  Future<void> _save() async {
    final r = _read;
    if (r == null || _working) return;
    setState(() => _working = true);
    try {
      final s = await widget.connector.save(r);
      if (!mounted) return;
      setState(() {
        _saved = s;
        _stage = _Stage.saved;
      });
    } on Object {
      if (!mounted) return;
      setState(() => _stage = _Stage.failed);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _undo() async {
    final s = _saved;
    if (s == null || _working) return;
    setState(() => _working = true);
    try {
      final n = await widget.connector.undo(s);
      if (!mounted) return;
      setState(() {
        _undone = n;
        _stage = _Stage.undone;
      });
    } on Object {
      if (!mounted) return;
      setState(() => _stage = _Stage.failed);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = healthSourceName(l10n, widget.sourceId);
    return LifeScreenScaffold(
      title: name,
      showBack: true,
      child: _stage == _Stage.busy
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    color: LifePalette.of(context).accent,
                  ),
                  if (_flag != null) ...[
                    const SizedBox(height: LifeTokens.space3),
                    LifeButton.ghost(
                      key: const ValueKey('health-cancel'),
                      label: l10n.cancel,
                      onPressed: _cancel,
                    ),
                  ],
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: switch (_stage) {
                _Stage.intro => _intro(context, l10n, name),
                _Stage.result => _result(context, l10n),
                _Stage.saved => _savedView(context, l10n),
                _Stage.undone => _undoneView(context, l10n),
                _Stage.failed => _failedView(context, l10n),
                _Stage.busy => const [],
              },
            ),
    );
  }

  Widget _text(BuildContext context, String s, {Key? key}) => Padding(
    padding: const EdgeInsets.only(bottom: LifeTokens.space3),
    child: Text(s, key: key, style: LifeType.body(context)),
  );

  Widget _statusRow(String name) => Padding(
    padding: const EdgeInsets.only(bottom: LifeTokens.space3),
    child: SourceStatusView(
      rows: [_status!],
      nameOf: (_) => name,
      onChoice: _working ? null : _onChoice,
    ),
  );

  List<Widget> _intro(
    BuildContext context,
    AppLocalizations l10n,
    String name,
  ) => [
    _text(context, l10n.healthConnectTitle),
    _text(context, l10n.healthConnectBody(name)),
    // A row that never read says nothing the reason below does not say better.
    if (_status != null && (_blockedNow == null || _status!.lastReadAt != null))
      _statusRow(name),
    if (_choiceFailed)
      _text(
        context,
        l10n.srcStateError,
        key: const ValueKey('health-choice-failed'),
      ),
    if (_status?.choice == SourceChoice.pause)
      _text(
        context,
        l10n.healthPausedNote,
        key: const ValueKey('health-paused'),
      )
    else if (_blockedNow case final block?)
      ..._blockedView(context, l10n, name, block)
    else ...[
      if (_cancelledNow || _status?.state == SourceState.cancelled)
        _text(
          context,
          l10n.healthReadCancelled,
          key: const ValueKey('health-cancelled'),
        ),
      if (_loadFailed) ...[
        _text(
          context,
          l10n.srcStateError,
          key: const ValueKey('health-load-failed'),
        ),
        LifeButton.ghost(
          key: const ValueKey('health-load-retry'),
          label: l10n.retry,
          onPressed: _load,
        ),
      ] else if (_choice != null && _choice!.offered.isEmpty)
        _text(
          context,
          l10n.healthReadNoneHere,
          key: const ValueKey('health-none-here'),
        ),
      ..._chooser(context, l10n),
      LifeButton.accent(
        key: const ValueKey('health-connect-go'),
        label: _status == null ? l10n.healthConnectCta : l10n.srcReadNow,
        onPressed: _types.isEmpty ? null : _connect,
      ),
    ],
  ];

  List<Widget> _result(BuildContext context, AppLocalizations l10n) {
    final r = _read!;
    final name = healthSourceName(l10n, widget.sourceId);
    return [
      // Its "could not read" would contradict the reason below.
      if (!r.sheetFailed) _statusRow(name),
      if (r.refused) ...[
        _text(
          context,
          l10n.healthConnectDenied,
          key: const ValueKey('health-connect-refused'),
        ),
        LifeButton.ghost(
          key: const ValueKey('health-open-settings'),
          label: l10n.brainZReportMicOpenSettings,
          icon: Icons.settings_outlined,
          onPressed: () {
            final open = widget.openSettings ?? openHealthSettings;
            unawaited(open().catchError((_) => false));
          },
        ),
      ] else if (r.failed) ...[
        _text(
          context,
          r.sheetFailed ? l10n.healthSheetFailed(name) : l10n.srcStateError,
          key: ValueKey(
            r.sheetFailed ? 'health-sheet-failed' : 'health-connect-failed',
          ),
        ),
        LifeButton.ghost(
          key: const ValueKey('health-retry'),
          label: l10n.retry,
          onPressed: _connect,
        ),
      ] else ...[
        _text(context, l10n.srcImportPreviewNote),
        _text(
          context,
          l10n.srcImportToAdd(r.toAdd),
          key: const ValueKey('health-count-add'),
        ),
        _text(
          context,
          l10n.srcImportKnown(r.alreadyThere),
          key: const ValueKey('health-count-known'),
        ),
        if (r.refusedCount > 0) ...[
          _text(
            context,
            l10n.srcImportRefused(r.refusedCount),
            key: const ValueKey('health-count-refused'),
          ),
          for (final e in r.refusedByReason.entries)
            _text(
              context,
              '${e.value} · ${e.key == kHealthRejectNoTarget ? l10n.srcImportReasonNoTarget : l10n.srcImportReasonOther}',
              key: ValueKey('health-reason-${e.key}'),
            ),
        ],
        if (r.toAdd == 0)
          _text(context, l10n.srcImportNothingNew)
        else
          LifeButton.accent(
            key: const ValueKey('health-save'),
            label: l10n.srcImportSave(r.toAdd),
            onPressed: _working ? null : _save,
          ),
      ],
      const SizedBox(height: LifeTokens.space2),
      LifeButton.ghost(
        key: const ValueKey('health-close'),
        label: l10n.close,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ];
  }

  List<Widget> _savedView(BuildContext context, AppLocalizations l10n) {
    final s = _saved!;
    return [
      if (s.otherOwner)
        _text(context, l10n.srcImportOtherOwner)
      else ...[
        _text(
          context,
          l10n.srcImportSaved(s.saved),
          key: const ValueKey('health-saved'),
        ),
        if (s.saved > 0)
          LifeButton.ghost(
            key: const ValueKey('health-undo'),
            label: l10n.srcImportUndo,
            onPressed: _working ? null : _undo,
          ),
      ],
      const SizedBox(height: LifeTokens.space2),
      LifeButton.accent(
        key: const ValueKey('health-close'),
        label: l10n.close,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ];
  }

  List<Widget> _undoneView(BuildContext context, AppLocalizations l10n) => [
    _text(
      context,
      l10n.srcImportUndone(_undone),
      key: const ValueKey('health-undone'),
    ),
    LifeButton.accent(
      key: const ValueKey('health-close'),
      label: l10n.close,
      onPressed: () => Navigator.of(context).pop(),
    ),
  ];

  List<Widget> _failedView(BuildContext context, AppLocalizations l10n) => [
    _text(context, l10n.srcStateError, key: const ValueKey('health-failed')),
    LifeButton.ghost(
      key: const ValueKey('health-retry'),
      label: l10n.retry,
      onPressed: _connect,
    ),
    LifeButton.accent(
      key: const ValueKey('health-close'),
      label: l10n.close,
      onPressed: () => Navigator.of(context).pop(),
    ),
  ];

  /// The types this phone's store can give and the period, preset to the
  /// smallest useful choice; what will be read is said in words.
  List<Widget> _chooser(BuildContext context, AppLocalizations l10n) {
    final offered = _choice?.offered ?? const <String>[];
    if (offered.isEmpty) return const [];
    final what = [
      for (final t in offered)
        if (_types.contains(t)) healthTypeName(l10n, t),
    ].join(', ');
    return [
      _text(context, l10n.healthReadTypes),
      for (final t in offered)
        // Its own layer: the scaffold's coloured box would hide the tile's ink.
        Material(
          type: MaterialType.transparency,
          child: CheckboxListTile(
            key: ValueKey('health-type-$t'),
            contentPadding: EdgeInsets.zero,
            value: _types.contains(t),
            title: Text(healthTypeName(l10n, t)),
            onChanged: (on) => setState(
              () => _types = on == true
                  ? {..._types, t}
                  : ({..._types}..remove(t)),
            ),
          ),
        ),
      Wrap(
        spacing: 8,
        children: [
          for (final d in kHealthPeriods)
            ChoiceChip(
              key: ValueKey('health-days-$d'),
              label: Text(l10n.healthReadPeriod(d)),
              selected: _days == d,
              onSelected: (_) => setState(() => _days = d),
            ),
        ],
      ),
      const SizedBox(height: LifeTokens.space2),
      _text(
        context,
        _types.isEmpty
            ? l10n.healthReadNothing
            : l10n.healthReadSummary(what, l10n.healthReadPeriod(_days)),
        key: const ValueKey('health-read-summary'),
      ),
    ];
  }
}

/// The name the person knows for a health type.
String healthTypeName(AppLocalizations l10n, String type) => switch (type) {
  'sleep' => l10n.healthTypeSleep,
  'workout' => l10n.healthTypeWorkout,
  'steps' => l10n.healthTypeSteps,
  _ => type,
};
