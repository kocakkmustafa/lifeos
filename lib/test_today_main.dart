import 'package:flutter/material.dart';
import 'screens/today/today_screen.dart';

void main() {
  final mockData = TodayData(
    workoutSplit: 'Push Day',
    exercises: [
      {'name': 'Bench Press', 'sets': 3, 'reps': 10, 'completed': false},
      {'name': 'Incline Dumbbell Press', 'sets': 3, 'reps': 12, 'completed': false},
      {'name': 'Tricep Extension', 'sets': 4, 'reps': 15, 'completed': false},
    ],
    targetWater: 3.5,
    currentWater: 1.5,
    targetCalories: 2500,
    currentCalories: 1200,
    targetMacros: '180P 250C 80F',
    hasUniversityClassesToday: false, // CRITICAL: Dynamic visibility
    activeCourses: [
      {'name': 'Flutter Advanced Architecture', 'progress': 0.65},
      {'name': 'Machine Learning Basics', 'progress': 0.15},
    ],
    readingTargetPages: 20,
    currentReadingPages: 5,
    topPriorityTask: 'Finish LifeOS Today Execution Screen',
  );

  runApp(MyApp(data: mockData));
}

class MyApp extends StatelessWidget {
  final TodayData data;

  const MyApp({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LifeOS Today Test',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Colors.blueAccent,
        ),
      ),
      home: TodayScreen(data: data),
    );
  }
}
