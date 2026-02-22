import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/database_provider.dart';

class DebugSecurityPanel extends ConsumerStatefulWidget {
  const DebugSecurityPanel({super.key});

  @override
  ConsumerState<DebugSecurityPanel> createState() => _DebugSecurityPanelState();
}

class _DebugSecurityPanelState extends ConsumerState<DebugSecurityPanel> {
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _runChecks();
  }

  Future<void> _runChecks() async {
    setState(() => _isLoading = true);
    final db = ref.read(appDatabaseV2Provider);
    
    try {
      final cipherResult = await db.customSelect('PRAGMA cipher_version').getSingle();
      final fkResult = await db.customSelect('PRAGMA foreign_keys').getSingle();
      final integrity = await db.customSelect('PRAGMA quick_check').getSingle();
      
      // Test write
      await db.customStatement('CREATE TABLE IF NOT EXISTS _debug_sec (id INTEGER PRIMARY KEY)');
      await db.customStatement('INSERT INTO _debug_sec (id) VALUES (?)', [DateTime.now().millisecondsSinceEpoch]);
      final count = await db.customSelect('SELECT COUNT(*) as c FROM _debug_sec').getSingle();
      
      setState(() {
        _stats = {
          'SQLCipher Version': cipherResult.data['cipher_version'] ?? 'N/A',
          'Foreign Keys': fkResult.data['foreign_keys'] == 1 ? 'ON' : 'OFF',
          'Integrity Check': integrity.data['quick_check'] ?? 'N/A',
          'Test Writes': 'Verified (${count.data['c']} rows)',
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _stats = {'Error': e.toString()};
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.admin_panel_settings, color: Colors.blue),
          SizedBox(width: 12),
          Text('Security Diagnostics'),
        ],
      ),
      content: _isLoading 
        ? const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()))
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: _stats.entries.map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Text('${e.key}: ', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Expanded(child: Text(e.value.toString(), style: const TextStyle(fontFamily: 'monospace', fontSize: 12))),
                ],
              ),
            )).toList(),
          ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ElevatedButton(onPressed: _runChecks, child: const Text('Re-run')),
      ],
    );
  }
}
