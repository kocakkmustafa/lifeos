import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// LIFE-P1-04a — sistem paylaşım menüsünden gelen metin/URL için alıcı.
///
/// Gizlilik: içerik yalnız cihazda kalır; bu dosya ağ ya da AI çağırmaz
/// (URL başlığı çekilmez). Paylaşılan içerik sohbet giriş alanına TASLAK olarak
/// yazılır (otomatik gönderilmez); kayıt ancak kullanıcı gönder'e basıp mevcut onay sayfasını
/// onaylarsa oluşur. Görsel paylaşımı bu bilet kapsamında değildir.

/// Taslak için üst sınır (tasarım notu: ~4k karakter).
const kSharedCaptureMaxChars = 4000;

/// Paylaşılan ham metinden temizlenmiş taslak üretir; boşsa `null`.
/// Kontrol karakterleri ayıklanır, satır sonları korunur, uzunluk kısılır.
String? normalizeSharedText(String? raw) {
  if (raw == null) return null;
  final cleaned = raw
      .replaceAll('\r\n', '\n')
      .replaceAll(RegExp(r'[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]'), '')
      .trim();
  if (cleaned.isEmpty) return null;
  if (cleaned.length <= kSharedCaptureMaxChars) return cleaned;
  return cleaned.substring(0, kSharedCaptureMaxChars).trimRight();
}

/// Paylaşılan metin yalnızca bir web adresi mi? (Taslakta olduğu gibi
/// kalır; ağ çağrısı yapılmaz.)
bool isSharedUrlOnly(String text) {
  final uri = Uri.tryParse(text.trim());
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty &&
      !text.trim().contains(RegExp(r'\s'));
}

/// Yerel (platform) köprü arayüzü; testlerde sahte uygulanır.
abstract class SharedCaptureBridge {
  /// Soğuk başlangıçta bekleyen paylaşım (tek seferlik; okununca silinir).
  Future<String?> takeInitial();

  /// Uygulama çalışırken gelen paylaşımlar (Android `onNewIntent`).
  Stream<String> get onShared;
}

/// Android `MainActivity` köprüsü (`lifeos.share` MethodChannel).
class MethodChannelSharedCaptureBridge implements SharedCaptureBridge {
  MethodChannelSharedCaptureBridge([MethodChannel? channel])
    : _channel = channel ?? const MethodChannel('lifeos.share') {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onShared' && call.arguments is String) {
        _controller.add(call.arguments as String);
      }
      return null;
    });
  }

  final MethodChannel _channel;
  final _controller = StreamController<String>.broadcast();

  @override
  Future<String?> takeInitial() async {
    try {
      return await _channel.invokeMethod<String>('takeInitial');
    } on MissingPluginException {
      return null; // iOS / test: köprü yok
    } on PlatformException {
      return null;
    }
  }

  @override
  Stream<String> get onShared => _controller.stream;
}

/// Bekleyen paylaşım taslakları. Kayıt çubuğu görünür olduğunda (uygulama
/// kilidi açıkken) [consume] ile tek kez tüketir; kilit arkasında bellekte
/// bekler ve sonra tüketilir.
class SharedCaptureInbox extends Notifier<List<String>> {
  @override
  List<String> build() {
    // Açık silme (cihaz verisi sıfırlama): bekleyen paylaşım bellekte kalmaz.
    void erased() => state = const [];
    BackupLifecycle.erasureChanges.addListener(erased);
    ref.onDispose(() => BackupLifecycle.erasureChanges.removeListener(erased));
    // Hesap/kapsam değişimi: sohbet bağlı olmasa da bekleyen metin sonraki
    // hesaba sızmaz.
    var revision = BackupLifecycle.revision;
    void ownerChanged() {
      if (revision == BackupLifecycle.revision) return;
      revision = BackupLifecycle.revision;
      state = const [];
    }

    BackupLifecycle.changes.addListener(ownerChanged);
    ref.onDispose(() => BackupLifecycle.changes.removeListener(ownerChanged));
    return const [];
  }

  bool get pending => state.isNotEmpty;

  /// Ham paylaşımı temizleyip kuyruğa alır; boş/geçersizse yok sayar.
  bool receive(String? raw) {
    final draft = normalizeSharedText(raw);
    if (draft == null) return false;
    state = [...state, draft];
    return true;
  }

  /// En eski taslağı verir ve kuyruktan çıkarır; yoksa `null`.
  String? consume() {
    if (state.isEmpty) return null;
    final first = state.first;
    state = state.sublist(1);
    return first;
  }
}

final sharedCaptureInboxProvider =
    NotifierProvider<SharedCaptureInbox, List<String>>(SharedCaptureInbox.new);

/// Köprüyü gelen kutusuna bağlar: soğuk başlangıç + çalışırken paylaşım.
/// Dönüş: aboneliği kapatan işlev. [onReceived] her kabul edilen paylaşım
/// sonrası çağrılır (örn. Bugün ekranına git).
Future<void Function()> attachSharedCapture(
  SharedCaptureBridge bridge,
  SharedCaptureInbox inbox, {
  void Function()? onReceived,
}) async {
  final sub = bridge.onShared.listen((raw) {
    if (inbox.receive(raw)) onReceived?.call();
  });
  final initial = await bridge.takeInitial();
  if (inbox.receive(initial)) onReceived?.call();
  return () => unawaited(sub.cancel());
}
