import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'package:lifeos/features/brain/integrations/capture_services.dart';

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
/// `RecordConfig(encoder: AudioEncoder.aacLc)`. Üst katman dönen yolu
/// `LocalAiService.transcribe`'a verir.
///
/// Gerekli native izinler (manuel adımlar — pubspec eklemekle gelmez):
/// * iOS Info.plist → `NSMicrophoneUsageDescription`
/// * Android Manifest → `android.permission.RECORD_AUDIO`
///
/// DI (FlutterGemmaLocalAiService deseni — app/di veya main.dart boot
/// override'ları içinde; capture_services'daki stub varsayılanına dokunmadan):
/// ```dart
/// audioCaptureServiceProvider.overrideWith(
///   (ref) => RecordAudioCaptureService(),
/// ),
/// ```
class RecordAudioCaptureService implements AudioCaptureService {
  RecordAudioCaptureService({AudioRecorder? recorder})
      : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;

  /// `start()` ile yazılan geçerli kayıt yolu; `stop()` bunu döndürür.
  String? _currentPath;

  /// Mikrofon izni var mı? (izin akışını tetikler — `request: true`).
  /// Native/izin hatası → güvenli `false`.
  @override
  Future<bool> isAvailable() async {
    try {
      return await _recorder.hasPermission();
    } catch (_) {
      return false;
    }
  }

  /// Kaydı başlat. İzin yoksa / zaten kayıttaysa / native patlarsa sessizce
  /// no-op (stub gibi) — `stop()` sonra `null` döner.
  @override
  Future<void> start() async {
    try {
      // Zaten kayıttaysak yeni oturum açma (yol/oturum çakışmasını önler).
      if (await _recorder.isRecording()) return;

      if (!await _recorder.hasPermission()) return;

      final path = await _newRecordingPath();
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );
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
    try {
      final returned = await _recorder.stop();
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
    try {
      return await _recorder.isRecording();
    } catch (_) {
      return false;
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
