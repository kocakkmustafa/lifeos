import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/auth_service.dart';

import '../../core/services/app_refresh.dart';
import '../../core/services/sync_service.dart';
import '../../core/services/sync_enabled_provider.dart';
import '../../core/services/theme_mode_provider.dart';
import '../../core/storage/hive_service.dart';
import '../auth/auth_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(appRefreshProvider);
    final themeMode = ref.watch(themeModeProvider);
    final scopedMeta = HiveService.readScopedMeta();
    final lastSync = scopedMeta['lastSyncAtEpochMs'] as int?;
    final authService = ref.watch(authServiceProvider);
    final user = authService.currentUser;
    final syncEnabled = ref.watch(syncEnabledProvider);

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
          _sectionTitle('Account & Sync'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user == null ? 'Mode: Guest' : 'Signed in: ${user.email ?? '-'}'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: user == null ? () => _openAuth(context) : null,
                        child: const Text('Sign in'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: user == null ? () => _openAuth(context) : null,
                        child: const Text('Sign up'),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: user == null
                            ? null
                            : () async {
                        await authService.signOut();
                                await ref
                                    .read(syncEnabledProvider.notifier)
                                    .setEnabled(false);
                                SyncService.stopBackground();
                                ref.read(appRefreshProvider.notifier).bump();
                              },
                        child: const Text('Sign out'),
                      ),
                    ],
                  ),
                  if (user != null) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Enable sync'),
                      value: syncEnabled,
                      onChanged: (value) async {
                        await ref.read(syncEnabledProvider.notifier).setEnabled(value);
                        if (value) {
                          await SyncService.startBackground();
                          await SyncService.syncNow();
                        } else {
                          SyncService.stopBackground();
                        }
                        ref.read(appRefreshProvider.notifier).bump();
                      },
                    ),
                    if (syncEnabled)
                      Text(
                        lastSync == null ? 'Last sync: never' : 'Last sync: ${_formatDateTime(lastSync)}',
                      ),
                  ],
                ],
              ),
            ),
          ),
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
          const SizedBox(height: 16),
          _sectionTitle('Backup / Export'),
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

  String _formatDateTime(int epochMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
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

  void _openAuth(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
  }
}
