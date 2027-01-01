import 'package:flutter/material.dart';

/// A message that is too long to read in a few seconds, or that the person has
/// to act on: it stays until it is closed (close button or swipe). A text
/// higher than the screen allows scrolls inside the bar.
SnackBar stayingSnackBar(String text, {Color? backgroundColor}) => SnackBar(
  content: StayingContent(text),
  backgroundColor: backgroundColor,
  persist: true,
);

extension SnackBarInPlace on ScaffoldMessengerState {
  /// Shows [bar] in place of the one that stands now. Without this a message
  /// that stays would hold back what comes after it, or be lined up behind
  /// itself.
  void showInPlace(SnackBar bar) {
    removeCurrentSnackBar();
    showSnackBar(bar);
  }
}

/// The text of a message that stays and its close button.
///
/// The button is not the one of `SnackBar.showCloseIcon`: that one has a
/// tooltip, and a tooltip fails on a screen above the router (the start
/// screen), which has no overlay.
class StayingContent extends StatefulWidget {
  const StayingContent(this.text, {super.key});

  final String text;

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
