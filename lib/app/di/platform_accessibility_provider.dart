import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/core/services/platform_accessibility_service.dart';

final platformAccessibilityChannelProvider = Provider<MethodChannel>(
  (ref) => const MethodChannel('lifeos.accessibility'),
);
final platformAccessibilityProvider =
    StateNotifierProvider<
      PlatformAccessibilityController,
      PlatformAccessibilityState
    >((ref) {
      final controller = PlatformAccessibilityController(
        channel: ref.watch(platformAccessibilityChannelProvider),
      );
      unawaited(controller.start());
      return controller;
    });
