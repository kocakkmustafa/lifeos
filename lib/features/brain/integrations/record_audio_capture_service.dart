import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';

/// Reset replaces the recorder as well as its screen. A permission dialog
/// returning late must not start recording into the new Brain lifetime.
Override persistentAudioCaptureOverride({
  RecordAudioCaptureService Function()? create,
}) => audioCaptureServiceProvider.overrideWith((ref) {
  ref.watch(brainSessionProvider);
  final service = create?.call() ?? RecordAudioCaptureService();
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});

/// `package:record` ile gerçek [AudioCaptureService] (Z-rapor sesi).
///
/// Swap deseni: bu impl AYRI dosyadır; DI katmanı (lib/app/di/) onu güvenli
/// [AudioCaptureServiceStub] provider'ı üzerine override eder. capture_services
/// içindeki stub/provider varsayılanlarına DOKUNULMAZ.
///
/// GÜVENLİK: izin yoksa / kayıt yoksa / native patlarsa → stub gibi davranır
/// (start no-op, stop null, isRecording/isAvailable false). Hiçbir yol crash
/// etmez; tüm hatalar try/catch ile yutulur.
///
/// Çıktı: app temp dizinine `.m4a` (AAC-LC) — varsayılan
/// `RecordConfig(encoder: AudioEncoder.aacLc)`. Dönen ses dosyası yolunu üst
/// katman alır; metne çevirme platform konuşma tanımadadır (telefonda AI modeli
/// yoktur, LIFE-093).
///
/// Gerekli native izinler (manuel adımlar — pubspec eklemekle gelmez):
/// * iOS Info.plist → `NSMicrophoneUsageDescription`
/// * Android Manifest → `android.permission.RECORD_AUDIO`
///
/// DI (app/di veya main.dart boot override'ları içinde;
/// capture_services'daki stub varsayılanına dokunmadan):
/// ```dart
/// audioCaptureServiceProvider.overrideWith(
///   (ref) => RecordAudioCaptureService(),
/// ),
/// ```
class RecordAudioCaptureService implements AudioCaptureService {
  RecordAudioCaptureService({AudioRecorder? recorder})
    : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;
  bool _disposed = false;

  /// `start()` ile yazılan geçerli kayıt yolu; `stop()` bunu döndürür.
  String? _currentPath;

  /// Mikrofon izni var mı? (izin akışını tetikler — `request: true`).
  /// Native/izin hatası → güvenli `false`.
  @override
  Future<bool> isAvailable() async {
    if (_disposed) return false;
    try {
      final granted = await _recorder.hasPermission();
      return !_disposed && granted;
    } catch (_) {
      return false;
    }
  }

  /// Kaydı başlat. İzin yoksa / zaten kayıttaysa / native patlarsa sessizce
  /// no-op (stub gibi) — `stop()` sonra `null` döner.
  @override
  Future<void> start() async {
    if (_disposed) return;
    try {
      // Zaten kayıttaysak yeni oturum açma (yol/oturum çakışmasını önler).
      if (await _recorder.isRecording()) return;
      if (_disposed) return;

      if (!await _recorder.hasPermission()) return;
      if (_disposed) return;

      final path = await _newRecordingPath();
      if (_disposed) return;
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );
      if (_disposed) {
        await _recorder.cancel();
        return;
      }
      _currentPath = path;
    } catch (_) {
      // İzin reddi, donanım yok, dosya yazılamadı vb. → güvenli no-op.
      _currentPath = null;
    }
  }

  /// Kaydı durdur → ses dosyası yolu. Kayıt yoksa / hata → `null`.
  ///
  /// `record`'un kendi `stop()`'u da yolu döndürür; onu tercih eder, yoksa
  /// `start()`'ta tuttuğumuz yola düşeriz.
  @override
  Future<String?> stop() async {
    if (_disposed) return null;
    try {
      final returned = await _recorder.stop();
      if (_disposed) return null;
      final path = returned ?? _currentPath;
      _currentPath = null;
      return path;
    } catch (_) {
      _currentPath = null;
      return null;
    }
  }

  /// Şu an kayıt sürüyor mu? Native/state hatası → güvenli `false`.
  @override
  Future<bool> isRecording() async {
    if (_disposed) return false;
    try {
      final recording = await _recorder.isRecording();
      return !_disposed && recording;
    } catch (_) {
      return false;
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true; // Revoke pending permission/path/native callbacks first.
    _currentPath = null;
    try {
      await _recorder.cancel();
    } catch (_) {
      // Still release the recorder if the platform has no active recording.
    }
    try {
      await _recorder.dispose();
    } catch (_) {
      // Platform shutdown is best effort; the Dart handle remains revoked.
    }
  }

  /// App temp dizininde benzersiz `.m4a` yolu üretir
  /// (`zreport_<epochMs>.m4a`).
  Future<String> _newRecordingPath() async {
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    return '${dir.path}/zreport_$stamp.m4a';
  }
}
