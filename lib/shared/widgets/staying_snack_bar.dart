import 'package:flutter/material.dart';
import 'package:lifeos/shared/widgets/app_messenger.dart';

/// What a message that stays is about. A newer message about the same matter
/// takes its place, and [MattersSettled.settle] takes it out for good. One
/// record of a matter is `(matter, id)`.
enum Matter {
  accountDeletion,
  guestErase,
  signIn,
  sync,
  syncBackups,
  connection,
  appLock,
  notices,
  healthReport,
  brainSetup,
  aiCapture,
  purchase,
  backupRestore,
  dataReset,
  templateAdd,
  guestMemory,
  correctionRules,
}

extension MattersSettled on ScaffoldMessengerState {
  /// See [AppMessengerState.keepThroughSignOut].
  void keepThroughSignOut(Object? matter) {
    final messenger = this;
    if (messenger is AppMessengerState) messenger.keepThroughSignOut(matter);
  }

  /// [matter] is answered (it worked, or another answer is shown): what still
  /// stays about it does not come back.
  void settle(Object matter) {
    final messenger = this;
    if (messenger is AppMessengerState) messenger.withdrawMatter(matter);
  }
}

/// A message that is too long to read in a few seconds, or that the person has
/// to act on: it stays until it is closed (close button or swipe). A text
/// higher than the screen allows scrolls inside the bar.
SnackBar stayingSnackBar(
  String text, {
  required Object matter,
  Color? backgroundColor,
}) => SnackBar(
  content: StayingContent(text, matter: matter),
  backgroundColor: backgroundColor,
  persist: true,
);

/// The text of a message that stays and its close button.
///
/// The button is not the one of `SnackBar.showCloseIcon`: that one has a
/// tooltip, and a tooltip fails on a screen above the router (the start
/// screen), which has no overlay.
class StayingContent extends StatefulWidget {
  const StayingContent(this.text, {this.matter, super.key});

  final String text;

  /// See [Matter].
  final Object? matter;

  @override
  State<StayingContent> createState() => _StayingContentState();
}

class _StayingContentState extends State<StayingContent> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final free =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: free * 0.4),
            child: Scrollbar(
              controller: _scroll,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scroll,
                child: Semantics(liveRegion: true, child: Text(widget.text)),
              ),
            ),
          ),
        ),
        IconButton(
          key: const Key('stayingSnackBarClose'),
          icon: Icon(
            Icons.close,
            semanticLabel: MaterialLocalizations.of(context).closeButtonLabel,
          ),
          color:
              theme.snackBarTheme.closeIconColor ??
              theme.colorScheme.onInverseSurface,
          onPressed: () => ScaffoldMessenger.of(
            context,
          ).hideCurrentSnackBar(reason: SnackBarClosedReason.dismiss),
        ),
      ],
    );
  }
}
