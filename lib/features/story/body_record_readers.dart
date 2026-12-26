/// L2-080 — reads a saved story workout, meal, body measure, pulse or blood
/// pressure back for the history, from the stores the Today and health
/// screens read, by the record's own id. A deleted, a missing or another
/// owner's record reads as null.
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/kinds/meal_kind.dart';
import 'package:lifeos/application/story/kinds/vitals_kind.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/repositories/write/body_record_writes.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/data/repositories/write/vitals_record_writes.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/story/saved_day_entry.dart';

const _span = SourceSpan(0, 0);

SourcedField _quantity(String key, String unit, double? v) =>
    savedField(key, QuantitySpec([unit]), v == null ? null : Quantity(v, unit));

SourcedField _day(DateTime t) =>
    savedField('day', const DaySpec(), storyDay(t));

abstract class _Reader extends StoryRowReader {
  const _Reader();

  @override
  Set<WriteOp> get ops => const {WriteOp.update, WriteOp.delete};
}

class WorkoutRecordReader extends _Reader {
  const WorkoutRecordReader();

  @override
  Set<String> editable(Proposal now) => const {
    'category',
    'activity',
    'minutes',
    'day',
  };

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final e = await savedDayEntry(ownerRef, recordId);
    if (e == null) return null;
    final fits = [
      for (final c in WorkoutCategory.values)
        if (c.entryType == e.trackerType) c,
    ];
    if (fits.isEmpty) return null;
    // Strength and the rest share one entry type; the meta tells them apart.
    // Without a name there the kind is not known and stays open.
    final category =
        fits.where((c) => c.name == e.meta?['category']).firstOrNull ??
        (fits.length == 1 ? fits.single : null);
    final activity = e.meta?['activity'];
    return WorkoutProposal(
      partIndex: 0,
      span: _span,
      category: savedField(
        'category',
        ChoiceSpec(WorkoutCategory.options),
        category?.option,
      ),
      activity: savedField(
        'activity',
        const TextSpec(maxLength: 80),
        activity is String ? activity : null,
      ),
      minutes: _quantity('minutes', WorkoutKind.unit, e.value),
      day: _day(e.date),
      writtenAt: e.createdAt,
    );
  }
}

class MealRecordReader extends _Reader {
  const MealRecordReader();

  @override
  Set<String> editable(Proposal now) => const {
    'meal',
    'foods',
    'kcal',
    'grams',
    'day',
  };

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final e = await savedDayEntry(ownerRef, recordId);
    if (e == null || e.trackerType != MealKind.entryType) return null;
    final meta = e.meta ?? const {};
    final foods = meta['foods'], grams = meta['grams'];
    return MealProposal(
      partIndex: 0,
      span: _span,
      meal: savedField(
        'meal',
        ChoiceSpec(MealTime.options),
        MealTime.ofName(meta['meal'])?.option,
      ),
      foods: savedField(
        'foods',
        const TextSpec(),
        foods is String ? foods : null,
      ),
      kcal: _quantity(
        'kcal',
        MealKind.kcalUnit,
        meta[kHealthEntryValueAbsent] == true ? null : e.value,
      ),
      grams: _quantity(
        'grams',
        MealKind.gramUnit,
        grams is num ? grams.toDouble() : null,
      ),
      day: _day(e.date),
      writtenAt: e.createdAt,
    );
  }
}

/// A reader over the lists of the health records (`HealthRecordsStore`).
abstract class _ListReader extends _Reader {
  const _ListReader({BodyListRead? read, String Function()? scope})
    : _read = read ?? BodyRecordHiveExecutor.readList,
      _scope = scope ?? ScopeService.currentScope;

  final BodyListRead _read;
  final String Function() _scope;

  /// The proposal built from [list], which reads one list of the owner.
  Future<Proposal?> from(
    Future<List<Map<String, Object?>>> Function(String list) list,
    String recordId,
  );

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final scope = _scope();
    if (ownerRefForScope(scope) != ownerRef) return null;
    final p = await from(
      (l) async => bodyListOf(await _read(scope, l), l),
      recordId,
    );
    // An account switch while a list loaded reads nothing.
    return _scope() == scope ? p : null;
  }

  static DateTime? time(Object? iso) =>
      iso is String ? DateTime.tryParse(iso)?.toLocal() : null;

  static double? number(Object? v) => v is num ? v.toDouble() : null;
}

