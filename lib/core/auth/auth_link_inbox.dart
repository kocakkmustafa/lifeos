// L2-118: gelen e-posta bağlantısı, yönlendiriciden bağlantı ekranına yalnız
// bellekte taşınır. Rota adı, sorgu, günlük ya da disk jetonu hiç görmez.
import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:lifeos/core/auth/auth_link.dart';

/// Gelen bir bağlantı; [link] `null` ise adres bizim ama içerik bozuk ya da
/// bağlantı eski biçimli ([old]).
final class AuthLinkArrival {
  const AuthLinkArrival(this.link, {this.old = false, this.oldType});
  final AuthLink? link;

  /// Eski biçimli bağlantı: açılmaz, süresi dolmuş sayılır.
  final bool old;
  final String? oldType;

  /// `signup`, `recovery`; bağlantı söylemediyse `null`.
  String? get type => link?.type ?? oldType;
}

/// Uygulamanın tek gelen kutusu (uygulama yönlendiricisi gibi süreç boyu yaşar).
final authLinkInbox = AuthLinkInbox();

/// En son gelen bağlantıyı tutar ve her jetonun sunucuya en çok bir kez
/// ulaşmasını sağlar: çift dokunuş ve yönlendiricinin açılışta aynı adresi
/// yeniden ayrıştırması ikinci bir iş doğurmaz.
class AuthLinkInbox extends ChangeNotifier {
  AuthLinkArrival? _waiting;

  /// Bekleyen ya da işlenen jetonlar.
  final Set<String> _open = {};

  /// Sunucunun son sözünü söylediği jetonlar → açılan hesap (ret ise `null`).
  final Map<String, String?> _spent = {};

  /// Sunucuya giden, yanıtı beklenen istekler.
  final Map<String, Future<Object?>> _running = {};

  /// Gönderilen jetonlar → isteği başlatan ya da ona katılan ekran hâlâ orada mı?
  final Map<String, bool Function()> _wanted = {};

  bool get hasWaiting => _waiting != null;

  void offer(Uri uri) {
    final link = parseAuthLink(uri);
    if (link != null && !_open.add(link.tokenHash)) return;
    _dropWaiting();
    final old = link == null && isOldAuthLink(uri);
    _waiting = AuthLinkArrival(
      link,
      old: old,
      oldType: old ? oldAuthLinkType(uri) : null,
    );
    // Yönlendirme, ağaç kurulurken koşabilir: dinleyici aynı adımda çağrılmaz.
    scheduleMicrotask(notifyListeners);
  }

  /// Bekleyen bağlantıyı bir kez verir. Alan, sonunda [finish] ya da [release]
  /// çağırır.
  AuthLinkArrival? take() {
    final arrival = _waiting;
    _waiting = null;
    return arrival;
  }

  /// Sunucu yanıt verdi; jeton bir daha gönderilmez.
  void finish(AuthLink link, {String? openedUserId}) {
    _open.remove(link.tokenHash);
    _wanted.remove(link.tokenHash);
    _spent[link.tokenHash] = openedUserId;
  }

  /// İş sunucuya ulaşmadan bitti (vazgeçme, ağ yok): bağlantı yeniden açılabilir.
  void release(AuthLink link) => _open.remove(link.tokenHash);

  /// [link] için süren istek varsa onu verir, yoksa [send] ile başlatır: ekrandan
  /// çıkıp aynı bağlantıya yeniden dokunmak ikinci bir istek göndermez.
  Future<T> share<T>(AuthLink link, Future<T> Function() send) {
    final running = _running[link.tokenHash];
    if (running is Future<T>) return running;
    final sent = send();
    _running[link.tokenHash] = sent;
    // Gövdeli: `remove` hatalı isteğin kendisini döndürür, o zincire girmemeli.
    void ended() {
      _running.remove(link.tokenHash);
    }

    sent.then((_) => ended(), onError: (Object _) => ended());
    return sent;
  }

  /// [link] için verilen onay, [stands] doğru dediği sürece geçerlidir. Yeni
  /// onay eskisinin yerine geçer.
  void want(AuthLink link, bool Function() stands) =>
      _wanted[link.tokenHash] = stands;

  bool isWanted(AuthLink link) => _wanted[link.tokenHash]?.call() ?? false;

  bool isRunning(AuthLink link) => _running.containsKey(link.tokenHash);

  bool isSpent(AuthLink link) => _spent.containsKey(link.tokenHash);

  /// Bu süreçte [link] ile açılan hesap.
  String? openedUserId(AuthLink link) => _spent[link.tokenHash];

  void _dropWaiting() {
    final old = _waiting?.link;
    if (old != null) release(old);
    _waiting = null;
  }
}
