import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show CaptureType;
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/reconciliation.dart';

typedef MetricExtractor =
    Future<List<ExtractedMetric>> Function(String transcript);

class ExtractedMetric {
  final String metricKind;
  final LifeDomain domain;
  final double value;
  final ObservationKind kind;
  final String unit;
  const ExtractedMetric({
    required this.metricKind,
    required this.domain,
    required this.value,
    required this.kind,
    this.unit = '',
  }) : absent = false;

  /// Açık "olmadı" bildirimi (E18): değersiz; hücrede `absent: true` olur.
  const ExtractedMetric.absent({required this.metricKind, required this.domain})
    : value = 0,
      kind = ObservationKind.total,
      unit = '',
      absent = true;

  final bool absent;
}

/// Read-only, normalized proposals. No cell, edge or vector has been written.
class ZReportResult {
  const ZReportResult({
    required this.cells,
    required this.needsConfirmation,
    this.existing = const {},
    this.rejected = const [],
  });
  final List<Cell> cells;
  final List<String> needsConfirmation;
  final Map<String, List<Cell>> existing;
  final List<String> rejected;
  bool canSave(Cell cell) => (existing[cell.kind] ?? const []).isEmpty;
}

/// Stages a daily health summary. Existing daily measurements are shown and
/// preserved; cross-store accounting/merging is intentionally not inferred.
class ZReportPipeline {
  ZReportPipeline(this._repo, this._extract);
  final BrainRepository _repo;
  final MetricExtractor _extract;

  Future<ZReportResult> process(
    String transcript, {
    required DateTime day,
  }) async {
    final date = day.isUtc
        ? DateTime.utc(day.year, day.month, day.day)
        : DateTime(day.year, day.month, day.day);
    final until = date.isUtc
        ? DateTime.utc(date.year, date.month, date.day + 1)
        : DateTime(date.year, date.month, date.day + 1);
    final extracted = await _extract(transcript);
    final prior = await _repo.queryCells(
      family: CellFamily.measurement,
      since: date,
      until: until,
    );
    final groups = <String, List<ExtractedMetric>>{};
    for (final metric in extracted) {
      groups.putIfAbsent(metric.metricKind, () => []).add(metric);
    }
    final cells = <Cell>[];
    final confirmation = <String>[];
    final rejected = <String>[];
    for (final group in groups.entries) {
      final absents = group.value.where((m) => m.absent).length;
      if (absents > 0) {
        // Çelişki (hem sayı hem "olmadı"): sessizce birini seçme; hücre
        // üretme, kullanıcıya reddedilen olarak göster (en az riskli).
        final canonical = absents == group.value.length
            ? _absentUnit(group.value.first)
            : null;
        if (canonical == null) {
          rejected.add(group.key);
          continue;
        }
        cells.add(
          Cell(
            id: 'zr:${date.toIso8601String()}:${group.key}',
            family: CellFamily.measurement,
            domain: LifeDomain.health,
            kind: group.key,
            label: group.key,
            occurredAt: date,
            recordedAt: date,
            provenance: Provenance.aiInferred,
            confidence: 0.5,
            data: Map.unmodifiable({
              'absent': true,
              'unit': canonical,
              'reasoning': 'Preview: explicit "did not happen"; no data saved.',
            }),
          ),
        );
        continue;
      }
      final members = <(double, String, ObservationKind)>[];
      for (final metric in group.value) {
        final normalized = _normalize(metric);
        if (normalized == null) {
          members.clear();
          break;
        }
        members.add((normalized.$1, normalized.$2, metric.kind));
      }
      if (members.isEmpty) {
        rejected.add(group.key);
        continue;
      }
      final increments = members
          .where((m) => m.$3 == ObservationKind.increment)
          .fold<double>(0, (sum, m) => sum + m.$1);
      final totals = members
          .where((m) => m.$3 == ObservationKind.total)
          .map((m) => m.$1)
          .toList();
      final value = totals.isEmpty ? increments : totals.last;
      if (!value.isFinite || !_validDailyValue(group.key, value)) {
        rejected.add(group.key);
        continue;
      }
      // Distinct equal increments must not collapse merely because their
      // timestamps were both synthesized as midnight. The user reviews the sum.
      if (totals.toSet().length > 1 ||
          (totals.isNotEmpty && value < increments)) {
        confirmation.add(group.key);
      }
      cells.add(
        Cell(
          id: 'zr:${date.toIso8601String()}:${group.key}',
          family: CellFamily.measurement,
          domain: LifeDomain.health,
          kind: group.key,
          label: group.key,
          occurredAt: date,
          recordedAt: date,
          provenance: Provenance.aiInferred,
          confidence: 0.5,
          data: Map.unmodifiable({
            'value': value,
            'unit': members.first.$2,
            'reasoning':
                'Preview: ${members.length} normalized observations; no data saved.',
          }),
        ),
      );
    }
    // L2-061: a value with no source in the transcript is not preselected;
    // the person ticks it (a confirmation) or leaves it. A metric that comes
    // only from an order to the model is rejected.
    final (unsourced, refused) = _sources(transcript, groups);
    for (final kind in refused) {
      cells.removeWhere((c) => c.kind == kind);
      if (!rejected.contains(kind)) rejected.add(kind);
    }
    for (final kind in unsourced) {
      if (!confirmation.contains(kind) && !refused.contains(kind)) {
        confirmation.add(kind);
      }
    }
    return ZReportResult(
      cells: List.unmodifiable(cells),
      needsConfirmation: List.unmodifiable(confirmation),
      existing: Map.unmodifiable({
        for (final kind in groups.keys)
          kind: List<Cell>.unmodifiable(prior.where((c) => c.kind == kind)),
      }),
      rejected: List.unmodifiable(rejected),
    );
  }

