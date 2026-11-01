import 'package:flutter_riverpod/flutter_riverpod.dart';

/// FK7 — hızlı kayıt yüzeyleri (ana ekran widget'ı, iOS Kısayollar, Android
/// hızlı ayar kutucuğu) tek bir bağlantıyla "anlat" kapısını mikrofonla
/// açar: `lifeos://capture?voice=1`. Bağlantı yalnız uygulamayı açar ve
/// dinlemeyi başlatır; hiçbir şey kendiliğinden kaydedilmez (onay aynı).
const kQuickCaptureUri = 'lifeos://capture?voice=1';

bool isVoiceCaptureUri(Uri? uri) =>
    uri != null &&
    uri.scheme == 'lifeos' &&
    uri.host == 'capture' &&
    uri.queryParameters['voice'] == '1';

/// Bekleyen sesli kayıt isteği. Kayıt çubuğu görünür olduğunda (uygulama
/// kilidi açıkken) [consume] ile tek kez tüketir; kilit ekranının arkasında
/// mikrofon açılmaz.
class VoiceCaptureRequest extends Notifier<int> {
  int _handled = 0;

  @override
  int build() => 0;

  void request() => state = state + 1;

  bool get pending => state > _handled;

  bool consume() {
    if (!pending) return false;
    _handled = state;
    return true;
  }
}

final voiceCaptureRequestProvider = NotifierProvider<VoiceCaptureRequest, int>(
  VoiceCaptureRequest.new,
);
