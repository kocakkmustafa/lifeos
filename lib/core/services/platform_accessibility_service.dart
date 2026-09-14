import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/legacy.dart';

@immutable
class PlatformAccessibilityState {
  final bool reduceTransparency, reduceMotion, highContrast;
  const PlatformAccessibilityState({
    this.reduceTransparency = false,
    this.reduceMotion = false,
    this.highContrast = false,
  });
  static PlatformAccessibilityState? tryParse(Object? value) {
    if (value is! Map ||
        value['reduceTransparency'] is! bool ||
        value['reduceMotion'] is! bool ||
        value['highContrast'] is! bool) {
      return null;
    }
    return PlatformAccessibilityState(
      reduceTransparency: value['reduceTransparency'] as bool,
      reduceMotion: value['reduceMotion'] as bool,
      highContrast: value['highContrast'] as bool,
    );
  }

  bool sameAs(PlatformAccessibilityState other) =>
      reduceTransparency == other.reduceTransparency &&
      reduceMotion == other.reduceMotion &&
      highContrast == other.highContrast;
}

/// Read-only OS state. Never persists over the user's app preferences.
class PlatformAccessibilityController
    extends StateNotifier<PlatformAccessibilityState>
    with WidgetsBindingObserver {
  final MethodChannel channel;
  final WidgetsBinding _binding;
  final bool _enabled;
  bool _started = false;
  int _generation = 0;

  PlatformAccessibilityController({
    this.channel = const MethodChannel('lifeos.accessibility'),
    WidgetsBinding? binding,
    bool? enabled,
  }) : _binding = binding ?? WidgetsBinding.instance,
       _enabled =
           enabled ?? (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS),
       super(const PlatformAccessibilityState());

  Future<void> start() async {
    if (!mounted || !_enabled || _started) return;
    _started = true;
    _binding.addObserver(this);
    channel.setMethodCallHandler((call) async {
      if (!mounted ||
          !_started ||
          call.method != 'accessibilitySettingsChanged') {
        return;
      }
      final next = PlatformAccessibilityState.tryParse(call.arguments);
      if (next == null) return;
      // Even duplicate events invalidate an older outstanding snapshot.
      _generation++;
      if (!state.sameAs(next)) state = next;
    });
    await refresh();
  }

  Future<void> refresh() async {
    if (!mounted || !_started) return;
    final generation = ++_generation;
    try {
      final value = await channel.invokeMethod<Object?>(
        'getAccessibilitySettings',
      );
      if (!mounted || !_started || generation != _generation) return;
      final next = PlatformAccessibilityState.tryParse(value);
      if (next != null && !state.sameAs(next)) state = next;
    } on MissingPluginException {
      // Unsupported engine/platform: Flutter MediaQuery remains available.
    } on PlatformException {
      // Keep the last valid OS snapshot; a later resume can retry.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(refresh());
  }

  @override
  void dispose() {
    _generation++;
    if (_started) {
      _started = false;
      _binding.removeObserver(this);
      channel.setMethodCallHandler(null);
    }
    super.dispose();
  }
}
