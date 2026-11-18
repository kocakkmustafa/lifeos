enum LifeosModule { health, education, finance, life }

enum LifeosEntity {
  sleep,
  meal,
  water,
  stress,
  workout,
  cardio,
  meds,
  task,
  focus,
  expense,
  income,
  habit,
  reflection,
}

enum LifeosAction { set, add, update, delete, toggle, complete }

enum ValueSource { manual, auto, ai }

class DayEvent {
  final String id;
  final String dayId;
  final LifeosModule module;
  final LifeosEntity entity;
  final LifeosAction action;
  final Map<String, dynamic> payload;
  final ValueSource source;
  final DateTime clientTs;

  const DayEvent({
    required this.id,
    required this.dayId,
    required this.module,
    required this.entity,
    required this.action,
    required this.payload,
    required this.source,
    required this.clientTs,
  });
}
