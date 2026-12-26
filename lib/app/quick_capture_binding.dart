import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// L2-163 — the native side of a Tell surface (widget, Shortcuts, quick
/// settings tile, app icon shortcut) hands `lifeos://capture?voice=1` to Dart
/// on this channel, on iPhone and on Android alike. The native side takes the
/// link before Flutter's own link handling sees it: Flutter would otherwise
/// give the address to the router as a page, after the chat had opened, and
/// the person would be left on the screen they came from.
///
/// - `open` (native to Dart): a tap while the app runs.
/// - `takeLaunchUrl` (Dart to native): the link that started the app, or one
///   that came while Dart could not be reached; given once, then cleared.
const quickCaptureChannel = MethodChannel('lifeos.quick_capture');

/// Binds [handle] to the channel. Asks for a held link at once and again each
/// time the app comes back to the front, so a tap that came before Dart was
/// listening is not lost. The native side clears what it gave. On a cold
/// start the iPhone bridge may give the same link twice (pushed and taken);
/// that is harmless: the chat takes waiting voice requests as one.
void bindQuickCaptureChannel(
  void Function(Uri uri) handle, {
  MethodChannel channel = quickCaptureChannel,
}) {
  void deliver(Object? raw) {
    final uri = raw is String ? Uri.tryParse(raw) : null;
    if (uri != null) handle(uri);
  }

  channel.setMethodCallHandler((call) async {
    if (call.method == 'open') deliver(call.arguments);
  });
  Future<void> take() => channel
      .invokeMethod<String>('takeLaunchUrl')
      .then(deliver, onError: (Object _) {});
  unawaited(take());
  _resume?.dispose();
  _resume = AppLifecycleListener(onResume: () => unawaited(take()));
}

AppLifecycleListener? _resume;
