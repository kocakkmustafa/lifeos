import 'package:flutter/material.dart';
import 'screens/home/home_dashboard_screen.dart';

void main() {
  // Initialize dummy historical data
  const mockData = DashboardData(
    dietStreak: 12,
    sleepAvg: 7.4,
    portfolioBalance: 125430.50,
    dailyNetChange: 340.20,
    courseCompletion: 0.65,
    readingStreak: 8,
    goal1Y: 0.80,
    goal3Y: 0.45,
    goal5Y: 0.20,
    goal10Y: 0.05,
    abstractGrowth: 'Consistently improving daily habits.',
  );

  runApp(const MyApp(data: mockData));
}

class MyApp extends StatelessWidget {
  final DashboardData data;

  const MyApp({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LifeOS Dashboard Test',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Colors.blueAccent,
        ),
      ),
      home: HomeDashboardScreen(data: data),
    );
  }
}
