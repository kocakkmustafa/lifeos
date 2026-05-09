import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/security/password_policy.dart';
import 'package:lifeos/core/services/app_health_logger.dart';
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

  /// Cached validation failures, updated on every password keystroke.
  List<PasswordRule> _passwordFailures = [];
  PasswordStrength _passwordStrength = PasswordStrength.none;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onPasswordChanged);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onPasswordChanged);
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onPasswordChanged() {
    final password = _passwordController.text;
    setState(() {
      _passwordFailures = PasswordPolicy.validate(password);
      _passwordStrength = PasswordPolicy.strength(password);
    });
  }

  Future<void> _handleAuth() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      _showError('Email and password are required.');
      return;
    }

    // Only enforce password policy on sign-up.
    if (_mode == AuthMode.signUp && !PasswordPolicy.isValid(password)) {
      _showError('Password does not meet the security requirements.');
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
    } catch (e, stackTrace) {
      if (!mounted) return;
      // Log the real exception — never surface it to the user, since the
      // raw text (e.g. "user not found" vs "wrong password") leaks whether
      // an email is registered (enumeration).
      try {
        ref.read(appHealthLoggerProvider).logError(
              'auth',
              'sign_in_or_sign_up_failed',
              e,
              stackTrace,
              data: {'mode': _mode.name},
            );
      } catch (_) {
        // Logger unavailable — fall back to debug print so we don't lose
        // the signal during development.
        debugPrint('Auth failure: $e');
      }
      _showError('Giriş yapılamadı. Bilgileri kontrol edip tekrar dene.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String text) {
    setState(() => _error = text);
  }

  // -- Theme helpers (dark theme: 0xFF0A0A0E background, white/cyan accents) --

  static const _cyanAccent = Color(0xFF00E5FF);

  Color _strengthColor(PasswordStrength strength) {
    switch (strength) {
      case PasswordStrength.none:
        return Colors.transparent;
      case PasswordStrength.weak:
        return Colors.redAccent;
      case PasswordStrength.medium:
        return Colors.orangeAccent;
      case PasswordStrength.strong:
        return _cyanAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final showValidation =
        _mode == AuthMode.signUp && _passwordController.text.isNotEmpty;

    final signUpBlocked =
        _mode == AuthMode.signUp && !PasswordPolicy.isValid(_passwordController.text);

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

            // -- Password strength & validation (sign-up only) --
            if (showValidation) ...[
              const SizedBox(height: 8),
              _PasswordStrengthBar(
                strength: _passwordStrength,
                color: _strengthColor(_passwordStrength),
              ),
              const SizedBox(height: 8),
              ...PasswordPolicy.rules.map((rule) {
                final passed = !_passwordFailures.any((f) => f.id == rule.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Row(
                    children: [
                      Icon(
                        passed ? Icons.check_circle : Icons.cancel,
                        size: 16,
                        color: passed ? _cyanAccent : Colors.redAccent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        rule.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: passed
                              ? Colors.white70
                              : Colors.redAccent.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],

            const SizedBox(height: 12),
            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
              ),
            if (_error != null) const SizedBox(height: 8),
            FilledButton(
              key: const Key('auth_submit'),
              onPressed: _loading || signUpBlocked ? null : _handleAuth,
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

// ---------------------------------------------------------------------------
// Strength bar widget
// ---------------------------------------------------------------------------

class _PasswordStrengthBar extends StatelessWidget {
  const _PasswordStrengthBar({
    required this.strength,
    required this.color,
  });

  final PasswordStrength strength;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fraction = switch (strength) {
      PasswordStrength.none => 0.0,
      PasswordStrength.weak => 0.33,
      PasswordStrength.medium => 0.66,
      PasswordStrength.strong => 1.0,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 4,
            child: LinearProgressIndicator(
              value: fraction,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        if (strength != PasswordStrength.none) ...[
          const SizedBox(height: 4),
          Text(
            strength.label,
            style: TextStyle(fontSize: 12, color: color),
          ),
        ],
      ],
    );
  }
}

enum AuthMode { signIn, signUp }
