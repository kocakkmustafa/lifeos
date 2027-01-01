import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/features/auth/auth_failure_message.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// L2-121: the message that the server ended this phone's session. It stays
/// until it is read or somebody signs in: the account's records are out of
/// view until then.
class SessionEndedNotice {
  SessionEndedNotice(this._router);

  final GoRouter _router;
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _open;

  /// False while the start screen holds the router back. A sign-in opened then
  /// would be the only page of the app, with nothing to go back to.
  bool get canShow => _router.routerDelegate.currentConfiguration.isNotEmpty;

  bool get isOpen => _open != null;

  void show(ScaffoldMessengerState messenger, AppLocalizations loc) {
    // First in the queue, so that [close] always closes this one.
    messenger
      ..clearSnackBars()
      ..removeCurrentSnackBar();
    _put(messenger, loc);
  }

  void _put(ScaffoldMessengerState messenger, AppLocalizations loc) {
    final bar = _open = messenger.showSnackBar(
      SnackBar(
        content: Text(authFailureMessage(loc, AuthFailureKind.sessionEnded)),
        action: SnackBarAction(label: loc.authSignIn, onPressed: _signIn),
      ),
    );
    bar.closed.then((reason) {
      if (!identical(_open, bar)) return;
      _open = null;
      // Taken down only to make room for a newer message: it comes after it.
      if (reason == SnackBarClosedReason.remove && messenger.mounted) {
        _put(messenger, loc);
      }
    });
  }

  /// Somebody signed in: the message would no longer be true.
  void close() {
    final bar = _open;
    _open = null;
    bar?.close();
  }

  void _signIn() {
    final pages = _router.routerDelegate.currentConfiguration;
    // An unknown address shows the error page, which is no page to go back to.
    if (pages.isEmpty) _router.go('/');
    if (pages.isEmpty || pages.last.matchedLocation != '/auth') {
      _router.push('/auth');
    }
  }
}
