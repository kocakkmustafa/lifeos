import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/scope_service.dart';

/// YENİ-15 — oturumdaki hesabın değişmez kapsam değeri.
///
/// TEK KAYNAK: [ScopeService] (kimlik + senkron `changes` nesil sayacı). Ayrı
/// bir auth akışından türetilmez; böylece wipe/çıkış yolları ve app.dart
/// dinleyicisi aynı sayaçta toplanır.
///
/// [id] depo/ortak yüzey kapsam anahtarıdır (oturum yoksa `guest`).
/// [generation] her hesap geçişinde artar; A -> B -> A sonunda kimlik eşit
/// olsa da nesil farklıdır, yani eski isteğin kapsamı ESKİ sayılır.
@immutable
class AccountScope {
  const AccountScope(this.id, this.generation);

  /// Şu anki kapsam (senkron okuma).
  factory AccountScope.current() =>
      AccountScope(ScopeService.currentScope(), ScopeService.generation);

  final String id;
  final int generation;

  bool get isGuest => id == ScopeService.guestScope;

  @override
  bool operator ==(Object other) =>
      other is AccountScope && other.id == id && other.generation == generation;

  @override
  int get hashCode => Object.hash(id, generation);

  @override
  String toString() => 'AccountScope($id#$generation)';
}

/// Kök sağlayıcı: hesap geçişinde yeni değer üretir. Kullanıcıya bağlı
/// sağlayıcılar `ref.watch(accountScopeProvider)` ile bağlanır.
final accountScopeProvider = Provider<AccountScope>((ref) {
  void onChange() => ref.invalidateSelf();
  ScopeService.changes.addListener(onChange);
  ref.onDispose(() => ScopeService.changes.removeListener(onChange));
  return AccountScope.current();
});

/// Gecikmiş yanıt koruması. Kapsam (kimlik + nesil) `await`ten ÖNCE okunur
/// (LIFE-248 dersi); sonuç yazılmadan önce kapsam hâlâ aynı mı denetlenir,
/// değilse sonuç atılır ve [write] çağrılmaz.
///
/// Not: denetim ile [write] arasında boşluk yoktur yalnız [write] senkron
/// yerel yazım ise; [write] kendi içinde `await` ediyorsa o ara yazım
/// sahibinin ([write]'ın) sorumluluğundadır ve kapsamı [AccountScope] olarak
/// aldığı için doğru hesaba (başlatana) yazmalıdır.
///
/// Dönüş: sonuç yazıldı mı.
Future<bool> runAccountScoped<T>({
  required Future<T> Function(AccountScope scope) fetch,
  required void Function(AccountScope scope, T result) write,
  AccountScope Function() readScope = AccountScope.current,
}) async {
  final scope = readScope();
  final result = await fetch(scope);
  if (readScope() != scope) return false;
  write(scope, result);
  return true;
}
