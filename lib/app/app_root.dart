import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/services/theme_mode_provider.dart';
import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/app/app.dart';

class AppRoot extends ConsumerStatefulWidget {
  const AppRoot({super.key, required this.supabaseReady});

  final bool supabaseReady;

  @override
  ConsumerState<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends ConsumerState<AppRoot> {
  StreamSubscription<AuthState>? _authSub;
  Session? _session;

  @override
  void initState() {
    super.initState();
    if (widget.supabaseReady) {
      _session = Supabase.instance.client.auth.currentSession;
      _authSub =
          Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
        if (mounted) {
          setState(() => _session = data.session);
        }
        if (data.session != null) {
          await SyncService.setEnabled(true);
          await SyncService.startBackground();
          await SyncService.syncNow();
        }
      });
    }
    // Initialize the routine notification service + rehydrate any
    // existing reminders. The default no-op impl just logs; the real
    // awesome_notifications impl will land in faz 1.1.2 and will
    // re-register OS-level schedules on every app boot. Fire-and-forget
    // so we don't block first-frame.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final svc = ref.read(routineNotificationServiceProvider);
        await svc.init();
        await svc.rehydrateAll();
      } catch (_) {
        // Boot continues regardless — reminders are best-effort.
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    if (kDebugMode && !widget.supabaseReady) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Supabase is not configured',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Set SUPABASE_URL and SUPABASE_ANON_KEY at build time to enable Cloud Sync.',
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Example:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'flutter run --dart-define=SUPABASE_URL=... '
                    '--dart-define=SUPABASE_ANON_KEY=...',
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Configured: ${SupabaseConfig.isConfigured ? 'yes' : 'no'}',
                    style: const TextStyle(color: Color(0xFF5C5A53)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_session == null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        themeMode: themeMode,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFFC86B3C),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorSchemeSeed: const Color(0xFFC86B3C),
          brightness: Brightness.dark,
          useMaterial3: true,
        ),
        home: const AuthScreen(),
      );
    }

    return const LifeOSApp();
  }
}
