import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';

/// `/auth` — minimal sign-in / sign-up. Real auth handled by domain layer.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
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
                decoration: const InputDecoration(hintText: 'E-posta'),
              ),
              const SizedBox(height: AppSpace.s3),
              TextField(
                controller: _password,
                key: const Key('auth_password'),
                obscureText: true,
                decoration: const InputDecoration(hintText: 'Şifre'),
              ),
              const SizedBox(height: AppSpace.s5),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('auth_submit'),
                  onPressed: () => context.go('/onboarding'),
                  child: Text(_signUp ? 'Kayıt ol' : 'Giriş yap'),
                ),
              ),
              const SizedBox(height: AppSpace.s3),
              TextButton(
                onPressed: () => setState(() => _signUp = !_signUp),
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
                onPressed: () => context.go('/onboarding'),
                child: const Text('Cihaz hesabıyla başla'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
