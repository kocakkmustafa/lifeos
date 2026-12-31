import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/auth/auth_link_inbox.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/auth/auth_failure_message.dart';
import 'package:lifeos/features/auth/auth_widgets.dart';
import 'package:lifeos/features/auth/turnstile_widget.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

enum _Step { working, askSwitch, confirmed, failed }

/// `/auth-link`: opens the link of a confirmation or password reset mail
/// (L2-118).
///
/// The token comes from [AuthLinkInbox], never from the route. The screen is
/// built only after BootScreen, so storage is open before a session appears.
/// Nothing here is logged.
class AuthLinkScreen extends ConsumerStatefulWidget {
  const AuthLinkScreen({super.key, required AuthLinkInbox this.inbox})
    : expiredRecovery = false;

  /// A link that is not ours: no token is read, only the way forward is shown.
  const AuthLinkScreen.refused({super.key})
    : inbox = null,
      expiredRecovery = false;

  /// The password form without a session of a reset link: a new mail is offered.
  const AuthLinkScreen.expiredRecovery({super.key})
    : inbox = null,
      expiredRecovery = true;

  final AuthLinkInbox? inbox;
  final bool expiredRecovery;

  @override
  ConsumerState<AuthLinkScreen> createState() => _AuthLinkScreenState();
}

class _AuthLinkScreenState extends ConsumerState<AuthLinkScreen> {
  final _email = TextEditingController();
  final _turnstile = TurnstileController();
  late final AuthService _auth = ref.read(authServiceProvider);

  _Step _step = _Step.working;

  /// The link this screen holds; null: damaged, foreign or already settled.
  AuthLink? _link;

  /// `signup` or `recovery`; null when the link did not say.
  String? _type;
  bool _busy = false;
  bool _started = false;

  /// The user asked to go; the screen is there until the next frame.
  bool _left = false;
  int _arrivals = 0;

  /// The account that is asked about, or the one the link opened.
  AuthUser? _account;
  AuthFailureKind? _failure;
  bool _sending = false;
  String? _sentTo;
  String? _sendError;
  String? _captchaToken;

