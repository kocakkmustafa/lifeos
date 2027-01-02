import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart'
    show kCellHoldsImported;
import 'package:lifeos/features/brain/story_day_cells.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// v2 L3 — hızlı-kayıt → beyin köprüsü.
///
/// Rutinlerdeki `markCompleted + ingestCompletion` emsalinin aynısı: UI
/// yüzeyine yazılan log, korelasyon motorunun görebilmesi için GÜN-DEĞERİ
/// measurement cell'ine de yansıtılır (ikiz-yol değil, bilinçli köprü).
///
/// Kurallar:
/// - Gün-başına idempotent id: `'water:2026-07-19'` (mood_brain_controller
///   deseni) — korelasyon motoru günlük seri okur.
/// - TOPLANAN tipler (su ml, kafein adet, egzersiz dk, harcama tl): mevcut
///   gün değerinin ÜZERİNE eklenir (gün içi 3 su → toplam).
/// - GÜN-DEĞERİ tipler (uyku saati, adım): son beyan günü DEĞİŞTİRİR.
/// - Provenance: userStated (onay adımından geçmiş beyan), confidence 1.0.
/// - Gelir köprülenmez (günlük korelasyon sinyali değil); mood köprüsü
///   MoodBrainController'dadır (bu sınıf değil).
class CaptureBrainBridge {
  CaptureBrainBridge(this._repo, this._index);

  /// Prod kurulum: BrainService'in repo + indexAndLink çifti.
  factory CaptureBrainBridge.fromService(BrainService brain) =>
      CaptureBrainBridge(brain.repo, brain.indexAndLink);

  final BrainRepository _repo;
  final Future<void> Function(Cell) _index;

  static const _additive = {
    CaptureType.water,
    CaptureType.caffeine,
    CaptureType.workout,
    CaptureType.expense,
  };

  static String? kindFor(CaptureType type) => switch (type) {
    CaptureType.water => 'water',
    CaptureType.sleep => 'sleep',
    CaptureType.caffeine => 'caffeine',
    CaptureType.workout => 'workout',
    CaptureType.steps => 'steps',
    CaptureType.expense => 'spending',
    _ => null, // income/mood/unknown köprülenmez
  };

  /// [mutationId] (AD-06): when given for an additive type, the amount is
  /// recorded as that mutation's contribution, so replaying the same
  /// mutation after a crash/retry never counts it twice; two different
  /// mutations of the same amount stay two contributions.
  ///
  /// The spending is written for [owner], fixed by the caller, else for the
  /// one who is active at this call; never for another after a wait.
  Future<void> ingest(
    CaptureType type,
    double amount,
    DateTime date, {
    String? mutationId,
    FinanceOwner? owner,
  }) {
    Future<void> run() => _spendingHeld(
      type,
      date,
      owner,
      (owner) =>
          _ingest(type, amount, date, mutationId: mutationId, owner: owner),
    );
    // L2-100, L2-156: the days of these measures are also settled from the
    // story entries; one reader-and-writer of the cell at a time (a caller
    // that holds the lock already goes on).
    // Each of them is a health value and needs the consent first.
    return switch (type) {
      CaptureType.water ||
      CaptureType.sleep ||
      CaptureType.caffeine ||
      CaptureType.workout ||
      CaptureType.steps => HealthValueConsent.guard(
        () => RecordErasureHook.guard<void>([
          'cell:${kindFor(type)}:${_dayKey(date)}',
        ], run),
      ),
      _ => run(),
    };
  }

  /// L2-080: one reader-and-writer of a day's spending at a time. A file, the
  /// chat, a list that settles the story's movements and a delete all write
  /// the same cell, and the later one must see what the earlier one wrote.
  /// The same lock as the eraser's; other measures go straight on.
  static Future<void> _spendingHeld(
    CaptureType type,
    DateTime date,
    FinanceOwner? owner,
    Future<void> Function(FinanceOwner? owner) body,
  ) async {
    if (type != CaptureType.expense) return body(null);
    final fixed = owner ?? FinanceOwner.capture();
    await RecordErasureHook.guard<void>([
      'cell:${_spendingId(fixed, date)}',
    ], () => body(fixed));
  }

  static String _spendingId(FinanceOwner owner, DateTime date) =>
      '${kindFor(CaptureType.expense)}:${owner.ref}:${_dayKey(date)}';

