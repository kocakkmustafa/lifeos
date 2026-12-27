import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';

/// L2-225 — what can be erased for the person at the phone now.
enum EraseOffer {
  /// Whether somebody is signed in is not known (yet): nothing is offered.
  unknown,

  /// Nobody is signed in: the records on this phone.
  guest,

  /// Somebody is signed in: their account.
  account,
}

/// Was the stored session read? Before that, or when it can not be read,
/// "nobody is signed in" is only how it looks. An auth service without a
/// stored session always knows.
final sessionReadProvider = Provider<Future<bool> Function()>((ref) {
  final auth = ref.watch(authServiceProvider);
  return () async =>
      auth is! SupabaseAuthService || await SupabaseService.sessionReady();
});

final _sessionReadNow = FutureProvider.autoDispose<bool>((ref) {
  ref.watch(authUserProvider);
  return ref.watch(sessionReadProvider)();
}, retry: (_, _) => null);

final eraseOfferProvider = Provider.autoDispose<EraseOffer>((ref) {
  final read = ref.watch(_sessionReadNow).value;
  final user =
      ref.watch(authUserProvider).value ??
      ref.watch(authServiceProvider).currentUser;
  if (user != null) return EraseOffer.account;
  return read == true && ScopeService.currentUserId() == null
      ? EraseOffer.guest
      : EraseOffer.unknown;
});

/// Asked again right before the guest's erase: true only while it is known
/// that nobody is signed in.
Future<bool> isKnownGuest(WidgetRef ref) async {
  final auth = ref.read(authServiceProvider);
  bool nobody() =>
      auth.currentUser == null && ScopeService.currentUserId() == null;
  return nobody() && await ref.read(sessionReadProvider)() && nobody();
}
