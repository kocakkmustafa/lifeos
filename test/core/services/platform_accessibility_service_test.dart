import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/platform_accessibility_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('lifeos.accessibility.test');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const off = {
    'reduceTransparency': false,
    'reduceMotion': false,
    'highContrast': false,
  };
  const on = {
    'reduceTransparency': true,
    'reduceMotion': true,
    'highContrast': true,
  };
  late PlatformAccessibilityController controller;
  var disposed = false;
  setUp(() {
    disposed = false;
  });
  tearDown(() {
    if (!disposed) controller.dispose();
    messenger.setMockMethodCallHandler(channel, null);
  });
  Future<void> emit(Object? value) async {
    final reply = await messenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(
        MethodCall('accessibilitySettingsChanged', value),
      ),
      null,
    );
    expect(reply, isNotNull);
  }

  test('reads initial snapshot and receives reversible live changes', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => off);
    controller = PlatformAccessibilityController(
      channel: channel,
      enabled: true,
    );
    await controller.start();
    expect(controller.state.reduceMotion, isFalse);
    await emit(on);
    expect(controller.state.reduceTransparency, isTrue);
    expect(controller.state.reduceMotion, isTrue);
    expect(controller.state.highContrast, isTrue);
    await emit(off);
    expect(controller.state.reduceMotion, isFalse);
  });

  test(
    'an event wins over a stale initial snapshot, including duplicate events',
    () async {
      final pending = Completer<Object?>();
      messenger.setMockMethodCallHandler(channel, (_) => pending.future);
      controller = PlatformAccessibilityController(
        channel: channel,
        enabled: true,
      );
      final start = controller.start();
      await emit(off);
      pending.complete(on);
      await start;
      expect(controller.state.reduceMotion, isFalse);
    },
  );

  test(
    'malformed events and failed refresh preserve last valid settings',
    () async {
      messenger.setMockMethodCallHandler(channel, (_) async => on);
      controller = PlatformAccessibilityController(
        channel: channel,
        enabled: true,
      );
      await controller.start();
      await emit({'reduceMotion': false});
      await emit({...off, 'highContrast': 'false'});
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => throw PlatformException(code: 'unavailable'),
      );
      await controller.refresh();
      expect(controller.state.highContrast, isTrue);
      expect(controller.state.reduceMotion, isTrue);
    },
  );

  test(
    'unsupported platforms do not call or register the native channel',
    () async {
      var calls = 0;
      messenger.setMockMethodCallHandler(channel, (_) async {
        calls++;
        return on;
      });
      controller = PlatformAccessibilityController(
        channel: channel,
        enabled: false,
      );
      await controller.start();
      await controller.refresh();
      expect(calls, 0);
      expect(controller.state.reduceTransparency, isFalse);
    },
  );

  test(
    'start is idempotent and dispose removes the actual inbound handler',
    () async {
      var calls = 0;
      messenger.setMockMethodCallHandler(channel, (_) async {
        calls++;
        return off;
      });
      controller = PlatformAccessibilityController(
        channel: channel,
        enabled: true,
      );
      await controller.start();
      await controller.start();
      expect(calls, 1);
      controller.dispose();
      disposed = true;
      final reply = await messenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(
          const MethodCall('accessibilitySettingsChanged', on),
        ),
        null,
      );
      expect(reply, isNull);
      await controller.refresh();
      expect(calls, 1);
    },
  );

  test('snapshot completed after dispose cannot publish', () async {
    final pending = Completer<Object?>();
    messenger.setMockMethodCallHandler(channel, (_) => pending.future);
    controller = PlatformAccessibilityController(
      channel: channel,
      enabled: true,
    );
    final start = controller.start();
    controller.dispose();
    disposed = true;
    pending.complete(on);
    await start;
  });

  test('resume refreshes and dispose removes the lifecycle observer', () async {
    final binding = TestWidgetsFlutterBinding.instance;
    final previous = binding.lifecycleState;
    addTearDown(() {
      if (previous != null) binding.handleAppLifecycleStateChanged(previous);
    });
    var calls = 0;
    var current = off;
    messenger.setMockMethodCallHandler(channel, (_) async {
      calls++;
      return current;
    });
    controller = PlatformAccessibilityController(
      channel: channel,
      binding: binding,
      enabled: true,
    );
    await controller.start();
    expect(calls, 1);
    current = on;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await Future<void>.delayed(Duration.zero);
    expect(calls, 2);
    expect(controller.state.highContrast, isTrue);
    controller.dispose();
    disposed = true;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await Future<void>.delayed(Duration.zero);
    expect(calls, 2);
  });
}
