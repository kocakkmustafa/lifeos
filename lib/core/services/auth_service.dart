import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/storage/hive_service.dart';

class AuthUser {
  final String id;
  final String email;

  const AuthUser({required this.id, required this.email});
}

abstract class AuthService {
  AuthUser? get currentUser;
  Stream<AuthUser?> get onAuthStateChange;

  /// Emits when the backend reports a PASSWORD_RECOVERY auth event
  /// (user opened the reset e-mail's `io.supabase.lifeos://reset-password`
  /// deep link). UI should navigate to the set-new-password screen.
  Stream<void> get onPasswordRecovery;

  Future<AuthUser?> signInWithPassword({
    required String email,
    required String password,
  });

  Future<AuthUser?> signUp({required String email, required String password});

  Future<void> signOut();

  /// Send password reset email. Throws on failure.
  Future<void> sendPasswordReset({required String email});

  /// Set a new password for the currently signed-in user (used by the
  /// password-recovery deep-link flow). Throws on failure.
  Future<void> updatePassword({required String newPassword});

  /// Delete the current user's account permanently.
  /// Calls the `delete-account` Edge Function (server-side, uses service_role).
  /// On confirmed remote success, returns to the deletion orchestrator;
  /// that caller signs out after its separate local wipe attempt.
  ///
  /// [idempotencyKey] (LIFEOS-P0-03): when provided, the server records a
  /// receipt keyed on it. A replay is possible only while the caller can
  /// still authenticate; a lost response after auth deletion is unconfirmed
  /// and needs support reconciliation. Optional for older clients.
  Future<void> deleteAccount({String? idempotencyKey});
}

final authServiceProvider = Provider<AuthService>((ref) {
  if (kE2E || !SupabaseConfig.isConfigured) return FakeAuthService.instance;
  return SupabaseAuthService();
});

final authUserProvider = StreamProvider<AuthUser?>((ref) {
  return ref.watch(authServiceProvider).onAuthStateChange;
});

/// A transport-level 200 is not proof that all remote account data was
/// deleted. Older server versions returned success=true alongside warnings
/// after a table cleanup error; require an explicit warning-free receipt.
@visibleForTesting
void requireConfirmedAccountDeletionResponse(
  Object? data, {
  required String expectedUserId,
  String? idempotencyKey,
}) {
  if (data is! Map || data['success'] != true) {
    throw StateError('Remote account deletion unconfirmed');
  }
  final warnings = data['warnings'];
  if (warnings is! List || warnings.isNotEmpty) {
    throw StateError('Remote account deletion unconfirmed');
  }
  if (data['userId'] != expectedUserId) {
    throw StateError('Remote account deletion unconfirmed');
  }
  if (idempotencyKey != null && data['idempotencyKey'] != idempotencyKey) {
    throw StateError('Remote account deletion unconfirmed');
  }
}

class SupabaseAuthService implements AuthService {
  SupabaseAuthService();

  bool get _isReady {
    try {
      Supabase.instance.client;
      return true;
    } catch (_) {
      return false;
    }
  }

  AuthUser? _fromUser(User? user) {
    if (user == null) return null;
    return AuthUser(id: user.id, email: user.email ?? '');
  }

  @override
  AuthUser? get currentUser {
    if (!_isReady) return null;
    return _fromUser(Supabase.instance.client.auth.currentUser);
  }

  @override
  Stream<AuthUser?> get onAuthStateChange {
    if (!_isReady) return const Stream.empty();
    return Supabase.instance.client.auth.onAuthStateChange.map(classifyAndMap);
  }

  /// Records what KIND of auth event this is, then maps it to our own type.
  ///
  /// LIFEOS-P0-05: only `initialSession` means "a session that was already
  /// established, finishing its restore" — the one case the legacy entitlement
  /// claim may treat as the same person. Everything else is somebody
  /// authenticating, and on a shared device that is usually a different PERSON.
  /// Read off the library's own event rather than inferred from which of our
  /// methods was called; enumerating our own interactive entry points would
  /// silently miss the next one added.
  ///
  /// Extracted from the stream so the chain event → classification → flag can
  /// be exercised for real. Left as an inline closure it was reachable only by
  /// a source-text grep, which passes just as happily on an identifier sitting
  /// in a comment.
  @visibleForTesting
  AuthUser? classifyAndMap(AuthState event) {
    ScopeService.setSessionRestoredOnly(
      ScopeService.isRestoreEvent(event.event),
    );
    return _fromUser(event.session?.user);
  }

