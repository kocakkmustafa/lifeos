import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/features/auth/auth_failure_message.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/app_messenger.dart';

/// L2-121: the message that the server ended this phone's session. It stays
/// until it is read or somebody signs in: the account's records are out of
/// view until then.
class SessionEndedNotice {
  SessionEndedNotice(this._router);

  final GoRouter _router;
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _open;
  ScaffoldMessengerState? _messenger;

  /// The notice while it is up, also when a newer message is in front of it.
  SnackBar? bar;

  /// False while the start screen holds the router back. A sign-in opened then
  /// would be the only page of the app, with nothing to go back to.
  bool get canShow => _router.routerDelegate.currentConfiguration.isNotEmpty;

  void show(ScaffoldMessengerState messenger, AppLocalizations loc) {
    // First in the queue, so that [close] always closes this one.
    messenger
      ..clearSnackBars()
      ..removeCurrentSnackBar();
    _messenger = messenger;
    final notice = bar = SnackBar(
      content: Text(authFailureMessage(loc, AuthFailureKind.sessionEnded)),
      action: SnackBarAction(label: loc.authSignIn, onPressed: _signIn),
    );
    final shown = _open = messenger.showSnackBar(notice);
    shown.closed.then((_) {
      if (identical(_open, shown)) _open = null;
    });
  }

  /// Somebody signed in: the message would no longer be true.
  void close() {
    final notice = bar;
    final shown = _open;
    final messenger = _messenger;
    bar = null;
    _open = null;
    if (notice == null) return;
    if (messenger is AppMessengerState) {
      if (messenger.mounted) messenger.withdraw(notice);
    } else {
      shown?.close();
    }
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
