import 'dart:async';
import 'package:rxdart/rxdart.dart';
import '../../data/dao/preferences_dao.dart';
import '../../data/dao/today_dao.dart';
import '../../data/db/app_database.dart';
import '../units/unit_conversion.dart';
import 'today_models.dart';
import 'today_mappers.dart';
import 'today_aggregation.dart';

class TodayBuilder {
  final PreferencesDao preferencesDao;
  final TodayDao todayDao;

  TodayBuilder(this.preferencesDao, this.todayDao);

  Stream<List<TodaySection>> watchToday(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    final dayBit = 1 << (date.weekday - 1);

    final prefsStream = preferencesDao.watchSingle();
    final entriesStream = todayDao.watchEntriesForDay(startOfDay, endOfDay);

    return Rx.combineLatest2(prefsStream, entriesStream, (prefsRaw, entries) {
      final prefs = UserPreferencesModel(
        id: prefsRaw?.id ?? '',
        weightUnit: prefsRaw?.weightUnit ?? 'kg',
        waterUnit: prefsRaw?.waterUnit ?? 'ml',
        currencyCode: prefsRaw?.currencyCode ?? 'TRY',
      );
      return _buildSectionsAsync(prefs, entries, dayBit);
    }).asyncMap((event) => event);
  }

  Future<List<TodaySection>> _buildSectionsAsync(UserPreferencesModel prefs, List<TrackerEntryRow> entries, int dayBit) async {
    final modules = ['health', 'education', 'finance', 'life'];
    final List<TodaySection> sections = [];

    for (final modStr in modules) {
      final moduleEnum = parseModule(modStr);
      final listRoutines = await todayDao.watchEnabledRoutinesWithSchedules(modStr).first;
      
      final activeRoutines = listRoutines.where((r) => (r.weekMask & dayBit) != 0).toList();
      if (activeRoutines.isEmpty) continue;

      final List<TodayCard> cards = [];
      for (final r in activeRoutines) {
        final itemsData = await todayDao.watchRoutineTrackerItems(r.routineId).first;
        final List<TodayTrackerItem> trackers = [];

        for (final item in itemsData) {
          final type = parseTrackerType(item.type);
          final agg = parseAggregation(item.aggregation);
          
          final itemEntries = entries.where((e) => e.module == modStr && e.trackerKey == item.trackerKey).toList();
          
          final progress = _calculateProgress(item, itemEntries, type, agg, prefs);
          
          trackers.add(TodayTrackerItem(
            trackerKey: item.trackerKey,
            type: type,
            aggregation: agg,
            unit: _getDisplayUnit(item.trackerKey, item.unit, prefs),
            targetValue: _getDisplayTarget(item.trackerKey, item.targetValue, prefs),
            progress: progress,
          ));
        }
        
        cards.add(TodayCard(
          routineId: r.routineId,
          title: r.title,
          iconKey: r.iconKey,
          themeKey: r.themeKey,
          trackers: trackers,
        ));
      }
      sections.add(TodaySection(module: moduleEnum, cards: cards));
    }
    return sections;
  }

  String? _getDisplayUnit(String key, String? dbUnit, UserPreferencesModel prefs) {
    if (key == 'water_ml') return prefs.waterUnit;
    if (key == 'weight_kg') return prefs.weightUnit;
    return dbUnit;
  }

  double? _getDisplayTarget(String key, double? target, UserPreferencesModel prefs) {
    if (target == null) return null;
    if (key == 'water_ml' && prefs.waterUnit == 'oz') return UnitConversion.mlToOz(target);
    if (key == 'weight_kg' && prefs.weightUnit == 'lb') return UnitConversion.kgToLb(target);
    return target;
  }

  TodayProgress _calculateProgress(TrackerItemData item, List<TrackerEntryRow> entries, TrackerType type, Aggregation agg, UserPreferencesModel prefs) {
    double? numVal;
    int? intVal;
    bool? boolVal;
    String? textVal;

    if (type == TrackerType.number || type == TrackerType.scale || type == TrackerType.money || type == TrackerType.duration) {
      final nums = entries.map((e) => e.valueNum).whereType<double>().toList();
      numVal = TodayAggregation.aggregateNumeric(nums, agg);
    } else if (type == TrackerType.boolean || type == TrackerType.checklist) {
      final bools = entries.map((e) => e.valueBool).whereType<bool>().toList();
      if (bools.isNotEmpty) boolVal = agg == Aggregation.last ? bools.last : bools.last;
    } else if (type == TrackerType.text) {
      final texts = entries.map((e) => e.valueText).whereType<String>().toList();
      if (texts.isNotEmpty) textVal = texts.last;
    }

    double? displayNumVal = numVal;
    if (numVal != null) {
      if (item.trackerKey == 'water_ml' && prefs.waterUnit == 'oz') {
        displayNumVal = UnitConversion.mlToOz(numVal);
      } else if (item.trackerKey == 'weight_kg' && prefs.weightUnit == 'lb') {
        displayNumVal = UnitConversion.kgToLb(numVal);
      }
    }

    double percent = 0.0;
    if (displayNumVal != null && item.targetValue != null && item.targetValue! > 0) {
      final displayTarget = _getDisplayTarget(item.trackerKey, item.targetValue, prefs)!;
      percent = UnitConversion.clampPercent(displayNumVal / displayTarget);
    } else if (boolVal != null && boolVal == true) {
      percent = 1.0;
    }

    return TodayProgress(
      numericValue: displayNumVal,
      intValue: intVal,
      boolValue: boolVal,
      textValue: textVal,
      percent: percent,
    );
  }
}
