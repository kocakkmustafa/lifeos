import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/database/database_boot_manager.dart';
import '../../core/database/secure_wipe_service.dart';

class RecoveryScreen extends StatefulWidget {
  final VoidCallback onRetry;
  final DbBootStatus status;
  final Object? error;

  const RecoveryScreen({
    super.key,
    required this.onRetry,
    required this.status,
    this.error,
  });

  @override
  State<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends State<RecoveryScreen> {
  bool _isWiping = false;

  String get _errorMessage {
    switch (widget.status) {
      case DbBootStatus.failedKeyMissing:
        return 'Encryption key is missing or inaccessible.';
      case DbBootStatus.failedCipherMismatch:
        return 'Encryption key mismatch. The data cannot be decrypted.';
      case DbBootStatus.failedCorruption:
        return 'The local database file appears to be corrupted.';
      case DbBootStatus.failedNativeError:
        return 'Library error (SQLCipher). Please check app installation.';
      default:
        return 'An unexpected error occurred while opening the database.';
    }
  }

  Future<void> _handleReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset All Local Data?'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This will PERMANENTLY delete all your local health, finance, and personal data.',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text('This action cannot be undone.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('RESET EVERYTHING'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Secondary confirmation for production safety
      final typeReset = await showDialog<String>(
        context: context,
        builder: (ctx) {
          final controller = TextEditingController();
          return AlertDialog(
            title: const Text('Confirm Reset'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Please type "RESET" to confirm:'),
                TextField(controller: controller, autofocus: true),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(controller.text),
                child: const Text('Confirm'),
              ),
            ],
          );
        },
      );

      if (typeReset == 'RESET') {
        setState(() => _isWiping = true);
        try {
          await SecureWipeService.wipeAllData();
          if (mounted) {
            // Restart app or retry
            widget.onRetry();
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to reset: $e')),
            );
          }
        } finally {
          if (mounted) setState(() => _isWiping = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.security_update_warning, color: Colors.amber, size: 80),
              const SizedBox(height: 24),
              const Text(
                'Security Shield Notice',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(height: 32),
              if (_isWiping)
                const CircularProgressIndicator()
              else ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: widget.onRetry,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Retry Connection'),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _handleReset,
                  child: const Text(
                    'Reset Local Data (Destructive)',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                ),
                if (kDebugMode) ...[
                  const SizedBox(height: 24),
                  const Divider(color: Colors.white24),
                  const Text('Debug Info', style: TextStyle(color: Colors.white30, fontSize: 12)),
                  const SizedBox(height: 8),
                  Text(
                    widget.error?.toString() ?? 'No stack trace',
                    style: const TextStyle(color: Colors.white30, fontSize: 10, fontFamily: 'monospace'),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
