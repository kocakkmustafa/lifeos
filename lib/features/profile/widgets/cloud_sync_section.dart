import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/app_refresh.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/sync_service.dart';
import '../../../core/services/sync_enabled_provider.dart';
import '../../../core/storage/hive_service.dart';

class CloudSyncSection extends ConsumerStatefulWidget {
  const CloudSyncSection({super.key});

  @override
  ConsumerState<CloudSyncSection> createState() => _CloudSyncSectionState();
}

class _CloudSyncSectionState extends ConsumerState<CloudSyncSection> {
  bool _signingOut = false;

  @override
  Widget build(BuildContext context) {
    ref.watch(appRefreshProvider);
    final authService = ref.watch(authServiceProvider);
    final user = authService.currentUser;
    final syncEnabled = ref.watch(syncEnabledProvider);
    final scopedMeta = HiveService.readScopedMeta();
    final lastSync = scopedMeta['lastSyncAtEpochMs'] as int?;
    final syncStatus = scopedMeta['syncStatus'] as String?;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // --- Offline / Guest Mode ---
    if (user == null) {
      return Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: colorScheme.primary.withOpacity(0.3),
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.push('/auth'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.cloud_upload_outlined,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Back up your data',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Sign in to sync across devices',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // --- Logged-in Mode ---
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status indicator
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: syncEnabled
                        ? Colors.green
                        : colorScheme.onSurfaceVariant.withOpacity(0.4),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  syncEnabled ? 'Sync Active' : 'Sync Paused',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: syncEnabled ? Colors.green : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              user.email ?? 'Signed in',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),

            // Sync toggle
            const SizedBox(height: 4),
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

            // Last sync info
            if (syncEnabled && lastSync != null) ...[
              Text(
                'Last sync: ${_formatDateTime(lastSync)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (syncStatus == 'error') ...[
                const SizedBox(height: 4),
                Text(
                  'Last sync failed – will retry automatically',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ],
            ],

            // Sign out button
            const Divider(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _signingOut ? null : () => _handleSignOut(),
                icon: _signingOut
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.logout, size: 18),
                label: Text(_signingOut ? 'Signing out…' : 'Sign out'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSignOut() async {
    setState(() => _signingOut = true);
    try {
      // Stop sync service first
      SyncService.stopBackground();
      await ref.read(syncEnabledProvider.notifier).setEnabled(false);

      // Sign out from Supabase (local Hive data is preserved)
      final authService = ref.read(authServiceProvider);
      await authService.signOut();

      // Refresh UI
      ref.read(appRefreshProvider.notifier).bump();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign-out failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  String _formatDateTime(int epochMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
  }
}
