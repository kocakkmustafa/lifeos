import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// L2-125: while a screen shows a secret code (a recovery code, the field to
/// open with one, a pairing code), the window of the app is secure on
/// Android: the system takes no picture of it for the recent apps and allows
/// no screenshot of it. Only for that time; the rest of the app keeps the
/// person's screenshots. iOS covers the app switcher natively for every
/// screen, so nothing is sent there.
///
/// Counted: with two such screens on top of each other the flag goes away
/// only when the last one closes. Calls go out in order.
abstract final class SecureWindow {
  static const MethodChannel channel = MethodChannel('lifeos.secure_window');

  static int _holds = 0;
  static Future<void> _last = Future<void>.value();

  /// How many screens hold the flag now.
  @visibleForTesting
  static int get holds => _holds;

  @visibleForTesting
  static void debugReset() {
    _holds = 0;
    _last = Future<void>.value();
  }

  /// A screen with a code opened.
  static void hold() {
    if (_holds++ == 0) _send(true);
  }

  /// That screen closed.
  static void release() {
    if (_holds == 0) return;
    if (--_holds == 0) _send(false);
  }

  static void _send(bool on) {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    _last = _last.then((_) async {
      try {
        await channel.invokeMethod<void>('set', <String, Object>{'on': on});
      } on Object {
        // An older build without the channel: nothing to do here.
      }
    });
  }
}

/// Holds [SecureWindow] while [child] is on the screen.
class SecureWindowScope extends StatefulWidget {
  const SecureWindowScope({super.key, required this.child});

  final Widget child;

  @override
  State<SecureWindowScope> createState() => _SecureWindowScopeState();
}

class _SecureWindowScopeState extends State<SecureWindowScope> {
  @override
  void initState() {
    super.initState();
    SecureWindow.hold();
  }

  @override
  void dispose() {
    SecureWindow.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
