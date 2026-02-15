import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../domain/day_repository.dart';
import '../domain/snapshot_models.dart';
import '../domain/event.dart';
import '../domain/sources.dart';

class DayController extends StateNotifier<AsyncValue<DailySnapshot>> {
  final DayRepository _repository;
  final String _dayId;
  StreamSubscription? _snapshotSubscription;

  DayController(this._repository, this._dayId) : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    // Initial load
    _repository.getSnapshot(_dayId).then((snapshot) {
      if (mounted) state = AsyncValue.data(snapshot);
    }).catchError((e, st) {
      if (mounted) state = AsyncValue.error(e, st);
    });

    // Listen to changes
    _snapshotSubscription = _repository.watchSnapshot(_dayId).listen((snapshot) {
      if (mounted) state = AsyncValue.data(snapshot);
    }, onError: (e, st) {
      if (mounted) state = AsyncValue.error(e, st);
    });
  }

  @override
  void dispose() {
    _snapshotSubscription?.cancel();
    super.dispose();
  }

  Future<void> _logEvent({
    required LifeosModule module,
    required LifeosEntity entity,
    required LifeosAction action,
    required Map<String, dynamic> payload,
    ValueSource source = ValueSource.manual,
  }) async {
    final event = DayEvent(
      id: const Uuid().v4(),
      dayId: _dayId,
      module: module,
      entity: entity,
      action: action,
      payload: payload,
      source: source,
      clientTs: DateTime.now(),
      // serverTs is null initially
    );
    await _repository.logEvent(event);
  }

  // --- HEALTH ---

  Future<void> logWorkout(Map<String, dynamic> payload, {ValueSource source = ValueSource.manual}) async {
    await _logEvent(
      module: LifeosModule.health,
      entity: LifeosEntity.workout,
      action: LifeosAction.update,
      payload: payload,
      source: source,
    );
  }

  Future<void> logCardio(Map<String, dynamic> payload, {ValueSource source = ValueSource.manual}) async {
    await _logEvent(
      module: LifeosModule.health,
      entity: LifeosEntity.cardio,
      action: LifeosAction.update,
      payload: payload,
      source: source,
    );
  }

  Future<void> logWater(int ml, {bool add = true, ValueSource source = ValueSource.manual}) async {
    await _logEvent(
      module: LifeosModule.health,
      entity: LifeosEntity.water,
      action: add ? LifeosAction.add : LifeosAction.set,
      payload: {'ml': ml, 'mode': add ? 'add' : 'set'},
      source: source,
    );
  }

  Future<void> logMeal(String mealKey, Map<String, dynamic> payload, {ValueSource source = ValueSource.manual}) async {
    // For checklist toggles or meal entries
    // e.g. payload: {'completed': true} or {'calories': 500}
    // We update 'diet' entity
    await _logEvent(
      module: LifeosModule.health,
      entity: LifeosEntity.diet,
      action: LifeosAction.update,
      payload: {'meal': mealKey, ...payload},
      source: source,
    );
  }
  
  // Specific for logging calories directly if needed separate from meals
  Future<void> logCalories(int amount, {bool add = true, ValueSource source = ValueSource.manual}) async {
      await _logEvent(
      module: LifeosModule.health,
      entity: LifeosEntity.diet,
      action: add ? LifeosAction.add : LifeosAction.set,
      payload: {'calories': amount}, // Reducer must handle 'calories' check
      source: source,
    );
  }

  Future<void> logSleep(Map<String, dynamic> payload, {ValueSource source = ValueSource.manual}) async {
    await _logEvent(
      module: LifeosModule.health,
      entity: LifeosEntity.sleep,
      action: LifeosAction.update,
      payload: payload,
      source: source,
    );
  }
  
  Future<void> logStress(int score, {ValueSource source = ValueSource.manual}) async {
    await _logEvent(
      module: LifeosModule.health,
      entity: LifeosEntity.stress,
      action: LifeosAction.set,
      payload: {'score': score},
      source: source,
    );
  }

  Future<void> logMeds(Map<String, dynamic> payload, {ValueSource source = ValueSource.manual}) async {
    await _logEvent(
      module: LifeosModule.health,
      entity: LifeosEntity.meds,
      action: LifeosAction.update,
      payload: payload,
      source: source,
    );
  }

  // --- EDUCATION ---

  Future<void> logFocus(int minutes, {bool add = true, ValueSource source = ValueSource.manual}) async {
    await _logEvent(
      module: LifeosModule.education,
      entity: LifeosEntity.focus,
      action: add ? LifeosAction.add : LifeosAction.set,
      payload: {'duration': minutes},
      source: source,
    );
  }

  Future<void> logTask(String taskId, Map<String, dynamic> payload, {ValueSource source = ValueSource.manual}) async {
    await _logEvent(
      module: LifeosModule.education,
      entity: LifeosEntity.task,
      action: LifeosAction.update,
      payload: {'taskId': taskId, ...payload},
      source: source,
    );
  }

  // --- FINANCE ---

  Future<void> logIncome(double amount, {bool add = true, ValueSource source = ValueSource.manual}) async {
    await _logEvent(
      module: LifeosModule.finance,
      entity: LifeosEntity.income,
      action: add ? LifeosAction.add : LifeosAction.set,
      payload: {'amount': amount},
      source: source,
    );
  }

  Future<void> logExpense(double amount, {bool add = true, ValueSource source = ValueSource.manual}) async {
    await _logEvent(
      module: LifeosModule.finance,
      entity: LifeosEntity.expense,
      action: add ? LifeosAction.add : LifeosAction.set,
      payload: {'amount': amount},
      source: source,
    );
  }

  // --- LIFE ---

  Future<void> logHabit(String habitId, bool done, {ValueSource source = ValueSource.manual}) async {
    await _logEvent(
      module: LifeosModule.life,
      entity: LifeosEntity.habit,
      action: LifeosAction.update,
      payload: {'habitId': habitId, 'done': done},
      source: source,
    );
  }

  Future<void> logReflection(String text, {int? mood, ValueSource source = ValueSource.manual}) async {
    await _logEvent(
      module: LifeosModule.life,
      entity: LifeosEntity.reflection,
      action: LifeosAction.set,
      payload: {'text': text, if (mood != null) 'mood': mood},
      source: source,
    );
  }
}
