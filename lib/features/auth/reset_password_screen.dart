import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/security/password_policy.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/auth/auth_failure_message.dart';
import 'package:lifeos/features/auth/auth_link_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/auth/auth_widgets.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/motion.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/reset-password` — minimal "set a new password" screen.
///
/// Reached via the Supabase PASSWORD_RECOVERY deep link
/// (`io.supabase.lifeos://reset-password`). Opening the reset e-mail link
/// signs the user into a recovery session. The form retains that owner;
/// its captured-token password request cannot mutate the shared SDK session.
///
/// The form belongs to the account the link opened (L2-118). For any other
/// session, or none, a new reset mail is offered instead.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  late final AuthService _auth;
  PasswordUpdateOwner? _owner;
  String? _ownerUserId;
  String _ownerEmail = '';
  late int _ownerRevision;
  int _formRevision = 0;
  bool _retired = false;
  bool _unproven = false;
  bool _loading = false;
  String? _error;
  AuthFailureKind? _failure;
  StreamSubscription<AuthUser?>? _authSubscription;
  StreamSubscription<void>? _recoverySubscription;

  @override
  void initState() {
    super.initState();
    _auth = ref.read(authServiceProvider);
    _bindOwner();
    BackupLifecycle.changes.addListener(_checkLifetime);
    _authSubscription = _auth.onAuthStateChange.listen(
      (_) => _checkLifetime(),
      onError: (_) {},
    );
    _recoverySubscription = _auth.onPasswordRecovery.listen(
      (_) {
        if (!mounted) return;
        setState(() {
          _formRevision++;
          _bindOwner();
          _loading = false;
          _error = null;
          _passwordController.clear();
        });
      },
      onError: (Object error, StackTrace _) {
        if (!mounted) return;
        setState(() {
          _formRevision++;
          _loading = false;
          _failure = classifyAuthFailure(error, recovery: true);
          _retired =
              _retired ||
              _failure == AuthFailureKind.recoveryExpired ||
              _failure == AuthFailureKind.sessionExpired;
        });
      },
    );
  }

  void _bindOwner() {
    _owner = null;
    _ownerUserId = _auth.currentUser?.id;
    _ownerEmail = _auth.currentUser?.email ?? '';
    _ownerRevision = BackupLifecycle.revision;
    _retired = _ownerUserId == null || BackupLifecycle.isWiping;
    _failure = _retired ? AuthFailureKind.sessionExpired : null;
    final auth = _auth;
    _unproven =
        auth is PasswordRecoveryAuthService &&
        !(auth as PasswordRecoveryAuthService).isRecoverySession;
    if (_unproven) {
      _retired = true;
    } else if (!_retired && auth is PasswordRecoveryAuthService) {
      final recovery = auth as PasswordRecoveryAuthService;
      try {
        _owner = recovery.capturePasswordUpdateOwner();
      } catch (error) {
        _retired = true;
        _failure = classifyAuthFailure(error, recovery: true);
      }
    }
  }

  bool get _ownerIsCurrent {
    if (_retired ||
        BackupLifecycle.isWiping ||
        _ownerRevision != BackupLifecycle.revision ||
        _ownerUserId == null ||
        _auth.currentUser?.id != _ownerUserId) {
      return false;
    }
    final auth = _auth;
    final owner = _owner;
    if (auth is PasswordRecoveryAuthService) {
      final recovery = auth as PasswordRecoveryAuthService;
      return owner != null && recovery.isPasswordUpdateOwnerCurrent(owner);
    }
    return true;
  }

  void _checkLifetime() {
    if (!mounted || _retired || _ownerIsCurrent) return;
    setState(() {
      _formRevision++;
      _retired = true;
      _loading = false;
      _error = null;
      _failure = AuthFailureKind.sessionChanged;
    });
  }

  bool _canPublish(int revision) =>
      mounted && revision == _formRevision && _ownerIsCurrent;

  @override
  void dispose() {
    _formRevision++;
    BackupLifecycle.changes.removeListener(_checkLifetime);
    _authSubscription?.cancel();
    _recoverySubscription?.cancel();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!_ownerIsCurrent) {
      _checkLifetime();
      return;
    }
    final revision = _formRevision;
    final loc = AppLocalizations.of(context)!;
    final password = _passwordController.text;
    if (!PasswordPolicy.isValid(password)) {
      setState(() {
        _failure = null;
        _error = loc.authErrorPasswordPolicy;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _failure = null;
    });
    try {
      final auth = _auth;
      final owner = _owner;
      if (auth is PasswordRecoveryAuthService && owner != null) {
        final recovery = auth as PasswordRecoveryAuthService;
        await recovery.updatePasswordForOwner(
          newPassword: password,
          owner: owner,
        );
      } else {
        await auth.updatePassword(newPassword: password);
      }
      if (!mounted || !_canPublish(revision)) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.resetPasswordSuccess)));
      context.go('/home');
    } catch (error) {
      if (!mounted || revision != _formRevision) return;
      if (!_ownerIsCurrent) {
        _checkLifetime();
        return;
      }
      setState(() => _failure = classifyAuthFailure(error, recovery: true));
    } finally {
      if (mounted && revision == _formRevision) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_unproven) return const AuthLinkScreen.expiredRecovery();
    final loc = AppLocalizations.of(context)!;
    final error = _failure == null
        ? _error
        : authFailureMessage(loc, _failure!);
    final p = LifePalette.of(context);
    return Scaffold(
      backgroundColor: p.bgPrimary,
      body: AuroraBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              LifeFlatTopBar(
                showBack: false,
                trailing: IconButton(
                  key: const Key('reset_password_close'),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: _loading ? null : () => context.go('/home'),
                  constraints: const BoxConstraints(
                    minWidth: kLifeTouchTarget,
                    minHeight: kLifeTouchTarget,
                  ),
                  icon: Icon(Icons.close, size: 20, color: p.inkPrimary),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LifeEnter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.resetPasswordTitle,
                              style: LifeType.h1(context),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              loc.resetPasswordBody,
                              style: LifeType.body(
                                context,
                              ).copyWith(color: p.inkSecondary),
                            ),
                            // L2-118: bağlantı başkasının hesabını açtıysa
                            // kullanıcı şifre yazmadan önce görsün.
                            if (_ownerEmail.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                _ownerEmail,
                                key: const Key('reset_password_account'),
                                style: LifeType.body(
                                  context,
                                ).copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      LifeEnter(
                        index: 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              LifeType.upperOf(context, loc.authPasswordLabel),
                              style: LifeType.label(context),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              key: const Key('reset_password_field'),
                              controller: _passwordController,
                              obscureText: true,
                              autofocus: true,
                              style: LifeType.body(context),
                              decoration: authInputDecoration(
                                context,
                                loc.authPasswordMinHint,
                                error: error != null,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 16),
                        AuthBanner(
                          icon: Icons.error_outline,
                          color: p.danger,
                          label: loc.authErrorLabel,
                          text: error,
                          tinted: true,
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: kLifeTouchTarget + 4,
                        child: FilledButton(
                          key: const Key('reset_password_submit'),
                          onPressed: _loading || _retired ? null : _submit,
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
                          child: Text(_loading ? '…' : loc.resetPasswordSubmit),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
