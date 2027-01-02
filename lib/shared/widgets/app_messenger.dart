import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

/// The app's snack bar messenger. A bar that stays (`persist`) never holds
/// back a later message: it steps aside and comes back when nothing else is
/// shown, until the person closes it (close button, action or swipe).
///
/// * A later message is shown at once; short ones keep Flutter's own order
///   among themselves.
/// * A short bar is never cut off by one that stays: that one waits for it.
/// * `hideCurrentSnackBar()` and `removeCurrentSnackBar()` without a reason of
///   the person make room for the next message; they do not close a bar that
///   stays. [withdraw] and [clearSnackBars] do.
class AppMessenger extends ScaffoldMessenger {
  const AppMessenger({super.key, required super.child});

  @override
  ScaffoldMessengerState createState() => AppMessengerState();
}

typedef _Controller = ScaffoldFeatureController<SnackBar, SnackBarClosedReason>;

class _Shown {
  _Shown(this.bar);

  final SnackBar bar;
  late final _Controller controller;
}

class AppMessengerState extends ScaffoldMessengerState {
  /// The bar that stays and is shown now; then [_short] is empty.
  _Shown? _staying;

  /// The other bars in Flutter's queue, the shown one first.
  final _short = <_Shown>[];

  /// Bars that stay and are not shown now, the next one last.
  final _aside = <SnackBar>[];

  /// Whether [bar] is shown or will come back.
  bool holds(SnackBar bar) =>
      identical(_staying?.bar, bar) || _aside.contains(bar);

  /// Takes [bar] out, wherever it stands.
  void withdraw(SnackBar bar) {
    _aside.remove(bar);
    if (!identical(_staying?.bar, bar)) return;
    _staying = null;
    super.removeCurrentSnackBar();
    _bringBack();
  }

  /// Takes out every bar that stays about [matter] (see [Matter]).
  void withdrawMatter(Object matter) {
    _aside.removeWhere((bar) => _matter(bar) == matter);
    final staying = _staying;
    if (staying != null && _matter(staying.bar) == matter) {
      withdraw(staying.bar);
    }
  }

  Object? _keptThroughSignOut;

  /// The app is about to sign out by itself as part of [matter]: what stays
  /// about it explains that and is kept, until the next sign-in. Null takes
  /// the announcement back (the sign-out did not happen).
  void keepThroughSignOut(Object? matter) => _keptThroughSignOut = matter;

  /// The account changed: the messages that stay were about the one that was
  /// there and go. [keep] (the notice of an ended session) and, on a sign-out
  /// the app announced, its matter remain. Short messages are left alone: they
  /// go by themselves.
  void dropStaying({required bool signedOut, SnackBar? keep}) {
    final kept = signedOut ? _keptThroughSignOut : null;
    _keptThroughSignOut = null;
    bool remains(SnackBar bar) =>
        identical(bar, keep) || (kept != null && _matter(bar) == kept);
    _aside.removeWhere((bar) => !remains(bar));
    final staying = _staying;
    if (staying != null && !remains(staying.bar)) withdraw(staying.bar);
  }

  @override
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBar(
    SnackBar snackBar, {
    AnimationStyle? snackBarAnimationStyle,
  }) {
    final staying = _staying;
    if (snackBar.persist) {
      // Of two about one matter, or with the same words, the newer one stays.
      _aside.removeWhere((bar) => _replaces(snackBar, bar));
      // Behind short ones, which keep their time.
      if (_short.isNotEmpty) {
        _aside.add(snackBar);
        return _short.last.controller;
      }
      if (staying != null && !_replaces(snackBar, staying.bar)) {
        _aside.add(staying.bar);
      }
      _empty();
      return _show(snackBar, snackBarAnimationStyle);
    }
    if (staying != null) {
      _aside.add(staying.bar);
      _empty();
    }
    return _show(snackBar, snackBarAnimationStyle);
  }

  @override
  void hideCurrentSnackBar({
    SnackBarClosedReason reason = SnackBarClosedReason.hide,
  }) {
    if (_staying == null) {
      super.hideCurrentSnackBar(reason: reason);
    } else if (reason != SnackBarClosedReason.hide) {
      // At once: nothing may line up behind a bar that is on its way out.
      removeCurrentSnackBar(reason: reason);
    }
  }

  @override
  void removeCurrentSnackBar({
    SnackBarClosedReason reason = SnackBarClosedReason.remove,
  }) {
    if (_staying != null) {
      if (reason == SnackBarClosedReason.remove) return;
      _staying = null;
    } else if (_short.isNotEmpty) {
      _short.removeAt(0);
    }
    super.removeCurrentSnackBar(reason: reason);
    _bringBack();
  }

  @override
  void clearSnackBars() {
    _aside.clear();
    _empty();
  }

  /// Empties Flutter's queue at once.
  void _empty() {
    final staying = _staying != null;
    _staying = null;
    _short.clear();
    // With a bar that stays there is nothing queued behind it.
    if (!staying) super.clearSnackBars();
    super.removeCurrentSnackBar();
  }

  _Controller _show(SnackBar bar, [AnimationStyle? style]) {
    final shown = _Shown(bar);
    // Noted first: Flutter may call back into this state while it shows.
    if (bar.persist) {
      _staying = shown;
    } else {
      _short.add(shown);
    }
    shown.controller = super.showSnackBar(bar, snackBarAnimationStyle: style);
    unawaited(
      shown.controller.closed.then((_) {
        if (identical(_staying, shown)) _staying = null;
        _short.remove(shown);
        _bringBack();
      }),
    );
    return shown.controller;
  }

  /// After the calls of this moment, so that a newer message comes first.
  void _bringBack() {
    if (_aside.isEmpty) return;
    scheduleMicrotask(() {
      if (!mounted || _aside.isEmpty) return;
      if (_staying != null || _short.isNotEmpty) return;
      _show(_aside.removeLast());
    });
  }

  static bool _replaces(SnackBar newer, SnackBar older) {
    final matter = _matter(newer);
    final words = _words(newer);
    return identical(newer, older) ||
        (matter != null && matter == _matter(older)) ||
        (words != null && words == _words(older));
  }

  static Object? _matter(SnackBar bar) => switch (bar.content) {
    StayingContent(:final matter) => matter,
    _ => null,
  };

  /// The words of a message. Null for another bar with a button: its button
  /// is its own (two undos that read alike undo two things).
  static String? _words(SnackBar bar) => switch (bar.content) {
    StayingContent(:final text) => text,
    Text(:final data) when bar.action == null => data,
    _ => null,
  };
}
