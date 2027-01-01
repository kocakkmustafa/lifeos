import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
import 'package:lifeos/core/storage/age_lock.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/auth/auth_failure_message.dart';
import 'package:lifeos/features/auth/auth_widgets.dart';
import 'package:lifeos/features/auth/check_email_screen.dart';
import 'package:lifeos/features/auth/turnstile_widget.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/motion.dart';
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

  /// Single-use Turnstile token; only set while a site key is configured.
  String? _captchaToken;
  final TurnstileController _turnstile = TurnstileController();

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
      _error = null;
    });
    final revision = ++_operationRevision;
    bool canPublish() => mounted && revision == _operationRevision;
    final captchaOn = ref.read(turnstileActiveSiteKeyProvider).isNotEmpty;
    final captchaToken = captchaOn ? _captchaToken : null;
    // Single-use: the token is spent by this request, so nothing that opens
    // before the fresh challenge (the reset dialog) can send it again.
    _captchaToken = null;
    CheckEmailNext? afterCheckEmail;
    try {
      final authService = ref.read(authServiceProvider);
      AuthUser? result;
      if (_mode == AuthMode.signUp) {
        result = await authService.signUp(
          email: email,
          password: password,
          captchaToken: captchaToken,
        );
        if (!mounted || !canPublish()) return;
        // Supabase e-posta onayı AÇIK: signUp user döndürür ama session
        // null kalır → kullanıcı maili onaylayana dek oturum açılmaz. Bu
        // durumda "postanı kontrol et" ekranına git ve burada dur.
        if (authService.currentUser == null ||
            result?.id != authService.currentUser?.id) {
          setState(() => _error = null);
          afterCheckEmail = await _openCheckEmail(email);
          return;
        }
      } else {
        result = await authService.signInWithPassword(
          email: email,
          password: password,
          captchaToken: captchaToken,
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
            final navigator = Navigator.of(context);
            // Opened as the only page there is nothing to go back to.
            if (navigator.canPop()) {
              navigator.pop(true);
            } else {
              context.go('/');
            }
          }
        }
      }
    } catch (e, stackTrace) {
      if (!mounted || !canPublish()) return;
      final failure = AuthFailure(classifyAuthFailure(e));
      if (_mode == AuthMode.signIn &&
          failure.kind == AuthFailureKind.emailUnconfirmed) {
        setState(() => _error = null);
        afterCheckEmail = await _openCheckEmail(
          email,
          CheckEmailOrigin.unconfirmedSignIn,
        );
        return;
      }
      // L2-117: a sign-up for an address that already has an account gets
      // the same answer as a new one, so the form never tells a stranger
      // which addresses are registered. The check-email text says what to
      // do when one already has an account.
      if (_mode == AuthMode.signUp &&
          failure.kind == AuthFailureKind.emailAlreadyRegistered) {
        setState(() => _error = null);
        afterCheckEmail = await _openCheckEmail(email);
        return;
      }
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
        authFailureMessage(
          AppLocalizations.of(context)!,
          failure.kind,
          // A sign-up held back by the mail limit is a mail request too.
          mailRequest: isMailSendLimit(e),
        ),
      );
    } finally {
      if (canPublish()) setState(() => _loading = false);
      // Tokens are single-use: every submission needs a fresh challenge.
      if (captchaOn && mounted) _turnstile.reset();
      // Opened only now: the request is over and the spent token is gone.
      if (mounted &&
          canPublish() &&
          afterCheckEmail == CheckEmailNext.resetPassword) {
        unawaited(_showForgotPasswordDialog(context));
      }
    }
  }

  /// Shows the check-email screen; what the person chose there is returned
  /// and finished by [_handleAuth] once its request is over.
  Future<CheckEmailNext?> _openCheckEmail(
    String email, [
    CheckEmailOrigin origin = CheckEmailOrigin.signUp,
  ]) async {
    if (!mounted) return null;
    // The password must not linger in the form behind (or after) the
    // check-email screen, e.g. when the user goes back to change the address.
    _passwordController.clear();
    final next = await Navigator.of(context).push<CheckEmailNext>(
      MaterialPageRoute(
        builder: (_) => CheckEmailScreen(email: email, origin: origin),
      ),
    );
    if (!mounted || next == null) return null;
    // L2-117: the way on keeps the address; the form is never left behind
    // in the sign-up tab when the person already has an account.
    _emailController.text = email;
    setState(() {
      _mode = AuthMode.signIn;
      _error = null;
    });
    return next;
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        ),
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
              style: LifeType.body(ctx),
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
    });
    final captchaOn = ref.read(turnstileActiveSiteKeyProvider).isNotEmpty;
    final captchaToken = captchaOn ? _captchaToken : null;
    if (captchaOn && captchaToken == null) {
      // The fresh challenge has not answered yet: nothing is sent.
      setState(() => _loading = false);
      _showError(AppLocalizations.of(context)!.authErrorCaptchaFailed);
      return;
    }
    _captchaToken = null;
    try {
      try {
        await ref
            .read(authServiceProvider)
            .sendPasswordReset(email: email, captchaToken: captchaToken);
      } catch (e) {
        // L2-117: "this address has an account" looks exactly like a sent
        // link.
        if (classifyAuthFailure(e) != AuthFailureKind.emailAlreadyRegistered) {
          rethrow;
        }
      }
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
          mailRequest: true,
        ),
      );
    } finally {
      if (canPublish()) setState(() => _loading = false);
      if (captchaOn && mounted) _turnstile.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final showValidation =
        _mode == AuthMode.signUp && _passwordController.text.isNotEmpty;

    final siteKey = ref.watch(turnstileActiveSiteKeyProvider);
    final captchaOn = siteKey.isNotEmpty;
    final captchaPending = captchaOn && _captchaToken == null;
    final signUpBlocked =
        _mode == AuthMode.signUp &&
        !PasswordPolicy.isValid(_passwordController.text);

    // Gümüş Erik: soğuk zemin + ışıma, düz üst çubuk (yalnız geri varsa),
    // veri formu ekranda KALIR (giriş ekranı istisnası), cam yok.
    return Scaffold(
      backgroundColor: p.bgPrimary,
      body: AuroraBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              if (Navigator.of(context).canPop())
                LifeFlatTopBar(backLabel: l10n.backFabLabel),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LifeEnter(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const LifeBrandMark(),
                                  const SizedBox(height: 20),
                                  Text(
                                    l10n.authWelcomeTitle,
                                    style: LifeType.h1(context),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.authWelcomeSubtitle,
                                    style: LifeType.body(
                                      context,
                                    ).copyWith(color: p.inkSecondary),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 28),
                            // On the age lock an account is only deleted,
                            // never made.
                            if (!AgeLock.holds(HiveService.readAppMeta())) ...[
                              LifeEnter(
                                index: 1,
                                child: _SegmentControl(
                                  mode: _mode,
                                  enabled: !_loading,
                                  onChanged: (m) => setState(() {
                                    _mode = m;
                                    _error = null;
                                  }),
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                            LifeEnter(
                              index: 2,
                              child: _Field(
                                label: l10n.authEmailLabel,
                                child: TextField(
                                  key: const Key('auth_email'),
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  style: LifeType.body(context),
                                  decoration: _inputDecoration(
                                    l10n.authEmailSampleHint,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            LifeEnter(
                              index: 3,
                              child: _Field(
                                label: l10n.authPasswordLabel,
                                trailing: _mode == AuthMode.signIn
                                    ? _LinkButton(
                                        label: l10n.authForgotPasswordLink,
                                        onTap: _loading || captchaPending
                                            ? null
                                            : () => _showForgotPasswordDialog(
                                                context,
                                              ),
                                      )
                                    : null,
                                child: TextField(
                                  key: const Key('auth_password'),
                                  controller: _passwordController,
                                  obscureText: true,
                                  style: LifeType.body(context),
                                  decoration: _inputDecoration(
                                    _mode == AuthMode.signUp
                                        ? l10n.authPasswordMinHint
                                        : '••••••••',
                                    error: _error != null,
                                  ),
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
                                      Icon(
                                        passed
                                            ? Icons.check
                                            : Icons.circle_outlined,
                                        size: 14,
                                        color: passed
                                            ? p.success
                                            : p.inkSecondary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          passwordRuleText(l10n, rule.id),
                                          style: LifeType.caption(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                            if (_error != null) ...[
                              const SizedBox(height: 16),
                              AuthBanner(
                                icon: Icons.error_outline,
                                color: p.danger,
                                label: l10n.authErrorLabel,
                                text: _error!,
                                tinted: true,
                              ),
                            ],
                            if (captchaOn) ...[
                              const SizedBox(height: 16),
                              TurnstileWidget(
                                key: const Key('auth_turnstile'),
                                siteKey: siteKey,
                                controller: _turnstile,
                                onToken: (token) {
                                  if (mounted) {
                                    setState(() => _captchaToken = token);
                                  }
                                },
                              ),
                            ],
                            const SizedBox(height: 20),
                            ConstrainedBox(
                              // Grows with large text instead of cutting the label.
                              constraints: const BoxConstraints(
                                minWidth: double.infinity,
                                minHeight: kLifeTouchTarget + 4,
                              ),
                              child: LifePress(
                                child: FilledButton(
                                  key: const Key('auth_submit'),
                                  onPressed:
                                      _loading ||
                                          signUpBlocked ||
                                          captchaPending
                                      ? null
                                      : _handleAuth,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: p.accent,
                                    foregroundColor: p.onAccent,
                                    disabledBackgroundColor: p.accentSoft,
                                    disabledForegroundColor: p.inkSecondary,
                                    shape: const StadiumBorder(),
                                    textStyle: LifeType.body(
                                      context,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  child: Text(
                                    _loading
                                        ? '…'
                                        : (_mode == AuthMode.signUp
                                              ? l10n.authCreateAccount
                                              : l10n.authSignIn),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 320,
                                ),
                                child: Text.rich(
                                  TextSpan(
                                    style: LifeType.caption(
                                      context,
                                    ).copyWith(height: 1.55),
                                    children: [
                                      TextSpan(text: l10n.authLegalPrefix),
                                      TextSpan(
                                        text: l10n.authTermsOfUse,
                                        recognizer: _termsTap,
                                        style: TextStyle(
                                          color: p.accentText,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                      TextSpan(text: l10n.authLegalAnd),
                                      TextSpan(
                                        text: l10n.authPrivacyPolicy,
                                        recognizer: _privacyTap,
                                        style: TextStyle(
                                          color: p.accentText,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                      TextSpan(text: l10n.authLegalSuffix),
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, {bool error = false}) =>
      authInputDecoration(context, hint, error: error);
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
        Text(LifeType.upperOf(context, label), style: LifeType.label(context)),
        const SizedBox(height: 8),
        child,
        if (trailing != null)
          Align(alignment: AlignmentDirectional.centerEnd, child: trailing),
      ],
    );
  }
}

/// Text link with a 48 dp target (forgot password).
class _LinkButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _LinkButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(kLifeTouchTarget, kLifeTouchTarget),
        foregroundColor: LifePalette.of(context).accentText,
      ),
      child: Text(
        label,
        style: LifeType.caption(
          context,
        ).copyWith(color: LifePalette.of(context).accentText),
      ),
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
    final p = LifePalette.of(c);
    final on = mode == m;
    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        enabled: enabled,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? () => onChanged(m) : null,
          child: AnimatedContainer(
            duration: LifeMotion.of(c, LifeMotion.tab),
            constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? p.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
            ),
            child: ExcludeSemantics(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: LifeType.body(c).copyWith(
                  fontWeight: FontWeight.w600,
                  color: on ? p.onAccent : p.inkSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.glassCard,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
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
    final p = LifePalette.of(context);
    final fraction = switch (strength) {
      PasswordStrength.none => 0.0,
      PasswordStrength.weak => 0.33,
      PasswordStrength.medium => 0.66,
      PasswordStrength.strong => 1.0,
    };
    final color = switch (strength) {
      PasswordStrength.none => p.line,
      PasswordStrength.weak => p.danger,
      PasswordStrength.medium => p.warning,
      PasswordStrength.strong => p.success,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LifeBar(value: fraction, tone: color),
        if (strength != PasswordStrength.none) ...[
          const SizedBox(height: 6),
          Text(
            strength.label,
            style: LifeType.label(context).copyWith(color: color),
          ),
        ],
      ],
    );
  }
}

enum AuthMode { signIn, signUp }
