// L2-163 return — a Tell link reaches the chat request exactly once: closed
// app (the link that started it), running app (pushed), a link that waited
// while Dart could not be reached (taken when the app comes back), a second
// tap. The native halves are read as text in android_quick_surfaces_test.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/quick_capture_binding.dart';
import 'package:lifeos/features/today/domain/quick_capture_launch.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = quickCaptureChannel;
  late ProviderContainer container;
  late List<String?> held; // what the native side holds for takeLaunchUrl
  late int takes;
  late int chats;

  setUp(() {
    container = ProviderContainer();
    held = [];
    takes = 0;
    chats = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method != 'takeLaunchUrl') return null;
          takes++;
          return held.isEmpty ? null : held.removeAt(0);
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    container.dispose();
  });

  void bind() => bindQuickCaptureChannel(
    (uri) => handleQuickCaptureLink(container, uri, openChat: () => chats++),
  );

  Future<void> push(Object? link) async {
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          channel.name,
          channel.codec.encodeMethodCall(MethodCall('open', link)),
          (_) {},
        );
  }

  VoiceCaptureRequest requests() =>
      container.read(voiceCaptureRequestProvider.notifier);

  Future<void> background(WidgetTester t) async {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await t.pump();
  }

  Future<void> front(WidgetTester t) async {
    for (final s in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await t.pump();
  }

  testWidgets('closed app: the link that started it opens the chat once', (
    t,
  ) async {
    held = [kQuickCaptureUri];
    bind();
    await t.pump();
    expect(takes, 1);
    expect(chats, 1);
    expect(requests().consume(), isTrue);
    // Coming back later gives nothing again.
    await background(t);
    await front(t);
    expect(takes, 2);
    expect(chats, 1);
    expect(requests().pending, isFalse);
  });

  testWidgets('running app: a pushed link opens the chat and asks for the '
      'microphone', (t) async {
    bind();
    await t.pump();
    expect(chats, 0);
    await push(kQuickCaptureUri);
    expect(chats, 1);
    expect(requests().pending, isTrue);
  });

  testWidgets('a link that waited on the native side is taken when the app '
      'comes back', (t) async {
    bind();
    await t.pump();
    await background(t);
    held = [kQuickCaptureUri];
    await front(t);
    expect(chats, 1);
    expect(requests().consume(), isTrue);
  });

  testWidgets('second tap: one more request, the chat takes them as one', (
    t,
  ) async {
    bind();
    await t.pump();
    await push(kQuickCaptureUri);
    await push(kQuickCaptureUri);
    expect(chats, 2); // openChatForLaunch keeps an open chat as it is
    expect(requests().consume(), isTrue);
    expect(requests().consume(), isFalse);
  });

  testWidgets('another link, an empty answer or garbage opens nothing', (
    t,
  ) async {
    held = [''];
    bind();
    await t.pump();
    await push('lifeos://capture');
    await push('https://example.org/capture?voice=1');
    await push(42);
    await push(null);
    expect(chats, 0);
    expect(requests().pending, isFalse);
  });

  testWidgets('a native side without the channel changes nothing', (t) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async {
          throw PlatformException(code: 'x');
        });
    bind();
    await t.pump();
    await front(t);
    expect(chats, 0);
  });
}