  static const _sourceUnits = {
    'ml': ValueUnit.ml,
    'saat': ValueUnit.hours,
    'dk': ValueUnit.minutes,
    'adım': ValueUnit.count,
    'adet': ValueUnit.count,
    'kcal': ValueUnit.kcal,
  };

  static const _sourceKinds = {
    'water': CaptureType.water,
    'sleep': CaptureType.sleep,
    'workout': CaptureType.workout,
    'steps': CaptureType.steps,
    'caffeine': CaptureType.caffeine,
  };

  /// (kinds with a value that has no source, kinds that come from orders).
  /// The day is the one the person chose; it is not checked here.
  static (Set<String>, Set<String>) _sources(
    String transcript,
    Map<String, List<ExtractedMetric>> groups,
  ) {
    final kinds = <String>[];
    final rows = <ModelRow>[];
    for (final MapEntry(:key, :value) in groups.entries) {
      for (final m in value) {
        kinds.add(key);
        if (m.absent) {
          // "Did not happen" has no number to find: always ticked by hand.
          rows.add(
            ModelRow(
              checkDay: false,
              claims: {'absent': _sourceKinds[key] ?? CaptureType.unknown},
            ),
          );
          continue;
        }
        final n = _normalize(m);
        final unit = n == null ? null : _sourceUnits[n.$2];
        rows.add(
          n == null || unit == null
              ? const ModelRow(
                  checkDay: false,
                  missing: {'value': SourceField.unit},
                )
              : ModelRow(
                  checkDay: false,
                  values: [
                    ModelValue('value', n.$1, unit, kind: _sourceKinds[key]),
                  ],
                ),
        );
      }
    }
    final now = DateTime.now();
    final v = checkModelRows(transcript, rows, reference: now, now: now);
    return (
      {for (final g in v.gaps) kinds[g.row]},
      {for (final r in v.refused) kinds[r]},
    );
  }

  static bool _validDailyValue(String kind, double value) =>
      value.isFinite &&
      value >= 0 &&
      value <= 9007199254740991 &&
      (kind != 'sleep' || value <= 24) &&
      (kind != 'workout' || value <= 1440) &&
      (kind != 'steps' || value == value.truncateToDouble());

  static const _canonicalUnits = {
    'water': 'ml',
    'sleep': 'saat',
    'workout': 'dk',
    'steps': 'adım',
    'caffeine': 'adet',
    'calories': 'kcal',
  };

  static String? _absentUnit(ExtractedMetric metric) =>
      metric.domain == LifeDomain.health
      ? _canonicalUnits[metric.metricKind]
      : null;

  static (double, String)? _normalize(ExtractedMetric metric) {
    if (metric.domain != LifeDomain.health ||
        !metric.value.isFinite ||
        metric.value < 0 ||
        metric.kind == ObservationKind.unknown) {
      return null;
    }
    final unit = metric.unit.trim().toLowerCase();
    final double factor;
    final String canonical;
    switch (metric.metricKind) {
      case 'water':
        canonical = 'ml';
        if ([
          'ml',
          'milliliter',
          'milliliters',
          'millilitre',
          'millilitres',
        ].contains(unit)) {
          factor = 1;
        } else if ([
          'l',
          'lt',
          'liter',
          'liters',
          'litre',
          'litres',
        ].contains(unit)) {
          factor = 1000;
        } else {
          return null;
        }
      case 'sleep':
        canonical = 'saat';
        if (['h', 'hr', 'hour', 'hours', 'saat'].contains(unit)) {
          factor = 1;
        } else if ([
          'min',
          'minute',
          'minutes',
          'dk',
          'dakika',
        ].contains(unit)) {
          factor = 1 / 60;
        } else {
          return null;
        }
      case 'workout':
        canonical = 'dk';
        if (['min', 'minute', 'minutes', 'dk', 'dakika'].contains(unit)) {
          factor = 1;
        } else if (['h', 'hr', 'hour', 'hours', 'saat'].contains(unit)) {
          factor = 60;
        } else {
          return null;
        }
      case 'steps':
        canonical = 'adım';
        factor = 1;
        if (!['', 'step', 'steps', 'adım', 'adim'].contains(unit)) return null;
      case 'caffeine':
        canonical = 'adet';
        factor = 1;
        if (!['', 'cup', 'cups', 'adet', 'count'].contains(unit)) return null;
      case 'calories':
        canonical = 'kcal';
        factor = 1;
        if (unit != 'kcal') return null;
      default:
        // Currency, unknown units and other domains need a separate typed flow.
        return null;
    }
    final value = metric.value * factor;
    return _validDailyValue(metric.metricKind, value)
        ? (value, canonical)
        : null;
  }
}
