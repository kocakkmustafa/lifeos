import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/database_boot_manager.dart';
import '../../core/database/database_provider.dart';
import 'recovery_screen.dart';

class BootScreen extends ConsumerStatefulWidget {
  final Widget child;

  const BootScreen({super.key, required this.child});

  @override
  ConsumerState<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends ConsumerState<BootScreen> {
  DbBootStatus _status = DbBootStatus.idle;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _tryBootstrap();
  }

  Future<void> _tryBootstrap() async {
    setState(() {
      _status = DbBootStatus.loading;
      _error = null;
    });

    // We use the V2 provider which is the one we encrypted
    final db = ref.read(appDatabaseV2Provider);
    final status = await DatabaseBootManager.bootstrap(db);
    
    if (mounted) {
      setState(() {
        _status = status;
        if (status != DbBootStatus.success) {
          _error = DatabaseBootManager.lastError;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_status == DbBootStatus.success) {
      return widget.child;
    }

    if (_status == DbBootStatus.loading || _status == DbBootStatus.idle) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.deepPurple),
              SizedBox(height: 24),
              Text(
                'Securing Environment...',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return RecoveryScreen(
      status: _status,
      error: _error,
      onRetry: _tryBootstrap,
    );
  }
}
