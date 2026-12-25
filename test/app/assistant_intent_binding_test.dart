// L2-164 — Siri and Shortcuts: saving and a memory question have separate
// permissions of the owner, both off until turned on; a locked phone or
// another owner gets nothing; a memory question is answered only with proof
// (record search) or by the chat's memory commands; one result per id.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/assistant_intent_binding.dart';
import 'package:lifeos/core/services/home_widget_service.dart'
    show widgetOwnerTag;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/assistant/assistant_permission_store.dart';
import 'package:lifeos/features/search/presentation/assistant_question.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/today/domain/quick_intent.dart';
import 'package:lifeos/features/today/domain/shared_capture_inbox.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('lifeos.assistant.test');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late ProviderContainer c;
  late Map<String, Map<String, dynamic>> meta;
  late AssistantPermissionStore store;
  late bool boxOpen;
  late int ready;
  late List<String> opened;
  void Function()? unbind;

  setUp(() {
    ScopeService.setCurrentUserId('user-a');
    c = ProviderContainer();
    c.read(sharedCaptureInboxProvider);
    meta = {};
    store = AssistantPermissionStore(
      read: ({String? scope}) => {...?meta[scope]},
      write: (data, {String? scope}) async {
        (meta[scope!] ??= {}).addAll(data);
      },
      isOpen: () => boxOpen,
    );
    boxOpen = true;
    ready = 0;
    opened = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'ready') ready++;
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

  void bind({
    bool on = true,
    bool recordSearch = true,
    bool memoryCommands = true,
  }) {
    unbind = bindAssistantIntents(
      c,
      openChat: () => opened.add('chat'),
      openSearch: () => opened.add('search'),
      openSettings: () => opened.add('settings'),
      on: on,
      recordSearch: recordSearch,
      memoryCommands: memoryCommands,
      store: store,
      channel: channel,
    );
  }

  Future<void> allow(AssistantPermission p, [bool v = true]) =>
      store.set(p, v, scope: ScopeService.currentScope());

  /// What the native side does with an intent.
  Future<Object?> fromSiri(Map<String, Object?> message) async {
    final reply = await messenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(MethodCall('intent', message)),
      null,
    );
    if (reply == null) return null;
    return channel.codec.decodeEnvelope(reply);
  }

  Map<String, Object?> save(String id, String text, {String? owner}) => {
    'id': id,
    'text': text,
    'owner': owner ?? widgetOwnerTag('user-a'),
    'kind': 'save',
    'unlocked': true,
  };

  Map<String, Object?> ask(
    String id,
    String text, {
    String? owner,
    bool unlocked = true,
  }) => {
    'id': id,
    'text': text,
    'owner': owner ?? widgetOwnerTag('user-a'),
    'kind': 'memory',
    'unlocked': unlocked,
  };

  List<String> box() => c.read(sharedCaptureInboxProvider);
  String? query() => c.read(assistantQuestionProvider)?.$2;

  test('off: nothing is bound, the native side never hears ready', () async {
    bind(on: false);
    expect(ready, 0);
    expect(await fromSiri(save('siri-0001', 'water')), isNull);
    expect(box(), isEmpty);
  });

  test('on: the native side hears ready once', () {
    bind();
    expect(ready, 1);
  });

  test('both permissions are off until the owner turns one on', () async {
    bind();
    expect(await fromSiri(save('siri-0001', 'water')), 'notAllowed');
    expect(await fromSiri(ask('siri-0002', 'coffee')), 'notAllowed');
    expect(box(), isEmpty);
    expect(query(), isNull);
    expect(opened, ['settings', 'settings']);
  });

  test('save: one result per id, the words only in the text box', () async {
    bind();
    await allow(AssistantPermission.save);
    expect(await fromSiri(save('siri-0001', 'two glasses')), 'accepted');
    expect(await fromSiri(save('siri-0001', 'two glasses')), 'duplicate');
    expect(box(), ['two glasses']);
    expect(opened, ['chat']);
  });

  test('the save permission does not allow a memory question', () async {
    bind();
    await allow(AssistantPermission.save);
    expect(await fromSiri(ask('siri-0003', 'coffee')), 'notAllowed');
    expect(query(), isNull);
  });

  test('the memory permission does not allow a save', () async {
    bind();
    await allow(AssistantPermission.memory);
    expect(await fromSiri(save('siri-0004', 'water')), 'notAllowed');
    expect(box(), isEmpty);
  });

  test('a question opens the record search with it, once', () async {
    bind();
    await allow(AssistantPermission.memory);
    expect(await fromSiri(ask('siri-0005', 'coffee')), 'accepted');
    expect(query(), 'coffee');
    expect(await fromSiri(ask('siri-0005', 'coffee')), 'duplicate');
    expect(opened, ['search']);
    expect(box(), isEmpty);
  });

  test('a locked phone: nothing is answered, nothing kept', () async {
    bind();
    await allow(AssistantPermission.memory);
    expect(
      await fromSiri(ask('siri-0006', 'coffee', unlocked: false)),
      'locked',
    );
    final noFlag = ask('siri-0007', 'coffee')..remove('unlocked');
    expect(await fromSiri(noFlag), 'locked');
    expect(query(), isNull);
    expect(opened, isEmpty);
    // Unlocked later, the same id is answered once.
    expect(await fromSiri(ask('siri-0006', 'coffee')), 'accepted');
  });

  test('a locked phone: a save is not taken either', () async {
    bind();
    await allow(AssistantPermission.save);
    final locked = save('siri-0020', 'water')..['unlocked'] = false;
    expect(await fromSiri(locked), 'locked');
    expect(box(), isEmpty);
    expect(opened, isEmpty);
  });

  test(
    'permissions not readable yet: no answer, a later try is taken',
    () async {
      bind();
      await allow(AssistantPermission.save);
      boxOpen = false;
      expect(await fromSiri(save('siri-0021', 'water')), isNull);
      expect(box(), isEmpty);
      expect(opened, isEmpty);
      boxOpen = true;
      expect(await fromSiri(save('siri-0021', 'water')), 'accepted');
      expect(box(), ['water']);
    },
  );

  test('a held question goes with an account change or an erasure', () async {
    bind();
    await allow(AssistantPermission.memory);
    await fromSiri(ask('siri-0022', 'coffee'));
    expect(query(), 'coffee');
    c.read(searchQueryProvider.notifier).setQuery('coffee');
    ScopeService.setCurrentUserId('user-b');
    expect(query(), isNull);
    // The search the question started goes too.
    expect(c.read(searchQueryProvider), '');
    ScopeService.setCurrentUserId('user-a');
    await fromSiri(ask('siri-0023', 'tea'));
    expect(query(), 'tea');
    final gate = Completer<void>();
    final wipe = BackupLifecycle.wipe(() => gate.future);
    gate.complete();
    await wipe;
    expect(query(), isNull);
  });

  test('"what do you know about me" goes to the chat memory commands; '
      'a forget never does', () async {
    bind();
    await allow(AssistantPermission.memory);
    expect(
      await fromSiri(ask('siri-0008', 'what do you know about me')),
      'accepted',
    );
    expect(box(), ['what do you know about me']);
    expect(opened, ['chat']);
    expect(
      await fromSiri(ask('siri-0009', 'forget that I like coffee')),
      'accepted',
    );
    expect(box(), ['what do you know about me']);
    expect(query(), 'forget that I like coffee');
  });

  test(
    'without the memory commands every question goes to the search',
    () async {
      bind(memoryCommands: false);
      await allow(AssistantPermission.memory);
      await fromSiri(ask('siri-0010', 'what do you know about me'));
      expect(box(), isEmpty);
      expect(query(), 'what do you know about me');
    },
  );

  test('without the proved record search no question is answered', () async {
    bind(recordSearch: false);
    await allow(AssistantPermission.memory);
    expect(await fromSiri(ask('siri-0011', 'coffee')), 'notAllowed');
    expect(query(), isNull);
    expect(opened, isEmpty);
  });

  test('another owner, or no owner tag, is refused', () async {
    bind();
    await allow(AssistantPermission.save);
    await allow(AssistantPermission.memory);
    final other = widgetOwnerTag('user-b');
    expect(await fromSiri(save('siri-0012', 'x', owner: other)), 'refused');
    expect(await fromSiri(ask('siri-0013', 'x', owner: other)), 'refused');
    expect(await fromSiri(save('siri-0014', 'x', owner: '')), 'refused');
    expect(box(), isEmpty);
    expect(query(), isNull);
    expect(opened, isEmpty);
  });

  test('a permission is the owner\'s: the next account starts off', () async {
    bind();
    await allow(AssistantPermission.save);
    ScopeService.setCurrentUserId('user-b');
    expect(
      await fromSiri(save('siri-0015', 'x', owner: widgetOwnerTag('user-b'))),
      'notAllowed',
    );
    // The first owner's late intent is refused by its tag.
    expect(await fromSiri(save('siri-0016', 'x')), 'refused');
    expect(box(), isEmpty);
  });

  test('bad ids, words or kinds are invalid', () async {
    bind();
    await allow(AssistantPermission.save);
    expect(await fromSiri(save('x', 'water')), 'invalid');
    expect(await fromSiri(save('siri-0017', '   ')), 'invalid');
    expect(
      await fromSiri({...save('siri-0018', 'water'), 'kind': 'delete'}),
      'invalid',
    );
    expect(box(), isEmpty);
  });

  test('while erasing there is no answer', () async {
    bind();
    await allow(AssistantPermission.save);
    final gate = Completer<void>();
    final wipe = BackupLifecycle.wipe(() => gate.future);
    expect(await fromSiri(save('siri-0019', 'water')), isNull);
    gate.complete();
    await wipe;
    expect(box(), isEmpty);
  });

  test('main.dart binds it at start with chat, search and settings', () {
    final main = File('lib/main.dart').readAsStringSync();
    final call = RegExp(
      r'bindAssistantIntents\(\s*container,\s*'
      // L2-086: with its own origin into the one way into the chat.
      r'openChat: \(\) => _openChat\(container, ChatEntryOrigin\.assistant\),\s*'
      r"openSearch: \(\) => unawaited\(router\.push<void>\('/search'\)\),\s*"
      r"openSettings: \(\) => unawaited\(router\.push<void>\('/settings'\)\),",
    );
    expect(call.hasMatch(main), isTrue);
  });

  test('the iPhone side: two intents, each needs an unlocked phone, the '
      'lock state and the shared owner tag go with every intent, and '
      'nothing goes before ready', () {
    final app = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    for (final name in ['SaveToLifeOSIntent', 'AskLifeOSMemoryIntent']) {
      final start = app.indexOf('struct $name: AppIntent');
      expect(start, greaterThan(0), reason: name);
      final body = app.substring(start, app.indexOf('\n}\n', start));
      expect(
        body,
        contains(
          'authenticationPolicy = IntentAuthenticationPolicy'
          '.requiresAuthentication',
        ),
        reason: name,
      );
      expect(body, contains('openAppWhenRun = true'), reason: name);
    }
    expect(
      app,
      contains('AssistantIntentBridge.hand(text: text, kind: "save")'),
    );
    expect(
      app,
      contains('AssistantIntentBridge.hand(text: question, kind: "memory")'),
    );
    expect(
      app,
      contains('"unlocked": UIApplication.shared.isProtectedDataAvailable'),
    );
    expect(app, contains('string(forKey: "owner")'));
    expect(app, contains('if let bridge = current, bridge.ready {'));
    // No Dart answer: the same intent again, for a minute at most.
    expect(app, contains('guard !(answer is String) else { return }'));
    expect(app, contains('self?.deliver(args, since: since)'));
    expect(
      app,
      contains(
        'args["unlocked"] = UIApplication.shared.isProtectedDataAvailable',
      ),
    );
    expect(app, contains('private static let lifetime: TimeInterval = 60'));
    expect(app, contains('name: "lifeos.assistant"'));
    expect(kAssistantChannel.name, 'lifeos.assistant');
  });

  test('the gate keeps a save and a question with the same id apart', () {
    final gate = QuickIntentGate(ownerTag: () => 'o');
    const a = QuickIntent(id: 'same-0001', ownerTag: 'o', text: 'x');
    const b = QuickIntent(
      id: 'same-0001',
      ownerTag: 'o',
      text: 'x',
      kind: QuickIntentKind.memory,
    );
    expect(gate.admit(a, (_) => true), QuickIntentResult.accepted);
    expect(gate.admit(b, (_) => true), QuickIntentResult.accepted);
  });
}
