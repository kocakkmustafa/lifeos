// L2-118: gelen e-posta bağlantısı, yönlendiriciden bağlantı ekranına yalnız
// bellekte taşınır. Rota adı, sorgu, günlük ya da disk jetonu hiç görmez.
import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:lifeos/core/auth/auth_link.dart';

/// Gelen bir bağlantı; [link] `null` ise adres bizim ama içerik bozuk.
final class AuthLinkArrival {
  const AuthLinkArrival(this.link);
  final AuthLink? link;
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

  bool get hasWaiting => _waiting != null;

  void offer(Uri uri) {
    final link = parseAuthLink(uri);
    if (link != null && !_open.add(link.tokenHash)) return;
    _dropWaiting();
    _waiting = AuthLinkArrival(link);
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
    _spent[link.tokenHash] = openedUserId;
  }

  /// İş sunucuya ulaşmadan bitti (vazgeçme, ağ yok): bağlantı yeniden açılabilir.
  void release(AuthLink link) => _open.remove(link.tokenHash);

  bool isSpent(AuthLink link) => _spent.containsKey(link.tokenHash);

  /// Bu süreçte [link] ile açılan hesap.
  String? openedUserId(AuthLink link) => _spent[link.tokenHash];

  void _dropWaiting() {
    final old = _waiting?.link;
    if (old != null) release(old);
    _waiting = null;
  }
}
