import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/diagnostics_settings_provider.dart';
import 'package:lifeos/core/health/logging_policy.dart';

class PrivacyDataScreen extends ConsumerWidget {
  const PrivacyDataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verbosity = ref.watch(diagnosticsVerbosityProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Data'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section(
            title: 'Your Data',
            body: const [
              'LifeOS stores your data primarily on your device.',
              'Entries, categories, plans, and notes are saved locally using app storage.',
              'No data is sold or shared with third parties.',
            ],
          ),
          _section(
            title: 'Sync (Optional)',
            body: const [
              'If you enable sync, your data is copied to your cloud account to keep devices in sync.',
              'Sync conflicts are resolved safely to avoid data loss.',
              'You can use LifeOS without enabling sync.',
            ],
          ),
          _section(
            title: 'Backup & Export',
            body: const [
              'You can export your data at any time.',
              'Backup files are saved locally and fully controlled by you.',
              'Exported files may contain sensitive information.',
            ],
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Logs & Diagnostics',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'LifeOS keeps technical logs on your device to help diagnose issues.',
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Logs do not include personal content unless required for debugging.',
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Diagnostics logs',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<LogVerbosity>(
                    segments: const [
                      ButtonSegment(
                        value: LogVerbosity.quiet,
                        label: Text('Quiet'),
                      ),
                      ButtonSegment(
                        value: LogVerbosity.normal,
                        label: Text('Normal'),
                      ),
                      ButtonSegment(
                        value: LogVerbosity.verbose,
                        label: Text('Verbose'),
                      ),
                    ],
                    selected: {verbosity},
                    onSelectionChanged: (value) {
                      ref
                          .read(diagnosticsVerbosityProvider.notifier)
                          .setVerbosity(value.first);
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Quiet logs only warnings and errors. Verbose adds more detail for support.',
                  ),
                ],
              ),
            ),
          ),
          _section(
            title: 'Your Control',
            body: const [
              'Delete or archive data anytime',
              'Export or restore your data',
              'Disable sync',
              'Clear logs',
            ],
            bullets: true,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Privacy Policy',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => _showPrivacyPolicyPlaceholder(context),
                    child: const Text('View Privacy Policy'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({
    required String title,
    required List<String> body,
    bool bullets = false,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            ...body.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(bullets ? '• $line' : line),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPrivacyPolicyPlaceholder(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const Text(
          'Privacy Policy URL will be added before store release.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
