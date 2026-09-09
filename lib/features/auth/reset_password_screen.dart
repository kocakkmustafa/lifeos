import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/security/password_policy.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/reset-password` — minimal "set a new password" screen.
///
/// Reached via the Supabase PASSWORD_RECOVERY deep link
/// (`io.supabase.lifeos://reset-password`). Opening the reset e-mail link
/// signs the user into a temporary recovery session, so `updateUser`
/// (via [AuthService.updatePassword]) works directly.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final loc = AppLocalizations.of(context)!;
    final password = _passwordController.text;
    if (!PasswordPolicy.isValid(password)) {
      setState(() => _error = loc.authErrorPasswordPolicy);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).updatePassword(newPassword: password);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.resetPasswordSuccess)));
      context.go('/home');
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = loc.resetPasswordFailed);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 14, 32, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  key: const Key('reset_password_close'),
                  onPressed: () => context.go('/home'),
                  icon: Icon(
                    Icons.close,
                    size: 20,
                    color: LifePalette.of(context).inkSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                loc.resetPasswordTitle,
                style: LifeType.h1(context).copyWith(fontSize: 30, height: 1.1),
              ),
              const SizedBox(height: 12),
              Text(
                loc.resetPasswordBody,
                style: LifeType.aiVoice(context).copyWith(
                  fontSize: 15,
                  color: LifePalette.of(context).inkSecondary,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                loc.authPasswordLabel,
                style: LifeType.sectionLabel(context).copyWith(fontSize: 11),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('reset_password_field'),
                controller: _passwordController,
                obscureText: true,
                autofocus: true,
                style: LifeType.body(context).copyWith(fontSize: 15),
                decoration: InputDecoration(
                  hintText: loc.authPasswordMinHint,
                  hintStyle: TextStyle(
                    color: LifePalette.of(context).inkTertiary,
                  ),
                  filled: true,
                  fillColor: LifePalette.of(context).bgInset,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: _error != null
                          ? LifePalette.of(context).danger
                          : LifePalette.of(context).line,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: _error != null
                          ? LifePalette.of(context).danger
                          : LifePalette.of(context).line,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: _error != null
                          ? LifePalette.of(context).danger
                          : LifePalette.of(context).inkPrimary,
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: LifePalette.of(context).danger,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Text(
                    _error!,
                    style: LifeType.aiVoice(context).copyWith(
                      fontSize: 14,
                      color: LifePalette.of(context).inkSecondary,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  key: const Key('reset_password_submit'),
                  onPressed: _loading ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: LifePalette.of(context).accent,
                    disabledBackgroundColor: LifePalette.of(context).bgInset,
                    foregroundColor: LifePalette.of(context).bgPrimary,
                    disabledForegroundColor: LifePalette.of(
                      context,
                    ).inkTertiary,
                    shape: const StadiumBorder(),
                    textStyle: LifeType.body(
                      context,
                    ).copyWith(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                  child: Text(_loading ? '…' : loc.resetPasswordSubmit),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
