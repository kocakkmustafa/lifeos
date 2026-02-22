import 'package:flutter/material.dart';
import 'health_onboarding.dart';
import 'education_onboarding.dart';
import 'finance_onboarding.dart';
import 'life_onboarding.dart';

class OnboardingData {
  // Health
  int age = 25;
  String gender = 'Male';
  double height = 175.0; // cm
  double weight = 70.0; // kg
  String meds = '';
  String diseases = '';
  String allergies = '';
  String measurements = '';
  double bmr = 0;
  String fitnessGoal = 'Maintain';
  int targetCalories = 0;
  String targetMacros = '';
  String workoutSplit = 'Push/Pull/Legs';
  double targetWater = 0;
  double targetSleep = 8.0;
  String supplements = '';

  // Education
  String professionalField = '';
  String interests = '';
  String focusAreas = '';
  List<Map<String, String>> educationItems = [];

  // Finance
  String financialIdentity = '';
  double portfolioBalance = 0;
  double monthlyIncome = 0;
  double monthlyExpense = 0;
  String riskProfile = 'Moderate';

  // Life
  String goals1Y = '';
  String goals3Y = '';
  String goals5Y = '';
  String goals10Y = '';
  String idealPerson = '';

  Map<String, dynamic> toJson() => {
    'health': {'age': age, 'gender': gender, 'height': height, 'weight': weight, 'bmr': bmr, 'fitnessGoal': fitnessGoal, 'targetCalories': targetCalories, 'targetMacros': targetMacros, 'workoutSplit': workoutSplit, 'targetWater': targetWater, 'targetSleep': targetSleep, 'supplements': supplements, 'meds': meds, 'diseases': diseases, 'allergies': allergies, 'measurements': measurements},
    'education': {'professionalField': professionalField, 'interests': interests, 'focusAreas': focusAreas, 'items': educationItems},
    'finance': {'financialIdentity': financialIdentity, 'portfolioBalance': portfolioBalance, 'monthlyIncome': monthlyIncome, 'monthlyExpense': monthlyExpense, 'riskProfile': riskProfile},
    'life': {'idealPerson': idealPerson, '1yr': goals1Y, '3yr': goals3Y, '5yr': goals5Y, '10yr': goals10Y},
  };
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final OnboardingData _data = OnboardingData();
  int _currentPage = 0;

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  void saveDataAndFinish() {
    debugPrint('Saving Onboarding Data: ${_data.toJson()}');
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Onboarding Complete! Data Saved.')));
    // Implement SQLite insert here with models created in step 1 later
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: List.generate(4, (index) => Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2.0),
                    height: 4,
                    color: _currentPage >= index ? Colors.blueAccent : Colors.grey[800],
                  ),
                )),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) => setState(() => _currentPage = index),
                children: [
                  HealthOnboarding(data: _data, onNext: _nextPage),
                  EducationOnboarding(data: _data, onNext: _nextPage, onBack: _prevPage),
                  FinanceOnboarding(data: _data, onNext: _nextPage, onBack: _prevPage),
                  LifeOnboarding(data: _data, onFinish: saveDataAndFinish, onBack: _prevPage),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
