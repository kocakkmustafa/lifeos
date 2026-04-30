import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';

/// `/auth` — sign-in / sign-up wired to Supabase via [AuthService].
///
/// When Supabase is unconfigured (E2E or fresh install), the
/// [FakeAuthService] kicks in and persists a local user to Hive — so
/// the user can still proceed without a network round-trip.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.length < 6) {
      setState(() => _error = 'Geçerli e-posta ve en az 6 karakter şifre girin.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final auth = ref.read(authServiceProvider);
      final user = _signUp
          ? await auth.signUp(email: email, password: password)
          : await auth.signInWithPassword(email: email, password: password);
      if (!mounted) return;
      if (user == null) {
        setState(() => _error =
            _signUp ? 'Kayıt tamamlanamadı.' : 'Giriş yapılamadı.');
      } else {
        context.go('/onboarding');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = _humanize(e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _humanize(Object error) {
    final raw = error.toString();
    if (raw.contains('Invalid login credentials')) {
      return 'E-posta veya şifre yanlış.';
    }
    if (raw.contains('User already registered')) {
      return 'Bu e-posta zaten kayıtlı. Giriş yapmayı dene.';
    }
    if (raw.contains('Email not confirmed')) {
      return 'E-postanı doğrulamadın. Gelen kutunu kontrol et.';
    }
    return 'Bir şeyler ters gitti. Tekrar dene.';
  }

  Future<void> _continueAsGuest() async {
    // Soft-start: device-local account via Fake service so router lets us in.
    setState(() => _busy = true);
    try {
      await ref.read(authServiceProvider).signInWithPassword(
            email: 'guest@local.lifeos',
            password: 'guest_local_only',
          );
      if (mounted) context.go('/onboarding');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s5),
          child: Column(
            children: [
              const Spacer(),
              Text('LifeOS', style: Theme.of(context).textTheme.displayMedium),
              const SizedBox(height: AppSpace.s2),
              Text(
                'Hayatın tek defteri.',
                style: TextStyle(fontSize: 16, color: t.inkSecondary),
              ),
              const SizedBox(height: AppSpace.s7),
              TextField(
                controller: _email,
                key: const Key('auth_email'),
                keyboardType: TextInputType.emailAddress,
                enabled: !_busy,
                decoration: const InputDecoration(hintText: 'E-posta'),
              ),
              const SizedBox(height: AppSpace.s3),
              TextField(
                controller: _password,
                key: const Key('auth_password'),
                obscureText: true,
                enabled: !_busy,
                decoration: const InputDecoration(hintText: 'Şifre'),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpace.s3),
                Text(_error!,
                    style: TextStyle(color: t.warning, fontSize: 13)),
              ],
              const SizedBox(height: AppSpace.s5),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('auth_submit'),
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_signUp ? 'Kayıt ol' : 'Giriş yap'),
                ),
              ),
              const SizedBox(height: AppSpace.s3),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                          _signUp = !_signUp;
                          _error = null;
                        }),
                child: Text(_signUp
                    ? 'Hesabım var, giriş yap'
                    : 'Hesabım yok, kayıt ol'),
              ),
              const Spacer(),
              Text(
                'Giriş yapmadan devam et',
                style: TextStyle(fontSize: 13, color: t.inkTertiary),
              ),
              const SizedBox(height: AppSpace.s2),
              TextButton(
                onPressed: _busy ? null : _continueAsGuest,
                child: const Text('Cihaz hesabıyla başla'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
