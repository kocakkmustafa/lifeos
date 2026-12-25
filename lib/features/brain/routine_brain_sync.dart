import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/routine_metric_mapper.dart';

/// **Rutin → Beyin köprüsü** — eksik olan en kritik bağlantı.
///
/// Kullanıcı bir rutini ELLE tamamladığında ([RoutineRepository.markCompleted]
/// → `RoutineLogs`), bu köprü AYNI veriyi beynin **measurement** hücresine de
/// yazar. Böylece haftalarca girilen rutin verisi artık beyni besler ve
/// alanlar-arası içgörü motoru ("X yaptığın günler Y") ondan örüntü çıkarabilir.
///
/// Önceden: RoutineLogs ile beyin İKİ AYRI dünyaydı (hiçbir dosya ikisini de
/// yazmıyordu) → beyin "yeterli veri yok" diyordu. Bu köprü o boşluğu kapatır.
///
/// Tasarım: SAF + test-edilebilir. [BrainService] (upsert + index) + bir
/// `lookupRoutine` FONKSİYONU alır (Drift'e doğrudan bağlanmaz). Kullanıcı
/// beyanı olduğundan hücreler `userStated` + güven 1.0. Model yoksa
/// [BrainService.indexAndLink] sessizce no-op'tur (deterministik içgörü yine
/// çalışır). ASLA patlamaz: hata rutin akışını bozmaz.
class RoutineBrainSync {
  RoutineBrainSync({required this.brain, required this.lookupRoutine});

  final BrainService brain;

  /// routineId → Routine (yoksa null). Üretimde `RoutineRepository.byId`;
  /// testte saf bir fake fonksiyon.
  final Future<Routine?> Function(String routineId) lookupRoutine;

  /// Bir rutin tamamlamasını beyne measurement hücresi olarak işler.
  ///
  /// [value] sayısal kayıt (adet/süre); null ise 1.0 (checkbox = "yaptım").
  /// Rutin bulunamazsa/hata olursa null döner (akış bozulmaz). Hücre id'si
  /// `rt:<routineId>:<gün>` → gün başına idempotent (markCompleted ile aynı).
  Future<Cell?> ingestCompletion({
    required String routineId,
    required DateTime date,
    double? value,
    String? note,
  }) async {
    try {
      final r = await lookupRoutine(routineId);
      if (r == null) return null;

      final meta = _decodeMeta(r.metadataJson);
      final kind = routineMetricKind(r.name, meta);
      final domain = routineDomainFromModule(r.moduleType);
      final unit = meta['unit'];

      final cell = Cell(
        id: 'rt:${r.id}:${_dayKey(date)}',
        family: CellFamily.measurement,
        domain: domain,
        kind: kind,
        label: r.name,
        occurredAt: DateTime(date.year, date.month, date.day),
        recordedAt: DateTime.now(),
        provenance: Provenance.userStated,
        confidence: 1.0,
        data: <String, Object?>{
          'value': value ?? 1.0,
          'unit': unit is String ? unit : '',
          if (note != null && note.isNotEmpty) 'note': note,
          'routineId': r.id,
          'source': 'routine',
          // L2-167: a routine a health platform completes keeps that on the
          // cell, so the source chain is known without the routine.
          if (_healthSource(meta) case final String source)
            'healthSource': source,
        },
      );

      await brain.repo.upsertCell(cell);
      await brain.indexAndLink(
        cell,
      ); // model yoksa no-op (deterministik akış sürer)
      return cell;
    } catch (_) {
      return null; // köprü ASLA rutin tamamlama akışını bozmaz
    }
  }

  static String? _healthSource(Map<String, Object?> meta) {
    final own = meta['healthSource'];
    if (own is String) return own;
    final template = meta['templateSource'];
    return template is Map && template['healthSource'] is String
        ? template['healthSource'] as String
        : null;
  }

  Map<String, Object?> _decodeMeta(String json) {
    try {
      final d = jsonDecode(json);
      if (d is Map) return d.map((k, v) => MapEntry(k.toString(), v));
    } catch (_) {
      // bozuk metadata → boş
    }
    return const {};
  }

  String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Üretim provider'ı: [BrainService] + [RoutineRepository.byId] ile köprü.
final routineBrainSyncProvider = Provider<RoutineBrainSync>((ref) {
  final brain = ref.watch(brainServiceProvider);
  final routineRepo = ref.watch(routineRepositoryProvider);
  return RoutineBrainSync(brain: brain, lookupRoutine: routineRepo.byId);
});
