import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/shared/chat_entry/chat_entry_request.dart';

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

/// L2-162: the one handler of a quick surface link (widget, Shortcuts, tile),
/// bound in `main.dart`. A voice link only asks the chat to start the
/// microphone; the words go into the text box and are written only through
/// the chat's own confirm (the strip, with the owner's stored switch). The
/// request is dropped when the owner changes before the chat takes it, so a
/// late one never opens the next account's microphone. True when [uri] was a
/// voice link.
///
/// L2-086: the app passes [openEntry], the one way into the chat, which asks
/// the microphone itself (a Tell request with voice). Without it (tests of
/// the link alone) the request is asked here and [openChat] is called.
bool handleQuickCaptureLink(
  ProviderContainer container,
  Uri? uri, {
  void Function()? openChat,
  void Function(ChatEntryRequest request)? openEntry,
}) {
  if (!isVoiceCaptureUri(uri)) return false;
  if (openEntry != null) {
    openEntry(
      const ChatEntryRequest(origin: ChatEntryOrigin.tell, voice: true),
    );
    return true;
  }
  container.read(voiceCaptureRequestProvider.notifier).request();
  openChat?.call();
  return true;
}

/// Bekleyen sesli kayıt isteği. Sohbet sayfası görünür olduğunda (uygulama
/// kilidi açıkken) [consume] ile tek kez tüketir; kilit ekranının arkasında
/// mikrofon açılmaz.
class VoiceCaptureRequest extends Notifier<int> {
  int _handled = 0;

  @override
  int build() {
    // Açık silme: bekleyen "anlat" isteği düşer (sonradan mikrofon açılmaz).
    void erased() => _handled = state;
    BackupLifecycle.erasureChanges.addListener(erased);
    ref.onDispose(() => BackupLifecycle.erasureChanges.removeListener(erased));
    // Hesap/kapsam değişimi: bekleyen istek sonraki hesapta mikrofon açmaz.
    var revision = BackupLifecycle.revision;
    void ownerChanged() {
      if (revision == BackupLifecycle.revision) return;
      revision = BackupLifecycle.revision;
      _handled = state;
    }

    BackupLifecycle.changes.addListener(ownerChanged);
    ref.onDispose(() => BackupLifecycle.changes.removeListener(ownerChanged));
    return 0;
  }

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
