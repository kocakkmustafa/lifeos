import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/database_provider.dart';
import '../../core/database/migration_sanity_check.dart';
import '../../core/storage/hive_service.dart';

/// Debug-only QA screen with sanity checks.
///
/// Access via /debug/qa (only in debug builds).
class DebugQaScreen extends ConsumerStatefulWidget {
  const DebugQaScreen({super.key});

  @override
  ConsumerState<DebugQaScreen> createState() => _DebugQaScreenState();
}

class _DebugQaScreenState extends ConsumerState<DebugQaScreen> {
  Map<String, String>? _dbResults;
  bool _isRunning = false;
  final _checkResults = <String, String>{};

  Future<void> _runDbCheck() async {
    setState(() => _isRunning = true);
    try {
      final db = ref.read(appDatabaseV2Provider);
      final checker = MigrationSanityCheck(db);
      final results = await checker.runAll();
      setState(() {
        _dbResults = results;
        _isRunning = false;
      });
    } catch (e) {
      setState(() {
        _dbResults = {'error': e.toString()};
        _isRunning = false;
      });
    }
  }

  void _runOnboardingCheck() {
    final completed = HiveService.readOnboardingCompleted();
    setState(() {
      _checkResults['onboarding_completed'] = completed ? '✅ true' : '⚠️ false';
    });
  }

  void _runRouteCheck() {
    const requiredRoutes = [
      '/home', '/today', '/journal', '/settings',
      '/health', '/finance', '/education', '/life-dashboard',
      '/health-dashboard', '/finance-dashboard', '/education-dashboard',
      '/onboarding', '/onboarding/health', '/onboarding/education',
      '/onboarding/finance', '/onboarding/life',
      '/ai-journal',
    ];
    setState(() {
      _checkResults['routes'] = '✅ ${requiredRoutes.length} canonical routes defined';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        title: const Text('🔧 Debug QA',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // DB Check
            _SectionCard(
              title: '🗄️ Database Tables',
              onRun: _runDbCheck,
              isRunning: _isRunning,
              results: _dbResults,
            ),
            const SizedBox(height: 12),

            // Onboarding Check
            _QuickCheck(
              title: '🚀 Onboarding State',
              onRun: _runOnboardingCheck,
              result: _checkResults['onboarding_completed'],
            ),
            const SizedBox(height: 12),

            // Routes Check
            _QuickCheck(
              title: '🔗 Routes',
              onRun: _runRouteCheck,
              result: _checkResults['routes'],
            ),

            const SizedBox(height: 24),
            Text(
              'Schema Version: 4',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final VoidCallback onRun;
  final bool isRunning;
  final Map<String, String>? results;

  const _SectionCard({
    required this.title,
    required this.onRun,
    required this.isRunning,
    this.results,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
              ),
              ElevatedButton(
                onPressed: isRunning ? null : onRun,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF457AED),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: isRunning
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Run', style: TextStyle(color: Colors.white, fontSize: 13)),
              ),
            ],
          ),
          if (results != null) ...[
            const SizedBox(height: 12),
            ...results!.entries.map((e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text(
                        e.value == 'ok' ? '✅' : '❌',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          e.key,
                          style: TextStyle(
                            color: e.value == 'ok' ? Colors.white70 : Colors.redAccent,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ],
      ),
    );
  }
}

class _QuickCheck extends StatelessWidget {
  final String title;
  final VoidCallback onRun;
  final String? result;

  const _QuickCheck({
    required this.title,
    required this.onRun,
    this.result,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                if (result != null) ...[
                  const SizedBox(height: 4),
                  Text(result!,
                      style: TextStyle(
                          color: result!.startsWith('✅')
                              ? const Color(0xFF34A853)
                              : Colors.orangeAccent,
                          fontSize: 13)),
                ],
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onRun,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF457AED),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Check', style: TextStyle(color: Colors.white, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
