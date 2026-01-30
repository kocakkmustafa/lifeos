import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/supabase_service.dart';
import '../../core/services/sync_service.dart';
import '../../core/storage/hive_service.dart';
import '../common/back_fab.dart';
import '../common/bottom_nav_bar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _syncEnabled = false;

  @override
  void initState() {
    super.initState();
    final meta = HiveService.readAppMeta() ?? {};
    _syncEnabled = meta['syncEnabled'] as bool? ?? false;
  }

  @override
  Widget build(BuildContext context) {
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
          _syncSection(context),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              title: const Text('Manage categories'),
              subtitle: const Text('Add or edit categories and entries'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/categories'),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Backup / Export',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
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
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              title: const Text('Show number of saved entries'),
              trailing: Text('${HiveService.entryIds().length}'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(),
      floatingActionButton: const AppBackFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }

  Widget _syncSection(BuildContext context) {
    final meta = HiveService.readAppMeta() ?? {};
    final lastSync = meta['lastSyncAtEpochMs'] as int?;
    final logs = HiveService.readSyncLogs();
    final status = meta['syncStatus'] as String? ?? 'idle';
    final lastError = meta['lastSyncError'] as String?;
    final isConfigured = SupabaseService.isConfigured;
    final user = isConfigured ? SupabaseService.client.auth.currentUser : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cloud Sync',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              lastSync == null
                  ? 'Last sync: never'
                  : 'Last sync: ${_formatDateTime(lastSync)}',
            ),
            const SizedBox(height: 4),
            Text('Status: $status'),
            if (lastError != null && lastError.isNotEmpty)
              Text('Error: $lastError', style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Enable cloud sync'),
              value: _syncEnabled,
              onChanged: (value) async {
                if (value && !isConfigured) {
                  _showSnack(context, 'Set Supabase URL & anon key first.');
                  return;
                }
                setState(() => _syncEnabled = value);
                await SyncService.setEnabled(value);
                if (value) {
                  if (user == null) {
                    await _promptEmailLogin(context);
                  }
                  await SyncService.startBackground();
                } else {
                  SyncService.stopBackground();
                }
              },
            ),
            const SizedBox(height: 8),
            if (isConfigured)
              Row(
                children: [
                  FilledButton(
                    onPressed: user == null
                        ? null
                        : () async {
                            await SyncService.syncNow();
                            setState(() {});
                          },
                    child: const Text('Sync Now'),
                  ),
                  const SizedBox(width: 10),
                  if (user == null)
                    TextButton(
                      onPressed: () => _promptEmailLogin(context),
                      child: const Text('Sign in'),
                    )
                  else
                    TextButton(
                      onPressed: () async {
                        await SupabaseService.client.auth.signOut();
                        setState(() {});
                      },
                      child: const Text('Sign out'),
                    ),
                  const SizedBox(width: 10),
                  DropdownButton<Duration>(
                    value: const Duration(minutes: 1),
                    items: const [
                      DropdownMenuItem(
                        value: Duration(minutes: 1),
                        child: Text('1 min'),
                      ),
                      DropdownMenuItem(
                        value: Duration(minutes: 5),
                        child: Text('5 min'),
                      ),
                      DropdownMenuItem(
                        value: Duration(minutes: 15),
                        child: Text('15 min'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      SyncService.setInterval(value);
                    },
                  ),
                ],
              ),
            const SizedBox(height: 8),
            const Text('Sync logs'),
            const SizedBox(height: 6),
            if (logs.isEmpty)
              const Text('No logs yet.')
            else
              ...logs.take(5).map((log) => Text(
                    '${_formatDateTime(log['at'] as int? ?? 0)} • ${log['status']}'
                    '${log['message'] != null ? ' • ${log['message']}' : ''}',
                    style: const TextStyle(fontSize: 12),
                  )),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(int epochMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
  }

  Future<void> _promptEmailLogin(BuildContext context) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign in'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Send magic link'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final email = controller.text.trim();
    if (email.isEmpty) return;
    await SupabaseService.client.auth.signInWithOtp(email: email);
    _showSnack(context, 'Check your email for the magic link.');
  }

  void _showSnack(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
