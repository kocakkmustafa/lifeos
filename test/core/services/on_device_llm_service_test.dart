import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/on_device_llm_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('lifeos.ondevice.llm');

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  group('OnDeviceLlmService.isSupported', () {
    test('returns false when the channel has no handler', () async {
      final service = OnDeviceLlmService();
      service.invalidateSupportCache();
      // No handler → MissingPluginException → false.
      expect(await service.isSupported(), isFalse);
    });

    test('returns true when the channel reports support', () async {
      TestDefaultBinaryMessengerBinding
          .instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'isSupported') return true;
        return null;
      });
      final service = OnDeviceLlmService();
      service.invalidateSupportCache();
      expect(await service.isSupported(), isTrue);
    });

    test('caches the support result', () async {
      var calls = 0;
      TestDefaultBinaryMessengerBinding
          .instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'isSupported') {
          calls += 1;
          return true;
        }
        return null;
      });
      final service = OnDeviceLlmService();
      service.invalidateSupportCache();
      await service.isSupported();
      await service.isSupported();
      await service.isSupported();
      expect(calls, 1);
    });

    test('returns false on non-iOS platforms regardless of channel', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      TestDefaultBinaryMessengerBinding
          .instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async => true);
      final service = OnDeviceLlmService();
      service.invalidateSupportCache();
      expect(await service.isSupported(), isFalse);
    });
  });

  group('OnDeviceLlmService.analyze', () {
    test('returns null on empty prompts without touching the channel',
        () async {
      var hit = false;
      TestDefaultBinaryMessengerBinding
          .instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        hit = true;
        return 'never';
      });
      final service = OnDeviceLlmService();
      expect(await service.analyze('   '), isNull);
      expect(hit, isFalse);
    });

    test('returns the channel response when available', () async {
      TestDefaultBinaryMessengerBinding
          .instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'analyze') {
          final args = call.arguments as Map;
          return 'echo: ${args['prompt']}';
        }
        return null;
      });
      final service = OnDeviceLlmService();
      final response = await service.analyze('hello');
      expect(response, 'echo: hello');
    });

    test('returns null on PlatformException', () async {
      TestDefaultBinaryMessengerBinding
          .instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'failure');
      });
      final service = OnDeviceLlmService();
      expect(await service.analyze('hi'), isNull);
    });
  });
}
