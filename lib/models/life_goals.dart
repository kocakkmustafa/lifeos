class LifeGoals {
  final String goals1Year;
  final String goals3Year;
  final String goals5Year;
  final String goals10Year;

  LifeGoals(
      {required this.goals1Year,
      required this.goals3Year,
      required this.goals5Year,
      required this.goals10Year});

  factory LifeGoals.fromJson(Map<String, dynamic> json) => LifeGoals(
      goals1Year: json['goals1Year'],
      goals3Year: json['goals3Year'],
      goals5Year: json['goals5Year'],
      goals10Year: json['goals10Year']);

  Map<String, dynamic> toJson() => {
        'goals1Year': goals1Year,
        'goals3Year': goals3Year,
        'goals5Year': goals5Year,
        'goals10Year': goals10Year
      };

  LifeGoals copyWith(
          {String? goals1Year,
          String? goals3Year,
          String? goals5Year,
          String? goals10Year}) =>
      LifeGoals(
          goals1Year: goals1Year ?? this.goals1Year,
          goals3Year: goals3Year ?? this.goals3Year,
          goals5Year: goals5Year ?? this.goals5Year,
          goals10Year: goals10Year ?? this.goals10Year);
}