  @override
  Future<AuthUser?> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final response = await Supabase.instance.client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return _fromUser(response.user ?? response.session?.user);
  }

  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
  }) async {
    final response = await Supabase.instance.client.auth.signUp(
      email: email,
      password: password,
    );
    return _fromUser(response.user ?? response.session?.user);
  }

  @override
  Future<void> signOut() async {
    await Supabase.instance.client.auth.signOut();
  }

  @override
  Stream<void> get onPasswordRecovery {
    if (!_isReady) return const Stream.empty();
    return Supabase.instance.client.auth.onAuthStateChange
        .where((event) => event.event == AuthChangeEvent.passwordRecovery)
        .map((_) {});
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    await Supabase.instance.client.auth.resetPasswordForEmail(
      email,
      redirectTo: 'io.supabase.lifeos://reset-password',
    );
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    await Supabase.instance.client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }

  @override
  Future<void> deleteAccount({String? idempotencyKey}) async {
    // Server-side delete via Edge Function (uses service_role).
    // The function should:
    //   1. Verify the caller's JWT
    //   2. (if idempotencyKey given) check/record the deletion receipt
    //   3. Delete all user_data rows (cascade via FK)
    //   4. Call auth.admin.deleteUser()
    final client = Supabase.instance.client;
    final expectedUserId = client.auth.currentUser?.id;
    if (expectedUserId == null) {
      throw StateError('Remote account deletion unconfirmed');
    }
    final response = await client.functions.invoke(
      'delete-account',
      body: idempotencyKey == null ? null : {'idempotencyKey': idempotencyKey},
    );
    requireConfirmedAccountDeletionResponse(
      response.data,
      expectedUserId: expectedUserId,
      idempotencyKey: idempotencyKey,
    );
  }
}

class FakeAuthService implements AuthService {
  FakeAuthService._() {
    _restore();
  }

  static final FakeAuthService instance = FakeAuthService._();

  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();
  AuthUser? _current;

  @override
  AuthUser? get currentUser => _current;

  @override
  Stream<AuthUser?> get onAuthStateChange => _controller.stream;

  @override
  Future<AuthUser?> signInWithPassword({
    required String email,
    required String password,
  }) async {
    _current = AuthUser(id: _idForEmail(email), email: email);
    await _persist();
    _controller.add(_current);
    return _current;
  }

  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
  }) async {
    _current = AuthUser(id: _idForEmail(email), email: email);
    await _persist();
    _controller.add(_current);
    return _current;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    await _persist();
    _controller.add(null);
  }

  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();

  @override
  Future<void> sendPasswordReset({required String email}) async {
    // Fake mode — no-op, sadece UI flow için.
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    // Fake mode — no-op, sadece UI flow için.
  }

  @override
  Future<void> deleteAccount({String? idempotencyKey}) async {
    _current = null;
    await _persist();
    _controller.add(null);
  }

  Future<void> _restore() async {
    final meta = HiveService.readAppMeta() ?? {};
    final raw = meta['e2eAuthUser'];
    if (raw is Map) {
      final id = raw['id']?.toString();
      final email = raw['email']?.toString();
      if (id != null && email != null) {
        _current = AuthUser(id: id, email: email);
      }
    }
  }

  Future<void> _persist() async {
    final meta = HiveService.readAppMeta() ?? {};
    final value = _current == null
        ? null
        : {'id': _current!.id, 'email': _current!.email};
    await HiveService.writeAppMeta({...meta, 'e2eAuthUser': value});
  }

  String _idForEmail(String email) => 'e2e_${email.hashCode}';
}
