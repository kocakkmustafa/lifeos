// LIFE-239 dilim 1: doğrulanmış https e-posta bağlantısı (Universal Link /
// App Link) için tek kaynak sabitler ve saf ayrıştırıcı. Ağ yok, SDK yok.
//
// Host ve yol, `AndroidManifest.xml` (ve L2-119 ile `Runner.entitlements`)
// değerleriyle AYNI olmalıdır (sözleşme testi kaymayı yakalar).

import 'package:lifeos/core/config/runtime_flags.dart';

/// Bağlantıların barındırıldığı alan adı (AASA/assetlinks burada yayınlanır).
const String kAuthLinkHost = 'links.yulalab.com';

/// Uygulamaya ait tüm kimlik doğrulama bağlantılarının yol öneki.
const String kAuthLinkPathPrefix = '/lifeos/auth/';

/// E-posta onayı ve parola sıfırlama bağlantısının tam yolu.
const String kAuthLinkConfirmPath = '/lifeos/auth/confirm';

/// Kendi bağlantımızın işlendiği ekranın yolu. Jeton bu yola yazılmaz;
/// `AuthLinkInbox` ile bellekte taşınır.
const String kAuthLinkOpenPath = '/auth-link';

/// Reddedilen bağlantının gittiği yol: bağlantı ekranını hata durumunda açar,
/// gelen adres ekrana ya da rota durumuna taşınmaz.
const String kAuthLinkRefusedPath = '/lifeos/link-refused';

/// Bağlantı sayfasının «uygulamada aç» düğmesi: posta uygulamasının kendi
/// tarayıcısı https bağlantısını uygulamaya vermez, sayfa aynı `token_hash` ve
/// `type` ile bu adresi açar.
const String kAuthLinkAppScheme = 'io.supabase.lifeos';
const String kAuthLinkAppHost = 'login-callback';

/// L2-167: the authorization endpoint of external access. A client sends the
/// person here with its request; the app's approval screen answers it. Same
/// host and prefix as the verified links, so no new link set-up is needed.
const String kMcpAuthorizeLinkPath = '/lifeos/auth/mcp/authorize';

/// L2-167: is [uri] the approval link (our host exactly, or the bare path the
/// system hands over)? Only the address is checked; the request is checked by
/// the approval screen.
bool isMcpAuthorizeLink(Uri uri) {
  if (uri.path != kMcpAuthorizeLinkPath || uri.hasFragment) return false;
  if (!uri.hasScheme && !uri.hasAuthority) return true;
  return _isAuthLinkOrigin(uri);
}

/// `token_hash` için üst uzunluk sınırı.
const int kAuthLinkMaxTokenHashLength = 512;

/// Kabul edilen `type` değerleri.
const Set<String> kAuthLinkTypes = {'signup', 'recovery'};

final RegExp _tokenHashPattern = RegExp(r'^[A-Za-z0-9_-]+$');

/// Doğrulanmış bir onay bağlantısının içeriği.
class AuthLink {
  const AuthLink({required this.tokenHash, required this.type});

  final String tokenHash;
  final String type;

  /// Günlüğe/Sentry'ye `token_hash` sızmasın.
  @override
  String toString() => 'AuthLink(type: $type)';
}

/// Yol, yönlendirici için bir kimlik doğrulama bağlantısı yolu mu?
bool isAuthLinkPath(String path) =>
    path == kAuthLinkPathPrefix.substring(0, kAuthLinkPathPrefix.length - 1) ||
    path.startsWith(kAuthLinkPathPrefix);

/// [uri] tam olarak bizim alan adımızda mı (https, kullanıcı bilgisi ve port
/// yok)? `Uri.parse` host'u küçültür; sonda noktalı host eşleşmez.
bool _isAuthLinkOrigin(Uri uri) =>
    uri.scheme == 'https' &&
    uri.host == kAuthLinkHost &&
    uri.userInfo.isEmpty &&
    !uri.hasPort;

/// [uri], bağlantı sayfasının düğmesinden mi geliyor? SDK'nın kendi dönüşleri
/// (`code`, `error`) `token_hash` taşımaz ve buraya girmez.
bool _isAuthLinkAppUri(Uri uri) {
  if (uri.scheme != kAuthLinkAppScheme ||
      uri.host != kAuthLinkAppHost ||
      uri.userInfo.isNotEmpty ||
      uri.hasPort ||
      (uri.path.isNotEmpty && uri.path != '/')) {
    return false;
  }
  try {
    return uri.queryParametersAll.containsKey('token_hash');
  } on FormatException {
    return false;
  }
}