  static String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _ingest(
    CaptureType type,
    double amount,
    DateTime date, {
    String? mutationId,
    FinanceOwner? owner,
  }) async {
    final kind = kindFor(type);
    if (kind == null) return;

    final day = DateTime(date.year, date.month, date.day);
    final dayKey = _dayKey(day);
    // A/1: the spending series is finance-store data. Its day cell is
    // owner-qualified, so two owners' same-day totals never share an ID; the
    // brain session stamps and filters the owner on every read and write.
    final finance = type == CaptureType.expense;
    final id = finance ? _spendingId(owner!, day) : '$kind:$dayKey';

    var value = amount;
    final extra = <String, Object?>{};
    if (_additive.contains(type)) {
      final existing = await _repo.cellById(id);
      final previous = (existing?.data['value'] as num?)?.toDouble() ?? 0;
      // L2-100: the share of the story entries stays in the value and is
      // named beside it, never folded into the base.
      final share = storyShareOf(existing);
      if (existing?.data[kStoryShare] case final story?) {
        extra[kStoryShare] = story;
      }
      // L2-175: a sum that holds a value read from a source keeps saying so.
      if (existing?.data[kCellHoldsImported] == true) {
        extra[kCellHoldsImported] = true;
      }
      if (mutationId == null) {
        value += previous;
        // L2-080: the named amounts of a day of spending stay named when an
        // amount without a name comes in, so each can still be taken out.
        if (existing?.data['contributions']
            case final Map<Object?, Object?> named when finance) {
          extra['base'] =
              ((existing?.data['base'] as num?)?.toDouble() ?? 0) + amount;
          extra['contributions'] = named;
        }
      } else {
        final raw = existing?.data['contributions'];
        final contributions = <String, double>{
          if (raw is Map)
            for (final e in raw.entries)
              '${e.key}': (e.value as num).toDouble(),
        };
        if (contributions.containsKey(mutationId)) return; // already applied
        // A pre-existing total without a ledger is kept as its base.
        final base = raw is Map
            ? (existing?.data['base'] as num?)?.toDouble() ?? 0
            : previous - share;
        contributions[mutationId] = amount;
        value =
            base +
            share +
            contributions.values.fold<double>(0, (s, v) => s + v);
        extra['base'] = base;
        extra['contributions'] = contributions;
      }
    }

    final cell = Cell(
      id: id,
      family: CellFamily.measurement,
      domain: type == CaptureType.expense
          ? LifeDomain.finance
          : LifeDomain.health,
      kind: kind,
      label: kind, // kanonik kind'ler UI'da l10n ile etiketlenir
      occurredAt: day,
      recordedAt: DateTime.now(),
      provenance: Provenance.userStated,
      confidence: 1.0,
      data: <String, Object?>{
        'value': value,
        'source': 'quick_capture',
        ...extra,
      },
    );
    owner?.check();
    await _repo.upsertCell(cell);
    await _index(cell); // model yoksa güvenli no-op
  }

  /// L2-043: takes the contribution of [mutationId] (ingested with that id)
  /// out of the day cell of an additive [type]. Nothing happens when it is
  /// not there, so a repeat after a cut is safe.
  Future<void> withdraw(CaptureType type, DateTime date, String mutationId) =>
      _spendingHeld(
        type,
        date,
        null,
        (owner) => _withdraw(type, date, mutationId, owner),
      );

  Future<void> _withdraw(
    CaptureType type,
    DateTime date,
    String mutationId,
    FinanceOwner? owner,
  ) async {
    final kind = kindFor(type);
    if (kind == null || !_additive.contains(type)) return;
    final day = DateTime(date.year, date.month, date.day);
    final dayKey = _dayKey(day);
    final finance = type == CaptureType.expense;
    final id = finance ? _spendingId(owner!, day) : '$kind:$dayKey';
    final existing = await _repo.cellById(id);
    final raw = existing?.data['contributions'];
    if (existing == null || raw is! Map || !raw.containsKey(mutationId)) {
      return;
    }
    final contributions = <String, double>{
      for (final e in raw.entries)
        if ('${e.key}' != mutationId) '${e.key}': (e.value as num).toDouble(),
    };
    final base = (existing.data['base'] as num?)?.toDouble() ?? 0;
    final cell = existing.copyWith(
      data: <String, Object?>{
        ...existing.data,
        'value':
            base +
            storyShareOf(existing) +
            contributions.values.fold<double>(0, (s, v) => s + v),
        'base': base,
        'contributions': contributions,
      },
    );
    owner?.check();
    await HealthValueConsent.kept(() => _repo.upsertCell(cell));
    await _index(cell);
  }
}
