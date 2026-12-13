import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';

/// YENİ-15 — oturumdaki hesabın değişmez kapsam değeri.
///
/// [id] depo/ortak yüzey kapsam anahtarıdır ([ScopeService.currentScope]
/// ile aynı sözleşme: oturum yoksa `guest`). Eşitlik değerle yapılır; aynı
/// hesabın yeniden yayımı bağımlıları yeniden kurmaz.
@immutable
class AccountScope {
  const AccountScope._(this.id);

  const AccountScope.guest() : id = ScopeService.guestScope;

  factory AccountScope.forUser(String? userId) =>
      (userId == null || userId.isEmpty)
      ? const AccountScope.guest()
      : AccountScope._(userId);

  final String id;

  bool get isGuest => id == ScopeService.guestScope;

  @override
  bool operator ==(Object other) => other is AccountScope && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'AccountScope($id)';
}

/// Kök sağlayıcı: oturum (kullanıcı kimliği) değişince yeni değer üretir.
/// Kullanıcıya bağlı sağlayıcılar `ref.watch(accountScopeProvider)` ile
/// bağlanır; böylece hesap değişince yeniden kurulur.
///
/// Oturum akışı henüz ilk değeri vermediyse (yükleniyor) servisin o anki
/// kullanıcısı okunur; akış `null` verdiyse hesap yoktur (guest).
final accountScopeProvider = Provider<AccountScope>((ref) {
  final auth = ref.watch(authServiceProvider);
  final user = ref.watch(authUserProvider);
  final id = user.hasValue ? user.value?.id : auth.currentUser?.id;
  return AccountScope.forUser(id);
});

/// Gecikmiş yanıt koruması. Kapsam `await`ten ÖNCE okunur (LIFE-248 dersi);
/// sonuç yazılmadan önce kapsam hâlâ aynı mı denetlenir, değilse sonuç
/// atılır ve [write] çağrılmaz.
///
/// [readScope] hem başlangıçta hem dönüşte çağrılır (örn.
/// `() => ref.read(accountScopeProvider)`). Dönüş değeri: yazıldı mı.
Future<bool> runAccountScoped<T>({
  required AccountScope Function() readScope,
  required Future<T> Function(AccountScope scope) fetch,
  required Future<void> Function(AccountScope scope, T result) write,
}) async {
  final scope = readScope();
  final result = await fetch(scope);
  if (readScope() != scope) return false;
  await write(scope, result);
  return true;
}
