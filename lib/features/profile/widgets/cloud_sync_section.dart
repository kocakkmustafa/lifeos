import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/auth_screen.dart';

class CloudSyncSection extends StatefulWidget {
  const CloudSyncSection({super.key});

  @override
  State<CloudSyncSection> createState() => _CloudSyncSectionState();
}

class _CloudSyncSectionState extends State<CloudSyncSection> {
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  Future<void> _handleToggle(bool value) async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const AuthScreen()),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Magic link sent. Open the email to complete sign-in.'),
        ),
      );
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
    final user = session?.user;
    final isAuthed = session != null;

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
            const SizedBox(height: 8),
            if (user?.email != null) ...[
              Text('Signed in as ${user!.email}'),
              const SizedBox(height: 6),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Enable cloud sync'),
              value: isAuthed,
              onChanged: _handleToggle,
            ),
            if (isAuthed) ...[
              const SizedBox(height: 6),
              TextButton(
                onPressed: () async {
                  await Supabase.instance.client.auth.signOut();
                  if (mounted) setState(() {});
                },
                child: const Text('Sign out'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
