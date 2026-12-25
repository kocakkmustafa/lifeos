/// L2-152, L2-153 — the screen where a person connects the phone's health
/// source to the strip and sees its first result. Reached from the health
/// card's connect button while the strip's switch is on (the card keeps its
/// old way while it is off). Connect asks the platform's own sheet, reads
/// the last days once and shows the counts; only "yes" saves; one undo takes
/// the saved records back. A refused or failed read shows its state: the
/// chat stays open and writes what the person says.
library;

import 'package:flutter/material.dart';
import 'package:lifeos/application/sources/health_source_connect.dart';
import 'package:lifeos/data/sources/health_connect_adapter.dart'
    show kHealthConnectSourceId;
import 'package:lifeos/domain/sources/source_types.dart';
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
  });

  final HealthSourceConnect connector;
  final SourceId sourceId;

  @override
  State<HealthSourceConnectScreen> createState() =>
      _HealthSourceConnectScreenState();
}

class _HealthSourceConnectScreenState extends State<HealthSourceConnectScreen> {
  _Stage _stage = _Stage.busy;
  SourceStatus? _status;
  HealthConnectRead? _read;
  HealthConnectSaved? _saved;
  int _undone = 0;
  bool _working = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    SourceStatus? st;
    try {
      st = await widget.connector.status(widget.sourceId);
    } on Object {
      st = null;
    }
    if (!mounted) return;
    setState(() {
      _status = st;
      _stage = _Stage.intro;
    });
  }

  Future<void> _connect() async {
    setState(() => _stage = _Stage.busy);
    try {
      final r = await widget.connector.connect(widget.sourceId);
      if (!mounted) return;
      setState(() {
        _read = r;
        _status = r.batch.status;
        _stage = _Stage.result;
      });
    } on Object {
      if (!mounted) return;
      setState(() => _stage = _Stage.failed);
    }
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
              child: CircularProgressIndicator(
                color: LifePalette.of(context).accent,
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
    child: SourceStatusView(rows: [_status!], nameOf: (_) => name),
  );

  List<Widget> _intro(
    BuildContext context,
    AppLocalizations l10n,
    String name,
  ) => [
    _text(context, l10n.healthConnectTitle),
    _text(context, l10n.healthConnectBody(name)),
    if (_status != null) _statusRow(name),
    LifeButton.accent(
      key: const ValueKey('health-connect-go'),
      label: _status == null ? l10n.healthConnectCta : l10n.srcReadNow,
      onPressed: _connect,
    ),
  ];

  List<Widget> _result(BuildContext context, AppLocalizations l10n) {
    final r = _read!;
    final name = healthSourceName(l10n, widget.sourceId);
    return [
      _statusRow(name),
      if (r.refused)
        _text(
          context,
          l10n.healthConnectDenied,
          key: const ValueKey('health-connect-refused'),
        )
      else if (r.failed)
        _text(
          context,
          l10n.srcStateError,
          key: const ValueKey('health-connect-failed'),
        )
      else ...[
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
}
