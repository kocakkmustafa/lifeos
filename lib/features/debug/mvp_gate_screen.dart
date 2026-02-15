import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/runtime_flags.dart';
import '../../core/services/auth_service.dart';
import '../../core/testing/seed_helpers.dart';
import '../../core/services/app_refresh.dart';
import '../../core/services/category_providers.dart';
import '../../core/services/sync_enabled_provider.dart';
import '../../core/services/sync_service.dart';

class MvpGateScreen extends ConsumerStatefulWidget {
  const MvpGateScreen({super.key});

  @override
  ConsumerState<MvpGateScreen> createState() => _MvpGateScreenState();
}

class _MvpGateScreenState extends ConsumerState<MvpGateScreen> {
  final Map<String, GateResult> _results = {};

  @override
  Widget build(BuildContext context) {
    final checks = _buildChecks();
    return Scaffold(
      appBar: AppBar(title: const Text('MVP Gate Debug')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('E2E mode: ${kE2E ? 'ON' : 'OFF'}'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _seed90Days,
            child: const Text('Seed 90 days data'),
          ),
          const SizedBox(height: 12),
          ...checks.map((check) => _checkCard(context, check)),
        ],
      ),
    );
  }

  List<GateCheck> _buildChecks() {
    return [
      GateCheck(
        id: 'auth',
        title: 'Auth: sign in / sign out',
        run: () async {
          if (!kE2E) {
            return GateResult.skipped('Requires E2E mode.');
          }
          final auth = ref.read(authServiceProvider);
          await auth.signInWithPassword(
            email: 'e2e@example.com',
            password: 'password123',
          );
          if (auth.currentUser == null) {
            return GateResult.fail('No user after sign in.');
          }
          await auth.signOut();
          if (auth.currentUser != null) {
            return GateResult.fail('User still signed in.');
          }
          return GateResult.pass('Auth ok.');
        },
      ),
      GateCheck(
        id: 'trackers',
        title: 'Trackers: create + archive',
        run: () async {
          final id = await SeedHelpers.createTracker(
            title: 'Gate Tracker',
          );
          await TrackerWriter.setTrackerArchived(id, true);
          ref.read(appRefreshProvider.notifier).bump();
          return GateResult.pass('Tracker created and archived.');
        },
      ),
      GateCheck(
        id: 'entries',
        title: 'Entries: multi-entry day',
        run: () async {
          final id = await SeedHelpers.createTracker(
            title: 'Gate Entries',
          );
          final day = DateTime.now();
          await SeedHelpers.addManyEntries(
            trackerId: id,
            day: day,
            count: 3,
          );
          final entries = ref.read(trackerEntriesProvider)
              .where((e) => e.trackerId == id)
              .toList();
          return entries.length >= 3
              ? GateResult.pass('Entries: ${entries.length}')
              : GateResult.fail('Entries missing.');
        },
      ),
      GateCheck(
        id: 'sync',
        title: 'Sync state (toggle)',
        run: () async {
          final enabled = ref.read(syncEnabledProvider);
          await ref.read(syncEnabledProvider.notifier).setEnabled(!enabled);
          await SyncService.markSyncedNow();
          return GateResult.pass('Sync toggled.');
        },
      ),
    ];
  }

  Widget _checkCard(BuildContext context, GateCheck check) {
    final result = _results[check.id];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(check.title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              children: [
                FilledButton(
                  onPressed: () => _runCheck(check),
                  child: const Text('Run check'),
                ),
                const SizedBox(width: 8),
                Text(result?.statusLabel ?? 'Not run'),
              ],
            ),
            if (result?.message != null) ...[
              const SizedBox(height: 6),
              Text(result!.message!),
            ],
            if (result?.timestamp != null) ...[
              const SizedBox(height: 4),
              Text('Last run: ${result!.timestamp}'),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _runCheck(GateCheck check) async {
    setState(() {
      _results[check.id] = GateResult.running();
    });
    final result = await check.run();
    setState(() {
      _results[check.id] = result;
    });
  }

  Future<void> _seed90Days() async {
    final id = await SeedHelpers.createTracker(
      title: '90d Perf',
    );
    await SeedHelpers.seed90Days(trackerId: id);
    ref.read(appRefreshProvider.notifier).bump();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Seeded 90 days data')),
    );
  }
}

class GateCheck {
  final String id;
  final String title;
  final Future<GateResult> Function() run;

  GateCheck({
    required this.id,
    required this.title,
    required this.run,
  });
}

class GateResult {
  final GateStatus status;
  final String? message;
  final String? timestamp;

  const GateResult({
    required this.status,
    this.message,
    this.timestamp,
  });

  String get statusLabel {
    switch (status) {
      case GateStatus.pass:
        return 'PASS';
      case GateStatus.fail:
        return 'FAIL';
      case GateStatus.running:
        return 'RUNNING';
      case GateStatus.skipped:
        return 'SKIPPED';
    }
  }

  static GateResult pass(String message) => GateResult(
        status: GateStatus.pass,
        message: message,
        timestamp: _now(),
      );

  static GateResult fail(String message) => GateResult(
        status: GateStatus.fail,
        message: message,
        timestamp: _now(),
      );

  static GateResult skipped(String message) => GateResult(
        status: GateStatus.skipped,
        message: message,
        timestamp: _now(),
      );

  static GateResult running() =>
      GateResult(status: GateStatus.running, message: 'Running...');

  static String _now() {
    final dt = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(dt.hour)}:${two(dt.minute)}:${two(dt.second)}';
  }
}

enum GateStatus { pass, fail, running, skipped }
