import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/app_refresh.dart';
import '../../core/services/sync_service.dart';
import '../../core/services/theme_mode_provider.dart';
import '../../core/services/diagnostics_settings_provider.dart';
import '../../core/health/logging_policy.dart';
import '../../core/storage/hive_service.dart';
import '../settings/settings_state.dart';
import '../home/presentation/home_card_visibility_provider.dart';
import '../profile/widgets/cloud_sync_section.dart';
import '../../core/database/secure_wipe_service.dart';
import '../debug/debug_security_panel.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(appRefreshProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle('Appearance'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Theme'),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(value: ThemeMode.system, label: Text('System')),
                      ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                      ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (values) {
                      ref.read(themeModeProvider.notifier).setThemeMode(values.first);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Profile'),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('User Identity'),
              subtitle: const Text('Edit your personal information'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/identity'),
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Account & Sync'),
          const SizedBox(height: 8),
          const CloudSyncSection(),
          const SizedBox(height: 16),
          _sectionTitle('Data'),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Clear local cache'),
              subtitle: const Text('Clears Hive cache for current mode'),
              trailing: const Icon(Icons.delete_outline),
              onTap: () => _confirmClearCache(context, ref),
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Security'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.lock_outline, color: Colors.green),
                  title: Text('Local Storage'),
                  trailing: Text('Encrypted (AES-256)', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_forever_outlined, color: Colors.red),
                  title: const Text('Reset Local Data', style: TextStyle(color: Colors.red)),
                  subtitle: const Text('Destructive: Clears all local data & keys'),
                  onTap: () => _handleSecureWipe(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Manage'),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Manage trackers'),
              subtitle: const Text('Add or edit trackers and entries'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/trackers'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Health Logs'),
              subtitle: const Text('View recent health logs'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/health-logs'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Archive Center'),
              subtitle: const Text('Manage archived categories'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/archive-center'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Privacy & Data'),
              subtitle: const Text('How LifeOS handles your data'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/privacy'),
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Diagnostics'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Log verbosity',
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
                    selected: {ref.watch(diagnosticsVerbosityProvider)},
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
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Export Diagnostics'),
              subtitle: const Text('Generate a support bundle'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/diagnostics'),
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Motion'),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              title: const Text('Reduce Motion'),
              subtitle: const Text('Reduce or disable animations'),
              value: ref.watch(reduceMotionProvider),
              onChanged: (value) =>
                  ref.read(reduceMotionProvider.notifier).setEnabled(value),
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Home Cards'),
          const SizedBox(height: 8),
          _homeCardToggles(ref),
          const SizedBox(height: 16),
          _sectionTitle('Advanced'),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Reset onboarding'),
              subtitle: const Text('Show onboarding on next launch'),
              trailing: const Icon(Icons.restart_alt),
              onTap: () => _confirmResetOnboarding(context),
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Backup / Export'),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Export data'),
              subtitle: const Text('Export entries as CSV or JSON'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/export'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Copy all data as JSON'),
              subtitle: const Text('Copies Hive data to clipboard (pretty JSON).'),
              trailing: const Icon(Icons.copy),
              onTap: () async {
                final data = HiveService.exportAll();
                final pretty = const JsonEncoder.withIndent('  ').convert(data);
                await Clipboard.setData(ClipboardData(text: pretty));

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Copied ✅')),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Backup & Restore'),
              subtitle: const Text('Export or restore full local data'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/backup'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Show number of saved entries'),
              trailing: Text('${HiveService.entryIds().length}'),
            ),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: 16),
            _sectionTitle('Debug'),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                title: const Text('MVP Gate Debug'),
                trailing: const Icon(Icons.bug_report),
                onTap: () => context.push('/debug/mvp-gate'),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                title: const Text('Trigger test error'),
                subtitle: const Text('Debug only – verify app health logging'),
                trailing: const Icon(Icons.warning_amber),
                onTap: () {
                  Future.microtask(() {
                    throw Exception('Test error from Settings');
                  });
                },
              ),
            ),
          ],
          const SizedBox(height: 32),
          Center(
            child: GestureDetector(
              onLongPress: () {
                if (kDebugMode) {
                  showDialog(context: context, builder: (ctx) => const DebugSecurityPanel());
                }
              },
              child: const Text(
                'Version 1.2.0 • LifeOS',
                style: TextStyle(color: Colors.white24, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
    );
  }

  Widget _homeCardToggles(WidgetRef ref) {
    final visibility = ref.watch(homeCardVisibilityProvider);
    return Column(
      children: [
        Card(
          child: SwitchListTile(
            title: const Text('Finance'),
            value: visibility.finance,
            onChanged: (value) => ref
                .read(homeCardVisibilityProvider.notifier)
                .update(visibility.copyWith(finance: value)),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: SwitchListTile(
            title: const Text('Health'),
            value: visibility.health,
            onChanged: (value) => ref
                .read(homeCardVisibilityProvider.notifier)
                .update(visibility.copyWith(health: value)),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: SwitchListTile(
            title: const Text('Education'),
            value: visibility.education,
            onChanged: (value) => ref
                .read(homeCardVisibilityProvider.notifier)
                .update(visibility.copyWith(education: value)),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: SwitchListTile(
            title: const Text('Life'),
            value: visibility.life,
            onChanged: (value) => ref
                .read(homeCardVisibilityProvider.notifier)
                .update(visibility.copyWith(life: value)),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmResetOnboarding(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset onboarding?'),
        content: const Text('Onboarding will show again next launch.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await HiveService.writeOnboardingCompleted(false);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Onboarding will show next launch')),
    );
  }

  Future<void> _confirmClearCache(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear local cache?'),
        content: const Text(
          'This will clear local Hive data and re-sync from Supabase (if enabled).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await HiveService.clearLocalCache();
    await SyncService.syncNow();
    ref.read(appRefreshProvider.notifier).bump();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Local cache cleared')),
      );
    }
  }

  Future<void> _handleSecureWipe(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Full Data Wipe?'),
        content: const Text(
          'This will permanently delete ALL local health, education, and finance data. '
          'You will be returned to onboarding.',
          style: TextStyle(color: Colors.red),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('WIPE EVERYTHING'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (!context.mounted) return;
      // Secondary confirmation for production safety
      final typeReset = await showDialog<String>(
        context: context,
        builder: (ctx) {
          final controller = TextEditingController();
          return AlertDialog(
            title: const Text('Confirm Action'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Type "RESET" to confirm:'),
                TextField(controller: controller, autofocus: true),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.pop(ctx, controller.text), child: const Text('Confirm')),
            ],
          );
        },
      );

      if (typeReset == 'RESET') {
        await SecureWipeService.wipeAllData();
        if (!context.mounted) return;
        context.go('/'); // Return to start
      }
    }
  }
}
