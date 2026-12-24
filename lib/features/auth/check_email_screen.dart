import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/l10n/app_localizations.dart';

import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/auth/auth_failure_message.dart';
import 'package:lifeos/features/auth/auth_widgets.dart';
import 'package:lifeos/features/auth/turnstile_widget.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Seconds between two resend requests (LIFE-238).
const checkEmailResendCooldown = Duration(seconds: 60);

/// Why the check-email screen opened (L2-117).
enum CheckEmailOrigin {
  /// A sign-up: a link may be on its way (the text never says whether the
  /// address already had an account).
  signUp,

  /// A sign-in refused because the address is not confirmed yet: no link was
  /// sent by that attempt, so the resend is offered at once.
  unconfirmedSignIn,
}

/// What the person chose on the check-email screen besides resending.
enum CheckEmailNext { signIn, resetPassword }

/// "Check your email" screen shown when sign-up needs e-mail confirmation or
/// a sign-in is refused because the address is unconfirmed.
///
/// The countdown runs on a periodic [Timer], so tests drive it with a fake
/// clock; [cooldown] is injectable. "Use a different address" pops back to
/// the auth form; "Sign in" and "Forgot my password" pop with a
/// [CheckEmailNext] so the form continues with the same address.
class CheckEmailScreen extends ConsumerStatefulWidget {
  const CheckEmailScreen({
    super.key,
    required this.email,
    this.origin = CheckEmailOrigin.signUp,
    Duration? cooldown,
  }) : cooldown =
           cooldown ??
           (origin == CheckEmailOrigin.unconfirmedSignIn
               ? Duration.zero
               : checkEmailResendCooldown);

  final String email;
  final CheckEmailOrigin origin;
  final Duration cooldown;

  @override
  ConsumerState<CheckEmailScreen> createState() => _CheckEmailScreenState();
}

class _CheckEmailScreenState extends ConsumerState<CheckEmailScreen> {
  Timer? _timer;
  late int _remaining = widget.cooldown.inSeconds;
  bool _sending = false;
  String? _captchaToken;
  String? _info;
  String? _error;
  final TurnstileController _turnstile = TurnstileController();

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _remaining = widget.cooldown.inSeconds;
    if (_remaining <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _remaining = _remaining - 1);
      if (_remaining <= 0) t.cancel();
    });
  }

  Future<void> _resend() async {
    if (_sending || _remaining > 0) return;
    final captchaOn = ref.read(turnstileActiveSiteKeyProvider).isNotEmpty;
    final token = captchaOn ? _captchaToken : null;
    if (captchaOn && token == null) return;
    setState(() {
      _sending = true;
      _info = null;
      _error = null;
      // Single-use: drop the spent token now so `ready` cannot reuse it
      // before the reset challenge delivers a fresh one.
      _captchaToken = null;
    });
    final l10n = AppLocalizations.of(context)!;
    try {
      await ref
          .read(authServiceProvider)
          .resendSignupConfirmation(email: widget.email, captchaToken: token);
      if (!mounted) return;
      setState(() => _info = l10n.authCheckEmailResent);
    } catch (e) {
      if (!mounted) return;
      // L2-117: "this address has an account" looks exactly like a sent mail.
      if (classifyAuthFailure(e) == AuthFailureKind.emailAlreadyRegistered) {
        setState(() => _info = l10n.authCheckEmailResent);
        return;
      }
      setState(
        () => _error = authFailureMessage(
          l10n,
          classifyAuthFailure(e),
          mailRequest: true,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _startCountdown();
        // Tokens are single-use: the next resend needs a fresh challenge.
        if (captchaOn) _turnstile.reset();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final siteKey = ref.watch(turnstileActiveSiteKeyProvider);
    final captchaOn = siteKey.isNotEmpty;
    final ready =
        _remaining <= 0 && !_sending && (!captchaOn || _captchaToken != null);
    return Scaffold(
      backgroundColor: p.bgPrimary,
      appBar: AppBar(
        backgroundColor: p.bgPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: p.inkPrimary,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Icon(Icons.mark_email_unread_outlined, size: 40, color: p.accent),
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: Text(
                l10n.authCheckEmailTitle,
                key: const Key('check_email_title'),
                style: LifeType.h1(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              switch (widget.origin) {
                CheckEmailOrigin.signUp => l10n.authCheckEmailBody(
                  widget.email,
                ),
                CheckEmailOrigin.unconfirmedSignIn =>
                  l10n.authCheckEmailUnconfirmedBody(widget.email),
              },
              key: const Key('check_email_body'),
              style: LifeType.body(context).copyWith(color: p.inkSecondary),
            ),
            if (_info != null) ...[
              const SizedBox(height: 16),
              AuthBanner(
                icon: Icons.mark_email_read_outlined,
                color: p.accentText,
                text: _info!,
              ),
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
                siteKey: siteKey,
                controller: _turnstile,
                onToken: (t) {
                  if (mounted) setState(() => _captchaToken = t);
                },
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('check_email_resend'),
              onPressed: ready ? _resend : null,
              child: Text(
                _remaining > 0
                    ? l10n.authCheckEmailResendIn(_remaining)
                    : l10n.authCheckEmailResend,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              key: const Key('check_email_sign_in'),
              onPressed: () =>
                  Navigator.of(context).maybePop(CheckEmailNext.signIn),
              child: Text(l10n.authSignIn),
            ),
            TextButton(
              key: const Key('check_email_reset'),
              onPressed: () =>
                  Navigator.of(context).maybePop(CheckEmailNext.resetPassword),
              child: Text(l10n.authForgotPasswordLink),
            ),
            TextButton(
              key: const Key('check_email_change'),
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(l10n.authCheckEmailChange),
            ),
          ],
        ),
      ),
    );
  }
}
