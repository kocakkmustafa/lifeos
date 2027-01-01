import 'package:flutter/material.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_message.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

/// LIFE-177 dilim 3: the one place a failure is shown to the user. Mapper text
/// (what happened / is the data safe / what to do) first; the raw cause only
/// inside a collapsed, copyable "Details" field.
class FailureDetailBlock extends StatefulWidget {
  const FailureDetailBlock({
    super.key,
    required this.failure,
    this.style,
    this.textAlign,
    this.message,
  });

  final AppFailure failure;

  /// Optional screen-specific headline; replaces the mapper text when given.
  /// The raw cause still shows only under "Details".
  final String? message;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  State<FailureDetailBlock> createState() => _FailureDetailBlockState();
}

class _FailureDetailBlockState extends State<FailureDetailBlock> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final message =
        widget.message ?? appFailureMessage(l10n, widget.failure).toString();
    final detail = widget.failure.detail;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          message,
          key: const ValueKey('failure-message'),
          style: widget.style,
          textAlign: widget.textAlign,
        ),
        if (detail.isNotEmpty) ...[
          TextButton(
            key: const ValueKey('failure-details-toggle'),
            onPressed: () => setState(() => _open = !_open),
            child: Text(l10n.appFailureDetailsLabel),
          ),
          if (_open)
            SelectableText(
              detail,
              key: const ValueKey('failure-details-raw'),
              style: widget.style,
            ),
        ],
      ],
    );
  }
}

/// Snack bar with the mapper text; the raw cause opens in a copyable dialog
/// behind the "Details" action (a snack bar cannot fold).
SnackBar failureSnackBar(
  BuildContext context,
  AppFailure failure, {
  Color? backgroundColor,
  String? message,
  Object? matter,
}) {
  final l10n = AppLocalizations.of(context)!;
  final detail = failure.detail;
  return SnackBar(
    behavior: SnackBarBehavior.floating,
    backgroundColor: backgroundColor,
    content: StayingContent(
      message ?? appFailureMessage(l10n, failure).toString(),
      matter: matter,
    ),
    // What happened, whether the data is safe and what to do: too long to be
    // read in four seconds.
    persist: true,
    action: detail.isEmpty
        ? null
        : SnackBarAction(
            label: l10n.appFailureDetailsLabel,
            onPressed: () {
              if (!context.mounted) return;
              showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l10n.appFailureDetailsLabel),
                  content: SingleChildScrollView(
                    child: SelectableText(
                      detail,
                      key: const ValueKey('failure-details-raw'),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: Text(
                        MaterialLocalizations.of(ctx).closeButtonLabel,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
  );
}
