import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/services/theme_mode_provider.dart';
import 'package:lifeos/core/services/diagnostics_settings_provider.dart';
import 'package:lifeos/core/health/logging_policy.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/home/presentation/home_card_visibility_provider.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(appRefreshProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Settings',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: MarbleBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              _sectionTitle('Appearance'),
              const SizedBox(height: 8),
              GlassCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Theme', style: TextStyle(color: Colors.white)),
                    const SizedBox(height: 12),
                    SegmentedButton<ThemeMode>(
                      style: ButtonStyle(
                        foregroundColor:
                            WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) {
                            return Colors.white;
                          }
                          return Colors.white70;
                        }),
                        backgroundColor:
                            WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) {
                            return GlassTheme.accentGreen
                                .withValues(alpha: 0.3);
                          }
                          return Colors.transparent;
                        }),
                      ),
                      segments: const [
                        ButtonSegment(
                            value: ThemeMode.system, label: Text('System')),
                        ButtonSegment(
                            value: ThemeMode.light, label: Text('Light')),
                        ButtonSegment(
                            value: ThemeMode.dark, label: Text('Dark')),
                      ],
                      selected: {themeMode},
                      onSelectionChanged: (values) {
                        ref
                            .read(themeModeProvider.notifier)
                            .setThemeMode(values.first);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _sectionTitle('Profile'),
              const SizedBox(height: 8),
              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_rounded,
                          color: GlassTheme.primary),
                      title: const Text('Profil',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text('Kisisel bilgiler, hedefler ve tercihler',
                          style: TextStyle(color: Colors.white54)),
                      trailing:
                          const Icon(Icons.chevron_right, color: Colors.white54),
                      onTap: () => context.push('/settings/profile'),
                    ),
                    const Divider(height: 1, color: Colors.white12),
                    ListTile(
                      leading: const Icon(Icons.person_outline,
                          color: GlassTheme.accentOrange),
                      title: const Text('User Identity',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text('Edit your personal information',
                          style: TextStyle(color: Colors.white54)),
                      trailing:
                          const Icon(Icons.chevron_right, color: Colors.white54),
                      onTap: () => context.push('/settings/identity'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.psychology_outlined,
                          color: GlassTheme.accentGreen),
                      title: const Text('Mentor Persona',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text('Choose your AI coach tone',
                          style: TextStyle(color: Colors.white54)),
                      trailing: const Icon(Icons.chevron_right,
                          color: Colors.white54),
                      onTap: () => context.push('/settings/mentor-persona'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.memory_outlined,
                          color: GlassTheme.accentGreen),
                      title: const Text('AI Memory',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text(
                          'Long-term facts the AI remembers about you',
                          style: TextStyle(color: Colors.white54)),
                      trailing: const Icon(Icons.chevron_right,
                          color: Colors.white54),
                      onTap: () => context.push('/settings/ai-memory'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.rule_folder_outlined,
                          color: GlassTheme.accentOrange),
                      title: const Text('Finance Rules',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text(
                          'Auto-categorise transactions (merchant → category)',
                          style: TextStyle(color: Colors.white54)),
                      trailing: const Icon(Icons.chevron_right,
                          color: Colors.white54),
                      onTap: () => context.push('/settings/finance-rules'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.family_restroom_outlined,
                          color: GlassTheme.accentOrange),
                      title: const Text('Household',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text(
                          'Share modules with a partner or family member',
                          style: TextStyle(color: Colors.white54)),
                      trailing: const Icon(Icons.chevron_right,
                          color: Colors.white54),
                      onTap: () => context.push('/settings/household'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _sectionTitle('Account & Sync'),
              const SizedBox(height: 8),
              const GlassCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  title: Text('Cloud Sync',
                      style: TextStyle(color: Colors.white)),
                  subtitle: Text('Coming soon',
                      style: TextStyle(color: Colors.white38)),
                  leading:
                      Icon(Icons.cloud_outlined, color: Colors.white38),
                  trailing:
                      Icon(Icons.lock_outline, color: Colors.white24),
                  onTap: null,
                ),
              ),
              const SizedBox(height: 24),
              _sectionTitle('Data'),
              const SizedBox(height: 8),
              GlassCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  title: const Text('Clear local cache',
                      style: TextStyle(color: Colors.white)),
                  subtitle: const Text('Clears Hive cache for current mode',
                      style: TextStyle(color: Colors.white54)),
                  trailing:
                      const Icon(Icons.delete_outline, color: Colors.white54),
                  onTap: () => _confirmClearCache(context, ref),
                ),
              ),
              const SizedBox(height: 24),
              _sectionTitle('Security'),
              const SizedBox(height: 8),
              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    const ListTile(
                      leading: Icon(Icons.lock_outline,
                          color: GlassTheme.accentGreen),
                      title: Text('Local Storage',
                          style: TextStyle(color: Colors.white)),
                      trailing: Text('Encrypted (AES-256)',
                          style: TextStyle(
                              color: GlassTheme.accentGreen,
                              fontWeight: FontWeight.bold)),
                    ),
                    const Divider(height: 1, color: Colors.white12),
                    ListTile(
                      leading: const Icon(Icons.delete_forever_outlined,
                          color: Colors.redAccent),
                      title: const Text('Reset Local Data',
                          style: TextStyle(color: Colors.redAccent)),
                      subtitle: const Text(
                          'Destructive: Clears all local data & keys',
                          style: TextStyle(color: Colors.white54)),
                      onTap: () => _handleSecureWipe(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _sectionTitle('Manage'),
              const SizedBox(height: 8),
              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Manage trackers',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text('Add or edit trackers and entries',
                          style: TextStyle(color: Colors.white54)),
                      trailing: const Icon(Icons.chevron_right,
                          color: Colors.white54),
                      onTap: () => context.push('/trackers'),
                    ),
                    const Divider(height: 1, color: Colors.white12),
                    ListTile(
                      title: const Text('Health Logs',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text('View recent health logs',
                          style: TextStyle(color: Colors.white54)),
                      trailing: const Icon(Icons.chevron_right,
                          color: Colors.white54),
                      onTap: () => context.push('/settings/health-logs'),
                    ),
                    const Divider(height: 1, color: Colors.white12),
                    ListTile(
                      title: const Text('Archive Center',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text('Manage archived categories',
                          style: TextStyle(color: Colors.white54)),
                      trailing: const Icon(Icons.chevron_right,
                          color: Colors.white54),
                      onTap: () => context.push('/settings/archive-center'),
                    ),
                    const Divider(height: 1, color: Colors.white12),
                    ListTile(
                      title: const Text('Privacy & Data',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text('How LifeOS handles your data',
                          style: TextStyle(color: Colors.white54)),
                      trailing: const Icon(Icons.chevron_right,
                          color: Colors.white54),
                      onTap: () => context.push('/settings/privacy'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _sectionTitle('Diagnostics'),
              const SizedBox(height: 8),
              GlassCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Log verbosity',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<LogVerbosity>(
                      style: ButtonStyle(
                        foregroundColor:
                            WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) {
                            return Colors.white;
                          }
                          return Colors.white70;
                        }),
                        backgroundColor:
                            WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) {
                            return GlassTheme.accentGreen
                                .withValues(alpha: 0.3);
                          }
                          return Colors.transparent;
                        }),
                      ),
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
                    const SizedBox(height: 12),
                    const Text(
                      'Quiet logs only warnings and errors. Verbose adds more detail for support.',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              GlassCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  title: const Text('Export Diagnostics',
                      style: TextStyle(color: Colors.white)),
                  subtitle: const Text('Generate a support bundle',
                      style: TextStyle(color: Colors.white54)),
                  trailing:
                      const Icon(Icons.chevron_right, color: Colors.white54),
                  onTap: () => context.push('/settings/diagnostics'),
                ),
              ),
              const SizedBox(height: 24),
              _sectionTitle('Motion'),
              const SizedBox(height: 8),
              GlassCard(
                padding: EdgeInsets.zero,
                child: SwitchListTile(
                  title: const Text('Reduce Motion',
                      style: TextStyle(color: Colors.white)),
                  subtitle: const Text('Reduce or disable animations',
                      style: TextStyle(color: Colors.white54)),
                  activeThumbColor: GlassTheme.accentGreen,
                  value: HiveService.readReduceMotion(),
                  onChanged: (value) async {
                    await HiveService.writeReduceMotion(value);
                    (context as Element).markNeedsBuild();
                  },
                ),
              ),
              const SizedBox(height: 24),
              _sectionTitle('Home Cards'),
              const SizedBox(height: 8),
              _homeCardToggles(ref),
              const SizedBox(height: 24),
              _sectionTitle('Advanced'),
              const SizedBox(height: 8),
              GlassCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  title: const Text('Update Setup',
                      style: TextStyle(color: Colors.white)),
                  subtitle: const Text('Reconfigure modules and preferences',
                      style: TextStyle(color: Colors.white54)),
                  trailing:
                      const Icon(Icons.tune_rounded, color: Colors.white54),
                  onTap: () => _openUpdateSetup(context),
                ),
              ),
              const SizedBox(height: 24),
              _sectionTitle('Backup / Export'),
              const SizedBox(height: 8),
              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Export data',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text('Export entries as CSV or JSON',
                          style: TextStyle(color: Colors.white54)),
                      trailing: const Icon(Icons.chevron_right,
                          color: Colors.white54),
                      onTap: () => context.push('/settings/export'),
                    ),
                    const Divider(height: 1, color: Colors.white12),
                    ListTile(
                      title: const Text('Copy all data as JSON',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text(
                          'Copies Hive data to clipboard (pretty JSON).',
                          style: TextStyle(color: Colors.white54)),
                      trailing: const Icon(Icons.copy, color: Colors.white54),
                      onTap: () async {
                        final data = HiveService.exportAll();
                        final pretty =
                            const JsonEncoder.withIndent('  ').convert(data);
                        await Clipboard.setData(ClipboardData(text: pretty));

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Copied ✅')),
                          );
                        }
                      },
                    ),
                    const Divider(height: 1, color: Colors.white12),
                    ListTile(
                      title: const Text('Backup & Restore',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text('Export or restore full local data',
                          style: TextStyle(color: Colors.white54)),
                      trailing: const Icon(Icons.chevron_right,
                          color: Colors.white54),
                      onTap: () => context.push('/settings/backup'),
                    ),
                    const Divider(height: 1, color: Colors.white12),
                    ListTile(
                      title: const Text('Show number of saved entries',
                          style: TextStyle(color: Colors.white)),
                      trailing: Text('${HiveService.entryIds().length}',
                          style: const TextStyle(color: Colors.white54)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              const Center(
                child: Text(
                  'Version 1.2.0 • LifeOS',
                  style: TextStyle(color: Colors.white30, fontSize: 12),
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: GlassTheme.accentGreen,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _homeCardToggles(WidgetRef ref) {
    final visibility = ref.watch(homeCardVisibilityProvider);
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('Finance', style: TextStyle(color: Colors.white)),
            activeThumbColor: GlassTheme.accentGreen,
            value: visibility.finance,
            onChanged: (value) => ref
                .read(homeCardVisibilityProvider.notifier)
                .update(visibility.copyWith(finance: value)),
          ),
          const Divider(height: 1, color: Colors.white12),
          SwitchListTile(
            title: const Text('Health', style: TextStyle(color: Colors.white)),
            activeThumbColor: GlassTheme.accentGreen,
            value: visibility.health,
            onChanged: (value) => ref
                .read(homeCardVisibilityProvider.notifier)
                .update(visibility.copyWith(health: value)),
          ),
          const Divider(height: 1, color: Colors.white12),
          SwitchListTile(
            title:
                const Text('Education', style: TextStyle(color: Colors.white)),
            activeThumbColor: GlassTheme.accentGreen,
            value: visibility.education,
            onChanged: (value) => ref
                .read(homeCardVisibilityProvider.notifier)
                .update(visibility.copyWith(education: value)),
          ),
          const Divider(height: 1, color: Colors.white12),
          SwitchListTile(
            title: const Text('Life', style: TextStyle(color: Colors.white)),
            activeThumbColor: GlassTheme.accentGreen,
            value: visibility.life,
            onChanged: (value) => ref
                .read(homeCardVisibilityProvider.notifier)
                .update(visibility.copyWith(life: value)),
          ),
        ],
      ),
    );
  }

  void _openUpdateSetup(BuildContext context) {
    context.push('/onboarding?mode=edit');
  }

  Future<void> _confirmClearCache(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: GlassTheme.black,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: GlassTheme.glassBorder)),
        title: const Text('Clear local cache?',
            style: TextStyle(color: Colors.white)),
        content: const Text(
            'This will clear local Hive data and re-sync from Supabase (if enabled).',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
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
        backgroundColor: GlassTheme.black,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: GlassTheme.glassBorder)),
        title: const Text('Full Data Wipe?',
            style: TextStyle(color: Colors.white)),
        content: const Text(
          'This will permanently delete ALL local health, education, and finance data. '
          'You will be returned to onboarding.',
          style: TextStyle(color: Colors.redAccent),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white),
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
            backgroundColor: GlassTheme.black,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: GlassTheme.glassBorder)),
            title: const Text('Confirm Action',
                style: TextStyle(color: Colors.white)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Type "RESET" to confirm:',
                    style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 8),
                TextField(
                  controller: controller,
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white10,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel',
                      style: TextStyle(color: Colors.white54))),
              TextButton(
                  onPressed: () => Navigator.pop(ctx, controller.text),
                  child: const Text('Confirm',
                      style: TextStyle(color: Colors.redAccent))),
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
