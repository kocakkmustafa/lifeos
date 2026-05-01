import 'package:flutter/material.dart';

import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';

/// Shared shell for the four detail-flow modals (workout / expense /
/// pomodoro / mood). Drag handle + serif title + scrollable body + sticky
/// action footer.
class BottomSheetModal extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final String saveLabel;
  final VoidCallback? onSave;
  final VoidCallback? onCancel;
  const BottomSheetModal({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.saveLabel = 'Kaydet',
    this.onSave,
    this.onCancel,
  });

  static Future<T?> show<T>(BuildContext context, {required Widget child}) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).extension<LifeOsTheme>()!.bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: AppRadius.radXl),
      ),
      builder: (_) => child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, controller) {
        return Container(
          decoration: BoxDecoration(
            color: t.bgPrimary,
            borderRadius: const BorderRadius.vertical(top: AppRadius.radXl),
          ),
          child: Column(
            children: [
              const SizedBox(height: AppSpace.s2),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: t.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: AppSpace.s3),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpace.s5),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style:
                                  Theme.of(context).textTheme.titleLarge),
                          if (subtitle != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(subtitle!,
                                  style: TextStyle(
                                      fontSize: 13, color: t.inkTertiary)),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 22),
                      tooltip: 'Kapat',
                      onPressed: onCancel ?? () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.s3),
              const Divider(height: 1),
              Expanded(
                child: SingleChildScrollView(
                  controller: controller,
                  padding: const EdgeInsets.all(AppSpace.s5),
                  child: child,
                ),
              ),
              if (onSave != null)
                Container(
                  decoration: BoxDecoration(
                    color: t.bgPrimary,
                    border: Border(top: BorderSide(color: t.line)),
                  ),
                  padding: const EdgeInsets.fromLTRB(AppSpace.s5,
                      AppSpace.s3, AppSpace.s5, AppSpace.s4),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                          onPressed: onSave, child: Text(saveLabel)),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
