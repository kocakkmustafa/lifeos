// L2-162 — the link of a quick surface (widget, Shortcuts, tile) goes through
// the one handler `main.dart` binds: it only asks the chat for the
// microphone, writes nothing, and a request the chat has not taken before
// the owner changes never reaches the next account.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/today/domain/quick_capture_launch.dart';
import 'package:lifeos/features/today/domain/shared_capture_inbox.dart';

void main() {
  late ProviderContainer c;
  late int opened;

  setUp(() {
    ScopeService.setCurrentUserId('user-a');
    c = ProviderContainer();
    opened = 0;
    // Build both before a link comes, as the app does at start.
    c.read(voiceCaptureRequestProvider);
    c.read(sharedCaptureInboxProvider);
  });

  tearDown(() {
    c.dispose();
    ScopeService.setCurrentUserId(null);
  });

  bool link(String raw) =>
      handleQuickCaptureLink(c, Uri.parse(raw), openChat: () => opened++);

  test('a voice link asks for the microphone once and writes nothing', () {
    expect(link(kQuickCaptureUri), isTrue);
    expect(opened, 1);
    final voice = c.read(voiceCaptureRequestProvider.notifier);
    expect(voice.pending, isTrue);
    // Nothing goes to the text box or anywhere else by itself.
    expect(c.read(sharedCaptureInboxProvider), isEmpty);
    expect(voice.consume(), isTrue);
    expect(voice.consume(), isFalse);
  });

  test('two taps before the chat takes them start the microphone once', () {
    link(kQuickCaptureUri);
    link(kQuickCaptureUri);
    final voice = c.read(voiceCaptureRequestProvider.notifier);
    expect(voice.consume(), isTrue);
    expect(voice.consume(), isFalse);
  });

  test('other links are not taken and open nothing', () {
    expect(link('lifeos://capture'), isFalse);
    expect(link('io.supabase.lifeos://reset-password'), isFalse);
    expect(handleQuickCaptureLink(c, null, openChat: () => opened++), isFalse);
    expect(opened, 0);
    expect(c.read(voiceCaptureRequestProvider.notifier).pending, isFalse);
  });

  test('a request not yet taken when the owner changes is dropped', () {
    final before = BackupLifecycle.revision;
    link(kQuickCaptureUri);
    ScopeService.setCurrentUserId('user-b');
    expect(BackupLifecycle.revision, isNot(before));
    expect(c.read(voiceCaptureRequestProvider.notifier).consume(), isFalse);
  });

  test('main.dart binds this handler for every quick link source', () {
    final main = File('lib/main.dart').readAsStringSync();
    final start = main.indexOf('void _listenQuickCapture(');
    expect(start, greaterThan(0));
    final body = main.substring(start, main.indexOf('\n}\n', start));
    // L2-086: through the one way into the chat, which asks the microphone.
    final flat = body.replaceAll(RegExp(r'\s'), '');
    expect(
      flat,
      contains(
        'handleQuickCaptureLink(container,uri,'
        'openEntry:(request)=>openChatForLaunch(',
      ),
    );
    expect(flat, contains('origin:request.origin,voice:request.voice,'));
    expect(body, contains('HomeWidget.widgetClicked.listen(handle'));
    // L2-163: the native bridge's channel on both phones.
    expect(body, contains('defaultTargetPlatform == TargetPlatform.android'));
    expect(body, contains('bindQuickCaptureChannel(handle)'));
  });

  test('the iOS widget shows a summary only with the owner tag', () {
    final swift = File(
      'ios/LifeOSWidget/LifeOSTodayWidget.swift',
    ).readAsStringSync();
    final entry = swift.substring(swift.indexOf('func currentEntry()'));
    expect(
      entry,
      contains('let tagged = store?.string(forKey: "owner") != nil'),
    );
    expect(
      entry,
      contains(
        'let summary = tagged ? (store?.string(forKey: "summary") ?? '
        'fallbackSummary()) : fallbackSummary()',
      ),
    );
    expect(entry, contains('let dateLabel = tagged ?'));
  });
}
