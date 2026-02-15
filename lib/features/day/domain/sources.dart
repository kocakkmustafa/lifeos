enum LifeosModule {
  health,
  education,
  finance,
  life;

  String toJson() => name;
  static LifeosModule fromJson(String json) => values.byName(json);
}

enum LifeosEntity {
  workout,
  cardio,
  diet, // Added missing diet
  meal,
  water,
  sleep,
  stress,
  meds,
  task,
  focus,
  expense,
  income,
  habit,
  reflection;

  String toJson() => name;
  static LifeosEntity fromJson(String json) => values.byName(json);
}

enum LifeosAction {
  set,
  toggle,
  complete,
  update,
  delete,
  add; // Added 'add' for incremental updates (water, cash)

  String toJson() => name;
  static LifeosAction fromJson(String json) => values.byName(json);
}

enum ValueSource {
  manual,
  auto,
  ai;

  String toJson() => name;
  static ValueSource fromJson(String json) => values.byName(json);
}
