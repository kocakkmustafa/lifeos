import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppBackFab extends StatelessWidget {
  const AppBackFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: null,
      icon: const Icon(Icons.arrow_back),
      label: const Text('Back'),
      onPressed: () {
        final nav = Navigator.of(context);
        if (nav.canPop()) {
          nav.maybePop();
        } else {
          context.go('/home');
        }
      },
    );
  }
}
