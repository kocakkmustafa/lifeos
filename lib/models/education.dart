import 'dart:convert';

class Education {
  final List<String> interests;
  final List<String> activeCourses;
  final String schoolOrExamInfo;

  Education(
      {required this.interests,
      required this.activeCourses,
      required this.schoolOrExamInfo});

  factory Education.fromJson(Map<String, dynamic> json) => Education(
      interests: List<String>.from(jsonDecode(json['interests'] ?? '[]')),
      activeCourses:
          List<String>.from(jsonDecode(json['activeCourses'] ?? '[]')),
      schoolOrExamInfo: json['schoolOrExamInfo']);

  Map<String, dynamic> toJson() => {
        'interests': jsonEncode(interests),
        'activeCourses': jsonEncode(activeCourses),
        'schoolOrExamInfo': schoolOrExamInfo
      };

  Education copyWith(
          {List<String>? interests,
          List<String>? activeCourses,
          String? schoolOrExamInfo}) =>
      Education(
          interests: interests ?? this.interests,
          activeCourses: activeCourses ?? this.activeCourses,
          schoolOrExamInfo: schoolOrExamInfo ?? this.schoolOrExamInfo);
}
