import 'package:flutter/material.dart';

class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.isLoading = false,
  });

  factory StateView.loading({
    String title = 'Loading',
    String message = 'Please wait...',
  }) {
    return StateView(title: title, message: message, isLoading: true);
  }

  factory StateView.empty({
    String title = 'Nothing here yet',
    String message = 'No data found for this view.',
    IconData icon = Icons.inbox_outlined,
  }) {
    return StateView(
      title: title,
      message: message,
      icon: Icon(icon, size: 32),
    );
  }

  factory StateView.error({
    String title = 'Something went wrong',
    String message = 'Please try again.',
    IconData icon = Icons.error_outline,
  }) {
    return StateView(
      title: title,
      message: message,
      icon: Icon(icon, size: 32),
    );
  }

  final String title;
  final String message;
  final Widget? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading) const CircularProgressIndicator(),
              if (!isLoading && icon != null) icon!,
              if (isLoading || icon != null) const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
