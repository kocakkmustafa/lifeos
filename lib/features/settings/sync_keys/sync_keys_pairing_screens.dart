import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:lifeos/core/services/secure_window.dart';
import 'package:lifeos/core/sync/sync_pairing.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_actions.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// How often a pairing screen asks the server for the next step.
const Duration kSyncKeysPairingPoll = Duration(seconds: 3);

/// How many failed polls in a row are retried quietly before the person is
/// told: a short loss of the network does not end a pairing.
const int kSyncKeysPairingQuietRetries = 3;

/// A poll that failed on the way to the server (no network, no answer in
/// time): worth another try. Every other failure is told at once.
bool _mayRetry(Object error) =>
    error is SocketException ||
    error is TimeoutException ||
    error is HttpException ||
    error is http.ClientException;

/// The eight digits of a pairing code read out one by one.
String _spoken(String code) => code.replaceAll(' ', '').split('').join(' ');

/// The code in a box, read out digit by digit ([read]), or not at all when
/// the words around it already read it.
Widget _codeBox(BuildContext context, String code, {bool read = true}) {
  final theme = Theme.of(context);
  return Semantics(
    label: read ? _spoken(code) : null,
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
          fontFeatures: const [FontFeature.tabularFigures()],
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
}) => SecureWindowScope(
  child: PopScope(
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
  int _failedPolls = 0;

  /// Counts the requests of this screen: an answer to an earlier one, still
  /// on its way when the person started again, is dropped.
  int _generation = 0;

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
    final generation = ++_generation;
    _timer?.cancel();
    _timer = null;
    setState(() {
      _error = null;
      _request = null;
      _progress = PairingProgress.waiting;
      _failedPolls = 0;
    });
    try {
      final request = await widget.actions.request();
      if (!mounted || generation != _generation) return;
      setState(() => _request = request);
      _timer?.cancel();
      _timer = Timer.periodic(widget.poll, (_) => _step());
    } catch (error) {
      if (mounted && generation == _generation) {
        setState(() => _error = error);
      }
    }
  }

  Future<void> _step() async {
    final request = _request;
    if (request == null || _stepping || !mounted) return;
    final generation = _generation;
    _stepping = true;
    try {
      final progress = await widget.actions.complete(request);
      if (!mounted) return;
      if (generation != _generation) {
        // An earlier request was paired after all: that is the result.
        if (progress == PairingProgress.paired) {
          ++_generation;
          _timer?.cancel();
          setState(() {
            _error = null;
            _progress = PairingProgress.paired;
          });
        }
        return;
      }
      _failedPolls = 0;
      if (progress == PairingProgress.paired) _timer?.cancel();
      setState(() => _progress = progress);
    } catch (error) {
      if (!mounted || generation != _generation) return;
      if (_mayRetry(error) && ++_failedPolls <= kSyncKeysPairingQuietRetries) {
        return;
      }
      _timer?.cancel();
      setState(() => _error = error);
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
        ..add(
          // Read out once, with the words before it, when it comes.
          Semantics(
            container: true,
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.syncKeysPairCompare, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 16),
                _codeBox(context, code),
              ],
            ),
          ),
        )
        ..add(const SizedBox(height: 24))
        ..add(Text(l.syncKeysPairDiffer, style: theme.textTheme.bodyMedium))
        ..add(const SizedBox(height: 8))
        ..add(
          OutlinedButton(
            key: const ValueKey('pairing-start-again'),
            onPressed: _start,
            child: Text(l.syncKeysStartAgain),
          ),
        );
    } else {
      children
        ..add(Text(l.syncKeysPairWaiting, style: theme.textTheme.bodyLarge))
        ..add(const SizedBox(height: 16))
        ..add(
          Center(child: CircularProgressIndicator(semanticsLabel: l.loading)),
        );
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
  int _failedPolls = 0;
  bool _looking = false;

  /// Counts the lists of this screen: a look at an earlier answer, still on
  /// its way when the person looked again, is dropped.
  int _generation = 0;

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
    final generation = ++_generation;
    _timer?.cancel();
    _timer = null;
    setState(() {
      _error = null;
      _offer = null;
      _codeShown = false;
      _declined = false;
      _asking = null;
      _failedPolls = 0;
    });
    try {
      final rows = await widget.actions.openRequests();
      if (mounted && generation == _generation) {
        setState(() => _asking = rows);
      }
    } catch (error) {
      if (mounted && generation == _generation) {
        setState(() => _error = error);
      }
    }
  }

  Future<void> _answer(PairingSessionRow row) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final generation = _generation;
    try {
      final offer = await widget.actions.answer(row.id);
      if (!mounted || generation != _generation) return;
      setState(() => _offer = offer);
      _timer?.cancel();
      _timer = Timer.periodic(widget.poll, (_) => _look());
      await _look();
    } catch (error) {
      if (mounted && generation == _generation) {
        setState(() => _error = error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _look() async {
    final offer = _offer;
    if (offer == null || _codeShown || _looking || !mounted) return;
    _looking = true;
    try {
      final shown = await widget.actions.lookAt(offer);
      if (!mounted || !identical(offer, _offer)) return;
      _failedPolls = 0;
      if (shown) {
        _timer?.cancel();
        setState(() => _codeShown = true);
      }
    } catch (error) {
      if (!mounted || !identical(offer, _offer)) return;
      if (_mayRetry(error) && ++_failedPolls <= kSyncKeysPairingQuietRetries) {
        return;
      }
      _timer?.cancel();
      setState(() => _error = error);
    } finally {
      _looking = false;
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
      children
        ..add(
          Semantics(
            liveRegion: true,
            child: Text(
              '${l.pairingRefusedNotConfirmed} ${l.syncKeysNotSameNext}',
              style: theme.textTheme.bodyLarge,
            ),
          ),
        )
        ..add(const SizedBox(height: 16))
        ..add(
          OutlinedButton(
            key: const ValueKey('pairing-look-again'),
            onPressed: _list,
            child: Text(l.syncKeysLookAgain),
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
          // Read out with the code digit by digit, not as one number, once
          // when it comes.
          Semantics(
            container: true,
            liveRegion: true,
            label: l.syncKeysCompareBody(
              _spoken(offer.comparisonCode!),
              offer.requesterDeviceId,
            ),
            excludeSemantics: true,
            child: Text(
              l.syncKeysCompareBody(
                offer.comparisonCode!,
                offer.requesterDeviceId,
              ),
              style: theme.textTheme.bodyLarge,
            ),
          ),
        )
        ..add(const SizedBox(height: 16))
        ..add(_codeBox(context, offer.comparisonCode!, read: false))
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
            onPressed: _busy
                ? null
                : () {
                    setState(() => _declined = true);
                    _approve(offer);
                  },
            child: Text(l.syncKeysNotSame),
          ),
        );
    } else if (offer != null) {
      children
        ..add(Text(l.syncKeysAddWaiting, style: theme.textTheme.bodyLarge))
        ..add(const SizedBox(height: 16))
        ..add(
          Center(child: CircularProgressIndicator(semanticsLabel: l.loading)),
        );
    } else if (asking == null) {
      children.add(
        Center(child: CircularProgressIndicator(semanticsLabel: l.loading)),
      );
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
