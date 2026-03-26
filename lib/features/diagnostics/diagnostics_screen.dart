import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/common/back_fab.dart';
import 'package:lifeos/features/diagnostics/presentation/diagnostics_provider.dart';

class DiagnosticsScreen extends ConsumerWidget {
  const DiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(diagnosticsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnostics'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'This file contains technical info and recent logs to help troubleshoot issues.',
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: state.isBusy
                ? null
                : () async {
                    final path = await ref
                        .read(diagnosticsProvider.notifier)
                        .exportBundle();
                    if (!context.mounted) return;
                    if (path == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Export failed')),
                      );
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Diagnostics exported')),
                    );
                  },
            child: Text(state.isBusy ? 'Generating...' : 'Generate & Export'),
          ),
          if (state.lastPath != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Last generated',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(state.lastPath!),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: state.lastPath!),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Path copied')),
                        );
                      },
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy path'),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (state.error != null) ...[
            const SizedBox(height: 8),
            StateView.error(
              title: 'Export failed',
              message: state.error!,
            ),
          ],
        ],
      ),
      floatingActionButton: const AppBackFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }
}
