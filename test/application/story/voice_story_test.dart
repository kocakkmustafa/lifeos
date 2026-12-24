// L2-064 — voice start, stop and back to text over a fake recorder and a fake
// clock: refused permission, lost network, a late result and an account that
// signed in meanwhile add nothing.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/voice_story.dart';

class FakeRecorder implements VoiceRecorder {
  bool allow = true;
  bool throwOnStart = false;
  bool throwOnStopSync = false;
  Completer<bool>? startGate;
  Completer<String>? words;
  int starts = 0, stops = 0, cancels = 0;
  String? locale;

  @override
  Future<bool> start(String localeId) async {
    starts++;
    locale = localeId;
    if (throwOnStart) throw StateError('platform');
    if (startGate != null) return startGate!.future;
    return allow;
  }

  @override
  Future<String> stop() {
    stops++;
    if (throwOnStopSync) throw StateError('platform');
    words = Completer<String>();
    return words!.future;
  }

  @override
  Future<void> cancel() async => cancels++;
}

/// A clock whose timers fire only when the test says so.
class FakeClock {
  final timers = <_FakeTimer>[];
  Timer start(Duration d, void Function() f) {
    final t = _FakeTimer(d, f);
    timers.add(t);
    return t;
  }

  void elapse() {
    for (final t in [...timers]) {
      if (t.isActive) t.fire();
    }
  }
}

class _FakeTimer implements Timer {
  _FakeTimer(this.duration, this._f);
  final Duration duration;
  final void Function() _f;
  bool _active = true;

