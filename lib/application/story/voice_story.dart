/// L2-064 — voice start, stop and back to text for a story.
///
/// The person starts the microphone, stops it, and the words go back into
/// the text box, where they read and send them like typed text: voice never
/// writes a record by itself. The owner is taken at the start; refused
/// permission, a lost network, a cancel and a result that comes late add
/// nothing, above all not to an account that signed in meanwhile.
library;

import 'dart:async';

/// The microphone and the recognizer (the app binds the platform one).
abstract interface class VoiceRecorder {
  /// Asks for the microphone and starts listening in [localeId]. False when
  /// permission is refused or recognition is not available.
  Future<bool> start(String localeId);

  /// Stops and gives the words heard; throws when the recognizer failed
  /// (a lost network for a server recognizer).
  Future<String> stop();

  /// Stops without words.
  Future<void> cancel();
}

enum VoiceState { idle, starting, listening, stopping }

/// How a start ended.
enum VoiceStart { listening, refused, ownerChanged, cancelled, ignored }

/// How a voice turn ended.
enum VoiceEnd {
  /// Words to put into the text box ([VoiceResult.text]).
  text,

  /// Stopped, nothing heard.
  empty,

  /// Microphone refused or recognition not available.
  refused,

  /// The recognizer failed (for example a lost network).
  failed,

  /// The result did not come within the wait.
  late,

  /// Another owner signed in between the start and the result.
  ownerChanged,

  /// Cancelled, or a newer turn replaced this one.
  cancelled,

  /// A call that does not fit the state (stop while idle, start twice).
  ignored,
}

class VoiceResult {
  const VoiceResult(this.end, {this.text, this.ownerRef});
  final VoiceEnd end;

  /// The words heard, trimmed; set only for [VoiceEnd.text].
  final String? text;

  /// The owner the words belong to (taken at the start).
  final String? ownerRef;

  @override
  String toString() => 'VoiceResult(${end.name})';
}

/// One voice turn at a time. [activeOwner] is read at the start and again
/// when the result comes; [timer] is the clock (tests give a fake one).
class VoiceStory {
  VoiceStory({
    required this.recorder,
    required this._activeOwner,
    Timer Function(Duration, void Function())? timer,
    this.resultWait = const Duration(seconds: 15),
  }) : _timer = timer ?? Timer.new;

  final VoiceRecorder recorder;
  final String Function() _activeOwner;
  final Timer Function(Duration, void Function()) _timer;

  /// How long a stop waits for the words before it gives up.
  final Duration resultWait;

  VoiceState _state = VoiceState.idle;
  VoiceState get state => _state;

  String? _owner;
  int _turn = 0;

  /// Starts listening for the owner signed in now.
  Future<VoiceStart> start(String localeId) async {
    if (_state != VoiceState.idle) return VoiceStart.ignored;
    final turn = ++_turn;
    final owner = _activeOwner();
    _state = VoiceState.starting;
    bool ok;
    try {
      ok = await recorder.start(localeId);
    } on Object {
      ok = false;
    }
    if (turn != _turn) {
      // Cancelled while starting: the microphone is closed again.
      if (ok) await _quietCancel();
      return VoiceStart.cancelled;
    }
    if (!ok) {
      _state = VoiceState.idle;
      return VoiceStart.refused;
    }
    if (_activeOwner() != owner) {
      _state = VoiceState.idle;
      await _quietCancel();
      return VoiceStart.ownerChanged;
    }
    _owner = owner;
    _state = VoiceState.listening;
    return VoiceStart.listening;
  }

  /// Stops and gives the words for the text box of [ownerRefNow]. Nothing
  /// comes back when the owner changed, the recognizer failed, the result
  /// came late, or the turn was cancelled meanwhile.
  Future<VoiceResult> stop({required String ownerRefNow}) async {
    if (_state != VoiceState.listening) {
      return const VoiceResult(VoiceEnd.ignored);
    }
    final turn = _turn, owner = _owner!;
    _state = VoiceState.stopping;
    VoiceResult end(VoiceResult r) {
      if (turn == _turn) {
        _state = VoiceState.idle;
        _owner = null;
      }
      return r;
    }

    if (ownerRefNow != owner || _activeOwner() != owner) {
      final r = end(const VoiceResult(VoiceEnd.ownerChanged));
      _turn++;
      await _quietCancel();
      return r;
    }
    final c = Completer<Object?>();
    final timer = _timer(resultWait, () {
      if (!c.isCompleted) c.complete(const _Late());
    });
    Future.sync(recorder.stop).then<void>(
      (t) {
        if (!c.isCompleted) c.complete(t);
      },
      onError: (Object _) {
        if (!c.isCompleted) c.complete(const _Failed());
      },
    );
    final got = await c.future;
    timer.cancel();
    if (turn != _turn) return const VoiceResult(VoiceEnd.cancelled);
    if (got is _Late) {
      final r = end(const VoiceResult(VoiceEnd.late));
      _turn++;
      await _quietCancel();
      return r;
    }
    if (got is _Failed) {
      final r = end(const VoiceResult(VoiceEnd.failed));
      await _quietCancel();
      return r;
    }
    // The owner is read again when the words come, with no await between
    // this read and the answer.
    if (_activeOwner() != owner) {
      return end(const VoiceResult(VoiceEnd.ownerChanged));
    }
    final text = (got as String? ?? '').trim();
    if (text.isEmpty) return end(const VoiceResult(VoiceEnd.empty));
    return end(VoiceResult(VoiceEnd.text, text: text, ownerRef: owner));
  }

  /// Ends the turn without words (the screen closes, the account changes).
  Future<void> cancel() async {
    if (_state == VoiceState.idle) return;
    _turn++;
    _state = VoiceState.idle;
    _owner = null;
    await _quietCancel();
  }

  Future<void> _quietCancel() async {
    try {
      await recorder.cancel();
    } on Object {
      // The microphone stays the platform's; nothing of the turn is kept.
    }
  }
}

class _Failed {
  const _Failed();
}

class _Late {
  const _Late();
}
