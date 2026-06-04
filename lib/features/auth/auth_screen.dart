import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/l10n/app_localizations.dart';

import 'package:lifeos/core/security/password_policy.dart';
import 'package:lifeos/core/services/app_health_logger.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/services/sync_enabled_provider.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/auth` — Claude Design V2.
///
/// 1:1 port of `Auth.html`: serif hero, 2-tab segment, bg-inset fields,
/// terracotta pill CTA, single-line SSO row (no icons), hairline error
/// quote with 2px terracotta border-left. Warm paper bg.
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
      _showError('"E-posta ve şifre gerekli."');
      return;
    }

    if (_mode == AuthMode.signUp && !PasswordPolicy.isValid(password)) {
      _showError('"Şifre güvenlik kurallarına uymuyor."');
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
          _showError('"E-postanı kontrol et — hesabını onayla."');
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
      try {
        ref.read(appHealthLoggerProvider).logError(
              'auth',
              'sign_in_or_sign_up_failed',
              e,
              stackTrace,
              data: {'mode': _mode.name},
            );
      } catch (_) {
        debugPrint('Auth failure: $e');
      }
      _showError('"E-posta ya da şifre eşleşmiyor. Bir daha denemek ister misin?"');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String text) {
    setState(() => _error = text);
  }

  Future<void> _showForgotPasswordDialog(BuildContext context) async {
    final ctrl = TextEditingController(text: _emailController.text);
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifeTokens.bgPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Text('Şifre sıfırlama', style: LifeType.h2(ctx)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'E-posta adresine sıfırlama bağlantısı gönderilecek.',
              style: LifeType.body(ctx).copyWith(fontSize: 14),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.emailAddress,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'E-posta',
                hintStyle: LifeType.body(ctx)
                    .copyWith(color: LifeTokens.inkTertiary),
                filled: true,
                fillColor: LifeTokens.bgInset,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('İptal',
                style: LifeType.body(ctx)
                    .copyWith(color: LifeTokens.inkTertiary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LifeTokens.accent,
              foregroundColor: LifeTokens.bgPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Gönder'),
          ),
        ],
      ),
    );

    if (result != true) return;
    final email = ctrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _showError('"Geçerli bir e-posta gerekli."');
      return;
    }

    try {
      await ref.read(authServiceProvider).sendPasswordReset(email: email);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                AppLocalizations.of(context)!.authResetLinkSent(email))),
      );
    } catch (e) {
      if (!context.mounted) return;
      _showError(AppLocalizations.of(context)!.authResetFailed(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final showValidation =
        _mode == AuthMode.signUp && _passwordController.text.isNotEmpty;

    final signUpBlocked = _mode == AuthMode.signUp &&
        !PasswordPolicy.isValid(_passwordController.text);

    return Scaffold(
      backgroundColor: LifeTokens.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 14, 32, 36),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height - 92,
            ),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (Navigator.of(context).canPop())
                    InkWell(
                      onTap: () => Navigator.of(context).maybePop(),
                      borderRadius: BorderRadius.circular(20),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 4, vertical: 6),
                        child: Icon(Icons.arrow_back_ios_new,
                            size: 16, color: LifeTokens.inkPrimary),
                      ),
                    ),
                  const SizedBox(height: 28),
                  // Hero
                  Text(
                    'LifeOS\'a\nhoş geldin.',
                    style: LifeType.h1(context).copyWith(
                      fontSize: 36,
                      height: 1.08,
                      letterSpacing: -0.02 * 36,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '"Verilerin senin."',
                    style: LifeType.aiVoice(context).copyWith(
                      fontSize: 16,
                      color: LifeTokens.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Segment control
                  _SegmentControl(
                    mode: _mode,
                    onChanged: (m) => setState(() {
                      _mode = m;
                      _error = null;
                    }),
                  ),
                  const SizedBox(height: 28),

                  // Email field
                  _Field(
                    label: 'E-POSTA',
                    child: TextField(
                      key: const Key('auth_email'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: LifeType.body(context).copyWith(fontSize: 15),
                      decoration: _inputDecoration('kaan@ornek.com'),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Password field
                  _Field(
                    label: 'ŞİFRE',
                    trailing: _mode == AuthMode.signIn
                        ? GestureDetector(
                            onTap: () => _showForgotPasswordDialog(context),
                            child: Text(
                              'Şifremi unuttum',
                              style: LifeType.caption(context).copyWith(
                                fontSize: 13,
                                color: LifeTokens.inkSecondary,
                              ),
                            ),
                          )
                        : null,
                    child: TextField(
                      key: const Key('auth_password'),
                      controller: _passwordController,
                      obscureText: true,
                      style: LifeType.body(context).copyWith(fontSize: 15),
                      decoration: _inputDecoration(
                        _mode == AuthMode.signUp
                            ? 'en az 8 karakter'
                            : '••••••••',
                        error: _error != null,
                      ),
                    ),
                  ),

                  if (showValidation) ...[
                    const SizedBox(height: 12),
                    _PasswordStrengthBar(strength: _passwordStrength),
                    const SizedBox(height: 10),
                    ...PasswordPolicy.rules.map((rule) {
                      final passed =
                          !_passwordFailures.any((f) => f.id == rule.id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: passed
                                    ? LifeTokens.success
                                    : LifeTokens.inkTertiary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              rule.description,
                              style: LifeType.caption(context).copyWith(
                                fontSize: 11.5,
                                color: passed
                                    ? LifeTokens.inkSecondary
                                    : LifeTokens.inkTertiary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],

                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding:
                          const EdgeInsets.fromLTRB(14, 10, 14, 10),
                      decoration: const BoxDecoration(
                        border: Border(
                          left: BorderSide(
                              color: LifeTokens.danger, width: 2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'HATA',
                            style: LifeType.sectionLabel(context).copyWith(
                              fontSize: 10,
                              color: LifeTokens.danger,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _error!,
                            style: LifeType.aiVoice(context).copyWith(
                              fontSize: 14,
                              color: LifeTokens.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 18),

                  // CTA
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      key: const Key('auth_submit'),
                      onPressed:
                          _loading || signUpBlocked ? null : _handleAuth,
                      style: FilledButton.styleFrom(
                        backgroundColor: LifeTokens.accent,
                        disabledBackgroundColor: LifeTokens.bgInset,
                        foregroundColor: LifeTokens.bgPrimary,
                        disabledForegroundColor: LifeTokens.inkTertiary,
                        shape: const StadiumBorder(),
                        textStyle: LifeType.body(context).copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      child: Text(
                        _loading
                            ? '…'
                            : (_mode == AuthMode.signUp
                                ? 'Hesap oluştur'
                                : 'Giriş yap'),
                      ),
                    ),
                  ),

                  const Spacer(),
                  const SizedBox(height: 36),

                  // SSO row
                  Center(
                    child: Wrap(
                      spacing: 16,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {},
                          child: Text(
                            'Apple ile devam',
                            style: LifeType.caption(context).copyWith(
                              fontSize: 13,
                              color: LifeTokens.inkTertiary,
                            ),
                          ),
                        ),
                        Text('·',
                            style: LifeType.caption(context).copyWith(
                              color: LifeTokens.line,
                            )),
                        GestureDetector(
                          onTap: () {},
                          child: Text(
                            'Google ile devam',
                            style: LifeType.caption(context).copyWith(
                              fontSize: 13,
                              color: LifeTokens.inkTertiary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Legal
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: Text.rich(
                        TextSpan(
                          style: LifeType.caption(context).copyWith(
                            fontSize: 11,
                            color: LifeTokens.inkTertiary,
                            height: 1.55,
                          ),
                          children: const [
                            TextSpan(text: 'Devam ederek '),
                            TextSpan(
                              text: 'Kullanım koşulları',
                              style: TextStyle(
                                color: LifeTokens.inkSecondary,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            TextSpan(text: ' ve '),
                            TextSpan(
                              text: 'Gizlilik politikası',
                              style: TextStyle(
                                color: LifeTokens.inkSecondary,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            TextSpan(text: '\'nı kabul edersin.'),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, {bool error = false}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: LifeTokens.inkTertiary),
      filled: true,
      fillColor: LifeTokens.bgInset,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: error ? LifeTokens.danger : LifeTokens.line,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: error ? LifeTokens.danger : LifeTokens.line,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: error ? LifeTokens.danger : LifeTokens.inkPrimary,
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final Widget child;
  final Widget? trailing;

  const _Field({required this.label, required this.child, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: LifeType.sectionLabel(context).copyWith(fontSize: 11)),
        const SizedBox(height: 8),
        child,
        if (trailing != null) ...[
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerRight, child: trailing),
        ],
      ],
    );
  }
}

class _SegmentControl extends StatelessWidget {
  final AuthMode mode;
  final ValueChanged<AuthMode> onChanged;

  const _SegmentControl({required this.mode, required this.onChanged});

  Widget _btn(BuildContext c, AuthMode m, String label) {
    final on = mode == m;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(m),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? LifeTokens.bgPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            boxShadow: on
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    )
                  ]
                : null,
          ),
          child: Text(
            label,
            style: LifeType.body(c).copyWith(
              fontSize: 14,
              color: on ? LifeTokens.inkPrimary : LifeTokens.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: LifeTokens.bgElevated,
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _btn(context, AuthMode.signIn, 'Giriş yap'),
          _btn(context, AuthMode.signUp, 'Kayıt ol'),
        ],
      ),
    );
  }
}

class _PasswordStrengthBar extends StatelessWidget {
  const _PasswordStrengthBar({required this.strength});

  final PasswordStrength strength;

  @override
  Widget build(BuildContext context) {
    final fraction = switch (strength) {
      PasswordStrength.none => 0.0,
      PasswordStrength.weak => 0.33,
      PasswordStrength.medium => 0.66,
      PasswordStrength.strong => 1.0,
    };
    final color = switch (strength) {
      PasswordStrength.none => LifeTokens.line,
      PasswordStrength.weak => LifeTokens.danger,
      PasswordStrength.medium => LifeTokens.warning,
      PasswordStrength.strong => LifeTokens.success,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 3,
            child: Stack(
              children: [
                Container(color: LifeTokens.bgInset),
                FractionallySizedBox(
                  widthFactor: fraction,
                  child: Container(color: color),
                ),
              ],
            ),
          ),
        ),
        if (strength != PasswordStrength.none) ...[
          const SizedBox(height: 6),
          Text(
            strength.label,
            style: LifeType.sectionLabel(context).copyWith(
              fontSize: 10,
              color: color,
            ),
          ),
        ],
      ],
    );
  }
}

enum AuthMode { signIn, signUp }
