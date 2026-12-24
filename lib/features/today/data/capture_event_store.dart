import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_archive_stores.dart';

/// v2 L3 — correction-rate YEREL sayacı (append-only olay defteri).
///
/// `ai_feedback` deseninin kopyası: her onay akışı bir olay satırı ekler;
/// oran (`removed/parsed`, `unknown/parsed`) okunurken türetilir — kalıcı
/// int sayaç tutulmaz. Cihazdan HİÇBİR ŞEY çıkmaz; amaç, parser'ın hangi
/// tiplerde zayıf kaldığını gelecekte cihaz-içi görebilmek. Best-effort:
/// asla throw etmez.
const String captureEventsBoxName = OwnedArchiveStores.captureEventsBox;

Future<void> logCaptureEvent({
  required int parsed,
  required int unknownCount,
  required int lowConfidence,
  required int removedByUser,
  required int written,
}) async {
  try {
    final now = DateTime.now();
    final store = OwnedArchiveStores.captureEvents;
    final view = store.view(ScopeService.currentScope());
    await view.open();
    final id = '${now.microsecondsSinceEpoch}_${store.openKeys.length}';
    await view.put(id, <String, dynamic>{
      'ts': now.toIso8601String(),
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
