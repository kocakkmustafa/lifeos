// L2-165 — a quick intent from a paired watch: one result per id after any
// number of retries, the words go into the chat's text box only, another
// owner is refused; bound at start by main.dart, off by its switch.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/watch_intent_binding.dart';
import 'package:lifeos/core/services/home_widget_service.dart'
    show widgetOwnerTag;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/quick_intent/quick_intent_switch.dart';
import 'package:lifeos/features/today/domain/quick_intent.dart';
import 'package:lifeos/features/today/domain/shared_capture_inbox.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('lifeos.watch.test');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late ProviderContainer c;
  late List<Object?> pushed;
  late int opened;
  void Function()? unbind;

  setUp(() {
    ScopeService.setCurrentUserId('user-a');
    c = ProviderContainer();
    c.read(sharedCaptureInboxProvider);
    pushed = [];
    opened = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'owner') pushed.add(call.arguments);
      return null;
    });
  });

  tearDown(() {
    unbind?.call();
    unbind = null;
    messenger.setMockMethodCallHandler(channel, null);
    c.dispose();
    ScopeService.setCurrentUserId(null);
  });

  void bind({bool on = true}) {
    unbind = bindWatchIntents(
      c,
      openChat: () => opened++,
      on: on,
      channel: channel,
    );
  }

  /// What the native side does with a watch message.
  Future<Object?> fromWatch(Map<String, Object?> message) async {
    final reply = await messenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(MethodCall('intent', message)),
      null,
    );
    if (reply == null) return null;
    return channel.codec.decodeEnvelope(reply);
  }

  Map<String, Object?> msg(String id, String text, {String? owner}) => {
    'id': id,
    'text': text,
    'owner': owner ?? widgetOwnerTag('user-a'),
  };

  List<String> box() => c.read(sharedCaptureInboxProvider);

  test('the watch has its own switch, off in the build', () {
    expect(kWatchIntents, isFalse);
    String code(String name) => File('lib/$name').readAsStringSync();
    final watch = code('app/watch_intent_binding.dart');
    expect(watch, contains('bool on = kWatchIntents,'));
    expect(watch, isNot(contains('kQuickIntents')));
    for (final assistant in [
      'app/assistant_intent_binding.dart',
      'features/settings/assistant_permission_rows.dart',
    ]) {
      expect(code(assistant), contains('kQuickIntents'));
      expect(code(assistant), isNot(contains('kWatchIntents')));
    }
  });

  test('off: nothing is bound, no owner pushed, no answer', () async {
    bind(on: false);
    expect(pushed, isEmpty);
    expect(await fromWatch(msg('tap-0001', 'water')), isNull);
    expect(box(), isEmpty);
  });

  test('on: the owner tag goes to the watch side at start', () {
    bind();
    expect(pushed, [widgetOwnerTag('user-a')]);
  });

  test('one tap, three retries: one result, one draft', () async {
    bind();
    expect(
      await fromWatch(msg('tap-0001', 'two glasses of water')),
      'accepted',
    );
    expect(
      await fromWatch(msg('tap-0001', 'two glasses of water')),
      'duplicate',
    );
    expect(
      await fromWatch(msg('tap-0001', 'two glasses of water')),
      'duplicate',
    );
    expect(box(), ['two glasses of water']);
    expect(opened, 1);
  });

  test('two taps are two drafts', () async {
    bind();
    await fromWatch(msg('tap-0001', 'water'));
    await fromWatch(msg('tap-0002', 'tea'));
    expect(box(), ['water', 'tea']);
  });

  test('another owner, or no owner tag, is refused and adds nothing', () async {
    bind();
    expect(
      await fromWatch(msg('tap-0001', 'water', owner: widgetOwnerTag('b'))),
      'refused',
    );
    expect(
      await fromWatch({'id': 'tap-0002', 'text': 'water', 'owner': ''}),
      'refused',
    );
    expect(await fromWatch({'id': 'tap-0003', 'text': 'water'}), 'refused');
    expect(box(), isEmpty);
    expect(opened, 0);
  });

  test('bad ids and empty or long words are invalid', () async {
    bind();
    expect(await fromWatch(msg('short', 'water')), 'invalid');
    expect(await fromWatch(msg('tap 0001', 'water')), 'invalid');
    expect(await fromWatch(msg('tap-0001', '   ')), 'invalid');
    expect(
      await fromWatch(msg('tap-0002', 'x' * (kQuickIntentMaxChars + 1))),
      'invalid',
    );
    expect(await fromWatch({'id': 'tap-0003'}), 'invalid');
    expect(box(), isEmpty);
  });

  test('an account change: the new owner is pushed, the old tag refused, '
      'the draft of before is gone', () async {
    bind();
    await fromWatch(msg('tap-0001', 'water'));
    ScopeService.setCurrentUserId('user-b');
    expect(pushed.last, widgetOwnerTag('user-b'));
    expect(box(), isEmpty);
    // A late retry of A's tap reaches B: refused.
    expect(await fromWatch(msg('tap-0001', 'water')), 'refused');
    expect(box(), isEmpty);
    // The same id from B's watch is B's own tap.
    expect(
      await fromWatch(
        msg('tap-0001', 'water', owner: widgetOwnerTag('user-b')),
      ),
      'accepted',
    );
  });

  test('while erasing there is no answer; afterwards the same id is '
      'delivered again (the draft went with the erasure)', () async {
    bind();
    expect(await fromWatch(msg('tap-0001', 'water')), 'accepted');
    final gate = Completer<void>();
    final wipe = BackupLifecycle.wipe(() => gate.future);
    expect(BackupLifecycle.isWiping, isTrue);
    expect(await fromWatch(msg('tap-0001', 'water')), isNull);
    gate.complete();
    await wipe;
    expect(box(), isEmpty);
    expect(await fromWatch(msg('tap-0001', 'water')), 'accepted');
    expect(box(), ['water']);
  });

  test('back to the first owner: a retry of a tap whose draft went with '
      'the change is delivered again', () async {
    bind();
    expect(await fromWatch(msg('tap-0001', 'water')), 'accepted');
    ScopeService.setCurrentUserId('user-b');
    ScopeService.setCurrentUserId('user-a');
    expect(box(), isEmpty);
    expect(await fromWatch(msg('tap-0001', 'water')), 'accepted');
    expect(box(), ['water']);
  });

  test('the phone side pushes the tag when the watch app comes later', () {
    final app = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    final bridge = app.substring(app.indexOf('class WatchIntentBridge'));
    final change = bridge.substring(
      bridge.indexOf('func sessionWatchStateDidChange(_ session: WCSession)'),
    );
    expect(
      change.substring(0, change.indexOf('\n  }\n')),
      contains('DispatchQueue.main.async { self.push(session) }'),
    );
  });

  test('main.dart binds it at start with the chat opener', () {
    final main = File('lib/main.dart').readAsStringSync();
    final quick = main.indexOf('    _listenQuickCapture(container);\n');
    // L2-086: with its own origin into the one way into the chat.
    final watch = main.indexOf(
      '    bindWatchIntents(\n'
      '      container,\n'
      '      openChat: () => _openChat(container, ChatEntryOrigin.watch),\n'
      '    );\n',
    );
    expect(quick, greaterThan(0));
    expect(watch, greaterThan(quick));
  });

  test('the iPhone side starts its watch session only after the owner tag, '
      'and answers later without Dart', () {
    final app = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    expect(app, contains('import WatchConnectivity'));
    expect(app, contains('WatchIntentBridge.register(with: registrar)'));
    final bridge = app.substring(app.indexOf('class WatchIntentBridge'));
    final handle = bridge.substring(bridge.indexOf('func handle('));
    final guardAt = handle.indexOf(
      'guard call.method == "owner", let tag = call.arguments as? String',
    );
    expect(guardAt, greaterThanOrEqualTo(0));
    // activate() and the delegate come only after the owner guard.
    expect(handle.indexOf('session.activate()'), greaterThan(guardAt));
    expect(handle.indexOf('session.delegate = self'), greaterThan(guardAt));
    expect(
      'activate()'.allMatches(
        app.substring(0, app.indexOf('class WatchIntentBridge')),
      ),
      isEmpty,
    );
    expect(
      bridge,
      contains('self.channel.invokeMethod("intent", arguments: args)'),
    );
    expect(
      bridge,
      contains('replyHandler(["result": (answer as? String) ?? "later"])'),
    );
    expect(
      bridge,
      contains('try? session.updateApplicationContext(["owner": tag])'),
    );
  });

  group('QuickIntentGate', () {
    test('an id is kept for its window, then a retry counts again', () {
      var now = DateTime(2026, 1, 1, 12);
      final gate = QuickIntentGate(ownerTag: () => 'o', now: () => now);
      final put = <String>[];
      bool add(String t) {
        put.add(t);
        return true;
      }

      const i = QuickIntent(id: 'tap-0001', ownerTag: 'o', text: 'water');
      expect(gate.admit(i, add), QuickIntentResult.accepted);
      now = now.add(kQuickIntentWindow - const Duration(seconds: 1));
      expect(gate.admit(i, add), QuickIntentResult.duplicate);
      now = now.add(const Duration(seconds: 1));
      expect(gate.admit(i, add), QuickIntentResult.accepted);
      expect(put, ['water', 'water']);
    });

    test('words the box refused keep no id', () {
      final gate = QuickIntentGate(ownerTag: () => 'o');
      const i = QuickIntent(id: 'tap-0001', ownerTag: 'o', text: 'water');
      expect(gate.admit(i, (_) => false), QuickIntentResult.invalid);
      expect(gate.admit(i, (_) => true), QuickIntentResult.accepted);
    });

    test('at most kQuickIntentMaxIds ids are kept, the oldest go', () {
      final gate = QuickIntentGate(ownerTag: () => 'o');
      QuickIntent n(int k) => QuickIntent(
        id: 'tap-${k.toString().padLeft(6, '0')}',
        ownerTag: 'o',
        text: 't',
      );
      for (var k = 0; k <= kQuickIntentMaxIds; k++) {
        expect(gate.admit(n(k), (_) => true), QuickIntentResult.accepted);
      }
      expect(gate.admit(n(0), (_) => true), QuickIntentResult.accepted);
      expect(
        gate.admit(n(kQuickIntentMaxIds), (_) => true),
        QuickIntentResult.duplicate,
      );
    });
  });
}
