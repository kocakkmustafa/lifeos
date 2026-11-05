import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lifeos/l10n/app_localizations.dart';

import 'package:lifeos/core/config/legal_urls.dart';
import 'package:lifeos/core/security/password_policy.dart';
import 'package:lifeos/core/services/app_health_logger.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/services/sync_enabled_provider.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/auth/auth_failure_message.dart';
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
  int _operationRevision = 0;
  String? _error;

  /// Hata olmayan kalıcı bilgi notu (ör. "e-postanı onayla"). Yeni bir
  /// gönderim veya sekme değişimine kadar ekranda kalır.
  String? _notice;
  AuthMode _mode = AuthMode.signIn;

  List<PasswordRule> _passwordFailures = [];
  PasswordStrength _passwordStrength = PasswordStrength.none;

  // Apple 3.1.2 / 5.1.1: legal linkler İŞLEVSEL olmalı — underline'lı ölü
  // metin store reddi sebebi. URL'ler `core/config/legal_urls.dart`'ta
  // tek kaynaktan gelir.
  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = () => _openLegal(LegalUrls.terms);
  late final TapGestureRecognizer _privacyTap = TapGestureRecognizer()
    ..onTap = () => _openLegal(LegalUrls.privacy);

  Future<void> _openLegal(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    }
  }

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onPasswordChanged);
  }

  @override
  void dispose() {
    _operationRevision++;
    _passwordController.removeListener(_onPasswordChanged);
    _emailController.dispose();
    _passwordController.dispose();
    _termsTap.dispose();
    _privacyTap.dispose();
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
    if (_loading) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      _showError(AppLocalizations.of(context)!.authErrorEmailPasswordRequired);
      return;
    }

    if (_mode == AuthMode.signUp && !PasswordPolicy.isValid(password)) {
      _showError(AppLocalizations.of(context)!.authErrorPasswordPolicy);
      return;
    }

    setState(() {
      _loading = true;
      _notice = null;
      _error = null;
    });
    final revision = ++_operationRevision;
    bool canPublish() => mounted && revision == _operationRevision;
    try {
      final authService = ref.read(authServiceProvider);
      AuthUser? result;
      if (_mode == AuthMode.signUp) {
        result = await authService.signUp(email: email, password: password);
        if (!mounted || !canPublish()) return;
        // Supabase e-posta onayı AÇIK: signUp user döndürür ama session
        // null kalır → kullanıcı maili onaylayana dek oturum açılmaz. Bu
        // durumda KALICI "e-postanı onayla" notu göster ve burada dur —
        // aşağıdaki temizleme/pop akışına düşersen not anında silinir.
        if (authService.currentUser == null ||
            result?.id != authService.currentUser?.id) {
          setState(() {
            _error = null;
            _notice = AppLocalizations.of(context)!.authConfirmEmailNotice;
          });
          return;
        }
      } else {
        result = await authService.signInWithPassword(
          email: email,
          password: password,
        );
      }
      if (mounted && canPublish()) {
        setState(() => _error = null);
        final userId = authService.currentUser?.id;
        final accountRevision = BackupLifecycle.revision;
        if (userId != null && userId == result?.id) {
          try {
            // v2 L12.2 — GİRİŞ, BULUT SYNC RIZASI DEĞİLDİR.
            // Eskiden burada `setEnabled(true)` vardı: kullanıcı sadece
            // hesabına giriyor, sync sessizce açılıyor ve hemen `syncNow()`
            // koşuyordu. Oysa paywall'ın dürüstlük satırı (privacyHook5)
            // "SEN açmadıkça hiçbir şey çıkmaz" diyor. Artık yalnız kullanıcı
            // daha önce AÇTIYSA arka plan senkronu başlar; kapalıysa hiçbir
            // şey gönderilmez. Açma yeri: Ayarlar.
            if (ref.read(syncEnabledProvider)) {
              await SyncService.startBackground();
              await SyncService.syncNow();
            }
            if (canPublish() &&
                userId == authService.currentUser?.id &&
                accountRevision == BackupLifecycle.revision) {
              ref.read(appRefreshProvider.notifier).bump();
            }
          } catch (_) {
            debugPrint('Sync start failed');
          }
          if (mounted &&
              canPublish() &&
              userId == authService.currentUser?.id &&
              accountRevision == BackupLifecycle.revision &&
              widget.popOnSuccess) {
            Navigator.of(context).pop(true);
          }
        }
      }
    } catch (e, stackTrace) {
      if (!mounted || !canPublish()) return;
      final failure = AuthFailure(classifyAuthFailure(e));
      try {
        ref
            .read(appHealthLoggerProvider)
            .logError(
              'auth',
              'sign_in_or_sign_up_failed',
              failure,
              stackTrace,
              data: {'mode': _mode.name},
            );
      } catch (_) {
        debugPrint('Auth failure: ${failure.kind.name}');
      }
      _showError(
        authFailureMessage(AppLocalizations.of(context)!, failure.kind),
      );
    } finally {
      if (canPublish()) setState(() => _loading = false);
    }
  }

  void _showError(String text) {
    setState(() => _error = text);
  }

  Future<void> _showForgotPasswordDialog(BuildContext context) async {
    if (_loading) return;
    final ctrl = TextEditingController(text: _emailController.text);
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifePalette.of(context).bgPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          AppLocalizations.of(ctx)!.authForgotPasswordTitle,
          style: LifeType.h2(ctx),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(ctx)!.authForgotPasswordBody,
              style: LifeType.body(ctx).copyWith(fontSize: 14),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.emailAddress,
              autofocus: true,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(ctx)!.authEmailHint,
                hintStyle: LifeType.body(
                  ctx,
                ).copyWith(color: LifePalette.of(context).inkTertiary),
                filled: true,
                fillColor: LifePalette.of(context).bgInset,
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
            child: Text(
              AppLocalizations.of(ctx)!.authCancel,
              style: LifeType.body(
                ctx,
              ).copyWith(color: LifePalette.of(context).inkTertiary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LifePalette.of(context).accent,
              foregroundColor: LifePalette.of(context).bgPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppLocalizations.of(ctx)!.authSend),
          ),
        ],
      ),
    );

    if (result != true) return;
    final email = ctrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      if (!context.mounted) return;
      _showError(AppLocalizations.of(context)!.authErrorValidEmailRequired);
      return;
    }

    final revision = ++_operationRevision;
    bool canPublish() => mounted && revision == _operationRevision;
    if (!context.mounted || !canPublish()) return;
    setState(() {
      _loading = true;
      _error = null;
      _notice = null;
    });
    try {
      await ref.read(authServiceProvider).sendPasswordReset(email: email);
      if (!context.mounted || !canPublish()) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.authResetLinkSent(email)),
        ),
      );
    } catch (e) {
      if (!context.mounted || !canPublish()) return;
      _showError(
        authFailureMessage(
          AppLocalizations.of(context)!,
          classifyAuthFailure(e),
        ),
      );
    } finally {
      if (canPublish()) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showValidation =
        _mode == AuthMode.signUp && _passwordController.text.isNotEmpty;

    final signUpBlocked =
        _mode == AuthMode.signUp &&
        !PasswordPolicy.isValid(_passwordController.text);

    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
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
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          size: 16,
                          color: LifePalette.of(context).inkPrimary,
                        ),
                      ),
                    ),
                  const SizedBox(height: 28),
                  // Hero
                  Text(
                    AppLocalizations.of(context)!.authWelcomeTitle,
                    style: LifeType.h1(context).copyWith(
                      fontSize: 36,
                      height: 1.08,
                      letterSpacing: -0.02 * 36,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppLocalizations.of(context)!.authWelcomeSubtitle,
                    style: LifeType.aiVoice(context).copyWith(
                      fontSize: 16,
                      color: LifePalette.of(context).inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Segment control
                  _SegmentControl(
                    mode: _mode,
                    enabled: !_loading,
                    onChanged: (m) => setState(() {
                      _mode = m;
                      _error = null;
                      _notice = null;
                    }),
                  ),
                  const SizedBox(height: 28),

                  // Email field
                  _Field(
                    label: AppLocalizations.of(context)!.authEmailLabel,
                    child: TextField(
                      key: const Key('auth_email'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: LifeType.body(context).copyWith(fontSize: 15),
                      decoration: _inputDecoration(
                        AppLocalizations.of(context)!.authEmailSampleHint,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Password field
                  _Field(
                    label: AppLocalizations.of(context)!.authPasswordLabel,
                    trailing: _mode == AuthMode.signIn
                        ? GestureDetector(
                            onTap: _loading
                                ? null
                                : () => _showForgotPasswordDialog(context),
                            child: Text(
                              AppLocalizations.of(
                                context,
                              )!.authForgotPasswordLink,
                              style: LifeType.caption(context).copyWith(
                                fontSize: 13,
                                color: LifePalette.of(context).inkSecondary,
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
                            ? AppLocalizations.of(context)!.authPasswordMinHint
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
                      final passed = !_passwordFailures.any(
                        (f) => f.id == rule.id,
                      );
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
                                    ? LifePalette.of(context).success
                                    : LifePalette.of(context).inkTertiary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              passwordRuleText(
                                AppLocalizations.of(context)!,
                                rule.id,
                              ),
                              style: LifeType.caption(context).copyWith(
                                fontSize: 11.5,
                                color: passed
                                    ? LifePalette.of(context).inkSecondary
                                    : LifePalette.of(context).inkTertiary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],

                  if (_notice != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: LifePalette.of(context).accent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.mark_email_unread_outlined,
                              size: 16,
                              color: LifePalette.of(context).accent,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _notice!,
                              style: LifeType.aiVoice(context).copyWith(
                                fontSize: 14,
                                color: LifePalette.of(context).inkSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.authErrorLabel,
                            style: LifeType.sectionLabel(context).copyWith(
                              fontSize: 10,
                              color: LifePalette.of(context).danger,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _error!,
                            style: LifeType.aiVoice(context).copyWith(
                              fontSize: 14,
                              color: LifePalette.of(context).inkSecondary,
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
                      onPressed: _loading || signUpBlocked ? null : _handleAuth,
                      style: FilledButton.styleFrom(
                        backgroundColor: LifePalette.of(context).accent,
                        disabledBackgroundColor: LifePalette.of(
                          context,
                        ).bgInset,
                        foregroundColor: LifePalette.of(context).bgPrimary,
                        disabledForegroundColor: LifePalette.of(
                          context,
                        ).inkTertiary,
                        shape: const StadiumBorder(),
                        textStyle: LifeType.body(
                          context,
                        ).copyWith(fontSize: 15, fontWeight: FontWeight.w500),
                      ),
                      child: Text(
                        _loading
                            ? '…'
                            : (_mode == AuthMode.signUp
                                  ? AppLocalizations.of(
                                      context,
                                    )!.authCreateAccount
                                  : AppLocalizations.of(context)!.authSignIn),
                      ),
                    ),
                  ),

                  const Spacer(),
                  const SizedBox(height: 36),

                  // Legal
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: Text.rich(
                        TextSpan(
                          style: LifeType.caption(context).copyWith(
                            fontSize: 11,
                            color: LifePalette.of(context).inkTertiary,
                            height: 1.55,
                          ),
                          children: [
                            TextSpan(
                              text: AppLocalizations.of(
                                context,
                              )!.authLegalPrefix,
                            ),
                            TextSpan(
                              text: AppLocalizations.of(
                                context,
                              )!.authTermsOfUse,
                              recognizer: _termsTap,
                              style: TextStyle(
                                color: LifePalette.of(context).inkSecondary,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            TextSpan(
                              text: AppLocalizations.of(context)!.authLegalAnd,
                            ),
                            TextSpan(
                              text: AppLocalizations.of(
                                context,
                              )!.authPrivacyPolicy,
                              recognizer: _privacyTap,
                              style: TextStyle(
                                color: LifePalette.of(context).inkSecondary,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            TextSpan(
                              text: AppLocalizations.of(
                                context,
                              )!.authLegalSuffix,
                            ),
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
      hintStyle: TextStyle(color: LifePalette.of(context).inkTertiary),
      filled: true,
      fillColor: LifePalette.of(context).bgInset,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: error
              ? LifePalette.of(context).danger
              : LifePalette.of(context).line,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: error
              ? LifePalette.of(context).danger
              : LifePalette.of(context).line,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: error
              ? LifePalette.of(context).danger
              : LifePalette.of(context).inkPrimary,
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
        Text(
          label,
          style: LifeType.sectionLabel(context).copyWith(fontSize: 11),
        ),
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
  final bool enabled;
  final ValueChanged<AuthMode> onChanged;

  const _SegmentControl({
    required this.mode,
    required this.onChanged,
    required this.enabled,
  });

  Widget _btn(BuildContext c, AuthMode m, String label) {
    final on = mode == m;
    return Expanded(
      child: GestureDetector(
        onTap: enabled ? () => onChanged(m) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? LifePalette.of(c).bgPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            boxShadow: on
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: LifeType.body(c).copyWith(
              fontSize: 14,
              color: on
                  ? LifePalette.of(c).inkPrimary
                  : LifePalette.of(c).inkSecondary,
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
        color: LifePalette.of(context).bgElevated,
        border: Border.all(color: LifePalette.of(context).line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _btn(
            context,
            AuthMode.signIn,
            AppLocalizations.of(context)!.authSignInTab,
          ),
          _btn(
            context,
            AuthMode.signUp,
            AppLocalizations.of(context)!.authSignUpTab,
          ),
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
      PasswordStrength.none => LifePalette.of(context).line,
      PasswordStrength.weak => LifePalette.of(context).danger,
      PasswordStrength.medium => LifePalette.of(context).warning,
      PasswordStrength.strong => LifePalette.of(context).success,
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
                Container(color: LifePalette.of(context).bgInset),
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
            style: LifeType.sectionLabel(
              context,
            ).copyWith(fontSize: 10, color: color),
          ),
        ],
      ],
    );
  }
}

enum AuthMode { signIn, signUp }