  @override
  void initState() {
    super.initState();
    widget.inbox?.addListener(_next);
    if (widget.inbox == null) {
      _step = _Step.failed;
      if (widget.expiredRecovery) {
        _failure = AuthFailureKind.recoveryExpired;
        _type = 'recovery';
      }
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Opened without a link (an old address of this route): nothing to do.
      if (!widget.inbox!.hasWaiting && !_started) {
        context.go('/');
      } else {
        _next();
      }
    });
  }

  @override
  void dispose() {
    widget.inbox?.removeListener(_next);
    // A running request goes on, but an agreement to switch the account ends
    // here ([_here]). A new tap on the same link joins the request.
    _letGo();
    _email.dispose();
    super.dispose();
  }

  /// Going to the background does not count as leaving.
  bool get _here => mounted && !_left;

  void _letGo() {
    final link = _link;
    _link = null;
    if (link != null) widget.inbox?.release(link);
  }

  /// Takes the newest link. One that arrives while a request runs waits for it.
  void _next() {
    if (!mounted || _busy) return;
    final arrival = widget.inbox!.take();
    if (arrival == null) return;
    _started = true;
    _letGo();
    _type = arrival.type;
    _sentTo = null;
    _sendError = null;
    // The token belongs to the link before. Without the challenge on screen the
    // reset does not reach it, so both are needed.
    _captchaToken = null;
    // Two failed links in a row keep the same challenge on screen.
    _turnstile.reset().ignore();
    _arrivals++;
    if (arrival.old) {
      _fail(AuthFailureKind.recoveryExpired);
      return;
    }
    unawaited(_openLink(arrival.link));
  }

  Future<void> _openLink(AuthLink? link) async {
    final inbox = widget.inbox!;
    _link = link;
    if (link == null) {
      _fail(null);
      return;
    }
    if (inbox.isSpent(link)) {
      // The same link again: show the same result, do not ask the server.
      final opened = inbox.openedUserId(link);
      final user = _auth.currentUser;
      inbox.finish(link, openedUserId: opened);
      _link = null;
      if (opened != null && user?.id == opened) {
        _succeed(user!, link.type);
      } else {
        _fail(AuthFailureKind.recoveryExpired);
      }
      return;
    }
    if (inbox.isRunning(link) && _auth.currentUser == null) {
      // Left while the request had no answer yet: wait for that same one. With
      // an account signed in, the question below comes first.
      await _spend(link, replacing: null);
      return;
    }
    final auth = _auth;
    if (auth is! EmailLinkAuthService) {
      _fail(AuthFailureKind.notInThisVersion);
      return;
    }
    setState(() {
      _step = _Step.working;
      _busy = true;
    });
    final ready = await (auth as EmailLinkAuthService).prepareEmailLinks();
    _busy = false;
    if (!_here) return;
    if (inbox.hasWaiting) {
      _next();
      return;
    }
    if (!ready) {
      _fail(AuthFailureKind.unavailable);
      return;
    }
    // Whose link it is stays unknown until it is spent, so every signed-in
    // account is asked first.
    final current = _auth.currentUser;
    if (current != null) {
      setState(() {
        _step = _Step.askSwitch;
        _account = current;
      });
      return;
    }
    await _spend(link, replacing: null);
  }

  Future<void> _spend(AuthLink link, {required String? replacing}) async {
    if (_busy) return;
    final inbox = widget.inbox!;
    if (inbox.isSpent(link)) {
      // Answered while the question was on screen.
      await _openLink(link);
      return;
    }
    setState(() {
      _step = _Step.working;
      _busy = true;
    });
    inbox.want(link, () => _here);
    AuthUser? user;
    var failure = AuthFailureKind.unavailable;
    try {
      user = await inbox.share(
        link,
        () => (_auth as EmailLinkAuthService).openEmailLink(
          link,
          replacing: replacing,
          // Nobody to replace: the link may still open its account later.
          stillAgreed: replacing == null ? null : () => inbox.isWanted(link),
        ),
      );
    } catch (error) {
      failure = classifyAuthFailure(error);
    }
    _busy = false;
    if (user != null || failure == AuthFailureKind.recoveryExpired) {
      inbox.finish(link, openedUserId: user?.id);
      _link = null;
    }
    if (!_here) return;
    if (inbox.hasWaiting) {
      _next();
    } else if (user != null) {
      _succeed(user, link.type);
    } else if (failure == AuthFailureKind.sessionChanged) {
      // Somebody signed in or out in between: nothing was sent, ask again.
      await _openLink(link);
    } else {
      _fail(failure);
    }
  }

  void _succeed(AuthUser user, String type) {
    if (type == 'recovery') {
      context.go('/reset-password');
      return;
    }
    setState(() {
      _step = _Step.confirmed;
      _account = user;
    });
  }

  void _fail(AuthFailureKind? failure) {
    // Not decided by the server: a new tap on the mail link counts again. The
    // screen keeps [_link] for its own retry button.
    if (_link != null) widget.inbox?.release(_link!);
    setState(() {
      _step = _Step.failed;
      _failure = failure;
    });
  }

  void _leave() {
    _left = true;
    _letGo();
    context.go('/');
  }

  Future<void> _signIn() async {
    final signedIn = await context.push<bool>('/auth');
    if (signedIn == true && mounted) _leave();
  }

  /// Nothing reached a decision at the server, so the same link may still work.
  bool get _canRetry =>
      _link != null &&
      (_failure == AuthFailureKind.offline ||
          _failure == AuthFailureKind.rateLimited ||
          _failure == AuthFailureKind.unavailable);

  Future<void> _sendNew(String type) async {
    if (_sending) return;
    final l10n = AppLocalizations.of(context)!;
    final email = _email.text.trim();
    if (!email.contains('@')) {
      setState(() => _sendError = l10n.authErrorValidEmailRequired);
      return;
    }
    final captchaOn = ref.read(turnstileActiveSiteKeyProvider).isNotEmpty;
    final token = captchaOn ? _captchaToken : null;
    if (captchaOn && token == null) return;
    final arrivals = _arrivals;
    setState(() {
      _sending = true;
      _sendError = null;
      _captchaToken = null; // Single-use.
    });
    try {
      if (type == 'recovery') {
        await _auth.sendPasswordReset(email: email, captchaToken: token);
      } else {
        await _auth.resendSignupConfirmation(email: email, captchaToken: token);
      }
      if (mounted && arrivals == _arrivals) setState(() => _sentTo = email);
    } catch (error) {
      if (!mounted || arrivals != _arrivals) return;
      final kind = classifyAuthFailure(error);
      // L2-117: "this address has an account" looks exactly like a sent mail.
      if (kind == AuthFailureKind.emailAlreadyRegistered) {
        setState(() => _sentTo = email);
        return;
      }
      setState(
        () => _sendError = authFailureMessage(l10n, kind, mailRequest: true),
      );
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        if (captchaOn) unawaited(_turnstile.reset());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final screen = Scaffold(
      backgroundColor: p.bgPrimary,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
          children: switch (_step) {
            _Step.working => [
              Center(child: CircularProgressIndicator(color: p.accent)),
              const SizedBox(height: 20),
              Text(
                l10n.authLinkWorking,
                textAlign: TextAlign.center,
                style: LifeType.body(context),
              ),
              const SizedBox(height: 24),
              // A stalled connection may never answer: there is always a way out.
              TextButton(
                key: const Key('auth_link_leave'),
                onPressed: _leave,
                child: Text(l10n.routerNotFoundGoHomeButton),
              ),
            ],
            _Step.askSwitch => [
              ..._head(
                Icons.switch_account_outlined,
                l10n.authLinkSwitchTitle,
                l10n.authLinkSwitchBody(_account!.email),
              ),
              FilledButton(
                key: const Key('auth_link_switch'),
                onPressed: () => _spend(_link!, replacing: _account!.id),
                child: Text(l10n.authLinkSwitchConfirm),
              ),
              const SizedBox(height: 8),
              TextButton(
                key: const Key('auth_link_cancel'),
                onPressed: _leave,
                child: Text(l10n.authCancel),
              ),
            ],
            _Step.confirmed => [
              ..._head(
                Icons.mark_email_read_outlined,
                l10n.authLinkConfirmedTitle,
                l10n.authLinkConfirmedBody(_account!.email),
              ),
              FilledButton(
                key: const Key('auth_link_continue'),
                onPressed: _leave,
                child: Text(l10n.onboardingContinue),
              ),
            ],
            _Step.failed => _failed(l10n, p),
          },
        ),
      ),
    );
    // Back does what the button of the working step does.
    return PopScope<Object?>(
      canPop: _step != _Step.working,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: screen,
    );
  }

  List<Widget> _head(IconData icon, String title, String body) {
    final p = LifePalette.of(context);
    return [
      Icon(icon, size: 40, color: p.accent),
      const SizedBox(height: 20),
      Semantics(
        header: true,
        child: Text(
          title,
          key: const Key('auth_link_title'),
          style: LifeType.h1(context),
        ),
      ),
      const SizedBox(height: 8),
      Semantics(
        liveRegion: true,
        child: Text(
          body,
          key: const Key('auth_link_body'),
          style: LifeType.body(context).copyWith(color: p.inkSecondary),
        ),
      ),
      const SizedBox(height: 24),
    ];
  }

  List<Widget> _failed(AppLocalizations l10n, LifePalette p) {
    final siteKey = ref.watch(turnstileActiveSiteKeyProvider);
    final ready = !_sending && (siteKey.isEmpty || _captchaToken != null);
    // Without a backend no mail can be sent either.
    final canSend = _failure != AuthFailureKind.notInThisVersion;
    return [
      ..._head(Icons.link_off, l10n.authLinkFailedTitle, switch (_failure) {
        null => l10n.authLinkDamaged,
        AuthFailureKind.recoveryExpired => l10n.authLinkExpired,
        // Opening a link never says that an account exists (L2-117).
        AuthFailureKind.emailAlreadyRegistered => l10n.authLinkExpired,
        final kind => authFailureMessage(l10n, kind),
      }),
      if (_canRetry) ...[
        FilledButton(
          key: const Key('auth_link_retry'),
          onPressed: () => _openLink(_link),
          child: Text(l10n.sysRecoveryRetry),
        ),
        const SizedBox(height: 24),
      ],
      if (_sentTo != null)
        AuthBanner(
          icon: Icons.mark_email_read_outlined,
          color: p.accentText,
          text: l10n.authLinkSent(_sentTo!),
        )
      else if (canSend) ...[
        TextField(
          key: const Key('auth_link_email'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          style: LifeType.body(context),
          decoration: authInputDecoration(
            context,
            l10n.authEmailHint,
            error: _sendError != null,
          ),
        ),
        if (_sendError != null) ...[
          const SizedBox(height: 16),
          AuthBanner(
            icon: Icons.error_outline,
            color: p.danger,
            label: l10n.authErrorLabel,
            text: _sendError!,
            tinted: true,
          ),
        ],
        if (siteKey.isNotEmpty) ...[
          const SizedBox(height: 16),
          TurnstileWidget(
            siteKey: siteKey,
            controller: _turnstile,
            onToken: (t) {
              if (mounted) setState(() => _captchaToken = t);
            },
          ),
        ],
        const SizedBox(height: 16),
        if (_type != 'recovery')
          OutlinedButton(
            key: const Key('auth_link_send_signup'),
            onPressed: ready ? () => _sendNew('signup') : null,
            child: Text(l10n.authLinkSendConfirmation),
          ),
        if (_type != 'signup')
          OutlinedButton(
            key: const Key('auth_link_send_recovery'),
            onPressed: ready ? () => _sendNew('recovery') : null,
            child: Text(l10n.authLinkSendReset),
          ),
      ],
      const SizedBox(height: 16),
      if (canSend && _auth.currentUser == null)
        TextButton(
          key: const Key('auth_link_sign_in'),
          onPressed: _signIn,
          child: Text(l10n.authSignIn),
        ),
      TextButton(
        key: const Key('auth_link_home'),
        onPressed: _leave,
        child: Text(l10n.routerNotFoundGoHomeButton),
      ),
    ];
  }
}
