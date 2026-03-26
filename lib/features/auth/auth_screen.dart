import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/services/sync_enabled_provider.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.popOnSuccess = true});

  final bool popOnSuccess;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;
  AuthMode _mode = AuthMode.signIn;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleAuth() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      _showError('Email and password are required.');
      return;
    }
    setState(() => _loading = true);
    try {
      final authService = ref.read(authServiceProvider);
      if (_mode == AuthMode.signUp) {
        final response = await authService.signUp(
          email: email,
          password: password,
        );
        if (response == null) {
          _showError('Check your email to confirm your account.');
        }
      } else {
        await authService.signInWithPassword(
          email: email,
          password: password,
        );
      }
      if (mounted) {
        setState(() => _error = null);
        if (authService.currentUser != null) {
          // Enable sync and trigger initial sync on login
          try {
            await ref.read(syncEnabledProvider.notifier).setEnabled(true);
            await SyncService.startBackground();
            await SyncService.syncNow();
            ref.read(appRefreshProvider.notifier).bump();
          } catch (e) {
            debugPrint('Sync start failed: $e');
          }
          if (mounted && widget.popOnSuccess) {
            Navigator.of(context).pop(true);
          }
        }
      }
    } catch (e) {
      if (!mounted) return;
      _showError('Auth failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String text) {
    setState(() => _error = text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SegmentedButton<AuthMode>(
              key: const Key('auth_mode'),
              segments: const [
                ButtonSegment(value: AuthMode.signIn, label: Text('Sign in')),
                ButtonSegment(value: AuthMode.signUp, label: Text('Sign up')),
              ],
              selected: {_mode},
              onSelectionChanged: (value) =>
                  setState(() => _mode = value.first),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('auth_email'),
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('auth_password'),
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
              ),
            if (_error != null) const SizedBox(height: 8),
            FilledButton(
              key: const Key('auth_submit'),
              onPressed: _loading ? null : _handleAuth,
              child: Text(_loading
                  ? 'Working...'
                  : (_mode == AuthMode.signUp ? 'Create account' : 'Sign in')),
            ),
          ],
        ),
      ),
    );
  }
}

enum AuthMode { signIn, signUp }
