// L2-165 — from a watch tap to ONE record, through the real start of the
// write gate (StoryBindingHarness) and the real watch binding: the watch
// message goes into the chat's text box, the chat's confirm writes it once;
// every retry of the same id (the id is made on the watch) is a duplicate
// and adds no draft and no record; undo works; another owner's tag is
// refused. Without the binding there is no answer at all, and the watch
// keeps its intent (red without bindWatchIntents).
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/watch_intent_binding.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/home_widget_service.dart'
    show widgetOwnerTag;
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/features/today/domain/shared_capture_inbox.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('lifeos.watch.story-test');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final h = StoryBindingHarness();
  const a = storyBindingOwnerA;
  const words = 'dün 2 litre su içtim';
  late StoryKinds kinds;
  late ProviderContainer c;
  void Function()? unbind;

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([MeasureKind()]);
    c = ProviderContainer();
    c.read(sharedCaptureInboxProvider);
    messenger.setMockMethodCallHandler(channel, (call) async => null);
  });

  tearDown(() async {
    unbind?.call();
    unbind = null;
    messenger.setMockMethodCallHandler(channel, null);
    c.dispose();
    await h.tearDown();
  });

  void bind() {
    unbind = bindWatchIntents(c, openChat: () {}, on: true, channel: channel);
  }

  /// What the phone's native side (iPhone or Android) does with a watch
  /// message: hands it to Dart and sends back the answer.
  Future<Object?> fromWatch(String id, {String? owner}) async {
    final reply = await messenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(
        MethodCall('intent', {
          'id': id,
          'text': words,
          'owner': owner ?? widgetOwnerTag('user-a'),
        }),
      ),
      null,
    );
    if (reply == null) return null;
    return channel.codec.decodeEnvelope(reply);
  }

  Future<int> appliedRecords() async =>
      (await h.db.select(h.db.writeJournals).get())
          .where((r) => r.status == 'applied' && r.undoOf == null)
          .length;

  /// The chat takes the box's words as its input and the person confirms.
  Future<StripItem> chatConfirms(String inputId) async {
    final text = c.read(sharedCaptureInboxProvider.notifier).consume();
    expect(text, words);
    final item = h.items(kinds, text!, id: inputId).single;
    return h.commit(kinds).choose(item, ownerRefNow: a, now: h.now);
  }

  test('one tap with retries before and after the confirm is ONE record; '
      'undo takes it back', () async {
    bind();
    const tap = 'watch-tap-0001';
    expect(await fromWatch(tap), 'accepted');
    // The answer was lost on the way: the watch retries the same id.
    expect(await fromWatch(tap), 'duplicate');
    expect(c.read(sharedCaptureInboxProvider), [words], reason: 'one draft');

    final saved = await chatConfirms('in-$tap');
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    expect(await appliedRecords(), 1);

    // A late retry after the confirm adds no draft, so no second record.
    expect(await fromWatch(tap), 'duplicate');
    expect(c.read(sharedCaptureInboxProvider), isEmpty);
    expect(await appliedRecords(), 1);

    await h.commit(kinds).undo(saved, ownerRefNow: a);
    final rows = await h.db.select(h.db.writeJournals).get();
    expect(
      rows.where((r) => r.undoOf == saved.journalId && r.status == 'applied'),
      hasLength(1),
    );
  });

  test('two taps are two drafts', () async {
    bind();
    expect(await fromWatch('watch-tap-0002'), 'accepted');
    expect(await fromWatch('watch-tap-0003'), 'accepted');
    expect(c.read(sharedCaptureInboxProvider), [words, words]);
  });

  test(
    'a tap made for another owner is refused: no draft, no record',
    () async {
      bind();
      expect(
        await fromWatch('watch-tap-0004', owner: widgetOwnerTag('user-b')),
        'refused',
      );
      expect(c.read(sharedCaptureInboxProvider), isEmpty);
      expect(await appliedRecords(), 0);
    },
  );

  test(
    'without the binding there is no answer: the watch keeps its tap',
    () async {
      expect(await fromWatch('watch-tap-0005'), isNull);
      expect(c.read(sharedCaptureInboxProvider), isEmpty);
    },
  );
}
