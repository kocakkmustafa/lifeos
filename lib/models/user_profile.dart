class UserProfile {
  final String name;
  final int age;
  final String gender;
  final double height;
  final double weight;
  final double bmr;

  UserProfile(
      {required this.name,
      required this.age,
      required this.gender,
      required this.height,
      required this.weight,
      required this.bmr});

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
      name: json['name'],
      age: json['age'],
      gender: json['gender'],
      height: json['height'],
      weight: json['weight'],
      bmr: json['bmr']);

  Map<String, dynamic> toJson() => {
        'name': name,
        'age': age,
        'gender': gender,
        'height': height,
        'weight': weight,
        'bmr': bmr
      };

  UserProfile copyWith(
          {String? name,
          int? age,
          String? gender,
          double? height,
          double? weight,
          double? bmr}) =>
      UserProfile(
          name: name ?? this.name,
          age: age ?? this.age,
          gender: gender ?? this.gender,
          height: height ?? this.height,
          weight: weight ?? this.weight,
          bmr: bmr ?? this.bmr);
}
