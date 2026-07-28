import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';

/// v2 L3 — correction-rate YEREL sayacı (append-only olay defteri).
///
/// `ai_feedback` deseninin kopyası: her onay akışı bir olay satırı ekler;
/// oran (`removed/parsed`, `unknown/parsed`) okunurken türetilir — kalıcı
/// int sayaç tutulmaz. Cihazdan HİÇBİR ŞEY çıkmaz; amaç, parser'ın hangi
/// tiplerde zayıf kaldığını gelecekte cihaz-içi görebilmek. Best-effort:
/// asla throw etmez.
const String captureEventsBoxName = 'l3_capture_events';

Future<void> logCaptureEvent({
  required int parsed,
  required int unknownCount,
  required int lowConfidence,
  required int removedByUser,
  required int written,
}) async {
  try {
    final box = Hive.isBoxOpen(captureEventsBoxName)
        ? Hive.box(captureEventsBoxName)
        : await EncryptedBoxOpener.open(captureEventsBoxName);
    await box.add(<String, dynamic>{
      'ts': DateTime.now().toIso8601String(),
      'parsed': parsed,
      'unknown': unknownCount,
      'lowConfidence': lowConfidence,
      'removedByUser': removedByUser,
      'written': written,
    });
  } catch (_) {
    // Telemetri-değil, yerel kalite defteri — UI'ı asla kırmaz.
  }
}