/// Yönlendiricinin [uri] için gideceği yer: kendi bağlantımız
/// [kAuthLinkOpenPath], yabancı ya da önek dışı bağlantı
/// [kAuthLinkRefusedPath], bağlantı değilse `null`.
/// Dönen değer gelen adresten hiçbir parça taşımaz.
/// [oldLinksClosed] açıkken eski biçimli bağlantı da bağlantı ekranına gider.
///
/// `/lifeos/auth/../../home` Android'in önek süzgecinden geçer, `Uri.parse` ise
/// onu `/home` yapar; bu yüzden önek dışı her http(s) adresi reddedilir.
String? authLinkRedirect(Uri uri, {bool oldLinksClosed = kOldAuthLinksClosed}) {
  final isAuthPath = isAuthLinkPath(uri.path);
  if (!uri.hasScheme && !uri.hasAuthority) {
    return isAuthPath ? kAuthLinkOpenPath : null;
  }
  if (isAuthPath && _isAuthLinkOrigin(uri)) return kAuthLinkOpenPath;
  if (_isAuthLinkAppUri(uri)) return kAuthLinkOpenPath;
  if (oldLinksClosed && !isAuthPath && isOldAuthLink(uri)) {
    return kAuthLinkOpenPath;
  }
  final isWeb = uri.isScheme('https') || uri.isScheme('http');
  return isWeb || isAuthPath ? kAuthLinkRefusedPath : null;
}

/// Supabase SDK'sının kendi bağlantı dinleyicisi [uri]'yi oturuma çevirmeyi
/// denesin mi? Yalnız uygulamanın başlattığı PKCE dönüşü (`code`) ve hata
/// dönüşü geçer.
///
/// SDK, PKCE akışında bile hazır `access_token` kabul eder; süzülmezse bir web
/// bağlantısı kullanıcıyı sessizce başkasının hesabına geçirir. http(s)
/// adresini hiçbir zaman SDK işlemez.
///
/// [oldLinksClosed] açıkken SDK'ya hiçbir bağlantı gitmez: eski biçimi bağlantı
/// ekranı yanıtlar ([isOldAuthLink]).
bool isAuthCallbackLink(Uri uri, {bool oldLinksClosed = kOldAuthLinksClosed}) =>
    !oldLinksClosed && _isSdkReturn(uri);

/// [uri], eski biçimli bir e-posta bağlantısının uygulamaya dönüşü mü (`code`
/// ya da hata)? `token_hash` taşıyan adres yeni biçimdir.
bool isOldAuthLink(Uri uri) =>
    uri.scheme == kAuthLinkAppScheme &&
    !_isAuthLinkAppUri(uri) &&
    _isSdkReturn(uri);

/// Eski bağlantı hangi postadan geldi: `signup`, `recovery` ya da bilinmiyor
/// (`null`). Konaklar, uygulamanın e-posta isterken verdiği dönüş adresleridir.
String? oldAuthLinkType(Uri uri) => switch (uri.host) {
  kAuthLinkAppHost => 'signup',
  'reset-password' => 'recovery',
  _ => null,
};

bool _isSdkReturn(Uri uri) {
  if (uri.isScheme('https') || uri.isScheme('http')) return false;
  final Set<String> keys;
  try {
    keys = {
      ...uri.queryParametersAll.keys,
      ...Uri.splitQueryString(uri.fragment).keys,
    };
  } on FormatException {
    return false;
  }
  if (keys.contains('access_token') || keys.contains('refresh_token')) {
    return false;
  }
  return keys.contains('code') ||
      keys.contains('error') ||
      keys.contains('error_code') ||
      keys.contains('error_description');
}

/// Yalnız tam eşleşen güvenli bağlantıyı döndürür; aksi hâlde `null`.
AuthLink? parseAuthLink(Uri uri) {
  final isWebLink = _isAuthLinkOrigin(uri) && uri.path == kAuthLinkConfirmPath;
  if (!isWebLink && !_isAuthLinkAppUri(uri)) return null;
  if (uri.fragment.isNotEmpty) return null;

  final Map<String, List<String>> query;
  try {
    query = uri.queryParametersAll;
  } on FormatException {
    // Bozuk UTF-8 (`%FF`): istisna metni sorguyu taşıyabilir, dışarı çıkmaz.
    return null;
  }
  final tokens = query['token_hash'];
  final types = query['type'];
  if (tokens == null || tokens.length != 1) return null;
  if (types == null || types.length != 1) return null;

  final tokenHash = tokens.single;
  final type = types.single;
  if (tokenHash.isEmpty || tokenHash.length > kAuthLinkMaxTokenHashLength) {
    return null;
  }
  if (!_tokenHashPattern.hasMatch(tokenHash)) return null;
  if (!kAuthLinkTypes.contains(type)) return null;
  return AuthLink(tokenHash: tokenHash, type: type);
}
