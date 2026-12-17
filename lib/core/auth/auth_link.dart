// LIFE-239 dilim 1: doğrulanmış https e-posta bağlantısı (Universal Link /
// App Link) için tek kaynak sabitler ve saf ayrıştırıcı. Ağ yok, SDK yok.
//
// Host ve yol, `ios/Runner/Runner.entitlements` ile `AndroidManifest.xml`
// dosyalarındaki değerlerle AYNI olmalıdır (sözleşme testi kaymayı yakalar).

/// Bağlantıların barındırıldığı alan adı (AASA/assetlinks burada yayınlanır).
const String kAuthLinkHost = 'links.yulalab.com';

/// Uygulamaya ait tüm kimlik doğrulama bağlantılarının yol öneki.
const String kAuthLinkPathPrefix = '/lifeos/auth/';

/// E-posta onayı ve parola sıfırlama bağlantısının tam yolu.
const String kAuthLinkConfirmPath = '/lifeos/auth/confirm';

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

/// Yalnız tam eşleşen güvenli bağlantıyı döndürür; aksi hâlde `null`.
AuthLink? parseAuthLink(Uri uri) {
  if (uri.scheme != 'https') return null;
  if (uri.host != kAuthLinkHost) return null;
  if (uri.userInfo.isNotEmpty) return null;
  if (uri.hasPort) return null;
  if (uri.path != kAuthLinkConfirmPath) return null;
  if (uri.fragment.isNotEmpty) return null;

  final tokens = uri.queryParametersAll['token_hash'];
  final types = uri.queryParametersAll['type'];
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
