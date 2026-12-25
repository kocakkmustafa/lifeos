import 'dart:async';

import 'package:flutter/material.dart';

import 'package:lifeos/core/sync/sync_pairing.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_actions.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// How often a pairing screen asks the server for the next step.
const Duration kSyncKeysPairingPoll = Duration(seconds: 3);

/// The eight digits of a pairing code read out one by one.
String _spoken(String code) => code.replaceAll(' ', '').split('').join(' ');

Widget _codeBox(BuildContext context, String code) {
  final theme = Theme.of(context);
  return Semantics(
    label: _spoken(code),
    excludeSemantics: true,
    child: Container(
      key: const ValueKey('pairing-code'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        code,
        textAlign: TextAlign.center,
        style: theme.textTheme.headlineSmall?.copyWith(
          fontFamily: 'monospace',
          letterSpacing: 2,
        ),
      ),
    ),
  );
}

Widget _page(
  BuildContext context,
  String title,
  List<Widget> children, {
  bool canPop = true,
}) => PopScope(
  canPop: canPop,
  child: Scaffold(
    appBar: AppBar(title: Text(title)),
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

Widget _problemText(BuildContext context, String text) => Semantics(
  liveRegion: true,
  child: Text(
    text,
    key: const ValueKey('pairing-problem'),
    style: TextStyle(color: Theme.of(context).colorScheme.error),
  ),
);

/// L2-125: the new phone asks to be approved by a phone that already syncs.
/// It shows the code once both phones know each other's key; the root comes
/// only after the person said yes on the other phone.
class SyncKeysPairThisScreen extends StatefulWidget {
  const SyncKeysPairThisScreen({
    super.key,
    required this.actions,
    this.poll = kSyncKeysPairingPoll,
  });

  final SyncKeysActions actions;
  final Duration poll;

  @override
  State<SyncKeysPairThisScreen> createState() => _SyncKeysPairThisScreenState();
}

class _SyncKeysPairThisScreenState extends State<SyncKeysPairThisScreen> {
  PairingRequest? _request;
  PairingProgress _progress = PairingProgress.waiting;
  Object? _error;
  Timer? _timer;
  bool _stepping = false;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    _timer?.cancel();
    setState(() {
      _error = null;
      _request = null;
      _progress = PairingProgress.waiting;
    });
    try {
      final request = await widget.actions.request();
      if (!mounted) return;
      setState(() => _request = request);
      _timer = Timer.periodic(widget.poll, (_) => _step());
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  Future<void> _step() async {
    final request = _request;
    if (request == null || _stepping || !mounted) return;
    _stepping = true;
    try {
      final progress = await widget.actions.complete(request);
      if (!mounted) return;
      if (progress == PairingProgress.paired) _timer?.cancel();
      setState(() => _progress = progress);
    } catch (error) {
      _timer?.cancel();
      if (mounted) setState(() => _error = error);
    } finally {
      _stepping = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final code = _request?.comparisonCode;
    final children = <Widget>[];
    if (_error != null) {
      children
        ..add(_problemText(context, syncKeysProblem(l, _error!)))
        ..add(const SizedBox(height: 16))
        ..add(FilledButton(onPressed: _start, child: Text(l.syncKeysTryAgain)));
    } else if (_progress == PairingProgress.paired) {
      children.add(
        Semantics(
          liveRegion: true,
          child: Text(l.syncKeysPaired, style: theme.textTheme.bodyLarge),
        ),
      );
    } else if (_progress == PairingProgress.compare && code != null) {
      children
        ..add(Text(l.syncKeysPairCompare, style: theme.textTheme.bodyLarge))
        ..add(const SizedBox(height: 16))
        ..add(_codeBox(context, code));
    } else {
      children
        ..add(Text(l.syncKeysPairWaiting, style: theme.textTheme.bodyLarge))
        ..add(const SizedBox(height: 16))
        ..add(const Center(child: CircularProgressIndicator()));
    }
    return _page(context, l.syncKeysPairThis, children);
  }
}

/// L2-125: a phone that holds the root answers the request of a new phone,
/// shows the same code, and sends the root only after the person said that
/// both codes are the same.
class SyncKeysAddPhoneScreen extends StatefulWidget {
  const SyncKeysAddPhoneScreen({
    super.key,
    required this.actions,
    this.poll = kSyncKeysPairingPoll,
  });

  final SyncKeysActions actions;
  final Duration poll;

  @override
  State<SyncKeysAddPhoneScreen> createState() => _SyncKeysAddPhoneScreenState();
}

class _SyncKeysAddPhoneScreenState extends State<SyncKeysAddPhoneScreen> {
  List<PairingSessionRow>? _asking;
  PairingOffer? _offer;
  bool _codeShown = false;
  bool _busy = false;
  bool _added = false;
  bool _declined = false;
  Object? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    unawaited(_list());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _list() async {
    _timer?.cancel();
    setState(() {
      _error = null;
      _offer = null;
      _codeShown = false;
      _declined = false;
      _asking = null;
    });
    try {
      final rows = await widget.actions.openRequests();
      if (mounted) setState(() => _asking = rows);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  Future<void> _answer(PairingSessionRow row) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final offer = await widget.actions.answer(row.id);
      if (!mounted) return;
      setState(() => _offer = offer);
      _timer = Timer.periodic(widget.poll, (_) => _look());
      await _look();
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _look() async {
    final offer = _offer;
    if (offer == null || _codeShown || !mounted) return;
    try {
      if (await widget.actions.lookAt(offer)) {
        _timer?.cancel();
        if (mounted) setState(() => _codeShown = true);
      }
    } catch (error) {
      _timer?.cancel();
      if (mounted) setState(() => _error = error);
    }
  }

  Future<void> _approve(PairingOffer offer) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.actions.approve(offer, offer.comparisonCode!);
      if (mounted) setState(() => _added = true);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final children = <Widget>[];
    final offer = _offer;
    final asking = _asking;
    if (_error != null) {
      children
        ..add(_problemText(context, syncKeysProblem(l, _error!)))
        ..add(const SizedBox(height: 16))
        ..add(FilledButton(onPressed: _list, child: Text(l.syncKeysTryAgain)));
    } else if (_added) {
      children.add(
        Semantics(
          liveRegion: true,
          child: Text(l.syncKeysAdded, style: theme.textTheme.bodyLarge),
        ),
      );
    } else if (_declined) {
      children.add(
        Semantics(
          liveRegion: true,
          child: Text(
            l.pairingRefusedNotConfirmed,
            style: theme.textTheme.bodyLarge,
          ),
        ),
      );
    } else if (offer != null && _codeShown) {
      children
        ..add(
          Semantics(
            header: true,
            child: Text(
              l.pairingCompareTitle,
              style: theme.textTheme.titleLarge,
            ),
          ),
        )
        ..add(const SizedBox(height: 12))
        ..add(
          // Read out with the code digit by digit, not as one number.
          Semantics(
            label: l.pairingCompareBody(
              offer.requesterDeviceId,
              _spoken(offer.comparisonCode!),
            ),
            excludeSemantics: true,
            child: Text(
              l.pairingCompareBody(
                offer.requesterDeviceId,
                offer.comparisonCode!,
              ),
              style: theme.textTheme.bodyLarge,
            ),
          ),
        )
        ..add(const SizedBox(height: 16))
        ..add(_codeBox(context, offer.comparisonCode!))
        ..add(const SizedBox(height: 24))
        ..add(
          FilledButton(
            onPressed: _busy ? null : () => _approve(offer),
            child: Text(l.syncKeysSameCode),
          ),
        )
        ..add(const SizedBox(height: 12))
        ..add(
          OutlinedButton(
            onPressed: _busy ? null : () => setState(() => _declined = true),
            child: Text(l.syncKeysNotSame),
          ),
        );
    } else if (offer != null) {
      children
        ..add(Text(l.syncKeysAddWaiting, style: theme.textTheme.bodyLarge))
        ..add(const SizedBox(height: 16))
        ..add(const Center(child: CircularProgressIndicator()));
    } else if (asking == null) {
      children.add(const Center(child: CircularProgressIndicator()));
    } else if (asking.isEmpty) {
      children
        ..add(Text(l.syncKeysAddNone, style: theme.textTheme.bodyLarge))
        ..add(const SizedBox(height: 16))
        ..add(
          OutlinedButton(onPressed: _list, child: Text(l.syncKeysLookAgain)),
        );
    } else {
      children.add(Text(l.syncKeysAddWho, style: theme.textTheme.bodyLarge));
      for (final row in asking) {
        children.add(
          ListTile(
            key: ValueKey('pairing-asking-${row.id}'),
            title: Text(row.requesterDeviceId),
            trailing: const Icon(Icons.chevron_right),
            onTap: _busy ? null : () => _answer(row),
          ),
        );
      }
    }
    return _page(context, l.syncKeysAddPhone, children, canPop: !_busy);
  }
}
