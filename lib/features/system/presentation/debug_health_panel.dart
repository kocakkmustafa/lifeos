import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/integrity/integrity_checker.dart';
import 'package:lifeos/core/integrity/integrity_providers.dart';
import 'package:lifeos/core/integrity/corruption_simulator.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';

class DebugHealthPanel extends ConsumerStatefulWidget {
  const DebugHealthPanel({super.key});

  @override
  ConsumerState<DebugHealthPanel> createState() => _DebugHealthPanelState();
}

class _DebugHealthPanelState extends ConsumerState<DebugHealthPanel> {
  IntegrityReport? _report;
  bool _isLoading = false;

  Future<void> _runCheck() async {
    setState(() => _isLoading = true);
    final checker = ref.read(integrityCheckerProvider);
    final report = await checker.runDeepCheck();
    setState(() {
      _report = report;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DB Health Monitor')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildStatusSection(),
          const Divider(),
          _buildActionSection(),
          const Divider(),
          _buildSimulationSection(),
        ],
      ),
    );
  }

  Widget _buildStatusSection() {
    if (_report == null) {
      return const ListTile(
        title: Text('No data'),
        subtitle: Text('Run a deep check to see status.'),
      );
    }

    return Column(
      children: [
        ListTile(
          title: const Text('Integrity Status'),
          trailing: Icon(
            _report!.isHealthy ? Icons.check_circle : Icons.error,
            color: _report!.isHealthy ? const Color(0xFF6B8E5A) : const Color(0xFFA84A3A),
          ),
          subtitle: Text('Result: ${_report!.integrityResult}'),
        ),
        if (_report!.foreignKeyViolations.isNotEmpty)
          ExpansionTile(
            title: Text('FK Violations (${_report!.foreignKeyViolations.length})'),
            children: _report!.foreignKeyViolations.map((v) => ListTile(title: Text(v, style: const TextStyle(fontSize: 12)))).toList(),
          ),
        ExpansionTile(
          title: const Text('Table Metrics'),
          children: _report!.tableCounts.entries.map((e) => ListTile(title: Text(e.key), trailing: Text(e.value.toString()))).toList(),
        ),
      ],
    );
  }

  Widget _buildActionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        ListTile(
          leading: const Icon(Icons.search),
          title: const Text('Run Deep Integrity Check'),
          onTap: _isLoading ? null : _runCheck,
          trailing: _isLoading ? const CircularProgressIndicator() : null,
        ),
        ListTile(
          leading: const Icon(Icons.delete_forever, color: Color(0xFFA84A3A)),
          title: const Text('Trigger Secure Wipe'),
          onTap: () => SecureWipeService.wipeAllData(),
        ),
      ],
    );
  }

  Widget _buildSimulationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text('Chaos Simulation (Dev Only)', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFC86B3C))),
        ),
        ListTile(
          leading: const Icon(Icons.bug_report),
          title: const Text('Simulate Soft Corruption'),
          onTap: () => CorruptionSimulator.simulateSoftCorruption(),
        ),
        ListTile(
          leading: const Icon(Icons.key_off),
          title: const Text('Simulate Key Break'),
          onTap: () => CorruptionSimulator.simulateKeyBreak(),
        ),
      ],
    );
  }
}