class BodyRecordReader extends _ListReader {
  const BodyRecordReader({super.read, super.scope});

  /// The measure stays: a weight, a body fat and a circumference are kept in
  /// different places with different units.
  @override
  Set<String> editable(Proposal now) => const {'value', 'day'};

  @override
  Future<Proposal?> from(
    Future<List<Map<String, Object?>>> Function(String list) list,
    String recordId,
  ) async {
    for (final l in const [kBodyWeightList, kBodyFatList, kBodyMeasureList]) {
      final e = (await list(l)).where((e) => e['id'] == recordId).firstOrNull;
      if (e == null) continue;
      final here = [
        for (final m in BodyMetric.values)
          if (bodyPlaceOf(m.storeKey) case (
            final at,
            final field,
            _,
          ) when at == l && _ListReader.number(e[field ?? 'value']) != null)
            m,
      ];
      // One measurement record may hold several measures: which one the story
      // told is not known, and its day is the day of them all.
      final fields = kBodyMeasureFields.where((f) => e[f] != null).length;
      final at = _ListReader.time(
        e[l == kBodyMeasureList ? 'date' : 'timestamp'],
      );
      if (here.length != 1 || fields > 1 || at == null) return null;
      final m = here.single;
      return BodyProposal(
        partIndex: 0,
        span: _span,
        metric: savedField('metric', ChoiceSpec(BodyMetric.options), m.option),
        value: _quantity(
          'value',
          m.unit,
          _ListReader.number(e[bodyPlaceOf(m.storeKey)!.$2 ?? 'value']),
        ),
        day: _day(at),
        writtenAt: at,
      );
    }
    return null;
  }
}

class VitalsRecordReader extends _ListReader {
  const VitalsRecordReader({super.read, super.scope});

  /// The measure stays: a pulse at rest is kept in a list of its own.
  @override
  Set<String> editable(Proposal now) => (now as VitalsProposal).pressure
      ? const {'upper', 'lower', 'day'}
      : const {'value', 'day'};

  @override
  Future<Proposal?> from(
    Future<List<Map<String, Object?>>> Function(String list) list,
    String recordId,
  ) async {
    for (final m in const [VitalsMetric.pulse, VitalsMetric.restingPulse]) {
      final e = (await list(
        pulsePlaceOf(m.storeKey)!.$1,
      )).where((e) => e['id'] == recordId).firstOrNull;
      if (e == null) continue;
      return _proposal(
        m,
        e['timestamp'],
        value: _ListReader.number(e['value']),
      );
    }
    final pair = pressurePairs(
      await list(kVitalsSystolicList),
      await list(kVitalsDiastolicList),
    ).where((p) => pressureHas(p, recordId)).firstOrNull;
    if (pair == null) return null;
    return _proposal(
      VitalsMetric.pressure,
      (pair.systolic ?? pair.diastolic)!['timestamp'],
      upper: _ListReader.number(pair.systolic?['value']),
      lower: _ListReader.number(pair.diastolic?['value']),
    );
  }

  static VitalsProposal? _proposal(
    VitalsMetric m,
    Object? timestamp, {
    double? value,
    double? upper,
    double? lower,
  }) {
    final at = _ListReader.time(timestamp);
    if (at == null) return null;
    return VitalsProposal(
      partIndex: 0,
      span: _span,
      pressure: m.isPressure,
      metric: savedField(
        'metric',
        ChoiceSpec(VitalsMetric.pulseOptions),
        m.isPressure ? null : m.option,
      ),
      value: _quantity('value', 'bpm', value),
      upper: _quantity('upper', 'mmHg', upper),
      lower: _quantity('lower', 'mmHg', lower),
      day: _day(at),
      writtenAt: at,
    );
  }
}