  void fire() {
    _active = false;
    _f();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;
}

void main() {
  late FakeRecorder rec;
  late FakeClock clock;
  late String active;
  late VoiceStory voice;

  setUp(() {
    rec = FakeRecorder();
    clock = FakeClock();
    active = 'acct:a';
    voice = VoiceStory(
      recorder: rec,
      activeOwner: () => active,
      timer: clock.start,
    );
  });

  Future<VoiceResult> stopWith(String words, {String? owner}) async {
    final r = voice.stop(ownerRefNow: owner ?? active);
    await Future<void>.delayed(Duration.zero);
    rec.words?.complete(words);
    return r;
  }

  test('start, stop: the words go back to the text box of the owner', () async {
    expect(await voice.start('tr-TR'), VoiceStart.listening);
    expect(rec.locale, 'tr-TR');
    expect(voice.state, VoiceState.listening);
    final r = await stopWith('  dün 85 TL kahve  ');
    expect(r.end, VoiceEnd.text);
    expect(r.text, 'dün 85 TL kahve');
    expect(r.ownerRef, 'acct:a');
    expect(voice.state, VoiceState.idle);
    // The wait ends with the words; it never fires later.
    expect(clock.timers.single.isActive, isFalse);
    expect(clock.timers.single.duration, const Duration(seconds: 15));
    // Ready for the next turn.
    expect(await voice.start('tr-TR'), VoiceStart.listening);
  });

  test('nothing heard: empty, nothing added', () async {
    await voice.start('tr-TR');
    final r = await stopWith('   ');
    expect(r.end, VoiceEnd.empty);
    expect(r.text, isNull);
  });

  test('refused permission or no recognition: nothing, idle again', () async {
    rec.allow = false;
    expect(await voice.start('tr-TR'), VoiceStart.refused);
    expect(voice.state, VoiceState.idle);
    rec.throwOnStart = true;
    expect(await voice.start('tr-TR'), VoiceStart.refused);
    expect((await voice.stop(ownerRefNow: 'acct:a')).end, VoiceEnd.ignored);
    expect(rec.stops, 0);
  });

  test('lost network: the recognizer fails, nothing added', () async {
    await voice.start('tr-TR');
    final r = voice.stop(ownerRefNow: 'acct:a');
    await Future<void>.delayed(Duration.zero);
    rec.words!.completeError(StateError('network'));
    final got = await r;
    expect(got.end, VoiceEnd.failed);
    expect(got.text, isNull);
    expect(voice.state, VoiceState.idle);
    // The microphone is closed after a failure too.
    expect(rec.cancels, 1);
  });

  test(
    'a recorder whose stop throws at once ends the turn as failed',
    () async {
      await voice.start('tr-TR');
      rec.throwOnStopSync = true;
      final got = await voice.stop(ownerRefNow: 'acct:a');
      expect(got.end, VoiceEnd.failed);
      expect(voice.state, VoiceState.idle);
      rec.throwOnStopSync = false;
      expect(await voice.start('tr-TR'), VoiceStart.listening);
    },
  );

  test(
    'a second stop while the first waits is ignored, one turn at a time',
    () async {
      await voice.start('tr-TR');
      final first = voice.stop(ownerRefNow: 'acct:a');
      await Future<void>.delayed(Duration.zero);
      expect(voice.state, VoiceState.stopping);
      final second = await voice.stop(ownerRefNow: 'acct:a');
      expect(second.end, VoiceEnd.ignored);
      expect(rec.stops, 1);
      rec.words!.complete('bir');
      expect((await first).text, 'bir');
    },
  );

  test('a result later than the wait adds nothing, also when it comes after '
      'all', () async {
    await voice.start('tr-TR');
    final r = voice.stop(ownerRefNow: 'acct:a');
    await Future<void>.delayed(Duration.zero);
    clock.elapse();
    final got = await r;
    expect(got.end, VoiceEnd.late);
    expect(rec.cancels, 1);
    rec.words!.complete('dün 85 TL');
    await Future<void>.delayed(Duration.zero);
    expect(voice.state, VoiceState.idle);
  });

  test('another account signed in while listening: nothing, the microphone '
      'is closed', () async {
    await voice.start('tr-TR');
    active = 'acct:b';
    final r = await voice.stop(ownerRefNow: 'acct:b');
    expect(r.end, VoiceEnd.ownerChanged);
    expect(r.text, isNull);
    expect(rec.stops, 0);
    expect(rec.cancels, 1);
    expect(voice.state, VoiceState.idle);
    expect(await voice.start('tr-TR'), VoiceStart.listening);
  });

  test('the screen asks for another owner than the start: nothing', () async {
    await voice.start('tr-TR');
    final r = await voice.stop(ownerRefNow: 'guest');
    expect(r.end, VoiceEnd.ownerChanged);
    expect(rec.stops, 0);
    expect(rec.cancels, 1);
    expect(voice.state, VoiceState.idle);
  });

  test(
    'another account signed in while the words were coming: nothing',
    () async {
      await voice.start('tr-TR');
      final r = voice.stop(ownerRefNow: 'acct:a');
      await Future<void>.delayed(Duration.zero);
      active = 'acct:b';
      rec.words!.complete('dün 85 TL');
      final got = await r;
      expect(got.end, VoiceEnd.ownerChanged);
      expect(got.text, isNull);
    },
  );

  test('another account signed in while the microphone was starting: closed '
      'again, nothing', () async {
    rec.startGate = Completer<bool>();
    final s = voice.start('tr-TR');
    active = 'acct:b';
    rec.startGate!.complete(true);
    expect(await s, VoiceStart.ownerChanged);
    expect(rec.cancels, 1);
    expect(voice.state, VoiceState.idle);
  });

  test(
    'cancel while starting: the microphone that opened late is closed',
    () async {
      rec.startGate = Completer<bool>();
      final s = voice.start('tr-TR');
      expect(await voice.start('tr-TR'), VoiceStart.ignored);
      await voice.cancel();
      rec.startGate!.complete(true);
      expect(await s, VoiceStart.cancelled);
      expect(rec.cancels, 2);
      expect(voice.state, VoiceState.idle);
    },
  );

  test('cancel while the words are coming: they add nothing', () async {
    await voice.start('tr-TR');
    final r = voice.stop(ownerRefNow: 'acct:a');
    await Future<void>.delayed(Duration.zero);
    await voice.cancel();
    rec.words!.complete('dün 85 TL');
    expect((await r).end, VoiceEnd.cancelled);
    expect(voice.state, VoiceState.idle);
  });

  test('a stale result never closes the newer turn', () async {
    await voice.start('tr-TR');
    final r = voice.stop(ownerRefNow: 'acct:a');
    await Future<void>.delayed(Duration.zero);
    final stale = rec.words!;
    await voice.cancel();
    expect(await voice.start('tr-TR'), VoiceStart.listening);
    stale.complete('old words');
    expect((await r).end, VoiceEnd.cancelled);
    expect(voice.state, VoiceState.listening);
  });

  test('cancel when idle does nothing', () async {
    await voice.cancel();
    expect(rec.cancels, 0);
  });
}
